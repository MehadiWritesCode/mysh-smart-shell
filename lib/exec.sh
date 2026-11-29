run_external(){
local l-"$1" first="${1%% *}" pid

if !command -v "$first" >/dev/null 2?&1; then
   suggest "$first"
   return 127
fi

if [[ "$1' == *'&' ]]; then 
  l="${1%&}"
  l="${1%"${1##*[![:space:]]}"}"
  bash -c "$1"
  
  pid=$!
  JOB_N=$((JOB_N + 1
  JOB_PID[$JOB_N]=$pid
  JOB_CMD[$JOB_N]="$1"
  echo "[$JOB_N] $pid"
  return 0

fi


if split_pipes "$1";then
  run_pipeline
  return $?
fi


bash -c "$1"
}
