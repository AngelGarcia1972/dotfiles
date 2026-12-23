# Banner estilo WALLHACK v3 (una vez por terminal). Para verlo otra vez: wh_banner
wh_banner() {
  emulate -L zsh
  setopt extendedglob
  zmodload zsh/zselect 2>/dev/null
  local dir=~/.config/wallhack
  local W=$'\e[38;5;255m' L=$'\e[38;5;250m' G=$'\e[38;5;244m' D=$'\e[38;5;238m' R=$'\e[0m'
  local US=$'\x1f' RS=$'\x1e' UNLIT=$'\e[38;5;236m'

  # ---- datos ----
  local h=$(date +%H) saludo
  (( 10#$h < 12 )) && saludo="BUENOS DIAS" || { (( 10#$h < 19 )) && saludo="BUENAS TARDES" || saludo="BUENAS NOCHES"; }
  local -a dias meses; dias=(LUN MAR MIE JUE VIE SAB DOM); meses=(ENE FEB MAR ABR MAY JUN JUL AGO SEP OCT NOV DIC)
  local fecha="${dias[$(date +%u)]} $(date +%d) ${meses[$(( 10#$(date +%m) ))]} $(date +%Y)"
  local os=$(sw_vers -productVersion 2>/dev/null)
  local boot=$(sysctl -n kern.boottime 2>/dev/null | sed -E 's/.*sec = ([0-9]+).*/\1/') up="" mins
  if [[ $boot == <-> ]]; then
    mins=$(( ($(date +%s) - boot) / 60 ))
    (( mins >= 1440 )) && up="$(( mins/1440 )) D "
    up+="$(( mins%1440/60 )) H $(( mins%60 )) MIN"
  fi
  local batt=$(pmset -g batt 2>/dev/null) bat="" carga=""
  bat=$(print -r -- "$batt" | grep -Eo '[0-9]+%' | head -1); bat=${bat%\%}
  print -r -- "$batt" | grep -q 'AC Power' && carga=" +"
  local dv=/System/Volumes/Data; [[ -d $dv ]] || dv=/
  local -a df_; df_=(${=$(df -k $dv 2>/dev/null | awk 'NR==2{print $4, $5}')})
  local libre=$(( ${df_[1]:-0} / 1024 / 1024 )) usado=${df_[2]%\%}

  _wh_bar() { local n=$(( ($1 + 5) / 10 )) s="" i; for (( i=1; i<=10; i++ )); do (( i <= n )) && s+="●" || s+="○"; done; print -r -- "$s"; }

  # ---- reloj de matriz de puntos (3x5 por digito; puntos apagados en gris oscuro) ----
  local -A F
  F=(0 "111101101101111" 1 "010110010010111" 2 "111001111100111" 3 "111001111001111" 4 "101101111001001"
     5 "111100111001111" 6 "111100111101111" 7 "111001010010010" 8 "111101111101111" 9 "111101111001111")
  local hora=$(date +%H%M) row d k bit seg; local -a clock
  for (( row=0; row<5; row++ )); do
    seg=""
    for (( k=1; k<=4; k++ )); do
      d=${hora[k]}
      for (( bit=1; bit<=3; bit++ )); do
        [[ ${F[$d][row*3+bit]} == 1 ]] && seg+="$W$US● $RS" || seg+="$UNLIT$US· $RS"
      done
      (( k == 2 )) && { (( row == 1 || row == 3 )) && seg+="$D$US  $RS$W$US●   $RS" || seg+="$D$US      $RS"; }
      (( k == 1 || k == 3 )) && seg+="$D$US  $RS"
    done
    clock+=("$seg")
  done

  local -a txt
  txt=( "${clock[@]}"
    ""
    "$G$US$fecha${RS}$D$US  ·  ${RS}$G${US}DAVID_TERMINAL"
    "$D$US──────────────────────────────────"
    "$W$US● ACCESS GRANTED"
    "$L$US$saludo, ${RS}$W${US}DAVID_"
    ""
    "$G${US}USER     ${RS}$W${US}${(U)USER}"
    "$G${US}HOST     ${RS}$W${US}${(U)${HOST%%.*}}"
    "$G${US}OS       ${RS}$W${US}MACOS $os"
  )
  [[ -n $up ]]    && txt+=("$G${US}ACTIVO   ${RS}$W${US}$up")
  [[ -n $bat ]]   && txt+=("$G${US}BATERIA  ${RS}$W${US}$(_wh_bar $bat)  ${bat}%${RS}$G${US}${carga}")
  [[ -n $usado ]] && txt+=("$G${US}DISCO    ${RS}$W${US}$(_wh_bar $usado)  ${libre} GB ${RS}$G${US}LIBRES")

  _wh_plain() { local s=$1 out="" sg; for sg in "${(@ps:$RS:)s}"; do out+="${sg#*$US}"; done; print -r -- "$out"; }

  # ---- T-rex: el mas grande que quepa (archivos .ans con sombreado) ----
  local -a rex; local rexw=0 txtw=0 l f gap=4 p vis fits=0
  for l in $txt; do p=$(_wh_plain "$l"); (( ${#p} > txtw )) && txtw=${#p}; done
  local cols=${COLUMNS:-80} rows=${LINES:-24}
  for f in rex.ans rex_m.ans rex_s.ans; do
    [[ -f $dir/$f ]] || continue
    rex=("${(@f)$(<$dir/$f)}"); rexw=0
    for l in $rex; do vis=${l//$'\e'\[[0-9;]##m/}; (( ${#vis} > rexw )) && rexw=${#vis}; done
    (( cols >= rexw + gap + txtw && rows >= ${#rex} + 3 )) && { fits=1; break; }
  done

  local animate=1; [[ -t 1 && -z $WH_NO_ANIM ]] || animate=0
  _wh_line() {
    local s=$1 sg c t i
    for sg in "${(@ps:$RS:)s}"; do
      [[ -z $sg ]] && continue
      c=${sg%%$US*}; t=${sg#*$US}
      print -n -r -- "$c"
      if (( animate )); then
        for (( i=1; i<=${#t}; i+=3 )); do print -n -r -- "${t[i,i+2]}"; zselect -t 1 2>/dev/null; done
      else print -n -r -- "$t"; fi
    done
    print -r -- "$R"
  }

  local off=0; (( fits && ${#rex} > ${#txt} )) && off=$(( (${#rex} - ${#txt}) / 2 ))
  print ""
  if (( fits )); then
    local i n=$(( ${#rex} > ${#txt} + off ? ${#rex} : ${#txt} + off )) t pad
    for (( i=1; i<=n; i++ )); do
      t=${txt[i-off]}; (( i - off < 1 )) && t=""
      l=${rex[i]}; vis=${l//$'\e'\[[0-9;]##m/}; pad=$(( rexw + gap - ${#vis} ))
      print -n -r -- "$l$R${(l:pad:: :)}"
      if [[ -n $t ]]; then _wh_line "$t"; else print ""; fi
    done
  else
    for l in "${txt[@]}"; do
      if [[ -n $l ]]; then _wh_line "$l"; else print ""; fi
    done
  fi
  print ""
  unfunction _wh_line _wh_plain _wh_bar
}

if [[ -z "$_WH_BANNER_DONE" ]]; then
  typeset -g _WH_BANNER_DONE=1
  wh_banner
fi
