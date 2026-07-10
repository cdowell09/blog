# Prototype outline: GitHub became my agent operating system

Status: approved by the author on 2026-07-10 after inline review

This is a rough editorial prototype. Its job is to settle the article's claim,
shape, evidence, and limitations before prose is drafted.

## Audience, objective, and desired action

Audience: experienced engineers and engineering managers evaluating practical
judgment around AI-assisted development.

Objective: show how Recruitr's coordination workflow evolved as the work moved
from one human and one agent toward the coordination demands of many concurrent
agents, including the failures that forced each mechanism to exist.

Desired action: the reader should inspect their own agent workflow as they would
the operating model of a 20-to-50-person engineering team. They should ask which
state outlives a session, how work is claimed, what makes a dependency ready,
and where human acceptance remains mandatory.

## Recommended title

**GitHub Became My Agent Operating System**

The first-person construction makes this a case study rather than a universal
claim. The article must bound the operating-system metaphor in the opening and
again in the limitations section.

Alternatives:

1. **What It Took to Make GitHub Coordinate Coding Agents**
2. **The Shared State My Coding Agents Were Missing**
3. **Building a Control Plane for Coding Agents in GitHub**

## Recommended description

While building Recruitr, I found that coordinating many coding agents required
the same durable state, ownership rules, and dependency controls I would expect
on a larger engineering team.

## Recommended publication metadata

```toml
title = "GitHub Became My Agent Operating System"
date = 2026-04-17T08:00:00-07:00
draft = true
description = "While building Recruitr, I found that coordinating many coding agents required the same durable state, ownership rules, and dependency controls I would expect on a larger engineering team."
tags = ["ai", "developer-workflows", "engineering", "agents"]
mermaid = true
```

The April 17 date follows the weekly editorial cadence fixed in the Wayfinder
map. Recruitr's private history remains the internal evidence base; the public
post will reproduce the relevant artifacts rather than depend on repository
access.

## Thesis

GitHub became Recruitr's agent operating system only after it became the shared
state machine for the work: issue threads held decision memory, labels
represented readiness, native dependencies defined the frontier, board status
acted as a claim lock, worktrees isolated execution, and merge closed the loop.

The transferable principle is narrower than the title: agents can work
independently only when the state they coordinate through is more durable,
structured, and auditable than any one agent session.

Markdown and chat can work when one developer coordinates with one agent. The
process changes when the goal is to support tens or hundreds of concurrent agent
runs. At that scale, the coordination problem resembles running a 20-to-50-
person engineering team: ownership, dependencies, acceptance, and recovery
matter as much as code generation.

## Reader promise

This article will show the actual progression from a local Markdown tracker to a
recoverable multi-agent workflow built to scale beyond one human-agent pair. It
will include the missed work, lost in-flight changes, over-rigid routing, and
stale-context problems that changed the design. It will not claim that GitHub
made the agents autonomous or caused the project's delivery rate.

## Opening

Working idea:

Recruitr is an AI recruiting system for candidates and employers. This article
is not a pitch for it. Recruitr was a fun side project where I could test ideas
about AI-assisted development against a real product with enough moving parts to
make the workflow matter.

In February, I wrote that AI-assisted development was widening the gap between
why a feature was requested and what eventually shipped. I thought GitHub
already had most of the primitives needed to close that gap. Recruitr became my
test of that idea.

Markdown worked well when the workflow was mostly me and one agent. It stopped
being enough once I started designing for many agents working at the same time.
The controls began to look less like a solo-developer checklist and more like
the operating model for a 20-to-50-person engineering team. A fresh agent needed
to know what was ready, which decision was current, who already owned the work,
what blocked it, and what event counted as done. I ended up building those
answers into the tracker one failure at a time.

Opening evidence:

- Link lightly to the existing Context Loss post.
- Explain briefly why local Markdown was sufficient for one human-agent pair but
  could not coordinate many independently running agents.
- State early that GitHub is the shared-state substrate, while skills, tests,
  CI, worktrees, and human review remain separate layers.

## Evidence arc and rough outline

Target length: 2,000 to 2,400 words.

### 1. Markdown works until coordination stops being local

Purpose: establish why the one-human/one-agent workflow did not scale to many
independent agents, even though Markdown remained useful for local context.

Evidence:

- May 26 migration from `.scratch/` files to GitHub Issues.
- Triage state moved from file text to labels; discussion moved to issue
  comments.
- Filter-bar redesign as the concrete traceability example: the issue body held
  the problem, the maintainer comment preserved three design approaches and the
  selected one, and the implementing PR named the selected approach.
- Later corrections required reading comments oldest-to-newest and running a
  fidelity reader before implementation.

Point to land: persistence is necessary, but unstructured persistence still
requires every agent to reconstruct the workflow.

### 2. A task list cannot tell an agent what to do next

Purpose: introduce readiness as explicit state.

Evidence:

- `ready-for-human` and `ready-for-agent` separate decision work from
  autonomous implementation.
- Type labels and agent-routing labels are orthogonal to readiness.
- Agent routing originally behaved as a hard constraint and later became a
  preference after it excluded usable work.

Public artifact:

| State | Meaning | Next transition |
| --- | --- | --- |
| Human gate | A decision or missing information remains | Human resolves it |
| Ready for agent | Specified and unblocked | Agent claims it |
| In progress | Claimed by one run | PR opened or claim released |
| Done | Implementing PR merged | Dependents may become ready |

Point to land: readiness is a property of the work, while runtime routing is a
scheduling preference.

### 3. The dependency graph had to become executable

Purpose: show the transition from human-readable references to machine-readable
coordination.

Evidence:

- The first GitHub version parsed `## Blocked by` Markdown and performed N+1
  blocker lookups.
- Off-board ready issues 76 and 92 were silently missed.
- Native dependency work migrated 12 edges and made one GraphQL plan return the
  blocked and dispatchable sets.
- A second planner bug hid milestone-less work, including issues 87, 151, and
  152, until the query paged through every open issue.

Public visual:

```mermaid
flowchart LR
    Packet["Application packet generator"] --> PDF["Render resume PDF"]
    Screening["Capture screening questions"] --> Submit["Submission capability"]
    Packet --> Submit
    PDF --> Submit
```

Public code excerpt: the small classification rule that requires
`ready-for-agent`, excludes `needs-info`, and checks that every blocker is
closed.

Point to land: GitHub Issues already gives agents a familiar native dependency
graph. A small script can deterministically walk that graph, dispatch work whose
blockers are closed, and refuse work that is not ready.

### 4. Claims are part of correctness

Purpose: explain why concurrency control belongs in the workflow rather than in
agent etiquette.

Evidence:

- Board status acts as the claim lock.
- Every issue gets an isolated worktree and branch.
- A real follow-up run put two agents on one branch; one stashed or discarded
  the other's uncommitted work.
- The corrected rule permits parallelism across branches and requires strict
  serialization within a branch.

Public artifact: a short failure card with four fields: assumption, incident,
loss, new invariant.

Point to land: adding agents does not create safe parallelism by itself. Two
agents sharing one branch can overwrite in-flight work; agents on separate
branches and worktrees can proceed independently.

### 5. Merge, not output, completes the transition

Purpose: bound autonomy and show how the state machine closes.

Evidence:

- An opened PR does not satisfy a dependency.
- `Closes` links merge acceptance to issue closure and board completion.
- Human merge is the boundary between one graph layer and the next.
- Parallel execution increases the width processed at once but cannot advance
  through dependency depth without accepted merges.

Public visual:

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

Point to land: agent completion is a proposal; integration acceptance is the
state transition.

### 6. What this system still does not solve

Purpose: demonstrate judgment and prevent the title from overclaiming.

Counterargument: GitHub is replaceable. Linear, Jira, a database, or a carefully
designed file-based system could provide the same properties. The design depends
on durable decision history, queryable readiness, dependency edges, claims,
isolation, and an acceptance event, not on GitHub branding.

Limitations to state directly:

- Recruitr is private, so the public article must reproduce decisive evidence
  rather than rely on links reviewers cannot open.
- GitHub Projects and GraphQL introduce vendor-specific APIs, token scopes, and
  field identifiers.
- Claims can drift if an agent crashes without releasing its state.
- A full comment thread can preserve contradictory or stale decisions; the
  fidelity gate detects conflicts but cannot decide product intent.
- The seven-day operating sample contains 178 merged PRs, 119 of which closed
  tracked issues. This shows that the workflow was exercised under load. It
  does not prove causation, quality, or that every PR followed the final rules.

Point to land: the workflow reduces ambiguous coordination; it does not replace
engineering judgment or human accountability.

## Closing

Return to the traceability problem from the opening. The practical improvement
was not asking agents to remember more. It was moving the important state out of
their conversations.

Proposed final idea:

Agents can work independently only when the state they coordinate through is
more durable, structured, and auditable than any one agent session. GitHub is
where I built that state for Recruitr. The exact tool matters less than the
invariants it enforces.

## Evidence to reproduce inside the public post

Because Recruitr is private, the post should include these artifacts directly:

1. The four-state readiness table.
2. The dependency planner's qualification rule.
3. The completed application-submission dependency graph.
4. The same-branch race failure card.
5. The issue-comment-to-PR traceability example, summarized without requiring
   repository access.

Private links can remain in source notes, but none should carry a public claim.

## Claims and language to avoid

- Do not claim GitHub made the agents autonomous.
- Do not attribute 178 merged PRs to this workflow.
- Do not describe agent-routing labels as reliable model capability judgments.
- Do not imply that parallel agents can drain a dependency chain without human
  merge decisions.
- Do not imply that storing decisions prevents context loss by itself.
- Use "agent operating system" as a bounded title metaphor, not as a newly
  invented technical category.

## Approval decisions

The author needs to approve or revise:

1. The recommended title and bounded operating-system metaphor.
2. The April 17 publication date fixed by the series cadence.
3. The thesis and reader promise.
4. The six-section evidence arc.
5. Reproducing private evidence directly in the public article.
6. The restrained use of the seven-day throughput sample.
