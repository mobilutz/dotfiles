#!/bin/sh
#
# Links ~/.config/1Password/ssh/agent.toml (which vaults the SSH agent offers
# keys from) to the private repo's copy. Skipped until the private repo is
# there; bin/dot reruns this after script/link-private.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/1password/agent.local.toml"
DST="$HOME/.config/1Password/ssh/agent.toml"

[ -e "$SRC" ] || exit 0

if [ -L "$DST" ] && [ "$(readlink "$DST")" = "$SRC" ]
then
  exit 0
fi

if [ -e "$DST" ] || [ -L "$DST" ]
then
  if ! cmp -s "$DST" "$SRC"
  then
    echo "  [WARN] $DST exists and differs, compare: diff $DST $SRC"
    exit 0
  fi
fi

mkdir -p "$(dirname "$DST")"
chmod 700 "$HOME/.config/1Password" "$(dirname "$DST")"
ln -sfn "$SRC" "$DST"
echo "  [ OK ] linked $DST"
