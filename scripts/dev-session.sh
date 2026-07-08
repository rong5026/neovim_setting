#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME="${SESSION_NAME:-dev}"
PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
RESET_SESSION="${RESET_SESSION:-0}"
AI_CMD="${AI_CMD:-}"
GIT_CMD="${GIT_CMD:-}"
NVIM_CMD="${NVIM_CMD:-nvim}"

if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
  if [ "$RESET_SESSION" = "1" ]; then
    tmux kill-session -t "$SESSION_NAME"
  else
    echo "tmux session '$SESSION_NAME' already exists."
    echo "Opening the existing session without changing its layout."
    echo "To recreate the dev layout, run:"
    echo "  RESET_SESSION=1 SESSION_NAME=$SESSION_NAME $0"

    if [ -n "${TMUX:-}" ]; then
      tmux switch-client -t "$SESSION_NAME"
    else
      tmux attach-session -t "$SESSION_NAME"
    fi
    exit 0
  fi
fi

if [ -z "$AI_CMD" ]; then
  if command -v opencode >/dev/null 2>&1; then
    AI_CMD="opencode"
  elif command -v claude >/dev/null 2>&1; then
    AI_CMD="claude"
  else
    AI_CMD="echo 'AI pane: set AI_CMD=opencode or AI_CMD=claude to auto-run'"
  fi
fi

if [ -z "$GIT_CMD" ]; then
  if command -v lazygit >/dev/null 2>&1; then
    GIT_CMD="lazygit"
  else
    GIT_CMD="git status --short && printf '\nlazygit is not installed. Install lazygit for the full git UI.\n'"
  fi
fi

tmux new-session -d -s "$SESSION_NAME" -n code -c "$PROJECT_DIR"

# Left top: Neovim as the VS Code replacement.
tmux send-keys -t "$SESSION_NAME:code.1" "$NVIM_CMD" C-m

# Right: AI/chat terminal for opencode, claude, or a custom command.
tmux split-window -h -p 35 -t "$SESSION_NAME:code.1" -c "$PROJECT_DIR"
tmux send-keys -t "$SESSION_NAME:code.2" "$AI_CMD" C-m

# Left bottom: Git UI for changed files, diff, stage, and commits.
tmux split-window -v -p 25 -t "$SESSION_NAME:code.1" -c "$PROJECT_DIR"
tmux send-keys -t "$SESSION_NAME:code.3" "$GIT_CMD" C-m

tmux select-pane -t "$SESSION_NAME:code.1"

if [ -n "${TMUX:-}" ]; then
  tmux switch-client -t "$SESSION_NAME"
else
  tmux attach-session -t "$SESSION_NAME"
fi
