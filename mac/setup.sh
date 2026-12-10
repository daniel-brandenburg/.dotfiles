#!/usr/bin/env bash
# Sets up a Mac from this repo: links the configs, then installs mac/Brewfile.
# Safe to re-run. A file or folder already where a link goes is renamed, not
# deleted. Written for the bash 3.2 that ships with macOS.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This script is for macOS." >&2
    exit 1
fi

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$repo" != "$HOME/.dotfiles" ]]; then
    echo "Clone this repo to ~/.dotfiles first: some configs expect that path." >&2
    exit 1
fi

if [[ ! -x /opt/homebrew/bin/brew ]]; then
    echo "Install Homebrew first: https://brew.sh" >&2
    exit 1
fi
eval "$(/opt/homebrew/bin/brew shellenv bash)"

# link <path in the repo> [path under $HOME, when it differs]
link() {
    local src="$repo/$1" dest="$HOME/${2:-$1}" backup
    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
        backup="$dest.before-dotfiles.$(date +%Y%m%d%H%M%S)"
        mv "$dest" "$backup"
        echo "kept the existing $dest as $backup"
    fi
    ln -sfn "$src" "$dest"
    echo "linked $dest"
}

link .config/nvim
link .config/fish
link .config/fastfetch
link .config/starship.toml
link .config/ghostty/config.ghostty
link .config/rex/init.lua
link .config/aerospace/aerospace.toml
link .ideavimrc
link .agents
link .agents/skills .claude/skills

if ! brew bundle --file="$repo/mac/Brewfile"; then
    echo
    echo "Some Brewfile entries failed (Xcode needs an App Store sign-in)." >&2
    echo "Fix the cause and run this script again." >&2
    exit 1
fi

echo
echo "Done. Finish the manual steps in $repo/mac/README.md"
