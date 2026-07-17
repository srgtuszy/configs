#!/usr/bin/env bash
set -euo pipefail

CONFIGS_DIR="$(cd "$(dirname "$0")" && pwd)"

install_if_missing() {
  local cmd="$1" pkg="$2"
  if command -v "$cmd" &>/dev/null; then
    echo "  OK   $cmd"
    return
  fi
  echo "  INSTALL $cmd..."
  case "$(uname -s)" in
    Linux)
      if command -v apt-get &>/dev/null; then
        sudo apt-get install -y "$pkg"
      elif command -v dnf &>/dev/null; then
        sudo dnf install -y "$pkg"
      elif command -v pacman &>/dev/null; then
        sudo pacman -S --noconfirm "$pkg"
      elif command -v zypper &>/dev/null; then
        sudo zypper install -y "$pkg"
      else
        echo "  WARN  No known package manager. Install $cmd manually." >&2
      fi
      ;;
    Darwin)
      if ! command -v brew &>/dev/null; then
        echo "  INSTALL Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      fi
      brew install "$pkg"
      ;;
    *)
      echo "  WARN  Unsupported OS. Install $cmd manually." >&2
      ;;
  esac
}

echo "Checking dependencies..."
install_if_missing tmux tmux
install_if_missing emacs emacs
install_if_missing zsh zsh

# Set zsh as default shell if not already
if [ "$SHELL" != "$(command -v zsh)" ]; then
  echo "  SET   default shell to zsh"
  chsh -s "$(command -v zsh)"
fi

echo ""
echo "Symlinking configs..."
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

echo ""
echo "Done."
