#!/bin/bash
# Claude Code status line，Tokyo Night 膠囊。樣式改下面 style 的預設值：line | clean | blocks | fill
# 顯示：model | 5h 剩餘額度（重置時間）| 每週剩餘額度（重置時間）
style="${1:-blocks}"
IFS='|' read -r model h5 h5r wk wkr < <(jq -r '
  def left: if . == null then "" else ([100 - ., 0] | max | round) end;
  [ (.model.display_name // "Unknown" | gsub("\\|"; "/")),
    (.rate_limits.five_hour.used_percentage | left), (.rate_limits.five_hour.resets_at // ""),
    (.rate_limits.seven_day.used_percentage | left), (.rate_limits.seven_day.resets_at // "")
  ] | map(tostring) | join("|")')
[ -n "$h5r" ] && h5r=$(date -r "$h5r" +%H:%M 2>/dev/null)
[ -n "$wkr" ] && wkr=$(date -r "$wkr" "+%m/%d %H:%M" 2>/dev/null)

BLUE='122;162;247' PURPLE='187;154;247' CYAN='125;207;255'
YELLOW='224;175;104' RED='247;118;142' TEXT='192;202;245' MUTED='115;125;170'
LINE='59;66;97' PANEL='26;38;64' DARK='1;20;35'
R=$'\033[0m' B=$'\033[1m' NB=$'\033[22m'
CAP_L=$'\xee\x82\xb6' CAP_R=$'\xee\x82\xb4'
fg() { printf '\033[38;2;%sm' "$1"; }
bg() { printf '\033[48;2;%sm' "$1"; }

pill() { # 底色 內容
  printf '%s%s%s%s%s%s%s%s' "$(fg "$1")" "$CAP_L" "$(bg "$1")" "$2" "$R" "$(fg "$1")" "$CAP_R" "$R"
}
gauge() { # 剩餘% 顏色 實心字元 空心字元
  local i n on='' off=''; n=$(( ($1 + 5) / 10 ))
  [ "$1" -gt 0 ] && [ "$n" -eq 0 ] && n=1
  for ((i=0;i<10;i++)); do if [ $i -lt $n ]; then on+="$3"; else off+="$4"; fi; done
  printf '%s%s%s%s' "$(fg "$2")" "$on" "$(fg $LINE)" "$off"
}
quota() { # 標籤 剩餘% 重置時間 顏色 填滿底色
  [ -z "$2" ] && return
  local c="$4" f="$5" t n rc
  # 剩餘 10% 以下紅、30% 以下黃
  if [ "$2" -le 10 ]; then c=$RED f='110;45;65'; elif [ "$2" -le 30 ]; then c=$YELLOW f='100;78;45'; fi
  printf ' '
  case "$style" in
    fill) # 整顆膠囊就是額度條
      t="$1  $2%"; [ -n "$3" ] && t+="  $3"
      n=$(( (${#t} * $2 + 50) / 100 )); rc=$PANEL; [ "$2" -ge 100 ] && rc=$f
      printf '%s%s%s%s%s%s%s%s%s%s%s' "$(fg "$f")" "$CAP_L" "$(bg "$f")" "$(fg $TEXT)" "${t:0:n}" \
        "$(bg $PANEL)" "${t:n}" "$R" "$(fg "$rc")" "$CAP_R" "$R" ;;
    *)
      case "$style" in
        blocks) t="$(gauge "$2" "$c" ▰ ▱)" ;;
        *)      t="$(gauge "$2" "$c" ━ ━)" ;;
      esac
      t="$(fg $MUTED)$1 $t"
      [ "$style" != clean ] && t+=" $B$(fg "$c")$2%$NB"
      [ -n "$3" ] && t+=" $(fg $MUTED)$3"
      pill "$PANEL" "$t" ;;
  esac
}

pill "$BLUE" "$B$(fg $DARK)$model"
quota 5h   "$h5" "$h5r" "$CYAN"   '38;84;120'
quota Week "$wk" "$wkr" "$PURPLE" '78;64;124'
printf '\n'
