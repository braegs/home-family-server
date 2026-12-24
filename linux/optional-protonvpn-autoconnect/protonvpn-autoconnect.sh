#!/usr/bin/env bash
# Optional Proton VPN auto-reconnect helper for a Linux home server.
# Run every 2 minutes by the user systemd timer protonvpn-autoconnect.timer.
#
# - Does nothing if Proton VPN is already connected (fast path, no API calls).
# - If the home network is not reachable yet, exits quietly and tries again on the next run.
# - Otherwise reconnects with: protonvpn connect --country <COUNTRY>
#
# Optional environment variable:
#   PROTONVPN_COUNTRY   Two-letter country code for the VPN server (default: US)
set -u

LOCK=/tmp/protonvpn-autoconnect.lock
COUNTRY="${PROTONVPN_COUNTRY:-US}"
PV=/usr/bin/protonvpn

log() { echo "[protonvpn-autoconnect] $*"; }

# Never let two runs overlap.
exec 9>"$LOCK"
if ! flock -n 9; then
  exit 0
fi

# Fast path: already connected.
if ip link show proton0 2>/dev/null | grep -qE '[,<]UP[,>]'; then
  exit 0
fi
if nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | grep -qiE '^ProtonVPN|:wireguard$|:vpn$'; then
  exit 0
fi

if [ ! -x "$PV" ]; then
  log "Proton VPN CLI not found at $PV; install it first"
  exit 0
fi

# Find the home router's address dynamically (no hardcoded IP).
GW="$(ip route | awk '/^default/ {print $3; exit}')"
if [ -z "$GW" ]; then
  log "no default gateway yet (network not ready); will retry on next run"
  exit 0
fi
if ! ping -c 1 -W 2 "$GW" >/dev/null 2>&1; then
  log "home router not reachable yet; will retry on next run"
  exit 0
fi

log "Proton VPN is not connected; connecting (country: $COUNTRY)"
if timeout 120 "$PV" connect --country "$COUNTRY" 2>&1 | grep -viE 'token|password|private'; then
  :
fi
sleep 3
if ip link show proton0 2>/dev/null | grep -qE '[,<]UP[,>]' \
   || nmcli -t -f NAME,TYPE connection show --active 2>/dev/null | grep -qiE '^ProtonVPN|:wireguard$|:vpn$'; then
  log "connected"
else
  log "not connected yet; will retry on next run (if this keeps happening, run: protonvpn signin <your-email>)"
fi
exit 0
