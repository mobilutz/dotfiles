# CLAUDE.md

Topic-centric dotfiles (holman/dotfiles style) for macOS and Debian/Raspberry
Pi OS. Each top-level directory is a topic. Review rules: `CODING_STANDARDS.md`.

## Topic convention

- `topic/*.zsh`: sourced into zsh; `path.zsh` first, `completion.zsh` last (order in `zsh/zshrc`; `~/.zshrc` is a local one-line stub that sources it)
- `topic/*.symlink`: linked to `~/.<name>` (`git/gitconfig.symlink` → `~/.gitconfig`)
- `topic/install.sh`: run by `script/install` on a fresh install only
- OS segment restricts a file: `*.darwin.zsh`, `install.linux.sh`, `foo.darwin.symlink` (still `~/.foo`). Prefer a new OS-suffixed file over a `uname` guard. `$DOTFILES_OS` is `darwin` or `linux`

## What runs when

- `script/bootstrap`: once per machine; links `*.symlink`, Oh My Zsh, then sources `bin/dot`. Asks nothing on macOS; `DOTFILES_NONINTERACTIVE=1` + `GIT_AUTHORNAME`/`GIT_AUTHOREMAIL` for Pis
- `bin/dot`: every update. Order: pull public + private repo → `script/link-private` → link new `*.symlink` → `script/link-outside` → fresh-install-only steps (hostname, Homebrew, `macos/set-defaults.sh`) → Xcode → `brew bundle` → once-per-Mac app imports → `script/install` (fresh only) → `private/<topic>/dot.local.sh` hooks → settings snapshot. Read `bin/dot` for the details
- Fresh install = no `dotfiles.initialized` yet; it is written after the first complete run

## Private repo

`~/.dotfiles/private/` is a separate, nested repo (ignored here) for everything
personal. Its files keep their public-tree path with `.local.` in the name and
are linked back by `script/link-private`; files apps expect elsewhere are
listed in `script/link-outside`. Private setup steps live in
`private/<topic>/dot.local.sh`. Its own README covers the new-Mac steps.

- Secrets are `op://` 1Password references, never values
- The zsh loader sources linked private `*.zsh` too: a private helper library ends in something else (`ocp/lib.local.zsh.inc`)
- A public file never has `.local.` in its name, it would be ignored (hence `com.user.dnsswitch.plist`)
- `.githooks/` (set as `core.hooksPath` by `dot`) rejects private files, links
  into `private/` and strings from the private denylist; CI checks shell syntax
- Git remotes: `origin` = github.com/mobilutz/dotfiles (all work), `upstream` = holman (read-only, never a PR target). `main` tracks `origin/main`, or `dot`'s `git pull` fails
