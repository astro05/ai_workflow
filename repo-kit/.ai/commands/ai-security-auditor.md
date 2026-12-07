---
name: ai-security-auditor
description: Security review of the current diff and its owning spec (trust boundaries, authorization, data leakage) as the .ai persona security-auditor, read-only, reporting findings
argument-hint: "[base-branch-or-commit]"
---

# /ai-security-auditor

Runs the persona `.ai/agents/security-auditor.md`; its instructions live there.

1. Unless already done in this session, read `.ai/ai.md` and follow its reading order.
2. Read `.ai/agents/security-auditor.md` and act as that persona, following it exactly.
3. Review the diff (committed and uncommitted changes) together with the spec that owns it.

**Arguments** (given with the command): the base branch or commit to compare against. If none was given, use the merge-base with the integration branch named in `.ai/project/commit-conventions.md`.
