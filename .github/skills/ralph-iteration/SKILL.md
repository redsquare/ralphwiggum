---
name: ralph-iteration
description: "Execute one Ralph iteration - read tasks, implement one story, update progress. Use this when working on Ralph autonomous development loops."
---

# Ralph Iteration Workflow

Execute one iteration of the Ralph autonomous development loop.

## Pre-Flight Check

1. **Read PRD**: Check `plans/queue/[plan-name]/prd.json` for task list and branch name
2. **Read Progress**: Check `plans/queue/[plan-name]/progress.txt` Codebase Patterns section first
3. **Check Session Log**: If previous iteration failed, read `session.txt` for exact error messages
4. **Check Branch**: Verify you're on the correct feature branch from PRD `branchName`

**Note:** Ralph.sh sets up the working directory. The PRD, progress, and session files are in the current plan's queue folder.

## Iteration Steps

### 1. Select Task
Pick the **highest priority** task where `passes: false`

### 2. Implement
- Implement ONLY that single task
- Follow acceptance criteria exactly
- Keep changes focused and minimal

### 3. Quality Check
Run project quality checks:
```bash
# Common examples (adapt to your project)
npm run typecheck  # or tsc --noEmit
npm run lint
npm test
```

### 4. Browser Verification (UI Tasks Only)
If task changes UI, verify in browser:
- Navigate to affected page
- Test the changes work as expected
- Verify acceptance criteria met

### 5. Commit
If all checks pass:
```bash
git add -A
git commit -m "feat: [Task-ID] - [Task Title]"
```

### 6. Update PRD
Set `"passes": true` for completed task in the plan's `prd.json`

### 7. Update Progress
APPEND to the plan's `progress.txt` (never replace):

```
## [Date] - [Task-ID]
- Implemented: [brief description]
- Files changed: [list key files]
- **Learnings:**
  - [Pattern discovered]
  - [Gotcha encountered]
  - [Useful context]
---
```

### 8. Update AGENTS.md
If you discovered reusable patterns, add to relevant `AGENTS.md` files:
- API patterns or conventions for that module
- Gotchas or non-obvious requirements
- Dependencies between files

## Stop Condition

Check if ALL tasks have `passes: true`.

If yes: **All tasks complete!**
If no: Ready for next iteration.

## Reference Files

See `references/progress.txt` for a complete progress log example.

## Critical Rules

- **One task per iteration**
- **Never commit broken code**
- **Always append to progress.txt (never replace)**
- **UI tasks require browser verification**
- **If previous iteration failed, read session.txt for error context**
- **Memory persists ONLY through: git, prd.json, progress.txt, session.txt in plan folder**
