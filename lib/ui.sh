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


# Print the list of all commands supported by MySH.
show_help(){
  echo "${C}MySH Commands:${N}"
  echo "  help             - show this list"
  echo "  history          - show all previous commands (numbered)"
  echo "  !!               - run the last command again"
  echo "  !n               - run command number n again (e.g. !3)"
  echo "  sysinfo          - show CPU, RAM and uptime"
  echo "  calc <expr>      - calculator (e.g. calc 5*3)"
  echo "  note <text>      - save a quick note"
  echo "  notes            - show all saved notes"
  echo "  backup <folder>  - create a tar.gz backup of a folder"
  echo "  stats            - show your most used commands"
  echo "  psinfo [n]       - top n processes by memory (from /proc)"
  echo "  disk             - disk usage with bars"
  echo "  del <file>       - safe delete (move to trash)"
  echo "  undo             - restore the last deleted file"
  echo "  cmd &            - run a command in the background (e.g. sleep 30 &)"
  echo "  jobs             - list background jobs"
  echo "  fg [n]           - bring a background job to the foreground"
  echo "  cmd1 | cmd2      - pipe: output of cmd1 becomes input of cmd2"
  echo "  cd, clear, exit  - plus all normal linux commands (with > redirection)"
}