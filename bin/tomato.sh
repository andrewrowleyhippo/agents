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
DIM="\033[2m"
RED="\033[31m"
GREEN="\033[32m"
YELLOW="\033[33m"
FOREST_GREEN="\033[38;5;22m"

# 5-row block glyphs for large timer display (digits are 5 cols wide, colon is 2 cols wide)
digit_row() {
  local ch="$1" row="$2"
  case "${ch}:${row}" in
    0:0|0:4) printf "█████" ;;
    0:1|0:2|0:3) printf "█   █" ;;
    1:0) printf "  ██ " ;;
    1:1|1:2|1:3) printf "   █ " ;;
    1:4) printf "█████" ;;
    2:0|2:2|2:4) printf "█████" ;;
    2:1) printf "    █" ;;
    2:3) printf "█    " ;;
    3:0|3:2|3:4) printf "█████" ;;
    3:1|3:3) printf "    █" ;;
    4:0|4:1) printf "█   █" ;;
    4:2) printf "█████" ;;
    4:3|4:4) printf "    █" ;;
    5:0|5:2|5:4) printf "█████" ;;
    5:1) printf "█    " ;;
    5:3) printf "    █" ;;
    6:0|6:2|6:4) printf "█████" ;;
    6:1) printf "█    " ;;
    6:3) printf "█   █" ;;
    7:0) printf "█████" ;;
    7:1) printf "    █" ;;
    7:2) printf "   █ " ;;
    7:3) printf "  █  " ;;
    7:4) printf " █   " ;;
    8:0|8:2|8:4) printf "█████" ;;
    8:1|8:3) printf "█   █" ;;
    9:0|9:2|9:4) printf "█████" ;;
    9:1) printf "█   █" ;;
    9:3) printf "    █" ;;
    ::1|::3) printf "██" ;;
    ::0|::2|::4) printf "  " ;;
  esac
}

# Build one row of the large MM:SS block string
big_time_row() {
  local time_str="$1" row="$2" i ch out=""
  for (( i = 0; i < ${#time_str}; i++ )); do
    ch="${time_str:$i:1}"
    if (( i > 0 )); then
      out+=" "
    fi
    out+="$(digit_row "$ch" "$row")"
  done
  printf "%s" "$out"
}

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

# Helper: print centered text at row with given display width and ANSI style
print_centered() {
  local row="$1" display_width="$2" style="$3" text="$4" cols="$5"
  local col=$(( (cols - display_width) / 2 ))
  (( col < 0 )) && col=0
  tput cup "$row" "$col" 2>/dev/null || true
  printf "%b%s%b" "$style" "$text" "$RESET"
}

# Render centered timer, controls, and block-art tomato (responsive for tmux panes)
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

  local header="🍅 Time to focus! 🍅"
  local header_width=20
  local status_str=""
  local state_color="$RED"

  if (( DONE )); then
    status_str="DONE!"
    state_color="$GREEN"
  elif (( PAUSED )); then
    status_str="PAUSED"
    state_color="$YELLOW"
  fi

  local controls="[P] Pause/Resume   [R] Restart   [Q] Quit"
  if (( PAUSED )); then
    controls="[P] Resume   [R] Restart   [Q] Quit"
  fi
  local controls_width=${#controls}
  if (( cols < controls_width )); then
    controls="[P] Pause [R] Reset [Q] Quit"
    controls_width=${#controls}
  fi

  # Tomato block art (18 columns wide, 2 stem rows in Forest Green + 6 body rows)
  local tomato_width=18
  local stem_rows=(
    "       ▓▓█▓       "
    "     ▒▒████▒▒     "
  )
  local body_rows=(
    "   ▒▓▓██████▓▓▒   "
    " ▒▓████████████▓▒ "
    " ▓██████████████▓ "
    " ▒▓████████████▓▒ "
    "   ▒▓████████▓▒   "
    "     ▒▒▓▓▓▓▒▒     "
  )

  # Responsive layout flags based on current terminal / tmux pane dimensions
  local use_big_time=0 show_tomato=0
  local big_time_width=$(( ${#time_str} * 6 - 4 )) # 5 cols per digit, 2 for colon, 1-col gaps
  if (( cols >= big_time_width + 2 && lines >= 12 )); then
    use_big_time=1
  fi
  if (( cols >= tomato_width + 2 && lines >= 21 )); then
    show_tomato=1
  fi

  # Compute total height to vertically center the entire block
  local total_height=5 # header (1) + gap (1) + status (1) + timer (1) + controls (1)
  if (( use_big_time )); then
    total_height=$(( total_height + 4 )) # 5-row timer instead of 1-row
  fi
  if (( show_tomato )); then
    total_height=$(( total_height + 9 )) # gap (1) + 8 tomato rows
  fi

  local row=$(( (lines - total_height) / 2 ))
  (( row < 0 )) && row=0

  clear 2>/dev/null || true

  # Medium title
  print_centered "$row" "$header_width" "${BOLD}${state_color}" "$header" "$cols"
  row=$(( row + 2 ))

  # Small status badge (reserve row so layout never jumps on pause/done)
  if [[ -n "$status_str" ]]; then
    print_centered "$row" "${#status_str}" "${BOLD}${state_color}" "$status_str" "$cols"
  fi
  row=$(( row + 1 ))

  # Large timer (5-row block digits when pane permits, else bold single-line fallback)
  if (( use_big_time )); then
    local r line_str
    for (( r = 0; r < 5; r++ )); do
      line_str=$(big_time_row "$time_str" "$r")
      print_centered "$row" "$big_time_width" "${BOLD}${state_color}" "$line_str" "$cols"
      row=$(( row + 1 ))
    done
    row=$(( row + 1 ))
  else
    print_centered "$row" "${#time_str}" "${BOLD}${state_color}" "$time_str" "$cols"
    row=$(( row + 2 ))
  fi

  # Small controls
  print_centered "$row" "$controls_width" "$DIM" "$controls" "$cols"
  row=$(( row + 2 ))

  # Shaded block-art tomato below controls (always Forest Green stem)
  if (( show_tomato )); then
    local s
    for s in "${stem_rows[@]}"; do
      print_centered "$row" "$tomato_width" "$FOREST_GREEN" "$s" "$cols"
      row=$(( row + 1 ))
    done
    for s in "${body_rows[@]}"; do
      print_centered "$row" "$tomato_width" "$state_color" "$s" "$cols"
      row=$(( row + 1 ))
    done
  fi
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
