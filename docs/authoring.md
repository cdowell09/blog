# Authoring posts

The site applies its Tufte-inspired reading system through Hugo. Authors should write semantic Markdown and use the provided diagram shortcode; templates own the presentation.

## Links

Write descriptive Markdown links:

```markdown
[GitHub's dependency documentation](https://docs.github.com/...)
```

The shared link renderer makes links inherit the reading color, adds a fine underline, marks external destinations, prints external URLs in print output, and fixes root-relative paths for the GitHub Pages base URL.

- Use `relref` for links to another post when practical.
- Use descriptive link text that explains the destination.
- Do not paste a bare URL into prose.
- Do not add external-link icons, buttons, or custom colors.

## Diagrams

Every Mermaid diagram must use the `diagram` shortcode and include a useful caption and explicit width:

```markdown
{{</* diagram caption="A decision becomes a contract before agent work fans out." width="margin" */>}}
```mermaid
flowchart LR
    Decision --> Contract --> AgentWork
```
{{</* /diagram */>}}
```

Set `mermaid = true` in the post's TOML front matter.

Use `width="margin"` for every diagram. It places the figure beside the relevant prose on wide screens and returns it to the main column on small screens. Arrange dense diagrams vertically so labels remain readable in the narrower margin.

Captions should state the diagram's claim, not merely name its type. Use Mermaid markdown strings for long node labels so they wrap at the shared width instead of shrinking:

```mermaid
flowchart TB
    Decision["`Highest-impact unresolved decision`"] --> Contract
```

Keep Mermaid definitions structural. Do not add inline colors, font declarations, one-off themes, or smaller label text; the shared Mermaid configuration supplies the paper, ink, rule, wrapping width, and type tokens.

## Checks

Run both checks before publishing:

```sh
./scripts/audit-content.sh
hugo --gc --minify
```

The content audit runs in CI. It rejects unwrapped Mermaid blocks, missing captions, non-margin diagrams, and missing Mermaid front matter.

## Footnotes

Write ordinary Markdown footnotes. The shared article script turns them into Tufte sidenotes beside the sentence that references them. On narrow screens, readers can tap the note number to reveal the note inline.

```markdown
Recruitr[^recruitr] gave the workflow a real system to push against.

[^recruitr]: Recruitr is an AI recruiting system for candidates and employers.
```

Do not manually position notes or duplicate their text in the article body.
