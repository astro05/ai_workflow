---
name: review-task
description: Evidence-based review of one task against its ticket and comments, PRD, plan, spec ACs and this project's own architecture and conventions; runs the build and tests and ends in a verdict. Read-only.
---

# Skill: review-task

**Use when:** a full review of one task is wanted before acceptance or a PR (`/ai-review`). Wider than `review-change`: it also checks the ticket, PRD and plan, and runs the build and tests.

**Read-only.** Change no file (code, database scripts, config, specs, KB) during the review, and never change code to make a check pass. `.ai/hooks/policy.md` applies as always.

## 1. Gather

- **Task:** the argument (a ticket key, `REQ-<Module>-NNN [T-NN]` or a spec ID), else the ticket key in the branch name (`.ai/project/commit-conventions.md`), then the commits' `Refs:` footers and the KB spec changelog rows that name this branch. **Diff:** `git diff <base>...HEAD` plus uncommitted changes; base = the argument, else the merge-base with the integration branch. If the task can't be identified, ask.
- **Requirements:** the ticket in the team's tracker, its acceptance criteria and every comment (through the tool's tracker access; else ask the human to paste them). In `$KB`: the PRD documents, the plan (the §5 task, the §6 answers), the spec(s) (ACs, §3 contracts, §4 error modes and edge cases, §5 Verification Matrix) and the changelog. List each requirement with its source. The latest confirmed clarification wins; where sources still disagree, name the conflict instead of choosing. What is unavailable is reported as missing, and limits the review; never assume a requirement.
- **Project standards** (the only yardstick): `.ai/project/architecture.md` and `conventions.md` with the documents they name for the changed file types (including a code review policy or checklist, if the project has one), this layer's `$KB/.ai/memory/` entries, `$KB/GLOSSARY.md`, and the one or two existing features most like this one, as the reference for patterns and conventions.

## 2. Review

Every finding needs evidence: `path:line`, a quoted requirement, or command output. Separate confirmed defects from risks and recommendations; no personal preferences.

- **Requirements:** each ticket criterion and clarification is in the spec and implemented; nothing unrequested was added; ambiguities and conflicts are named.
- **Implementation:** trace each change through its callers and callees (entry point → service → data access), not only the diff. Check correctness, data consistency and transactions, validation, error handling, logging, performance, and incomplete, duplicated or unused code. For auth, permissions, PII, input parsing, HTML or SQL, apply `.ai/agents/security-auditor.md`.
- **Patterns and conventions:** does the change structure, layer, name and organize its code the way the reference features and the project documents do? A deviation is a finding only when a documented rule or the established pattern says otherwise. Never recommend a pattern the project doesn't use, or a rewrite of working code, without a strong technical reason. Skip what the linters and analyzers enforce.
- **Project review policy:** if `.ai/project/` names a code review policy or checklist, rate each of its points (met / not met / not checkable / n/a, with evidence); an unmet point is also a finding.
- Keep the code review and the AC check apart (rule 00 invariant 11): read-only subagents with an empty context if the tool has them, else one after the other.

## 3. Verify

With the commands in `.ai/project/commands.md` only: build the affected projects, run their tests and each AC's tests (by the tag `<SPEC-ID>-AC-NN`, or the names its Verification Matrix row gives), and lint the changed files. An AC is **Passed** only with implementation evidence and a test that ran and passed. Whatever didn't run (CI-only tests, a shared database, no access) is **Not Verified**, with the reason.

## 4. Report

**Severity:** **Critical**: security hole, data corruption, broken business logic or app. **High**: wrong behaviour, failed AC, transaction or concurrency issue, major architecture violation. **Medium**: maintainability, performance, convention violation, missing error handling. **Low**: naming, formatting, documentation.
Each finding: severity, defect / risk / recommendation, `path:line`, the issue, why it matters, the fix, the related AC.

1. **Summary**: status, files reviewed, build and test status, findings per severity.
2. **Requirement alignment**: ticket, comments, PRD, plan and spec against the implementation; missing information.
3. **Findings**: most severe first.
4. **Patterns and conventions**: where the change departs from the project's architecture, patterns and conventions (and the project's review policy, point by point, if it has one).
5. **Acceptance criteria**: `| # | Criterion (ticket AC / <SPEC-ID> AC-NN) | Passed / Failed / Not Verified | Evidence |`
6. **Test results**: build, unit, integration, static analysis; what couldn't run, and why.
7. **Recommendations**: prioritized.
8. **Verdict**: **APPROVED** (no open Critical or High, every AC verified) · **APPROVED WITH SUGGESTIONS** (no open Critical or High, only non-blocking items) · **CHANGES REQUIRED** (an open Critical or High, a failed AC, or an important requirement unverified). The verdict informs the human reviewer; it never replaces their approval.

Then stop. Fixes go through the developer loop (rule 00) when the human asks; a spec gap becomes an Open Question in the spec.
