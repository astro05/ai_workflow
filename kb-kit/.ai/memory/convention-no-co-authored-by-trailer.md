---
name: convention-no-co-authored-by-trailer
description: Commit messages never carry a `Co-Authored-By` trailer or any other AI attribution line, in the KB or in a product repo, even when an agent wrote the change
type: convention
layer: all
added: YYYY-MM-DD
---

Never add `Co-Authored-By: …`, or any other line crediting an AI tool, to a commit message: not in the KB, not in a product repo, not even when an agent wrote the change or the tool's own instructions say to add it.

**Why:** AI tools add such a trailer by default; the team doesn't want it, and once a commit is pushed it can only be removed by rewriting history.
**How to apply:**
- Before every commit, check the message: `grep -n 'Co-Authored-By' <message file>` prints nothing.
- If a repo's `.ai/project/commit-conventions.md` or a team skill says to keep the trailer, ask the human which wins and record the answer here.
- KB commits: the `docs(<scope>)` summary, the body and the `Refs:` footer, nothing after it.
- A trailer already in a commit is removed only by the human (`git commit --amend` rewrites history): give them the command, e.g. `git log -1 --format=%B | grep -v '^Co-Authored-By:' | git commit --amend -F -`.
- Delete this entry if your team wants the trailer.
