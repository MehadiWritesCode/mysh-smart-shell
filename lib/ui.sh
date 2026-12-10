#!/bin/bash

# Print the ASCII-art welcome banner when the shell starts.
banner(){
  clear
  echo "${C}"
  echo "  __  __       ____  _   _ "
  echo " |  \/  |_   _/ ___|| | | |"
  echo " | |\/| | | | \___ \| |_| |"
  echo " | |  | | |_| |___) |  _  |"
  echo " |_|  |_|\__, |____/|_| |_|"
  echo "         |___/             "
  echo "${N}${Y} Smart Shell with Suggestion and Job Control${N}"
  echo " Type ${G}help${N} to see commands, ${G}exit${N} to quit"
  echo
}


# one help line: command name (green) + description
_h() { printf "  ${G}%-18s${N} %s\n" "$1" "$2"; }

help_general() {
  echo "${C}General${N}"
  _h "help [number]" "show help by category (e.g. help 2)"
  _h "history" "show all previous commands (numbered)"
  _h "!!" "run the last command again"
  _h "!n" "run command number n again (e.g. !3)"
  _h "cd <dir>" "change directory"
  _h "clear" "clear the screen"
  _h "exit" "quit MySH"
}

help_system() {
  echo "${C}System${N}"
  _h "sysinfo" "show CPU, RAM and uptime"
  _h "psinfo [n]" "top n processes by memory (from /proc)"
  _h "disk" "disk usage with bars"
}

help_files() {
  echo "${C}Files${N}"
  _h "backup <folder>" "create a tar.gz backup of a folder"
  _h "del <file>" "safe delete (move to trash)"
  _h "undo" "restore the last deleted file"
}

help_productivity() {
  echo "${C}Productivity${N}"
  _h "note <text>" "save a quick note"
  _h "notes" "show all saved notes"
  _h "todo" "task list (todo add <task>, done <n>, rm <n>)"
  _h "expense" "expense tracker (expense 250 food; no args = report)"
  _h "timer <time>" "countdown timer (e.g. timer 5m or 1m30s)"
}

help_tools() {
  echo "${C}Tools${N}"
  _h "calc <expr>" "calculator (e.g. calc 5*3)"
  _h "conv" "unit converter (e.g. conv 10 km mi)"
  _h "passgen [n]" "random password (default 12 characters)"
  _h "stats" "show your most used commands"
}

help_jobs() {
  echo "${C}Jobs and Pipes${N}"
  _h "cmd &" "run a command in the background (e.g. sleep 30 &)"
  _h "jobs" "list background jobs"
  _h "fg [n]" "bring a background job to the foreground"
  _h "cmd1 | cmd2" "pipe: output of cmd1 becomes input of cmd2"
  echo "  Normal Linux commands and > redirection also work."
}

# help categories (the number in "help 2" is the position in this list)
HELP_CATS=(general system files productivity tools jobs)

# help: category list, or details of one category (by number or name)
show_help() {
  local arg="$1" total=${#HELP_CATS[@]} c

  if [[ "$arg" =~ ^[0-9]+$ ]]; then
    if (( arg >= 1 && arg <= total )); then arg="${HELP_CATS[arg-1]}"
    elif (( arg == total + 1 )); then arg="all"
    else
      echo "${R}help: no category number $arg${N}  (use 1 to $((total + 1)))"; return 1
    fi
  fi

  case "$arg" in
    "")
      echo "${C}MySH Help${N}  (type: help <number>)"
      echo
      printf "  ${G}1${N}  %-13s %s\n" general      "help, history, !!, !n, cd, clear, exit"
      printf "  ${G}2${N}  %-13s %s\n" system       "sysinfo, psinfo, disk"
      printf "  ${G}3${N}  %-13s %s\n" files        "backup, del, undo"
      printf "  ${G}4${N}  %-13s %s\n" productivity "note, notes, todo, expense, timer"
      printf "  ${G}5${N}  %-13s %s\n" tools        "calc, conv, passgen, stats"
      printf "  ${G}6${N}  %-13s %s\n" jobs         "cmd &, jobs, fg, cmd1 | cmd2"
      printf "  ${G}7${N}  %-13s %s\n" all          "show everything"
      echo
      echo "Example:  help 2" ;;
    general|system|files|productivity|tools|jobs)
      help_"$arg" ;;
    all)
      for c in "${HELP_CATS[@]}"; do help_"$c"; echo; done ;;
    *)
      echo "${R}help: unknown category '$arg'${N}  (type: help)"
      return 1 ;;
  esac
}