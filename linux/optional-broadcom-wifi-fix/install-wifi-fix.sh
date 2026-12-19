#!/usr/bin/env bash
# Installs the optional Broadcom "wl" Wi-Fi stability fix.
#
# Usage:
#   sudo bash install-wifi-fix.sh
#
# Optional environment variables (you are prompted if not set):
#   WIFI_CON    NetworkManager connection name of your home Wi-Fi
#   GATEWAY_IP  Your router's address (default: detected from the routing table)
#   WIFI_DEV    Wi-Fi interface (default: auto-detected)
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo bash $0" >&2
  exit 1
fi
SRC="$(cd "$(dirname "$0")" && pwd)"

if ! command -v nmcli >/dev/null 2>&1; then
  echo "NetworkManager (nmcli) is required for this fix." >&2
  exit 1
fi

# Default connection: the currently active Wi-Fi connection.
if [[ -z "${WIFI_CON:-}" ]]; then
  WIFI_CON="$(nmcli -t -f NAME,TYPE connection show --active | awk -F: '$2=="802-11-wireless"{print $1; exit}')"
fi
if [[ -z "${WIFI_CON:-}" && -t 0 ]]; then
  read -r -p "Wi-Fi connection name (see: nmcli connection show): " WIFI_CON || true
fi
if [[ -z "${WIFI_CON:-}" ]]; then
  echo "Set WIFI_CON to your Wi-Fi connection name, e.g. sudo WIFI_CON=YOUR_WIFI_NAME bash $0" >&2
  exit 1
fi

if [[ -z "${GATEWAY_IP:-}" ]]; then
  GATEWAY_IP="$(ip -4 route show default | awk '{print $3; exit}')"
fi
if [[ -z "${GATEWAY_IP:-}" && -t 0 ]]; then
  read -r -p "Router (gateway) IP [192.168.1.1]: " GATEWAY_IP || true
  GATEWAY_IP="${GATEWAY_IP:-192.168.1.1}"
fi
if [[ ! "${GATEWAY_IP:-}" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "Could not determine the gateway IP. Set GATEWAY_IP=192.168.1.1 (your router's address)." >&2
  exit 1
fi
WIFI_DEV="${WIFI_DEV:-}"

echo "==> 1/4 Disable random MAC for Wi-Fi scans (NetworkManager)"
install -d /etc/NetworkManager/conf.d
install -m 644 "$SRC/99-broadcom-no-scan-rand-mac.conf" /etc/NetworkManager/conf.d/99-broadcom-no-scan-rand-mac.conf
nmcli general reload conf 2>/dev/null || systemctl reload NetworkManager || true

echo "==> 2/4 Save settings to /etc/wifi-recover.conf"
umask 022
{
  echo "# Settings for /usr/local/sbin/wifi-recover.sh"
  printf 'WIFI_CON=%q\n' "$WIFI_CON"
  printf 'GATEWAY_IP=%q\n' "$GATEWAY_IP"
  printf 'WIFI_DEV=%q\n' "$WIFI_DEV"
} > /etc/wifi-recover.conf
chmod 644 /etc/wifi-recover.conf

echo "==> 3/4 Install recovery script and timer"
install -m 755 "$SRC/wifi-recover.sh" /usr/local/sbin/wifi-recover.sh
install -m 644 "$SRC/wifi-recover.service" /etc/systemd/system/wifi-recover.service
install -m 644 "$SRC/wifi-recover.timer" /etc/systemd/system/wifi-recover.timer
systemctl daemon-reload
systemctl enable --now wifi-recover.timer

echo "==> 4/4 Checks"
systemctl is-enabled wifi-recover.timer
systemctl is-active wifi-recover.timer
nmcli -f WIFI general || true
if lsmod | grep -q '^wl '; then echo "Broadcom wl driver is loaded"; else echo "Note: the 'wl' driver is not loaded right now; this fix only helps the Broadcom wl driver."; fi
cat /etc/wifi-recover.conf
echo "Wi-Fi fix installed."
