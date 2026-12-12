---
name: review-task
description: Evidence-based review of one task against its ticket and comments, PRD, plan, spec ACs and this project's own architecture and conventions; runs the build and tests, checks that each changed test can fail, and ends in a verdict. Read-only, but for a temporary break that is put back.
---

# Skill: review-task

**Use when:** a full review of one task is wanted before acceptance or a PR (`/ai-review`). Wider than `review-change`: it also checks the ticket, PRD and plan, and runs the build and tests.

**Read-only.** Change no file (code, database scripts, config, specs, KB) during the review, and never change code to make a check pass. `.ai/hooks/policy.md` applies as always. The one exception is the temporary break of §3 *Can each changed test fail?*: a line is disabled to see its test go red, then put back, and the working tree ends as it began.

## 1. Gather

- **Task:** the argument (a ticket key, `REQ-<Module>-NNN [T-NN]` or a spec ID), else the ticket key in the branch name (`.ai/project/commit-conventions.md`), then the commits' `Refs:` footers and the KB spec changelog rows that name this branch. **Diff:** `git diff <base>...HEAD` plus uncommitted changes; base = the argument, else the merge-base with the integration branch. If the task can't be identified, ask.
- **Requirements:** the ticket in the team's tracker, its acceptance criteria and every comment (through the tool's tracker access; else ask the human to paste them). In `$KB`: the PRD documents, the plan (the §5 task, the §6 answers), the spec(s) (ACs, §3 contracts, §4 error modes and edge cases, §5 Verification Matrix) and the changelog. List each requirement with its source. The latest confirmed clarification wins; where sources still disagree, name the conflict instead of choosing. What is unavailable is reported as missing, and limits the review; never assume a requirement.
- **Project standards** (the only yardstick): `.ai/project/architecture.md` and `conventions.md` with the documents they name for the changed file types (including coding standards, a code review policy, a review guide or checklist, if the project has one: findings cite their rule numbers), this layer's `$KB/.ai/memory/` entries, `$KB/GLOSSARY.md`, and the one or two existing features most like this one, as the reference for patterns and conventions.

## 2. Review

Every finding needs evidence: `path:line`, a quoted requirement, or command output. Separate confirmed defects from risks and recommendations; no personal preferences.

A large change is never called ready after a spot check: read every changed file and every new commit.

- **Requirements:** each ticket criterion and clarification, one by one, is in the spec and implemented; decisions made after the ticket was written (answers, ticket comments, the PRD) are honoured; each declared difference from the spec is judged on its merits, and an undeclared one is a finding; nothing unrequested was added (scope creep), and no code arrives ahead of its callers; ambiguities and conflicts are named. Protocol work (OAuth, SCIM, LTI, …) is checked against the protocol itself: status codes, error bodies, filters.
- **Regression:** read every modified existing file, not only the new ones. Say what changes for users who never use the new feature. Review the full diff the merge would bring; in a stack of branches, also what the base branch pulls in. New per-user or per-tenant data: check what happens to it when its user or tenant is deleted or migrated.
- **Implementation:** trace each change through its callers and callees (entry point → service → data access), not only the diff. Check correctness, edge cases, data consistency and transactions, validation, error handling, logging, performance, resource use, and incomplete, duplicated or unused code. For auth, permissions, PII, input parsing, HTML or SQL, apply `.ai/agents/security-auditor.md`. Before rating a finding Critical or High, confirm a real caller reaches the path; a defect behind a guard that refuses every caller is reported as **latent**, naming the guard.
- **Test quality:** §3 below, plus: a positive control beside every refusal; cleanup runs when an assert fails and global state is reset even if setup throws; unique test data, no whole-table counts; a test name and summary that claim no more than the body checks.
- **Claims:** verify each claim in the PR description and in review replies against every code path it summarises, not one; recheck every number in the description.
- **Critical issues:** name which classes the change touches (security; privacy and data leaks; data loss or corruption; availability; integrations and access; primary user scenarios; billing and licence counts) and how each was verified. A touched, unverified security, privacy or data-loss class is Critical.
- **Patterns and conventions:** does the change structure, layer, name and organize its code the way the reference features and the project documents do? A deviation is a finding only when a documented rule or the established pattern says otherwise. Never recommend a pattern the project doesn't use, or a rewrite of working code, without a strong technical reason. Skip what the linters and analyzers enforce.
- **Project review policy:** if `.ai/project/` names a code review policy or checklist, rate each of its points (met / not met / not checkable / n/a, with evidence); an unmet point is also a finding.
- Keep the code review and the AC check apart (rule 00 invariant 11): read-only subagents with an empty context if the tool has them, else one after the other.

## 3. Verify

With the commands in `.ai/project/commands.md` only: build the affected projects, run their tests and each AC's tests (by the tag `<SPEC-ID>-AC-NN`, or the names its Verification Matrix row gives), and lint the changed files. An AC is **Passed** only with implementation evidence and a test that ran and passed. Whatever didn't run (CI-only tests, a shared database, no access) is **Not Verified**, with the reason.

**Can each changed test fail?** For every test the diff adds or changes, run step 4 of `.ai/skills/review-change/SKILL.md` in this session (not a subagent): name the production line the test checks, disable it, build and run that test, see it go red on the assert that states the behaviour, put the line back with the reverse edit, and confirm `git diff --stat` is what it was before. Unlike `review-change`, fix nothing here: a test that stays green, a control that ends in the same state as the refused case, and an assert that can't fail are findings (**High** when the test is the only one an AC names, else **Medium**), and an AC whose only tests can't fail is **Not Verified**.

## 4. Report

**Severity** (and rating): **Critical** / **High** = **must-fix**: security hole, data corruption, broken business logic or app; wrong behaviour, failed AC, transaction or concurrency issue, major architecture violation, breach of a written standard. **Medium** = **should-fix**: maintainability, performance, missing error handling. **Low** = **nit**: naming, formatting, documentation. A latent defect says which guard keeps it unreachable.
Each finding: severity and rating, defect / risk / recommendation, `path:line`, the issue, why it matters, the fix (what to change, where, why), and the rule number or AC it breaks.

1. **Summary**: status, files reviewed, build and test status, findings per severity.
2. **Requirement alignment**: ticket, comments, PRD, plan and spec against the implementation; protocol conformance; missing information.
3. **Findings**: most severe first. Then **Regression** (users who don't use the feature, the merge's full diff, data lifecycle), **Claims** (each PR claim and number, checked or wrong) and **Critical issues** (`| # | Class | Touched? | How verified |`).
4. **Patterns and conventions**: where the change departs from the project's architecture, patterns and conventions (and the project's review policy, point by point, if it has one).
5. **Acceptance criteria**: `| # | Criterion (ticket AC / <SPEC-ID> AC-NN) | Passed / Failed / Not Verified | Evidence |`
6. **Test results**: build, unit, integration, static analysis; what couldn't run, and why. Then one row per changed test: the line broken, and red / stayed green / not run.
7. **Recommendations**: prioritized.
8. **Verdict**: **ready** = **APPROVED** (no open Critical or High, every AC verified) or **APPROVED WITH SUGGESTIONS** (no open Critical or High, only non-blocking items) · **changes needed** = **CHANGES REQUIRED** (an open Critical or High, a failed AC, or an important requirement unverified, fixable in this PR) · **not ready** = **CHANGES REQUIRED** where a requirement, the design or an unverified critical issue needs rework. The verdict informs the human reviewer; it never replaces their approval.

Then stop. Fixes go through the developer loop (rule 00) when the human asks; a spec gap becomes an Open Question in the spec.
