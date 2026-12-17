# `lib/exec.sh` — Running External Commands

**Role:** Handles every line that is *not* a MySH builtin. It is the "default" branch of the dispatcher in [mysh.md](mysh.md).

---

## `run_external <line>`

The function receives the **whole line**, not only the command name, so it can detect `&` and `|`.

```
first word known to the system?
 ├─ no  → suggest, return 127
 └─ yes
     ├─ ends with &   → background job
     ├─ contains |    → named-pipe pipeline
     └─ otherwise     → bash -c "line"   (foreground)
```

### 1. Existence check

```bash
command -v "$first" >/dev/null 2>&1
```

If missing → `suggest "$first"` and return **127**.

### 2. Background job (`cmd &`)

1. Remove the trailing `&` and trailing spaces.
2. `bash -c "$l" &` and capture `$!`.
3. `JOB_N++`; save `JOB_PID[JOB_N]` and `JOB_CMD[JOB_N]`.
4. Print `[1] 12345` and return 0 immediately.

Because this check comes **before** the pipe check, `a | b &` runs the whole pipeline in the background (inside one `bash -c`).

### 3. Pipeline

`split_pipes "$l"` succeeds only for real pipes → `run_pipeline` and return its status (see [pipe.md](pipe.md)).

### 4. Plain foreground command

`bash -c "$l"` — a child bash runs the line. Features that therefore work:

- redirection: `echo hi > file.txt`, `2>&1`
- `&&`, `||`, `;`
- globbing (`*.txt`) and variables (`$HOME`)
- quotes

## Why `bash -c` and not `eval`?

Running in a child process keeps the shell safe: a crashing or `exit`-ing command cannot kill MySH, and variables set by the command do not leak back in.

The trade-off: **state changes do not persist** — `export X=1`, `cd`, `alias` or `source` typed as an external command only affect the child. That is why `cd` is a builtin.

## Exit status

The function returns the child's status, which `mysh.sh` stores in `LAST` (prompt turns red on non-zero).

## First-word check caveat

Only the first word is tested. Lines like `FOO=bar ls`, `{ ls; }` or `(cd /tmp; ls)` are valid bash but their first word is not a command, so MySH will show "command not found".
