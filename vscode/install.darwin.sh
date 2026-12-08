#!/bin/sh
#
# VS Code extensions from vscode/extensions.txt, run by every dot. Each one is
# installed once per Mac (remembered in $state), so an extension uninstalled
# in VS Code stays uninstalled and new lines in the list still reach every Mac.
# settings.json and keybindings.json are linked by script/link-outside.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
code="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
state="$HOME/.local/state/dotfiles/vscode-extensions"

[ -x "$code" ] || exit 0
mkdir -p "$(dirname "$state")"
touch "$state"

grep -v '^#' "$DOTFILES_ROOT/vscode/extensions.txt" | while read -r id; do
  [ -n "$id" ] || continue
  grep -qxi "$id" "$state" && continue
  if "$code" --install-extension "$id" >/dev/null 2>&1; then
    echo "$id" >> "$state"
    echo "  ✓ VS Code extension: $id"
  else
    echo "  [WARN] VS Code extension $id failed to install, dot tries again next run"
  fi
done
