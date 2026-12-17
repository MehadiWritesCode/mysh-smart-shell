# `lib/pipe.sh` — Pipe System (Named Pipes)

**Role:** Detect `|` in a command line and run the pieces connected with **named pipes** (`mkfifo`) instead of letting bash do it.

---

## Global

`PIPE_SEG=()` — array filled by `split_pipes` with the text of each segment.

## `split_pipes <line>`

Walks the line one character at a time and cuts it at each `|`, with three rules:

| Situation | Handling |
|-----------|----------|
| `|` inside `'...'` or `"..."` | Ignored (quote state `q` is tracked) |
| `||` (logical OR) | Kept in the segment; the second `|` is skipped |
| single `|` | Ends the current segment |

Returns **success (0) only if more than one segment was found**, i.e. the line really contains a pipe. So `run_external` can use it as a test:

```bash
if split_pipes "$l"; then run_pipeline ...
```

Example: `ls | grep txt | wc -l` → `PIPE_SEG=("ls " " grep txt " " wc -l")`.

## `run_pipeline`

Uses `PIPE_SEG` from the previous call. *n* is the number of segments.

### Step 1 — Validate

For each segment: trim spaces, then
- empty segment (`ls | | wc`) → `mysh: syntax error near '|'`, return 2
- first word not a command → [`suggest`](suggest.md), return 127

### Step 2 — Create FIFOs

```bash
tmp=$(mktemp -d)
mkfifo "$tmp/pipe0" ... "$tmp/pipe(n-2)"     # n-1 pipes
```

### Step 3 — Start all but the last command (in background)

```
cmd0              > pipe0   &
cmd1   < pipe0    > pipe1   &
...
cmd(n-1) < pipe(n-2)             (foreground)
```

- The first reads the terminal (stdin) and writes to `pipe0`.
- Middle ones read from the previous pipe and write to the next.
- Each is started with `bash -c "<cmd>"` so quoting and redirection inside the segment still work. Their PIDs are collected in `pids`.

### Step 4 — Run the last command in the foreground

Its output goes to the terminal, and its exit status becomes `st`.

### Step 5 — Clean up

`wait` for every background PID, `rm -rf "$tmp"`, `return $st`.

> Like normal bash (without `pipefail`), the status of a pipeline is the status of its **last** command.

## Diagram

```
ls ──▶ [pipe0] ──▶ grep txt ──▶ [pipe1] ──▶ wc -l ──▶ terminal
 bg                   bg                      fg
```

## Notes and limits

- Builtins (`calc`, `todo`, ...) are not usable inside a pipe, because every segment runs through `bash -c`.
- `cd` inside a pipe has no lasting effect.
- Stage commands are started before the readers open the FIFOs; the kernel blocks each side until the other end opens, which is what synchronises them.
