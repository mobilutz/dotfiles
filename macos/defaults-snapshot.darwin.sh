#!/bin/sh
#
# Writes the macOS settings that System Settings and set-defaults.sh touch as
# readable plists, one file per domain, into the given directory. bin/dot runs
# it into the private repo (macos/defaults/<hostname>/), so
#   git -C ~/.dotfiles/private diff        shows what changed on this Mac
#   diff -r .../defaults/<mac1> .../<mac2> shows what differs between Macs
# Keys that change on their own (recent files, window positions, timestamps)
# are dropped to keep the diff readable.
#
# usage: defaults-snapshot.darwin.sh <output-dir>

out="${1:?usage: $0 <output-dir>}"
mkdir -p "$out"

domains="
NSGlobalDomain
com.apple.dock
com.apple.finder
com.apple.AppleMultitouchTrackpad
com.apple.driver.AppleBluetoothMultitouch.trackpad
com.apple.AppleMultitouchMouse
com.apple.controlcenter
com.apple.menuextra.clock
com.apple.WindowManager
com.apple.screencapture
com.apple.screensaver
com.apple.HIToolbox
com.apple.symbolichotkeys
com.apple.universalaccess
com.apple.SoftwareUpdate
com.apple.ActivityMonitor
com.apple.TextEdit
com.apple.desktopservices
com.apple.LaunchServices/com.apple.launchservices.secure
"

# key names that change by themselves
volatile='Recent|recent|NSWindow|NSSplitView|NSTableView|NSToolbar|NSNav|Last[A-Z]|last-|Heartbeat|Analytics|analytics|Timestamp|timestamp|UpdateTime|Date$|-Date|ViewSettings|WindowLocation|DisplayNameCache|FXDesktopVolumePositions|GoToField|trash-full|mod-count|InputSourceHistory|AvailableUpdatesNotification|LiveActivityState|History$|ZoomDisplayID|Column Width|cacheTable|location-last|HasDisplayed|HasAttempted|Migration|RequestTime|lastNightShift'

for domain in $domains
do
  file="$out/$(echo "$domain" | tr '/' '_').plist"
  if ! defaults export "$domain" - > "$file.tmp" 2>/dev/null
  then
    rm -f "$file.tmp"
    continue
  fi
  /usr/bin/python3 -I - "$file.tmp" "$file" "$volatile" <<'PY'
import plistlib, re, sys
src, dst, volatile = sys.argv[1], sys.argv[2], re.compile(sys.argv[3])
with open(src, "rb") as f:
    data = plistlib.load(f)
data = {k: v for k, v in data.items() if not volatile.search(k)}
with open(dst, "wb") as f:
    plistlib.dump(data, f, sort_keys=True)
PY
  rm -f "$file.tmp"
done
