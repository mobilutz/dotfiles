#!/bin/sh
#
# Alfred: points Alfred at the preferences that Synology Drive syncs between
# the Macs (~/Documents/MacSettings/AlfredApp), run by every dot. Nothing
# happens until Synology has synced the folder, or once Alfred already uses it.
# The preferences stay out of git on purpose: Alfred rewrites them constantly
# and two workflows keep tokens in them.

sync="$HOME/Documents/MacSettings/AlfredApp"
prefs="$HOME/Library/Application Support/Alfred/prefs.json"

app="$(ls -d /Applications/Alfred*.app 2>/dev/null | tail -1)"
[ -n "$app" ] || exit 0

if [ ! -d "$sync/Alfred.alfredpreferences" ]; then
  echo "  [SKIP] Alfred: sync folder not there yet (Synology Drive), rerun dot later"
  exit 0
fi

python3 -I -c 'import json,sys; sys.exit(json.load(open(sys.argv[1])).get("current") != sys.argv[2])' \
  "$prefs" "$sync/Alfred.alfredpreferences" 2>/dev/null && exit 0

major="$(defaults read "$app/Contents/Info" CFBundleShortVersionString | cut -d. -f1)"
name="$(basename "$app" .app)"

running=false
pgrep -xq "$name" && running=true
$running && osascript -e "quit app \"$name\""
sleep 1

mkdir -p "$(dirname "$prefs")"
python3 -I - "$prefs" "$sync" "$major" <<'EOF'
import json, os, sys
path, sync, major = sys.argv[1:]
try:
    d = json.load(open(path))
except (FileNotFoundError, ValueError):
    d = {}
d["current"] = os.path.join(sync, "Alfred.alfredpreferences")
d.setdefault("syncfolders", {})[major] = sync.replace(os.path.expanduser("~"), "~", 1)
json.dump(d, open(path, "w"), indent=2)
EOF
echo "  ✓ Alfred uses the synced preferences in ~/Documents/MacSettings/AlfredApp"

$running && open -g -a "$name"
exit 0
