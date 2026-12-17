# `lib/builtins.sh` — Core Built-in Commands

**Role:** Basic commands implemented directly inside the shell: `cd`, `sysinfo`, `calc`, `note`, `notes`, `backup`.

---

## `cd_cmd [dir]`

| Detail | Behavior |
|--------|----------|
| No argument | Goes to `$HOME` |
| `~` or `~/x` | Leading `~` is replaced with `$HOME` (`${t/#\~/$HOME}`) |
| Failure | Prints `cd: <dir>: No such directory`, returns 1 |

**Why it is a builtin:** `cd` changes the current process's directory. If it ran in a child `bash -c`, the change would be lost immediately. This is the reason `cd` can never go through `run_external`.

## `sysinfo_cmd`

Reads Linux `/proc` files directly (no external tools besides `grep`, `awk`, `cut`, `hostname`).

| Item | Source |
|------|--------|
| CPU model | First `model name` in `/proc/cpuinfo` |
| Core count | Number of `processor` lines in `/proc/cpuinfo` |
| RAM total / available | `MemTotal` / `MemAvailable` in `/proc/meminfo` (kB → MB) |
| RAM used | total − available |
| Load average | First three fields of `/proc/loadavg` |
| Uptime | `/proc/uptime` seconds → `Xh Ym` |

RAM is drawn as a 20-character bar: `filled = percent / 5`, so each `#` equals 5%.

```
---- System Info ----
User    : alice@laptop
CPU     : Intel(R) Core(TM) i5 (8 cores)
RAM     : 5120MB / 15900MB  [######--------------] 32%
Load    : 0.42 0.38 0.30
Uptime  : 3h 12m
```

## `calc_cmd <expression>`

- Empty input prints usage and returns 1.
- If `bc` exists: `echo "scale=4; $expr" | bc -l` (4 decimal places).
- Otherwise falls back to `awk "BEGIN{print $expr}"`.
- Empty result → `Invalid expression`, returns 1.

> **Security note:** the `awk` fallback evaluates the text as an awk program, so a crafted expression could run awk functions such as `system()`. Since the user is already at their own shell this is low risk, but avoid passing untrusted text to `calc`.

## `note_cmd <text>`

- Strips one pair of surrounding double quotes, so `note "buy milk"` and `note buy milk` are equal.
- Appends `YYYY-MM-DD HH:MM | text` to `$NOTE_FILE`.
- Empty text prints usage.

## `notes_cmd`

Shows `$NOTE_FILE` with line numbers (`nl -ba`), or `No notes yet.` if the file is empty.

## `backup_cmd <folder>`

1. Resolves the folder to an absolute path (`cd ... && pwd`); fails with `Folder not found` otherwise.
2. Creates `$BACKUP_DIR` if needed.
3. Runs `tar -czf $BACKUP_DIR/<name>_<YYYYmmdd_HHMMSS>.tar.gz -C <parent> <name>`.

Using `-C <parent> <name>` stores a relative path inside the archive, so extracting does not recreate the whole absolute path.

## Dependencies

- Variables: `NOTE_FILE`, `BACKUP_DIR`, colors `R G C N` (from [config.md](config.md)).
- Linux-only: `sysinfo` needs `/proc`.
