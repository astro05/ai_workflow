---
name: fix-script-backslash-escapes
description: Text an agent writes through a script or shell string must keep its backslashes (build them with chr(92); a doubled one isn't safe); check for control characters after scripted edits
type: fix
layer: all
added: YYYY-MM-DD
---

When a script or shell command writes text that contains a backslash (a Windows path, `.\build`, a regex), pass it so that no escape processing happens: `\b` becomes a backspace (0x08), `\t` a tab, `\n` a line break.

**Why:** `.\build` written through an escape-processing string arrives as `.` + backspace + `uild`, which reads as `.uild` in a changelog or plan and is invisible in most diffs. Doubling the backslash is not safe either: a script passed through the shell tool can reach the interpreter with a single one.

**How to apply:**
- Prefer the editor's replace tool for KB text. In a Python script build the character (`chr(92)`, `bytes([92])`); in bash use single quotes or a quoted heredoc (`<<'EOF'`), never `echo -e` or `printf` with the text as the format.
- After any scripted write to the KB, check for control characters: `grep -rlP '[\x00-\x08\x0b\x0c\x0e-\x1f]' --include='*.md' .` prints nothing.
- Repair with a byte-level replace that keeps the line endings ([[fix-script-edits-keep-line-endings]]), and record the repair in the next changelog row.
