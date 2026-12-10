#!/bin/bash
# lib/extras.sh - extra commands: stats, psinfo, disk, del, undo

# most used commands (from the history file)
stats_cmd() {
  [ -s "$HIST_FILE" ] || { echo "No history yet."; return 1; }
  echo "${C}---- Most used commands ----${N}"
  awk '{print $1}' "$HIST_FILE" | sort | uniq -c | sort -rn | head -5 \
    | awk '{printf "  %d. %-12s %d %s\n", NR, $2, $1, ($1==1 ? "time" : "times")}'
  echo "Total commands: $(wc -l < "$HIST_FILE")"
}

# top processes by memory, read directly from /proc
psinfo_cmd() {
  local n="${1:-10}" d pid
  [[ "$n" =~ ^[0-9]+$ ]] || n=10
  echo "${C}---- Top $n processes by memory ----${N}"
  printf "%-7s %-20s %-10s %s\n" PID NAME STATE MEMORY
  for d in /proc/[0-9]*; do
    pid="${d#/proc/}"
    awk -v pid="$pid" '/^Name:/{n=$2} /^State:/{s=$2} /^VmRSS:/{m=$2/1024} END{printf "%.1f %s %s %s\n", m, pid, n, s}' "$d/status" 2>/dev/null
  done | sort -rn | head -n "$n" | awk '{
    st=$4; w=st
    if (st=="S") w="sleeping"; else if (st=="R") w="running"; else if (st=="I") w="idle"
    else if (st=="Z") w="zombie"; else if (st=="D") w="disk-wait"
    printf "%-7s %-20s %-10s %.1f MB\n", $2, $3, w, $1 }'
}

# disk usage with bars
disk_cmd() {
  local mnt size used pct i filled bar
  echo "${C}---- Disk Usage ----${N}"
  df -h --output=target,size,used,pcent -x tmpfs -x devtmpfs -x squashfs -x overlay 2>/dev/null | tail -n +2 |
  while read -r mnt size used pct; do
    pct="${pct%\%}"; filled=$((pct / 5)); bar=""
    for ((i=0; i<20; i++)); do
      if ((i < filled)); then bar+="#"; else bar+="-"; fi
    done
    printf "%-16s %6s / %-6s [%s] %s%%\n" "$mnt" "$used" "$size" "$bar" "$pct"
  done
}

# safe delete: move files to the trash folder instead of removing them
del_cmd() {
  local f orig dest
  [ $# -eq 0 ] && { echo "Usage: del <file or folder>"; return 1; }
  mkdir -p "$TRASH_DIR"
  for f in "$@"; do
    if [ ! -e "$f" ]; then echo "${R}del: $f: not found${N}"; continue; fi
    orig="$(cd "$(dirname "$f")" && pwd)/$(basename "$f")"
    dest="$TRASH_DIR/$(date +%Y%m%d_%H%M%S)_$(basename "$f")"
    mv -- "$f" "$dest" && echo "$dest|$orig" >> "$TRASH_LOG" && echo "${Y}Moved to trash: $f${N}"
  done
}

# restore the last deleted file
undo_cmd() {
  local last dest orig
  [ -s "$TRASH_LOG" ] || { echo "Nothing to undo."; return 1; }
  last=$(tail -n 1 "$TRASH_LOG")
  dest="${last%%|*}"; orig="${last#*|}"
  if [ ! -e "$dest" ]; then
    echo "${R}undo: trashed file is missing${N}"; sed -i '$d' "$TRASH_LOG"; return 1
  fi
  if [ -e "$orig" ]; then echo "${R}undo: $orig already exists${N}"; return 1; fi
  mv -- "$dest" "$orig" && sed -i '$d' "$TRASH_LOG" && echo "${G}Restored: $orig${N}"
}