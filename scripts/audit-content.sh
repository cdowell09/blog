#!/usr/bin/env bash

set -euo pipefail

status=0

while IFS=: read -r file line _; do
  previous_line="$(sed -n "$((line - 1))p" "$file")"
  if [[ "$previous_line" != *'{{< diagram '* ]]; then
    echo "$file:$line: Mermaid diagrams must use the diagram shortcode."
    status=1
  fi
done < <(rg -n '^```mermaid[[:space:]]*$' content/posts || true)

while IFS= read -r opening; do
  if [[ "$opening" != *'caption="'* ]]; then
    echo "Diagram is missing a caption: $opening"
    status=1
  fi
  if [[ "$opening" != *'width="margin"'* ]]; then
    echo "Diagrams must use the Tufte margin column with width=\"margin\": $opening"
    status=1
  fi
done < <(rg -n -F '{{< diagram ' content/posts || true)

while IFS= read -r file; do
  if ! rg -q '^mermaid = true$' "$file"; then
    echo "$file: diagrams require mermaid = true in front matter."
    status=1
  fi
done < <(rg -l -F '{{< diagram ' content/posts || true)

if [[ "$status" -ne 0 ]]; then
  exit "$status"
fi

echo "Content audit passed."
