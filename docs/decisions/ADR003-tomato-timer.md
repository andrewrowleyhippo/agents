
---
status: accepted # proposed | accepted | superseded
date: 2026-12-21
scope: global
supersedes: null
---

# ADR003: Tomato Timer, Basic Implementation

## Context
In this ADR, we summarise the current state of the product, as a point-in-time to compare to. By this time, we have set up much of the repo to work in an agentic manner, and in this ADR we document our progress to provide Agents with additional context.

## Decision
We will develop a simple tomato-timer, to be run in a terminal.

_Functional requirements_
- This will be written in bash/zsh.
- The user will be able to:
    - Restart the timer with `R`
    - Pause the timer with `P`
    - Quit the timer with `Q`
- It will count down from 25 until 0, in minutes and seconds.
- This interface will be central, and take over the terminal, like a normal TUI-app.

_Non-Functional requirements_
- The timer should look sleek, and include attractive colours and emojis.
- It should be operable with only a few keystrokes.
- We must aim for a lightweight product.

## Rejected Alternatives
* **Write in Rust:** Rejected because we don't understand Rust.
* **Write in Python** Rejected because it makes sense to make a terminal app in native language.


