#!/usr/bin/env bash
# Keeps a version-controlled copy of a layer repo's .ai/ folder in this KB, at _repo-ai/<layer>/.ai/.
# Only for a repo that git-ignores its .ai/ (the kit is local there, e.g. because the repo is shared with teams that
# don't use it): that .ai/ is in no git history, and anything that deletes ignored files (`git clean -X`, a clean
# build) deletes it. A repo that tracks its .ai/ needs none of this. See .ai/memory/rule-keep-repo-ai-backed-up.md.
#
# Usage: bash _kb/scripts/repo-ai.sh status  [layer]   # compare repo .ai/ with the KB copy (default: every layer that has a copy)
#        bash _kb/scripts/repo-ai.sh backup  <layer>   # repo .ai/  -> KB copy   (run after changing the repo's .ai/, then commit the KB)
#        bash _kb/scripts/repo-ai.sh restore [layer]   # KB copy    -> repo .ai/ (only when the repo's .ai/ is missing)
#        bash _kb/scripts/repo-ai.sh restore --force [layer]   # overwrite an existing repo .ai/ with the KB copy
# Repo paths come from _kb/kb.conf (env SDD_REPO_<LAYER> overrides). Exits 1 on any problem or difference (status).
set -euo pipefail

KB="$(cd "$(dirname "$0")/../.." && pwd)"
CONF="$KB/_kb/kb.conf"
ACTION="${1:-}"; shift || true
FORCE=0
if [ "${1:-}" = --force ]; then FORCE=1; shift; fi
ONLY="${1:-}"

case "$ACTION" in status|backup|restore) ;; *) sed -n '2,11p' "$0"; exit 2 ;; esac
if [ "$ACTION" = backup ] && [ -z "$ONLY" ]; then
  echo "ERROR    backup needs a layer: only a repo that git-ignores its .ai/ is copied here"; exit 2
fi

rc=0
found=0
while read -r name _folder _prefix _index repo _consumes _; do
  name="${name%$'\r'}"
  case "$name" in ''|\#*) continue ;; esac
  [ -z "$ONLY" ] || [ "$ONLY" = "$name" ] || continue
  found=1
  repo="${repo%$'\r'}"
  var="SDD_REPO_$(printf '%s' "$name" | tr '[:lower:]-' '[:upper:]_')"
  repo="${!var:-$repo}"
  case "$repo" in /*|[A-Za-z]:*) ;; *) repo="$KB/$repo" ;; esac
  src="$repo/.ai"
  copy="$KB/_repo-ai/$name/.ai"

  # Without a layer argument, status and restore only look at the layers this KB keeps a copy of.
  if [ -z "$ONLY" ] && [ ! -d "$copy" ]; then continue; fi

  case "$ACTION" in
    status)
      if [ ! -d "$copy" ]; then echo "NO COPY  $name: no KB copy; if the repo git-ignores its .ai/, run: bash _kb/scripts/repo-ai.sh backup $name"; rc=1
      elif [ ! -d "$src" ]; then echo "MISSING  $name: $src does not exist; run: bash _kb/scripts/repo-ai.sh restore $name"; rc=1
      elif diff -rq "$src" "$copy" >/dev/null; then echo "OK       $name: $src matches _repo-ai/$name/.ai"
      else echo "DIFFERS  $name: $src and _repo-ai/$name/.ai differ:"; diff -rq "$src" "$copy" | sed 's/^/         /' || true; rc=1
      fi ;;
    backup)
      [ -d "$src" ] || { echo "ERROR    $name: $src does not exist, nothing to back up"; rc=1; continue; }
      rm -rf "$copy"; mkdir -p "$(dirname "$copy")"; cp -r "$src" "$copy"
      echo "BACKUP   $name: $src -> _repo-ai/$name/.ai (commit the KB to keep it)" ;;
    restore)
      [ -d "$copy" ] || { echo "ERROR    $name: no KB copy at _repo-ai/$name/.ai"; rc=1; continue; }
      [ -d "$repo" ] || { echo "ERROR    $name: repo $repo does not exist"; rc=1; continue; }
      if [ -d "$src" ] && [ "$FORCE" -ne 1 ]; then
        echo "SKIP     $name: $src exists (use restore --force to overwrite it)"; continue
      fi
      rm -rf "$src"; cp -r "$copy" "$src"
      echo "RESTORE  $name: _repo-ai/$name/.ai -> $src" ;;
  esac
done < "$CONF"

if [ -n "$ONLY" ] && [ "$found" -ne 1 ]; then echo "ERROR    no layer '${ONLY}' in _kb/kb.conf"; exit 1; fi
exit "$rc"
