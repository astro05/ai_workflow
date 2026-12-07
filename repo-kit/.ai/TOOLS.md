# Using `.ai/` with any AI tool

> For humans. AI agents: read `.ai/ai.md` instead.

Claude Code loads `.ai/` through `CLAUDE.md`, and tools that read `AGENTS.md` (Codex, Cursor, Copilot, OpenCode, Aider, …) are pointed to it there. Any other tool needs to be told at the start of each session.
This works the same way in Claude Code, Codex, OpenCode, Antigravity, Cursor, Copilot, Gemini CLI, Aider, and any other agent that can read files.

Requirements, plans and specs are **not in this repo**. They live in the shared knowledge base (the KB), next to this repo or wherever `SDD_KB` points (see `.ai/kb.conf`).

## 0. Install in a repo

1. If the repo already has a `CLAUDE.md` or `AGENTS.md`, rename it to `CLAUDE.pre-sdd.md` / `AGENTS.pre-sdd.md` first (`init-project` moves its content into `.ai/project/`). Then copy `.ai/`, `CLAUDE.md` and `AGENTS.md` into the repo root, plus the two folders the kit keeps under `_staging/repo-kit/` (the policy hook would block agents from writing them): `dot-ai/hooks/` → `.ai/hooks/` (needed by every tool) and, for Claude Code, `dot-claude/` → `.claude/`. See the kit's top-level `README.md`. `CLAUDE.md` is loaded by Claude Code; `AGENTS.md` by Codex, Cursor, Copilot, OpenCode, Aider and others.
2. Put the KB next to the repo, or set the environment variable `SDD_KB` to its path. Set `KB` and `LAYER` in `.ai/kb.conf`; `LAYER` must have a row in `$KB/_kb/kb.conf`. Your AI tool must be allowed to read and write the KB: in Claude Code, `.claude/settings.json` → `permissions.additionalDirectories` (or `claude --add-dir <path>`); other tools need the equivalent "additional workspace folder" setting. Adjust the KB path in `CLAUDE.md` too.
3. Claude Code's policy hook needs PowerShell: it runs `pwsh` (PowerShell 7) if installed, otherwise Windows PowerShell. On macOS/Linux install PowerShell 7; without it the hook blocks every tool call and says why.
4. Review `.ai/hooks/policy.md`, which lists what agents may never do (git push, destructive DB commands, secrets, …), and adjust it for this repo. In its first session, the agent implements it in its own tool's settings and asks you to approve the diff.
5. Start the first session with:
   ```
   Work with the .ai folder: read .ai/ai.md and initialize this project.
   ```
   The agent runs `init-project`: it fills `.ai/project/` (moving an existing `CLAUDE.md` / `AGENTS.md` there verbatim), records paths and commands in the KB's spec index, and drafts the baseline spec `<PREFIX>-001`. Review that spec and approve it.

This works for new and existing repos. In an existing repo, current code is left alone until a task changes it.

## 1. Start every session with

```
Work with the .ai folder: read .ai/ai.md first and follow its reading order.
Task: <your task>
```

In tools that support `@` file mentions (most of them), `@.ai/ai.md` attaches the file directly:

```
@.ai/ai.md  Task: <your task>
```

To take one requirement through every layer in one session, start the tool in the KB instead (see the KB's `.ai/TOOLS.md`).

## 2. Pick a persona or skill for the task

| Want | Say |
|---|---|
| A new requirement arrived | Save it in `<KB>/<Module>/PRD/`, then: "Run `.ai/skills/intake-requirement/SKILL.md` for the new file in `<Module>/PRD/`". The agent writes the plan in `<KB>/<Module>/Planning/NNN-slug/plan.md`; answer its questions and set its `Status: Approved` before specs are drafted |
| Turn an idea into a spec | "Act as `.ai/agents/spec-architect.md`. New spec for: <feature>" |
| Scaffold a spec folder | "Run the skill `.ai/skills/new-spec/SKILL.md` for: <module>" |
| Implement | "Implement <SPEC-ID> AC-01..AC-03" (the agent alternates `test-engineer` and `core-engineer`, one AC per red → green cycle) |
| Write tests | "Act as `.ai/agents/test-engineer.md` for <SPEC-ID>" |
| Review a branch | "Run `.ai/skills/review-change/SKILL.md` since <branch or commit>" (Standards + Spec, reported separately) |
| Document a change (for a reviewer, PR or hand-over) | `/ai-change-details <task>` or "Run `.ai/skills/explain-change/SKILL.md` for <task>" (why, requirements, what changed, how it works, impact) |
| Full review of a task before acceptance | `/ai-review <task>` or "Run `.ai/skills/review-task/SKILL.md` for <task>" (ticket and comments, PRD, plan, ACs, code, patterns, conventions, build and tests; ends with a verdict) |
| Fix a bug | "Run `.ai/skills/fix-bug/SKILL.md`: <symptom>" |
| Check code vs. spec | `/ai-sync-spec` or "Run `.ai/skills/sync-spec/SKILL.md` on this branch" |
| Check contracts | `/ai-verify-contract <SPEC-ID>` or "Run `.ai/skills/verify-contract/SKILL.md` for <SPEC-ID>" |
| Security review | `/ai-security-auditor` or "Act as `.ai/agents/security-auditor.md` and review this diff" |
| Debug a failing run | "Run `.ai/skills/troubleshoot/SKILL.md`: <symptom>" |

**Slash commands.** The `/ai-…` commands are defined once, tool-neutrally, in `.ai/commands/` (its `README.md` lists them; `<task>` is a ticket key, `REQ-ID T-NN` or a spec ID). Install them into your tool from the repo root with `bash .ai/scripts/install-commands.sh claude` (or `opencode`, `antigravity`, `all`) and commit the files it writes; in any other tool, say "Run `.ai/commands/<name>.md`". A tool only loads the commands of the folder its session started in; for sessions started in the KB, `bash .ai/scripts/install-commands.sh --kb claude` installs the same commands there. If this repo git-ignores `.ai/`, the commands stay local too (the script lists them in `.git/info/exclude`): re-run it after restoring `.ai/`.

## 3. Long sessions

Agents forget instructions as context fills up. If an agent starts skipping the spec loop, say:
```
Re-read .ai/rules/00-spec-driven-rules.md and continue.
```

## 4. Approve plans and specs yourself

Agents only draft. You change `Status: Draft` → `Approved` in the plan (`<KB>/<Module>/Planning/NNN-slug/plan.md`), and in each `<KB>/<Module>/Implementation/<Layer>/NNN-*/spec.md` and its row in the layer's spec index, then tell the agent to continue.

## 5. See what implements what

`<KB>/MODULE-MAP.md` lists, per module, every requirement with its plan, the specs of every layer that implement it, and its trace status. Each spec's `changelog.md` logs every code change made against it.

## 6. Teach the agents once

When you correct an agent with something that applies beyond the task (a fix, a pattern, a convention), it records it in `<KB>/.ai/memory/` so later sessions, in every repo, follow it.
