---
name: review-change
description: Review a diff against this repo's standards and against its owning spec, as two separate passes reported side by side, then check that each changed test can fail by breaking the code it checks. The passes are read-only and the break is put back; fixes follow through the developer loop.
---

# Skill: review-change

**Use when:** rule 00 loop step 4, before a plan §5 task is reported done, at close-out, or when a human asks for a review. Security-sensitive changes also get `security-auditor.md`; contract shape stays with `verify-contract`.

## Steps

1. **Scope.** The base is what the human names, else the merge-base with the integration branch (`.ai/project/commit-conventions.md`). Confirm the diff is non-empty (committed and uncommitted changes).
2. **Inputs.**
   - *Standards:* `.ai/project/` (with any coding standards, code review policy or review guide it holds: check every added line against them and cite their rule numbers), rules 01–02, `$KB/.ai/memory/` entries for this layer, `$KB/GLOSSARY.md`.
   - *Spec:* the owning spec(s) (from `Refs:` footers or §2.1 ownership), the ACs in scope, and in a consumer layer the provider specs' §3. Changed code with no owning spec is an orphan finding.
3. **Two passes, kept apart.** Run the Standards pass and the Spec pass separately (two read-only subagents with an empty context if the tool has them, rule 00 invariant 11; otherwise one after the other, writing each down before starting the next), so one doesn't colour the other.
   - **Standards:** read every changed file, existing ones included. Breaches of a documented rule (cite file and rule) are hard findings. Also check: **regression** (what changes for users who never use the new feature; the full diff the merge would bring); **lifecycle** (new per-user or per-tenant data is removed or moved when its owner is deleted or migrated); **reachability** (before rating a defect a hard finding, confirm a real caller reaches it; one behind a guard that refuses every caller is reported as *latent*, naming the guard). Design smells (unclear or non-glossary names, duplication, logic living away from its data, primitives standing in for domain concepts, speculative abstraction, pass-through layers, one change scattered across many files) are judgement calls, and a documented rule overrides them. Skip what the linter enforces.
   - **Spec:** ACs, §3 contracts, §4 error codes or invariants missing or wrong; an undeclared difference from the spec; behaviour nobody specified, or code ahead of its callers; protocol work (OAuth, SCIM, LTI, …) that departs from the protocol itself (status codes, error bodies, filters); tests outside the agreed §5 test entry points or untagged. Quote the spec line.
4. **Can each changed test fail?** For every test the diff adds or changes. The session that owns the task does this itself, not a subagent: it edits and builds (rule 00 invariant 11). A green test proves nothing until it has been seen red for the right reason, and a test written after its code never had that step.
   - **Name the line.** For each test, name the production line it exists to check (the refusal, the skip, the guard). A test for which no such line can be named is a finding.
   - **Break it.** Disable that line (comment out the check, or invert its condition), build and run that one test by name (`.ai/project/commands.md`). It must go red, on the assert that states the behaviour. Then put the line back with the reverse edit, never by discarding the working tree (`.ai/hooks/policy.md`), and confirm `git diff --stat` is what it was before the step.
   - **A test that stays green is a hard finding.** Usual causes: something earlier in the path refuses every caller, so an allowed user gets the same result; the setup makes the operation do nothing for an allowed user too; a 0-against-0 count; an assert on state that nothing in the path writes.
   - **A control must differ.** Where the test has an allowed-user (positive) control, the two cases must end in different state a caller can observe, not only a different answer or log line. Assert that state.
   - **Each assert.** An assert that can't fail in any break of the code is removed, and its claim dropped from the test's summary and from the AC if it was the only test of it (a spec change: ask the human).
   - **When it can't be run** (CI-only, needs an environment the human hasn't set up): do the same by reading. Trace the path from the entry point to the line and write down what would stop the assert from passing with the line removed. Report it as "not run", never as red.
   - Fix a failing check through the loop: drive the code where the two cases differ, or remove the test when another test already covers the line (name it).
5. **Report** under `## Standards`, `## Spec` and `## Tests` (one row per changed test: the line broken, and red / stayed green / not run), without merging or re-ranking across them, plus one summary line: count and worst finding per pass. Rate each finding **must-fix** (hard finding), **should-fix** or **nit**, with `path:line`, what to change and why, and its rule number or AC. End with a verdict: **ready**, **changes needed** or **not ready**.
6. **Act:** hard findings go back through the loop (a spec finding may mean an Open Question for the human); judgement calls go to the human with a recommendation; a recurring mechanical finding is a candidate for an automated check (`$KB/.ai/skills/improve-workflow`).
