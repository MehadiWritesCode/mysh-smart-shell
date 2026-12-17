# Architecture

How MySH is organised, how the modules depend on each other, and why it is built this way.

---

## 1. Goals

- A small, readable shell written in **pure Bash**.
- Friendly extras: command suggestions, job control, named-pipe pipes, safe delete, and daily utilities.
- Simple modular code: one file per topic, loaded by one entry script.

## 2. Project layout

```
mysh-smart-shell-2/
├── mysh.sh          entry point + main loop + dispatcher
├── lib/
│   ├── config.sh    variables, colors, paths, global state
│   ├── ui.sh        banner + help
│   ├── suggest.sh   Levenshtein "Did you mean?"
│   ├── builtins.sh  cd, sysinfo, calc, note(s), backup
│   ├── extras.sh    stats, psinfo, disk, del, undo
│   ├── daily.sh     todo, timer, passgen, conv, expense
│   ├── jobs.sh      jobs, fg
│   ├── pipe.sh      split_pipes, run_pipeline (mkfifo)
│   └── exec.sh      run_external (foreground/background/pipe)
├── z_docs/          this documentation
├── README.md  NOTICE.md  LICENSE
```

## 3. Layered view

```
┌────────────────────────────────────────────────────────┐
│ mysh.sh        prompt · read · history · parse · case  │  Presentation / control
├────────────────────────────────────────────────────────┤
│ builtins  extras  daily  jobs  ui                      │  Built-in commands
├────────────────────────────────────────────────────────┤
│ exec  ──▶  pipe  ──▶  suggest                          │  External command engine
├────────────────────────────────────────────────────────┤
│ config   (variables, colors, paths, job tables)        │  Shared state
├────────────────────────────────────────────────────────┤
│ Linux: /proc · mkfifo · bash -c · tar · df · awk · sed │  System
└────────────────────────────────────────────────────────┘
```

## 4. Module dependencies

```mermaid
graph TD
    M[mysh.sh] --> CFG[config.sh]
    M --> UI[ui.sh]
    M --> SUG[suggest.sh]
    M --> B[builtins.sh]
    M --> X[extras.sh]
    M --> D[daily.sh]
    M --> J[jobs.sh]
    M --> P[pipe.sh]
    M --> E[exec.sh]

    E --> SUG
    E --> P
    E -. writes job tables .-> CFG
    J -. reads job tables .-> CFG
    P --> SUG
    SUG --> CFG
    B --> CFG
    X --> CFG
    D --> CFG
    UI --> CFG
```

Solid arrows mean "calls functions of", dotted arrows mean "shares variables with". Modules never call each other except `exec → pipe/suggest` and `pipe → suggest`.

## 5. Shared state

| State | Defined in | Written by | Read by |
|-------|-----------|-----------|---------|
| `LAST` | config | mysh.sh (after every command) | mysh.sh (prompt color) |
| `JOB_PID`, `JOB_CMD`, `JOB_N` | config | exec (create), jobs (delete) | jobs |
| `KNOWN`, `BUILTINS` | config | — | suggest |
| `PIPE_SEG` | pipe | `split_pipes` | `run_pipeline` |
| `LEV` | suggest | `lev` | `suggest` |
| Colors `R G Y C N PG PR PN` | config | — | everywhere |

Bash functions cannot return strings, so results such as `LEV` and `PIPE_SEG` are passed through globals.

## 6. Persistent data

Plain text files in `$HOME` — no database, easy to read, edit or delete by hand.

| File | Format |
|------|--------|
| `~/.mysh_history` | `command` |
| `~/.mysh_notes` | `date time \| text` |
| `~/.mysh_todo` | `[ ] task` / `[x] task` |
| `~/.mysh_expenses` | `date\|amount\|category\|note` |
| `~/.mysh_trash/` + `.log` | trashed files + `trashed\|original` |
| `~/mysh_backups/` | `.tar.gz` archives |

## 7. Key design decisions

| Decision | Reason | Trade-off |
|----------|--------|-----------|
| **Two kinds of commands:** builtins run in the shell process, everything else via `bash -c` | `cd` must change the shell itself; external commands should not be able to crash it | `export`, `alias`, etc. do not persist |
| **No real parser** — first word + rest | Simple and enough for this scope | Builtins can't be piped or backgrounded |
| **Pipes via `mkfifo`** | Shows how pipes really work at the OS level | More code than a plain `bash -c "a | b"` |
| **Suggestions from a fixed `KNOWN` list** | Fast, no scanning `$PATH` | New commands must be added by hand |
| **Safe `del` = move to trash** | Mistakes can be undone | Trash grows until cleaned manually |
| **`/proc` instead of `ps`, `free`** | Fewer dependencies, teaches how Linux exposes data | Linux-only |
| **Exit status drives prompt color** | Instant visual feedback | — |

## 8. How to add a new command

Example: a `hello` command.

1. **Write the function** in the right module (or a new `lib/` file):
   ```bash
   hello_cmd() { echo "${G}Hello, ${1:-world}!${N}"; }
   ```
2. **New file?** Add its name to the `for module in ...` list in `mysh.sh`.
3. **Dispatch:** add a line to the `case` in `mysh.sh`:
   ```bash
   hello)  hello_cmd "$args";  LAST=$? ;;
   ```
4. **Suggestions:** add `hello` to `BUILTINS` in `config.sh`.
5. **Help:** add a line with `_h` in a `help_*` function in `ui.sh` (and to the menu text).
6. **Docs:** add it to the matching file in `z_docs/`.

## 9. Known limitations

- Linux only (`/proc`, GNU `df`, GNU `sed -i`).
- No quoting-aware tokenizer; builtins get their arguments as one string.
- Builtins do not work with `|`, `&` or `>`.
- `fg` waits but does not hand the terminal over; there is no `bg`/Ctrl+Z.
- Only the first word is checked for existence (`VAR=x cmd` and `(subshell)` are rejected).
- `calc` falls back to awk evaluation if `bc` is missing (see [builtins.md](builtins.md)).
- Tab completion is not implemented (only readline line editing and history).
