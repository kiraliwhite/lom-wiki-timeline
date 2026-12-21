#!/usr/bin/env bash
INPUT=$(cat)
CMD=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

if echo "$CMD" | grep -qE '(^|[[:space:]])(rm[[:space:]]|chmod[[:space:]]|chown[[:space:]]|dd[[:space:]]if=|mkfs|fdisk|parted[[:space:]]|mv[[:space:]])|(kill[[:space:]]+-9[[:space:]]+-1|pkill|\:\(\)[[:space:]]*\{)'; then
  echo "BLOCKED: Dangerous bash command detected." >&2
  echo "Explain the risk and let the user run it manually." >&2
  echo "Blocked: rm / chmod / chown / dd if= / mkfs / fdisk / parted / mv / kill -9 -1 / pkill / fork-bomb" >&2
  exit 2
fi

exit 0
