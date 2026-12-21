<div align="center">

# Hackura

### Full‑screen Android Auto for Honda & Acura wide‑screen head units

*Fill the whole screen. Go wireless without a dongle. Point with your finger, not arrow keys.*

**🧪 Status: open beta — the build‑from‑your‑car setup kit is available below.**
Last updated 2026‑12‑18 · Not affiliated with Honda, Acura, or Google.

☕ **Like the project? [Support development on Ko‑fi](https://ko-fi.com/bustinjon)**

</div>

---

> **Hackura is in open beta — there's now a setup kit you can download and run.** It's still experimental, built and tested on a handful of real cars. Because the pieces that make this work live *inside your own car*, there's no one‑size app to hand out — instead the kit **builds your own copy from your own vehicle** and installs it (Windows PC + a USB cable). This page explains what it does, what it deliberately can't do, and how to try it — in plain language.

## Contents

- [What Hackura does](#what-hackura-does)
- [Everything the car already did still works](#everything-the-car-already-did-still-works)
- [What it can't do](#what-it-cant-do-locked-by-the-carmaker)
- [It runs on top, not inside](#it-runs-on-top-not-inside)
- [Where the project stands](#where-the-project-stands)
- [Can I try it on my car?](#can-i-try-it-on-my-car)
- [Good to know](#good-to-know)
- [For developers](#for-developers)
- [Contributors](#contributors)

---

## What Hackura does

Many Honda and Acura vehicles (roughly **2019–2021**, Android 5.1 head units) show Android Auto in a small box in the middle of a wide screen, with black bars down the sides, controlled only by the touchpad. Hackura is an experimental app that adds what the factory system doesn't.

| | Feature |
|---|---|
| 🖥️ | **Fills the whole widescreen.** Android Auto uses the entire display instead of the small centered box. *This is the core of what Hackura is for.* |
| 📶 | **Wireless Android Auto, hosted by the car.** The head unit itself hosts the connection over Wi‑Fi — no dongle, no root — so your phone stays in your pocket. Many of these cars have no wireless Android Auto at all from the factory. (Wired over USB works too.) |
| 👆 | **Finger‑tracking cursor** *(optional).* The stock touchpad only nudges a highlight around like arrow keys. Hackura can show a cursor that follows your **actual finger position**, so you point straight at what you want. Turn it off for stock behavior. |
| 🎛️ | **Remaps the car's buttons — including the steering wheel.** Physical controls map to the actions you choose, which the factory software won't let you do. |
| ✨ | **Covers the wireless warm‑up with its logo** *(optional).* For the first second of a wireless connection, while the Wi‑Fi link settles, Hackura shows its logo instead of the brief start‑up stutter, then hands off to full video. |
| 🔁 | **Comes back on its own** after an unplug or power‑off — no laptop needed. |

## Everything the car already did still works

Hackura draws **on top of** the car's system without taking it over, so the factory features keep working:

- Touchpad, physical selector, and Back button
- Reverse camera
- Bluetooth phone calls — answering, and the steering‑wheel call buttons
- Google Maps routes and turn‑by‑turn
- Navigation voice prompts (music ducks for them, then returns)
- Google Assistant — on‑screen mic and "Hey Google," even with the fan on high
- Console **Next / Previous** track buttons
- Day/night — the map follows the car's mode
- The on‑screen volume level as you adjust it

## What it can't do (locked by the carmaker)

Some things are reserved by the vehicle's own software and need system‑level permissions a normal app isn't allowed to have. Hackura **cannot**:

- Send the phone **vehicle speed or gear** information
- Switch the car's built‑in **microphone mode**

These aren't bugs — they're boundaries the car enforces, and Hackura deliberately stays inside them.

## It runs on top, not inside

Hackura does **not** replace or modify your car's built‑in Android Auto, or any factory software. It runs as an ordinary app that draws its screen as an **overlay on top** and talks to your phone itself. Nothing in the car is patched, and it isn't rooted — so turning Hackura off, or removing it, leaves the car exactly as it was.

---

## Where the project stands

Hackura is **experimental research**, built and car‑tested on real vehicles — across the Acura RDX (2019–2021) and TLX (2021–2023) line, owned and driven by different people. It's now in **open beta**: the **setup tool** is available (see below). Two things to keep in mind, honestly:

1. **It's still being tested.** Every change is flashed to a real car and checked one at a time. Compatibility across model years and firmware versions is still being worked out — which is exactly what the beta is for.
2. **There's no one‑size app — and there can't be.** Making Android Auto run this way depends on material that lives inside *your own car*. An app that already contained that material couldn't be handed out. So instead of a prebuilt app, the **setup kit** each owner runs once **builds their own copy from their own vehicle**. Nothing proprietary is shipped or shared.

Newer builds and findings are announced here as testing continues.

## Can I try it on my car?

**Yes — it's in open beta.** Here's how it works.

### Download
➡️ **[Get the latest kit from the Releases page](https://github.com/bustinjon/RDX-ReverseEngineering-public/releases/latest)** — the current build is **T400c** (`HackuraTesterKit-T400c.zip`). The kit is **scrub‑clean**: no credentials and no car‑specific material. It builds your copy from *your* car.

### What you need
- A **Windows PC** (or **Linux x86_64** — see [`linux/README-LINUX.md`](linux/README-LINUX.md)) and a **USB‑A → USB‑C cable** (an ordinary phone cable) to connect the PC to the head unit.
- 10–15 minutes with the car parked and switched on.
- That's it — the kit fetches the one‑time build tools it needs on its own (no Android Studio setup required).

📖 **New to this? Follow the [illustrated setup guide in the wiki](https://github.com/bustinjon/RDX-ReverseEngineering-public/wiki)**, with photos and screenshots of each car menu. It was written by [jefflikesbagels](https://github.com/jefflikesbagels).

### Steps
1. Unzip the kit and run **`Hackura-Installer.cmd`**. On Linux, use [`hackura.sh`](linux/README-LINUX.md) instead.
2. Put the car in **ADB mode** and connect the laptop ([how to, with pictures](https://github.com/bustinjon/RDX-ReverseEngineering-public/wiki/Head-Unit)).
3. Click **Compatibility** first — it reads your head unit and installs nothing. If it reports a supported Gen1 head unit, continue.
4. Click **Build from car** — it reads the vehicle‑specific pieces from your own car over USB and builds your personal copy.
5. Click **Install / Update** and follow the prompts.
6. Switch the car's USB mode back to **CARPLAY**, then [set up your phone](https://github.com/bustinjon/RDX-ReverseEngineering-public/wiki/Post-Install-Setup).

A full step‑by‑step walkthrough (`USING-THE-INSTALLER.md`) is included inside the kit.

> ⚠️ **This is beta — expect rough edges.** If something misbehaves, the installer's **Copy car logs** (or the app's **Save logs**) produces a file you can share — that's what moves the project forward. The installer's **Uninstall** puts the car back to stock.

**What matters is the head unit, not the model year.** These cars use a Gen1 "D‑generation" touchpad head unit (Android 5.1.1, 1920×720). Any RDX or TLX on that same head unit should behave the same — which is exactly what the testing is confirming.

**✅ Confirmed working** — built, installed, and driven by testers:
- **Acura RDX 2019–2021**
- **Acura TLX 2021–2023**

All use the same Gen1 "D‑generation" head unit, and the vehicle‑specific piece has come out identical across cars — which is why it tracks the head unit, not the model year. **Other model years on this same head unit are welcome to test**; the Compatibility check (below) reads yours and tells you if it matches.

**🚫 Out of scope** — the refreshed **2022+ RDX / MDX** and the **2025+ MDX** already have full‑screen Android Auto built in (a newer head unit, or a different operating system), so they don't need Hackura and it won't run on them.

Not sure which head unit you have? The installer's **Compatibility check** reads it (installs nothing) and produces a report — that's the first step to adding your car to the list.

➡️ More detail: **[What works today](CURRENT-FINDINGS.md)** · **[Latest build & test plan](LATEST-TEST-PLAN.md)**

---

## Good to know

- **Honda shows a "Non‑authorized app" warning.** Because Hackura isn't signed by Honda, the head unit shows a *"Non‑authorized by Honda"* message — this is expected for any app the carmaker didn't sign, and it's harmless. Hackura dismisses it for you automatically. (Just never tap **"Remove all"** on that warning — that uninstalls Hackura.) If you ever want the message gone completely, the installer's **Uninstall** puts the car back to stock, and ticking **"Return to stock"** during uninstall also clears Honda's warning history so the message stops appearing — worth doing only if you don't plan to reinstall, since installing any app again brings the warning back. This hasn't been tested alongside an active **AcuraLink** subscription, but we have no reason to expect it interferes.

- **Nothing proprietary is redistributed.** Hackura's own code is ours — it contains no Honda or Google proprietary code. The handful of vehicle‑specific pieces it needs are read **from your own car over ADB** when you build your own copy; they come from the car you already own, and are never shipped or shared by the project. That's also why there can't be one shared download — your copy is built from your car.

- **You can send logs to help.** Hackura can **save a log on the car** that you hand to the developer to diagnose problems and improve compatibility (**Save logs** in the app, or **Copy car logs** in the installer). Right now, testing is focused on two things, and these logs are what move them forward:
  1. **Wireless Android Auto stability** — chasing occasional audio/video freezing.
  2. **Car compatibility** — confirming which vehicles work (see the list above).

- **Occasional wireless freeze?** A brief audio/video freeze on a wireless connection is a known wireless‑Android‑Auto quirk (it's the phone's Wi‑Fi power management, not the car). If it bothers you, these phone tweaks usually help — none are required: set **Android Auto** to **unrestricted battery**; turn off your phone's Wi‑Fi **"auto‑switch to mobile data" / Wi‑Fi assistant**; keep the car's **Bluetooth "Media audio" off** (phone calls stay on); and keep **Android Auto updated**. A proper car‑side fix is still being worked on — if it happens to you, a saved log helps (above).

---

## For developers

This repository is a **sanitized research snapshot** — the source, the findings, and the reasoning behind each change. The beta **setup kit** (on the [Releases page](https://github.com/bustinjon/RDX-ReverseEngineering-public/releases/latest)) builds and installs a working copy from your own car; the repo itself still contains **no** vendor libraries, protocol credentials, or prebuilt receiver — those are produced locally, from your vehicle.

- 📦 **[Beta setup kit (Releases)](https://github.com/bustinjon/RDX-ReverseEngineering-public/releases/latest)** — build & install from your own car (Windows)
- 🐧 **[Linux installer & guide](linux/README-LINUX.md)** — native Linux x86_64 CLI launcher & PowerShell Core compatibility patch (`hackura.sh`)
- 📖 **[Setup guide (wiki)](https://github.com/bustinjon/RDX-ReverseEngineering-public/wiki)** — illustrated install, settings and troubleshooting
- 🧭 **[START-HERE.md](START-HERE.md)** — a map of the whole repo
- 🔧 **[Porting to another car](PORTING.md)** — an honest rundown of what adapting it involves
- 📂 **Receiver source** — [`analysis/parallel-aa-receiver/`](analysis/parallel-aa-receiver/)
- ✅ **Portable host tests** (JDK 17, no car needed) — [`tools/car-test/`](tools/car-test/)

---

## Contributors

Thank you to the people helping build Hackura:

- **[Yeremi Rosa (@yeskoldj)](https://github.com/yeskoldj)** — the [Linux installer](linux/README-LINUX.md) · [support Yeremi on Ko‑fi ☕](https://ko-fi.com/yeskoldj)
- **[@jefflikesbagels](https://github.com/jefflikesbagels)** — the [illustrated setup guide](https://github.com/bustinjon/RDX-ReverseEngineering-public/wiki), including its photos and screenshots · [support Jeff on Ko‑fi ☕](https://ko-fi.com/jefflikesbagels)
- **Everyone testing on their own car** and sending back logs and reports

Want to help? Open an [issue](https://github.com/bustinjon/RDX-ReverseEngineering-public/issues) or a [pull request](https://github.com/bustinjon/RDX-ReverseEngineering-public/pulls).

## Support the project

Hackura is free, and it's built in spare time on real hardware. If it's useful to you, you can **[buy me a coffee on Ko‑fi ☕](https://ko-fi.com/bustinjon)** — completely optional, and it helps cover testing costs.

---

<div align="center">
<sub>Hackura is an independent research project. "Honda", "Acura", "Android Auto" and related marks belong to their respective owners.</sub>
</div>
