#!/usr/bin/env bash
# PreCompact safety net for the /handoff skill (Baton plugin).
#
# What it does: just before Claude Code compacts a conversation (manual /compact
# or automatic), it writes a small Markdown snapshot of project state to
# handoff-history/auto/ in the current project, and keeps the newest 5.
# The snapshot holds: branch, last 15 commits, `git status -s`, `git diff --stat`,
# and the header + "06 NEXT STEP" section of handoff.md.
#
# What it never does: it only runs in a project whose root already has a
# handoff.md, sends nothing over the network, reads no credentials, and never
# blocks compaction (every failure is ignored and it exits 0).

set -u

# Project root: Claude Code exports CLAUDE_PROJECT_DIR to hook processes.
if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
  cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0
fi
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ROOT=$(git rev-parse --show-toplevel 2>/dev/null) && cd "$ROOT" 2>/dev/null
fi

# Only act in projects that use the handoff skill.
[ -f handoff.md ] || exit 0

# The hook input arrives as JSON on stdin; take the trigger (manual/auto) if present.
TRIGGER="unknown"
if [ ! -t 0 ]; then
  INPUT=$(cat 2>/dev/null || true)
  T=$(printf '%s' "$INPUT" | sed -n 's/.*"trigger"[[:space:]]*:[[:space:]]*"\([a-z]*\)".*/\1/p' | head -1)
  [ -n "$T" ] && TRIGGER="$T"
fi

DIR="handoff-history/auto"
mkdir -p "$DIR" 2>/dev/null || exit 0
FILE="$DIR/precompact_$(date +%Y-%m-%d_%H%M%S).md"

{
  echo "# Auto snapshot before compaction"
  echo
  echo "**Taken:** $(date '+%Y-%m-%d %H:%M:%S %z')"
  echo "**Trigger:** ${TRIGGER} compaction"
  echo "**Auto:** true (raw state only; not a handoff. Run /handoff update to fold it in.)"
  echo
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "**Branch:** $(git branch --show-current 2>/dev/null)"
    echo
    echo "## Recent commits"
    echo '```'
    git log --oneline -15 2>/dev/null
    echo '```'
    echo
    echo "## Working tree status"
    echo '```'
    git status -s 2>/dev/null | head -30
    echo '```'
    echo
    echo "## Uncommitted changes"
    echo '```'
    git diff --stat 2>/dev/null | tail -25
    echo '```'
    echo
  fi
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
} > "$FILE" 2>/dev/null || exit 0

# Keep only the 5 newest auto snapshots.
ls -1t "$DIR"/precompact_*.md 2>/dev/null | tail -n +6 | while IFS= read -r old; do
  rm -f "$old" 2>/dev/null
done

echo "handoff: auto snapshot saved to $FILE"
exit 0
