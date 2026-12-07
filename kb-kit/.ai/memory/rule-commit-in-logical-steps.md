---
name: rule-commit-in-logical-steps
description: Split work into atomic, logical commits that read as a recipe for the feature, each with a message that gives its chunk real context; show every commit message in full in the reply
type: rule
layer: all
added: YYYY-MM-DD
---

Commit in logical steps. Split a larger change into reasonably atomic, logical commits that read as a recipe for building the feature, never one large commit. Each commit message gives meaningful context for its chunk (why it exists, what it enables).

**Why:** The commit message is what a future reader sees in `git blame`, and a reviewer follows a series of small steps far more easily than one large diff.

**How to apply:** in every repo (the KB and the product repos), whenever work is ready to commit:
- Plan the split first: one commit per logical step in build order (for example schema, then the service, then each route or caller, then the guard tests), so each commit builds on the previous one and, where possible, builds and passes its tests on its own. Keep a step's tests with its code; keep unrelated fixes, merges and tooling out of feature commits.
- Show the list of all planned commits with their files and messages. Show every message in full in the reply, as a code block the human can read and copy, never only as a path to a message file.
- The git index holds one commit at a time: stage one commit's files (`git add <files>`, or `git add -p` for a file that mixes steps), and go on to the next only when that one is committed.
- Who runs `git commit` is rule 00's call (commit only when the human asks; never push). If the human prefers to commit themselves, stage each commit and hand over its message.
- Messages follow the repo's commit conventions (`$REPO/.ai/project/commit-conventions.md`; KB: `docs(<scope>): …` with a `Refs:` footer, rule 00).
