# macOS setup

**New to this? Read the [Start Here roadmap](../README.md#start-here-5-steps) first.** It explains how to find your Mac's IP address and home network range.

This turns a spare Mac (Intel or Apple silicon) into the family server. Immich runs inside **Docker Desktop** or **OrbStack**, and the two shared folders use the Mac's built-in **File Sharing**.

## Before you start

- Know your Mac's **local IP address**: **System Settings → Network → Wi-Fi (or Ethernet) → Details… → TCP/IP → IP Address**. For example `192.168.1.50`.
- Know your **home network range**, for example `192.168.1.0/24`.
- **How to open Terminal:** press `Command + Space`, type `Terminal`, and press Enter.

## Step 1: Install Docker

1. Download and install [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/) or [OrbStack](https://orbstack.dev/) (both free for personal use).
2. Open it once and wait until it says it is running.
3. In Terminal, check it works:
   ```bash
   docker compose version
   ```
   You should see a version number.
4. In the Docker app's settings, turn on **Start Docker Desktop when you log in**, so Immich comes back after a restart.

## Step 2: Download the files and start Immich

```bash
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server/macos
mkdir -p library postgres cache
cp .env.example .env
open -e .env
```

No git? On the repository page click **Code → Download ZIP**, unzip it, and in Terminal type `cd` followed by a space, drag the `macos` folder into the Terminal window, and press Enter.

In the text editor that opens, replace `CHANGE_ME_STRONG_PASSWORD` with a long random password (letters and numbers only), then save and close. To generate one:

```bash
openssl rand -hex 24
```

Now start Immich:

```bash
docker compose up -d
curl http://localhost:2283/api/server/ping
```

The last command should print `{"res":"pong"}`. The first start downloads Immich and can take several minutes.

**Good to know:**
- The setup file publishes Immich as `'2283:2283'`. Don't change it to `<SERVER_IP>:2283:2283`; on Wi-Fi that can fail at startup with "cannot assign requested address" if Docker starts before Wi-Fi has its address.
- Photos are stored in the `library` folder next to the setup file. To use an external drive, set `UPLOAD_LOCATION` in `.env` to that drive, but keep the database (`DB_DATA_LOCATION`) on the Mac's internal disk.
- If the database container keeps restarting with a permission error, run `sudo chown -R 999:999 postgres` in this folder.

## Step 3: Create the two shared folders

1. In Terminal:
   ```bash
   mkdir -p ~/HomeServer/Family ~/HomeServer/Shared
   ```
2. Open **System Settings → General → Sharing** and turn on **File Sharing**.
3. Click the **ⓘ** next to File Sharing. Click **+** under Shared Folders and add `Family` and `Shared`.
4. **Family (private):** select `Family`. Set your user to **Read & Write** and **Everyone** to **No Access**. To give the family one shared login, create a user named "family" in **System Settings → Users & Groups**, then add it to this folder with **Read & Write**.
5. **Shared:** select `Shared` and set **Everyone** to **Read & Write**.
6. Click **Options…**, make sure **Share files and folders using SMB** is on, and turn on the account(s) that may share files. Click **Done**.

## Step 4: Keep the Mac awake

```bash
sudo pmset -a sleep 0 disksleep 0
sudo pmset -a autorestart 1
```

On a MacBook, keep the lid open (closing the lid normally puts it to sleep), or connect power and an external display.

## Step 5: Turn on the firewall

1. Open **System Settings → Network → Firewall** and turn the firewall **on**.
2. Click **Options…** and make sure **File Sharing** and Docker/OrbStack are allowed to receive incoming connections.
3. The macOS firewall works per app, not per network. Your protection comes from your router (**never** forward ports 445 or 2283), your Wi-Fi password, and strong passwords for the Family folder and Immich accounts.

## Step 6: Give the Mac a permanent address

Open your router's admin page and add a **DHCP reservation** for the Mac so it always gets the same address, for example `192.168.1.50`.

## Step 7: Check it works

From a phone or another computer on your home Wi-Fi, open `http://<SERVER_IP>:2283/api/server/ping` in a web browser. You should see `{"res":"pong"}`.

## Step 8: Create your Admin account (web browser)

> Immich has **no default username or password**, and the **Immich phone app only has a sign-in screen**. Create the first account in a web browser.

1. In Safari or Chrome on your home Wi-Fi, open `http://<SERVER_IP>:2283`.
2. Click **Getting Started** and create the **Admin** account.
3. Go to **Administration → Users → Create User** to create an account for each family member.

## Step 9: Set up the family

Open [FAMILY-GUIDE.md](../FAMILY-GUIDE.md), replace `<SERVER_IP>` with your Mac's address, and share it with your family.

## Troubleshooting

- **A phone can't connect:** make sure it is on the same home Wi-Fi (not cellular, not Guest Wi-Fi) and turn off any VPN on the phone.
- **Immich isn't running:** make sure Docker Desktop/OrbStack is open, then run `docker compose up -d` in the `macos` folder. Check with `docker ps`.
- **iPhone Files app error:** connect to just `smb://<SERVER_IP>` without `/Shared` or `/Family` at the end, then tap the folder.

## Updating Immich

```bash
cd home-family-server/macos
docker compose pull
docker compose up -d
```

Check the [Immich release notes](https://github.com/immich-app/immich/releases) before major upgrades.
