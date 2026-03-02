#!/bin/bash
# install.sh — Install TasklyAI into a project
# Usage: ./install.sh [target-directory]
#   If no target given, installs in current directory.

set -e

TARGET="${1:-.}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Verify source files exist
if [ ! -d "$SCRIPT_DIR/commands/task" ] || [ ! -d "$SCRIPT_DIR/agents" ]; then
  echo "Error: Cannot find TasklyAI source files. Run this script from the taskly-ai directory."
  exit 1
fi

echo "Installing TasklyAI into $TARGET..."

mkdir -p "$TARGET/.claude/commands/task"
mkdir -p "$TARGET/.claude/agents"

cp "$SCRIPT_DIR/commands/task/"*.md "$TARGET/.claude/commands/task/"
cp "$SCRIPT_DIR/agents/"*.md "$TARGET/.claude/agents/"

echo "TasklyAI installed."
echo ""
echo "Commands available:"
echo "  /task:plan <description>  — Plan a task"
echo "  /task:execute [N]         — Execute a subtask"
echo "  /task:verify [N|all]      — Verify the work"
echo "  /task:progress            — Show status"
echo "  /task:done                — Complete the task"
echo ""
echo "Start with: /task:plan \"your task description\""
