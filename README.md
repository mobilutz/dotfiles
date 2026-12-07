# mobilutz does dotfiles

Your dotfiles are how you personalize your system. These are mine.

I was a little tired of having long alias files and everything strewn about
(which is extremely common on other dotfiles projects, too). That led to this
project being much more topic-centric. I realized I could split a lot of things
up into the main areas I used (Ruby, git, system libraries, and so on), so I
structured the project accordingly.

If you're interested in the philosophy behind why projects like these are
awesome, you might want to [read Zach Holmans post on the
subject](https://zachholman.com/2010/08/dotfiles-are-meant-to-be-forked/).

## topical

Everything's built around topic areas. If you're adding a new area to your
forked dotfiles — say, "Java" — you can simply add a `java` directory and put
files in there. Anything with an extension of `.zsh` will get automatically
included into your shell. Anything with an extension of `.symlink` will get
symlinked without extension into `$HOME` when you run `script/bootstrap`.

## what's inside

A lot of stuff. Seriously, a lot of stuff. Check them out in the file browser
above and see what components may mesh up with you.
[Fork it](https://github.com/mobilutz/dotfiles/fork), remove what you don't
use, and build on what you do use.

## components

There's a few special files in the hierarchy.

- **bin/**: Anything in `bin/` will get added to your `$PATH` and be made
  available everywhere.
- **topic/\*.zsh**: Any files ending in `.zsh` get loaded into your
  environment.
- **topic/path.zsh**: Any file named `path.zsh` is loaded first and is
  expected to setup `$PATH` or similar.
- **topic/completion.zsh**: Any file named `completion.zsh` is loaded
  last and is expected to setup autocomplete.
- **topic/install.sh**: Any file named `install.sh` is executed when you run `script/install`.
  To avoid being loaded automatically, its extension is `.sh`, not `.zsh`.
- **topic/\*.symlink**: Any file ending in `*.symlink` gets symlinked into
  your `$HOME`. This is so you can keep all of those versioned in your dotfiles
  but still keep those autoloaded files in your home directory. These get
  symlinked in when you run `script/bootstrap`.

These dotfiles run on macOS and on Debian/Raspberry Pi OS. An extra `.darwin`
or `.linux` segment in front of the usual extension restricts a file to one
platform; `$DOTFILES_OS` holds `darwin` or `linux`.

- **topic/\*.darwin.zsh**, **topic/\*.linux.zsh**: loaded only on that OS.
  Works for `path.<os>.zsh` and `completion.<os>.zsh` too, which keep their
  first/last position in the load order.
- **topic/install.darwin.sh**, **topic/install.linux.sh**: run by
  `script/install` only on that OS.
- **topic/foo.darwin.symlink**, **topic/foo.linux.symlink**: symlinked only on
  that OS, and both land on `~/.foo` — the OS segment is stripped.

Prefer these over an `if [ "$(uname -s)" ]` guard inside a shared file: the
filename says who it is for and `ls`/`grep` can find it.

## install

### new Mac: checklist

**Before**

- [ ] Terminal → Full Disk Access: open the pane, drag Terminal from the Dock into the list, restart Terminal

  ```sh
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
  ```

- [ ] App Store: sign in (bottom of the sidebar)
- [ ] Command Line Tools: click **Install** in the dialog, wait until done

  ```sh
  xcode-select --install
  ```

**Run**

- [ ] Clone and bootstrap

  ```sh
  git clone https://dot.lengemann.net ~/.dotfiles
  ~/.dotfiles/script/bootstrap
  ```

- [ ] Answer: password (once), hostname. Git name and email come with the private repo

**After**

- [ ] 1Password: sign in, **Settings → Developer → Set up the SSH Agent** (key names: yes, edit SSH config: no)
- [ ] New terminal: `ssh-add -l` lists your keys
- [ ] Clone the private repo into `~/.dotfiles/private`, then run `dot`
- [ ] Import GPG signing keys (see the private repo's README)

### good to know

- `dot` keeps everything up to date: Homebrew, the `Brewfile`, every `install.sh`. `dot --pull-only` only pulls
- Existing dotfiles in `~` are overwritten on the first run (e.g. the `.zshrc` from Oh My Zsh), later runs move them to `<file>.backup`. No questions asked
- `systemsetup` prints `Error:-99`: harmless, the setting still applies
- Full Disk Access granted too late: reopen Terminal, run `macos/set-defaults.sh`
- A cask fails in `brew bundle`: comment it out in the `Brewfile` with date and reason

### unattended install

`script/bootstrap` normally asks for the git identity and what to do about
each conflicting dotfile. Set `DOTFILES_NONINTERACTIVE=1` and it answers both
from the environment instead - this is how a Raspberry Pi gets provisioned
over ssh:

```sh
git clone https://dot.lengemann.net ~/.dotfiles
DOTFILES_NONINTERACTIVE=1 \
GIT_AUTHORNAME="Your Name" \
GIT_AUTHOREMAIL="you@example.com" \
~/.dotfiles/script/bootstrap
```

`GIT_SIGNINGKEY` is optional; without it the generated `~/.gitconfig.local`
has no signing key and leaves commit signing off. Conflicting dotfiles are
overwritten rather than prompted for.

## private config

Machine-specific secrets and identity (`*.local.*` files) are gitignored here
and versioned in a separate private repo, kept in sync across my machines.

## ssh keys (macOS)

Private SSH keys live only in 1Password, never on disk. `~/.ssh/config` is
linked to `ssh/config.darwin`, which sends every host to the 1Password SSH
agent and includes the host entries from the private repo
(`ssh/config.local`). zsh points `SSH_AUTH_SOCK` at the same agent.

New Mac: see the **After** steps in the install checklist.

## bugs

I want this to work for everyone; that means when you clone it down it should
work for you even though you may not have `rbenv` installed, for example. That
said, I do use this as _my_ dotfiles, so there's a good chance I may break
something if I forget to make a check for a dependency.

If you're brand-new to the project and run into any blockers, please
[open an issue](https://github.com/mobilutz/dotfiles/issues) on this repository
and I'd love to get it fixed for you!

## thanks

I forked [Zack Holman](https://github.com/holman)' excellent
[dotfiles](https://github.com/holman/dotfiles) which are based on [Ryan Bates](https://github.com/ryanb)
[dotfiles](https://github.com/ryanb/dotfiles) and it was extended with content from
[Mathais Bynes](https://github.com/mathiasbynens/dotfiles)
