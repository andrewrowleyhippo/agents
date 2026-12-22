
# AI Agents


## Day 1 Notes

### Firstly...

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


### More technical ideas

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


### AGY commands and tech.

`/plan` - make model scan repo, and make a plan before touching anything
`/btw` - useful for a read-only side question
`/models` - pick from available models, and limit their strength
`/context` - view among other things, tokens in context
`/usage` - view spend
`/skills` - manage context


### Practices - how to develop agentically

[Useful blog](https://daz.is/blog/how-i-work-with-ai-coding-agents/)
General ideas:
- LLMs are stateless.
- Better models do not fix bad context.
- Models build what is asked for, not what is needed.

Roughly, we aim to ideate, research and design. Meanwhile, we iterate upon the following:

1. Requirements
2. Validate
3. Plan
4. Evaluate
5. Implement
6. Verify (feeds back into Requirements or Plan)

This is our workflow. Not all are necessary per task - perhaps a bugfix may collapse many steps into one session. However, for a substantial feature, we step should be a distinct converstaon with its own context window. Assemble the worflow to fit the work, not the reverse.


### Ideation, Research, Design

- The goal for this step should be to map out the problem space:
    - Relevant files
    - Fucntions
    - Constraints
    - Decisions
    - NOT TO WRITE CODE!!
- Sub-agents should be used to do work in isolated windows:
    - Then when they report back compressed code summaries, the global context is cleaner.


### Plan

- Make an execution blueprint.
- Steps within the plan should be numbered, sequential and unambiguous.
- Ideally, the plan should be so specific that implementational becomes mechanical.
- Remember, the earlier human judgement is applied, the better.


### Implement

- This should be the simplest phase.
- Feed the plan and only specific files that are needed.
- In larger tasks, break into smaller steps with their own context.
- A so-called 'Ralph loop' is where git is used as a psuedo-memory layer in our loop (step, execute, commit, new context, step...)


### Review points

- Many workflows put a review at the end. However we could also:
    - Validate if the problem we are solving makes sense. Validate if requirements are feasible. Validate if they are complete.
    - Evaluate if our appraoch is sound. Evaluate if the plan is badly chunked up. Or if each chunk specifies what context is required.
    - Verify if the output matches the plan and the requirements.
        - Firstly, compelte static analysis (e.g linter, automated tests, security tests - these should never go to an LLM to inspect)
        - Secondly, verify architecture - perhaps dependencies, or how the new codew interfaces with the current system.
        - AI-specific failures are checked last. This may include naming drift, or lack of coherence globally.


### The human-review is a bottleneck

More and more we are told that code reviewing may be skipped. However, where does that leave ideas of ownership, and auditability? The appeal is obvious - move fast and break things. Hwoever AI code goes wrong in different ways to human code. Issues encompass lack of global coherence, missing security controls, naming drift - these accumulate. Not to mention the increased challenge in maintaining a codebase with massive churn.

Also, some ISO controls require peer review. Reviewing is not only about bugs and coding, but creating an audit and ownership trail. 

So the answer is not to skip reviewing, but to scale and make it sustainable. Hence where spec-driven devlopment appears a useful appraoch.

Cognitive debt refers to 'the gap between code that is shipped, and codee that is understood'. With AI tools, to avoid this we must build delibarately, and ensure human decisions dictate the product, not the other way around.


### Thoughts after day 1

Time is now 15:57 on 21-12-2026. First thoughts are being impressed by the ways-of-working. Things are a lot different to what I remember, and in spite of my first impressions it has actually been quite a fun exercise. 

It's also been an excellent refresher into a few of my dev. practices: 
- ADRs 
    - These have been a great way of documenting ideas and requirements.
    - I can imagine at scale how important these can be.
- Specs
    - I think there is work to be done improving this aspect.
    - We need to provide the model as much useful context as possible.
    - This requires knowledge of the subject domain, and is perhaps where humans still require input.
- Neovim
    - I've enjoyed using nvim. Practice makes perfect and navigation is becoming more natural.
- Lazygit
    - This has been a revelation for me.
    - Managing branches and understanding the tree is significantly easier.
    - I'll be using this in future.

I have been using Antigravity as infrequently as possible. For chatting with an AI, I've been using the web-application of Gemini. However, I've already burned about 50% of my credits so far - in future I'll definitely need more.



## Day 2 Notes


### CI/CD revision


#### CI

Idea:
- Frequently commit code to shared repo.
- Detects code issues sooner.
- More but less complex PRs to merge.
- Ideally, includes automated tests to reduce errors. e.g linters, security checks, functional tests etc.
- Building and testing codee requires a server; CI could therefore be ran locally before pushing to a remote repo, or a CI server that checks new code commits in the remote repo.

Implementation:
- Perhaps configure a CI workflow to run when a GH event occurs, e.g new code is pushed, or on a set schedule, or some external event.
- GH runs your CI tests and provides the result to each test. When all CI test pass, changes that were pushed are ready to be reviewed.


#### CD

Idea:
- The practice of using automationn to publish and deploy software updates.
- Typically, code is automatically built and tested prior to deployment.

Implementation:
- Like CI, CD events are event-driven. 
- One may set environments that require approval for a job to proceed, restrict which branches can trigger a workflow, or limit access to secrets. 
- Limits on concurrency may be applied to 1 in progress deployment.


#### GHAs

Workflows:
- Workflows are the automated processes that run one or more jobs.
- Workflows are declared as YAML in `.github/workflows`, and typically include:
    - Building and testing PRs.
    - Deploying an automatically when a release is cut.
    - Adding a label whenever a new issue is opened.
- They must contain three basic components:
    1. One or more events to trigger the workflow.
    2. One of more jobs to be executeed on a runner, that will run a series of steps.
    3. Each step can run a script or an action.
- Triggers might be:
    a. Events that happen in the repo, or outside of the repo.
    b. Scheduled times.
    c. Manual.
- When an event happens, GH searches the workflows directory for worklows with the commit SHA. If the `on:` values match the event, they are triggered.

Example CI Workflow:

```
name: Node.js CI

on:
  push:
    branches: [ "main" ]

  pull_request:
    branches: [ "main" ]

jobs:
  build-and-test:
    # Use the latest Ubuntu runner provided by GitHub
    runs-on: ubuntu-latest

    steps:
      # Step 1: Check out the repository code into the runner
      - name: Checkout code
        uses: actions/checkout@v4

      # Step 2: Install and configure Node.js
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          # Node.js version to use
          node-version: '20'
          # Cache npm dependencies to speed up future runs
          cache: 'npm'

      # Step 3: Install dependencies using clean install
      # npm ci is faster and more reliable for CI than npm install
      - name: Install dependencies
        run: npm ci

      # Step 4: Run linting and code quality checks
      # This usually runs ESLint, Prettier checks, etc.
      - name: Run lint
        run: npm run lint

       # Step 5: Build the application to ensure it compiles correctly
      - name: Build application
        run: npm run build

      # Step 6: Run the test suite
      - name: Run tests
        run: npm test
```

Example CD Workflow:
```
name: Build and Push Docker Image

on:
  workflow_run: 
    workflows: ["Release"]
    types: [completed]

env:
  IMAGE_NAME: myapp

jobs:
  build:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write

    steps:
      - uses: actions/checkout@v4

      # Login to GitHub Container Registry
      - name: Login to GHCR
        uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      # Build and tag image with commit SHA
      - name: Build and push
        uses: docker/build-push-action@v6
        with:
          push: true
          tags: |
            ghcr.io/${{ github.repository_owner }}/myapp:${{ github.sha }}
            ghcr.io/${{ github.repository_owner }}/myapp:latest
```




