#!/bin/sh
#
# puma-dev: *.test names for local apps, run by every dot. Each step runs only
# while its result is missing, so later runs do nothing.
# - ~/.puma-dev is linked to the app list in the private repo by
#   script/link-outside (one file per app, holding its port)
# - /etc/resolver/test sends *.test to puma-dev (`puma-dev -setup`, sudo)
# - the LaunchAgent serves ports 80/443 and creates and trusts the Puma-dev CA
#   in the login keychain (`puma-dev -install`)

command -v puma-dev >/dev/null 2>&1 || exit 0

if [ ! -f /etc/resolver/test ]; then
  echo "› puma-dev -setup (*.test resolver, needs sudo)"
  sudo puma-dev -setup
fi

if [ ! -f "$HOME/Library/LaunchAgents/io.puma.dev.plist" ]; then
  echo "› puma-dev -install (LaunchAgent, Puma-dev CA)"
  puma-dev -install
fi
