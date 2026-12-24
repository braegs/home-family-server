# Linux setup (Ubuntu, Debian, or Arch-based)

**New to this? Read the [Start Here roadmap](../README.md#start-here-5-steps) first.** It explains how to find your server's IP address and home network range.

This guide works on a spare PC, laptop, mini PC, or an older Intel Mac with Linux installed. 4 GB of RAM or more is recommended, plus enough disk space for your family's photos.

On Linux, **one script does almost everything for you**.

## Before you start

Have these ready (see [Step 1 of the main README](../README.md#step-1-pick-your-spare-computer-and-find-its-address)):

- Your server's **local IP address**, for example `192.168.1.50`.
- Your **home network range**, for example `192.168.1.0/24`.

**How to open a terminal:** press the terminal icon in your apps, or on many systems press `Ctrl + Alt + T`.

## Step 1: Download the files

In a terminal:

```bash
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server/linux
```

No git? On the repository page, click the green **Code** button → **Download ZIP**, then unzip it and open a terminal in the `linux` folder.

## Step 2: Run the setup script

```bash
sudo bash setup-home-server.sh
```

It will ask for your password (nothing appears while you type it; that's normal), then:

1. **Home network subnet**: type your home network range (for example `192.168.1.0/24`) or press Enter to accept `192.168.1.0/24`.
2. **Server data folder**: press Enter to accept `/srv/home-server`.
3. **Family share password**: choose a password for the private **Family** folder. The login name is `family`. Write it down.

Wait until it says **Done**. The first run downloads Immich, which can take several minutes.

Prefer no questions? Run it like this (change the values to yours):

```bash
sudo LAN_SUBNET=192.168.1.0/24 SERVER_DIR=/srv/home-server bash setup-home-server.sh
```

### What the script does

1. Stops the computer from going to sleep, suspending, or hibernating.
2. Installs Samba (file sharing) and creates two shared folders:
   - **Family** → `/srv/home-server/family` (login `family` + your password)
   - **Shared** → `/srv/home-server/shared` (guest access, home network only)
   Samba also refuses connections from outside your home network.
3. Installs Docker, creates the Immich folders, makes sure the database folder is owned by Immich's database user (`999:999`), creates `/srv/home-server/immich/.env` with a random database password, and starts Immich.
4. Sets up the `ufw` firewall:
   - Allows file sharing (TCP 445) and Immich (TCP 2283) **only from your home network**.
   - Also allows forwarded Immich connections from your home network (`ufw route allow proto tcp from ... port 2283`).
   - Adds a rule to Docker's `DOCKER-USER` chain in `/etc/ufw/after.rules` so Docker cannot bypass the firewall. The rule includes `--ctstate NEW` so it only checks **new incoming** connections and does not block Immich's replies.
   - Reloads the firewall and **then restarts Docker**, so Docker's own forwarding rules stay active.
5. Checks everything and prints the addresses to use.

It is safe to run again: existing passwords, photos, and folders are kept. If an older version of this script created the firewall rule **without** `--ctstate NEW`, running it again upgrades that rule. Your original `/etc/samba/smb.conf` and `/etc/ufw/after.rules` are backed up the first time (`*.before-home-family-server`).

## Step 3: Give the server a permanent address

Open your router's admin page (often `http://192.168.1.1`) and add a **DHCP reservation** (sometimes called "Address Reservation" or "Static Lease") for the server, so it always gets the same address, for example `192.168.1.50`. You can also set a static IP on the Linux computer itself.

## Step 4: Check that it works

On the server:

```bash
curl http://localhost:2283/api/server/ping     # should print {"res":"pong"}
sudo docker ps                                  # all four Immich containers should be Up
sudo ufw status verbose                         # shows the LAN-only rules
sudo iptables -S DOCKER-USER                    # the 2283 rule should include --ctstate NEW
```

From a phone or another computer on your home Wi-Fi, open `http://<SERVER_IP>:2283/api/server/ping` in a web browser. You should see `{"res":"pong"}`.

## Step 5: Create your Admin account (web browser)

> Immich has **no default username or password**, and the **Immich phone app only has a sign-in screen**. Create the first account in a web browser.

1. In a web browser on your home Wi-Fi, open `http://<SERVER_IP>:2283`.
2. Click **Getting Started** and create the **Admin** account.
3. Go to **Administration → Users → Create User** to create an account for each family member.

## Step 6: Set up the family

Open [FAMILY-GUIDE.md](../FAMILY-GUIDE.md), replace `<SERVER_IP>` with your server's address, and share it with your family.

## Troubleshooting

- **Immich doesn't respond from phones or other computers.**
  - Make sure the device is on the same home Wi-Fi (not cellular, not Guest Wi-Fi) and any VPN on it is turned off.
  - Reload the firewall and restart Docker **in this order**:
    ```bash
    sudo ufw reload && sudo systemctl restart docker
    ```
  - Check the Docker rule only matches new connections:
    ```bash
    sudo iptables -S DOCKER-USER
    ```
    The line for port 2283 must contain `--ctstate NEW`. If it doesn't, run `sudo bash setup-home-server.sh` again.
- ** `immich_postgres` keeps restarting, and its log says `mkdir: cannot create directory '/var/lib/postgresql/data': Permission denied`**:
  ```bash
  sudo chown -R 999:999 /srv/home-server/immich/postgres
  cd /srv/home-server/immich && sudo docker compose up -d
  ```
- ** `immich_server` log says `getaddrinfo EAI_AGAIN database`**: the database container isn't running. Check `sudo docker logs --tail 30 immich_postgres`.
- **Immich doesn't start after a reboot**: wait a minute. If it still fails, run `cd /srv/home-server/immich && sudo docker compose up -d` and check `sudo docker ps -a`. The compose file uses `'2283:2283'`, so Immich does not depend on Wi-Fi already having its IP address at startup. Don't change it to `<SERVER_IP>:2283:2283`; on Wi-Fi machines that can fail at boot with "cannot assign requested address".
- **Wi-Fi keeps dropping on an older Mac or laptop with Broadcom Wi-Fi**: see [optional-broadcom-wifi-fix](optional-broadcom-wifi-fix/).

## Optional extras

- [optional-broadcom-wifi-fix](optional-broadcom-wifi-fix/): keeps Wi-Fi connected on older Macs or laptops that use the Broadcom `wl` driver.
- [optional-protonvpn-autoconnect](optional-protonvpn-autoconnect/): reconnects Proton VPN automatically after reboots or Wi-Fi drops.

## Updating Immich

```bash
cd /srv/home-server/immich
sudo docker compose pull
sudo docker compose up -d
```

Check the [Immich release notes](https://github.com/immich-app/immich/releases) before major upgrades.

## Reference files

- [docker-compose.yml](docker-compose.yml): Immich setup file (based on the official v4 release) using `'2283:2283'`.
- [.env.example](.env.example): settings template. The script creates the real `.env` with a random password.
- [smb.conf.example](smb.conf.example): Samba configuration for the two shared folders.
