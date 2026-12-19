# Windows setup (Windows 10/11)

Turn a spare Windows PC or laptop into the family server using Docker Desktop (WSL2) for Immich, and built-in Windows file sharing for the two SMB folders.

## 1. Install Docker Desktop with WSL2

1. Open **PowerShell as Administrator** and install WSL2:
   ```powershell
   wsl --install
   ```
   Restart if asked.
2. Install [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop/), start it, and in **Settings → General** make sure **Use the WSL 2 based engine** is enabled. Also enable **Start Docker Desktop when you sign in**.
3. Check in PowerShell:
   ```powershell
   docker compose version
   ```

For a headless server PC, you can enable automatic sign-in so Docker starts after a reboot. Only do this if the PC is physically secure.

## 2. Start Immich

In PowerShell:

```powershell
git clone https://github.com/<your-github-username>/home-family-server.git
cd home-family-server\windows
mkdir library, postgres, cache
Copy-Item .env.example .env
notepad .env
```

In Notepad, replace `CHANGE_ME_STRONG_PASSWORD` with a long random password (letters and numbers only), save, then:

```powershell
docker compose up -d
curl.exe http://localhost:2283/api/server/ping     # should print {"res":"pong"}
```

The compose file publishes Immich as `'2283:2283'` so it starts even if the network is not ready yet. Photos are stored in the `library` folder next to the compose file. To store photos on another drive, set `UPLOAD_LOCATION` in `.env` (for example `D:/HomeServer/library`), but keep the database (`DB_DATA_LOCATION`) on a local NTFS drive.

## 3. Share the two folders (SMB)

Open **PowerShell as Administrator**:

```powershell
# Create folders and a "family" account for the private share
New-Item -ItemType Directory -Force C:\HomeServer\Family, C:\HomeServer\Shared
$pw = Read-Host "Choose a password for the 'family' account" -AsSecureString
New-LocalUser -Name family -Password $pw -PasswordNeverExpires -UserMayNotChangePassword

# Private Family share: only the "family" account (and Administrators)
New-SmbShare -Name Family -Path C:\HomeServer\Family -FullAccess family, Administrators
icacls C:\HomeServer\Family /inheritance:r /grant:r "family:(OI)(CI)F" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"

# Shared folder: Everyone can read and write
New-SmbShare -Name Shared -Path C:\HomeServer\Shared -FullAccess Everyone
icacls C:\HomeServer\Shared /grant "Everyone:(OI)(CI)M"

Get-SmbShare Family, Shared
```

Notes:
- The PC must use a **Private** network profile for home networks: **Settings → Network & internet → (your network) → Network profile type → Private**.
- Modern Windows and phones/Macs do not allow password-less guest SMB by default. The simplest reliable setup is to let family members sign in to **Shared** with the same `family` account (give it access with ` Grant-SmbShareAccess -Name Shared -AccountName family -AccessRight Full `). Enabling insecure guest logons is not recommended.
- Windows Home editions support SMB sharing; if `New-SmbShare` is unavailable, right-click the folder → **Properties → Sharing → Advanced Sharing**.

## 4. Firewall: LAN only

In **PowerShell as Administrator**, from the `windows` folder:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\configure-firewall.ps1 -LanSubnet 192.168.1.0/24
```

This allows TCP 445 (SMB) and TCP 2283 (Immich) only from your home subnet and blocks them from every other address. If Windows shows a Docker prompt asking to allow network access, allow it on **Private** networks only.

## 5. Keep the PC awake

In **PowerShell as Administrator**:

```powershell
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
```

On a laptop, also set **Settings → System → Power → Lid, power & sleep** so closing the lid does nothing while plugged in. Set Windows Update active hours so updates don't restart the PC while the family is using it.

## 6. Give the PC a stable address

Open your router's admin page and add a **DHCP reservation** for the PC so it always gets the same address, for example `192.168.1.50`. Find the current address with ` ipconfig ` (IPv4 Address).

## 7. Connect the family

Open `http://<SERVER_IP>:2283` in a browser and create the Immich admin account. Then share [FAMILY-GUIDE.md](../FAMILY-GUIDE.md) with your family.

## Updating Immich

```powershell
cd home-family-server\windows
docker compose pull
docker compose up -d
```

Check the [Immich release notes](https://github.com/immich-app/immich/releases) before major upgrades.
