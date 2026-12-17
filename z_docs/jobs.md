# `lib/jobs.sh` — Background Job Control

**Role:** List and wait for background jobs started with `cmd &`.

Jobs are *created* in [exec.sh](exec.md). This file only *reads* and *cleans up* the job tables.

---

## Job tables (from config.sh)

| Variable | Holds |
|----------|-------|
| `JOB_PID[n]` | PID of job *n* |
| `JOB_CMD[n]` | The command text of job *n* |
| `JOB_N` | Last job number issued (only grows) |

They are **sparse indexed arrays**: when a job is removed, its number is *not* reused.

## `jobs_cmd`

For every index in `JOB_PID`:

- `kill -0 <pid>` checks if the process still exists (it sends no signal).
  - Alive → `[1] Running PID=1234  sleep 30` (green).
  - Not alive → `[1] Done PID=1234  sleep 30` (yellow), then the entry is **unset**, so a finished job is reported once and then forgotten.
- If there were no jobs at all: `No background jobs.`
- Always returns 0.

## `fg_cmd [n]`

1. No argument → picks the **last** job in the table. If the table is empty: `fg: no jobs`, return 1.
2. Unknown number → `fg: no such job: n`, return 1.
3. Prints the job's command, then `wait <pid>` — the shell blocks until the job ends.
4. Removes the job from the tables and returns the **job's own exit status**.

## Limitations

- `fg` only *waits*; it does not re-attach the terminal's input. A job that needs keyboard input will not receive it.
- There is no `bg`, no Ctrl+Z (stop) and no `kill %n`.
- `wait` only works for jobs started by this shell process — which is the case, because `run_external` starts them with `&` in the same shell.
