#!/usr/bin/env bash
set -euo pipefail

SESSION_NAME="${SESSION_NAME:-backend}"
PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"

# Override these per project if needed:
# APP_CMD="./gradlew bootRun" LOG_CMD="tail -f logs/app.log" ./scripts/backend-session.sh
APP_CMD="${APP_CMD:-}"
LOG_CMD="${LOG_CMD:-}"
DB_CMD="${DB_CMD:-}"
EC2_CMD="${EC2_CMD:-}"
RESET_SESSION="${RESET_SESSION:-0}"

if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
  if [ "$RESET_SESSION" = "1" ]; then
    tmux kill-session -t "$SESSION_NAME"
  else
    echo "tmux session '$SESSION_NAME' already exists."
    echo "Opening the existing session without changing its layout."
    echo "To recreate the backend layout, run:"
    echo "  RESET_SESSION=1 SESSION_NAME=$SESSION_NAME $0"

    if [ -n "${TMUX:-}" ]; then
      tmux switch-client -t "$SESSION_NAME"
    else
      tmux attach-session -t "$SESSION_NAME"
    fi
    exit 0
  fi
fi

tmux new-session -d -s "$SESSION_NAME" -n code -c "$PROJECT_DIR"

# Window 1: code
tmux send-keys -t "$SESSION_NAME:code.1" "nvim" C-m
tmux split-window -h -p 42 -t "$SESSION_NAME:code.1" -c "$PROJECT_DIR"

if [ -n "$APP_CMD" ]; then
  tmux send-keys -t "$SESSION_NAME:code.2" "$APP_CMD" C-m
else
  tmux send-keys -t "$SESSION_NAME:code.2" "echo 'server pane: set APP_CMD=\"./gradlew bootRun\" to auto-run'" C-m
fi

tmux split-window -v -p 50 -t "$SESSION_NAME:code.2" -c "$PROJECT_DIR"

if [ -n "$LOG_CMD" ]; then
  tmux send-keys -t "$SESSION_NAME:code.3" "$LOG_CMD" C-m
else
  tmux send-keys -t "$SESSION_NAME:code.3" "echo 'logs pane: set LOG_CMD=\"tail -f logs/app.log\" to auto-run'" C-m
fi

tmux select-pane -t "$SESSION_NAME:code.1"

# Window 2: docker-db
tmux new-window -t "$SESSION_NAME:" -n docker-db -c "$PROJECT_DIR"
tmux send-keys -t "$SESSION_NAME:docker-db.1" "docker ps" C-m
tmux split-window -h -p 50 -t "$SESSION_NAME:docker-db.1" -c "$PROJECT_DIR"

if [ -n "$DB_CMD" ]; then
  tmux send-keys -t "$SESSION_NAME:docker-db.2" "$DB_CMD" C-m
else
  tmux send-keys -t "$SESSION_NAME:docker-db.2" "echo 'db pane: set DB_CMD=\"mysql -u root -p\" or DB_CMD=\"redis-cli\"'" C-m
fi

# Window 3: ec2
tmux new-window -t "$SESSION_NAME:" -n ec2 -c "$PROJECT_DIR"
if [ -n "$EC2_CMD" ]; then
  tmux send-keys -t "$SESSION_NAME:ec2.1" "$EC2_CMD" C-m
else
  tmux send-keys -t "$SESSION_NAME:ec2.1" "echo 'ec2 pane: set EC2_CMD=\"ssh user@host\" to auto-connect'" C-m
fi

# Window 4: git
tmux new-window -t "$SESSION_NAME:" -n git -c "$PROJECT_DIR"
if command -v lazygit >/dev/null 2>&1; then
  tmux send-keys -t "$SESSION_NAME:git.1" "lazygit" C-m
else
  tmux send-keys -t "$SESSION_NAME:git.1" "git status" C-m
fi

tmux select-window -t "$SESSION_NAME:code"

if [ -n "${TMUX:-}" ]; then
  tmux switch-client -t "$SESSION_NAME"
else
  tmux attach-session -t "$SESSION_NAME"
fi
