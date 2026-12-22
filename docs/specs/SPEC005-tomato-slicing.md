---
id: SPEC005
title: Tomato Slicing 
status: draft # draft | approved | implemented
date: 2026-12-22
adr_refs: ADR003
---

# SPEC005: Tomato Slicing

## 1. Goal
Some ASCII art has been generated to change the drawing on screen to a sliced tomato, the proportion of which is sliced is proportional to the remaining time on the clock.

## 2. Scope
**In Scope**
- Tracking the 'max time' being equivalent to 100% of the tomato.
- Dividing the 'max time' into 100, 66, 33 and 0 percent slices and rendering that with the tomato art.
- Refactoring `tomato.sh` to implment this feature.
- Increasing the quality of ASCII art to be 'higher detail level' drawings.

**Out of Scope (for SPEC005)**
- Deviating from normal shell scripting, and stepping away from the simple and sleek design principles laid out in ADR003.

## 3. Shader investigation
- There is potential to look into styling the time with a shader; perhaps each tick the colouration of the numbers could vary across the display, as if it were magma.

## 4. Acceptance Criteria (Given / When / Then)
- **AC-01 Tomato Slicing):** Given the time remaining is 100%, 66%, 33% or 0% of the original time (or maximum time in this session, since restart) a relative tomato image, from `bin/art.sh[WHOLE_TOMATO, WEDGE_TOMATO, DOUBLEWEDGE_TOMATO, HALF_TOMATO]` is rendered.
- **AC-02 Improved Resolution):** The current dimensions of the tomato ASCII art are too small; the images in `bin/art.sh` should be drawn at a higher quality. If the window is resized such that the render would not fit, then the tomato drawing should not appear and the remaining display should still be rendered as expected.

## 5 Non-Functional Requirements
- The user requests the functionality of the timer remains unchanged in this modification.
- If the time may be rendered with a shader, then an experimental design should be provider for manual review.

