+++
title = "GitHub Became My Agent Operating System"
date = 2026-04-17T08:00:00-07:00
draft = false
description = "How GitHub Issues helped me coordinate dozens of coding agents without losing context or control."
tags = ["ai", "developer-workflows", "engineering", "agents"]
mermaid = true
+++

Recruitr[^recruitr] gave me a real product with enough moving parts to test ideas about AI-assisted development under load.

In February, I wrote about [context loss in AI-assisted development]({{< relref "posts/context-loss-ai-development" >}}). My concern was that faster code generation was widening the gap between why a feature was requested and what eventually shipped. I thought GitHub already had most of the pieces needed to close that gap. Recruitr became my test of that idea.

A Markdown file worked well when the workflow was mostly me and one agent. On Recruitr, I was running dozens of agents in parallel and wanted controls that could keep working if that grew to hundreds. It looked less like a solo coding workflow and more like managing a 20-to-50-person engineering team. At that point, code generation was not the bottleneck. I needed to keep two agents from taking the same issue, stop blocked work from starting and recover when a run failed.

Moving tasks into GitHub helped, but it did not settle those questions. A fresh agent still needed to know what was ready, which decision was current, who already owned the work, what blocked it and what event counted as done. I ended up building those answers into the tracker one failure at a time.

## Markdown works until coordination stops being local

Recruitr's first tracker stored plans and issues as Markdown under the repository. That was a reasonable place to start. The files were close to the code, easy for an agent to read and simple to change through normal Git workflows.

The weakness appeared when several sessions needed the same state. A file could describe a task, but it did not claim the task. A status line could say that work was in progress, but two agents could read the old value before either committed a change. A dependency written in prose still required each agent to parse it and check the referenced work. Conversation history was scattered between files, chat sessions and pull requests.

I moved the work into GitHub Issues and gave each native primitive a specific job:

- Labels recorded readiness.
- Comments preserved decisions.
- Native dependencies defined execution order.
- Project status recorded which work was claimed.
- Pull request merges closed the work they implemented.

Every agent could read and update the same state through the GitHub CLI.

The issue body still could not carry the whole story. One Recruitr issue asked for a second design pass on the job-queue filter bar. The body described the problem and constrained the work to visual changes. A later comment recorded three possible approaches, why a compact tool band was preferred, why a drawer would slow repeated filtering, how active filters should read and which mobile and accessibility states needed verification. The implementing pull request followed the selected approach.

That example changed the pickup workflow. Agents now read the full issue thread in chronological order before planning. A separate fidelity check compares the proposed plan with the body and every comment. Persistence helps only when the next agent knows which parts of the record govern the work.

## A task list cannot tell an agent what to do next

Agents need a deterministic answer to a basic question: may I start this work?

I started with the triage state model in [Matt Pocock's engineering skills workflow](https://github.com/mattpocock/skills): `ready-for-agent` means an issue is specified and can be handled without an active human conversation, while `ready-for-human` means a decision, missing fact or manual action still blocks autonomous work. I kept those readiness states separate from labels that describe the type of work or suggest an agent runtime.

| State | Meaning | Next transition |
| --- | --- | --- |
| Human gate | A decision or missing fact remains | A human resolves it |
| Ready for agent | The work is specified and unblocked | An agent claims it |
| In progress | One run owns the work | A pull request opens or the claim is released |
| Done | The implementing pull request merged | Dependent work may become ready |

Then I overcomplicated it. I added labels for triage state, work type and preferred runtime, and the pickup scripts treated too many of them as hard filters. Useful work existed, but agents reported that nothing was ready. With dozens of agents looking for work, every unnecessary filter reduced the parallelism I was trying to create.

I simplified the rules. Readiness determines whether work may begin. `needs-info` stops pickup. Runtime labels such as `agent:claude` and `agent:codex` are preferences, not eligibility checks. Labels work best when they describe state; they become a bottleneck when they try to encode the entire scheduler.

## The dependency graph had to become executable

The first GitHub version stored dependencies in a `Blocked by` section inside each issue. Humans could read it, and GitHub linked the issue numbers. The agents still had to parse Markdown and make a separate API call for every blocker. Worse, the selection query only considered issues already present on the Project board. It silently missed two ready pieces of work: capturing ATS screening questions and rendering a resume PDF.

I replaced those sections with GitHub Issues' native dependency tracking. GitHub maintains both directions of the relationship: what an issue is blocked by and what it blocks. Agents already understand the issue model, and a small script can traverse the graph without interpreting prose.

The planner now reads every open issue through GraphQL and applies a compact rule:

```js
const qualifies =
  labels.has("ready-for-agent") &&
  !labels.has("needs-info");

const openBlockers = issue.blockedBy.nodes
  .filter((blocker) => blocker.state !== "CLOSED");

if (qualifies && openBlockers.length === 0) {
  dispatchable.push(issue);
}
```

Once the dependency lived in GitHub's data model, the planner no longer had to interpret prose. It could dispatch an issue when every blocker was closed and refuse it when even one remained open.

The first migration converted 12 dependency relationships. A later bug showed that structured dependencies were only half the answer: the GraphQL query was still rooted in one milestone, so milestone-less work remained invisible. That query omitted work on eligibility onboarding and empty-queue observability. The planner now pages through every open issue and uses labels and dependency state as the source of truth. Milestones and board views narrow what a human wants to see; they no longer decide whether work exists.

The dependency chain at right shows one completed Recruitr path.

{{< diagram caption="Submission work remains blocked until packet, PDF, and screening dependencies clear." width="margin" >}}
```mermaid
flowchart TB
    Packet["Application packet generator"] --> PDF["Render resume PDF"]
    Screening["Capture screening questions"] --> Submit["Submission capability"]
    Packet --> Submit
    PDF --> Submit
```
{{< /diagram >}}

The submission agent could not begin until the packet, PDF and screening-question work had cleared. No agent needed to reconstruct that sequence from a planning document because the dependency graph made the order explicit.

## Ready work still needs an owner

Finding ready work was only half the problem. Before dispatching an agent, the coordinator changes the issue's Project status to In Progress. That status is a claim, a short-lived ownership lock that tells every other agent to skip the issue. If the run cannot finish, the coordinator releases it. Without that transition, two agents can select the same issue and discover the collision only when their pull requests overlap.

Each claimed issue receives its own branch and Git worktree, which gives the agent an isolated working tree and index.

I learned the boundary of that isolation through lost work. During one follow-up pass, I sent a second agent to fix a pull request while an earlier agent was still editing the same branch and worktree. The agents raced. One run stashed or discarded the other's uncommitted changes. The pushed history survived, but the in-flight work and one agent run were lost.

After that incident, I allowed agents to run in parallel only across separate branches and worktrees. Work on the same branch runs sequentially. More agents do not create safe parallelism when they share a working copy.

Engineering teams define ownership boundaries because capable people can still collide. Agents need the same boundary, enforced by the tools they use rather than remembered as etiquette.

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

The transition model at right makes the acceptance event explicit. An agent opening a pull request does not make its dependent work safe to start. The change may fail CI, receive review comments or conflict with another branch. Recruitr clears a dependency only after the blocking issue closes, which happens when its pull request merges.

This limits how far automation can move through the graph. Agents can process the current width in parallel, but they cannot run through a chain of dependent issues while upstream pull requests await acceptance. Human merge decisions remain part of the operating model.

A query over one seven-day stretch found 178 merged Recruitr pull requests; 119 of them explicitly closed tracked issues. I treat those numbers as evidence that the coordination rules operated under load. They do not prove that the rules caused the output, that every pull request had equal value or that every run followed the final version of the process.

## What this system still does not solve

GitHub provides the shared state layer for this project. Agent skills define the operating policy. Worktrees isolate changes. Tests and CI verify them. Humans make product decisions and accept the merges. Another tracker, or a purpose-built database, could support the same model if it offered durable decision history, queryable readiness, dependency edges, claims and an acceptance event.

The GitHub implementation also has costs. Projects v2 and GraphQL introduce vendor-specific APIs, token scopes and field identifiers. A claim can drift when an agent crashes before releasing it. A full issue thread can preserve contradictory decisions as easily as correct ones. The fidelity check can flag a conflict, but it cannot decide what the product should do.

Recruitr is private, so readers cannot inspect its issues. I have reproduced the relevant evidence here instead: the state model, the dependency rule, the completed chain and the same-branch failure. Private links would make the article look sourced without making it verifiable.

Moving important state out of agent conversations made each new session easier to recover. An agent could find the current decisions, identify ready work, reserve one issue and see exactly what would count as done.

For Recruitr, GitHub became the place where every agent could recover and change the same state. I could build that system with another tracker, but I would keep the same rules: decisions outlive sessions, one run owns each issue, dependencies are machine-readable and only a merge clears a blocker.

[^recruitr]: Recruitr is an AI recruiting system for candidates and employers. I built it as a side project where product, data, consent, and design choices give these workflows something real to push against.
