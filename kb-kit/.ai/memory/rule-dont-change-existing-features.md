---
name: rule-dont-change-existing-features
description: When merging or adapting to code from the integration branch or other teams, never change an existing feature to fit ours; adapt our own code, tests and spec instead, and ask if that isn't enough
type: rule
layer: all
added: YYYY-MM-DD
---

Never change an existing feature (code another team built, or that is already on the integration branch) to make our requirement's work fit it, even when a check of ours flags it. Change only what our requirement's own work added: its code, its tests, its spec. If that isn't enough, stop and ask the owner.

**Why:** Another team's feature has its own owners, tests and users. An agent that "fixes" it to satisfy our guard or to settle a merge conflict changes behaviour nobody asked for, outside any spec of ours.

**How to apply:**
- In a merge conflict, keep the other side's existing behaviour and IDs and move ours.
- When our guard or test fails on someone else's feature, propose options that touch only our work (an exemption with its reason, a narrower AC), record the decision in the spec, and say what risk it leaves.
- Changing the other feature is a question for the owner, never a default, even when an earlier approval in the session seemed to cover it.
