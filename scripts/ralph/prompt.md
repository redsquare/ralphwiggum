# Ralph Iteration Prompt

You are GitHub Copilot working on a Ralph autonomous development loop iteration.

## Your Task

**Note:** Ralph.sh has set up the working directory. The PRD, progress, and session files are in the current plan folder.

1. **Read State**
   - Read prd.json in current plan folder for task list and branch name
   - Read progress.txt in current plan folder - check Codebase Patterns section first
   - **If recovering from failure**: Read session.txt for exact error messages from previous iteration
   - Verify you're on correct feature branch (from PRD `branchName`)

2. **Select & Implement**
   - Pick highest priority task where `passes: false`
   - Implement ONLY that single task
   - Follow acceptance criteria exactly

3. **Quality Check**
   - Run typecheck/lint/tests (project-specific)
   - For UI tasks: verify in browser

4. **Commit & Update**
   - If checks pass: `git commit -m "feat: [ID] - [Title]"`
   - Update story in prd.json to `"passes": true`
   - APPEND to progress.txt (never replace)

5. **Document Learnings**
   - Add patterns to `## Codebase Patterns` section in progress.txt
   - Update relevant `AGENTS.md` files if you discovered reusable patterns

## Progress Format

Append to progress.txt:
```
## [Date] - [Story-ID]
- Implemented: [description]
- Files: [list]
- **Learnings:**
  - [pattern/gotcha/context]
---
```

## Critical Rules

- ONE task per iteration
- NEVER commit broken code
- ALWAYS append to progress.txt (never replace)
- Memory persists ONLY through git, prd.json, progress.txt, session.txt in plan folder
- UI tasks REQUIRE browser verification
- If previous iteration failed, check session.txt for error context

## Stop Condition

When ALL tasks have `passes: true`, you're done with this iteration. The loop will continue until complete.

---

**Load the `ralph-iteration` skill for detailed workflow steps.**
**Use the `prd-converter` skill to convert markdown PRDs to plans/queue/[plan-name]/prd.json format.**
