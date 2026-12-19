# Optional: Broadcom "wl" Wi-Fi stability fix (Linux)

Some older Intel Macs and laptops use Broadcom Wi-Fi chips driven by the proprietary `wl` driver on Linux. This driver can occasionally get stuck: Wi-Fi drops and will not reconnect, and simply reloading the driver may leave NetworkManager unable to find the Wi-Fi device (for example `wlp2s0`) until `wpa_supplicant` is restarted or the machine is rebooted.

This optional fix does two things:

1. **Stops random MAC addresses during Wi-Fi scans** (`wifi.scan-rand-mac-address=no` in NetworkManager), which avoids one common trigger.
2. **Installs a root systemd timer** (`wifi-recover.timer`) that checks every minute. If the router does not answer, it tries to reconnect. After **3 failed reconnect attempts**, it reloads the `wl` driver **and restarts `wpa_supplicant`**, then reconnects.

Only install this if your machine uses the `wl` driver. Check with:

```bash
lspci -k | grep -A3 -i network
lsmod | grep '^wl '
```

It requires NetworkManager.

## Install

```bash
cd home-family-server/linux/optional-broadcom-wifi-fix
sudo bash install-wifi-fix.sh
```

The installer detects your current Wi-Fi connection name and router address. You can also set them yourself:

```bash
sudo WIFI_CON=YOUR_WIFI_NAME GATEWAY_IP=192.168.1.1 bash install-wifi-fix.sh
```

Settings are saved in `/etc/wifi-recover.conf`:

```ini
WIFI_CON=YOUR_WIFI_NAME
GATEWAY_IP=192.168.1.1
WIFI_DEV=
```

`WIFI_DEV` can stay empty (auto-detected).

## Check

```bash
systemctl list-timers wifi-recover.timer
journalctl -t wifi-recover -b
```

## Avoid conflicts with other Wi-Fi watchdogs

If you use another user-level Wi-Fi watchdog that toggles the Wi-Fi radio on and off, disable it. Two recovery tools acting at once can turn Wi-Fi off in the middle of a recovery.

## If Wi-Fi is stuck right now

```bash
sudo reboot
```

A reboot resets the Wi-Fi chip cleanly, and the server services start again on their own.

## Uninstall

```bash
sudo systemctl disable --now wifi-recover.timer
sudo rm -f /etc/systemd/system/wifi-recover.{service,timer} /usr/local/sbin/wifi-recover.sh /etc/wifi-recover.conf
sudo rm -f /etc/NetworkManager/conf.d/99-broadcom-no-scan-rand-mac.conf
sudo systemctl daemon-reload
```

## Files

- [99-broadcom-no-scan-rand-mac.conf](99-broadcom-no-scan-rand-mac.conf)
- [wifi-recover.sh](wifi-recover.sh)
- [wifi-recover.service](wifi-recover.service)
- [wifi-recover.timer](wifi-recover.timer)
- [install-wifi-fix.sh](install-wifi-fix.sh)
