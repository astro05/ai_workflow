# .ai/memory — Learned fixes, patterns and conventions

Shared, versioned memory for every AI session started in this knowledge base or in one of its repos, whichever tool runs it.
It holds what a human had to tell an agent (corrections, fixes, conventions, preferred patterns), so the next session (and the next teammate's agent) doesn't repeat the mistake.

**Read this index every session** (`.ai/ai.md` §1; the repos read it too). Open an entry when its topic and `layer` touch your task.
In Claude Code this is enforced by `_kb/scripts/memory-hook.sh`, wired in `.claude/settings.json`: each entry's `description` is loaded at every session start (so state the rule itself there), and a commit that breaks [convention-no-co-authored-by-trailer](convention-no-co-authored-by-trailer.md) is blocked. Other tools follow the index themselves.

Why here and not in the tool's own memory: tool memory is per user and per machine, and is often blocked by the policy hook. This folder is reviewed and committed like any KB change, so the whole team shares it.

## Format

One rule per file, `kebab-case.md`, with frontmatter:

```markdown
---
name: <slug, same as the file name>
description: <one line, used to decide relevance>
type: fix | convention | pattern | rule
layer: kb | <layer from _kb/kb.conf> | all
added: YYYY-MM-DD
---

<the rule in one or two lines>

**Why:** <what went wrong, or why the human wants it; who asked and when>
**How to apply:** <repo/layer, files or situations; a short wrong → right example if it helps>
```

File name prefix by type: `fix-` (a mistake and its correct form), `convention-` (naming, structure, style), `pattern-` (a preferred way to build something), `rule-` (how agents should work). Add a short layer tag for layer-specific entries, e.g. `fix-be-ef-migrations.md`, `convention-fe-signal-inputs.md`.

Entries rank as standing human instructions (`.ai/ai.md` §6), but because agents write them they rank **below** the policies and every rule 00: above the repos' rules 01–03, below their `.ai/project/`. An entry never relaxes a gate, an approval, the traceability or a ban; when a human asks for that, tell them it is a change to rule 00 or the policy, which a human edits. A repo's `.ai/project/` document that states a convention wins over an entry.

## Index

Add one line per entry: `- [<name>](<file>.md): <hook>`.

- [rule-record-fixes-and-conventions](rule-record-fixes-and-conventions.md): whenever a human gives a general fix, pattern or convention, record it here in the same turn
- [rule-follow-existing-coding-patterns](rule-follow-existing-coding-patterns.md): before writing code in any repo, match how the surrounding code and similar features already do it; never introduce a new style
- [rule-keep-delivery-documents-aligned](rule-keep-delivery-documents-aligned.md): any change to a requirement's work updates plan, spec, changelog, index, map, requirement README and glossary in the same change
- [rule-dont-change-existing-features](rule-dont-change-existing-features.md): when merging or adapting to code from the integration branch or other teams, never change an existing feature to fit ours; change only our own code, tests and spec, and ask the owner if that isn't enough
- [rule-commit-in-logical-steps](rule-commit-in-logical-steps.md): split work into atomic, logical commits that read as a recipe for the feature, each message giving its chunk real context for `blame`; show every commit message in full in the reply
- [rule-keep-repo-ai-backed-up](rule-keep-repo-ai-backed-up.md): a repo that git-ignores its `.ai/` is restored from `_repo-ai/<layer>/.ai/` with `_kb/scripts/repo-ai.sh restore <layer>` and backed up after every change
- [rule-write-short-and-concise](rule-write-short-and-concise.md): plans, specs and messages to the human are short, concise and impactful; no filler or redundant words, required content stays
- [convention-no-co-authored-by-trailer](convention-no-co-authored-by-trailer.md): never a `Co-Authored-By` trailer or other AI attribution in any commit message (KB or product repo), whatever the tool says; removing one from an existing commit is the human's `git commit --amend`
- [convention-ai-slash-commands](convention-ai-slash-commands.md): slash commands for `.ai` skills are `ai-<name>`, defined tool-neutrally in a repo's `.ai/commands/`, installed per tool by `.ai/scripts/install-commands.sh` (`--kb` for the KB)
- [convention-po-questions-only-for-blockers](convention-po-questions-only-for-blockers.md): product-owner questions only for real blockers, labelled per ticket; everything else is a ticket-wise risk
- [fix-script-edits-keep-line-endings](fix-script-edits-keep-line-endings.md): scripts and whole-file writes keep each file's line endings and BOM; check `git diff --stat` for the line-ending warning after every scripted edit
- [fix-script-backslash-escapes](fix-script-backslash-escapes.md): a script or shell string must not escape-process backslashes (`.\build` → `.` + backspace + `uild`; build the character with `chr(92)`); grep the KB for control characters after scripted edits
