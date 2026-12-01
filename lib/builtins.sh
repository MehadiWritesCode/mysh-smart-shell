#|/bin/bash

cd_cmd() {
  local t="${1:-$HOME}"
  t="${t/#\~/$HOME}"
  cd "$t" 2>/dev/null || { echo "${R}cd: $1: No such directory${N}"; return 1; }
}


sysinfo_cmd(){
 local cpu cores total avail used pct up load bar i filled
 cpu=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//')
 cores=$(grep -c ^processor /proc/cpuinfo)

 total=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)
 avail=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)
 used=$((total - avail))
 pct=$((used * 100 / total))

 up=$(awk '{s=int($1); printf "%dh %dm", s/3600, (s%3600)/60}' /proc/uptime)
 load=$(cut -d' '-f1-3 /proc/loadavg)

 filled=$((pct / 5)); bar=""
 for ((i=0; i<20; i++));
 do
  if((i < filled));
   then
      bar+="#";
  else
     bar+="-";
  fi
 done

 echo "${C}---- System Info ----${N}"
 echo "User    : $USER@$(hostname)"
 echo "CPU     : #cpu ($cores cores)"
 echo "RAM     : ${used}MB / ${total}MB  [$bar] ${pct}%"
 echo "Load    : $load"
 echo "Uptime  : $up"
}



calc_cmd() {
  local expr="$1" res
  [ -z "$expr" ] && { echo "Usage: calc <expression>   e.g. calc 5*3"; return 1; }

  if command -v bc >/dev/null 2>&1; then
    res=$(echo "scale=4; $expr" | bc -l 2>/dev/null)
  else
    res=$(awk "BEGIN{print $expr}" 2>/dev/null)
  fi

  if [ -z "$res" ]; then
    echo "${R}Invalid expression${N}"
    return 1
  fi
  echo "${G}= $res${N}"
}



note_cmd() {
  local t="$1"
  t="${t#\"}"; t="${t%\"}"           
  [ -z "$t" ] && { echo "Usage: note <text>"; return 1; }
  echo "$(date '+%Y-%m-%d %H:%M') | $t" >> "$NOTE_FILE"
  echo "${G}Note saved.${N}"
}


notes_cmd() {
  if [ -s "$NOTE_FILE" ]; then nl -ba "$NOTE_FILE"; else echo "No notes yet."; fi
}


backup_cmd() {
  local abs name out
  [ -z "$1" ] && { echo "Usage: backup <folder>"; return 1; }

  abs=$(cd "$1" 2>/dev/null && pwd) || { echo "${R}Folder not found: $1${N}"; return 1; }

  name=$(basename "$abs")
  mkdir -p "$BACKUP_DIR"
  out="$BACKUP_DIR/${name}_$(date +%Y%m%d_%H%M%S).tar.gz"

  tar -czf "$out" -C "$(dirname "$abs")" "$name" && echo "${G}Backup created: $out${N}"
}
