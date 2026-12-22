#!/usr/bin/env bash
INPUT=$(cat)
CMD=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('tool_input', {}).get('command', ''))
" 2>/dev/null || echo "")

# git, with global options such as -C <path> before the subcommand
GIT='(^|[^[:alnum:]_-])git([[:space:]]+(-[Cc][[:space:]]+("[^"]*"|[^[:space:]]+)|--[a-z-]+(=[^[:space:]]+)?))*[[:space:]]+'
# further arguments of the same command
ARGS='([[:space:]][^;&|]*)?[[:space:]]'

BLOCK="push${ARGS}(-[a-zA-Z]*f[a-zA-Z]*([[:space:]]|\$)|--force|\\+[^[:space:]])"
BLOCK="$BLOCK|reset${ARGS}--hard"
BLOCK="$BLOCK|branch${ARGS}-D"
BLOCK="$BLOCK|clean${ARGS}(-[a-zA-Z]*f|--force)"
BLOCK="$BLOCK|stash[[:space:]]+(drop|clear)"
BLOCK="$BLOCK|checkout${ARGS}(--[[:space:]]|\\.([[:space:]/;&|]|\$))"

# restore only unstages with --staged; every other form overwrites files
RESTORE=$(echo "$CMD" | grep -oE "${GIT}restore[^;&|]*" | grep -vE '[[:space:]](--staged|-S)([[:space:]]|$)')
RESTORE_BOTH=$(echo "$CMD" | grep -oE "${GIT}restore[^;&|]*" | grep -E '[[:space:]](--worktree|-W|-SW|-WS)([[:space:]]|$)')

if echo "$CMD" | grep -qE "${GIT}(${BLOCK})" || [ -n "$RESTORE$RESTORE_BOTH" ]; then
  echo "BLOCKED: Destructive git command detected." >&2
  echo "Explain what would be lost and let the user run it manually." >&2
  echo "Blocked, also with git -C <path>: push --force / push -f / push origin +<branch> / reset --hard / branch -D / clean -f / stash drop / stash clear / checkout -- <file> / checkout . / restore without --staged" >&2
  exit 2
fi

exit 0
