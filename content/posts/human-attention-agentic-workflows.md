+++
title = "Becoming an Executive Suite of One"
date = 2026-04-24T08:00:00-07:00
draft = false
description = "Agent execution scales more easily than human judgment. The hard part is choosing where to spend limited human attention, then turning each decision into a contract agents can execute."
tags = ["ai", "developer-workflows", "engineering", "agents"]
mermaid = true
+++

During a batch run on Recruitr,[^recruitr] an agent picked a human-gated issue, wrote a complete scope, and asked me to confirm it before moving to the next item. The brief looked finished. That was the problem. I stopped the run.

The agent had made the product decision while writing the scope. I had contributed no judgment to it. The queue moved faster because it skipped the step it was built to support.

Once I could run a dozen agents, keeping them busy was easy. Deciding which questions deserved my time was harder.

## Agent capacity scales; human attention does not

I could start a dozen coding agents at once. Each claimed an issue, worked in an isolated Git worktree, ran tests, and opened a pull request. Their work proceeded independently as long as the issues did not overlap.

Product decisions worked differently. Questions about retaining applicant evidence, matching-card claims, and MVP scope all came back to me. Three simultaneous decision sessions split one person's focus across three conversations.

## Turn the decision into an execution contract

Recruitr's coordinator handled the two queues differently. The diagram at right shows the sequence.

{{< diagram caption="One human decision becomes a contract that fans out into parallel agent work." width="margin" >}}
```mermaid
flowchart TB
    D1["`Highest-impact unresolved decision`"] --> H["One human decision"]
    H --> C["Explicit contract"]
    C --> A1["Agent task A"]
    C --> A2["Agent task B"]
    C --> A3["Agent task C"]
```
{{< /diagram >}}

Human decisions ran one at a time as intense grilling sessions between me and an agent. The agent asked one question at a time, challenged assumptions, and kept going until the open choice had a clear answer. Once that answer became a contract, agent work fanned out.

The labels on individual GitHub issues captured that transition. A `ready-for-human` issue still had an open choice that required a human decision. A `ready-for-agent` issue contained a decision specific enough for an agent to implement and verify. Agents could research the options and draft the resulting brief, but I made the consequential choice.

One Recruitr feature needed to explain why a job matched a candidate. The open choice had several options: let an LLM write plausible prose, derive an explanation from stored matching signals, or show no explanation at all. That choice belonged in the human session because it set the boundary for what the product was allowed to claim.

After grilling the options, I chose deterministic explanations built from observable signals. We turned that choice into an execution contract: generate no card reasoning with an LLM, keep scores separate from explanations, order reasons consistently, and show material unknowns as watchouts. The product decision was finished. An agent could implement the rules and tests without deciding the product again.

## Learning executive judgment

Human attention is still the constraint. We have limited time and capacity to make the product and technical decisions that matter. Anyone writing code with agents is becoming a chief product officer and chief technology officer at once, an executive suite of one directing a growing workforce of agents. That demands executive judgment about where to invest time and resources, a skill many of us have never practiced. We will need to build it as our agent teams grow from dozens to hundreds or thousands.

[^recruitr]: Recruitr is an AI recruiting system for candidates and employers. I built it as a side project where product, data, consent, and design choices give these workflows something real to push against.
