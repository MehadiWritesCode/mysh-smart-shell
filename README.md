# MySH — Smart Shell

**A Smart Custom Shell with Command Suggestion and Job Control in Bash.**

MySH is an interactive shell written in pure Bash. It runs normal Linux commands and adds useful extras: "Did you mean?" suggestions, background jobs, pipes built on named pipes, safe delete with undo, and small daily tools such as todo, timer and expense tracking.

---

## 📄 License

[![License: AGPL v3](https://img.shields.io/badge/License-AGPLv3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

Copyright © 2026 **Md. Mehadi Hasan**.

MySH is licensed under the [GNU Affero General Public License v3.0](./LICENSE) (AGPL-3.0-only), with additional attribution and naming terms under Section 7 of the AGPL-3.0. See the [NOTICE.md](./NOTICE.md) file for details.

## ✨ Features

- **Command suggestion:** typo like `sysinf` → `Did you mean: sysinfo ?`
- **Job control:** run commands with `&`, list them with `jobs`, wait with `fg`
- **Pipes:** `cmd1 | cmd2` implemented with named pipes (`mkfifo`)
- **Safe delete:** `del` moves files to trash, `undo` restores them
- **System tools:** `sysinfo`, `psinfo`, `disk`, `stats`
- **Daily tools:** `todo`, `timer`, `note`, `expense`, `calc`, `conv`, `passgen`
- **History:** arrow keys, `!!` and `!n`
- **Colored prompt:** green if the last command succeeded, red if it failed

## 📸 Screenshots

### Welcome banner and help
![Banner and help](screenshots/01-banner-help.png)

### Command suggestion ("Did you mean?")
![Command suggestion](screenshots/02-suggestion.png)

### System information (`sysinfo`, `psinfo`, `disk`)
![System info](screenshots/03-system-info.png)

### Productivity tools (`todo`, `note`, `expense`, `timer`)
![Productivity tools](screenshots/04-productivity.png)

### Background jobs and pipes
![Jobs and pipes](screenshots/05-jobs-pipes.png)

### Safe delete and undo
![Safe delete and undo](screenshots/06-del-undo.png)

### Calculator, converter and stats
![Tools](screenshots/07-tools.png)

## 🚀 Getting Started

**Requirements:** Linux, Bash 4+, and common tools (`awk`, `sed`, `tar`, `df`, `mkfifo`). `bc` is optional.

```bash
git clone <your-repo-url>
cd mysh-smart-shell-2
bash mysh.sh
```

Inside MySH, type `help` to see all commands, and `exit` to quit.

## 🧰 Quick Command Reference

| Category | Commands |
|----------|----------|
| General | `help`, `history`, `!!`, `!n`, `cd`, `clear`, `exit` |
| System | `sysinfo`, `psinfo [n]`, `disk` |
| Files | `backup <folder>`, `del <file>`, `undo` |
| Productivity | `note`, `notes`, `todo`, `expense`, `timer` |
| Tools | `calc`, `conv`, `passgen`, `stats` |
| Jobs and pipes | `cmd &`, `jobs`, `fg`, `cmd1 \| cmd2` |

## 📁 Project Structure

```
mysh-smart-shell-2/
├── mysh.sh            entry point, main loop, dispatcher
├── lib/
│   ├── config.sh      variables, colors, paths
│   ├── ui.sh          banner and help
│   ├── suggest.sh     "Did you mean?" engine
│   ├── builtins.sh    cd, sysinfo, calc, note, backup
│   ├── extras.sh      stats, psinfo, disk, del, undo
│   ├── daily.sh       todo, timer, passgen, conv, expense
│   ├── jobs.sh        jobs, fg
│   ├── pipe.sh        pipe splitting and named-pipe runner
│   └── exec.sh        external command execution
├── screenshots/       images used in this README
├── z_docs/            full documentation
├── NOTICE.md
└── LICENSE
```

## 📚 Documentation

Detailed documentation is in the [`z_docs`](./z_docs/README.md) folder:

- [Architecture](./z_docs/architecture.md)
- [Execution flow](./z_docs/execution.md)
- Per-file docs: [mysh](./z_docs/mysh.md), [config](./z_docs/config.md), [ui](./z_docs/ui.md), [suggest](./z_docs/suggest.md), [builtins](./z_docs/builtins.md), [extras](./z_docs/extras.md), [daily](./z_docs/daily.md), [jobs](./z_docs/jobs.md), [pipe](./z_docs/pipe.md), [exec](./z_docs/exec.md)





## Created by **Md. Mehadi Hasan**.