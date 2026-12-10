HIST_FILE="$HOME/.mysh_history"
NOTE_FILE="$HOME/.mysh_notes"
BACKUP_DIR="$HOME/mysh_backups"
TRASH_DIR="$HOME/.mysh_trash"
TRASH_LOG="$TRASH_DIR/.log"
TODO_FILE="$HOME/.mysh_todo"
EXPENSE_FILE="$HOME/.mysh_expenses"
touch "$HIST_FILE" "$NOTE_FILE"

R=$'\e[1;31m'
G=$'\e[1;32m'
Y=$'\e[1;33m'
C=$'\e[1;36m'
N=$'\e[0m'

PG=$'\001\e[1;32m\002'
PR=$'\001\e[1;31m\002'
PN=$'\001\e[0m\002'

BUILTINS="cd help history sysinfo calc note notes backup stats psinfo disk del undo todo timer passgen conv expense jobs fg clear exit"
KNOWN="$BUILTINS ls pwd cat echo grep mkdir rmdir rm cp mv touch head tail sort uniq wc find chmod ps top kill date cal man nano df du free whoami uname sleep tar who id awk sed less more which"

LAST=0

JOB_PID=()
JOB_CMD=()
JOB_N=0