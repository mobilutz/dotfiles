#!/usr/bin/env python3
"""New-Mac guide: checks every step of newmac/steps.ini (plus the private
steps) and writes the result as a self-contained page to
~/Desktop/New Mac <LocalHostName>/index.html. Run by bin/dot at the end of
every run until all steps are done; then the folder is removed and the guide
never comes back on this Mac.

  guide.py [--open]      check, write the page, print a one-line summary
  guide.py --done <id>   tick a step that can't be checked
  guide.py --reset       show the guide again (forgets "all done" and the ticks)
"""
import configparser
import html
import os
import shutil
import subprocess
import sys

HOME = os.path.expanduser("~")
ROOT = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
STATE_DIR = os.path.join(HOME, ".local/state/dotfiles")
DONE_ALL = os.path.join(STATE_DIR, "new-mac-done")
MANUAL = os.path.join(STATE_DIR, "new-mac-manual")
PHASES = ["Before", "After dot", "Accounts", "Check"]


def has_full_disk_access():
    """Opening a protected file works only with Full Disk Access; the
    Internet Accounts database exists on every Mac and the Fastmail check
    reads it."""
    try:
        open(os.path.join(HOME, "Library/Accounts/Accounts4.sqlite"), "rb").close()
        return True
    except OSError:
        return False


def load_steps():
    parser = configparser.ConfigParser(interpolation=None)
    for path in (os.path.join(ROOT, "newmac/steps.ini"),
                 os.path.join(ROOT, "private/newmac/steps.local.ini")):
        if os.path.exists(path):
            parser.read(path)
    return [dict(parser[s], id=s) for s in parser.sections()]


def manual_done():
    if not os.path.exists(MANUAL):
        return set()
    return set(open(MANUAL).read().split())


def status(step, fda, ticked):
    """done | open | nofda"""
    check = step.get("check")
    if not check:
        return "done" if step["id"] in ticked else "open"
    if check == "@fda":
        return "done" if fda else "open"
    if step.get("needs_fda") == "yes" and not fda:
        return "nofda"
    try:
        ok = subprocess.run(["sh", "-c", check], stdout=subprocess.DEVNULL,
                            stderr=subprocess.DEVNULL, timeout=90).returncode == 0
    except subprocess.TimeoutExpired:
        ok = False
    return "done" if ok else "open"


def render(steps, host):
    esc = html.escape
    todo = [s for s in steps if s["status"] != "done"]
    done = [s for s in steps if s["status"] == "done"]
    percent = round(100 * len(done) / len(steps)) if steps else 100

    def card(s, number):
        note = ""
        if s["status"] == "nofda":
            note = ('<p class=note>Can\'t check this without Full Disk Access. '
                    'Grant it (first step), then run <code>dot</code> from iTerm.</p>')
        buttons = []
        if s.get("link"):
            buttons.append(f'<a class="btn primary" href="{esc(s["link"], quote=True)}">Open</a>')
        if s.get("copy"):
            buttons.append(f'<button class=btn onclick="copy(this)" data-cmd="{esc(s["copy"], quote=True)}">'
                           f'Copy <code>{esc(s["copy"])}</code></button>')
        if not s.get("check"):
            cmd = f"dot --done {s['id']}"
            buttons.append(f'<button class="btn quiet" onclick="copy(this)" data-cmd="{cmd}">'
                           f'Done? Copy <code>{cmd}</code></button>')
        actions = f'<div class=actions>{"".join(buttons)}</div>' if buttons else ""
        help_ = f'<div class=help>{s["help"]}</div>' if s.get("help") else ""
        return (f'<article class="card {s["status"]}"><div class=num>{number}</div><div class=body>'
                f'<div class=phase>{esc(s.get("phase", ""))}</div><h3>{esc(s.get("title", s["id"]))}</h3>'
                f'{note}{help_}{actions}</div></article>')

    order = {p: i for i, p in enumerate(PHASES)}
    todo.sort(key=lambda s: order.get(s.get("phase"), 99))
    cards = "".join(card(s, i + 1) for i, s in enumerate(todo))
    done_items = "".join(f'<li>{esc(s.get("title", s["id"]))}</li>' for s in done)
    return f"""<!DOCTYPE html>
<html lang=en><head><meta charset=utf-8><meta name=viewport content="width=device-width">
<title>New Mac {esc(host)}</title>
<style>
:root {{ --bg:#f5f5f7; --card:#fff; --text:#1d1d1f; --muted:#6e6e73; --line:#e3e3e8;
  --accent:#0a6cff; --open:#ff9f0a; --done:#30a14e; --code:#f0f0f3; }}
@media (prefers-color-scheme: dark) {{ :root {{ --bg:#161618; --card:#222225; --text:#f5f5f7;
  --muted:#9a9aa0; --line:#38383c; --accent:#3d8bff; --code:#2e2e32; }} }}
* {{ box-sizing: border-box; }}
body {{ margin:0; background:var(--bg); color:var(--text); font:15px/1.55 -apple-system, BlinkMacSystemFont, sans-serif; }}
main {{ max-width:720px; margin:0 auto; padding:48px 20px 64px; }}
header h1 {{ font-size:30px; letter-spacing:-.02em; margin:0 0 4px; }}
header p {{ color:var(--muted); margin:0 0 18px; }}
.bar {{ height:8px; background:var(--line); border-radius:99px; overflow:hidden; }}
.bar span {{ display:block; height:100%; width:{percent}%; background:var(--done); border-radius:99px; }}
.count {{ display:flex; justify-content:space-between; color:var(--muted); font-size:13px; margin:8px 0 32px; }}
h2 {{ font-size:13px; text-transform:uppercase; letter-spacing:.06em; color:var(--muted); margin:28px 0 12px; }}
.card {{ display:flex; gap:14px; background:var(--card); border:1px solid var(--line); border-radius:14px;
  padding:16px 18px; margin-bottom:12px; box-shadow:0 1px 2px rgba(0,0,0,.04); }}
.card.open {{ border-left:4px solid var(--open); }}
.card.nofda {{ border-left:4px dashed var(--muted); }}
.num {{ flex:none; width:26px; height:26px; border-radius:50%; background:var(--code); color:var(--muted);
  font-size:13px; font-weight:600; display:grid; place-items:center; }}
.body {{ flex:1; min-width:0; }}
.phase {{ font-size:12px; color:var(--muted); }}
h3 {{ font-size:16px; margin:0 0 6px; }}
.help {{ color:var(--text); }} .help p {{ margin:.4em 0; }}
.note {{ color:var(--open); font-size:14px; margin:.2em 0 .5em; }}
code {{ font:13px ui-monospace, Menlo, monospace; background:var(--code); padding:1px 5px; border-radius:5px; }}
.actions {{ display:flex; flex-wrap:wrap; gap:8px; margin-top:12px; }}
.btn {{ font:inherit; font-size:14px; border:1px solid var(--line); background:var(--card); color:var(--text);
  border-radius:8px; padding:6px 12px; cursor:pointer; text-decoration:none; }}
.btn.primary {{ background:var(--accent); border-color:var(--accent); color:#fff; font-weight:600; }}
.btn.quiet {{ color:var(--muted); }}
.btn code {{ background:transparent; padding:0; }}
table {{ border-collapse:collapse; margin:10px 0; font-size:14px; width:100%; }}
td, th {{ border-bottom:1px solid var(--line); padding:5px 8px; text-align:left; }}
details {{ background:var(--card); border:1px solid var(--line); border-radius:14px; padding:12px 18px; }}
summary {{ cursor:pointer; color:var(--muted); }}
details ul {{ list-style:none; padding:0; margin:10px 0 0; columns:2; }}
details li {{ padding:3px 0; color:var(--muted); break-inside:avoid; }}
details li::before {{ content:"✓"; color:var(--done); font-weight:700; margin-right:8px; }}
footer {{ color:var(--muted); font-size:13px; margin-top:32px; }}
</style></head><body><main>
<header><h1>New Mac {esc(host)}</h1>
<p>Everything dot can't do for you. It checks these steps on every run and removes this page when all are done.</p>
<div class=bar><span></span></div>
<div class=count><span>{len(done)} of {len(steps)} done</span><span>{len(todo)} to go</span></div></header>
<h2>Next</h2>
{cards}
<h2>Done</h2>
<details><summary>{len(done)} steps done</summary><ul>{done_items}</ul></details>
<footer>Refresh: run <code>dot</code>. Steps without a check are ticked with <code>dot --done &lt;step&gt;</code>.</footer>
</main>
<script>
function copy(b) {{ navigator.clipboard.writeText(b.dataset.cmd); const t = b.innerHTML;
  b.textContent = "Copied"; setTimeout(() => b.innerHTML = t, 1200); }}
</script>
</body></html>
"""


def main():
    args = sys.argv[1:]
    os.makedirs(STATE_DIR, exist_ok=True)
    if args[:1] == ["--done"] and len(args) == 2:
        with open(MANUAL, "a") as f:
            f.write(args[1] + "\n")
        args = []
    if args[:1] == ["--reset"]:
        for path in (DONE_ALL, MANUAL):
            if os.path.exists(path):
                os.remove(path)
        args = ["--open"]
    if os.path.exists(DONE_ALL):
        # Said out loud: a silent exit looked like "it does nothing" (MBPM5, 2026-12-09)
        print("› New Mac: setup done (dot --new-mac-reset shows the guide again)")
        return
    host = subprocess.run(["scutil", "--get", "LocalHostName"], capture_output=True, text=True).stdout.strip()
    folder = os.path.join(HOME, "Desktop", f"New Mac {host}")
    fda, ticked = has_full_disk_access(), manual_done()
    steps = load_steps()
    for s in steps:
        s["status"] = status(s, fda, ticked)
    open_steps = [s for s in steps if s["status"] != "done"]
    if not open_steps:
        shutil.rmtree(folder, ignore_errors=True)
        open(DONE_ALL, "w").close()
        print("› New Mac: all steps done, guide removed")
        return
    os.makedirs(folder, exist_ok=True)
    page = os.path.join(folder, "index.html")
    with open(page, "w") as f:
        f.write(render(steps, host))
    print(f"› New Mac: {len(open_steps)} steps open (see ~/Desktop/New Mac {host})")
    if "--open" in args:
        subprocess.run(["open", page])


if __name__ == "__main__":
    main()
