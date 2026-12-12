---
name: ai-review
description: Evidence-based review of one task against its ticket and comments, PRD, plan and acceptance criteria and this project's own patterns and conventions, with build and tests, ending in a verdict (runs the .ai skill review-task)
argument-hint: "[ticket-key | REQ-ID T-NN | SPEC-ID] [base-branch-or-commit]"
---

# /ai-review

Runs the skill `.ai/skills/review-task/SKILL.md`; its instructions live there.

1. Unless already done in this session, read `.ai/ai.md` and follow its reading order.
2. Read `.ai/skills/review-task/SKILL.md` and follow it exactly. It is read-only: change no file during the review, except for the temporary break of its §3 (*Can each changed test fail?*), which is put back.

**Arguments** (given with the command), all optional: the task (a ticket key of the team's tracker, `REQ-<Module>-NNN` with an optional plan task `T-NN`, or a spec ID such as `SPEC-<Module>-NNN`), then the base branch or commit. Without a task, the skill finds it from the branch name and its commits' `Refs:` footers; without a base, it uses the merge-base with the integration branch.
