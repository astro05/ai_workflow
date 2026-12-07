---
name: convention-ai-slash-commands
description: The kit's slash commands are named `ai-<name>`, defined once tool-neutrally in a repo's `.ai/commands/`, and installed per tool by `.ai/scripts/install-commands.sh` (with `--kb` for sessions started in the KB)
type: convention
layer: all
added: YYYY-MM-DD
---

Slash commands for the `.ai` skills and personas are named `ai-<name>` (e.g. `/ai-review`, `/ai-sync-spec`). Each is defined once, tool-neutrally, in the repo's `.ai/commands/ai-<name>.md` as a short entry point to a skill or persona; each tool gets a thin pointer file ("adapter") from `bash .ai/scripts/install-commands.sh claude|opencode|antigravity|all`.

**Why:** The skills stay tool-neutral in `.ai/`, so every tool (and the next one) can adopt them; the `ai-` prefix keeps the kit's commands apart from the team's and the tools' own. A command written straight into one tool's folder would fork the instructions.

**How to apply:**
- New command: add `.ai/commands/ai-<name>.md` (frontmatter `name`, a one-line `description` without `: ` or ` #`, optional `argument-hint`), keep the instructions in the skill or persona it points to, add it to `.ai/commands/README.md`, and re-run the install script.
- A tool's command format is taken from its current docs, never guessed.
- A tool loads only the commands of the folder its session started in, so they are installed twice: in the repo (`install-commands.sh <tool>`) and in the KB (`install-commands.sh --kb <tool>`, run in the repo). The KB's adapters run the command against a layer's repo. Never edit an adapter by hand: change the command and re-run the script.
- Adapters are files outside `.ai/` (in the tool's own folder): install them when a human asks for it. Where the repo git-ignores its `.ai/`, the script keeps them local too (`.git/info/exclude`); after a restore of `.ai/`, re-run it ([[rule-keep-repo-ai-backed-up]]).
- Review commands measure code against `.ai/project/` and the documents it names, this layer's memory entries and the closest existing features, not a generic checklist, and stay short.
