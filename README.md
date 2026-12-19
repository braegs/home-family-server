# Home Family Server

Turn any spare **Linux machine, Mac, or Windows PC** into a private, **LAN-only** family photo backup and shared file server. Everything is free and open source, and nothing is exposed to the internet.

## What you get

- **Immich** (Docker): automatic photo and video backup from iPhones, iPads, Android phones and computers. A self-hosted alternative to iCloud or Google Photos.
- **Two local file shares (SMB):**
  - `Family`: private, password-protected folder for family documents.
  - `Shared`: guest folder for homework, media, drawings and anything the household wants to share on home Wi-Fi.
- **LAN-only security:** no router port forwarding; firewall rules limit SMB (TCP 445) and Immich (TCP 2283) to your home network (example: `192.168.1.0/24`); sleep/suspend disabled so the server stays available.

## Choose your platform

| Server computer | Guide |
| --- | --- |
| Linux (Debian/Ubuntu or Arch-based), including older Macs running Linux | [linux/README.md](linux/README.md) |
| macOS | [macos/README.md](macos/README.md) |
| Windows 10/11 | [windows/README.md](windows/README.md) |

When it is running, hand your family the simple [FAMILY-GUIDE.md](FAMILY-GUIDE.md).

## Security model

1. **Home network only.** The server is meant to be reached only by devices on your home Wi-Fi/LAN. Do **not** create port-forwarding rules on your router for ports 445 or 2283.
2. **Firewall restricts by source address.** SMB and Immich are allowed only from your local subnet (for example `192.168.1.0/24`).
3. **Docker cannot bypass the firewall on Linux.** Docker inserts its own iptables rules, which skip normal `ufw` input rules for published ports. The Linux script therefore also adds a `DOCKER-USER` chain rule that drops Immich traffic from outside the LAN.
4. **Bind to all interfaces, filter with the firewall.** The compose files publish Immich as `'2283:2283'`. Binding to one specific static IP can make Docker fail at boot if it starts before the network has that IP. The firewall, not the bind address, keeps access LAN-only.
5. **Passwords.** The private `Family` share uses a Samba login (`family`). Immich has its own accounts. The database password is random and stored only in a local `.env` file that is never committed.
6. **Stable address.** Reserve the server's IP address in your router's DHCP settings so phones and computers always find it at the same address.

## Hard-won gotchas handled

- Immich is published as `'2283:2283'` so it survives reboots even when Docker starts before Wi-Fi is connected.
- The Postgres data folder is set to owner `999:999` (`sudo chown -R 999:999 ...`) so the database container does not fail with `Permission denied`.
- Optional Linux fix for the Broadcom `wl` Wi-Fi driver used by many older Intel Macs and some laptops: [linux/optional-broadcom-wifi-fix/](linux/optional-broadcom-wifi-fix/).

## Backups

A home server replaces cloud photo storage, but it is still a single machine. Keep a second copy of `library/`, `family/` and `shared/` on an external drive or another backup location, and back up the Immich database periodically (see the [Immich backup docs](https://docs.immich.app/administration/backup-and-restore/)).

## Optional: remote access later

If you later want to reach photos away from home, the safest free options are a private mesh VPN such as [Tailscale](https://tailscale.com/) or a VPN server on your router, rather than opening ports. For whole-home privacy, a separate router that connects to a VPN service can put every device behind a VPN without changing the LAN-only setup of this server.

## License

[MIT](LICENSE)
