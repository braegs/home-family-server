# macOS setup

Turn a spare Mac (Intel or Apple silicon) into the family server using Docker Desktop or OrbStack for Immich, and the built-in macOS File Sharing for the two SMB folders.

## 1. Install Docker

Install [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/) or [OrbStack](https://orbstack.dev/) (both free for personal use), open it once, and check:

```bash
docker compose version
```

In the Docker app's settings, turn on **Start Docker Desktop when you log in** so Immich comes back after a restart. For a headless server Mac, enable automatic login (System Settings → Users & Groups) so Docker starts after a reboot.

## 2. Start Immich

```bash
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server/macos
mkdir -p library postgres cache
cp .env.example .env
```

Open `.env` in a text editor and replace `CHANGE_ME_STRONG_PASSWORD` with a long random password (letters and numbers only). Generate one with:

```bash
openssl rand -hex 24
```

Then start Immich:

```bash
docker compose up -d
curl http://localhost:2283/api/server/ping     # should print {"res":"pong"}
```

The compose file publishes Immich as `'2283:2283'` so it starts even if the network is not ready yet. Photos are stored in `./library` next to the compose file. If you want them on an external drive, set `UPLOAD_LOCATION` in `.env` to that folder, but keep `DB_DATA_LOCATION` on the Mac's internal disk (databases on network or some external drives are not supported).

If the database container restarts with a permission error on the `postgres` folder, run ` sudo chown -R 999:999 postgres ` inside this folder.

## 3. Share the two folders (SMB)

1. Create the folders, for example in Terminal:
   ```bash
   mkdir -p ~/HomeServer/Family ~/HomeServer/Shared
   ```
2. Open **System Settings → General → Sharing** and turn on **File Sharing**.
3. Click the **ⓘ** next to File Sharing, click **+** under Shared Folders, and add `Family` and `Shared`.
4. **Family (private):** select `Family`. Under Users, set your own account to **Read & Write**, and set **Everyone** to **No Access**. Family members connect with a macOS user account and password (you can create a shared "family" user in System Settings → Users & Groups).
5. **Shared (guest):** select `Shared` and set **Everyone** to **Read & Write**. Then click **Options…**, turn on **Share files and folders using SMB**, and enable guest access for the accounts you want to allow.
6. Click **Done**.

## 4. Keep the Mac awake

```bash
sudo pmset -a sleep 0 disksleep 0
sudo pmset -a autorestart 1
```

On a MacBook, keep the lid open or connect power and an external display; closing the lid normally sleeps the Mac. ` caffeinate -s ` is an alternative while plugged in.

## 5. Firewall: LAN only

1. Open **System Settings → Network → Firewall** and turn the firewall **on**.
2. Click **Options…** and make sure File Sharing and Docker/OrbStack are allowed for incoming connections, and consider turning on **stealth mode**.
3. The macOS application firewall filters by app, not by network, so the key protections are: your home router (do **not** forward ports 445 or 2283), a strong Wi-Fi password, and strong passwords on the Family share and Immich accounts. If you want source-address filtering like Linux, you can add ` pf ` rules, but that is optional for a home network.

## 6. Give the Mac a stable address

Open your router's admin page and add a **DHCP reservation** for the Mac so it always gets the same address, for example `192.168.1.50`. Find the Mac's current address in System Settings → Network → (your connection) → Details → TCP/IP.

## 7. Connect the family

Open `http://<SERVER_IP>:2283` in a browser on the Mac and create the Immich admin account. Then share [FAMILY-GUIDE.md](../FAMILY-GUIDE.md) with your family.

## Updating Immich

```bash
cd home-family-server/macos
docker compose pull
docker compose up -d
```

Check the [Immich release notes](https://github.com/immich-app/immich/releases) before major upgrades.
