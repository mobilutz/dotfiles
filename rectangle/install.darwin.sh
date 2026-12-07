#!/bin/sh
#
# Rectangle: imports the window-management settings (shortcuts, gaps, snap
# areas, todo mode) from Rectangle.plist once per Mac. bin/dot runs this on
# every run; the marker key dotfilesImported makes later runs skip, so changes
# made in Rectangle itself are never overwritten. To import again:
#   defaults delete com.knollsoft.Rectangle dotfilesImported
# Refresh the file from a Mac you like with:
#   defaults export com.knollsoft.Rectangle - (then drop SU*/NSNav*/lastVersion)

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"

[ -d /Applications/Rectangle.app ] || exit 0
[ "$(defaults read com.knollsoft.Rectangle dotfilesImported 2> /dev/null)" = "1" ] && exit 0

running=false
pgrep -xq Rectangle && running=true
$running && killall Rectangle

defaults import com.knollsoft.Rectangle "$DOTFILES_ROOT/rectangle/Rectangle.plist"
defaults write com.knollsoft.Rectangle dotfilesImported -bool true
echo "  ✓ Rectangle settings imported"

$running && open -g -a Rectangle
exit 0
