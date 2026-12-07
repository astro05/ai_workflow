---
name: explain-change
description: Document the purpose and reasoning of a set of code changes (why, which requirements, what changed, how it works, the impact), traced to the ticket, PRD, plan, spec and changelog. Read-only.
---

# Skill: explain-change

**Use when:** someone needs to understand a change: a reviewer, a PR description, a ticket comment, a hand-over (`/ai-change-details`). It explains the change; to judge it, use `review-task`.

**Read-only.** Change no file. The document goes in the reply; save it to a file only where the human says.
**For text that goes into the repo or its tracker** (a PR description, a commit message, a ticket comment), follow rule 03 and `.ai/project/commit-conventions.md` on which IDs may appear there, and check `$KB/.ai/memory/` for the team's choice.

## 1. Gather

- **Scope:** the argument (a ticket key, `REQ-<Module>-NNN [T-NN]`, a spec ID, a commit or range, or file paths), else the current branch: `git diff <base>...HEAD` plus uncommitted changes; base = the argument, else the merge-base with the integration branch (`.ai/project/commit-conventions.md`). Read the commit messages; tie commits to specs through their `Refs:` footers and the spec changelog rows that name the branch and commit.
- **Reasons and requirements:** the ticket in the team's tracker and its comments (through the tool's tracker access; else ask the human, or report them missing). In `$KB`: the PRD, the plan (the §5 task, the §6 answers), the owning spec(s) (ACs, §3 contracts, §4 rules, decisions) and their `changelog.md` rows for this work, the `$KB/_decisions/` records that touch it, and `$KB/GLOSSARY.md` for the terms.
- **Code:** read each changed file around the change, trace it to its callers, callees and consumers (entry point → service → data access), and find the tests that cover it.

## 2. Rules

- Back every statement with evidence: `path:line`, a requirement quoted with its ID, a commit, or a changelog row. Never invent a motive: a change without a documented reason is listed as such, for the human to confirm.
- Cover every changed file. Group files into logical changes when a change spans several files.
- Use the glossary's terms and plain language that a reader outside the team can follow. Where the change follows an existing project pattern, name the code it follows.
- Describe; don't review. Note an observed risk under Impact and leave judgement to `review-task`.
- As long as the change needs: a one-file fix gets a few lines per section.

## 3. Document

```markdown
# Change details: <task or branch>
Scope: <base>…<head>, N commits, N files. Sources: <ticket, REQ, plan task, SPEC versions>. Missing: <what couldn't be read>.

## Why
The problem or need, and why changing the code answers it (ticket, PRD, plan, decisions).

## Requirements
| Requirement | Source | Addressed by |
|---|---|---|
| ticket AC / <SPEC-ID> AC-NN / technical need | ticket, PRD, plan §, spec § | change #, files |
Changes with no documented requirement: <list, or none>.

## What Changed
1. <Logical change>: what was added, modified or removed, and why this way; files with their key lines.
2. …

| File | A/M/D/R | Change # | Summary |
|---|---|---|---|

## How It Works
The new or changed logic step by step, from entry point to data: control flow, data model and schema, contracts (APIs, messages), validation and error handling, configuration, caching, concurrency, security checks, and each design decision with its documented reason.

## Impact
- Existing behaviour that changes: for whom, before → after.
- Related components: callers, consumers, other modules and layers (with `path` evidence).
- Data and database, contracts and backward compatibility, configuration and deployment steps.
- Performance, security, localization, accessibility, where touched.
- Tests that cover it (the ACs whose Verification Matrix rows name them) and what stays untested.
- Risks and follow-ups observed.
```
