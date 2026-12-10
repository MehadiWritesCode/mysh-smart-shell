jobs_cmd(){

 local i any=0
 
 for i in "${!JOB_PID[@]}";
 do
  any=1
  
  if kill -0 "${JOB_PID[$i]}" 2>/dev/null;
  then 
     echo "[$i] ${G}Running${N} PID=${JOB_PID[$i]}  ${JOB_CMD[$i]}"
  else
     echo "[$i] ${Y}Done${N}    PID=${JOB_PID[$i]}  ${JOB_CMD[$i]}"
     unset 'JOB_PID[i]' 'JOB_CMD[i]'
  fi
 done

 (( any == 0 ))&& echo "No background jobs."
 return 0
}

fg_cmd(){
 local n="$1" idx st

 if [ -z "$n" ];
 then
    
    idx=("${!JOB_PID[@]}")
    (( ${#idx[@]} == 0 )) && { echo "fg: no jobs"; return 1;}
    n=${idx[${#idx[@]}-1]}
 fi

 [ -z "${JOB_PID[$n]}" ] && { echo "${R}fg: no such job: $n${N}"; return 1;}

 echo "${JOB_CMD[$n]}"
 wait "${JOB_PID[$n]}"
 st=$?
 unset 'JOB_PID[n]' 'JOB_CMD[n]'
 return $st

}