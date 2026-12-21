---
name: code-review
description: Review uncommitted diffs or pull requests for bugs, edge cases, and boundary violations.
---

# Code Review

1. Inspect only the changed lines (`git diff`) plus directly affected callers.
2. Check for:
   - Logic bugs, unhandled nulls, and off-by-one errors.
   - Missing or broken tests.
   - Violations of module boundaries or project conventions in `AGENTS.md`.
3. Skip minor style nitpicks handled by formatters/linters.
4. Report findings as: `[severity] file:line — issue and concrete fix`.
