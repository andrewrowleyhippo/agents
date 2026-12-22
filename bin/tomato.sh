#!/usr/bin/env bash
set -euo pipefail

# Source the artwork (resolve symlinks so `tomato` works via install.sh symlink)
SOURCE="${BASH_SOURCE[0]:-$0}"
while [[ -L "$SOURCE" ]]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
SCRIPT_DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
# shellcheck source=bin/art.sh
source "$SCRIPT_DIR/art.sh"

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

# Layout state cached by render_full for flicker-free timer-only updates
LAST_COLS=0
TIMER_ROW=0
USE_BIG_TIME=0
BIG_TIME_WIDTH=0
LAST_STATE_COLOR="$RED"
SHOW_TOMATO=0
TOMATO_ROW=0
LAST_TOMATO_STAGE=-1

# Map remaining time to slice stage:
#   0 = WHOLE_TOMATO       (only at 100% / max time)
#   1 = WEDGE_TOMATO       (between 100%-1s and 66%)
#   2 = DOUBLEWEDGE_TOMATO (between 66% and 1s)
#   3 = HALF_TOMATO        (only at 0)
tomato_stage() {
  if (( REMAINING >= TOTAL_SECONDS )); then
    echo 0
  elif (( REMAINING <= 0 )); then
    echo 3
  else
    local pct=$(( REMAINING * 100 / TOTAL_SECONDS ))
    if (( pct >= 66 )); then
      echo 1
    else
      echo 2
    fi
  fi
}

# Render only the tomato art rows at the cached TOMATO_ROW
render_tomato() {
  local row="$TOMATO_ROW"
  local s
  for s in "${STEM_ROWS[@]}"; do
    print_centered "$row" "$TOMATO_WIDTH" "$FOREST_GREEN" "$s" "$LAST_COLS"
    row=$(( row + 1 ))
  done

  local stage="$LAST_TOMATO_STAGE"
  case "$stage" in
    0)
      for s in "${WHOLE_TOMATO[@]}"; do
        print_centered "$row" "$TOMATO_WIDTH" "$LAST_STATE_COLOR" "$s" "$LAST_COLS"
        row=$(( row + 1 ))
      done
      ;;
    1)
      for s in "${WEDGE_TOMATO[@]}"; do
        print_centered "$row" "$TOMATO_WIDTH" "$LAST_STATE_COLOR" "$s" "$LAST_COLS"
        row=$(( row + 1 ))
      done
      ;;
    2)
      for s in "${DOUBLEWEDGE_TOMATO[@]}"; do
        print_centered "$row" "$TOMATO_WIDTH" "$LAST_STATE_COLOR" "$s" "$LAST_COLS"
        row=$(( row + 1 ))
      done
      ;;
    *)
      for s in "${HALF_TOMATO[@]}"; do
        print_centered "$row" "$TOMATO_WIDTH" "$LAST_STATE_COLOR" "$s" "$LAST_COLS"
        row=$(( row + 1 ))
      done
      ;;
  esac
}

# Helper: print centered text at 0-indexed row using ANSI cursor positioning (no tput subprocess)
print_centered() {
  local row="$1" display_width="$2" style="$3" text="$4" cols="$5"
  local col=$(( (cols - display_width) / 2 ))
  (( col < 0 )) && col=0
  printf "\033[%d;%dH%b%s%b" "$(( row + 1 ))" "$(( col + 1 ))" "$style" "$text" "$RESET"
}

# Helper: update only the timer rows in place (no clear, no static element redraw)
render_timer() {
  local mins=$(( REMAINING / 60 ))
  local secs=$(( REMAINING % 60 ))
  local time_str
  time_str=$(printf "%02d:%02d" "$mins" "$secs")

  local row="$TIMER_ROW"
  if (( USE_BIG_TIME )); then
    local r line_str
    for (( r = 0; r < 5; r++ )); do
      line_str=$(big_time_row "$time_str" "$r")
      print_centered "$row" "$BIG_TIME_WIDTH" "${BOLD}${LAST_STATE_COLOR}" "$line_str" "$LAST_COLS"
      row=$(( row + 1 ))
    done
  else
    print_centered "$row" "${#time_str}" "${BOLD}${LAST_STATE_COLOR}" "$time_str" "$LAST_COLS"
  fi

  if (( SHOW_TOMATO )); then
    local new_stage
    new_stage=$(tomato_stage)
    if (( new_stage != LAST_TOMATO_STAGE )); then
      LAST_TOMATO_STAGE="$new_stage"
      render_tomato
    fi
  fi
}

# Helper: draw thin box border around full terminal/pane perimeter in current state color
draw_border() {
  local cols="$1" lines="$2" color="$3"
  (( cols < 2 || lines < 2 )) && return

  local inner=$(( cols - 2 ))
  local hbar=""
  local i
  for (( i = 0; i < inner; i++ )); do
    hbar+="─"
  done

  printf "\033[1;1H%b┌%s┐%b" "$color" "$hbar" "$RESET"
  local r
  for (( r = 2; r < lines; r++ )); do
    printf "\033[%d;1H%b│%b\033[%d;%dH%b│%b" "$r" "$color" "$RESET" "$r" "$cols" "$color" "$RESET"
  done
  printf "\033[%d;1H%b└%s┘%b" "$lines" "$color" "$hbar" "$RESET"
}

# Render centered timer, controls, and block-art tomato (responsive for tmux panes)
render_full() {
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

  # Responsive layout flags based on current terminal / tmux pane dimensions
  local use_big_time=0 show_tomato=0
  local big_time_width=$(( ${#time_str} * 6 - 4 )) # 5 cols per digit, 2 for colon, 1-col gaps
  if (( cols >= big_time_width + 2 && lines >= 12 )); then
    use_big_time=1
  fi

  # Compute base height (header, gap, status, timer, gap, controls)
  local total_height=5 # header (1) + gap (1) + status (1) + timer (1) + controls (1)
  if (( use_big_time )); then
    total_height=$(( total_height + 4 )) # 5-row timer instead of 1-row
  fi

  local tomato_height=$(( ${#STEM_ROWS[@]} + ${#WHOLE_TOMATO[@]} ))
  if (( cols >= TOMATO_WIDTH + 2 && lines >= total_height + 1 + tomato_height + 2 )); then
    show_tomato=1
    total_height=$(( total_height + 1 + tomato_height )) # gap (1) + tomato rows
  fi

  local row=$(( (lines - total_height) / 2 ))
  (( row < 0 )) && row=0

  clear 2>/dev/null || true

  draw_border "$cols" "$lines" "$state_color"

  # Medium title
  print_centered "$row" "$header_width" "${BOLD}${state_color}" "$header" "$cols"
  row=$(( row + 2 ))

  # Small status badge (reserve row so layout never jumps on pause/done)
  if [[ -n "$status_str" ]]; then
    print_centered "$row" "${#status_str}" "${BOLD}${state_color}" "$status_str" "$cols"
  fi
  row=$(( row + 1 ))

  # Cache timer layout for incremental tick updates
  LAST_COLS="$cols"
  TIMER_ROW="$row"
  USE_BIG_TIME="$use_big_time"
  BIG_TIME_WIDTH="$big_time_width"
  LAST_STATE_COLOR="$state_color"

  # Large timer (5-row block digits when pane permits, else bold single-line fallback)
  render_timer
  if (( use_big_time )); then
    row=$(( row + 6 ))
  else
    row=$(( row + 2 ))
  fi

  # Small controls
  print_centered "$row" "$controls_width" "$DIM" "$controls" "$cols"
  row=$(( row + 2 ))

  # Shaded block-art tomato below controls (always Forest Green stem)
  SHOW_TOMATO="$show_tomato"
  TOMATO_ROW="$row"
  if (( show_tomato )); then
    LAST_TOMATO_STAGE=$(tomato_stage)
    render_tomato
  else
    LAST_TOMATO_STAGE=-1
  fi
}

trap render_full WINCH

render_full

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
          render_full
        fi
        ;;
      r|R)
        REMAINING=$TOTAL_SECONDS
        TARGET_END=$(( $(date +%s) + TOTAL_SECONDS ))
        PAUSED=0
        DONE=0
        render_full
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
      render_full
    elif (( new_remaining != REMAINING )); then
      REMAINING=$new_remaining
      render_timer
    fi
  fi
done
