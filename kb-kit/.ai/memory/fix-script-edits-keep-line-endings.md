---
name: fix-script-edits-keep-line-endings
description: A script or whole-file write must keep each file's line endings (CRLF or LF) and byte-order mark; check the endings after every scripted edit
type: fix
layer: all
added: YYYY-MM-DD
---

When a script, or a whole-file write, changes files, keep each file's own line endings and byte-order mark.

**Why:** A script that reads a file in text mode turns `\r\n` into `\n` and writes the whole file back as LF; a whole-file rewrite does the same, and may drop a BOM. The diff then touches every line, git warns ("LF will be replaced by CRLF the next time Git touches it"), and the files have to be converted back.

**How to apply:**
- In Python, open with `newline=''` (or in binary) and write the text back unchanged; keep `utf-8-sig` when the file started with a BOM.
- When a line is inserted by splitting on `\n`, end it with `\r\n` in a CRLF file.
- After any scripted edit or whole-file write, run `git diff --stat` and look for the line-ending warning, or check `git ls-files --eol <file>`; convert back before going on.
- Targeted edits (the editor's replace tool) keep the endings; prefer them where a script isn't needed.
- Git Bash's `sed -i` writes CRLF files back as LF. Use the editor's replace tool or `perl -pi` instead; restore a CRLF file with `perl -pi -e 's/\r?\n/\r\n/' <file>`.
