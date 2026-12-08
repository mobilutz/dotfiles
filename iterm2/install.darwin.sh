#!/bin/sh
#
# iTerm2: installs the "dotfiles" Dynamic Profile and makes it the default.
# It only sets what a new Mac needs: the Nerd Font for the p10k icons (the
# font comes from the Brewfile) and the en_US.UTF-8 locale, without which
# iTerm asks about a missing UNIX locale, and the classic colour palette (black
# background) instead of iTerm 3.5's grey default. Run by every dot.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/iterm2/dotfiles-profile.json"
DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
GUID="$(sed -nE 's/.*"Guid": "([^"]+)".*/\1/p' "$SRC")"

mkdir -p "$DIR"
# a copy, not a link: iTerm only notices changes to real files in this folder
cp "$SRC" "$DIR/dotfiles.json"

# default profile set once per Mac, so a later own choice in iTerm stays
if [ "$(defaults read com.googlecode.iterm2 dotfilesDefaultSet 2>/dev/null)" != "1" ]; then
  defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$GUID"
  defaults write com.googlecode.iterm2 dotfilesDefaultSet -bool true
  echo "  ✓ iTerm2 default profile: dotfiles, new windows use it"
fi
