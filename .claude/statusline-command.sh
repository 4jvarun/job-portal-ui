#!/bin/bash
# Claude Code statusLine script
# Shows: model display name + context usage progress bar
# Location: job-portal-ui/.claude/statusline-command.sh

input=$(cat)

parsed=$(node -e '
let raw = "";
process.stdin.on("data", d => raw += d);
process.stdin.on("end", () => {
  let data = {};
  try { data = JSON.parse(raw); } catch (e) {}
  const model = (data.model && data.model.display_name) || "Claude";
  const pct = data.context_window && data.context_window.used_percentage;
  process.stdout.write(model + "\n" + (pct === undefined || pct === null ? "" : pct));
});
' <<< "$input")

model=$(printf '%s\n' "$parsed" | sed -n '1p')
used_pct=$(printf '%s\n' "$parsed" | sed -n '2p')

# Dimmed ANSI colors (statusline is rendered dimmed by the terminal)
DIM_CYAN='\033[2;36m'
DIM_GREEN='\033[2;32m'
DIM_YELLOW='\033[2;33m'
DIM_RED='\033[2;31m'
DIM_GRAY='\033[2;37m'
RESET='\033[0m'

BAR_WIDTH=20

if [ -n "$used_pct" ]; then
  pct_int=$(printf '%.0f' "$used_pct")
  [ "$pct_int" -gt 100 ] && pct_int=100
  [ "$pct_int" -lt 0 ] && pct_int=0

  filled=$(( pct_int * BAR_WIDTH / 100 ))
  empty=$(( BAR_WIDTH - filled ))

  if [ "$pct_int" -ge 90 ]; then
    color="$DIM_RED"
  elif [ "$pct_int" -ge 70 ]; then
    color="$DIM_YELLOW"
  else
    color="$DIM_GREEN"
  fi

  bar=""
  i=0
  while [ $i -lt $filled ]; do bar="${bar}#"; i=$((i+1)); done
  i=0
  while [ $i -lt $empty ]; do bar="${bar}-"; i=$((i+1)); done

  printf "${DIM_CYAN}%s${RESET} ${DIM_GRAY}[${color}%s${DIM_GRAY}]${RESET} ${color}%s%%${RESET}\n" "$model" "$bar" "$pct_int"
else
  printf "${DIM_CYAN}%s${RESET} ${DIM_GRAY}[context: n/a]${RESET}\n" "$model"
fi
