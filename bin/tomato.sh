#!/usr/bin/env bash
set -euo pipefail

# Default duration in minutes (override with first argument: ./tomato.sh 25)
DEFAULT_MINUTES=25
MINUTES="${1:-$DEFAULT_MINUTES}"

if ! [[ "$MINUTES" =~ ^[0-9]+$ ]] || (( MINUTES <= 0 )); then
  echo "Usage: $0 [minutes]  (positive integer, default: $DEFAULT_MINUTES)" >&2
  exit 1
fi

TOTAL_SECONDS=$(( MINUTES * 60 ))
REMAINING=$TOTAL_SECONDS
PAUSED=0
DONE=0

cleanup() {
  # Restore cursor, exit alternate screen buffer, restore terminal settings
  tput cnorm 2>/dev/null || true
  tput rmcup 2>/dev/null || true
  stty echo icanon 2>/dev/null || true
}

trap cleanup EXIT INT TERM

# Enter alternate screen buffer and hide cursor
tput smcup 2>/dev/null || true
tput civis 2>/dev/null || true

# Render centered timer and controls
render() {
  local cols lines
  cols=$(tput cols)
  lines=$(tput lines)

  local mins=$(( REMAINING / 60 ))
  local secs=$(( REMAINING % 60 ))
  local time_str
  time_str=$(printf "%02d:%02d" "$mins" "$secs")

  local status_str=""
  if (( DONE )); then
    status_str="DONE!"
  elif (( PAUSED )); then
    status_str="PAUSED"
  fi

  local controls="[P] Pause/Resume   [R] Restart   [Q] Exit"
  if (( PAUSED )); then
    controls="[P] Resume   [R] Restart   [Q] Exit"
  fi

  local mid_row=$(( lines / 2 ))
  local time_col=$(( (cols - ${#time_str}) / 2 ))
  local status_col=$(( (cols - ${#status_str}) / 2 ))
  local controls_col=$(( (cols - ${#controls}) / 2 ))

  (( time_col < 0 )) && time_col=0
  (( status_col < 0 )) && status_col=0
  (( controls_col < 0 )) && controls_col=0

  clear

  if [[ -n "$status_str" ]]; then
    tput cup $(( mid_row - 2 )) "$status_col"
    printf "%s" "$status_str"
  fi

  tput cup "$mid_row" "$time_col"
  printf "\033[1m%s\033[0m" "$time_str"

  tput cup $(( mid_row + 3 )) "$controls_col"
  printf "%s" "$controls"
}

render

while true; do
  key=""
  # Wait up to 1 second for a single keypress (non-blocking countdown tick)
  if [[ -n "${ZSH_VERSION:-}" ]]; then
    read_cmd=(read -r -s -k 1 -t 1 key)
  else
    read_cmd=(read -r -s -n 1 -t 1 key)
  fi
  if IFS= "${read_cmd[@]}"; then
    case "$key" in
      p|P|" ")
        if (( ! DONE )); then
          PAUSED=$(( 1 - PAUSED ))
          render
        fi
        ;;
      r|R)
        REMAINING=$TOTAL_SECONDS
        PAUSED=0
        DONE=0
        render
        ;;
      q|Q)
        exit 0
        ;;
    esac
    continue
  fi

  if (( ! PAUSED && ! DONE )); then
    if (( REMAINING > 0 )); then
      REMAINING=$(( REMAINING - 1 ))
      if (( REMAINING == 0 )); then
        DONE=1
        printf '\a'
      fi
      render
    fi
  fi
done
