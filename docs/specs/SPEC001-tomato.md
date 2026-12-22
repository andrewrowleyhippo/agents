---
id: SPEC001
title: Basic Terminal Tomato Timer
status: implemented # draft | approved | implemented
date: 2026-12-21
adr_refs: [ADR-001, ADR002, ADR003]
---

# SPEC001: Basic Terminal Tomato Timer

## 1. Goal
Build a lightweight, single-file terminal UI (TUI) Pomodoro countdown timer in Bash/Zsh that takes over the terminal screen, displays a centered `25:00` countdown with clean colors and emojis, and responds to single-keystroke controls.

## 2. Scope
**In Scope**
- Pure Bash/Zsh script (`bin/tomato.sh`), no external compiled dependencies.
- Full-screen centered TUI using ANSI escape codes (alternate screen buffer, hidden cursor).
- Countdown from `25:00` to `00:00` in `MM:SS` format.
- Single-keystroke controls (case-insensitive): `R` (restart), `P` (pause/resume), `Q` (quit).
- Graceful terminal restoration on exit (`Q`, `Ctrl+C`, `SIGTERM`).

**Out of Scope (for SPEC001)**
- Automatic short/long breaks (deferred to a future spec).
- Custom duration CLI flags, sound/system notifications, or session logging.

## 3. State Machine
- `running`: Actively counts down toward `00:00` once per second.
- `paused`: Holds the current remaining time steady and displays a paused indicator.
- `finished`: Reached `00:00`; stays on screen showing a completion message until the user presses `R` or `Q`.

**Transitions**
| Current State | Trigger | Next State | Action |
| :--- | :--- | :--- | :--- |
| *(startup)* | Script invoked | `running` | Set remaining time to 1500s (`25:00`), enter alt screen |
| `running` | `P` / `p` | `paused` | Freeze countdown display, show paused badge |
| `paused` | `P` / `p` | `running` | Resume countdown from frozen time |
| `running` / `paused` / `finished` | `R` / `r` | `running` | Reset remaining time to 1500s (`25:00`) |
| *any* | `Q` / `q` / `Ctrl+C` | *(exit)* | Restore cursor, exit alt screen, exit code `0` |
| `running` | Remaining reaches `0` | `finished` | Display `00:00` and completion banner |

## 4. Acceptance Criteria (Given / When / Then)
- **AC-01 (Initial State & Display):** Given the user runs `./bin/tomato.sh`, when it launches, then it enters the alternate screen buffer, hides the cursor, centers a colored UI with a tomato emoji (`🍅`), and begins counting down from `25:00`.
- **AC-02 (Time Formatting):** Given the timer is running, when the display updates, then the remaining time is always zero-padded `MM:SS` (e.g., `09:05`, never `9:5`).
- **AC-03 (No Terminal Drift):** Given the timer runs over time, when seconds elapse, then the remaining time is computed from wall-clock epoch seconds (`date +%s` or `$EPOCHSECONDS`) rather than assuming `sleep 1` takes exactly 1.000s.
- **AC-04 (Pause / Resume):** Given the timer is `running` at `MM:SS`, when the user presses `P` (or `p`), then the countdown stops advancing; when pressed again, it resumes from that exact second.
- **AC-05 (Restart):** Given the timer is `running`, `paused`, or `finished`, when the user presses `R` (or `r`), then it resets immediately to `25:00` in the `running` state.
- **AC-06 (Clean Exit):** Given the timer is in any state, when the user presses `Q` (or `q`) or sends `SIGINT`/`SIGTERM`, then the script exits with code `0`, restores the visible cursor, and returns to the normal terminal screen without leaving garbage characters behind.
- **AC-07 (Resize Handling):** Given the terminal window is resized while running (`WINCH`), when the next frame renders, then the UI re-centers based on current `tput cols` / `tput lines`.

## 5. Non-Functional Requirements
- **Zero heavy dependencies:** Must run using standard POSIX/Bash utilities (`tput`, `printf`, `read`, `trap`).
- **Clean shell hygiene:** Must pass `shellcheck` with zero warnings or errors.
- **Responsive keys:** Key input uses non-blocking `read -t` so pressing `P`, `R`, or `Q` feels instant rather than lagging by a full second.

## 6. Verification Plan
- `shellcheck src/tomato.sh` exits `0`.
- Script syntax check (`bash -n bin/tomato.sh`) exits `0`.
- Automated smoke test (e.g., via `bats` or a test script) verifies formatting, clean `trap` restoration, and state logic using an optional internal/env override for duration during testing (e.g., `TOMATO_TEST_SECONDS=2`).
