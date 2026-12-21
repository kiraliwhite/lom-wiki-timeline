#!/usr/bin/env bash
INPUT=$(cat)
CMD=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

if echo "$CMD" | grep -qE 'git[[:space:]]+(push[[:space:]]+.*(-f\b|--force)|reset[[:space:]]+--hard|branch[[:space:]]+-D)'; then
  echo "BLOCKED: Destructive git command detected." >&2
  echo "Explain what would be lost and let the user run it manually." >&2
  echo "Blocked: git push --force / git push -f / git reset --hard / git branch -D" >&2
  exit 2
fi

exit 0
