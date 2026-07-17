#!/usr/bin/env bash
set -euo pipefail

CONFIGS_DIR="$(cd "$(dirname "$0")" && pwd)"

links=(
  "init.el:$HOME/.emacs.d/init.el"
  "tmux.conf:$HOME/.tmux.conf"
)

for entry in "${links[@]}"; do
  src="$CONFIGS_DIR/${entry%%:*}"
  dst="${entry#*:}"
  dst_dir="$(dirname "$dst")"
  mkdir -p "$dst_dir"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "  OK   $dst"
  else
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      echo "  BACKUP  $dst → $dst.bak"
      mv "$dst" "$dst.bak"
    fi
    ln -s "$src" "$dst"
    echo "  LINK  $src → $dst"
  fi
done

echo "Done."
