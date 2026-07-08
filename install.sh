#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup/tmux-nvim-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$HOME/.config"

backup_if_needed() {
  local target="$1"
  local desired_source="$2"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$desired_source" ]; then
    return
  fi

  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$target" "$BACKUP_DIR/"
    echo "Backed up $target to $BACKUP_DIR/"
  fi
}

backup_if_needed "$HOME/.tmux.conf" "$ROOT_DIR/tmux.conf"
backup_if_needed "$HOME/.config/nvim" "$ROOT_DIR/nvim"

ln -sfn "$ROOT_DIR/tmux.conf" "$HOME/.tmux.conf"
ln -sfn "$ROOT_DIR/nvim" "$HOME/.config/nvim"

if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi

echo "Installed tmux and Neovim config."
echo "Open tmux and press prefix + I to install tmux plugins."
echo "Open nvim once to install Neovim plugins."
