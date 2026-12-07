#!/usr/bin/env bash
# Installs the tool-neutral slash commands in .ai/commands/ into an AI tool: one thin pointer file ("adapter") per
# command, in the folder where that tool looks for project commands. See .ai/commands/README.md.
#
# Usage: bash .ai/scripts/install-commands.sh [--kb] <tool>...   tools: claude, opencode, antigravity, all
#        bash .ai/scripts/install-commands.sh --list             list the commands
#   --kb  install into the knowledge base instead (KB in .ai/kb.conf, env SDD_KB overrides), for sessions started
#         there: its adapters run each command against a layer's repo (the layer is an argument when there are several).
# Re-run after adding a command or changing its description or argument-hint, and after .ai/ was restored.
# Adapters follow .ai/: if the target repo git-ignores .ai/, they are listed in its .git/info/exclude (local only).
set -euo pipefail

REPO="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO"
CMDS="$REPO/.ai/commands"

usage() { sed -n '2,10p' "$0"; exit 2; }

conf() {  # conf <key>: a value from this repo's .ai/kb.conf
  sed -n "s/^$1=//p" .ai/kb.conf | tr -d '\r' | sed -e 's/[[:space:]]*#.*$//' -e 's/^"\(.*\)"$/\1/' | head -n 1
}

field() {  # field <key> <file>: a one-line value from the file's YAML frontmatter, without surrounding quotes
  awk -v key="$1" '
    { sub(/\r$/, "") }
    NR == 1 { if ($0 != "---") exit; next }
    $0 == "---" { exit }
    index($0, key ": ") == 1 {
      v = substr($0, length(key) + 3)
      if (v ~ /^".*"$/) v = substr(v, 2, length(v) - 2)
      print v; exit
    }
  ' "$2"
}

pointer() {  # pointer <name> <how the arguments arrive>: adapter body for a session started in this repo
  cat <<EOF

# /$1

Run the \`.ai\` command \`.ai/commands/$1.md\`: read that file and follow it exactly. This file only points to it.
If \`.ai/\` is missing, stop and tell the user to restore it first (in the KB: \`bash _kb/scripts/repo-ai.sh restore <layer>\`).

Arguments: $2
EOF
}

pointer_kb() {  # pointer_kb <name> <how the arguments arrive>: adapter body for a session started in the KB
  local r='$REPO[<layer>]' which
  if [ "$LAYERS" -gt 1 ]; then
    which="Which layer: the first argument when it is a layer name from \`_kb/kb.conf\` (the rest are the command's arguments); else the layer this session's current step works on; if neither settles it, ask the user."
  else
    which="This KB has one layer, so that is the one."
  fi
  cat <<EOF

# /$1

This session runs in the knowledge base. The command works on one layer's repo, \`$r\`: column \`repo\` of that layer's row in \`_kb/kb.conf\`, relative to the KB root (env \`SDD_REPO_<LAYER>\` overrides).
$which

Run the \`.ai\` command \`$r/.ai/commands/$1.md\`: read that file and follow it exactly, inside that repo. Every path it names (\`.ai/…\`, code, tests) is relative to that repo's root, its \`.ai/ai.md\` is \`$r/.ai/ai.md\` (KB \`.ai/ai.md\` §1 step 6), and git, build and test commands run from that root (\`cd "$r" && …\`). \`\$KB\` is this folder.
If \`$r/.ai/\` is missing, follow KB \`.ai/ai.md\` §0 step 3 and tell the user. If that repo has no \`.ai/commands/$1.md\`, say so and stop.

Arguments: $2
EOF
}

exclude() {  # exclude <pattern>: keep an adapter out of git when the target repo ignores .ai/
  [ "$local_only" = 1 ] || return 0
  local file
  file="$(git rev-parse --git-path info/exclude)"
  mkdir -p "$(dirname "$file")"
  touch "$file"
  if grep -qxF "$1" "$file"; then return 0; fi
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then echo >> "$file"; fi
  echo "$1" >> "$file"
}

install_command() {  # install_command <tool> <command file>
  local tool="$1" file="$2" name desc hint dest entry args
  name="$(basename "$file" .md)"
  desc="$(field description "$file")"
  hint="$(field argument-hint "$file")"
  if [ -z "$desc" ]; then echo "ERROR $file: no one-line description in its frontmatter" >&2; return 1; fi
  case "$desc" in *': '*|*' #'*) echo "ERROR $file: the description must not contain ': ' or ' #'" >&2; return 1 ;; esac
  if [ "$kb_mode" = 1 ] && [ "$LAYERS" -gt 1 ]; then hint="[layer] $hint"; hint="${hint% }"; fi
  case "$tool" in
    claude)      dest=".claude/skills/$name/SKILL.md"; entry="/.claude/skills/$name/" ;;
    opencode)    dest=".opencode/commands/$name.md";   entry="/.opencode/commands/$name.md" ;;
    antigravity) dest=".agents/skills/$name/SKILL.md"; entry="/.agents/skills/$name/" ;;
  esac
  case "$tool" in
    antigravity) args='whatever the user typed after the command (none if nothing).' ;;
    *)           args='$ARGUMENTS' ;;
  esac
  mkdir -p "$(dirname "$dest")"
  {
    echo '---'
    case "$tool" in
      claude)      echo "description: $desc"; if [ -n "$hint" ]; then echo "argument-hint: \"$hint\""; fi ;;
      opencode)    echo "description: $desc" ;;
      antigravity) echo "name: $name"; echo "description: $desc" ;;
    esac
    echo '---'
    if [ "$kb_mode" = 1 ]; then pointer_kb "$name" "$args"; else pointer "$name" "$args"; fi
  } > "$dest"
  exclude "$entry"
  echo "  $tool: /$name -> $dest"
}

kb_mode=0
if [ "${1:-}" = --kb ]; then kb_mode=1; shift; fi
[ $# -gt 0 ] || usage
shopt -s nullglob
files=("$CMDS"/ai-*.md)
if [ ${#files[@]} -eq 0 ]; then echo "No commands in $CMDS/ (files ai-*.md)." >&2; exit 1; fi

if [ "$1" = --list ]; then
  for f in "${files[@]}"; do
    printf '/%s %s\n    %s\n' "$(basename "$f" .md)" "$(field argument-hint "$f")" "$(field description "$f")"
  done
  exit 0
fi

tools=()
for t in "$@"; do
  case "$t" in
    claude|opencode|antigravity) tools+=("$t") ;;
    all) tools+=(claude opencode antigravity) ;;
    *) echo "Unknown tool: $t" >&2; usage ;;
  esac
done

target="$REPO"
LAYERS=1
if [ "$kb_mode" = 1 ]; then
  LAYER="$(conf LAYER)"
  kb="${SDD_KB:-$(conf KB)}"
  case "$kb" in /*|[A-Za-z]:*) ;; *) kb="$REPO/$kb" ;; esac
  if [ ! -f "$kb/_kb/kb.conf" ]; then echo "No KB at $kb (.ai/kb.conf KB=, env SDD_KB)." >&2; exit 1; fi
  target="$(cd "$kb" && pwd)"
  if ! awk -v l="$LAYER" '{ sub(/\r$/, "") } $1 == l { found = 1 } END { exit !found }' "$target/_kb/kb.conf"; then
    echo "Layer '$LAYER' (.ai/kb.conf) has no row in $target/_kb/kb.conf." >&2; exit 1
  fi
  LAYERS="$(awk '{ sub(/\r$/, "") } $1 != "" && $1 !~ /^#/ { n++ } END { print n + 0 }' "$target/_kb/kb.conf")"
fi
cd "$target"
local_only=0
if git check-ignore -q .ai/ai.md 2>/dev/null; then local_only=1; fi

echo "Installing into $target"
rc=0
for t in "${tools[@]}"; do
  for f in "${files[@]}"; do install_command "$t" "$f" || rc=1; done
done
if [ "$local_only" = 1 ]; then
  echo "Kept local: .ai/ is git-ignored here, so the adapters are listed in $(git rev-parse --git-path info/exclude)."
else
  echo "Commit the adapters in this repo so the team gets them."
fi
exit $rc
