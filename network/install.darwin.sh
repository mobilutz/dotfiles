#!/bin/bash
# Installs the launchd agents of the network topic and their sudoers rules.
# All host specific values come from the local config,
# see network/network.local.conf.example.

DOTFILES_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# The config comes from the private repo, which a new Mac only gets after the
# first dot run; bin/dot runs this installer again once it is there
if [ ! -r "${NETWORK_CONF:-$DOTFILES_ROOT/network/network.local.conf}" ]; then
  echo "  - network: no network/network.local.conf yet, installs once the private repo is linked"
  exit 0
fi

. "$DOTFILES_ROOT/network/config.sh"

mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

# ---------------------------------------------------------------------------
# Route fix: deletes an anomalous route for the local subnet, never the
# legitimate on-link route of the primary interface
# ---------------------------------------------------------------------------

PLIST_SRC="$DOTFILES_ROOT/network/com.user.fix-local-route.plist"
PLIST_DST="$HOME/Library/LaunchAgents/com.user.fix-local-route.plist"

# Inject the real dotfiles path into the plist
sed "s|DOTFILES_PATH|$DOTFILES_ROOT|g" "$PLIST_SRC" > "$PLIST_DST"

launchctl unload "$PLIST_DST" 2>/dev/null
launchctl load "$PLIST_DST"

echo "  ✓ Local network route fix agent installed"

SUDOERS_FILE="/etc/sudoers.d/fix-route"
SUDOERS_LINE="$(whoami) ALL=(ALL) NOPASSWD: /sbin/route delete $BAD_ROUTE"

if ! sudo grep -qF "$SUDOERS_LINE" "$SUDOERS_FILE" 2>/dev/null; then
  echo "$SUDOERS_LINE" | sudo tee "$SUDOERS_FILE" > /dev/null
  sudo chmod 440 "$SUDOERS_FILE"
  if ! sudo visudo -cf "$SUDOERS_FILE" > /dev/null; then
    sudo rm -f "$SUDOERS_FILE"
    echo "  ✗ Invalid sudoers rule for route fix, removed again"
  else
    echo "  ✓ Passwordless sudo rule added for route fix"
  fi
else
  echo "  ✓ Passwordless sudo rule for route fix already exists"
fi

# ---------------------------------------------------------------------------
# DNS switch: sets DNS servers based on the network the machine is attached to
# ---------------------------------------------------------------------------

DNS_PLIST_SRC="$DOTFILES_ROOT/network/com.user.dnsswitch.plist"
DNS_PLIST_DST="$HOME/Library/LaunchAgents/com.user.dnsswitch.plist"

# The agent used to be called com.local.dnsswitch; that name matched the
# *.local.* gitignore rule, so the template never reached a fresh clone.
# Remove the old agent so the script does not run twice.
launchctl bootout "gui/$UID/com.local.dnsswitch" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/com.local.dnsswitch.plist"

# Inject the real dotfiles path into the plist
sed "s|DOTFILES_PATH|$DOTFILES_ROOT|g" "$DNS_PLIST_SRC" > "$DNS_PLIST_DST"
chmod 644 "$DNS_PLIST_DST"

launchctl bootout "gui/$UID/com.user.dnsswitch" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$DNS_PLIST_DST"
launchctl kickstart -k "gui/$UID/com.user.dnsswitch"

echo "  ✓ DNS switch agent installed (log: ~/Library/Logs/dns-switch.log)"

# Grant the exact argument lists the scripts use, not a wildcard: a wildcard
# would let any process running as this user repoint DNS to a rogue resolver.
# One line per declared DNS profile, so dns.sh can switch to any of them without
# a password prompt, plus the fallback used off the home network.
DNS_SUDOERS_FILE="/etc/sudoers.d/dns-switch"
DNS_SUDOERS_CONTENT="$(
  {
    for dns_profile in $(dns_profile_names); do
      echo "$(whoami) ALL=(ALL) NOPASSWD: /usr/sbin/networksetup -setdnsservers $SERVICE $(dns_profile_servers "$dns_profile")"
    done
    echo "$(whoami) ALL=(ALL) NOPASSWD: /usr/sbin/networksetup -setdnsservers $SERVICE $FALLBACK_DNS"
  } | sort -u
  echo "$(whoami) ALL=(ALL) NOPASSWD: /usr/bin/killall -HUP mDNSResponder"
)"

# Rewrite whenever the profiles changed, so adding a profile to the config is
# enough and nobody has to remember to edit sudoers by hand.
if [ "$(sudo cat "$DNS_SUDOERS_FILE" 2>/dev/null)" != "$DNS_SUDOERS_CONTENT" ]; then
  echo "$DNS_SUDOERS_CONTENT" | sudo tee "$DNS_SUDOERS_FILE" > /dev/null
  sudo chmod 440 "$DNS_SUDOERS_FILE"
  if ! sudo visudo -cf "$DNS_SUDOERS_FILE" > /dev/null; then
    sudo rm -f "$DNS_SUDOERS_FILE"
    echo "  ✗ Invalid sudoers rule for DNS switch, removed again"
  else
    echo "  ✓ Passwordless sudo rule added for DNS switch"
  fi
else
  echo "  ✓ Passwordless sudo rule for DNS switch already exists"
fi

echo "  → Edit $NETWORK_CONF to change network, DNS servers or route"
