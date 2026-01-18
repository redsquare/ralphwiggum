# Ralph Autonomous Development Loop

This project uses the **Ralph pattern** for autonomous development - an iterative loop where GitHub Copilot implements user stories one at a time with fresh context each iteration.

## Memory & State

Each Copilot session has clean context. Memory persists through:
- **Git history** - committed code from previous iterations
- **`plans/queue/[plan]/prd.json`** - task list with completion status
- **`plans/queue/[plan]/progress.txt`** - learnings and patterns discovered
- **`plans/queue/[plan]/session.txt`** - full execution log with errors (for debugging)
- **`AGENTS.md` files** - reusable patterns for code areas

## Workflow

Use the `ralph-iteration` skill for detailed steps. In brief:
1. Ralph.sh ensures clean git state and creates feature branch
2. Ralph.sh reads plan from `plans/queue/[plan-name]/`
3. Implement highest priority incomplete task
4. Run quality checks (typecheck/test)
5. Commit if passing
6. Update prd.json and progress.txt in plan folder
7. When complete, ralph.sh moves plan to `plans/completed/`

## Quality Standards

- Every commit must pass typecheck and tests
- UI tasks require browser verification
- Work on ONE task per iteration
- Always append to progress.txt in plan folder (never replace)
- Ralph.sh enforces clean git state before starting

## Skills Available

- **prd-generator** - Generate Product Requirements Documents
- **prd-converter** - Convert PRDs to prd.json format
- **ralph-iteration** - Execute one development iteration

## Workflow with Plan Agent

1. User describes feature
2. Use **Plan agent** (if needed) to analyze and break down requirements
3. Use **prd-generator** skill to create structured PRD with clarifying questions
4. Use **prd-converter** skill to create `plans/queue/[plan-name]/prd.json`
5. Run `./scripts/ralph/ralph.sh [plan-name]` for autonomous implementation

For autonomous loop execution, use `./scripts/ralph/ralph.sh [plan-name]`
