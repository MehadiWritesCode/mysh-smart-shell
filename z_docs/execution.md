# Execution Flow

What happens, step by step, from starting MySH to running a command.

---

## 1. Startup

```mermaid
flowchart TD
    A[bash mysh.sh] --> B[find SCRIPT_DIR]
    B --> C{for each module:<br/>config ui suggest builtins<br/>extras daily jobs pipe exec}
    C -- file missing --> X[print error, exit 1]
    C -- ok --> D[source module]
    D --> C
    C -- all loaded --> E[set -o history<br/>history -r HIST_FILE]
    E --> F[trap echo on INT]
    F --> G[banner]
    G --> H[main loop]
```

## 2. One loop iteration

```mermaid
flowchart TD
    P[build prompt<br/>green if LAST=0 else red] --> R[read -e line]
    R -- Ctrl+D --> BYE[Bye! — leave loop]
    R --> T[trim spaces]
    T -- empty --> P
    T --> H{!! or !n ?}
    H -- yes --> HX[replace with history entry<br/>echo it]
    H -- no --> S
    HX --> S[append to HIST_FILE + history -s]
    S --> PA[split: cmd = first word, args = rest]
    PA --> CASE{case cmd}
    CASE -- exit/quit --> BYE
    CASE -- builtin --> BF[call the builtin function]
    CASE -- other --> RE[run_external whole line]
    BF --> L[LAST = exit status]
    RE --> L
    L --> P
```

## 3. Dispatcher decision

```mermaid
flowchart TD
    A[cmd] --> B{in case list?}
    B -- yes --> C[run builtin in the shell process]
    B -- no --> D[run_external]
    D --> E{first word exists?}
    E -- no --> F[suggest → status 127]
    E -- yes --> G{ends with & ?}
    G -- yes --> H[start bash -c in background<br/>register job → status 0]
    G -- no --> I{contains real pipe?}
    I -- yes --> J[run_pipeline via mkfifo]
    I -- no --> K[bash -c line]
```

## 4. Worked examples

### 4.1 Builtin — `calc 5*3`

1. Prompt is shown, user types `calc 5*3`.
2. Line saved to `~/.mysh_history`.
3. `cmd=calc`, `args=5*3`.
4. `case` matches → `calc_cmd "5*3"` → `bc` prints `15`.
5. Output `= 15`, `LAST=0`, next prompt is green.

### 4.2 External — `ls -l`

1. `cmd=ls` → no builtin match → `run_external "ls -l"`.
2. `command -v ls` succeeds, no `&`, no `|`.
3. `bash -c "ls -l"` runs in a child; output goes to the terminal.
4. Exit status becomes `LAST`.

### 4.3 Typo — `sysinf`

1. `run_external "sysinf"` → `command -v sysinf` fails.
2. `suggest sysinf` computes distances to everything in `KNOWN`; `sysinfo` has distance 1.
3. Prints:
   ```
   mysh: sysinf: command not found
   Did you mean: sysinfo ?
   ```
4. Returns 127 → `LAST=127`, prompt turns red.

### 4.4 Background job — `sleep 30 &`

1. `run_external` sees the trailing `&`.
2. Strips it, runs `bash -c "sleep 30" &`, captures PID (e.g. 4021).
3. `JOB_N=1`, `JOB_PID[1]=4021`, `JOB_CMD[1]="sleep 30"`.
4. Prints `[1] 4021` and returns at once.
5. Later: `jobs` → `[1] Running PID=4021  sleep 30`. After 30 s → `Done` (and the job is removed).
6. `fg 1` waits for it to finish.

### 4.5 Pipeline — `ls | grep sh | wc -l`

1. `split_pipes` → `PIPE_SEG = ("ls ", " grep sh ", " wc -l")`.
2. `run_pipeline` trims and checks `ls`, `grep`, `wc` exist.
3. `mktemp -d` → `/tmp/tmp.XXXX`; creates `pipe0`, `pipe1`.
4. Starts in background:
   - `bash -c "ls" > pipe0 &`
   - `bash -c "grep sh" < pipe0 > pipe1 &`
5. Runs in foreground: `bash -c "wc -l" < pipe1` → prints the number.
6. Waits for background PIDs, removes the temp directory, returns `wc`'s status.

### 4.6 History — `!!`

1. `line` is `!!` → replaced by the last line in `~/.mysh_history` and echoed.
2. The expanded text continues through the normal flow as if typed.

### 4.7 Safe delete — `del a.txt`, then `undo`

1. `del`: `a.txt` → `~/.mysh_trash/20261210_054900_a.txt`; log gets `<trash path>|<abs original>`.
2. `undo`: reads the last log line, moves the file back, deletes that log line.

## 5. Signals and exit

| Event | Result |
|-------|--------|
| **Ctrl+C** at the prompt | `trap 'echo' INT` prints a blank line; shell stays alive |
| **Ctrl+C** in `timer` | Local trap stops just the timer |
| **Ctrl+C** in a foreground external command | Delivered to the child's process group, which stops it. MySH's trap only prints a newline |
| **Ctrl+D** | `read` fails → `Bye!` → loop ends |
| `exit` / `quit` | `Bye!` → loop ends |

## 6. Exit-status cheat sheet

| Status | Meaning |
|-------:|---------|
| 0 | Success (green prompt) |
| 1 | Generic builtin error (bad usage, missing file, ...) |
| 2 | Pipe syntax error |
| 127 | Command not found |
| other | Whatever the external command returned |
