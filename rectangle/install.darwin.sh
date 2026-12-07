#!/bin/sh
#
# Rectangle: imports the window-management settings (shortcuts, gaps, snap
# areas, todo mode) from Rectangle.plist. Run by script/install on a fresh
# Mac only, so later changes made in Rectangle itself are never overwritten.
# Refresh the file from a Mac you like with:
#   defaults export com.knollsoft.Rectangle - (then drop SU*/NSNav*/lastVersion)

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

[ -d /Applications/Rectangle.app ] || exit 0

running=false
pgrep -xq Rectangle && running=true
$running && killall Rectangle

defaults import com.knollsoft.Rectangle "$DOTFILES_ROOT/rectangle/Rectangle.plist"
echo "  ✓ Rectangle settings imported"

$running && open -g -a Rectangle
exit 0
