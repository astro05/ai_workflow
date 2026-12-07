---
name: rule-keep-delivery-documents-aligned
description: After any change to a requirement's work, update every document that describes it in the same change, so none disagrees with another
type: rule
layer: all
added: YYYY-MM-DD
---

When a requirement's work changes (code, a spec amendment, answers, risks, status), update every document that describes it in the same change, so no document says something another contradicts.

**Why:** A plan note that still names the old spec version, a glossary that lags behind, or a conflict left open after it was resolved sends the next session (and the reviewer) down the wrong path, and has to be repaired by hand later.

**How to apply:** check this list on every change and update each one that is affected:
- the plan: §4 spec version and coverage, §5 task status and AC list, §6 answers, §7 risks, §8 revision
- the spec, its `changelog.md`, the layer index row, and the `MODULE-MAP.md` row and notes
- the requirement folder's `README.md` and any working notes kept next to the plan
- `GLOSSARY.md`, and any copy of its terms a repo keeps (same terms, same wording)

Run the validator afterwards (`bash _kb/scripts/validate-kb.sh`).
