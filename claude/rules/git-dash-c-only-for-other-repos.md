# git -C only for other repos

`git -C <relative-path>` is for reaching a repo other than the working directory. For the repo at the working directory itself, use plain `git <subcommand>`.

- yes: `git status`, `git switch -c my-branch`, `git commit -m "..."`
- yes: `git -C clic-app log --oneline -3`
- no: `git -C . status`

This overrides the "Always run git as `git -C`" line in `~/.claude/CLAUDE.md` for the working-directory repo.
