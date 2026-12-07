#!/bin/sh
#
# iTerm2: installs the "dotfiles" Dynamic Profile (taken from the old Mac's
# profile: Nerd Font for the p10k icons, colors, en_US.UTF-8 locale, keys,
# scrollback) and makes it the default, plus a few app-wide settings.
# Deliberately not set here: AI features and the Python API server.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/iterm2/dotfiles-profile.json"
DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
GUID="$(sed -nE 's/.*"Guid": "([^"]+)".*/\1/p' "$SRC")"

mkdir -p "$DIR"
# a copy, not a link: iTerm only notices changes to real files in this folder
cp "$SRC" "$DIR/dotfiles.json"

defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "$GUID"

# app-wide behaviour
defaults write com.googlecode.iterm2 PromptOnQuit -bool false
defaults write com.googlecode.iterm2 QuitWhenAllWindowsClosed -bool false
defaults write com.googlecode.iterm2 TabViewType -int 1
defaults write com.googlecode.iterm2 UseLionStyleFullscreen -bool false
defaults write com.googlecode.iterm2 AllowClipboardAccess -bool true
for key in NSAutomaticCapitalizationEnabled NSAutomaticDashSubstitutionEnabled \
    NSAutomaticPeriodSubstitutionEnabled NSAutomaticQuoteSubstitutionEnabled \
    NSAutomaticSpellingCorrectionEnabled
do
  defaults write com.googlecode.iterm2 "$key" -bool false
done

echo "  ✓ iTerm2: default profile \"dotfiles\" and app settings, applies to new windows"
