#!/bin/bash
# lib/exec.sh - running external commands

# run an external command (foreground, background or pipeline)
run_external() {
  local l="$1" first="${1%% *}" pid

  if ! command -v "$first" >/dev/null 2>&1; then
    suggest "$first"
    return 127
  fi

  if [[ "$l" == *'&' ]]; then
    l="${l%&}"
    l="${l%"${l##*[![:space:]]}"}"
    bash -c "$l" &
    pid=$!
    JOB_N=$((JOB_N + 1))
    JOB_PID[$JOB_N]=$pid
    JOB_CMD[$JOB_N]="$l"
    echo "[$JOB_N] $pid"
    return 0
  fi

  if split_pipes "$l"; then
    run_pipeline
    return $?
  fi

  bash -c "$l"
}