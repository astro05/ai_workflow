---
name: rule-keep-repo-ai-backed-up
description: A repo that git-ignores its .ai/ has no history for it and can lose it to a clean; restore it from the KB copy (_repo-ai/<layer>/.ai/) and back it up after every change
type: rule
layer: all
added: YYYY-MM-DD
---

When a product repo git-ignores its `.ai/` folder, this KB holds the version-controlled copy at `_repo-ai/<layer>/.ai/`. Restore the repo's `.ai/` from it when it is missing, and back it up after every change to it. A repo that tracks its `.ai/` needs none of this.

**Why:** In a repo shared with teams that don't use this workflow, the kit is installed as an ignored, local `.ai/` only. That folder is in no git history, and anything that deletes ignored files (`git clean -X`, a clean-build script) deletes it, together with the slash-command adapters that follow it.

**How to apply:**
- Session start (`.ai/ai.md` §0 step 3): if `$REPO[<layer>]/.ai/ai.md` is missing and `_repo-ai/<layer>/.ai/` exists, run `bash _kb/scripts/repo-ai.sh restore <layer>` and tell the human. Then re-install that repo's slash commands (`bash .ai/scripts/install-commands.sh <tool>` in the repo), since the wipe removed them too ([[convention-ai-slash-commands]]).
- After any change to that repo's `.ai/` (project docs, skills, commands), run `bash _kb/scripts/repo-ai.sh backup <layer>` and include the copy in the KB commit.
- Never edit `_repo-ai/` by hand, and never run the command that wipes ignored files yourself: suggest it to the human (name the command in the repo's `.ai/project/commands.md`).
- In such a repo the team's own agent files (`CLAUDE.md`, `AGENTS.md`, `.claude/`) are not the kit's loaders: never add or edit them; sessions driven from the KB read the repo's `.ai/` directly.
