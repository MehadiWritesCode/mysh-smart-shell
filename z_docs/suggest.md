# `lib/suggest.sh` — "Did you mean?" Engine

**Role:** When a command is not found, print an error and suggest the closest known command.

Example:

```
> sysinf
mysh: sysinf: command not found
Did you mean: sysinfo ?
```

---

## 1. `lev <a> <b>` — edit distance

Computes the **Levenshtein distance**: the minimum number of single-character insertions, deletions or substitutions needed to turn `a` into `b`.

- Uses the two-row dynamic-programming method (`prev` and `curr` arrays), so memory is O(length of b).
- Pure bash — no external tools.
- Because bash functions cannot return strings/numbers well, the result is stored in the global `LEV`.

| a | b | LEV |
|---|---|----:|
| `sysinf` | `sysinfo` | 1 |
| `gerp` | `grep` | 2 |
| `cat` | `cat` | 0 |

## 2. `suggest <word>`

Step by step:

1. **Limit:** `limit=2`, or `1` if the word has 3 characters or fewer (short words produce too many false matches).
2. **Scan:** for every name in `$KNOWN`, compute `lev`. Keep the lowest distance `bd` and a space-separated `list` of all names tied at that distance.
3. **Prefix fallback:** if the best distance is above the limit and the word has at least 2 characters, collect every known command that *starts with* the word (e.g. `sys` → `sysinfo`). If any exist, set `bd=0` so they are shown.
4. **Output:** always print `mysh: <word>: command not found` in red. If `bd <= limit`, also print `Did you mean: a, b ?`.

## 3. Who calls it

| Caller | When |
|--------|------|
| `run_external` ([exec.md](exec.md)) | The first word is not a command on the system |
| `run_pipeline` ([pipe.md](pipe.md)) | The first word of *any* pipe segment is unknown |

Both then return status `127` (the standard "command not found" code).

## 4. Tuning

- Add more names to `KNOWN` in [config.sh](config.md) to improve suggestions.
- Change `limit` to make matching stricter or looser.
- Edge case: a word that is far from everything and has no prefix match gets only the error line, with no suggestion.
