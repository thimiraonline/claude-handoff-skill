#!/usr/bin/env bash
# PreCompact safety net for the /handoff skill.
# Before Claude Code compacts the conversation (manual /compact or automatic),
# save a small snapshot of project state to handoff-history/auto/ so a later
# /handoff update, resume or rebuild can see work the handoff does not cover yet.
#
# Never blocks compaction: every failure is ignored and the script exits 0.

set -u

# --- Read the hook's JSON input (cwd, trigger) from stdin, if any ---
INPUT=""
if [ ! -t 0 ]; then INPUT=$(cat 2>/dev/null || true); fi

json_field() {
  # $1 = field name. Uses python3 when present, else a simple sed match.
  if command -v python3 >/dev/null 2>&1; then
    printf '%s' "$INPUT" | python3 -c "import sys,json
try: print(json.load(sys.stdin).get('$1',''))
except Exception: print('')" 2>/dev/null
  else
    printf '%s' "$INPUT" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -1
  fi
}

CWD=$(json_field cwd)
TRIGGER=$(json_field trigger)
[ -n "$CWD" ] && cd "$CWD" 2>/dev/null || true
[ -n "$TRIGGER" ] || TRIGGER="unknown"

# --- Only act in real projects: a handoff.md or a git repo ---
IN_GIT=false
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  IN_GIT=true
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null) && cd "$ROOT" 2>/dev/null || true
fi
if [ ! -f handoff.md ] && [ "$IN_GIT" = false ]; then exit 0; fi

DIR="handoff-history/auto"
mkdir -p "$DIR" 2>/dev/null || exit 0
STAMP=$(date +%Y-%m-%d_%H%M%S)
FILE="$DIR/precompact_${STAMP}.md"

{
  echo "# Auto snapshot before compaction"
  echo
  echo "**Taken:** $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "**Trigger:** ${TRIGGER} compaction"
  echo "**Auto:** true (raw state only; not a handoff. Run /handoff update to fold it in.)"
  echo

  if [ "$IN_GIT" = true ]; then
    echo "**Branch:** $(git branch --show-current 2>/dev/null || echo unknown)"
    echo
    echo "## Recent commits"
    echo '```'
    git log --oneline -15 2>/dev/null || true
    echo '```'
    echo
    echo "## Working tree status"
    echo '```'
    git status -s 2>/dev/null | head -30 || true
    echo '```'
    echo
    echo "## Uncommitted changes"
    echo '```'
    git diff --stat 2>/dev/null | tail -25 || true
    echo '```'
    echo
  fi

  if [ -f handoff.md ]; then
    echo "## handoff.md at this moment"
    echo
    echo "Header:"
    echo '```'
    head -3 handoff.md
    echo '```'
    echo
    echo "Next step as written (section 06):"
    echo '```'
    awk '/^## 06 /{on=1; next} /^## /{if(on) exit} on' handoff.md | head -15
    echo '```'
  else
    echo "_No handoff.md yet. Use /handoff create (or rebuild) to start one._"
  fi
} > "$FILE" 2>/dev/null || exit 0

# --- Keep only the 5 newest auto snapshots ---
ls -1t "$DIR"/precompact_*.md 2>/dev/null | tail -n +6 | while IFS= read -r old; do
  rm -f "$old" 2>/dev/null || true
done

echo "handoff: auto snapshot saved to $FILE"
exit 0
