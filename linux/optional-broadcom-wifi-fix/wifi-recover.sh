#!/usr/bin/env bash
# Root-level Wi-Fi recovery for Linux machines using the Broadcom "wl" driver.
# Run by wifi-recover.timer every minute.
#
# Settings are read from /etc/wifi-recover.conf (written by install-wifi-fix.sh),
# and can be overridden with environment variables:
#   WIFI_CON    NetworkManager connection name of your home Wi-Fi (required)
#   GATEWAY_IP  Your router's address, e.g. 192.168.1.1 (required)
#   WIFI_DEV    Wi-Fi interface (optional; auto-detected if empty)
#
# Logic: if the gateway answers, do nothing. If Wi-Fi is down, try to reconnect.
# After 3 failed reconnect attempts, reload the wl driver and restart
# wpa_supplicant so it can grab the Wi-Fi interface again, then reconnect.
set -u

CONF=/etc/wifi-recover.conf
# shellcheck source=/dev/null
[ -r "$CONF" ] && . "$CONF"

WIFI_CON="${WIFI_CON:-}"
GATEWAY_IP="${GATEWAY_IP:-}"
WIFI_DEV="${WIFI_DEV:-}"
STATE=/run/wifi-recover.fails
LOCK=/run/wifi-recover.lock

log() { logger -t wifi-recover "$*"; }

if [ -z "$WIFI_CON" ] || [ -z "$GATEWAY_IP" ]; then
  log "WIFI_CON and GATEWAY_IP must be set in $CONF; nothing to do"
  exit 0
fi

# Only one recovery run at a time.
exec 9>"$LOCK"
flock -n 9 || exit 0

if [ -z "$WIFI_DEV" ]; then
  WIFI_DEV="$(nmcli -g DEVICE,TYPE device status 2>/dev/null | awk -F: '$2=="wifi"{print $1; exit}')"
fi

if ping -c 1 -W 2 "$GATEWAY_IP" >/dev/null 2>&1; then
  echo 0 > "$STATE"
  exit 0
fi

# Wi-Fi turned off by the user/desktop: leave it alone.
[ "$(nmcli -g WIFI general 2>/dev/null)" = "enabled" ] || exit 0

# Don't interfere while NetworkManager is already (re)connecting.
if [ -n "$WIFI_DEV" ]; then
  st="$(nmcli -g GENERAL.STATE device show "$WIFI_DEV" 2>/dev/null)"
  case "$st" in
    *connecting*|*prepare*|*need-auth*|*ip-check*|*ip-config*|*secondaries*) exit 0 ;;
  esac
fi

n="$(cat "$STATE" 2>/dev/null || echo 0)"
case "$n" in ''|*[!0-9]*) n=0 ;; esac

nmcli connection up "$WIFI_CON" >/dev/null 2>&1
sleep 10
if ping -c 2 -W 2 "$GATEWAY_IP" >/dev/null 2>&1; then
  log "reconnected to $WIFI_CON"
  echo 0 > "$STATE"
  exit 0
fi

n=$((n + 1))
echo "$n" > "$STATE"
log "reconnect to $WIFI_CON failed ($n)"

if [ "$n" -ge 3 ]; then
  log "driver appears stuck; reloading wl module and restarting wpa_supplicant"
  if [ -n "$WIFI_DEV" ]; then nmcli device disconnect "$WIFI_DEV" >/dev/null 2>&1 || true; fi
  modprobe -r wl && sleep 2 && modprobe wl
  sleep 5
  # After a driver reload, wpa_supplicant may not re-attach to the interface
  # unless it is restarted.
  systemctl restart wpa_supplicant.service 2>/dev/null || true
  sleep 5
  nmcli connection up "$WIFI_CON" >/dev/null 2>&1 || true
  echo 0 > "$STATE"
fi
exit 0
