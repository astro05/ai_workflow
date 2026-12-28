#!/usr/bin/env bash
# Enforces .ai/memory/ in Claude Code. Called by the hooks in .claude/settings.json (of the KB and of each repo).
# Usage: memory-hook.sh load    SessionStart: prints every entry's rule; Claude Code adds the output to the context.
#        memory-hook.sh guard   PreToolUse:   reads the tool call (JSON) on stdin; exit 2 blocks it.
# The entries are read at runtime, so adding, changing or deleting one needs no change here.
set -uo pipefail

MEM="$(cd "$(dirname "$0")/../.." && pwd)/.ai/memory"

case "${1:-}" in
  load)
    echo "Team memory ($MEM): standing human instructions. Follow every entry below that applies to your work in this session."
    echo "Before you plan, write, edit, review or commit, open the full file of each entry that touches the task."
    echo "They rank below the policies and rule 00, and never relax a gate or an approval."
    echo
    for f in "$MEM"/*.md; do
      [ "$(basename "$f")" = README.md ] && continue
      awk -v file="$(basename "$f")" '
        { sub(/\r$/, "") }
        /^---$/ { if (++fence == 2) exit; next }
        sub(/^description: */, "") { d = $0 }
        sub(/^layer: */, "") { l = $0 }
        END { printf "- %s [%s]: %s\n", file, (l ? l : "all"), (d ? d : "(no description: open the file)") }' "$f"
    done
    ;;
  guard)
    # Active only while the entry exists: a team that wants the trailer deletes the entry.
    [ -f "$MEM/convention-no-co-authored-by-trailer.md" ] || exit 0
    payload="$(cat)"
    if grep -qiE 'git\b.*\bcommit\b' <<< "$payload" &&
       grep -qiE 'co-authored-by: *[^ "\\]|generated with \[?claude' <<< "$payload"; then
      echo "Blocked by .ai/memory/convention-no-co-authored-by-trailer.md: remove the Co-Authored-By / AI attribution line from the commit message and commit again." >&2
      exit 2
    fi
    ;;
  *) echo "usage: memory-hook.sh load|guard" >&2; exit 1 ;;
esac
exit 0
