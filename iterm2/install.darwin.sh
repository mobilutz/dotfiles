#!/bin/sh
#
# iTerm2: installs the "dotfiles" Dynamic Profile and makes it the default.
# It only sets what a new Mac needs: the Nerd Font for the p10k icons (the
# font comes from the Brewfile) and the en_US.UTF-8 locale, without which
# iTerm asks about a missing UNIX locale. Everything else stays iTerm default.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/iterm2/dotfiles-profile.json"
DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
GUID="$(sed -nE 's/.*"Guid": "([^"]+)".*/\1/p' "$SRC")"

mkdir -p "$DIR"
# a copy, not a link: iTerm only notices changes to real files in this folder
cp "$SRC" "$DIR/dotfiles.json"

defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$GUID"
echo "  ✓ iTerm2 default profile: dotfiles (Nerd Font, en_US.UTF-8), new windows use it"
