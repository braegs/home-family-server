# Linux setup (Debian/Ubuntu or Arch-based)

Works on a spare PC, laptop, mini PC, or an older Intel Mac running Linux. Plan on at least 4 GB RAM and enough disk space for your family's photos.

## 1. Get the files

```bash
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server/linux
```

(No git? Download the ZIP from the repository page and unzip it.)

## 2. Run the setup script

```bash
sudo bash setup-home-server.sh
```

It asks for:
- **Home network subnet**: press Enter for `192.168.1.0/24`, or type yours (find it with ` ip -4 route `).
- **Server data folder**: press Enter for `/srv/home-server`.
- **Family share password**: choose a password for the private `Family` share (login name: `family`).

Or run it without prompts:

```bash
sudo LAN_SUBNET=192.168.1.0/24 SERVER_DIR=/srv/home-server bash setup-home-server.sh
```

### What the script does

1. Disables automatic sleep, suspend and hibernation.
2. Installs Samba and creates two shares:
   - `Family` → `/srv/home-server/family` (login `family` + password)
   - `Shared` → `/srv/home-server/shared` (guest, home network only)
   Samba itself also refuses connections from outside your subnet (`hosts allow`).
3. Installs Docker, creates the Immich folders, sets the Postgres folder owner to `999:999`, writes `/srv/home-server/immich/.env` with a random database password, and starts Immich.
4. Configures `ufw`: allows TCP 445 and TCP 2283 only from your subnet (and SSH from your subnet if SSH is installed), then enables the firewall. Adds a `DOCKER-USER` rule to `/etc/ufw/after.rules` so Docker cannot bypass `ufw` for port 2283.
5. Checks the services and prints the addresses to use.

It is safe to re-run: existing passwords, data and shares are kept. Existing `/etc/samba/smb.conf` and `/etc/ufw/after.rules` are backed up first (`*.before-home-family-server`).

## 3. Give the server a stable address

Either set a static IP on the server, or (easier) open your router's admin page and add a **DHCP reservation** for the server so it always gets the same address, for example `192.168.1.50`.

## 4. Check it

```bash
curl http://localhost:2283/api/server/ping     # should print {"res":"pong"}
sudo docker ps                                  # all four Immich containers Up/healthy
sudo ufw status verbose
sudo iptables -S DOCKER-USER                    # shows the 2283 LAN-only DROP rule
smbclient -L localhost -N                       # lists Shared (guest)
```

Then open `http://<SERVER_IP>:2283` in a browser and create the Immich admin account. Create accounts for family members under Administration → Users.

## Troubleshooting

- **` immich_postgres ` keeps restarting, log says ` mkdir: cannot create directory '/var/lib/postgresql/data': Permission denied `**
  ```bash
  sudo chown -R 999:999 /srv/home-server/immich/postgres
  cd /srv/home-server/immich && sudo docker compose up -d
  ```
- **` immich_server ` log says ` getaddrinfo EAI_AGAIN database `**: the database container is not running. Check ` sudo docker logs --tail 30 immich_postgres `.
- **Immich not reachable right after boot**: wait a minute. If it still fails, run ` cd /srv/home-server/immich && sudo docker compose up -d `. The compose file publishes `'2283:2283'` so a missing IP at boot is not the cause; check ` sudo docker ps -a `.
- **Wi-Fi keeps dropping on an older Mac or laptop with Broadcom Wi-Fi**: see [optional-broadcom-wifi-fix](optional-broadcom-wifi-fix/).

## Manual install / reference files

- [docker-compose.yml](docker-compose.yml): Immich compose file (based on the official v4 release) with `'2283:2283'`.
- [.env.example](.env.example): copy to `.env` and set a strong `DB_PASSWORD`.
- [smb.conf.example](smb.conf.example): Samba configuration for the two shares.
