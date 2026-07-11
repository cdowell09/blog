# Evidence dossier: Separating human decisions from agent-ready work

Date: 2026-07-10

## Research question

Which concrete Recruitr artifacts and outcomes show the value and limits of
separating human decision gates from agent-ready work, selecting the
highest-leverage human gate on the critical path, and keeping one human's queue
sequential?

## Recommended thesis

Recruitr got more leverage from agents when it treated human judgment and agent
execution as two different kinds of work connected by an explicit handoff. The
human did not need to author every implementation plan; they needed to settle
the consequential product boundary, reject unsafe or unnecessary directions,
and leave a specific, testable contract. Once that contract existed, an agent
could implement and verify it independently.

The strongest Recruitr evidence is not the workflow documentation by itself. It
is the set of traceable transitions from a human-gated issue, through a recorded
decision and a `ready-for-agent` brief, to a merged implementation with tests
and artifacts. The evidence also establishes an important limit: optimizing a
human queue for throughput can erase the very judgment the queue exists to
capture. Recruitr's batch flow once skipped the grill and asked the human to
rubber-stamp an agent-written scope; the workflow had to be corrected explicitly.

This warrants a portfolio case study about designing a decision-to-execution
interface. It does not warrant a claim that Recruitr found an objectively
optimal critical path, that every `ready-for-agent` brief was good, or that the
workflow caused the project's delivery rate.

## Executive answer

Recruitr's evidence supports five conclusions:

1. `ready-for-human` and `ready-for-agent` became different workflow states,
   not different kinds of implementers. Most human-gated work meant “a person
   must decide or specify this,” while agent-ready meant the decision had become
   an autonomous, testable implementation contract.
2. The single-gate selector was designed to choose by downstream leverage over
   GitHub-native dependencies, prefer the upstream human root, and allow a
   human decision to clear while agent prerequisites were still in flight.
3. Real issues show the boundary working: deterministic card reasoning, the Job
   Family Universe, and resume PDF styles each moved from an unresolved product
   choice to a concrete brief and then to a tested merged implementation.
4. A two-gate Evidence Probe sequence shows why one human's queue is sequential:
   the run-scoped evidence decision was settled before the durable-memory
   decision, and the downstream implementations preserved that boundary.
5. The model is fallible. A live batch run skipped the required grill, and a
   separate direct-editing issue was eventually rejected rather than built.
   Human gates improve the chance that agents execute the right contract; they
   do not make the contract automatically correct.

## Evidence

### 1. Recruitr made the handoff a typed state transition

The repository's canonical label contract says `ready-for-human` covers work
blocked on a human decision/spec as well as rare genuinely human-only work,
whereas `ready-for-agent` means fully specified and ready for autonomous work.
It also states that agent-doability is encoded by triage state, not by a feature
type. This is the central separation: the same issue can graduate from a human
decision gate into agent work without changing what product outcome it seeks.

Primary sources:

- [Triage-state definitions](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/triage-labels.md#L5-L15)
- [Agent-doability is a state, not a type](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/triage-labels.md#L17-L25)

This distinction was learned, not present from the start. The first
`pick-up-human-task` pull request says the existing agent picker consumed
`ready-for-agent` issues but nothing systematically produced them without a
person manually choosing what to clarify. Its follow-up corrected documentation
that had defined `ready-for-human` too narrowly as human implementation. The
current workflow instead targets `ready-for-agent` for almost everything and
keeps genuine human-build work as an explicit exception.

Primary sources:

- [Add the single human-gate picker](https://github.com/cdowell09/recruitr/pull/82)
- [Correct the overloaded `ready-for-human` definition](https://github.com/cdowell09/recruitr/pull/83)
- [Target state and genuine human-build exception](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-human-task/SKILL.md#L130-L138)

The handoff is deliberately narrow. The human-gate skill leaves the issue in
board status `Todo`; it changes the specification and triage label, while the
agent picker owns the later claim and `In Progress` transition. That separation
prevents “the decision is made” from being confused with “implementation has
started.”

Primary source:

- [Human-gate handoff and board-status boundary](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-human-task/SKILL.md#L132-L146)

### 2. Selection was based on leverage, not queue order

The single-gate workflow defines a candidate as an open `Todo` issue whose
triage state still needs a human. It excludes agent-ready, rejected, in-progress,
and completed work. It then reads GitHub-native dependency edges in both
directions and selects by how much open MVP work the gate transitively unblocks.
If one human gate blocks another, the upstream human gate is the real root. An
agent or in-flight prerequisite does not disqualify a high-leverage human gate,
because settling the downstream decision early still removes future critical-
path latency.

Primary sources:

- [Human-gate candidate definition](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-human-task/SKILL.md#L24-L34)
- [Live candidate query and drift check](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-human-task/SKILL.md#L78-L100)
- [Critical-path leverage and root-selection rules](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-human-task/SKILL.md#L102-L124)

This is a useful design choice, but the repository does not preserve a
machine-readable log of every candidate score and rejected alternative. The
available primary sources prove the selection policy and individual gate
outcomes; they do not prove that a selected gate was mathematically optimal or
that another ordering would have delivered less value.

### 3. Deterministic card reasoning shows a clean decision-to-code boundary

The card-reasoning issue began as a human question: should `whyItFits` and
`watchouts` come from stored matching signals, LLM prose, or another method? The
resolution comment records the consequential choice: deterministic templates
over observable stored signals, no LLM-generated card prose, bounded claims,
separate scores, stable ordering, and material unknowns shown as watchouts. The
accepted ADR preserves the same product boundary close to the code.

Primary sources:

- [Human-gated card-reasoning issue](https://github.com/cdowell09/recruitr/issues/186)
- [Decision and agent brief](https://github.com/cdowell09/recruitr/issues/186#issuecomment-4585540149)
- [Accepted deterministic-reasoning contract](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/adr/0005-deterministic-card-reasoning.md#L1-L38)

The downstream agent implementation changed the matching rules and tests rather
than reopening the product question. Its pull request reports a passing build,
lint, typecheck, full test suite, focused domain tests, and browser verification;
the merged change closed the human-gated issue. This is the strongest compact
example of the intended boundary: the human chose what Recruitr may claim, and
the agent encoded that judgment as deterministic behavior.

Primary source:

- [Implement deterministic card reasoning](https://github.com/cdowell09/recruitr/pull/222)

### 4. The Job Family Universe shows a gate turning ambiguity into an interface

The Job Family Universe issue was explicitly human-gated because open-vocabulary
career targeting raised product and data-governance choices: canonical grain,
source authority, aliases, redirects, unknown terms, and whether the registry
would become a closed enum. The agent brief records the selected boundary:
database-backed concepts, O*NET-SOC as the verified grain, Recruitr overlays,
first-class aliases and redirects, and unknown candidate concepts that remain
usable.

Primary sources:

- [Job Family Universe decision issue](https://github.com/cdowell09/recruitr/issues/215)
- [Resolved agent brief](https://github.com/cdowell09/recruitr/issues/215#issuecomment-4585698939)
- [Accepted registry decision](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/adr/0005-job-family-universe.md#L11-L28)

The merged implementation followed that contract across database tables,
domain helpers, API persistence, candidate raw-label preservation, suggestions,
and matching aliases. Its PR lists focused and full-suite verification and
closed the issue. The useful lesson is that the human artifact was not a vague
approval; it established invariants an agent could test across several layers.

Primary source:

- [Implement the Job Family Universe](https://github.com/cdowell09/recruitr/pull/230)

### 5. Resume PDF styles show a human artifact before implementation

The resume-style issue began at `ready-for-human` because “three production-
quality styles” was a visual and product judgment, not an implementation-ready
requirement. Its human-gate work named Standard, Editorial, and Technical,
limited variation to presentation rather than content, preserved single-column
parseability, and produced comparison mockups. A dedicated design PR referenced
rather than closed the issue, making the concepts an intermediate decision
artifact instead of pretending the destination had shipped.

Primary sources:

- [Human-gated resume-style issue and design record](https://github.com/cdowell09/recruitr/issues/221)
- [Implementation brief](https://github.com/cdowell09/recruitr/issues/221#issuecomment-4585691148)
- [Concept-artifact comment](https://github.com/cdowell09/recruitr/issues/221#issuecomment-4585714880)
- [Define resume PDF styles without closing implementation](https://github.com/cdowell09/recruitr/pull/225)

The following implementation PR added the preference through contracts, API,
settings UI, rendering, and revision behavior; checked in sample PDFs/PNGs; and
reported lint, typecheck, tests, build, browser verification, and an issue-
fidelity pass. Current tests still encode defaulting, determinism, distinct
output, exact source wording, no fabricated content, and parseability across all
three styles.

Primary sources:

- [Implement selectable resume PDF styles](https://github.com/cdowell09/recruitr/pull/237)
- [Current style contract tests](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/packages/domain/src/applications/resume-pdf.test.ts#L183-L234)

This example makes the division legible to a portfolio reader: a human supplied
the evaluative reference and non-negotiable constraints; the agent supplied the
cross-layer implementation and executable proof.

### 6. One human's queue was designed as a sequential bottleneck

Recruitr's many-gate coordinator explicitly mirrors parallel agent execution
with one inversion: human gates remain sequential. The documented rationale is
not that humans are slow. It is that every decision funnels through one person,
so parallel grilling sessions compete for the same attention and cannot yield
independent decisions. The coordinator's only promised leverage is lower restart
friction: maintain one roots-first queue, re-derive it after each gate, and let
the human spend attention on the decision rather than repeatedly selecting work.

Primary sources:

- [Sequential human-queue constraint](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-human-board/SKILL.md#L8-L22)
- [Re-derive and clear one gate at a time](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-human-board/SKILL.md#L66-L84)
- [Add the sequential coordinator](https://github.com/cdowell09/recruitr/pull/236)

The Evidence Probe issues provide a concrete adjacent pair. The first gate
settled how job-specific missing evidence may be asked for and used only within
one Application Run. Its resolution explicitly deferred durable Profile Memory
promotion to the second gate. The second then decided opt-in persistence,
separate future-use permissions, provenance, conflict handling, and suppression
of duplicate future probes. The resolution comments were posted 37 minutes
apart on May 31, 2026, in upstream-to-downstream order.

Primary sources:

- [Run-scoped Evidence Probe decision](https://github.com/cdowell09/recruitr/issues/227#issuecomment-4587073707)
- [Durable Sourced Profile Fact decision](https://github.com/cdowell09/recruitr/issues/228#issuecomment-4587167343)

Their implementations preserved the boundary. The first PR added run-scoped
probe records and explicitly excluded durable memory; the second added opt-in,
user-approved Sourced Profile Facts and reported tests for eligibility,
conflicts, provenance, future-probe suppression, and narrower refinements.

Primary sources:

- [Implement run-scoped Evidence Probes](https://github.com/cdowell09/recruitr/pull/268)
- [Implement durable Sourced Profile Facts](https://github.com/cdowell09/recruitr/pull/275)

This sequence is evidence that sequential human decisions can create cleaner
downstream seams. It is not proof that a static queue order caused the eventual
quality: both implementations merged later, and the available record does not
capture the human's full attention cost or alternatives considered in real time.

### 7. The batch flow failed by optimizing away the human

The most important counterexample is preserved in the corrective PR. During a
batch human-task run, the agent skipped the grill, presented a finished scope,
and asked the user only to confirm it before moving to the next issue. The user
called out the skipped grill. The repository's diagnosis was precise: that
pattern makes the human rubber-stamp an agent decision and defeats the reason
the issue was human-gated.

Primary source:

- [Require the grill after an observed rubber-stamp failure](https://github.com/cdowell09/recruitr/pull/240)

The fix added three guards: delegated grilling must proceed one question at a
time, confirming which issue to work is not confirmation of its scope, and
batch momentum must never short-circuit the decision into an agent brief. These
rules remain in the current coordinator.

Primary source:

- [Current skip-the-grill guard](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-human-board/SKILL.md#L70-L83)
- [Current red flags and common mistakes](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-human-board/SKILL.md#L102-L125)

This failure should be central to the article. It turns “keep the human in the
loop” from a slogan into an operational distinction: a confirmation click is
not human judgment if the agent has already selected and framed every material
choice.

### 8. A human gate can remove work instead of feeding the agent queue

The application-packet editing issue is useful counterevidence to a simplistic
pipeline story. It moved through agent-ready and design-needed states, but the
eventual human decision closed it as not planned because the feedback-based
revision loop was sufficient for MVP. No implementation PR closed it.

Primary sources:

- [Application-packet editing issue](https://github.com/cdowell09/recruitr/issues/93)
- [Human scope decision to close rather than build](https://github.com/cdowell09/recruitr/issues/93#issuecomment-4585485002)

The value of the human gate was therefore avoided implementation, not a faster
handoff. This is important for an engineering-management audience: a healthy
human queue does not merely manufacture more agent tasks; it can narrow,
sequence, split, defer, or stop work.

## Outcomes the article can defend

| Human decision artifact | Agent outcome | Defensible value |
| --- | --- | --- |
| Card-reasoning methodology: observable, deterministic, LLM-free | PR 222 encoded rules and tests | Product-risk boundary became executable |
| Job Family Universe governance and source model | PR 230 implemented DB/domain/API behavior | Ambiguous registry choices became cross-layer invariants |
| Three named resume styles plus visual references | PR 237 implemented and verified selectable renderers | Evaluative design work was separated from deterministic build work |
| Run-scoped Evidence Probe rules, then durable-memory rules | PRs 268 and 275 implemented the two stages separately | Sequential decisions produced a clear data and consent boundary |
| Direct packet editing judged unnecessary for MVP | Issue 93 closed `wontfix` | The gate prevented work rather than feeding the queue |

These outcomes demonstrate traceability and handoff quality. They do not isolate
the workflow's causal effect on speed, defect rate, or product quality.

## Limits and counterarguments

### “Human” and “agent” are states, not clean authorship categories

Agents drafted briefs, recommendations, ADR text, tests, and implementation.
Humans supplied or approved consequential choices. The record often attributes
comments to the repository owner because the automation used that account, and
the comments carry an AI-generation disclaimer. The article should describe a
human decision gate, not imply every word in the gate artifact was handwritten.

### The critical-path claim is stronger than the evidence

The workflow defines a reasonable leverage heuristic over native dependency
edges, but it does not retain a durable scorecard of candidates and rejected
orders for each run. The article can show how Recruitr intended to pick the
highest-leverage root; it should not say the process found the true critical
path or quantify time saved.

### Sequentiality protects attention but creates latency

One human is a serialized resource. Re-deriving roots and reducing restart cost
can improve focus, but no workflow removes the queueing delay. A blocked,
unavailable, or fatigued decision-maker still limits the whole system, and
parallel agents can drain only the work already past that boundary.

### A detailed agent brief can launder an agent decision

The observed skip-the-grill failure proves that a polished issue is not evidence
of human judgment. The portfolio post should distinguish artifacts from process:
the brief is trustworthy only when the consequential branches were actually
worked through with the decision-maker.

### State labels can drift

Recruitr had to correct the meaning of `ready-for-human`, and issue 93 moved
between agent-ready, design-needed, human-ready, and rejected states. Explicit
labels improve observability; they do not eliminate classification mistakes or
changing product judgment.

### Private evidence must be reproduced publicly

`cdowell09/recruitr` is private as of July 10, 2026. Public readers cannot rely
on these links. The post should reproduce compact, redacted excerpts: the state
boundary, one gate-to-PR trace, the Evidence Probe sequence, and the
skip-the-grill failure. Links can remain as an author audit trail.

## Recommended article shape

### Reader promise

Show experienced engineers and managers how to decide what remains a human
judgment, how to turn that judgment into an autonomous implementation contract,
and how the process fails when throughput pressure reduces the human to an
approval button.

### Narrative arc

1. Open with the missing interface: Recruitr could pick up specified work, but
   nothing systematically turned unresolved product judgment into agent-ready
   work.
2. Define the two states and the narrow handoff: human gate → explicit decision
   and acceptance criteria → `ready-for-agent` → claimed implementation.
3. Use deterministic card reasoning as the clean, compact case study.
4. Use resume styles to show that the human artifact can be visual, not merely
   prose.
5. Use the Evidence Probe pair to show roots-first sequential decisions and how
   consent/data boundaries carry into separate implementations.
6. Present issue 93 to show that the right human outcome can be “do not build.”
7. Make the skip-the-grill incident the turning point: cadence optimization
   nearly erased judgment, so the workflow added a hard guard.
8. End with the bounded principle: parallelize execution after decisions, but
   serialize consequential judgment through the human who owns it.

### Visuals and excerpts to reproduce publicly

- A two-lane state diagram:

  ```text
  HUMAN LANE: unresolved choice -> grill -> decision + acceptance criteria
                                      |
                                      v
  AGENT LANE:                  ready-for-agent -> claim -> PR -> merge
  ```

- A three-column trace for issue 186: question → bounded decision → executable
  tests.
- The issue 221 concept comparison beside the implemented settings control and
  generated samples.
- The issue 227 → issue 228 decision chain, paired with PRs 268 and 275.
- A failure card quoting only a short excerpt of the PR 240 diagnosis:
  confirming the pick is not confirming the scope.
- A small “gate outcomes” fork: implement, split, defer, reject.

### Claims to avoid

- “Humans decide; agents only execute.”
- “The critical-path picker always chooses the optimal gate.”
- “Sequential human review is faster.”
- “Every `ready-for-agent` issue contains a human decision.”
- “The workflow caused the merged implementations or their test results.”
- “A confirmation step guarantees meaningful human oversight.”

## Conclusion

Recruitr's strongest lesson is not that humans should stay “in the loop” in the
abstract. It is that the loop needs a typed boundary. Consequential ambiguity
stays human-gated until the owner has settled it; the result becomes an explicit,
testable interface that an agent can implement without re-deciding the product.
The system creates leverage when that handoff is durable and traceable, and it
fails when queue throughput turns the human into a rubber stamp.

The bounded design principle for the eventual portfolio article is:

> Serialize the decisions that require one accountable human; parallelize the
> implementation only after those decisions have become explicit contracts.
