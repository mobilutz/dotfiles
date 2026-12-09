#!/usr/bin/env python3
"""New-Mac guide: checks every step of newmac/steps.ini (plus the private
steps) and writes the result as a self-contained page to
~/Desktop/New Mac <LocalHostName>/index.html. Run by bin/dot at the end of
every run until all steps are done; then the folder is removed and the guide
never comes back on this Mac.

  guide.py [--open]      check, write the page, print a one-line summary
  guide.py --done <id>   tick a step that can't be checked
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
    try:
        open(os.path.join(HOME, "Library/Application Support/com.apple.TCC/TCC.db"), "rb").close()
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
                            stderr=subprocess.DEVNULL, timeout=20).returncode == 0
    except subprocess.TimeoutExpired:
        ok = False
    if not ok and step.get("manual") == "yes" and step["id"] in ticked:
        ok = True
    return "done" if ok else "open"


def render(steps, host):
    icon = {"done": "✓", "open": "○", "nofda": "?"}
    rows = []
    for phase in PHASES:
        items = [s for s in steps if s.get("phase") == phase]
        if not items:
            continue
        rows.append(f"<h2>{html.escape(phase)}</h2>")
        for s in items:
            st = s["status"]
            body = ""
            if st != "done":
                if st == "nofda":
                    body += "<p class=warn>Can't check without Full Disk Access: run dot from iTerm after the first step.</p>"
                if s.get("help"):
                    body += f"<p>{s['help']}</p>"
                buttons = []
                if s.get("link"):
                    buttons.append(f'<a class=btn href="{html.escape(s["link"], quote=True)}">Open</a>')
                if s.get("copy"):
                    buttons.append(f'<button onclick="copy(this)" data-cmd="{html.escape(s["copy"], quote=True)}">Copy <code>{html.escape(s["copy"])}</code></button>')
                if not s.get("check") or s.get("manual") == "yes":
                    cmd = f"dot --done {s['id']}"
                    buttons.append(f'<button onclick="copy(this)" data-cmd="{cmd}">When done: copy <code>{cmd}</code></button>')
                if buttons:
                    body += "<p>" + " ".join(buttons) + "</p>"
            rows.append(f'<div class="step {st}"><div class=title><span class=icon>{icon[st]}</span>'
                        f'{html.escape(s.get("title", s["id"]))}</div>{body}</div>')
    open_count = sum(s["status"] != "done" for s in steps)
    return f"""<!DOCTYPE html>
<html lang=en><head><meta charset=utf-8><title>New Mac {html.escape(host)}</title>
<style>
body {{ font: 15px/1.5 -apple-system, sans-serif; max-width: 760px; margin: 2em auto; padding: 0 1em; color: #222; }}
h1 {{ font-size: 1.6em; margin-bottom: .2em; }} h2 {{ margin-top: 1.6em; font-size: 1.15em; color: #555; }}
.step {{ border: 1px solid #ddd; border-radius: 8px; padding: .6em .9em; margin: .5em 0; }}
.step.done {{ color: #888; border-color: #eee; }} .step.done .icon {{ color: #2a2; }}
.step.open {{ border-color: #f0a030; }} .step.nofda {{ border-color: #bbb; border-style: dashed; }}
.title {{ font-weight: 600; }} .icon {{ display: inline-block; width: 1.5em; }}
.warn {{ color: #a60; }} code {{ background: #f3f3f3; padding: 0 .3em; border-radius: 4px; }}
.btn, button {{ display: inline-block; font: inherit; padding: .25em .7em; border: 1px solid #888; border-radius: 6px; background: #fafafa; color: #222; text-decoration: none; cursor: pointer; margin: .2em .2em 0 0; }}
table {{ border-collapse: collapse; margin: .5em 0; }} td, th {{ border: 1px solid #ddd; padding: .2em .5em; text-align: left; }}
</style></head><body>
<h1>New Mac {html.escape(host)}</h1>
<p>{open_count} of {len(steps)} steps open. dot checks the steps and rewrites this page on every run;
it removes the page once all are done.</p>
{''.join(rows)}
<script>
function copy(b) {{ navigator.clipboard.writeText(b.dataset.cmd); const t = b.innerHTML; b.textContent = "Copied"; setTimeout(() => b.innerHTML = t, 1200); }}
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
    if os.path.exists(DONE_ALL):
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
