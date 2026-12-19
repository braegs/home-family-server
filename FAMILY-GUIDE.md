# How to Use Our Home Photo & File Server

Works when you are at home on our Wi-Fi. You only have to set up each device once. After that it stays saved.

Our server's address is: **`<SERVER_IP>`**
*(Ask the person who set up the server for this number. It looks like `192.168.1.50`.)*

---

## 1. Automatic Photo Backup (iPhone, iPad, Android)

1. Download the free **Immich** app from the App Store or Google Play.
2. Open it. For the server address, type: `http://<SERVER_IP>:2283`
3. Sign in with the email and password that were set up for you.
4. Turn on **automatic backup** (the cloud/backup option in the app).
5. That's it! Your photos back up by themselves whenever you are home on Wi-Fi.

To look at photos on a computer, open `http://<SERVER_IP>:2283` in a web browser and sign in.

---

## 2. Family & Shared Folders

There are two folders:

- **Shared**: homework, movies, drawings. No password needed.
- **Family**: private family files. Needs the username `family` and the family password.

### On iPhone or iPad
1. Open the **Files** app.
2. Tap the **⋯** button in the top corner, then tap **Connect to Server**.
3. Type one of these:
   - Shared folder: `smb://<SERVER_IP>/Shared`, then choose **Guest**.
   - Family folder: `smb://<SERVER_IP>/Family`, then choose **Registered User** and enter `family` and the family password.

### On a Windows PC
1. Open **File Explorer**.
2. Click the address bar at the top and type:
   - Shared folder: `\\<SERVER_IP>\Shared`
   - Family folder: `\\<SERVER_IP>\Family` (username `family` and the family password)
3. Tip: right-click the folder and choose **Pin to Quick access** so it is always one click away.

### On a Mac
1. Open **Finder**.
2. Press **Command + K**.
3. Type `smb://<SERVER_IP>/Shared` (or `smb://<SERVER_IP>/Family`) and click **Connect**.
4. Choose **Guest** for Shared, or **Registered User** with `family` and the family password for Family.

---

## Having trouble?

- Make sure you are on the **home Wi-Fi**, not cellular data or a different network.
- Check that you typed the address exactly, including `http://` or `smb://`.
- If it still doesn't work, ask the person who set up the server.
