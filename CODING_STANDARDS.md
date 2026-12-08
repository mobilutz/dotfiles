# Coding standards

Judgement calls for reviewing changes to these dotfiles. Mechanical rules
(private files, denylisted strings, shell syntax) are enforced by
`.githooks/` and `.github/workflows/check.yml`, not listed here.

## Every Mac gets every change

A Mac set up last year never reruns `script/bootstrap`, `script/install` or
`macos/set-defaults.sh`. A new installer or setting that lives only there
misses every existing Mac, and a Mac whose first run predates it.

- An installer is idempotent and runs from `bin/dot`, not only from
  `script/install`.
- When rerunning would overwrite what the user changed in the app since
  (imported app settings), import once per Mac and remember it with a
  marker (see `rectangle/install.darwin.sh`).
- A setting in `set-defaults.sh` that existing Macs also need gets a one-line
  note in the PR on how to apply it there.

## Fresh-Mac order

On a new Mac the private repo, 1Password's CLI and apps from the `Brewfile`
arrive after the first `dot` run. A step that needs them skips with a
one-line note and runs on a later `dot` (see `network/install.darwin.sh`);
it never fails the run.

## Never overwrite the user's files

Replace a real file only when it is identical to what replaces it; otherwise
leave it and print a `diff` hint (see `script/link-private`). The first-run
overwrite in `script/bootstrap` is the one exception.

## Private stays private

Hosts, client names, internal repos and issue links stay out of this repo,
its commit messages and its PR descriptions (the hooks cannot see PR
descriptions). Private files live in `private/<topic>/` with `.local.` in
their name.
