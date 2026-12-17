# MySH Documentation (`z_docs`)

**MySH — A Smart Custom Shell with Command Suggestion and Job Control in Bash**  
Author: **Md. Mehadi Hasan** · License: AGPL-3.0-only (see [NOTICE.md](../NOTICE.md))

MySH is an interactive shell written in pure Bash. It runs normal Linux commands and adds useful extras: "Did you mean?" suggestions, background jobs, pipes built on named pipes, safe delete with undo, and small daily tools (todo, timer, expenses, ...).

---

## Quick start

```bash
bash mysh.sh
```

Inside MySH:

```text
help            # categories
help 2          # one category
sysinf          # typo → "Did you mean: sysinfo ?"
sleep 30 &      # background job
jobs            # list jobs
ls | grep sh    # pipe
del old.txt     # safe delete
undo            # restore it
```

**Requirements:** Linux, Bash 4+, and the usual tools (`awk`, `sed`, `tar`, `df`, `mkfifo`). `bc` is optional.

## Documentation map

### Overview
| Document | What it explains |
|----------|------------------|
| [architecture.md](architecture.md) | Structure, module dependencies, state, design decisions, how to extend |
| [execution.md](execution.md) | Startup and command flow with diagrams and worked examples |

### Per-file reference
| Source file | Document | Summary |
|-------------|----------|---------|
| `mysh.sh` | [mysh.md](mysh.md) | Entry point, main loop, dispatcher |
| `lib/config.sh` | [config.md](config.md) | Paths, colors, command lists, global state |
| `lib/ui.sh` | [ui.md](ui.md) | Banner and help system |
| `lib/suggest.sh` | [suggest.md](suggest.md) | Levenshtein-based suggestions |
| `lib/builtins.sh` | [builtins.md](builtins.md) | `cd`, `sysinfo`, `calc`, `note`, `notes`, `backup` |
| `lib/extras.sh` | [extras.md](extras.md) | `stats`, `psinfo`, `disk`, `del`, `undo` |
| `lib/daily.sh` | [daily.md](daily.md) | `todo`, `timer`, `passgen`, `conv`, `expense` |
| `lib/jobs.sh` | [jobs.md](jobs.md) | `jobs`, `fg` |
| `lib/pipe.sh` | [pipe.md](pipe.md) | Pipe splitting and `mkfifo` pipeline runner |
| `lib/exec.sh` | [exec.md](exec.md) | External commands, background jobs |

## Command reference

| Command | Purpose | Doc |
|---------|---------|-----|
| `help [n]` | Show help | [ui](ui.md) |
| `history`, `!!`, `!n` | History and re-run | [mysh](mysh.md) |
| `cd`, `clear`, `exit` / `quit` | Basics | [builtins](builtins.md), [mysh](mysh.md) |
| `sysinfo` | CPU / RAM / uptime | [builtins](builtins.md) |
| `calc <expr>` | Calculator | [builtins](builtins.md) |
| `note`, `notes` | Quick notes | [builtins](builtins.md) |
| `backup <folder>` | tar.gz backup | [builtins](builtins.md) |
| `psinfo [n]`, `disk`, `stats` | Monitoring and usage | [extras](extras.md) |
| `del`, `undo` | Safe delete / restore | [extras](extras.md) |
| `todo`, `timer`, `passgen`, `conv`, `expense` | Daily tools | [daily](daily.md) |
| `cmd &`, `jobs`, `fg` | Background jobs | [exec](exec.md), [jobs](jobs.md) |
| `cmd1 \| cmd2` | Pipes | [pipe](pipe.md) |

## Where data is stored

| Path | Used by |
|------|---------|
| `~/.mysh_history` | history, `stats` |
| `~/.mysh_notes` | `note`, `notes` |
| `~/.mysh_todo` | `todo` |
| `~/.mysh_expenses` | `expense` |
| `~/.mysh_trash/` | `del`, `undo` |
| `~/mysh_backups/` | `backup` |

## Suggested reading order

1. This README
2. [architecture.md](architecture.md)
3. [execution.md](execution.md)
4. Per-file docs, starting with [mysh.md](mysh.md) and [config.md](config.md)

---

## License and attribution

Copyright © 2026 **Md. Mehadi Hasan**. MySH is licensed under the GNU Affero General Public License v3.0 (AGPL-3.0-only) with additional attribution and naming terms under Section 7. See [NOTICE.md](../NOTICE.md) and [LICENSE](../LICENSE).

Created by **Md. Mehadi Hasan**.
