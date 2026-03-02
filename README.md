# TasklyAI

A lightweight task execution system for Claude Code. Plan thoroughly, execute with quality, verify it works.

## Install

```bash
# From the taskly-ai directory, targeting your project:
./install.sh /path/to/your/project

# Or install in the current directory:
./install.sh
```

This copies command and agent files into your project's `.claude/` directory.

## Usage

### The Core Loop

```
/task:plan <description>    →  Analyze codebase, ask questions, create plan
/task:execute [N]           →  Implement one subtask following the plan
/task:verify [N|all]        →  Run linters, tests, check edge cases
/task:done                  →  Archive after developer confirms it works
```

### Plan a Task

```
/task:plan Add department-based visibility controls to conversations
```

This will:
1. Spawn an analyst agent to research your codebase
2. Ask you clarifying questions based on findings
3. Create a detailed plan with 2-5 subtasks
4. Ask for your approval before committing

### Execute Subtasks

```
/task:execute      # Runs the next pending subtask
/task:execute 3    # Runs subtask 3 specifically
```

Each subtask = one atomic git commit. The executor follows the plan literally.

### Verify the Work

```
/task:verify       # Verify all completed subtasks
/task:verify 2     # Verify subtask 2 specifically
```

Auto-detects and runs your project's linters and test suite. Checks edge cases from the plan.

### Check Progress

```
/task:progress
```

Shows task status, subtask completion, and suggests what to do next.

### Complete a Task

```
/task:done
```

Runs final verification, asks for your explicit confirmation, then archives everything.

## How It Works

**Main context stays thin.** Subagents do the heavy lifting:

| Agent | Role | Reads Code? | Writes Code? |
|-------|------|-------------|--------------|
| `task-analyst` | Researches codebase context | Yes | No |
| `task-planner` | Creates subtask plans | No | Plans only |
| `task-executor` | Implements one subtask | Yes | Yes |
| `task-verifier` | Runs quality checks | Yes | No |

**State lives in `.tasks/`:**

```
.tasks/
├── STATE.md              # Single source of truth
├── TASK.md               # Full analysis
├── VERIFICATION.md       # Latest verification results
├── subtasks/
│   ├── 01-PLAN.md        # Subtask 1 plan
│   ├── 01-SUMMARY.md     # Subtask 1 execution result
│   └── ...
└── archive/              # Completed tasks
```

## Auto-Detection

The verifier automatically finds and runs your project's tools:

| Tool | Detection | Command |
|------|-----------|---------|
| RuboCop | Gemfile | `bundle exec rubocop --format simple` |
| ESLint | .eslintrc* or package.json | `npx eslint .` |
| TypeScript | tsconfig.json | `npx tsc --noEmit` |
| Ruff | pyproject.toml | `ruff check .` |
| RSpec | Gemfile | `bundle exec rspec` |
| Jest | package.json or jest.config* | `npx jest` |
| Pytest | pyproject.toml or pytest.ini | `pytest` |
| Go test | go.mod | `go test ./...` |
| Cargo test | Cargo.toml | `cargo test` |

If your project has a `Makefile` with `test` or `lint` targets, those take priority.

## Principles

- **Bad planning = bad code.** The plan step is aggressive about understanding before coding.
- **Executors follow plans literally.** If the plan is wrong, they stop and report instead of improvising.
- **You don't grade your own work.** Verification is independent from execution.
- **The developer is the final gate.** Tasks only close on explicit human confirmation.
