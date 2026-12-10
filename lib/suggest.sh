#!/bin/bash
# lib/suggest.sh - "Did you mean?" feature

LEV=0
# edit distance between two words
lev() {
  local a="$1" b="$2" la=${#1} lb=${#2} i j cost m
  local -a prev curr

  for ((j=0; j<=lb; j++)); do prev[j]=$j; done

  for ((i=1; i<=la; i++)); do
    curr[0]=$i
    for ((j=1; j<=lb; j++)); do
      if [[ "${a:i-1:1}" == "${b:j-1:1}" ]]; then cost=0; else cost=1; fi

      m=$((prev[j] + 1))
      (( curr[j-1] + 1 < m )) && m=$((curr[j-1] + 1))
      (( prev[j-1] + cost < m )) && m=$((prev[j-1] + cost))
      curr[j]=$m
    done
    prev=("${curr[@]}")
  done

  LEV=${prev[lb]}
}

# "Did you mean?" suggestion
suggest() {
  local w="$1" c bd=99 limit=2 list=""

  (( ${#w} <= 3 )) && limit=1

  for c in $KNOWN; do
    lev "$w" "$c"
    if (( LEV < bd )); then
      bd=$LEV; list="$c"
    elif (( LEV == bd )); then
      list="$list $c"
    fi
  done

  if (( bd > limit && ${#w} >= 2 )); then
    list=""
    for c in $KNOWN; do [[ "$c" == "$w"* ]] && list="$list $c"; done
    list="${list# }"
    [ -n "$list" ] && bd=0
  fi

  echo "${R}mysh: $w: command not found${N}"
  if (( bd <= limit )); then
    echo "${Y}Did you mean: ${G}${list// /, }${Y} ?${N}"
  fi
}