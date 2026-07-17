# Configs

Personal dotfiles managed via symlinks.

## Setup

```bash
git clone https://github.com/<user>/configs ~/configs
```

Then symlink each file to its target location:

```bash
ln -sf ~/configs/init.el   ~/.emacs.d/init.el
ln -sf ~/configs/tmux.conf ~/.tmux.conf
```

## Files

| File | Target | What |
|---|---|---|
| `init.el` | `~/.emacs.d/init.el` | Emacs config (packages, keybinds, LSP, themes) |
| `tmux.conf` | `~/.tmux.conf` | Tmux config (mouse, pane nav, scroll passthrough) |
