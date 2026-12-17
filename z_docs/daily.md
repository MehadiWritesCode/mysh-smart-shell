# `lib/daily.sh` — Everyday Commands

**Role:** Small personal-productivity tools: `todo`, `timer`, `passgen`, `conv`, `expense`.

---

## `todo_cmd`

| Usage | Effect |
|-------|--------|
| `todo` or `todo list` | Show tasks with numbers |
| `todo add <task>` | Append `[ ] task` |
| `todo done <n>` | Change line *n* from `[ ]` to `[x]` (`sed -i "Ns/^\[ \]/[x]/"`) |
| `todo rm <n>` | Delete line *n* (`sed -i "Nd"`) |

The first word is the subcommand; the rest is its argument. Helper **`_todo_valid <n>`** checks that *n* is a number between 1 and the file's line count, so bad input never reaches `sed`.

## `timer_cmd <time>`

Accepted formats: `90`, `90s`, `5m`, `1h`, `1m30s`, `1h2m3s`.

- Validated by a regex with three optional groups (hours, minutes, seconds); `BASH_REMATCH` is used to extract them.
- `secs = h*3600 + m*60 + s`. Zero is rejected.
- Loop: prints `Time left: HH:MM:SS` on the same line using `\r`, sleeps 1 s, decrements.
- **Ctrl+C** inside the timer sets a `stop` flag (local `trap 'stop=1' INT`) so only the timer stops, not the whole shell. The shell's normal `trap 'echo' INT` is restored afterwards.
- On completion prints `Time is up!` and rings the terminal bell (`\a`).

## `passgen_cmd [length]`

- Default length 12; allowed range 4–64.
- Reads random bytes from `/dev/urandom`, keeps only `A-Za-z0-9!@#$%&*?`, and takes the first *length* characters.
- `LC_ALL=C` makes `tr` treat input as raw bytes (prevents "illegal byte sequence" errors).

## `conv_cmd <value> <from> <to>`

Needs exactly 3 arguments and a numeric value (negative and decimal allowed).

| Pair (both directions) | Factor |
|------------------------|--------|
| km ↔ mi | 0.621371 / 1.609344 |
| m ↔ ft | 3.28084 / 0.3048 |
| cm ↔ in | 0.393701 / 2.54 |
| kg ↔ lb | 2.20462 / 0.453592 |
| c ↔ f | formulas `v*9/5+32` and `(v-32)*5/9` |

Linear units use a factor `f`; temperature sets `res` directly. Results are formatted by `awk` with 2 decimals. Anything else prints `Unsupported conversion`.

`mysh.sh` calls this with **unquoted** `$args` so the string is split into 3 words.

## `expense_cmd`

Data format in `$EXPENSE_FILE`: `YYYY-MM-DD|amount|category|note`

| Usage | Effect |
|-------|--------|
| `expense 250 food lunch` | Adds a record (note is optional) |
| `expense` or `expense report` | Monthly report |

`read -r amt cat note <<< "$a"` splits the input: the first word is the amount, the second the category, and **everything left** becomes the note. The amount must be numeric.

The report:

1. Filters lines where the date starts with the current `YYYY-MM` (`index($1, m) == 1`).
2. Sums per category with an awk associative array.
3. Sorts by amount (largest first) and prints a table with a `TOTAL`.
4. Adds `Today: <sum>` for the current date.

## Dependencies

`TODO_FILE`, `EXPENSE_FILE`, colors (see [config.md](config.md)). Needs GNU `sed -i` and `/dev/urandom`.
