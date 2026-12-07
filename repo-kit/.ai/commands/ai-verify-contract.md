---
name: ai-verify-contract
description: Check that the code's types, operations, routes and error codes match a spec's §3 contracts and §4.2 error modes exactly, and that each is tested (runs the .ai skill verify-contract)
argument-hint: "<SPEC-ID>"
---

# /ai-verify-contract

Runs the skill `.ai/skills/verify-contract/SKILL.md`; its instructions live there.

1. Unless already done in this session, read `.ai/ai.md` and follow its reading order.
2. Read `.ai/skills/verify-contract/SKILL.md` and follow it exactly.

**Arguments** (given with the command): the spec ID to check, e.g. `SPEC-Billing-002`. If none was given, ask the user which spec.
