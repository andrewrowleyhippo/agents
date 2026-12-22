---
id: SPEC004
title: CICD 
status: draft # draft | approved | implemented
date: 2026-12-22
adr_refs: ADR002
---

# SPEC004: CI/CD

## 1. Goal
To have a more efficient CI/CD workflow, where more automation facilitates more effective deployment.

## 2. Scope
**In Scope**
- We need to update and potentially replace our two workflows: `dev.yaml` and `main.yml`.
- These should be instead follow CI/CD principles, and trigger workflows:
    - ...that do "CI", on pull-request that would target both `dev` and `main`.
    - ...that do "CD", on push to `dev` or `main`.

**Out of Scope (for SPEC004)**
- Any changes outside of the `.github` directory.

## 3. ADR
This specification is formally outside of any ADR. However, ADR002 covered branching strategies, and therefore this feature is based off of ideas recorded there. 


## 4. Acceptance Criteria
- **AC-01 (YAML Declarations):** The two YAMLs currently in `.github/workflows` are replaced with `ci.yml` and `cd.yml`.
- **AC-02 (CI):** `ci.yaml` is triggered on a pull-request, it tests and checks syntax for `tomato.sh`, verifies executabilty (`zsh -n`).
- **AC-03 (CD):** `cd.yaml` is triggered when commits are pushed to `main`. This workflow should make a release of the application.

## 5. Non-Functional Requirements
- **Legiblity:** Simplicity is the goal here. Workflows should have sensible names for steps, and not overengineer solutions.

