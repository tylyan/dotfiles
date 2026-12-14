#!/bin/bash
#
# Usage:
#   ./install.sh          full install (dependencies, Homebrew packages, configs)
#   ./install.sh link     only symlink configs with stow
#
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(config zsh tmux)
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

check_dependencies() {
    echo "checking dependencies..."
    local dependencies=(curl git)

    for d in "${dependencies[@]}"; do
        if ! command -v "$d" > /dev/null 2>&1; then
            echo "$d required to run install script."
            exit 1
        fi
    done
    echo "done."
}

load_brew() {
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
}

brew_install() {
    echo "installing homebrew packages..."
    load_brew
    if ! command -v brew > /dev/null 2>&1; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        load_brew
    fi

    local formulae=(coreutils nvim tmux zsh stow nvm uv fzf fd)
    local casks=(ghostty tinycast rectangle karabiner-elements font-hack-nerd-font visual-studio-code claude-code t3-code)

    brew install "${formulae[@]}"
    brew install --cask "${casks[@]}"

    # nvm is a shell function, so it must be sourced before it can be used
    export NVM_DIR="$HOME/.nvm"
    mkdir -p "$NVM_DIR"
    set +u  # nvm.sh references unset variables
    # shellcheck disable=SC1091
    source "$(brew --prefix nvm)/nvm.sh"
    nvm install --lts && nvm use --lts
    nvm alias default 'lts/*'
    set -u

    echo "done."
}

npm_install() {
    echo "installing npm packages..."
    # Install into ~/.local (on PATH via .zshrc) instead of nvm's per-version
    # prefix, so mise is available before nvm is lazy-loaded and survives
    # switching node versions.
    npm install --global --prefix "$HOME/.local" @jdxcode/mise
    echo "done."
}

# Move anything stow refuses to overwrite into $BACKUP_DIR, preserving its path.
backup_conflicts() {
    local pkg=$1
    local conflicts
    conflicts=$(stow -n -d "$DOTFILES_DIR" -t "$HOME" "$pkg" 2>&1 \
        | sed -nE 's/.*existing target (is not owned by stow|is neither a link nor a directory|is not a link|is a directory)[^:]*: (.+)$/\2/p') || true

    [[ -z "$conflicts" ]] && return 0

    while IFS= read -r target; do
        echo "  backing up ~/$target -> $BACKUP_DIR/$target"
        mkdir -p "$(dirname "$BACKUP_DIR/$target")"
        mv "$HOME/$target" "$BACKUP_DIR/$target"
    done <<< "$conflicts"
}

install_config() {
    echo "installing config files..."
    load_brew
    if ! command -v stow > /dev/null 2>&1; then
        echo "stow not found; run the full install first."
        exit 1
    fi

    # tmux plugin manager
    [[ -d ~/.tmux/plugins/tpm ]] \
        || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

    # stow must not create ~/.config or ~/.claude as a link into this repo,
    # or app-generated files would end up in git
    mkdir -p "$HOME/.config" "$HOME/.claude"

    # TODO: probably move everything that belongs in $HOME into 'home' and just stow the entire folder
    for pkg in "${STOW_PACKAGES[@]}"; do
        echo "stowing $pkg..."
        backup_conflicts "$pkg"
        stow --restow -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    done

    [[ -d "$BACKUP_DIR" ]] && echo "existing files were backed up to $BACKUP_DIR"

    # catppuccin tmux theme, loaded directly by .tmux.conf (not via TPM).
    # Cloned after stowing so it lands inside the stowed ~/.config/tmux
    # (git-ignored) instead of creating a real directory that conflicts.
    local catppuccin_dir="$HOME/.config/tmux/plugins/catppuccin/tmux"
    [[ -d "$catppuccin_dir" ]] \
        || git -c advice.detachedHead=false clone -b v2.3.2 --depth 1 https://github.com/catppuccin/tmux.git "$catppuccin_dir"

    # TODO: move extra config files like zsh/autosuggestion-settings.zsh to where the belong

    echo "done."
}

main() {
    case "${1:-all}" in
        all)
            echo "install start..."
            check_dependencies
            brew_install
            npm_install
            install_config
            echo "install done."
            ;;
        link)
            install_config
            ;;
        *)
            echo "usage: $0 [all|link]"
            exit 1
            ;;
    esac
}

main "$@"
