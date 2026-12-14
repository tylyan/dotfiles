# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a dotfiles repository for managing macOS system configuration files using GNU Stow. The repository manages configurations for zsh, tmux, neovim, and various macOS applications.

## Architecture

### Directory Structure

The repository uses GNU Stow's package-based approach:
- **`config/`**: Contains `.config/` with application configs (karabiner, nvim, kitty, alacritty, tmux scripts) and `.claude/` with global Claude Code config
- **`zsh/`**: Contains `.zshrc` with all shell configuration
- **`tmux/`**: Contains `.tmux.conf`
- **`vim/`**: Contains vim-related configurations (not stowed by `install.sh`)
- **`install.sh`**: Main installation script

Each directory represents a "stow package" that will be symlinked to `$HOME` when `stow <package>` is executed.

### Key Configuration Files

- **zsh/.zshrc**: Uses zplug for plugin management; configures vi mode bindings, FZF integration, and PATH
- **config/.config/nvim/init.lua**: Neovim config using lazy.nvim; includes LSP via Mason, telescope, treesitter, nvim-tree
- **config/.config/karabiner/karabiner.json**: Karabiner-Elements config that remaps caps_lock to control/escape
- **tmux/.tmux.conf**: Tmux config with vi keybindings, custom prefix (C-a), and TPM plugin manager

## Installation and Setup

### Initial Setup

Run the installation script to set up the entire environment:
```bash
./install.sh
```

This script:
1. Checks for dependencies (curl, git)
2. Installs Homebrew if not present
3. Installs formulae: coreutils, nvim, tmux, zsh, stow, nvm, uv, fzf, fd
4. Installs casks: ghostty, tinycast, rectangle, karabiner-elements, font-hack-nerd-font, visual-studio-code, claude-code, t3-code
5. Installs Node LTS via nvm, then mise via npm into `~/.local` (so it is on PATH without loading nvm)
6. Installs tmux plugin manager (TPM), and after stowing, the Catppuccin tmux theme (v2.3.2) into `~/.config/tmux/plugins/catppuccin/tmux`
7. Neovim uses lazy.nvim (auto-bootstraps on first run)
8. Runs `stow` on config, zsh, and tmux packages, backing up conflicting files to `~/.dotfiles-backup/<timestamp>/`

Use `./install.sh link` to only (re)stow configs.

### Manual Stowing

To selectively install configurations:
```bash
stow config   # Symlinks config/.config/* to ~/.config/
stow zsh      # Symlinks zsh/.zshrc to ~/.zshrc
stow tmux     # Symlinks tmux/.tmux.conf to ~/.tmux.conf
```

To remove symlinks:
```bash
stow -D <package>
```

## Testing Changes

After modifying configuration files:

- **Zsh**: `source ~/.zshrc` or restart terminal
- **Tmux**: Prefix + r (reloads config) or `tmux source-file ~/.tmux.conf`
- **Neovim**: Restart neovim, then `:Lazy sync` for plugin updates

## Important Notes

- The repository uses git for version control
- Zsh config auto-installs zplug on first run if not present (fzf and fd come from Homebrew)
- Neovim uses Mason for LSP server management; config is modular under `lua/plugins/`
- The `.gitignore` filters most configs under `config/.config/` but allows alacritty, karabiner, nvim, kitty, and tmux scripts
- Stow aborts a whole package if any target already exists and isn't a stow symlink; `install.sh` backs such targets up first
