+++
title = "GitHub Became My Agent Operating System"
date = 2026-04-17T08:00:00-07:00
draft = false
description = "How GitHub Issues helped me coordinate dozens of coding agents without losing context or control."
tags = ["ai", "developer-workflows", "engineering", "agents"]
mermaid = true
+++

In February, I wrote about [context loss in AI-assisted development]({{< relref "posts/context-loss-ai-development" >}}). My concern was that faster code generation was widening the gap between why a feature was requested and what eventually shipped. I thought GitHub already had most of the pieces needed to close that gap. Recruitr[^recruitr] became my test of that idea.

## From Markdown to Managed Workflows: Scaling Agent Collaboration Beyond One-to-One

When Recruitr first began, every plan and issue lived in a plain‑text Markdown file inside the repo. This setup made sense at the beginning as the files were next to the code, human‑friendly, and could be edited with normal Git workflows. The problem only appeared when I started running dozens of agents concurrently.

| Issue | Reality in 1 : 1 workflow | Reality with 20–50 agents |
|-------|--------------------------|---------------------------|
| **Ownership** | An agent can "claim" a file simply by editing it. | No built-in notion of ownership – two agents can read the same "in‑progress" line and start the same task in parallel, leading to duplicate work or lost updates. |
| **Dependencies** | Dependencies are written in prose and parsed manually by a single agent. | Each agent must re‑parse prose dependencies, which is error-prone (missing a link can cause orphaned tasks or deadlocks) and inefficient (spending thousands of tokens building a DAG out of text). |
| **State Visibility** | One person can eyeball the file to see what's happening. | Conversation history is scattered across files, chat logs, and PR comments - there is no single source of truth. |
| **Concurrency Control** | File locks aren’t an issue with a lone editor. | Multiple agents writing simultaneously create race conditions; Git’s merge conflict resolution becomes a bottleneck. |

At this point the bottleneck was no longer code generation but orchestration: preventing duplicate effort, ensuring that dependent tasks don’t start prematurely, and recovering gracefully when an agent fails.

I migrated all task information from Markdown files into GitHub Issues[^2] and mapped each native primitive to a specific role:

| Primitive | Purpose in Agent Workflow |
|-----------|--------------------------|
| **Labels** | Encode “ready”, “in‑progress”, “blocked”, etc. The agent can read labels to decide whether it can claim work. |
| **Comments** | Capture decisions, side‑track notes, and rationales. Anyone can review the comment thread. |
| **Issue Links / Dependencies** | Machine‑readable execution order; agents can automatically skip tasks that have unmet dependencies. |
| **Project Boards (Columns)** | Visually track ownership: an issue moves to a “claimed by X” column when an agent picks it up, and back to “open” if the claim fails. |
| **Pull‑Request Merges** | When a PR is merged, the corresponding issue is closed automatically—no manual cleanup required |

Every agent interacts with this state through the GitHub CLI, which ensures atomic updates and eliminates file locks altogether. With these primitives in place, scaling from a single human–agent pair to a full squad of 20–50 (or more) agents became straightforward.

## A task list cannot tell an agent what to do next

A single autonomous worker only needs a clear yes or no for the question “Can I start this work?”

The trick is separating two things:

| What | How we encode it | Why it matters |
|------|----------------|----------------|  
| Who should act next? | `ready-for-agent` / `ready-for-human` labels | Tells the system whether a human still needs to decide or an agent can claim the ticket. |  
| Where is the ticket in the workflow? | GitHub issue status: Open, In Progress, Done | Tracks actual progress so that later tasks can be unlocked when this one finishes. |  

I borrowed Matt Pocock’s simple state machine from his engineering‑skills workflow:

`ready‑for‑agent` – the ticket is fully specified; an agent may claim it.
`ready‑for‑human` – a decision or missing fact still blocks, so a human must intervene.

These two labels serve as readiness indicators: they answer “who” will act next. The GitHub issue status (Open → In Progress → Done) is the progress state that shows what has actually happened.

I made the mistake of sprinkling in dozens of labels around - runtime hints (`agent:claude`, `agent:codex`), priority tags, “needs‑review” markers, etc. - and had my pickup scripts treat every one of them as a hard filter. But the result meant that, with dozens of agents in the field, none ever saw anything ready; the system became effectively serial.

The lessons were simple:
1.  Keep state minimal – only two readiness labels (`ready‑for‑human` / `ready‑for‑agent`) plus the natural issue status.
2.  Make runtime preferences optional hints – tags like `agent:claude` suggest a preferred worker but do not gate eligibility.
3. Avoid treating “info needed” as a separate state – it’s already captured by `ready‑for‑human`. If you want an extra label for readability, name it needs-info, but don’t make the agent wait on it unless the human has actually resolved the issue.

Readiness labels tell who will act next; issue status tells what has happened so far. Keeping those two concepts separate—and stripping out unnecessary hard‑filters—turns a list of tasks into a clear, deterministic dispatcher for dozens of autonomous agents.

## The dependency graph had to become executable

The first GitHub Issues version stored dependencies in a `Blocked by` subheading inside of each issue - humans could read it, and GitHub linked the issue numbers, the agents still had to parse Markdown and make a separate API call for every blocker.

I replaced those sections with GitHub Issues' native dependency tracking. GitHub maintains both directions of the relationship: what an issue is blocked by and what it blocks. Agents already understand the issue model, and a small script can traverse the graph without interpreting prose. As a result, a planner agent reads every open issue through GraphQL and apply a compact rule before dispatching issues to worker agents:

1. Check if the issue is labeled `ready-for-agent`
2. Filter out blockers that are not yet closed

If both conditions are met, the issue can be dispatched to a worker agent.

## Ready work still needs an owner

Before dispatching an agent, the planner changes the issue's Project status to In Progress. That transition acts as a lightweight ownership lock—every other agent sees the status and skips the ticket. If the agent fails, times out, or is otherwise unable to finish its run, the coordinator rolls the issue back to Ready‑for‑Agent, making it available again.

On the local side, each claimed issue spawns its own branch (e.g., `agent/1234‑<summary>`) and a dedicated Git worktree. The isolated working tree and index guarantee that concurrent runs cannot interfere with one another’s file changes.

Engineering teams guard against collisions by assigning clear ownership on tickets. Agents need the same protection, but instead of relying on informal etiquette, the tooling itself enforces it. By embedding the claim in the issue’s state and the Git branch, we give agents a reliable, atomic lock that keeps parallel work from stepping on each other’s toes.

## Merge, not output, completes the transition

{{< diagram caption="Work is complete only after the implementing pull request merges." width="margin" >}}
```mermaid
stateDiagram-v2
    [*] --> HumanGate
    HumanGate --> ReadyForAgent: decision resolved
    ReadyForAgent --> InProgress: claimed
    InProgress --> PullRequest: verified change
    PullRequest --> Done: merged
    PullRequest --> InProgress: changes requested
    InProgress --> ReadyForAgent: claim released
```
{{< /diagram >}}

The state diagram shows that acceptance is an explicit event: creating a pull request does not unblock downstream work. Until that PR is merged, the change might still fail CI, receive review comments, or conflict with another branch. A dependency is considered cleared only when the upstream PR lands in the base branch – i.e., when the merge occurs.

Consequently, automation can only move through a graph in parallel up to the current “width”; it cannot traverse an entire chain of dependent issues while upstream merges are pending. Human merge decisions therefore remain a core part of the workflow.

## Key Takeaways

By mapping agent workflow primitives onto GitHub’s native constructs - labels for readiness, project columns for ownership, issue links for dependencies, and merges for acceptance - I built an orchestrated system that scales from one human–agent pair to 20+ agents without losing context or control.

A key insight from this experiment is that state must live outside the agent’s conversation. Once decisions are stored in a durable, queryable layer, agents can recover, pick up work, and run independently while humans retain authority over merge gates.

[^recruitr]: Recruitr is an AI recruiting system for candidates and employers. I built it as a side project where product, data, consent, and design choices give these workflows something real to push against.

[^2]: Nothing about this is limited to GitHub Issues. An analagous approach would work with any task‑tracking system you prefer (e.g.,Jira, Linear, Asana, etc.)