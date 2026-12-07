# .ai/commands — slash commands for any AI tool

Tool-neutral definitions of this kit's slash commands. Each command is a short entry point to a skill or persona in `.ai/`; the instructions stay there.

| Command | Runs | Arguments |
|---|---|---|
| `/ai-review` | `.ai/skills/review-task`: full review of one task (ticket and comments, PRD, plan, ACs, code, patterns, conventions, build and tests) with a verdict | `[ticket-key \| REQ-ID T-NN \| SPEC-ID] [base-branch-or-commit]` |
| `/ai-change-details` | `.ai/skills/explain-change`: documents why, requirements, what changed, how it works and impact of a change | `[ticket-key \| REQ-ID T-NN \| SPEC-ID \| commit-range \| path] [base-branch-or-commit]` |
| `/ai-verify-contract` | `.ai/skills/verify-contract` | `<SPEC-ID>` |
| `/ai-sync-spec` | `.ai/skills/sync-spec` | `[base-branch-or-commit]` |
| `/ai-security-auditor` | persona `.ai/agents/security-auditor.md` | `[base-branch-or-commit]` |

## Use them in an AI tool

No tool reads this folder by itself: each looks for slash commands in its own folder. Install thin pointer files ("adapters") there, from the repo root:

```bash
bash .ai/scripts/install-commands.sh claude        # or: opencode, antigravity, all (several at once is fine)
bash .ai/scripts/install-commands.sh --list        # list the commands
bash .ai/scripts/install-commands.sh --kb claude   # the same commands for sessions started in the KB
```

A tool loads only the commands of the folder its session started in: install into this repo for sessions started here, with `--kb` for sessions started in the KB. The KB's adapters run a command against one layer's repo, `$REPO[<layer>]` (`$KB/_kb/kb.conf`), with every git, build and test command run from its root. A KB with several layers takes the layer as the first argument (`/ai-review backend <task>`); one install serves every layer whose repo has the command.

| Tool | Adapter written to | Run it with |
|---|---|---|
| Claude Code | `.claude/skills/<name>/SKILL.md` | `/<name> <arguments>` |
| OpenCode | `.opencode/commands/<name>.md` | `/<name> <arguments>` |
| Antigravity | `.agents/skills/<name>/SKILL.md` (Agent Skills standard) | `/<name>` in the Agent chat, arguments typed after it |
| Any other tool | — | "Run `.ai/commands/<name>.md` with: <arguments>" |

- Each adapter only points to `.ai/commands/<name>.md`, so a change to a command's steps needs no re-install. Re-run the script after adding a command or changing its `description` or `argument-hint`, and after `.ai/` was restored.
- **Tracked when `.ai/` is, local when it isn't.** Normally the adapters are committed with the repo, so the whole team gets them. If the repo git-ignores `.ai/` (the kit installed locally), the script also lists each adapter in `.git/info/exclude`: it never shows in `git status`, is never committed, and whatever deletes ignored files deletes it together with `.ai/`. Restore `.ai/` from the KB (`bash _kb/scripts/repo-ai.sh restore <layer>`, run there), then re-run the script.
- The adapter formats follow each tool's own docs: Claude Code skills (`description`, `argument-hint`, `$ARGUMENTS`), OpenCode commands (`description`, `$ARGUMENTS`), Agent Skills (`name` + `description`). Check the tool's current docs before relying on one; they change.
- Another tool: check its docs for where it reads project commands and their format, then add it to the script. Never guess a format. A tool whose config folder `.ai/hooks/policy.md` protects (e.g. `.cursor/`) is set up by a human.

## Add a command

1. Create `ai-<name>.md` in this folder. The `ai-` prefix marks the kit's commands and keeps them apart from the team's and the tools' own.
   - Frontmatter: `name` (the file name without `.md`), `description` (one line: what it does and when; no `: ` and no ` #`, so every tool parses it), optional `argument-hint`.
   - Body: which skill or persona it runs, the steps, and what the arguments mean. Call them "the arguments": each tool's adapter passes them in its own way.
2. Add a row to the table above, re-run the install script for your tools, and back up `.ai/` if the repo ignores it.
