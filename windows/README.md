# Windows setup (Windows 10 or 11)

**New to this? Read the [Start Here roadmap](../README.md#start-here-5-steps) first.** It explains how to find your PC's IP address and home network range.

This turns a spare Windows PC or laptop into the family server. Immich runs inside **Docker Desktop** (which uses WSL2), and the two shared folders use Windows' built-in file sharing.

## Before you start

- Know your PC's **local IP address**: open **Command Prompt**, run `ipconfig`, and look for **IPv4 Address**. For example `192.168.1.50`.
- Know your **home network range**, for example `192.168.1.0/24`.
- **How to open PowerShell as Administrator:** right-click the **Start** button and choose **Terminal (Admin)** or **Windows PowerShell (Admin)**. Click **Yes** if asked.

## Step 1: Install Docker Desktop with WSL2

1. Open **PowerShell as Administrator** and run:
   ```powershell
   wsl --install
   ```
   Restart the PC if asked.
2. Download and install [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop/), then start it.
3. In Docker Desktop **Settings → General**, make sure **Use the WSL 2 based engine** is on. Also turn on **Start Docker Desktop when you sign in**.
4. In PowerShell, check it works:
   ```powershell
   docker compose version
   ```

## Step 2: Download the files and start Immich

In PowerShell:

```powershell
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server\windows
mkdir library, postgres, cache
Copy-Item .env.example .env
notepad .env
```

No git? On the repository page click **Code → Download ZIP**, unzip it, and open PowerShell in the `windows` folder.

In Notepad, replace `CHANGE_ME_STRONG_PASSWORD` with a long random password (letters and numbers only), then save and close. Then:

```powershell
docker compose up -d
curl.exe http://localhost:2283/api/server/ping
```

The last command should print `{"res":"pong"}`. The first start downloads Immich and can take several minutes.

**Good to know:**
- The setup file publishes Immich as `'2283:2283'`. Don't change it to `<SERVER_IP>:2283:2283`; on Wi-Fi that can fail at startup with "cannot assign requested address" if Docker starts before Wi-Fi has its address.
- Photos are stored in the `library` folder. To use another drive, set `UPLOAD_LOCATION` in `.env` (for example `D:/HomeServer/library`), but keep the database (`DB_DATA_LOCATION`) on a local NTFS drive.

## Step 3: Create the two shared folders

Make sure your home network is set as **Private**: **Settings → Network & internet → (your network) → Network profile type → Private**.

Open **PowerShell as Administrator** and paste:

```powershell
# Create folders and a "family" account for the private share
New-Item -ItemType Directory -Force C:\HomeServer\Family, C:\HomeServer\Shared
$pw = Read-Host "Choose a password for the 'family' account" -AsSecureString
New-LocalUser -Name family -Password $pw -PasswordNeverExpires -UserMayNotChangePassword

# Private Family share: only the "family" account (and Administrators)
New-SmbShare -Name Family -Path C:\HomeServer\Family -FullAccess family, Administrators
icacls C:\HomeServer\Family /inheritance:r /grant:r "family:(OI)(CI)F" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"

# Shared folder
New-SmbShare -Name Shared -Path C:\HomeServer\Shared -FullAccess Everyone
icacls C:\HomeServer\Shared /grant "Everyone:(OI)(CI)M"

Get-SmbShare Family, Shared
```

Write down the `family` password.

**Note about guest access:** modern Windows, phones, and Macs do not allow password-less "guest" connections by default. The simplest reliable setup is for family members to sign in to **Shared** with the `family` account too. Allow it with:

```powershell
Grant-SmbShareAccess -Name Shared -AccountName family -AccessRight Full
```

If `New-SmbShare` is not available (some Windows Home editions), right-click the folder → **Properties → Sharing → Advanced Sharing** instead.

## Step 4: Firewall: home network only

In **PowerShell as Administrator**, go to the `windows` folder and run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\configure-firewall.ps1 -LanSubnet 192.168.1.0/24
```

Use your own home network range if it is different. This allows file sharing (TCP 445) and Immich (TCP 2283) only from your home network and blocks them from everywhere else. If Windows asks whether to allow Docker on the network, allow it on **Private** networks only.

Never add port forwarding on your router for ports 445 or 2283.

## Step 5: Keep the PC awake

In **PowerShell as Administrator**:

```powershell
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
```

On a laptop, also set the lid-close action to **Do nothing** while plugged in (**Control Panel → Power Options → Choose what closing the lid does**).

## Step 6: Give the PC a permanent address

Open your router's admin page and add a **DHCP reservation** for the PC so it always gets the same address, for example `192.168.1.50`.

## Step 7: Check it works

From a phone or another computer on your home Wi-Fi, open `http://<SERVER_IP>:2283/api/server/ping` in a web browser. You should see `{"res":"pong"}`.

## Step 8: Create your Admin account (web browser)

> Immich has **no default username or password**, and the **Immich phone app only has a sign-in screen**. Create the first account in a web browser.

1. In Edge or Chrome on your home Wi-Fi, open `http://<SERVER_IP>:2283`.
2. Click **Getting Started** and create the **Admin** account.
3. Go to **Administration → Users → Create User** to create an account for each family member.

## Step 9: Set up the family

Open [FAMILY-GUIDE.md](../FAMILY-GUIDE.md), replace `<SERVER_IP>` with your PC's address, and share it with your family.

## Troubleshooting

- **A phone can't connect:** make sure it is on the same home Wi-Fi (not cellular, not Guest Wi-Fi) and turn off any VPN on the phone. Check the PC's network is set to **Private**.
- **Immich isn't running:** make sure Docker Desktop is open, then run `docker compose up -d` in the `windows` folder. Check with `docker ps`.
- **Can't open a shared folder:** sign in with username `family` and its password.
- **iPhone Files app error:** connect to just `smb://<SERVER_IP>` without `/Shared` or `/Family` at the end, then tap the folder.

## Updating Immich

```powershell
cd home-family-server\windows
docker compose pull
docker compose up -d
```

Check the [Immich release notes](https://github.com/immich-app/immich/releases) before major upgrades.
