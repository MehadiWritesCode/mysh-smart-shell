# `lib/config.sh` — Configuration and Global State

**Role:** Defines every shared variable. It has no functions. It must be loaded first.

---

## 1. File paths

| Variable | Value | Used by | Contents |
|----------|-------|---------|----------|
| `HIST_FILE` | `~/.mysh_history` | mysh.sh, `stats`, `history` | One command per line |
| `NOTE_FILE` | `~/.mysh_notes` | `note`, `notes` | `YYYY-MM-DD HH:MM \| text` |
| `BACKUP_DIR` | `~/mysh_backups` | `backup` | `name_YYYYmmdd_HHMMSS.tar.gz` archives |
| `TRASH_DIR` | `~/.mysh_trash` | `del`, `undo` | Deleted files with a timestamp prefix |
| `TRASH_LOG` | `~/.mysh_trash/.log` | `del`, `undo` | `trashed_path\|original_path` per line |
| `TODO_FILE` | `~/.mysh_todo` | `todo` | `[ ] task` / `[x] task` |
| `EXPENSE_FILE` | `~/.mysh_expenses` | `expense` | `date\|amount\|category\|note` |

On load, only `HIST_FILE` and `NOTE_FILE` are created (`touch`). The others are created lazily by the command that needs them.

## 2. Colors

All are ANSI escape codes stored with `$'...'` so they contain real escape characters.

| Variable | Color | Typical use |
|----------|-------|-------------|
| `R` | Bold red | Errors |
| `G` | Bold green | Success, command names in help |
| `Y` | Bold yellow | Warnings, "Did you mean" |
| `C` | Bold cyan | Headings |
| `N` | Reset | End of any colored text |

### Prompt-safe colors

| Variable | Meaning |
|----------|---------|
| `PG` | Green, wrapped in `\001 ... \002` |
| `PR` | Red, wrapped in `\001 ... \002` |
| `PN` | Reset, wrapped in `\001 ... \002` |

`\001` and `\002` tell readline "these bytes take no screen width". Without them, long lines wrap incorrectly. Use `PG/PR/PN` only inside the prompt string, and `R/G/Y/C/N` in normal `echo` output.

## 3. Command lists

```bash
BUILTINS="cd help history sysinfo calc note notes backup stats psinfo disk del undo todo timer passgen conv expense jobs fg clear exit"
KNOWN="$BUILTINS ls pwd cat echo grep mkdir ... which"
```

- `BUILTINS` — commands MySH implements itself.
- `KNOWN` — `BUILTINS` plus common Linux commands. This is the **dictionary** that [suggest.sh](suggest.md) searches for "Did you mean?".

If you add a new builtin, add its name to `BUILTINS` or it will never be suggested.

## 4. Runtime state

| Variable | Initial | Meaning |
|----------|---------|---------|
| `LAST` | `0` | Exit status of the previous command. Controls the prompt color |
| `JOB_PID` | `()` | Indexed array: job number → PID |
| `JOB_CMD` | `()` | Indexed array: job number → command text |
| `JOB_N` | `0` | Counter of the last job number handed out |

These are used by [exec.md](exec.md) (creates jobs) and [jobs.md](jobs.md) (lists and waits for them).

## 5. Customising

To move data files, change the paths here — nothing else needs editing. For example, to keep everything in one folder:

```bash
MYSH_HOME="$HOME/.mysh"
HIST_FILE="$MYSH_HOME/history"
```

(Remember to `mkdir -p` the folder before `touch`.)
