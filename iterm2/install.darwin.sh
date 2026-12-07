#!/bin/sh
#
# iTerm2: installs the "dotfiles" Dynamic Profile (Nerd Font for the p10k
# prompt icons; the font itself comes from the Brewfile) and makes it the
# default profile. Other profile settings keep iTerm's defaults.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/iterm2/dotfiles-profile.json"
DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
GUID="$(sed -nE 's/.*"Guid": "([^"]+)".*/\1/p' "$SRC")"

mkdir -p "$DIR"
# a copy, not a link: iTerm only notices changes to real files in this folder
cp "$SRC" "$DIR/dotfiles.json"

defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$GUID"
echo "  ✓ iTerm2 default profile: dotfiles (MesloLGL Nerd Font Mono 11), new windows use it"
