---
id: SPEC002
title: Installation script 
status: implemented # draft | approved | implemented
date: 2026-12-21
adr_refs: None
---

# SPEC002: Installation script

## 1. Goal
In this spec, we add a simple `install.sh` in the root of this repo that will allow `bin/tomato.sh` to be called simply with the command `tomato`.

## 2. Scope
**In Scope**
- The creation of a script, called `install.sh` that will resolve the absolute path regardless of where the installation script is.
- The script will follow typical patterns, and symlink the tomato-timer application to the user's local `PATH`.

**Out of Scope (for SPEC002)**
- Anything to do with `brew` or any other package manager for that matter.
- Modifying any other scripts, or elements within the repo.

## 3. Acceptance Criteria (Given / When / Then)
- **AC-01 (Script Creation):** A shell script, executable by either bash or zsh is present within the root of this repo (called "agents")
- **AC-02 (Installation):** The user's local PATH contains `bin/tomato.sh` mapped to `tomato` such that from any terminal in any working directory, `tomato` will run the application. 

## 4. Verification Plan
- `tomato` is present on the PATH, and successfully calls the application.

