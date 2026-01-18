---
name: prd-converter
description: "Convert PRDs to prd.json format for the Ralph autonomous agent system. Use when you have an existing PRD and need to convert it to Ralph's JSON format. Triggers on: convert this prd, turn this into ralph format, create prd.json from this, convert prd to json."
---

# PRD to JSON Converter

Converts existing PRDs to the prd.json format that Ralph uses for autonomous execution.

---

## The Job

Take a PRD (markdown file or text) and convert it to `plans/queue/[plan-name]/prd.json`.

Each plan gets its own folder in `plans/queue/` containing:
- `prd.json` - The task list
- `progress.txt` - Created by ralph.sh when work starts (learnings and patterns)
- `session.txt` - Created by ralph.sh (full execution log with errors)

**See `references/prd.json.example` for complete format specification.**

---

## Critical Rules

**See `references/prd.json.example` for complete format specification.**

---

## Critical Rules

### Task Size
**Each task must be completable in ONE Ralph iteration (one context window).**

Right-sized: Add a database column and migration  
Too big: Build the entire dashboard (split into: schema, queries, UI components, filters)

**Rule of thumb:** If you cannot describe the change in 2-3 sentences, it is too big.

### Task Ordering
Tasks execute in priority order. Earlier tasks must not depend on later ones.

**Correct:** Schema → Backend → UI → Dashboard  
**Wrong:** UI first (depends on schema that doesn't exist yet)

### Acceptance Criteria
Each criterion must be verifiable, not vague.

**Good:** "Add `status` column to tasks table with default 'pending'"  
**Bad:** "Works correctly"

Always include:
- "Typecheck passes" for every task
- "Tests pass" for tasks with testable logic
- "Verify in browser using dev-browser skill" for UI tasks

---

## Conversion Process

1. Extract feature name → create `plans/queue/[plan-name]/`
2. For each PRD task → create JSON task entry
3. **IDs**: Sequential (T-001, T-002, etc.)
4. **Priority**: Order by dependencies (schema first, then backend, then UI)
5. **branchName**: `ralph/[feature-name-kebab-case]`
6. All tasks start with `passes: false` and empty `notes`

---

## Splitting Guidelines

If a PRD task is too large, split it:

**Too big:** "Add user notification system"

**Split into:**
- T-001: Add notifications table to database
- T-002: Create notification service
- T-003: Add notification bell icon
- T-004: Create notification dropdown
- T-005: Add mark-as-read functionality

---

## Creating Plan Folders

1. Derive plan name from PRD (kebab-case, e.g., "user-auth", "task-status")
2. Create folder: `plans/queue/[plan-name]/`
3. Write `plans/queue/[plan-name]/prd.json`
4. Do NOT create progress.txt (ralph.sh creates it when work starts)

**Note:** When ralph completes all tasks, it moves the entire plan folder from `plans/queue/` to `plans/completed/`.

---

## Checklist Before Saving

Before writing plans/queue/[plan-name]/prd.json, verify:

- [ ] Plan folder created: `plans/queue/[plan-name]/`
- [ ] Each task is completable in one iteration (small enough)
- [ ] Tasks are ordered by dependency (schema → backend → UI)
- [ ] Every task has "Typecheck passes" as criterion
- [ ] UI tasks have "Verify in browser using dev-browser skill" as criterion
- [ ] Acceptance criteria are verifiable (not vague)
- [ ] No task depends on a later task
