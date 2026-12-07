#!/bin/sh
#
# Trusts private root CAs (e.g. a home CA for LAN https) in the macOS System
# keychain. The certificates come from the private repo as
# network/*ca.local.crt, linked in by script/link-private; bin/dot runs this
# right after that. Already trusted certificates are skipped, so sudo is only
# needed the first time.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

for crt in "$DOTFILES_ROOT"/network/*ca.local.crt
do
  [ -e "$crt" ] || continue

  if security verify-cert -c "$crt" >/dev/null 2>&1
  then
    continue
  fi

  name="$(basename "$crt")"
  if sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain "$crt"
  then
    echo "  [ OK ] trusted $name"
  else
    echo "  [WARN] could not trust $name"
  fi
done
