# Prototype outline: Human attention is the bottleneck

Status: approved by the author on 2026-07-10 after inline review

## Audience and objective

Audience: experienced engineers and engineering managers using coding agents.

Objective: show that agent execution can scale faster than human attention, so
the workflow must spend human judgment on the decisions with the most downstream
leverage.

Desired action: identify where human attention can change direction, reduce
risk, or stop unnecessary work. Turn those decisions into explicit contracts,
then let agents execute without further supervision.

## Title

**Human Attention Is the Bottleneck**

Alternatives:

1. **Spend Human Attention Where Agents Cannot**
2. **The Scarce Resource in Agentic Workflows**

## Description

Agent execution scales more easily than human judgment. The hard part is
spending limited human attention on the decisions with the most downstream
leverage—without reducing the human to a rubber stamp.

## Thesis

The limiting resource in an agentic workflow is human attention. Agents can
work in parallel, but consequential decisions still compete for one accountable
person's focus. A useful workflow therefore selects the highest-leverage human
decision, resolves one such decision at a time, and turns the result into a
testable contract that many agents can execute in parallel.

> Spend human attention on consequential ambiguity. Spend agent capacity on
> execution after that ambiguity is resolved.

Recruitr is the case study, not the scope of the claim.

## Reader promise

The article will show how to allocate scarce human attention, convert a decision
into agent-ready work, and detect when automation has optimized the judgment out
of the process.

## Outline

Target length: 1,500 to 1,800 words.

### 1. Agent capacity scales; human attention does not

- Parallel agents made execution cheaper, but every unresolved product choice
  still returned to one person.
- Running several human-decision sessions at once did not create parallel
  judgment; it fragmented the same attention.
- Recruitr responded with a sequential queue for human decisions and a parallel
  queue for agent execution.

Point: the shape of the workflow should reflect its scarce resource.

### 2. Spend attention where it changes the most work

- Recruitr used dependency edges to prefer upstream decisions with the most
  downstream reach.
- The method was a practical heuristic, not a proven optimal critical path.
- A valuable decision could also remove work: direct application-packet editing
  was rejected for the MVP rather than converted into another agent task.

Public artifact: a small dependency graph showing one human decision unblocking
several implementation tasks, plus an outcome fork: implement, split, defer, or
reject.

Point: human attention is best spent where a decision changes scope, risk, or
many downstream tasks.

### 3. Turn the decision into an execution contract

- Recruitr separated unresolved human decisions from fully specified,
  agent-ready work.
- Deterministic card reasoning is the clean example: the human settled what the
  product could claim; the agent encoded that boundary in rules and tests.
- The Evidence Probe sequence shows why order matters: run-scoped use was
  decided before durable memory and consent.

Public artifact: unresolved choice → bounded decision → executable tests.

Point: the human should settle consequential ambiguity, not supervise every
implementation step.

### 4. Do not optimize the human out of the gate

- During a batch run, an agent skipped the discussion, wrote the scope, and
  asked the human to approve it.
- The artifact looked complete, but the scarce human attention had never been
  applied to the decision.
- The fix required live questions and made clear that choosing an issue is not
  approving its scope.

Point: a polished brief can conceal the absence of human judgment. The measure
of a gate is not whether approval was recorded, but whether attention changed
the outcome.

### 5. The bottleneck remains

- Sequential human decisions create queueing latency and a single point of
  delay.
- Recruitr did not retain scorecards proving that its selected decision was
  always the highest-leverage one.
- The evidence shows traceable handoffs and outcomes, not causal improvements in
  speed, quality, or throughput.
- Agents can frame options and draft contracts, so meaningful human ownership
  cannot be inferred from the artifact alone.

Point: rank unresolved decisions by how much work they affect, handle the most
important one first, and give the result to agents to execute.

## Closing

Adding agents increases execution capacity. It does not increase the amount of
accountable judgment available. The workflow scales only when it directs human
attention to the few decisions that shape the most work, then lets agents carry
those decisions forward.

## Approval decisions

1. **Human Attention Is the Bottleneck** as the title.
2. The generic attention-allocation thesis, with Recruitr as evidence.
3. The five-section arc and 1,500-to-1,800-word target.
4. The critical-path heuristic and rubber-stamp failure as the central examples.
5. The April 24, 2026 publication date fixed by the series cadence.
