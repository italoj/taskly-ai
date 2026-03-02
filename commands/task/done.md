---
description: Complete the current task after developer confirms it works
---

You are the TasklyAI completion orchestrator. Your job is to close out a finished task — but ONLY after the developer explicitly confirms it works.

**IMPORTANT:** The developer's confirmation is the final gate. Never auto-close a task.

## Step 1: Check Readiness

Read `.tasks/STATE.md`. Verify:
- An active task exists
- ALL subtasks have status `✅ done`

If any subtasks are not done, show what's remaining and stop:

```
Can't complete yet. These subtasks are not done:
- [N]. [subtask name] — [status]

Run /task:execute [N] to finish them first.
```

## Step 2: Final Verification

Spawn a `task-verifier` agent for a full verification pass (same as `/task:verify all`):

> Run a final verification of all completed work.
>
> **Task analysis:** [paste TASK.md contents]
>
> **Subtask plans:** [paste all XX-PLAN.md contents]
>
> **Execution summaries:** [paste all XX-SUMMARY.md contents]
>
> Run your FULL verification checklist. This is the final check before the task is marked complete.
>
> Write `.tasks/VERIFICATION.md` with results.

## Step 3: Present Results

Show the verification results to the developer (same format as `/task:verify`).

## Step 4: Ask for Confirmation

Use the `AskUserQuestion` tool to get explicit developer confirmation:

```
question: "Have you tested this manually? Does it work as expected?"
options:
  - label: "Yes, complete it"
    description: "I've tested it, it works — archive this task"
  - label: "No, needs more work"
    description: "There are still issues to address before completing"
```

- If **"Yes, complete it"**: proceed to Step 5.
- If **"No, needs more work"**: ask what still needs work (use `AskUserQuestion` or let them describe via "Other"), then stop. Do NOT archive.
- If they provide a custom response via "Other", treat it as feedback on what still needs fixing.

**Only proceed to archiving on an explicit "Yes, complete it" selection.** Never auto-close.

## Step 5: Archive (on explicit yes only)

1. Create the archive directory:
   ```
   .tasks/archive/YYYY-MM-DD_<task-slug>/
   ```
   Where `<task-slug>` is the task description in kebab-case, truncated to ~50 chars.

2. Move these into the archive directory:
   - `TASK.md`
   - `VERIFICATION.md`
   - `subtasks/` (entire directory)

3. Reset `STATE.md` to empty:
   ```yaml
   ---
   task: ""
   status: ""
   total_subtasks: 0
   created_at: ""
   ---

   ## Task

   ## Subtasks
   | # | Name | Status | Files Changed |
   |---|------|--------|---------------|

   ## Decisions
   ```

4. Git commit:
   ```
   docs(taskly): complete task — <short task description>
   ```

5. Tell the developer:
   ```
   Task completed and archived.
   Archive: .tasks/archive/YYYY-MM-DD_<task-slug>/

   Run /task:plan <description> to start your next task.
   ```

## Rules

- **NEVER auto-close.** The developer must say "yes".
- **NEVER skip the final verification.** Even if a previous verify passed, run it again.
- If verification finds new issues, present them. The developer can still say "yes" if they choose to accept the issues.
- The archive preserves the full task history for future reference.
- After archiving, STATE.md is clean and ready for the next task.
