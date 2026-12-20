# Hackura Setup Kit — Linux x86_64 Support

Native **Linux x86_64** CLI launcher, prerequisite bootstrapper, and cross-platform PowerShell Core (`pwsh`) compatibility patch for the official **Hackura beta setup kit** ([bustinjon/RDX-ReverseEngineering-public](https://github.com/bustinjon/RDX-ReverseEngineering-public)).

- Windows `Hackura-Installer.cmd` and all app source files remain untouched.
- Zero proprietary material or credentials included — builds your copy directly from your own vehicle over USB, identical to Windows.
- Contributed by **Yeremi Rosa** (`@yeskoldj`).

---

## What is included in `linux/`

| File | Purpose |
|---|---|
| `hackura.sh` | Interactive + CLI Linux launcher with guarded auto-pipeline (`1.Check → 2.Compat → 3.Build → 4.Install`) and local checksum-verified toolchain bootstrapper (`./prereqs/`). |
| `hackura-t400c-linux-ps1.patch` | Minimal, zero-regression cross-platform PowerShell patch for `builder/Build-RdxUsbHelper.ps1`, `builder/Hackura-Builder.ps1`, and `installer/Hackura-Installer.ps1` (verified against `T400c`, leaves Windows behavior identical). |
| `README-LINUX.md` | This setup & troubleshooting guide. |

---

## Requirements

- Linux x86_64 with standard utilities (`bash`, `curl`, `tar`, `unzip`, `patch`, `sha256sum`, `sha1sum`).
- **No manual toolchain install required:** `./hackura.sh setup` detects any existing `pwsh`, JDK 17 (`JAVA_HOME`), or Android SDK (`ANDROID_HOME` / `~/Android/Sdk`), and offers to download and checksum-verify official Linux copies of anything missing locally into `./prereqs/` (nothing installed system-wide):
  - PowerShell 7.7.1 (SHA-256 verified)
  - Eclipse Temurin JDK 17.0.21.1+2 (SHA-256 verified)
  - Android Command-Line Tools (SHA-1 verified) + `platform-tools` (`adb`), `platforms;android-33`, and `build-tools;32.0.0`

---

## Quick Start (Linux)

### 1. Get the kit (on Wi-Fi)

**Ready-made Linux kit (easiest).** If `HackuraTesterKit-T400c-Linux.zip` is listed on the [Releases page](https://github.com/bustinjon/RDX-ReverseEngineering-public/releases/latest), download it and run setup. The launcher is included and the Linux patch is already applied:

```bash
unzip HackuraTesterKit-T400c-Linux.zip
cd HackuraTesterKit-T400c-Linux
chmod +x hackura.sh
./hackura.sh setup
```

**Or add Linux support to the standard kit.** Download `HackuraTesterKit-T400c.zip` from the same page, unzip it, and copy `linux/hackura.sh` and `linux/hackura-t400c-linux-ps1.patch` from this repository into the unzipped folder:

```bash
unzip HackuraTesterKit-T400c.zip -d HackuraKit
cp path/to/repo/linux/hackura.sh path/to/repo/linux/hackura-t400c-linux-ps1.patch HackuraKit/
cd HackuraKit
chmod +x hackura.sh
./hackura.sh setup
```

> With the standard kit, `hackura.sh` applies the patch automatically the first time you run an action such as `check`. It skips this if the kit already has Linux support.

> **Keep private:** never share your kit folder after using it. `owner-key/` holds your signing key, and `work/` and `installer/app/` hold material from your car.

### 2. Put the car in ADB mode

Car parked, engine/accessory on, **phone unplugged**:
1. Press and **HOLD** **Back + Home + Sideview** (side-panel button).
2. Select the **bottom option** in the diagnostic menu.
3. **HOLD** the three buttons again.
4. Select **USB Mode** (top-left) and switch **CARPLAY** to **ADB**.
5. Connect the laptop USB cable to the car's Android Auto / CarPlay USB data port.
6. Exit the diagnostic menu back to the car's Home screen. When **"Allow USB debugging?"** appears on the car screen, check **"Always allow from this computer"** and tap **OK**.

> Before installing, disable Honda's built-in Android Auto for your phone on the car (`Settings > Connections > Android Auto > your phone > Disable`).

### 3. Run (automatic guarded mode or step-by-step)

**Option A — Automatic guarded flow (recommended):**
```bash
./hackura.sh auto
```
Runs **Step 1 (Check car) → Step 2 (Compatibility MATCH) → Step 3 (Build from car) → Step 4 (Install)** in order. If any step fails—or if Compatibility does not report a full `MATCH`—it **exits immediately** with a non-zero exit code without touching the car. Step 4 still asks for your final confirmation before installing.

**Option B — Step-by-step or interactive menu:**
Run `./hackura.sh` with no arguments for the persistent interactive menu (stays open until `0) Exit`), or run each step individually:

```bash
./hackura.sh check      # 1. Confirm ADB connection to the head unit (read-only)
./hackura.sh compat     # 2. Check compatibility — STOP and send report if not MATCH (read-only)
./hackura.sh build      # 3. Pull car material (read-only) and build your local APK
./hackura.sh install    # 4. Install Hackura and configure permissions/accessibility
```

### 4. Finish on the car
1. Unplug the laptop and **switch `USB Mode` back from `ADB` to `CARPLAY`**.
2. Swipe left-to-right on the car Home screen to **All apps**, find **Hackura**, and add it to the home screen.
3. **Power the car off, then back on.**
4. When Honda shows its **"Non authorized"** warning, tap **Dismiss** (**never** tap *"Remove all"*).
5. Plug your phone in via USB; in Hackura, hold the side-panel button → **Phone & devices** → **Make main phone**.

---

## All Commands

```bash
./hackura.sh                               # Interactive menu (stays open until Exit)
./hackura.sh auto [opts]                   # Guarded pipeline: 1.Check -> 2.Compat -> 3.Build -> 4.Install
./hackura.sh setup                         # Check/download verified Linux prerequisites into ./prereqs/
./hackura.sh check                         # Check car connection and current state
./hackura.sh compat                        # Run read-only compatibility check (saves installer/reports/)
./hackura.sh build                         # Pull from car and build local APK
./hackura.sh install [opts]                # Install or update staged APK on the car
./hackura.sh uninstall [opts]              # Remove Hackura and restore Wi-Fi/accessibility settings
./hackura.sh uninstall -SaveLogs           # Copy car logs before uninstalling
./hackura.sh uninstall -ReturnToStock      # Uninstall and clear Honda's "Non authorized" warning history
./hackura.sh logs                          # Copy Hackura car logs to installer/car-logs/
./hackura.sh devices                       # List phones seen by the car
./hackura.sh rename <SERIAL> "<Name>"      # Rename a device on the car
```

> **Before uninstalling:** turn **Wireless Android Auto OFF** in Hackura settings on the car first so it can restore the car's Wi-Fi cleanly.

---

## Linux Troubleshooting

### `adb` shows `no permissions`
Add a udev rule for the Denso/Honda head unit (`076d:0520`) and reload udev:
```bash
echo 'SUBSYSTEM=="usb", ATTR{idVendor}=="076d", MODE="0666", GROUP="plugdev"' | sudo tee /etc/udev/rules.d/51-hackura-rdx.rules
sudo udevadm control --reload-rules && sudo udevadm trigger
```
Then unplug and replug the USB cable.

### `adb` shows `unauthorized`
Exit the diagnostic menu back to the car's Home screen so the **"Allow USB debugging?"** prompt is visible, check **"Always allow from this computer"**, and tap **OK**. Make sure you are plugged into the Android Auto / CarPlay USB data port (not a charge-only port).

---

## Credits

- **Hackura** — [bustinjon / RDX-ReverseEngineering-public](https://github.com/bustinjon/RDX-ReverseEngineering-public)
- **Linux port, CLI launcher, and PowerShell Core compatibility** — Yeremi Rosa (`@yeskoldj`)
