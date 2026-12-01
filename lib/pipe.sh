#!/bin/bash
# lib/pipe.sh - pipe system using named pipes (mkfifo)

PIPE_SEG=()
# split a line at "|" (ignores quotes and ||)
split_pipes() {
  local s="$1" i ch cur="" q=""
  PIPE_SEG=()
  for ((i=0; i<${#s}; i++)); do
    ch="${s:i:1}"
    if [[ -n "$q" ]]; then
      [[ "$ch" == "$q" ]] && q=""
      cur+="$ch"
    elif [[ "$ch" == "'" || "$ch" == '"' ]]; then
      q="$ch"; cur+="$ch"
    elif [[ "$ch" == "|" ]]; then
      if [[ "${s:i+1:1}" == "|" ]]; then
        cur+="||"; i=$((i + 1))
      else
        PIPE_SEG+=("$cur"); cur=""
      fi
    else
      cur+="$ch"
    fi
  done
  PIPE_SEG+=("$cur")
  (( ${#PIPE_SEG[@]} > 1 ))
}

# run commands connected by named pipes
run_pipeline() {
  local n=${#PIPE_SEG[@]} i seg first tmp st pid
  local -a cmds pids

  for ((i=0; i<n; i++)); do
    seg="${PIPE_SEG[i]}"
    seg="${seg#"${seg%%[![:space:]]*}"}"
    seg="${seg%"${seg##*[![:space:]]}"}"
    if [ -z "$seg" ]; then
      echo "${R}mysh: syntax error near '|'${N}"; return 2
    fi
    first="${seg%% *}"
    if ! command -v "$first" >/dev/null 2>&1; then
      suggest "$first"; return 127
    fi
    cmds[i]="$seg"
  done

  tmp=$(mktemp -d) || return 1
  for ((i=0; i<n-1; i++)); do mkfifo "$tmp/pipe$i"; done

  for ((i=0; i<n-1; i++)); do
    if (( i == 0 )); then
      bash -c "${cmds[i]}" > "$tmp/pipe$i" &
    else
      bash -c "${cmds[i]}" < "$tmp/pipe$((i-1))" > "$tmp/pipe$i" &
    fi
    pids+=($!)
  done

  bash -c "${cmds[n-1]}" < "$tmp/pipe$((n-2))"
  st=$?

  for pid in "${pids[@]}"; do wait "$pid" 2>/dev/null; done
  rm -rf "$tmp"
  return $st
}