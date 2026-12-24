# Optional: Proton VPN auto-reconnect helper (Linux)

**This is optional.** Your home family server works fine without a VPN. Use this only if you already use the Proton VPN command-line app on your Linux server and want it to reconnect by itself.

## What it does

- Every **2 minutes**, a small background timer checks whether Proton VPN is connected.
- If it is connected, nothing happens (the check takes milliseconds and makes no internet requests).
- If it is **not** connected, for example after a reboot or a Wi-Fi drop, the helper reconnects it with `protonvpn connect --country US` (or the country you choose).
- If the home network is not ready yet, it just waits and tries again on the next check.

**Local access keeps working:** phones and computers on your home Wi-Fi can still reach Immich and the shared folders while the VPN is connected, **as long as Proton VPN's kill switch is off**. Check with:

```bash
protonvpn config list
```

If the kill switch is on, turn it off if you want home-network access to keep working:

```bash
protonvpn config set kill-switch off
```

## Before you start

- The **Proton VPN command-line app** is installed, and the `protonvpn` command works. Check with `protonvpn --help`.
- **NetworkManager** (`nmcli`) is installed. Most desktop Linux systems have it.

## Step 1: Sign in to Proton VPN once

```bash
protonvpn signin <your-email>
```

Enter your password when asked. Proton VPN **saves this login session**, and it stays saved across reboots. You only need to sign in again if a major Proton VPN update resets the saved session.

Check that connecting works:

```bash
protonvpn connect --country US
protonvpn status
```

## Step 2: Install the helper

Download the repository files if you haven't already (see [linux/README.md](../README.md)), then open a terminal in this folder (`linux/optional-protonvpn-autoconnect`) and run:

```bash
mkdir -p ~/.local/bin ~/.config/systemd/user
cp protonvpn-autoconnect.sh ~/.local/bin/
chmod 755 ~/.local/bin/protonvpn-autoconnect.sh
cp protonvpn-autoconnect.service protonvpn-autoconnect.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now protonvpn-autoconnect.timer
```

Check that the timer is active:

```bash
systemctl --user list-timers protonvpn-autoconnect.timer
```

## Step 3: Start it after reboots, even before you log in

On a server that sits without anyone logging in, user timers only start after you log in. To let your user's timers start at boot anyway, turn on **lingering**:

```bash
sudo loginctl enable-linger "$USER"
```

**Keyring note:** if Proton VPN stores its saved login in a desktop password keyring (for example GNOME Keyring or KWallet), the keyring must be unlocked for the saved session to be read at boot. On a headless server, enable automatic login, or make sure the keyring unlocks automatically. Otherwise the helper will keep reporting "not connected" until someone logs in.

## Change the country

The default country is `US`. To use another country, add a line to the service file:

```bash
systemctl --user edit --full protonvpn-autoconnect.service
```

Under `[Service]`, uncomment (remove the `#`) and change:

```ini
Environment=PROTONVPN_COUNTRY=US
```

Then reload and restart the timer:

```bash
systemctl --user daemon-reload
systemctl --user restart protonvpn-autoconnect.timer
```

## Check the logs

```bash
journalctl --user -u protonvpn-autoconnect.service
journalctl --user -u protonvpn-autoconnect.service -f    # follow live
```

When everything is connected, the helper stays quiet and writes nothing. Messages appear only when it reconnects, waits for the network, or cannot find the Proton VPN app.

**Test it:** disconnect on purpose with `protonvpn disconnect` and wait up to 2 minutes. The VPN should reconnect by itself.

## Turn it off

```bash
systemctl --user disable --now protonvpn-autoconnect.timer
```

## Files

- [protonvpn-autoconnect.sh](protonvpn-autoconnect.sh): the check-and-reconnect script.
- [protonvpn-autoconnect.service](protonvpn-autoconnect.service): runs the script once per check.
- [protonvpn-autoconnect.timer](protonvpn-autoconnect.timer): runs the check 45 seconds after boot and every 2 minutes after that.
