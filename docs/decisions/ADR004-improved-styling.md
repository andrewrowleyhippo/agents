
---
status: accepted # proposed | accepted | superseded
date: 2026-12-21
scope: global
supersedes: ADR003
---

# ADR004: Improved Styling 

## Context
The timer works fine, and the basic features are there. However, the look and feel is very plain, and we'd rather the whole thing look more modern.

## Decision
We will replace the styling to match the following principles, and basic design philosophy:
- Design should model this simple sketch:
![Example description](../../example.png)
- The drawing of a tomato should be rendered with a these special characters, below the timer and in red colours:  ▒▓██. Once complete, the tomato should be green; if paused then Yellow. It should look like a real drawing of a tomato - thus the stem should always be Forest Green (`\033[38;5;22m`).
- We'll use the native terminal font, as it's clean and monospaced.
- Text size should model the sketch, with medium font for the title, large font for the time, and small font for the user options. 
- We want the drawing to accept the window being resized, for example moved into a new `tmux` pane.

Do not modify any feature logic - only the styling should change.

## Rejected Alternatives
* **Embedding PNGs** Rejected because we'd like a text-based application only. 

## Consequences
* **Easier:** The look and feel of the application will be better and more legible.
* **Harder:** This may result in increased rework at a later point.
* **Enforcement:** A user will sign this off in order to verify the output is suitable.

