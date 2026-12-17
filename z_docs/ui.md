# `lib/ui.sh` — Banner and Help System

**Role:** Everything the user *reads* that is not command output: the welcome banner and the `help` command.

---

## 1. `banner`

Clears the screen and prints the cyan ASCII-art "MySH" logo, a yellow tagline, and a hint (`Type help ...`). Called once from `mysh.sh` before the loop starts.

## 2. `_h <name> <description>`

Tiny helper that prints one help line:

```
  cd <dir>           change directory
```

The name is green and padded to 18 characters (`%-18s`) so descriptions line up.

## 3. Category functions

Each one prints a heading and its commands using `_h`.

| Function | Category | Commands shown |
|----------|----------|----------------|
| `help_general` | general | help, history, `!!`, `!n`, cd, clear, exit |
| `help_system` | system | sysinfo, psinfo, disk |
| `help_files` | files | backup, del, undo |
| `help_productivity` | productivity | note, notes, todo, expense, timer |
| `help_tools` | tools | calc, conv, passgen, stats |
| `help_jobs` | jobs | `cmd &`, jobs, fg, pipes (+ a note that normal Linux commands and `>` work) |

## 4. `show_help [category|number]`

```bash
HELP_CATS=(general system files productivity tools jobs)
```

| Input | Result |
|-------|--------|
| `help` | Menu of categories with numbers 1–7 |
| `help 2` | The 2nd category (`system`) |
| `help 7` | `all` — every category |
| `help tools` | Category by name |
| `help 9` | Error: `no category number 9 (use 1 to 7)`, returns 1 |
| `help xyz` | Error: `unknown category`, returns 1 |

How it works:

1. If the argument is a number, it is converted to a name using `HELP_CATS` (index − 1). `total + 1` means "all".
2. A `case` statement then handles `""` (menu), a category name, or `all`.
3. A category is run dynamically with `help_"$arg"` — this is why the function names must be exactly `help_<category>`.

## 5. Adding a help category

1. Write `help_newcat() { echo "${C}Title${N}"; _h "cmd" "what it does"; }`.
2. Append `newcat` to `HELP_CATS`.
3. Add its line to the menu in `show_help` and add it to the `case` pattern list.
4. Remember the menu's **"all" number** is `total + 1`, so the menu text for "all" must be updated (e.g. `8`).
