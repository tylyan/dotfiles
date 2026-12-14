# dotfiles

Personal macOS configuration files managed with GNU Stow.

## Quick Start

```bash
./install.sh         # full install: Homebrew, packages, Node + mise, configs
./install.sh link    # only (re)stow configs
```

The script can be run from any directory and is safe to re-run. If a file
or directory already exists where stow wants to create a symlink, it is moved
to `~/.dotfiles-backup/<timestamp>/` before stowing.

## What Gets Installed

- **Homebrew formulae**: coreutils, nvim, tmux, zsh, stow, nvm, uv, fzf, fd
- **Homebrew casks**: ghostty, tinycast, rectangle, karabiner-elements,
  font-hack-nerd-font, visual-studio-code, claude-code, t3-code
- **Node**: latest LTS via nvm (set as the default)
- **mise**: installed via npm into `~/.local` so it is on `PATH` without
  loading nvm and survives switching Node versions
- **TPM**: tmux plugin manager
- **Catppuccin**: tmux theme (v2.3.2), cloned into the stowed `~/.config/tmux/plugins/` (git-ignored)

## What's Included

- **zsh**: vi-mode, zplug plugins, FZF integration (fzf/fd from Homebrew)
- **neovim**: lazy.nvim, LSP with Mason, telescope, treesitter, nvim-tree
- **tmux**: vi keybindings, TPM, custom prefix (C-a), helper scripts
- **karabiner**: caps lock → control when held, escape when tapped
- **kitty / alacritty**: terminal emulator configs (not installed by the script)
- **claude**: global Claude Code `CLAUDE.md`, settings, and commands

## Manual Installation

```bash
stow config  # symlinks .config/* to ~/.config/ and .claude/* to ~/.claude/
stow zsh     # symlinks .zshrc to ~/.zshrc
stow tmux    # symlinks .tmux.conf to ~/.tmux.conf
```

Stow aborts a package if any target already exists and isn't a stow
symlink — use `./install.sh link` to back up conflicts automatically.

## Reload Configs

- zsh: `source ~/.zshrc`
- tmux: `prefix + r`
- nvim: `:Lazy sync` (for plugin updates)
- karabiner: picks up changes to `karabiner.json` automatically
