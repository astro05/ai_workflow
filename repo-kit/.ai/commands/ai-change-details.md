---
name: ai-change-details
description: Document the purpose and reasoning behind code changes (why, requirements, what changed, how it works, impact), traced to the ticket, PRD, plan, spec and changelog (runs the .ai skill explain-change)
argument-hint: "[ticket-key | REQ-ID T-NN | SPEC-ID | commit-range | path] [base-branch-or-commit]"
---

# /ai-change-details

Runs the skill `.ai/skills/explain-change/SKILL.md`; its instructions live there.

1. Unless already done in this session, read `.ai/ai.md` and follow its reading order.
2. Read `.ai/skills/explain-change/SKILL.md` and follow it exactly. It is read-only: change no file.

**Arguments** (given with the command), all optional: what to document (a ticket key of the team's tracker, `REQ-<Module>-NNN` with an optional plan task `T-NN`, a spec ID such as `SPEC-<Module>-NNN`, a commit or commit range, or file paths), then the base branch or commit. Without them, it documents the current branch against the merge-base with the integration branch.
