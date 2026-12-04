# Installing Tunes

Tunes isn't on the App Store, so you install it with **SideStore**: a free app that installs other apps using your own Apple Account.

**The short version**

1. Set up SideStore. You do this once, with a computer. It takes about 30 minutes.
2. Download `Tunes.ipa` on your iPhone and install it in SideStore. This takes 2 minutes.
3. Refresh it in SideStore every few days.

**What you need**

- An iPhone on **iOS 17 or newer**, with a passcode
- An **Apple Account** (the one you already use is fine)
- **Wi-Fi**
- A **computer and a USB cable**, only for the first setup. Windows, Mac, Linux and Chromebook all work.

You don't need a GitHub account. GitHub only hosts the app file.

---

## Step 1: Set up SideStore (one time)

SideStore has its own guide with screenshots at **[docs.sidestore.io](https://docs.sidestore.io)**. If something below looks different on your screen, go with theirs.

### On your iPhone

1. Install **LocalDevVPN** from the App Store. Open it, tap **Connect**, and allow the VPN if asked.

   > It isn't a normal VPN and your traffic doesn't go anywhere. It only lets SideStore install apps on the phone, so it only needs to be on while you install or refresh.

### On your computer

2. Download **iloader** from **[iloader.app](https://iloader.app)** or **[its GitHub page](https://github.com/nab138/iloader/releases)**. Those are the only official places to get it.
   - **Windows:** install **iTunes** first. The version from Apple's website works best.
   - **Linux or Chromebook:** follow the extra steps in SideStore's guide.
3. Plug your iPhone into the computer. If the phone asks, tap **Trust**.
4. Open iloader, sign in with your Apple Account (the password is case-sensitive), pick your iPhone and click **Install SideStore (Stable)**.

### Back on your iPhone

5. Open **Settings → General → VPN & Device Management**. Tap your Apple Account under *Developer App*, then tap **Trust**.
6. Open **Settings → Privacy & Security → Developer Mode** and turn it on. The phone restarts.
7. Connect **LocalDevVPN**, open **SideStore** and sign in with the same Apple Account.
8. Go to **My Apps** and tap the **7 DAYS** button next to SideStore. Accept if it asks about a certificate. If the app closes, that's normal and means it worked.

SideStore is ready. You won't need the computer again.

## Step 2: Install Tunes

1. On your iPhone, open the **[latest release](https://github.com/MathiasTA/Tunes/releases/latest)** and tap **Tunes.ipa** under *Assets* to download it.
2. Connect **LocalDevVPN**. Open **SideStore → My Apps**, tap **+** and pick **Tunes.ipa** from your Downloads.

Tunes is now on your Home Screen.

## Step 3: Refresh every 7 days

Apps installed with a free Apple Account stop opening after 7 days unless you refresh them. Connect LocalDevVPN, open **SideStore → My Apps** and tap **Refresh All**. Doing it every few days is plenty.

If you forget, Tunes just won't open until you refresh it. Your music, playlists and stats are all still there.

A free Apple Account can have **3 sideloaded apps** at a time, and SideStore counts as one of them.

## Updating Tunes

Download the newest **Tunes.ipa** from the [latest release](https://github.com/MathiasTA/Tunes/releases/latest) and install it with **+** in SideStore, just like the first time. It replaces the old version and keeps your downloads, playlists and stats.

You can see which version you have in Tunes under **Settings → About**.

---

## If something goes wrong

| Problem | What to do |
|---|---|
| SideStore can't connect to the device | Check that LocalDevVPN says **Connected** and that you're on Wi-Fi. |
| SideStore keeps saying the VPN isn't on, even though it is | Restart the iPhone, connect LocalDevVPN again, then try once more. If it still fails, make a new pairing file with iloader (see below). |
| "Untrusted Developer" | **Settings → General → VPN & Device Management** → your Apple Account → **Trust**. |
| There's no Developer Mode setting | It only shows up after SideStore has been installed from the computer (step 4). |
| Tunes won't open | It needs a refresh. See step 3. |
| SideStore asks for a pairing file | This can happen after an iOS update. Use iloader's pairing file option on a computer, or see the "Pairing file" page in SideStore's guide. |
| iloader doesn't see the iPhone | Unlock the phone, tap **Trust**, and try another cable or USB port. On Windows, check that iTunes is installed. |
| "Maximum number of apps" | A free Apple Account allows 3 sideloaded apps. Remove one you don't use in SideStore. |

For anything else about SideStore or iloader, see **[docs.sidestore.io](https://docs.sidestore.io)**.

---

### Building it yourself (optional)

Fork this repository, turn on Actions and run **Build IPA**. Your fork's Releases page then gets its own `Tunes.ipa`. You don't need a Mac.
