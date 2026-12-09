# claude

Topic for [Claude Code](https://claude.ai/code). `script/link-outside` (run by
every `dot`) links these into `~/.claude/`; changes made there, by hand or by
Claude Code itself (`/config`, plugin installs), land in the dotfiles:

| File | `~/.claude/...` |
|---|---|
| `CLAUDE.md` | global instructions; includes `CLAUDE.local.md` (private) |
| `settings.local.json` (private repo) | `settings.json`: plugins, marketplaces, hooks, permissions, auto mode |
| `statusline-command.sh` | the status line |
| `agents/`, `hooks/`, `rules/` | own agents, hook scripts, always-loaded rules |

`settings.json` is private because it names work marketplaces and projects.
Keep paths in it home-relative (`~/...`): the Macs have different user names.

Enabled plugins come from the settings; Claude Code should install them from
their marketplaces on a Mac that lacks them (the new-Mac guide checks it). Skills and plugins synced
from the claude.ai account arrive with the sign-in. Memory
(`~/.claude/projects/*/memory`) stays per Mac.

`dot` also updates Claude Code itself (mise).
