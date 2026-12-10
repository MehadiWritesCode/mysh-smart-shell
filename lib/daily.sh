#!/bin/bash
# lib/daily.sh - everyday commands: todo, timer, passgen, conv, expense

# check that $1 is a valid line number of the todo file
_todo_valid() {
  [[ "$1" =~ ^[0-9]+$ ]] && (( $1 >= 1 && $1 <= $(wc -l < "$TODO_FILE") ))
}

# simple task list: todo | todo add <task> | todo done <n> | todo rm <n>
todo_cmd() {
  local a="$1" sub rest=""
  sub="${a%% *}"
  [[ "$a" == *" "* ]] && rest="${a#* }"
  touch "$TODO_FILE"
  case "$sub" in
    add)
      [ -z "$rest" ] && { echo "Usage: todo add <task>"; return 1; }
      echo "[ ] $rest" >> "$TODO_FILE"; echo "${G}Task added.${N}" ;;
    done)
      _todo_valid "$rest" || { echo "${R}Usage: todo done <task number>${N}"; return 1; }
      sed -i "${rest}s/^\[ \]/[x]/" "$TODO_FILE"; echo "${G}Task $rest marked as done.${N}" ;;
    rm)
      _todo_valid "$rest" || { echo "${R}Usage: todo rm <task number>${N}"; return 1; }
      sed -i "${rest}d" "$TODO_FILE"; echo "${Y}Task $rest removed.${N}" ;;
    ""|list)
      if [ -s "$TODO_FILE" ]; then nl -ba "$TODO_FILE"; else echo "No tasks. Add one: todo add <task>"; fi ;;
    *)
      echo "Usage: todo | todo add <task> | todo done <n> | todo rm <n>"; return 1 ;;
  esac
}

# countdown timer: timer 90, timer 5m, timer 1m30s, timer 1h
timer_cmd() {
  local t="$1" secs left stop=0
  if [ -z "$t" ] || ! [[ "$t" =~ ^(([0-9]+)h)?(([0-9]+)m)?(([0-9]+)s?)?$ ]]; then
    echo "Usage: timer <time>   e.g. timer 90, timer 5m, timer 1m30s"; return 1
  fi
  secs=$(( ${BASH_REMATCH[2]:-0} * 3600 + ${BASH_REMATCH[4]:-0} * 60 + ${BASH_REMATCH[6]:-0} ))
  (( secs > 0 )) || { echo "Time must be more than 0."; return 1; }
  left=$secs
  trap 'stop=1' INT
  while (( left > 0 && stop == 0 )); do
    printf "\r${C}Time left: %02d:%02d:%02d${N}  " $((left / 3600)) $(((left % 3600) / 60)) $((left % 60))
    sleep 1; left=$((left - 1))
  done
  trap 'echo' INT
  if (( stop == 1 )); then printf "\r${Y}Timer stopped.${N}            \n"; return 1; fi
  printf "\r${G}Time is up!${N}              \n"; printf '\a'
}

# random password: passgen [length]
passgen_cmd() {
  local len="${1:-12}"
  if ! [[ "$len" =~ ^[0-9]+$ ]] || (( len < 4 || len > 64 )); then
    echo "Usage: passgen [length 4-64]"; return 1
  fi
  echo "${G}$(LC_ALL=C tr -dc 'A-Za-z0-9!@#$%&*?' < /dev/urandom | head -c "$len")${N}"
}

# unit converter: conv <value> <from> <to>
conv_cmd() {
  local v="$1" from="$2" to="$3" f="" res
  if [ $# -lt 3 ] || ! [[ "$v" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Usage: conv <value> <from> <to>   e.g. conv 10 km mi"; return 1
  fi
  case "$from:$to" in
    km:mi) f=0.621371 ;; mi:km) f=1.609344 ;; m:ft) f=3.28084 ;; ft:m) f=0.3048 ;;
    cm:in) f=0.393701 ;; in:cm) f=2.54 ;; kg:lb) f=2.20462 ;; lb:kg) f=0.453592 ;;
    c:f) res=$(awk -v v="$v" 'BEGIN{printf "%.2f", v*9/5+32}') ;;
    f:c) res=$(awk -v v="$v" 'BEGIN{printf "%.2f", (v-32)*5/9}') ;;
    *) echo "${R}Unsupported conversion.${N}"
       echo "Supported (both ways): km-mi, m-ft, cm-in, kg-lb, c-f"; return 1 ;;
  esac
  [ -n "$f" ] && res=$(awk -v v="$v" -v f="$f" 'BEGIN{printf "%.2f", v*f}')
  echo "${G}$v $from = $res $to${N}"
}

# expense tracker: expense <amount> <category> [note] | expense (monthly report)
expense_cmd() {
  local a="$1" amt cat note today
  touch "$EXPENSE_FILE"
  if [ -z "$a" ] || [ "$a" = "report" ]; then
    [ -s "$EXPENSE_FILE" ] || { echo "No expenses yet. Add one: expense 250 food"; return 0; }
    echo "${C}---- Expenses: $(date '+%B %Y') ----${N}"
    awk -F'|' -v m="$(date +%Y-%m)" 'index($1, m) == 1 {s[$3] += $2} END{for (c in s) printf "%.2f %s\n", s[c], c}' "$EXPENSE_FILE" \
      | sort -rn | awk '{printf "  %-12s %10.2f\n", $2, $1; t += $1} END{printf "  %-12s %10.2f\n", "TOTAL", t}'
    today=$(awk -F'|' -v d="$(date +%F)" '$1 == d {t += $2} END{printf "%.2f", t}' "$EXPENSE_FILE")
    echo "  Today: $today"
    return 0
  fi
  read -r amt cat note <<< "$a"
  if ! [[ "$amt" =~ ^[0-9]+(\.[0-9]+)?$ ]] || [ -z "$cat" ]; then
    echo "Usage: expense <amount> <category> [note]   e.g. expense 250 food"; return 1
  fi
  echo "$(date +%F)|$amt|$cat|$note" >> "$EXPENSE_FILE"
  echo "${G}Saved: $amt ($cat)${N}"
}