
2026-12-21 08:29
---

# AI Agents

## Initial Notes

Antigravity (AGY) is a harness. Likewise is OpenAI Codex. 

Harnesses:
- A software wrapper around a lang. model
- agent = model + harness
- Model predicts text; a harness provides the loop, file manipulation, terminal, permissions etc.
- Meta-Harnesses e.g Nori allow one to route tasks between other harnesses

Why use?:
- Single prompt cannot provide all the context
    - e.g auth codes, commands for CI/CD, success criteria
    - "context engineering" is the manipulation of this context
    - less but more concise context is optimal
- Harness improves safety
- Can provide environment, e.g runtime and secrets
- Keep track of state
    - Especially important in multi-stage and long-running tasks
- Provides feedback
    - Can connect to test results, linters, build results etc.
- In summary, the harness helps to create a "feedback loop"

Harnesses can be different between tyeps of AI agent:
- Coding: repo access, terminal, code exploration, project instructions, tests, linters
- Research: web search, citation tools, research specific workflows
- Production harness tend to have much stronger controls; it needs to account for issues

To consider:
- Context
- Safety
- Guardrails
- Failures should be visible
- Evaluate the agent, not just the model


## More technical ideas

We seek to prevent unwanted results, and also anticipate them:
- Guides - feedforward - anticipate agent behaviour and steer it before action.
- Sensors - feedback - observe results, and help agent self-correct.

| | Direction | Computational / Inferential | Example implementations |
| :--- | :--- | :--- | :--- |
| Coding conventions | feedforward | Inferential | AGENTS.md, Skills |
| Instructions how to bootstrap a new project | feedforward | Both | Skill with instructions and a bootstrap script |
| Code mods | feedforward | Computational | A tool with access to OpenRewrite recipes |
| Structural tests | feedback | Computational | A pre-commit (or coding agent) hook running ArchUnit tests that check for violations of module boundaries |
| Instructions how to review | feedback | Inferential | Skills |


## AGY commands and tech.

`/plan` - make model scan repo, and make a plan before touching anything
`/btw` - useful for a read-only side question
`/models` - pick from available models, and limit their strength
`/context` - view among other things, tokens in context
`/usage` - view spend
`/skills` - manage context






