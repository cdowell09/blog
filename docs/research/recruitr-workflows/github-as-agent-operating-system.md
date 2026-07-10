# Evidence dossier: GitHub as the agent operating system

Date: 2026-07-10

## Research question

Which concrete Recruitr artifacts, issue states, native dependencies, workflow
transitions, pull requests, and failures support a credible portfolio post about
using GitHub as an agent operating system, and what single thesis does that
evidence warrant?

## Recommended thesis

GitHub became Recruitr's agent operating system only when it stopped being a
task list and became the shared state machine for the work: issue threads held
decision memory, labels represented readiness, native dependencies defined the
frontier, board status acted as a claim lock, worktrees isolated execution, and
merge closed the loop. The useful lesson is not "put agents in GitHub." It is
that autonomous work becomes safer when coordination state outlives every agent
session and every transition is explicit enough for another agent to resume.

This thesis is supported by the repository's evolution and by failures that led
to specific workflow changes. It should be presented as a Recruitr case study,
not as a universal prescription or a claim that GitHub caused the project's
delivery rate.

## Executive answer

The strongest evidence is a six-day progression from local Markdown tracking to
a structured GitHub coordination system:

1. Recruitr moved issues and PRDs from `.scratch/` Markdown files into GitHub
   Issues so issue state and conversation history became shared rather than
   checkout-local.
2. Readiness and routing became explicit labels rather than prose an agent had
   to reinterpret.
3. Markdown dependency sections were replaced by GitHub-native dependency edges
   after the old parser missed ready work and required N+1 state lookups.
4. A single GraphQL board planner classified the entire open issue set into
   dispatchable and blocked work.
5. Pickup skills added claim locks, isolated worktrees, full-thread reading,
   fidelity review, verification artifacts, and merge-driven completion.
6. Each of those rules records a real correction: invisible off-board issues,
   invisible milestone-less issues, over-rigid agent routing, stale issue-body
   context, and two agents destroying in-flight work on one branch.

The system's value is therefore traceability plus recoverability. An agent can
answer: What is ready? What blocks it? Who owns it? Which decisions govern it?
What evidence proves it worked? What event makes the next work ready?

## Evidence

### 1. The tracker became durable shared memory

On May 26, Recruitr replaced a local Markdown tracker under `.scratch/` with
GitHub Issues. The migration changed triage state from a line in a file to a
label, moved discussion into the issue thread, and made `gh` the common read and
write interface. The before/after diff is small enough to reproduce in the
article and establishes that this was a deliberate coordination change, not a
metaphor added after the fact.

Primary source:

- [Migrate issue tracker from local Markdown to GitHub Issues](https://github.com/cdowell09/recruitr/commit/b428c84)
- [Current issue-tracker contract](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/issue-tracker.md#L1-L58)

The current contract makes the Project board the roadmap's single source of
truth, assigns triage and agent-routing meaning to labels, makes native
dependencies canonical, and treats the issue comment thread as decision
history. Those are operating-system-like properties because they define shared
state and transitions rather than merely store task descriptions.

Primary source:

- [Roadmap, labels, dependencies, and conversation conventions](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/issue-tracker.md#L7-L38)

The need to read the full thread was learned later. The pickup workflow once let
agents plan from the issue body alone. The correction required comments in
oldest-to-newest order, followed by a separate issue-fidelity reader that could
block a plan before implementation.

Primary sources:

- [Require issue comments before planning](https://github.com/cdowell09/recruitr/pull/233)
- [Add the issue-fidelity gate](https://github.com/cdowell09/recruitr/pull/234)
- [Current full-thread and fidelity requirements](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-work/SKILL.md#L78-L109)

A representative end-to-end example is the filter-bar redesign. The issue body
described the problem, but the maintainer's comment recorded the user scenario,
three considered approaches, the selected tool-band design, rejected
alternatives, responsive behavior, accessibility states, and verification
requirements. The implementing PR explicitly says it used recommended approach
two and closes the issue. This is concrete evidence that the comment thread was
the design record the implementation needed.

Primary sources:

- [Filter-bar issue](https://github.com/cdowell09/recruitr/issues/328)
- [Resolved design decision in the issue thread](https://github.com/cdowell09/recruitr/issues/328#issuecomment-4606844782)
- [Implementing pull request](https://github.com/cdowell09/recruitr/pull/340)

### 2. Readiness became a state machine

Recruitr's labels separate three questions that were initially conflated:

- Is the issue specified enough for an autonomous agent?
- Is it waiting on a human decision or genuinely human-only work?
- Which agent runtime is the preferred implementer?

`ready-for-agent` means fully specified and autonomous. `ready-for-human` means
a human gate remains. Type and routing labels are orthogonal. This lets the
selection tools query state rather than ask an agent to infer it from prose on
every run.

Primary source:

- [Triage state and routing contract](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/triage-labels.md#L5-L42)

The model was corrected when agent-routing labels proved too rigid. They now act
as hints rather than blockers; a mismatch is surfaced at the human gate, while
ready work remains selectable. That change matters to the article because it
shows the difference between workflow state and scheduling preference.

Primary source:

- [Harden pickup workflow and make agent labels hints](https://github.com/cdowell09/recruitr/pull/238)
- [Regression test for labels, blockers, and needs-info](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/scripts/board-plan.test.mjs#L21-L65)

### 3. Dependencies became structured and executable

The first GitHub version stored dependencies in a `## Blocked by` Markdown
section. Board skills parsed that section and made a separate API call for each
blocker's state. This was fragile, slow, and incomplete: issues that were ready
but absent from the Project board were silently invisible.

The native-dependencies change replaced the Markdown convention with
`blockedBy`/`blocking` GraphQL connections, added an idempotent migration, and
made one GraphQL plan return dispatchable and blocked work. Its verification
recorded 12 migrated dependency relations and surfaced two previously missed
ready issues.

Primary sources:

- [Native GitHub issue dependencies](https://github.com/cdowell09/recruitr/pull/101)
- [Canonical native-dependency contract](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/docs/agents/triage-labels.md#L45-L62)
- [Idempotent legacy dependency migration](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/scripts/backfill-deps.mjs)

Milestone scoping caused a second visibility failure. The planner was changed to
page through every open issue and classify by labels, leaving milestone as an
optional narrow. The PR records that issues 87, 151, and 152 had been invisible
under the prior query.

Primary source:

- [Scan all open issues instead of one milestone](https://github.com/cdowell09/recruitr/pull/160)
- [Current one-query planner and classification](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/scripts/board-plan.mjs#L1-L32)
- [Planner implementation](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/scripts/board-plan.mjs#L84-L131)

One real completed dependency chain is:

```text
LLM-tailored application packet generator
  -> Render Tailored Resume to an uploadable PDF
     -> Application submission capability
```

The submission capability also depended on captured ATS screening questions.
GitHub maintains the inverse blocking edges, so both prerequisites and downstream
impact are queryable. Every issue in this example is closed.

Primary sources:

- [LLM-tailored application packet generator](https://github.com/cdowell09/recruitr/issues/43)
- [Render Tailored Resume to an uploadable PDF](https://github.com/cdowell09/recruitr/issues/92)
- [Capture and store ATS screening questions](https://github.com/cdowell09/recruitr/issues/76)
- [Application submission capability](https://github.com/cdowell09/recruitr/issues/44)

### 4. Claims and worktrees made concurrency explicit

The single-issue pickup contract selects one unblocked `ready-for-agent` issue,
reads its full thread, creates an isolated worktree, moves the board item to In
Progress, implements and verifies it, opens a PR with `Closes`, and monitors the
PR through merge or close. Merge, rather than an agent's claim of completion,
closes the issue and moves the board item to Done.

Primary source:

- [One-issue pickup lifecycle](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-work/SKILL.md#L6-L12)
- [Worktree and claim steps](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-work/SKILL.md#L111-L128)
- [Merge-driven completion and monitoring](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/pick-up-work/SKILL.md#L218-L229)

The parallel coordinator dispatches only the current unblocked width of the
graph. Each issue is claimed before dispatch and gets its own agent session and
worktree. A dependent issue does not become ready when its blocker's PR opens;
the edge clears only when the blocker issue closes on merge.

Primary source:

- [Merge boundary and one-query wave plan](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-board/SKILL.md#L29-L53)
- [Claim-before-dispatch parallel waves](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-board/SKILL.md#L61-L84)

The isolation rule records a concrete failure. A follow-up agent was dispatched
onto a PR branch while an earlier agent still had uncommitted work in that same
worktree. The agents raced; one stashed or discarded the other's changes. Pushed
history survived, but in-flight work was lost and the run was wasted. The
workflow was amended to allow parallelism across branches and require strict
serialization within a branch.

Primary sources:

- [Forbid concurrent agents on one branch](https://github.com/cdowell09/recruitr/pull/54)
- [Current same-branch serialization rule](https://github.com/cdowell09/recruitr/blob/ebb69161e20e22349d210eb7d56a5c481716c5e6/.claude/skills/work-the-board/SKILL.md#L95-L112)

### 5. The workflow operated under meaningful load

A GitHub query run on July 10 found 178 pull requests merged between May 27 and
June 2, 2026. Of those, 119 carried a GitHub `closingIssuesReferences` link. The
observed timestamp range was May 27 at 18:05 UTC through June 2 at 23:29 UTC.

This is evidence that the workflow was exercised at high volume, not evidence
that the workflow caused the volume or that every PR followed every current
rule. The article should label it as an operating sample and avoid productivity
claims that the data cannot support.

Primary source:

- [Merged PR search for the operating period](https://github.com/cdowell09/recruitr/pulls?q=is%3Apr+is%3Amerged+merged%3A2026-05-27..2026-06-02)

Reproduction commands:

```bash
gh pr list --state merged --search 'merged:2026-05-27..2026-06-02' \
  --limit 200 --json number --jq 'length'

gh pr list --state merged --search 'merged:2026-05-27..2026-06-02' \
  --limit 200 --json number,closingIssuesReferences \
  --jq '[.[] | select((.closingIssuesReferences | length) > 0)] | length'
```

## Failures and corrections worth featuring

| Failure | Consequence | Correction |
| --- | --- | --- |
| Local Markdown tracker | State and discussion were bound to files and checkouts | Move issues, state, and comments into GitHub |
| Markdown `Blocked by` parsing | Fragile N+1 lookup; off-board issues 76 and 92 were missed | Native dependencies plus one GraphQL plan |
| Milestone-rooted planning query | Issues 87, 151, and 152 were invisible | Paginate every open issue; use labels as the candidate state |
| Agent labels treated as hard routing | Ready work could be excluded for scheduling preference | Treat routing labels as hints and surface overrides |
| Planning from issue bodies | Later decisions in comments could be ignored | Read the full thread and run a fidelity gate |
| Two agents on one branch/worktree | Uncommitted work was lost and one run was wasted | Parallel across branches; sequential within a branch |
| PR-open treated as completion | Dependents could start before integration was accepted | Clear dependency edges only when the blocking issue closes on merge |

These corrections are more valuable to a portfolio reader than a polished
description of the final workflow because they expose the design pressure and
the author's willingness to change the system after observing failure.

## Limits and counterarguments

### GitHub is not literally an operating system

The metaphor should be bounded. GitHub stores durable coordination state and
offers transitions, queries, permissions, and audit history. The skills remain
the policy and execution layer. Calling GitHub the whole system would erase the
role of the agent prompts, worktree tooling, tests, CI, and human review.

### The repository is private

`cdowell09/recruitr` is private as of July 10, 2026. A hiring reviewer cannot be
expected to open the citations above. The public article must reproduce the
important evidence directly: the tracker migration diff, a compact label-state
table, the dependency-planner excerpt, the completed dependency graph, and the
same-branch failure. Private links may remain as an audit trail but cannot carry
the public argument.

### The workflow is GitHub-specific and operationally expensive

It depends on GitHub Projects v2, GraphQL connections, native dependency
mutations, token scopes, label discipline, and Project field identifiers. The
Project board requires `read:project`/`project` token scopes; the current
research token could not read aggregate Project items. State can still drift if
an agent crashes after claiming work or fails to release a needs-info ticket.

### Structured state does not remove human gates

Native dependencies make the frontier visible, but merge remains a human
boundary. Parallel agents increase width; they cannot advance through a chain
until upstream PRs merge. Full issue threads can also preserve bad or
contradictory decisions, which is why the fidelity gate and explicit conflict
handling remain necessary.

### Throughput is not quality or causation

The seven-day merge count shows that the system was used heavily. It does not
prove that the workflow produced the output, that all changes were equally
valuable, or that another coordination model would have performed worse.

## Recommended article shape

### Reader promise

Show an engineering manager how one real project evolved from agent-readable
tasks into a recoverable multi-agent workflow, including the failure modes that
forced each layer to exist.

### Narrative arc

1. Start with the problem: an agent can generate code, but a fresh session does
   not know what is ready, why it matters, or who already owns it.
2. Show the initial local Markdown tracker and why moving it to GitHub was not
   enough.
3. Add the five layers in the order Recruitr learned them: memory, readiness,
   dependencies, claims/isolation, merge-driven completion.
4. Use the missed issues and same-branch lost-work incident as the turning
   points, not as footnotes.
5. End with the boundary: GitHub is the shared state substrate; skills are
   executable policy; humans still own product judgment and merge acceptance.

### Visuals and excerpts to reproduce publicly

- A before/after excerpt of the May 26 tracker migration.
- A compact state diagram:

  ```text
  human gate -> ready-for-agent -> claimed/In Progress
      -> isolated worktree -> PR -> merge -> closed/Done
  ```

- A dependency graph based on issues 43, 76, 92, and 44.
- The board planner's classification rule: ready label, no needs-info, all
  blockers closed.
- A short failure card describing the same-branch race and its correction.
- The issue 328 design comment paired with PR 340 as a traceability example.

### Claims to avoid

- "GitHub made agents autonomous."
- "The workflow produced 178 PRs in a week."
- "Agent labels reliably predict which model should implement a change."
- "Parallel agents can drain a dependency graph without human intervention."
- "Putting specs in issues prevents context loss."

## Conclusion

The evidence warrants a post about building durable coordination state around
agents, with GitHub as Recruitr's chosen substrate. The credible portfolio story
is the evolution: each rule exists because a simpler version failed under real
use. The post should make those failures visible, reproduce the private evidence
inside the article, and leave the reader with a bounded design principle:

> Agents can work independently only when the state they coordinate through is
> more durable, structured, and auditable than any one agent session.
