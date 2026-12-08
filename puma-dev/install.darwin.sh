#!/bin/sh
#
# puma-dev: *.test names for local apps, run by every dot. Each step runs only
# while its result is missing, so later runs do nothing.
# - ~/.puma-dev links to the app list in the private repo (one file per app,
#   holding its port), so apps added with `puma-dev link` land there too
# - /etc/resolver/test sends *.test to puma-dev (`puma-dev -setup`, sudo)
# - the LaunchAgent serves ports 80/443 and creates and trusts the Puma-dev CA
#   in the login keychain (`puma-dev -install`)

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
apps="$DOTFILES_ROOT/private/puma-dev/apps.local"

command -v puma-dev >/dev/null 2>&1 || exit 0

if [ -d "$apps" ]; then
  if [ -L "$HOME/.puma-dev" ] || [ ! -e "$HOME/.puma-dev" ]; then
    if [ "$(readlink "$HOME/.puma-dev")" != "$apps" ]; then
      ln -sfn "$apps" "$HOME/.puma-dev"
      echo "  ✓ puma-dev apps: ~/.puma-dev -> private/puma-dev/apps.local"
    fi
  else
    echo "  [WARN] ~/.puma-dev is a real folder; move it aside to use the app list of the private repo"
  fi
fi

if [ ! -f /etc/resolver/test ]; then
  echo "› puma-dev -setup (*.test resolver, needs sudo)"
  sudo puma-dev -setup
fi

if [ ! -f "$HOME/Library/LaunchAgents/io.puma.dev.plist" ]; then
  echo "› puma-dev -install (LaunchAgent, Puma-dev CA)"
  puma-dev -install
fi
