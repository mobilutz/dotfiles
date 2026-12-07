#!/bin/sh
#
# Links ~/.ssh/config to ssh/config.darwin. A real ~/.ssh/config that differs
# (e.g. an old copy synced by Synology Drive) is left alone with a hint.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC="$DOTFILES_ROOT/ssh/config.darwin"
DST="$HOME/.ssh/config"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [ -L "$DST" ] && [ "$(readlink "$DST")" = "$SRC" ]
then
  exit 0
fi

if [ -e "$DST" ] || [ -L "$DST" ]
then
  if ! cmp -s "$DST" "$SRC"
  then
    echo "  [WARN] $DST exists and differs, move its Host entries to private/ssh/config.local, then remove it and rerun: $0"
    exit 0
  fi
fi

ln -sfn "$SRC" "$DST"
echo "  [ OK ] linked $DST"
