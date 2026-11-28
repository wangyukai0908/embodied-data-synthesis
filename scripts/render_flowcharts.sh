#!/usr/bin/env bash
# Regenerate evidence/flowcharts/*.png from sibling .mmd sources.
# Requires: npx / Node.js, and @mermaid-js/mermaid-cli (installed on demand).
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
FLOW="$ROOT/evidence/flowcharts"
MMDC=${MMDC:-}

if [[ -z "$MMDC" ]]; then
  if command -v mmdc >/dev/null 2>&1; then
    MMDC=$(command -v mmdc)
  else
    MMDC="npx --yes @mermaid-js/mermaid-cli@11"
  fi
fi

count=0
while IFS= read -r -d '' mmd; do
  png="${mmd%.mmd}.png"
  echo "render $(realpath --relative-to="$ROOT" "$mmd")"
  # shellcheck disable=SC2086
  $MMDC -i "$mmd" -o "$png" -b transparent
  count=$((count + 1))
done < <(find "$FLOW" -type f -name '*.mmd' -print0 | sort -z)

echo "Rendered $count flowchart PNG(s) under evidence/flowcharts/"
