# How to Use Our Home Photo & File Server

A simple guide for everyone in the family. It works when you are **at home on our Wi-Fi**. You only set up each device once. After that it stays saved.

**Our server's address:** `<SERVER_IP>`
*(It looks like `192.168.1.50`. If it still says `<SERVER_IP>`, ask the person who set up the server.)*

---

## Part 1: See Your Photos (first time on any device)

> There is **no default password**. You sign in with the email and password that were created for you. If you don't have an account yet, ask the person who set up the server.

1. Make sure you are connected to the **home Wi-Fi**.
2. Open a web browser (Safari, Chrome, etc.) and go to:
   `http://<SERVER_IP>:2283`
3. Sign in with your email and password.

---

## Part 2: Automatic Photo Backup on Your Phone

### iPhone or iPad

1. Download the free **Immich** app from the App Store.
2. Open it. For the server address, type `http://<SERVER_IP>:2283` and continue.
3. Sign in with **your** email and password.
4. Tap the **cloud icon** in the top-right corner.
5. Under **Backup Albums**, tap **Select** and choose **Recents** (or whichever albums you want backed up).
6. Turn on **Enable Backup**.
7. Turn on **Background Backup**. Leave **Wi-Fi only** turned on. **Only while charging** is optional.
8. Open the iPhone **Settings** app → **Apps** → **Immich**:
   - Set **Photos** to **Full Access**.
   - Turn on **Background App Refresh**.

### Android

1. Download the free **Immich** app from Google Play.
2. Open it, type `http://<SERVER_IP>:2283` as the server address, and sign in with your email and password.
3. Tap the **cloud icon** in the top-right corner.
4. Under **Backup Albums**, tap **Select** and choose **Camera** (or whichever albums you want backed up).
5. Turn on **Enable Backup** and **Background Backup**. Leave **Wi-Fi only** turned on.
6. If Android asks, allow Immich to access photos and to run in the background, and turn off battery optimization for Immich.

### First backup tip (everyone)

The very first backup can be thousands of photos. **Plug your phone in and leave the Immich app open on the screen** until the first big upload finishes. Phones slow down large uploads when the app is in the background. After that, new photos back up by themselves whenever you are home on Wi-Fi.

---

## Part 3: Shared Folders

There are two folders:

- **Shared**: homework, movies, drawings. Anyone at home can open it.
- **Family**: private family files. Needs the username `family` and the family password.

### On iPhone or iPad

1. Open the **Files** app.
2. Tap the **⋯** button (top corner), then tap **Connect to Server**.
3. In the server address box, type **only**:
   `smb://<SERVER_IP>`
   **Do not** add `/Shared` or `/Family` at the end. That can cause an error.
4. Choose how to connect:
   - For **Shared**: choose **Guest**.
   - For **Family**: choose **Registered User** and enter `family` and the family password.
5. Tap **Next**. Then tap **Shared** or **Family** to open that folder.

### On Android

1. Install a file manager app that can open network folders (SMB), such as **CX File Explorer** or **Solid Explorer**.
2. Add a new network location / remote connection and enter the server address: `<SERVER_IP>`
3. For **Shared**, choose anonymous/guest access. For **Family**, enter username `family` and the family password.
4. Open **Shared** or **Family**.

### On a Mac

1. Open **Finder**.
2. Press **Command + K**.
3. Type `smb://<SERVER_IP>` and click **Connect**.
4. Choose **Guest** (for Shared) or **Registered User** with `family` and the family password (for Family).
5. Pick **Shared** or **Family** from the list.

### On a Windows PC

1. Open **File Explorer**.
2. Click the address bar at the top and type:
   - Shared folder: `\\<SERVER_IP>\Shared`
   - Family folder: `\\<SERVER_IP>\Family`
3. If asked, sign in with username `family` and the family password.
4. Tip: right-click the folder and choose **Pin to Quick access** so it is always one click away.

---

## Having Trouble?

- **Can't connect?** Make sure you are on the **same home Wi-Fi**, not cellular data and not a Guest Wi-Fi network.
- **Still can't connect?** **Turn off any VPN** on your phone or computer and try again.
- **Check the server is awake:** open `http://<SERVER_IP>:2283/api/server/ping` in a web browser. It should show `{"res":"pong"}`.
- **iPhone/iPad Files app error?** Make sure you typed just `smb://<SERVER_IP>`, without `/Shared` or `/Family` at the end.
- **Immich app won't let you sign in?** Your account must be created first. Ask the person who set up the server.
- If it still doesn't work, ask the person who set up the server.
