# Project Instructions

## Communication
- Keep responses concise and direct.
- When the `caveman` skill is active, drop filler, greetings, and articles.

## General Principles
- Before finishing any change, run the project's tests and linter.
- Use the `code-review` skill when asked to review diffs or pull requests.

## Non-Negotiable Workflow
1. **No code without a spec:** Never create or edit files in `src/` unless a matching spec exists in `docs/specs/` and an Implementation Plan artifact has been approved.
2. **Respect ADRs:** Before changing state management, audio notifications, or timer persistence, read `docs/decisions/INDEX.md` and follow all `accepted` ADRs.
3. **Git discipline:** Never commit directly to `main` or `dev`. Work on `feat/<spec-id>-<slug>` branched from `dev`.
4. **Verification gate:** Before finishing any task, run the full test suite and linter and verify zero failures.


