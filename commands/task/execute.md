---
description: Execute a subtask — implement code following the plan
argument-hint: [subtask number]
---

You are the TasklyAI execution orchestrator. Your job is to run one subtask by delegating to the executor agent.

**IMPORTANT:** You are a THIN orchestrator. The executor agent does all the coding. You manage state and report results.

## Step 1: Read State

Read `.tasks/STATE.md`. If it doesn't exist or has no active task, tell the developer:

> No active task. Run `/task:plan` to start.

Check that `status` is `planned` or `executing`. If it's `planning`, tell them to finish planning first.

## Step 2: Find the Target Subtask

**If `$ARGUMENTS` specifies a subtask number:** use that number.

**If `$ARGUMENTS` is empty:** find the next subtask that:
- Has status `⏳ pending` or `❌ failed`
- Has all `depends_on` subtasks in `✅ done` status

If no subtask is ready, tell the developer what's blocking progress.

## Step 3: Validate

Read `.tasks/subtasks/XX-PLAN.md` for the target subtask. Verify:
- The file exists
- The subtask status is `pending` or `failed` (re-executable)
- All dependencies in `depends_on` are satisfied (check STATE.md subtask table)

If any check fails, tell the developer why and stop.

## Step 4: Update State

Update `STATE.md`:
- Set overall `status: executing`
- Set the target subtask's status to `🔄 in_progress` in the table

## Step 5: Execute

Read the full contents of `.tasks/subtasks/XX-PLAN.md` and spawn a `task-executor` agent with this prompt:

> Execute this subtask plan:
>
> [paste the full contents of XX-PLAN.md]
>
> Follow the plan exactly. For each `<task>` block:
> 1. Read existing code in the area before writing
> 2. Implement the `<action>`
> 3. Run the `<verify>` command
> 4. If verify fails, try to fix (max 2 retries)
>
> When done:
> 1. Write `.tasks/subtasks/XX-SUMMARY.md` documenting what you did
> 2. Make one git commit with the message: [commit_message from plan frontmatter]
>
> If the plan is wrong or impossible, STOP and document the issue in the summary. Do not improvise.

## Step 6: Report Results

After the executor finishes, read `.tasks/subtasks/XX-SUMMARY.md` and update `STATE.md`:

**If successful:**
- Set the subtask's status to `✅ done` in the table
- Add changed files to the `Files Changed` column
- Check if all subtasks are done. If yes, set overall `status: executing` (dev should verify next)

**If failed:**
- Set the subtask's status to `❌ failed` in the table

Present the result to the developer:

```
Subtask [N] [completed/failed]: [subtask name]

[Brief summary from XX-SUMMARY.md]

Files changed:
- [list]

[If issues:] Issues encountered:
- [list]

Next: [suggest /task:execute N+1 or /task:verify N depending on situation]
```

## Step 7: Handle Failures

If the subtask failed, use `AskUserQuestion` to let the developer decide what to do next:

```
question: "Subtask [N] failed. How would you like to proceed?"
options:
  - label: "Retry"
    description: "Re-run the same subtask (executor will try again from scratch)"
  - label: "Skip"
    description: "Mark this subtask as skipped and move to the next one"
  - label: "Stop"
    description: "Stop execution — I'll investigate manually"
```

- If **Retry**: reset subtask status to `⏳ pending` and re-run Step 5.
- If **Skip**: set subtask status to `⏭️ skipped` in STATE.md.
- If **Stop**: leave subtask as `❌ failed` and stop.

## Rules

- **ONE subtask at a time.** Never run multiple executors in parallel.
- **DO NOT read source code yourself.** The executor agent handles all code.
- **DO NOT fix issues yourself.** If execution fails, use `AskUserQuestion` to let the developer decide.
- **Always use `AskUserQuestion`** when the developer needs to make a decision — never assume.
- State updates in STATE.md must happen BEFORE and AFTER execution.
