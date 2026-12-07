#!/bin/sh
#
# This corrects a shitty point of confusion with macOS where if you bounce
# between wireless and wired connections, macOS will suddenly throw up its hands
# and add a random-ass number to your hostname. Do it a couple times and you're
# in like, the thousands appended to your hostname, which makes you look like a
# chump when your machine is called "incredible-programmer-9390028", like
# you're behind 9,390,027 other better programmers before you. Sheesh.
#
# Anyway, this runs in `dot` and only asks for your permission (usually TouchID)
# if it actually needs to change your hostname for you, otherwise it's fast to
# toss into `dot` anyway.
#
# None of this really matters in the big scheme of things, but it bothered me.
#
# On a fresh install bin/dot runs this, and it asks for a new name first
# (Enter keeps the current one). Asked once only: hostname.initialized
# remembers it, even if the fresh install has to be rerun. DOTFILES_HOSTNAME
# sets it without asking; DOTFILES_NONINTERACTIVE=1 skips the question.

asked_marker="$(cd "$(dirname "$0")/.." && pwd -P)/hostname.initialized"

set_all_names () {
  sudo scutil --set ComputerName "$1"
  sudo scutil --set LocalHostName "$1"
  sudo scutil --set HostName "$1"
  echo "Hostname set to $1"
}

new_hostname="$DOTFILES_HOSTNAME"
if [ -z "$new_hostname" ] && [ ! -f "$asked_marker" ] && [ "$DOTFILES_NONINTERACTIVE" != "1" ] && [ -r /dev/tty ]
then
  # via /dev/tty: bootstrap pipes dot's output, so stdout is not the terminal
  printf "Hostname for this Mac (now %s, Enter keeps it): " "$(scutil --get ComputerName)" > /dev/tty
  read -r new_hostname < /dev/tty
  touch "$asked_marker"
fi

if [ -n "$new_hostname" ]
then
  case "$new_hostname" in
    *[!A-Za-z0-9-]*|-*)
      echo "Hostname '$new_hostname' not set: use letters, digits and hyphens only"
      exit 0
      ;;
  esac
  set_all_names "$new_hostname"
  exit 0
fi

hostname=$(scutil --get LocalHostName)

# if hostname contains a hyphen and then a number, remove the hyphen and number
normal_hostname=$(echo "$hostname" | sed 's/-[0-9]*$//')

# if our hostname was changed by macOS, change it back
if [ "$normal_hostname" != "$hostname" ]; then
  echo "Changing hostname from $hostname to $normal_hostname"
  scutil --set LocalHostName "$normal_hostname"
  scutil --set ComputerName "$normal_hostname"
fi
