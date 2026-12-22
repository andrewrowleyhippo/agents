---
id: SPEC003
title: Styling Improvements 
status: implemented # draft | approved | implemented
date: 2026-12-21
adr_refs: ADR004
---

# SPEC003 Styling Improvements

## 1. Goal
To reformat our application to look and feel easier to read, and cool-looking. Adopt the goals of ADR004 as below:
```
We will replace the styling to match the following principles, and basic design philosophy: ...
```

Crucially, this involves drawing a tomato.

## 2. Scope
**In Scope**
- Drawing the tomato, and improving how we render the TUI. 
- We should try to implement the example as text, with ASCII art for our tomato drawing.
- This should still fit our requirements to have the window be fully resizeable.
- As before, the text should be green when the timer is complete. Also the tomato should be drawn in GREEN. When paused, it should be drawn in YELLOW. The drawing should have a little stem, that is always rendered in Forest Green (`\033[38;5;22m`).
- Text should appear in three sizes (per ADR004):
    - Title should be medium.
    - Time should be large.
    - All else small.

**Out of Scope (for SPEC003)**
- No feature logic should change. All buttons and functionality should remain equivalent, only the look should be improved.

## 3. Verification Plan
- The functionality of the application must remain the same. 
- `shellcheck bin/tomato.sh` exits `0`.
- Script syntax check (`bash -n bin/tomato.sh`) exits `0`.
- Automated smoke test (e.g., via `bats` or a test script) verifies formatting, clean `trap` restoration, and state logic using an optional internal/env override for duration during testing (e.g., `TOMATO_TEST_SECONDS=2`).
- `tomato 1` sucessfully runs without any error.
- A user must approve that the look and feel is up-to-scratch. This is out UAT step.
