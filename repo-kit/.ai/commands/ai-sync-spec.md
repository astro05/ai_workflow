---
name: ai-sync-spec
description: Find drift between this branch's code changes and the specs that own them, classify each as a code defect, spec gap or orphan, and report how to reconcile it (runs the .ai skill sync-spec)
argument-hint: "[base-branch-or-commit]"
---

# /ai-sync-spec

Runs the skill `.ai/skills/sync-spec/SKILL.md`; its instructions live there.

1. Unless already done in this session, read `.ai/ai.md` and follow its reading order.
2. Read `.ai/skills/sync-spec/SKILL.md` and follow it exactly.

**Arguments** (given with the command): the base branch or commit to compare against. If none was given, use the skill's default (the integration branch).
