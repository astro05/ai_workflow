# ai_workflow — Spec-Driven Development kit for AI agents

A tool-neutral workflow that lets AI agents (Claude Code, Codex, Cursor, Copilot, Gemini CLI, OpenCode, Aider, …) take a business requirement from its documents to an approved plan, approved specs and tested code, with human gates in between and a full trace of every change.

It is the generic form of a workflow proven in production: one **knowledge base** repo plus one or more **product repos** (layers, e.g. a backend and a frontend), each with its own `.ai/` folder.

```
<parent>/
├── ProjectKB/      ← kb-kit/     requirements (PRD) → plans → specs per layer, map, memory, validator
├── backend/        ← repo-kit/   code + .ai/ (rules, personas, skills, project docs); specs live in the KB
└── frontend/       ← repo-kit/   same kit, LAYER=frontend; consumes the backend's §3 contracts
```

## The model in one page

| Stage | Where (in the KB) | Who | Gate |
|---|---|---|---|
| 1. PRD | `<Module>/PRD/NNN-slug/` — the documents as received + a `README.md` | human drops files; agent files them | — |
| 2. Planning | `<Module>/Planning/NNN-slug/plan.md` — understanding, findings, approach, impact per layer, work breakdown, questions for the product owner | agent | product owner answers; human sets `Approved` |
| 3. Specs | `<Module>/Implementation/<Layer>/NNN-slug/spec.md` — one per module and layer, providers first | agent, as the repo's `spec-architect` | human sets `Approved` (spec + index) |
| 4. Code | task by task (plan §5: small end-to-end tasks with their dependencies, provider part first); in each repo, its rule 00 developer loop (red → green one AC at a time at the spec's agreed test entry points → verify + code review → log) | agent, as the repo's `test-engineer` / `core-engineer` | build, tests, lint, review, validator green; human reviews each task |
| Trace | `changelog.md` next to each spec (every code change, with files and commit), plan §5 task status, `*-SPEC-INDEX.md`, `MODULE-MAP.md` | agent, in the same change | `validate-kb.sh` |

Key rules: plan before spec, spec before code, humans approve, a consumer layer never invents a provider API, requirement documents are read-only, agents never push, subagents only explore and review, one shared business language (`GLOSSARY.md`) across every layer, and every correction a human gives is recorded once in the KB's `.ai/memory/` (and turned into an automated check when it is mechanical) so no agent repeats it.

Session entrypoints:
- Started in the **KB**: `.ai/ai.md` → skill `implement-requirement` drives a requirement through every layer (persona `delivery-lead`), switching into each repo's own `.ai/` for its steps.
- Started in a **repo**: `.ai/ai.md` → that layer only (`intake-requirement`, `new-spec`, the developer loop, `verify-contract`, `sync-spec`, …).

## What's in this repo

| Path | Copy to | Contents |
|---|---|---|
| `kb-kit/` | the root of a new KB repo (e.g. `ProjectKB/`) | `README.md`, `CLAUDE.md` + `AGENTS.md` (loaders), `.gitattributes`, `MODULE-MAP.md`, `GLOSSARY.md`, one `*-SPEC-INDEX.md` per layer, `.ai/` (ai.md, TOOLS.md, rule 00 orchestration, `delivery-lead`, skills `init-kb` / `plan-requirement` / `implement-requirement` / `hand-off-session` / `improve-workflow`, plan template, `memory/` with the starter entries every project keeps), `_decisions/` (decision records), `_kb/` (`kb.conf` layers, `validate-kb.sh`, `repo-ai.sh`, `memory-hook.sh` (loads and enforces `.ai/memory/` in Claude Code), templates), `_cross-cutting/` |
| `repo-kit/` | the root of each product repo | `CLAUDE.md` + `AGENTS.md` (loaders), `.ai/` (ai.md, TOOLS.md, `kb.conf`, `project/` templates, rules 00–03, 4 personas, 11 skills incl. `review-change`, `review-task`, `explain-change` and `fix-bug`, `commands/` (the tool-neutral slash commands `/ai-review`, `/ai-change-details`, `/ai-sync-spec`, `/ai-verify-contract`, `/ai-security-auditor`), the spec template, `scripts/validate-specs.sh` and `scripts/install-commands.sh`; the spec-index template is the KB's `_kb/templates/spec-index-template.md`) |
| `_staging/` | see below | the files of both kits that live under `.claude/` and `.ai/hooks/` |
| `tests/run.sh` | — | self-tests for the KB validator, `repo-ai.sh`, `install-commands.sh`, `memory-hook.sh` and the Claude Code policy hook (not part of either kit) |
| `prompts.md` | — | a one-off prompt template for teams not using the kit |

### `_staging/` (install step)

The policy hook these kits ship protects every `.claude/` settings file and `.ai/hooks/` folder it can see, including copies of the kits, so agents can't write those files. They are kept here under renamed folders (`dot-claude` = `.claude`, `dot-ai/hooks` = `.ai/hooks`). `.ai/hooks/` (the policy) is needed with **every** AI tool; `.claude/` only with Claude Code. Install them by hand:

```bash
cp -r _staging/kb-kit/dot-claude/.    kb-kit/.claude/      # or straight into your KB
cp -r _staging/kb-kit/dot-ai/hooks/.  kb-kit/.ai/hooks/
cp -r _staging/repo-kit/dot-claude/.  repo-kit/.claude/
cp -r _staging/repo-kit/dot-ai/hooks/. repo-kit/.ai/hooks/
```

## Install

1. **Create the KB.** Copy `kb-kit/` (plus its staged `.claude/` and `.ai/hooks/`) into a new git repo, e.g. `ProjectKB/`.
   - Edit `_kb/kb.conf`: one row per layer (`layer folder prefix index repo consumes`). The default is `backend` (`SPEC-*`) and `frontend` (`FE-*`, consumes backend). One repo only? Keep one row and delete the other index file and map column.
   - Edit `.claude/settings.json` → `additionalDirectories` to the repo paths.
   - Review `.ai/hooks/policy.md`.
2. **Install the repo kit** in each product repo. If the repo already has a `CLAUDE.md` / `AGENTS.md`, first rename it to `CLAUDE.pre-sdd.md` / `AGENTS.pre-sdd.md` (`init-project` moves its content into `.ai/project/` and deletes it). Then copy `repo-kit/` (plus its staged files) into the repo root. Set `.ai/kb.conf` (`KB=../ProjectKB`, `LAYER=<layer>`), the KB path in `CLAUDE.md`, and `additionalDirectories` in `.claude/settings.json`.
3. **First KB session** (in the KB): `Work with the .ai folder: read .ai/ai.md and initialize this knowledge base.` → `init-kb` creates module folders, indexes and map rows.
4. **First session in each repo:** `Work with the .ai folder: read .ai/ai.md and initialize this project.` → `init-project` fills `.ai/project/`, the index's *Project paths* (test tag, commands), and drafts the baseline spec `<PREFIX>-001`. Review and approve it.
5. **Slash commands (optional).** In each repo: `bash .ai/scripts/install-commands.sh claude` (or `opencode`, `antigravity`, `all`) writes a thin pointer per command into the tool's own folder; add `--kb` (in one repo) to install them for sessions started in the KB. Commit the files it writes. See `repo-kit/.ai/commands/README.md`.
6. **Deliver:** drop a requirement into `<Module>/PRD/` and, in the KB: `Task: implement the new requirement in <Module>/PRD/ (run .ai/skills/implement-requirement).` The human-side checklist is in `kb-kit/.ai/TOOLS.md`.

**A repo you can't add tracked files to** (shared with teams that don't use the kit): install only `repo-kit/.ai/` there and git-ignore it (leave the repo's own `CLAUDE.md` / `AGENTS.md` alone, and start sessions in the KB). That `.ai/` has no git history and a clean build can delete it, so keep its copy in the KB: `bash _kb/scripts/repo-ai.sh backup <layer>` after every change to it, `restore <layer>` when it is gone. The slash-command adapters stay local there as well (the install script lists them in `.git/info/exclude`).

Environment overrides: `SDD_KB` (KB path, for repos), `SDD_REPO_<LAYER>` (repo path, for the KB, e.g. `SDD_REPO_BACKEND`).

## Slash commands

Short entry points to the kit's skills, usable once step 5 of *Install* has run. Type them in the AI tool's chat.

| Command | What it does | Arguments |
|---|---|---|
| `/ai-review` | Full review of one task against its ticket and comments, PRD, plan, acceptance criteria and the project's own patterns and conventions, with build and tests; ends in a verdict | `[ticket-key \| REQ-ID T-NN \| SPEC-ID] [base-branch-or-commit]` |
| `/ai-change-details` | Documents a change for a reviewer, a PR or a hand-over: why, requirements, what changed, how it works, impact | `[ticket-key \| REQ-ID T-NN \| SPEC-ID \| commit-range \| path] [base-branch-or-commit]` |
| `/ai-sync-spec` | Finds drift between the branch's code changes and the specs that own them, and reports how to reconcile it | `[base-branch-or-commit]` |
| `/ai-verify-contract` | Checks that the code's types, operations, routes and error codes match a spec's contracts, and that each is tested | `<SPEC-ID>` |
| `/ai-security-auditor` | Read-only security review of the current diff and its owning spec | `[base-branch-or-commit]` |

- **In a repo:** `/ai-review PROJ-123`, `/ai-verify-contract SPEC-Billing-002`.
- **In the KB:** the same commands, run against one layer's repo. With several layers, name the layer first: `/ai-review backend PROJ-123`.
- **A tool without an adapter:** say "Run `.ai/commands/<name>.md` with: <arguments>" (from the KB: `<repo>/.ai/commands/<name>.md`).

Each command is defined once in `repo-kit/.ai/commands/`; its `README.md` explains how to add one and how each tool adopts them. Everything else is asked for in plain words: the "what to say" tables are in `kb-kit/.ai/TOOLS.md` and `repo-kit/.ai/TOOLS.md`.

## Requirements

- Bash 3.2+ for the validators (Git Bash on Windows).
- Claude Code's policy hook is PowerShell: it runs `pwsh` (PowerShell 7) if installed, otherwise the Windows PowerShell built into Windows. On macOS/Linux install PowerShell 7; without any PowerShell the hook blocks every tool call and says why. Other tools implement `.ai/hooks/policy.md` through their own settings (the agent proposes the config on its first session).
- CI: run `bash .ai/scripts/validate-specs.sh` in each repo (with the KB checked out next to it), plus branch protection, as the backstop for every tool. The policy's shell rules are a best-effort pattern match; CI and branch protection are what no agent can get around.

## Changing the kits

Run `bash tests/run.sh` after changing the validator, a script (`repo-ai.sh`, `install-commands.sh`), a command in `repo-kit/.ai/commands/`, a `policy.md` or the hook. It builds a scratch KB and repo, checks that a valid fixture passes and that each kind of broken trace fails, runs backup / restore / status of a repo's `.ai/`, installs the slash commands into a repo and into the KB, and feeds the policy hook allowed and blocked tool calls (skipped without PowerShell). Add a case for every bug you fix.

## Upgrading a project that uses the old single-repo kit (`specs/` inside the repo)

1. Create a KB from `kb-kit/` with one layer whose `prefix` is `SPEC`.
2. Move each `specs/NNN-slug/` to `_cross-cutting/Implementation/<Layer>/NNN-slug/` (or to `<Module>/Implementation/<Layer>/` with an ID `SPEC-<Module>-NNN`), move the rows of `specs/SPEC-INDEX.md` into the layer index (adding the Folder column), and list every spec in `MODULE-MAP.md` → *Specs without a requirement*.
3. Replace the repo's `.ai/` with `repo-kit/.ai/`, set `.ai/kb.conf`, and run `init-project` (it keeps existing specs and only fills what is missing).
4. `bash _kb/scripts/validate-kb.sh` must exit 0.

