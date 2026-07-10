# Issue tracker: GitHub

Issues and PRDs live in GitHub Issues for `cdowell09/blog`. Use the `gh` CLI.

## Conventions

- Create: `gh issue create --title "..." --body "..."`
- Read: `gh issue view <number> --comments`
- List: `gh issue list --state open`
- Comment: `gh issue comment <number> --body "..."`
- Label: `gh issue edit <number> --add-label "..."`
- Claim: `gh issue edit <number> --add-assignee @me`
- Close: `gh issue close <number> --comment "..."`

Pull requests are not a triage request surface.

## Wayfinding operations

A Wayfinder map is an issue labelled `wayfinder:map`. Its tickets are GitHub
sub-issues labelled `wayfinder:research`, `wayfinder:prototype`,
`wayfinder:grilling`, or `wayfinder:task`.

Use GitHub-native issue dependencies for blocking. If the repository does not
support sub-issues or dependencies, fall back to a map task list and a
`Blocked by:` line in the child issue.

The frontier is the map's open, unassigned children with no open blockers.
Claim a ticket by assigning it before doing any work.

Resolve a ticket by posting its answer as a comment, closing it, and appending
a one-line linked context pointer to the map's Decisions-so-far section.
