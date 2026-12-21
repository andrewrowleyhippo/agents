#!/usr/bin/env bash
set -euo pipefail

# Default duration: 25 minutes. Override with first argument (minutes) or TOMATO_TEST_SECONDS.
DEFAULT_MINUTES=25
if [[ -n "${TOMATO_TEST_SECONDS:-}" ]]; then
  TOTAL_SECONDS="$TOMATO_TEST_SECONDS"
  if ! [[ "$TOTAL_SECONDS" =~ ^[0-9]+$ ]] || (( TOTAL_SECONDS <= 0 )); then
    echo "Error: TOMATO_TEST_SECONDS must be a positive integer." >&2
    exit 1
  fi
else
  MINUTES="${1:-$DEFAULT_MINUTES}"
  if ! [[ "$MINUTES" =~ ^[0-9]+$ ]] || (( MINUTES <= 0 )); then
    echo "Usage: $0 [minutes]  (positive integer, default: $DEFAULT_MINUTES)" >&2
    exit 1
  fi
  TOTAL_SECONDS=$(( MINUTES * 60 ))
fi

REMAINING=$TOTAL_SECONDS
PAUSED=0
DONE=0
TARGET_END=$(( $(date +%s) + REMAINING ))

# ANSI color codes
RESET="\033[0m"
BOLD="\033[1m"
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
DIM="\033[2m"

cleanup() {
  # Restore cursor, exit alternate screen buffer, restore terminal settings
  tput cnorm 2>/dev/null || true
  tput rmcup 2>/dev/null || true
  stty echo icanon 2>/dev/null || true
}

on_signal() {
  exit 0
}

trap cleanup EXIT
trap on_signal INT TERM

# Enter alternate screen buffer and hide cursor
tput smcup 2>/dev/null || true
tput civis 2>/dev/null || true

# Render centered timer and controls
render() {
  local cols lines size=""
  if size=$(stty size 2>/dev/null) && [[ "$size" =~ ^[0-9]+\ [0-9]+$ ]]; then
    lines="${size%% *}"
    cols="${size#* }"
  else
    cols=$(tput cols 2>/dev/null || echo 80)
    lines=$(tput lines 2>/dev/null || echo 24)
  fi

  local mins=$(( REMAINING / 60 ))
  local secs=$(( REMAINING % 60 ))
  local time_str
  time_str=$(printf "%02d:%02d" "$mins" "$secs")

  local header="🍅 Tomato Timer"
  local status_str=""
  local status_color=""
  local time_color="$RED"

  if (( DONE )); then
    status_str="DONE!"
    status_color="$GREEN"
    time_color="$GREEN"
  elif (( PAUSED )); then
    status_str="PAUSED"
    status_color="$YELLOW"
    time_color="$YELLOW"
  fi

  local controls="[P] Pause/Resume   [R] Restart   [Q] Quit"
  if (( PAUSED )); then
    controls="[P] Resume   [R] Restart   [Q] Quit"
  fi

  local mid_row=$(( lines / 2 ))
  local header_col=$(( (cols - ${#header} - 1) / 2 ))
  local time_col=$(( (cols - ${#time_str}) / 2 ))
  local status_col=$(( (cols - ${#status_str}) / 2 ))
  local controls_col=$(( (cols - ${#controls}) / 2 ))

  (( header_col < 0 )) && header_col=0
  (( time_col < 0 )) && time_col=0
  (( status_col < 0 )) && status_col=0
  (( controls_col < 0 )) && controls_col=0

  clear 2>/dev/null || true

  tput cup $(( mid_row - 4 )) "$header_col" 2>/dev/null || true
  printf "%b%s%b" "${BOLD}${RED}" "$header" "$RESET"

  if [[ -n "$status_str" ]]; then
    tput cup $(( mid_row - 2 )) "$status_col" 2>/dev/null || true
    printf "%b%s%b" "${BOLD}${status_color}" "$status_str" "$RESET"
  fi

  tput cup "$mid_row" "$time_col" 2>/dev/null || true
  printf "%b%s%b" "${BOLD}${time_color}" "$time_str" "$RESET"

  tput cup $(( mid_row + 3 )) "$controls_col" 2>/dev/null || true
  printf "%b%s%b" "$DIM" "$controls" "$RESET"
}

trap render WINCH

render

while true; do
  key=""
  # Non-blocking single-key read (integer timeout for Bash 3.2 compatibility)
  if [[ -n "${ZSH_VERSION:-}" ]]; then
    read_cmd=(read -r -s -k 1 -t 1 key)
  else
    read_cmd=(read -r -s -n 1 -t 1 key)
  fi

  if IFS= "${read_cmd[@]}"; then
    case "$key" in
      p|P)
        if (( ! DONE )); then
          if (( PAUSED )); then
            PAUSED=0
            TARGET_END=$(( $(date +%s) + REMAINING ))
          else
            PAUSED=1
            local_now=$(date +%s)
            REMAINING=$(( TARGET_END - local_now ))
            (( REMAINING < 0 )) && REMAINING=0
          fi
          render
        fi
        ;;
      r|R)
        REMAINING=$TOTAL_SECONDS
        TARGET_END=$(( $(date +%s) + TOTAL_SECONDS ))
        PAUSED=0
        DONE=0
        render
        ;;
      q|Q)
        exit 0
        ;;
    esac
  fi

  if (( ! PAUSED && ! DONE )); then
    now=$(date +%s)
    new_remaining=$(( TARGET_END - now ))
    if (( new_remaining <= 0 )); then
      REMAINING=0
      DONE=1
      render
    elif (( new_remaining != REMAINING )); then
      REMAINING=$new_remaining
      render
    fi
  fi
done
