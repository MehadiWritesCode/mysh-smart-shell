# `lib/extras.sh` — Extra Commands

**Role:** Monitoring and safe file handling: `stats`, `psinfo`, `disk`, `del`, `undo`.

---

## `stats_cmd`

Reads `$HIST_FILE` and shows the 5 most-used commands.

```bash
awk '{print $1}' HIST | sort | uniq -c | sort -rn | head -5
```

Takes the first word of each history line, counts, sorts by count, and formats as `1. ls   12 times`. Ends with `Total commands: N`. If history is empty, prints `No history yet.` and returns 1.

## `psinfo_cmd [n]`

Shows the top *n* processes by memory (default 10; non-numeric input falls back to 10).

- Loops over `/proc/[0-9]*` and runs `awk` on each `status` file to read `Name`, `State`, and `VmRSS`.
- `VmRSS` is in kB; it is divided by 1024 to get MB.
- Output is sorted numerically (largest first), cut to *n*, and the one-letter state is translated:

| Code | Word |
|------|------|
| S | sleeping |
| R | running |
| I | idle |
| Z | zombie |
| D | disk-wait |

Kernel threads have no `VmRSS`, so they appear as `0.0 MB`. `2>/dev/null` hides errors from processes that exit while being read.

## `disk_cmd`

Runs `df -h --output=target,size,used,pcent` while excluding `tmpfs`, `devtmpfs`, `squashfs` and `overlay`, then prints each filesystem with a 20-character bar (1 `#` = 5%).

```
/                  42G / 100G   [########------------] 42%
```

`--output` is a GNU `df` option, so this needs GNU coreutils (Linux).

## `del_cmd <file...>` — safe delete

Instead of `rm`, files are **moved** into `$TRASH_DIR`.

For each argument:

1. Missing → `del: <f>: not found` and continue with the next one.
2. Compute the absolute original path.
3. Destination: `$TRASH_DIR/<YYYYmmdd_HHMMSS>_<basename>` (the timestamp avoids name clashes).
4. `mv -- "$f" "$dest"`, then append `dest|orig` to `$TRASH_LOG`.

Works with several files and with folders.

## `undo_cmd` — restore last deleted

1. Reads the **last** line of `$TRASH_LOG` (so undo is last-in, first-out).
2. Splits it at the first `|` into `dest` and `orig`.
3. Safety checks:
   - Trashed file missing → error, and the stale log line is removed.
   - Original path already exists → refuses (never overwrites).
4. Moves the file back and deletes that log line (`sed -i '$d'`).

Call `undo` repeatedly to restore earlier deletions one by one.

## Dependencies

`HIST_FILE`, `TRASH_DIR`, `TRASH_LOG`, colors from [config.md](config.md). `stats`, `psinfo` and `disk` are Linux-specific.
