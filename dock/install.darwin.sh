#!/bin/sh
#
# Dock pins from dock/apps.txt, run by every dot after brew bundle. The first
# run on a Mac replaces all pins (Apple's defaults) with the list; after that
# the Dock is left alone, so changes made by hand stay. Apps not installed yet
# (e.g. App Store apps before the App Store sign-in) are remembered in $state
# and added at the end of the Dock by the first dot run that finds them.
# Apply the list again: rm ~/.local/state/dotfiles/dock-pins

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
state="$HOME/.local/state/dotfiles/dock-pins"

command -v dockutil >/dev/null 2>&1 || exit 0

if [ -f "$state" ]; then
  [ -s "$state" ] || exit 0
  pending="$(cat "$state")"
  : > "$state"
  echo "$pending" | while read -r app; do
    if [ -d "$app" ]; then
      dockutil --add "$app" --no-restart >/dev/null
      echo "  ✓ Dock: pinned $(basename "$app" .app)"
      touch "$state.added"
    else
      echo "$app" >> "$state"
    fi
  done
  # the loop runs in a subshell, so it leaves a flag file for "something added"
  if [ -f "$state.added" ]; then
    rm -f "$state.added"
    killall Dock
  fi
  exit 0
fi

mkdir -p "$(dirname "$state")"
: > "$state"
dockutil --remove all --no-restart >/dev/null
grep -v '^#' "$DOTFILES_ROOT/dock/apps.txt" | while read -r line; do
  case "$line" in
    "") ;;
    spacer)
      dockutil --add '' --type spacer --section apps --no-restart >/dev/null ;;
    others:*)
      dir="$(eval echo "${line#others: }")"
      [ -d "$dir" ] && dockutil --add "$dir" --view grid --display stack --section others --no-restart >/dev/null ;;
    *)
      if [ -d "$line" ]; then
        dockutil --add "$line" --no-restart >/dev/null
      else
        echo "  [WARN] Dock: $line not installed yet, dot pins it once it is"
        echo "$line" >> "$state"
      fi ;;
  esac
done
killall Dock
echo "  ✓ Dock pins set from dock/apps.txt"
