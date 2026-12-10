#!/bin/bash

# LOAD MODULE
# find the folder where mysh.sh is stored, so the shell can be started from

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# the order matters: config first , because the other files use its variables.
for module in config ui suggest builtins extras daily jobs pipe exec;
do
 if [ -f "$SCRIPT_DIR/lib/$module.sh" ];
  then
     source  "$SCRIPT_DIR/lib/$module.sh"
 else
   echo "MySH error: missing module lib/$module.sh" >&2
   exit 1
 fi
done



# STARTUP SETTINGS
# enable history support
set -o history
history -r "$HIST_FILE"

trap 'echo' INT


# SECTION8: MAIN LOOP (Read -> Parse -> Execute -> Repeat)
banner
while true;
do
 # build the promt
 if [[ "$PWD" == "$HOME"* ]]; then dir="~${PWD#$HOME}"; else dir="$PWD"; fi
 
 # Green prompt if the last command succeeded,red if it failed
 if [ "$LAST" -eq 0 ]; then COL=$PG; else  COL=$PR; fi
 PROMPT="${COL}[$(date +%H:%M)] ${USER:-$(whoami)}@mysh${PN}:${dir} > " 

 # read the command 
 IFS= read -e -r -p "$PROMPT" line || { echo; echo "Bye!"; break;}


 # trim leading and trailing spaces
 line="${line#"${line%%[![:space:]]*}"}"
 line="${line%"${line##*[![:space:]]}"}"
 [ -z "$line" ] && continue # empty input: show prompt again

 # history expansion: !! and !n
 if [ "$line" = "!!" ];
 then
   line=$(tail -n 1 "$HIST_FILE")
   [ -z "$line" ] && { echo "NO history yet."; LAST=1; continue;}
   echo "$line"

 elif [[ "$line" =~ ^!([0-9]+)$ ]];
 then
   # replace the line  with the n-th line of the history file
   line=$(sed -n "${BASH_REMATCH[1]}p" "$HIST_FILE")
   [ -z "$line" ] && { echo "${R}No such history entry${N}"; LAST=1; continue;
}
 
  echo "$line"
  fi

 # save the command  to the histor file (and to the arrow key history)
 echo "$line" >> "$HIST_FILE"
 history -s "$line"

 # Parse : split into command name and arguments
 cmd="${line%% *}"
 args=""
 [[ "$line" == *" "* ]] && args="${line#* }"
 
 
 # execute
 case "$cmd" in
 exit|quit) echo "Bye!"; break;;
 help)      show_help "$args";    LAST=$? ;;
 clear)     clear;	            	LAST=0 ;;
 cd)	      cd_cmd "$args";	      LAST=$? ;;
 history)   nl -ba "$HIST_FILE";  LAST=0 ;;
 sysinfo)   sysinfo_cmd;          LAST=$? ;;
 calc)      calc_cmd "$args";     LAST=$? ;;
 note)      note_cmd "$args";     LAST=$? ;;
 notes)     notes_cmd;            LAST=$? ;;
 backup)    backup_cmd "$args";   LAST=$? ;;
 jobs)      jobs_cmd;             LAST=0 ;;
 fg)        fg_cmd "$args";       LAST=$? ;;
 todo)      todo_cmd "$args";     LAST=$? ;;
 timer)     timer_cmd "$args";    LAST=$? ;;
 passgen)   passgen_cmd "$args";  LAST=$? ;;
 conv)      conv_cmd $args;       LAST=$? ;;
 expense)   expense_cmd "$args";  LAST=$? ;;
 stats)     stats_cmd;            LAST=$? ;;
 psinfo)    psinfo_cmd $args;     LAST=$? ;;
 disk)      disk_cmd;             LAST=$? ;;
 del)       del_cmd $args;        LAST=$? ;;
 undo)      undo_cmd;             LAST=$? ;;
 *)         run_external "$line"; LAST=$? ;;

esac
done