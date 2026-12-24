# Home Family Server

**Start here if you have never run your own server before.** This guide walks you through everything from zero.

## What is this?

This turns a spare computer in your home into your family's own **private photo backup and file server**:

- **Photos and videos:** [Immich](https://immich.app/) automatically backs up photos and videos from everyone's phones, like iCloud Photos or Google Photos, but they are stored on your own computer at home. **Free, no monthly fees, no cloud company.**
- **Shared folders:** two folders that everyone at home can open from their phone or computer:
  - **Family**: private, needs a password.
  - **Shared**: homework, drawings, movies, anything the household wants to share. No password needed.
- **Stays on your home Wi-Fi:** nothing is opened to the internet. Only devices connected to your home network can reach it.

Everything used here is free and open source.

## What you need

- [ ] A **spare computer** that can stay powered on: an old PC, laptop, Mac, or a Mac running Linux.
- [ ] **Home Wi-Fi or Ethernet** (a network cable is the most reliable, but Wi-Fi works).
- [ ] Enough **disk space** for your family's photos (for example, a 256 GB drive holds a lot of phone photos).
- [ ] **15–30 minutes** for a first-time setup.
- [ ] Access to your **router's admin page** is helpful (to keep the server's address from changing), but not required to start.

## Start Here: 5 steps

### Step 1: Pick your spare computer and find its address

Every device on your home network has a **local IP address**, a number like `192.168.1.50`. Your phones will use this number to find the server. In these guides it is written as `<SERVER_IP>`.

Find the server computer's local IP address:

| Computer | How to find its local IP address |
| --- | --- |
| Linux | Open a terminal and run `hostname -I` (the first number is usually the one). |
| Mac | **System Settings → Network → Wi-Fi (or Ethernet) → Details… → TCP/IP → IP Address**. Or in Terminal: `ipconfig getifaddr en0` |
| Windows | Open **Command Prompt** and run `ipconfig`. Look for **IPv4 Address**. |

**Find your home network range (subnet).** Take the IP address and replace the last number with `0/24`:

- Server IP `192.168.1.50` → home network range `192.168.1.0/24`
- Server IP `192.168.0.23` → home network range `192.168.0.0/24`
- Server IP `10.0.0.15` → home network range `10.0.0.0/24`

Write both down. You will need them during setup.

> **Tip:** Make the server's address permanent so it never changes. The easiest way is a **DHCP reservation** in your router's admin page (often called "Address Reservation" or "Static Lease"). Each OS guide explains this.

### Step 2: Follow the setup guide for your computer

| Your spare computer runs… | Open this guide |
| --- | --- |
| Linux (Ubuntu, Debian, Arch, or a Mac with Linux installed) | [linux/README.md](linux/README.md) |
| macOS | [macos/README.md](macos/README.md) |
| Windows 10 or 11 | [windows/README.md](windows/README.md) |

Each guide installs Immich, creates the two shared folders, sets the firewall so only your home network can connect, and stops the computer from going to sleep.

### Step 3: Check that it is running

On any phone or computer connected to your home Wi-Fi, open this in a **web browser**:

```
http://<SERVER_IP>:2283/api/server/ping
```

You should see:

```
{"res":"pong"}
```

If you see that, Immich is running. If not, see [Troubleshooting](#troubleshooting) below.

### Step 4: Create your Admin account (in a web browser!)

> **Important:** Immich has **no default username or password**. The **Immich phone app only shows a sign-in screen**; there is no "Getting Started" button in the app. You must create the first account in a web browser.

1. On a computer or phone on your home Wi-Fi, open **Safari, Chrome, Edge, or Firefox**.
2. Go to `http://<SERVER_IP>:2283`
3. Click **Getting Started**.
4. Enter your email, your name, and a password. This first account is the **Admin** account.
5. Sign in, click your profile picture (top right) → **Administration → Users → Create User**, and create a separate account for each family member. This keeps everyone's photos in their own library.
6. Write down each person's email and password somewhere safe so you can give it to them.

### Step 5: Set up the family's phones and folders

Open **[FAMILY-GUIDE.md](FAMILY-GUIDE.md)**, replace `<SERVER_IP>` with your server's address, and share it with your family (text or print it). It explains, step by step:

- Turning on **automatic photo backup** in the Immich app.
- Opening the **Shared** and **Family** folders from iPhone/iPad, Android, Mac, and Windows.

## Quick Glossary for Beginners

| Word | What it means |
| --- | --- |
| **Local IP address** | The number that identifies a device on your home network, like `192.168.1.50`. It only works inside your home. |
| **Subnet (network range)** | The group of addresses your home network uses, written like `192.168.1.0/24`. The firewall uses it to allow only devices at home. |
| **Static IP / DHCP reservation** | A way to make sure the server always gets the same local IP address. A DHCP reservation is set in your router and is the easiest option. |
| **SMB share** | A shared folder on a network, the same kind of folder Windows "network drives" use. Macs, iPhones, and Android can open SMB shares too. |
| **Docker** | A free tool that runs apps like Immich in neat, separate "containers" so they are easy to install and update. |
| **Firewall** | A built-in guard that decides which connections are allowed into the computer. |
| **Terminal / PowerShell** | A window where you type commands. Copy a command exactly, paste it, and press Enter. |

## Security: how it stays private

1. **Home network only.** Do **not** add port-forwarding rules on your router for ports 445 (file sharing) or 2283 (Immich).
2. **Firewall limits by address.** File sharing and Immich are only allowed from your home network range (for example `192.168.1.0/24`).
3. **Docker can't sneak past the Linux firewall.** Docker adds its own firewall rules that skip normal `ufw` rules. The Linux setup adds an extra rule in Docker's `DOCKER-USER` chain that blocks Immich connections from outside your home network. That rule only checks **new** connections (`--ctstate NEW`), so replies from Immich back to your devices are not blocked.
4. **Works after restarts.** Immich is published as `'2283:2283'` (all network connections) instead of one fixed IP address. If Immich were tied to one IP, Docker could fail at startup on Wi-Fi computers with "cannot assign requested address" when it starts before Wi-Fi gets its address. The firewall, not the address, keeps it home-only.
5. **Passwords.** The private `Family` folder uses the login name `family` and a password you choose. Each person has their own Immich account.

## Troubleshooting

- **A phone can't connect.**
  - Make sure the phone is on the **same home Wi-Fi** as the server, not cellular data and not a **Guest Wi-Fi** network.
  - **Turn off any VPN** on the phone (including iCloud Private Relay if it causes trouble) and try again.
  - Check that you typed the address exactly, including `http://` and `:2283`.
- **Quick health check.** Open `http://<SERVER_IP>:2283/api/server/ping` in a browser. It should show `{"res":"pong"}`.
- **The Immich app says it can't connect or won't accept the login.** Create the Admin account in a **web browser** first (Step 4). The app cannot create the first account.
- **Linux: Immich stopped responding after changing firewall rules.** Always reload the firewall and then restart Docker, in this order:
  ``` bash
  sudo ufw reload && sudo systemctl restart docker
  ```
  Then check the Immich blocking rule only matches new connections:
  ``` bash
  sudo iptables -S DOCKER-USER
  ```
  The line for port 2283 should include `--ctstate NEW`.
- **iPhone/iPad Files app shows an error when connecting to a folder.** In the server address box, enter just `smb://<SERVER_IP>` without `/Shared` or `/Family` at the end, connect, and then tap the folder you want.
- **More help:** each OS guide has its own troubleshooting section: [Linux](linux/README.md#troubleshooting), [macOS](macos/README.md), [Windows](windows/README.md).

## Backups

Your home server replaces cloud photo storage, but it is still one machine. Keep a second copy of the photos (the `library` folder) and the shared folders on an external drive or another backup location. See the [Immich backup docs](https://docs.immich.app/administration/backup-and-restore/).

## Optional extras for Linux

- [Broadcom Wi-Fi stability fix](linux/optional-broadcom-wifi-fix/): for older Macs or laptops running Linux with Broadcom Wi-Fi.
- [Proton VPN auto-reconnect helper](linux/optional-protonvpn-autoconnect/): reconnects Proton VPN automatically after reboots or Wi-Fi drops.

## Optional: access from outside the home, or whole-home VPN

If you later want to see photos while away from home, use a private VPN such as [Tailscale](https://tailscale.com/) or your router's built-in VPN, rather than opening ports. For whole-home privacy, a separate router that connects to a VPN service can protect every device without changing this LAN-only setup.

## License

[MIT](LICENSE)
