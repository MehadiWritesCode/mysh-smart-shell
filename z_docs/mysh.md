# `mysh.sh` — Entry Point and Main Loop

**Path:** `mysh.sh`  
**Role:** Starts the shell, loads every module, and runs the Read → Parse → Execute → Repeat loop.

This is the only file you run directly:

```bash
bash mysh.sh
```

It contains no command logic itself. It only wires the modules together and decides *which function* handles each line the user types.

---

## 1. Loading modules

```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
for module in config ui suggest builtins extras daily jobs pipe exec; do ...
```

- `SCRIPT_DIR` is resolved from `BASH_SOURCE`, so MySH works no matter which directory you start it from.
- Each `lib/<module>.sh` is loaded with `source`.
- If any module is missing, MySH prints `MySH error: missing module lib/<name>.sh` to stderr and exits with status `1`.
- **Order matters.** `config` is first because every other module uses its variables (`$R`, `$G`, `$HIST_FILE`, `$KNOWN`, ...).

| Order | Module | Why it is here |
|------:|--------|----------------|
| 1 | [config](config.md) | Variables, colors, file paths |
| 2 | [ui](ui.md) | Banner and help |
| 3 | [suggest](suggest.md) | "Did you mean?" (used by `exec` and `pipe`) |
| 4 | [builtins](builtins.md) | `cd`, `sysinfo`, `calc`, `note`, `backup` |
| 5 | [extras](extras.md) | `stats`, `psinfo`, `disk`, `del`, `undo` |
| 6 | [daily](daily.md) | `todo`, `timer`, `passgen`, `conv`, `expense` |
| 7 | [jobs](jobs.md) | `jobs`, `fg` |
| 8 | [pipe](pipe.md) | Pipe splitting and named-pipe runner |
| 9 | [exec](exec.md) | External commands (uses suggest, pipe, jobs state) |

## 2. Startup settings

```bash
set -o history
history -r "$HIST_FILE"
trap 'echo' INT
```

- `set -o history` enables history so the arrow keys work with `read -e`.
- `history -r` loads `~/.mysh_history` into the arrow-key history.
- `trap 'echo' INT` makes **Ctrl+C** print a blank line instead of killing the shell.

Then `banner` (from `ui.sh`) clears the screen and prints the welcome art.

## 3. The main loop

Each iteration does the following:

### 3.1 Build the prompt

```
[14:32] alice@mysh:~/projects > 
```

- Time is `date +%H:%M`.
- User is `$USER`, falling back to `whoami`.
- If `$PWD` starts with `$HOME`, that part is shown as `~`.
- The whole prompt is **green** (`$PG`) if `LAST` is `0`, otherwise **red** (`$PR`). So the color tells you whether the previous command succeeded.
- `PG`, `PR` and `PN` are wrapped in `\001 ... \002` so readline can calculate the prompt width correctly.

### 3.2 Read the line

```bash
IFS= read -e -r -p "$PROMPT" line || { echo; echo "Bye!"; break; }
```

- `-e` enables readline editing (arrows, Ctrl+A/E, history).
- `-r` keeps backslashes as typed.
- **Ctrl+D** (EOF) makes `read` fail, so the shell prints `Bye!` and exits.

### 3.3 Trim and skip empty input

Leading and trailing whitespace is stripped using parameter expansion. An empty line just shows the prompt again.

### 3.4 History expansion

| Input | Behavior |
|-------|----------|
| `!!` | Replaces the line with the last line of `$HIST_FILE` and echoes it |
| `!n` | Replaces the line with line *n* of `$HIST_FILE` (matches the numbers shown by `history`) |

If there is no such entry, an error is shown and `LAST=1`.

After expansion, the final line is appended to `$HIST_FILE` and added to the in-memory history with `history -s`.

### 3.5 Parse

```bash
cmd="${line%% *}"      # first word
args="${line#* }"      # everything after the first space ("" if none)
```

There is no real tokenizer. The first word selects the command, and the rest is passed as one string.

### 3.6 Dispatch

A single `case "$cmd"` statement. Every branch stores the function's exit status in `LAST`, which drives the prompt color.

| Command | Function | Defined in | Notes |
|---------|----------|------------|-------|
| `exit`, `quit` | — | — | Prints `Bye!` and breaks the loop |
| `help` | `show_help` | ui.sh | |
| `clear` | `clear` | — | `LAST=0` |
| `cd` | `cd_cmd` | builtins.sh | Must run in the shell process |
| `history` | `nl -ba $HIST_FILE` | — | `LAST=0` |
| `sysinfo` | `sysinfo_cmd` | builtins.sh | |
| `calc` | `calc_cmd` | builtins.sh | |
| `note` / `notes` | `note_cmd` / `notes_cmd` | builtins.sh | |
| `backup` | `backup_cmd` | builtins.sh | |
| `jobs` | `jobs_cmd` | jobs.sh | `LAST=0` |
| `fg` | `fg_cmd` | jobs.sh | |
| `todo` | `todo_cmd` | daily.sh | |
| `timer` | `timer_cmd` | daily.sh | |
| `passgen` | `passgen_cmd` | daily.sh | |
| `conv` | `conv_cmd $args` | daily.sh | `$args` is **unquoted on purpose** so it splits into 3 arguments |
| `expense` | `expense_cmd` | daily.sh | |
| `stats` | `stats_cmd` | extras.sh | |
| `psinfo` | `psinfo_cmd $args` | extras.sh | unquoted: optional count |
| `disk` | `disk_cmd` | extras.sh | |
| `del` | `del_cmd $args` | extras.sh | unquoted: supports several files |
| `undo` | `undo_cmd` | extras.sh | |
| *anything else* | `run_external "$line"` | exec.sh | Full line is passed (needed for pipes and `&`) |

> Builtins receive only `cmd` + `args`. That is why builtins **cannot** be used inside pipes or with `&` — only the external path (`run_external`) understands those.

## 4. Things to know

- The last command's exit code lives in the global `LAST` (initialised to `0` in `config.sh`).
- `help` shows category help; `quit` also works even though it is not listed in `BUILTINS`.
- A comment in the source labels the loop "SECTION8" — a leftover from an earlier layout of the file.

See also: [execution.md](execution.md) for a step-by-step trace, [architecture.md](architecture.md) for the big picture.
