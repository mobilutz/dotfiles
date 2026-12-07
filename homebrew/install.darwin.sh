#!/bin/sh
#
# Homebrew
#
# This installs some of the common dependencies needed (or at least desired)
# using Homebrew.

# Check for Homebrew
# not just `which brew`: a terminal opened before the install lacks it on PATH
if [ ! -x /opt/homebrew/bin/brew ] && ! command -v brew >/dev/null 2>&1
then
  echo "  Installing Homebrew for you."

  # NONINTERACTIVE: its "Press RETURN" prompt is invisible behind bootstrap's
  # output pipe; sudo is already cached by bin/dot
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

fi

exit 0
