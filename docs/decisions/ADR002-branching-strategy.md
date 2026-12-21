
---
status: accepted # proposed | accepted | superseded
date: 2026-12-21
scope: global
supersedes: null
---

# ADR002: Branching Strategy

## Context
We need a production and a development branch to ensure long-term maintenance and consistency of our project.

## Decision
We will maintain a `main` and a `dev` branch. When developing a new feature, these should be branched off of `dev`. Features are merged into main by a PR from `dev`. Features will follow the naming convention of `feat/XYZ-feature`, where `XYZ` refers to the feature number. 
    
Do not deviate from this protocol. Do not push features directly to main - only a PR from `dev` is allowed.

## Consequences
* **Easier:** Better stabilty of code.
* **Harder:** Quick fixes, and slower release.
* **Enforcement:** GHAs, and automatic linting.

