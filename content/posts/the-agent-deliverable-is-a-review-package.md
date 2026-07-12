+++
title = "Make Agent Pull Requests Cheap to Review"
date = 2026-05-22T08:00:00-07:00
draft = false
description = "Agent output scales faster than human attention. Preserve the decision trail, challenge the diff, package the evidence, and make the agent own the pull request through merge."
tags = ["ai", "developer-workflows", "engineering", "agents"]
+++

Reviewing agent-generated pull requests is hard because they arrive quickly and in volume. An agent can produce another substantial diff before a human finishes reviewing the last one, but human attention does not scale with that output. If each pull request makes the reviewer reconstruct the product decision, inspect avoidable complexity, reproduce the interface, and babysit CI, then faster implementation has simply moved the bottleneck downstream.

I want an implementation agent to deliver a review package, not merely a branch with working code. The workflow I use on Recruitr[^recruitr] has five named phases:

1. **Preserve the decision trail.** Give the agent the complete record of what was decided.
2. **Check faithfulness.** Confirm that the proposed plan matches that record before implementation begins.
3. **Implement and challenge the diff.** Build and verify the change, simplify it, and have a fresh agent review it.
4. **Assemble the review package.** Explain the change as a coherent story and include evidence for its riskiest claims.
5. **The agent owns the pull request through merge.** It keeps responsibility for CI, comments, conflicts, and the final state of the ticket.

These phases put the expensive human review at the end of a sequence designed to remove work that an agent can do first.

## 1. Preserve the decision trail

The issue body is rarely the whole assignment, which is normal in an actual company. A Jira or Linear ticket may start the record, but the real decision trail spreads across comments, Slack threads, design reviews, and sometimes a separate specification. On Recruitr, most of that context lives in GitHub issues and their comments. Those comments often matter most because they record questions, rejected options, revised constraints, and decisions made after the issue was opened.

The implementation agent reads that record in order before it proposes a plan. This running documentation gives the agent the same decision trail a person would need to understand the work. Without it, a polished plan can faithfully implement an obsolete version of the ticket.

## 2. Check faithfulness

Before implementation, a separate agent compares the proposed plan with the issue thread and any specification. Its narrow question is whether the plan faithfully carries every material decision into the work. It either passes the plan or points to a requirement the plan drops, contradicts, or invents. Product direction stays with the human conversation; the faithfulness agent checks that the implementation agent understood the resulting decision.

This is alignment before execution. [Matt Pocock's engineering skills](https://github.com/mattpocock/skills) apply a similar Spec axis during code review by asking whether a diff faithfully implements its originating issue or specification. I use that check earlier as well, when correcting a plan is cheap and no code needs to be unwound.

## 3. Implement and challenge the diff

The implementation itself follows the usual loop: change the code, run focused tests while working, run the full checks at the end, and verify the behavior at the relevant seam. I use [Matt Pocock's `implement` and `code-review` skills](https://github.com/mattpocock/skills) for most of that procedure, so the important addition here is what happens before the branch asks for human attention.

First, a simplification pass looks for avoidable complexity in the changed code. Then an independent review agent examines the complete branch diff against both the repository's standards and the originating decision trail. A fresh agent can question an abstraction or notice scope drift without carrying the implementation agent's attachment to its chosen approach.

## 4. Assemble the review package

The pull request should tell the story of the change from the user's perspective: what problem existed, what decision shaped the solution, what behavior changed, how the agent verified it, and where the reviewer should look closely. A chronological dump of files and commands is less useful than a narrative that explains why the diff has its current shape.

Visible changes need visible evidence. Recruitr commits screenshots on the feature branch and embeds them in the pull request, which keeps each image versioned beside the code it represents. When a still image cannot show the behavior, the agent records a GIF instead. The best artifact shows the state most likely to prove or disprove the summary.

## 5. The agent owns the pull request through merge

Opening the pull request starts the agent's next phase of work. The agent remains responsible for CI failures, review comments, requested changes, merge conflicts, and the pull request's final state. When a check fails, it investigates, changes the code, reruns the relevant verification, and updates the branch. When a reviewer comments, it either fixes the issue or responds with a concrete explanation. When `main` moves, it resolves the conflict and verifies the combined result. The agent owns the ticket until the pull request merges or closes, because producing a submission is not the same as completing the work.

## Keep the package proportional to the risk

A review package can become ceremony if every pull request contains a long summary, exhaustive test output, and screenshots added only because a template requested them. A narrow backend correction may need one paragraph and the exact tests run. A responsive redesign needs desktop and mobile evidence. A data migration needs integrity and rollback evidence. The structure stays predictable, but the contents should follow the risk.

The human still makes the merge decision. The agent's job is to preserve the reasoning, challenge its own work, present the evidence that matters, and remain attached until that decision has been carried through. That is how increased agent output can reduce the cost of review instead of consuming even more of the attention it was supposed to save.

[^recruitr]: Recruitr is an AI recruiting system for candidates and employers. I built it as a side project where product, data, consent, and design choices give these workflows something real to push against.
