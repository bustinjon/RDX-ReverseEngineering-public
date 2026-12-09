<div align="center">

# Hackura

### Full‑screen Android Auto for Honda & Acura wide‑screen head units

*Fill the whole screen. Go wireless without a dongle. Point with your finger, not arrow keys.*

**🧪 Status: compatibility testing — there is no public installer yet.**
Last updated 2026‑12‑09 · Not affiliated with Honda, Acura, or Google.

</div>

---

> **You can't download and install Hackura today.** It's experimental research, built and tested on a single owner's own car. This page explains what it does, what it deliberately can't do, and where the project stands — in plain language.

## Contents

- [What Hackura does](#what-hackura-does)
- [Everything the car already did still works](#everything-the-car-already-did-still-works)
- [What it can't do](#what-it-cant-do-locked-by-the-carmaker)
- [It runs on top, not inside](#it-runs-on-top-not-inside)
- [Where the project stands](#where-the-project-stands)
- [Can I try it on my car?](#can-i-try-it-on-my-car)
- [For developers](#for-developers)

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

Hackura is **experimental research**, built and tested on one owner's own car. There is **no installer to download yet**, for two honest reasons:

1. **It's still being tested.** Every change is flashed to a real car and checked one at a time. Compatibility across model years and firmware versions hasn't been worked out yet.
2. **It can't ship as one app for everyone.** Making Android Auto run this way depends on material that lives inside *your own car*. An app that already contained that material couldn't be handed out. The plan is a **setup tool** each owner runs once to build their own copy from their own vehicle — and that tool isn't released yet either.

When something is ready for wider testing, it will be announced here.

## Can I try it on my car?

**Not yet** — there's nothing to install today, and whether it will work on your exact car is the whole point of the current compatibility‑testing phase.

Hackura has been built and tested on a single **Acura RDX** so far. The most likely candidates to also work are other wide‑screen Acura models of that era — notably the **Acura RDX** and **Acura TLX**, roughly **2019–2021** — because they use closely related head units. But "closely related" isn't "identical": small differences between models, years, and firmware can change the result, and none of those other cars has been tested yet.

➡️ More detail: **[What works today](CURRENT-FINDINGS.md)** · **[Latest build & test plan](LATEST-TEST-PLAN.md)**

---

## For developers

This repository is a **sanitized research snapshot** — the source, the findings, and the reasoning behind each change. It is **not** a packaged app and does **not** contain the working receiver, any installer, vendor libraries, or protocol credentials.

- 🧭 **[START-HERE.md](START-HERE.md)** — a map of the whole repo
- 🔧 **[Porting to another car](PORTING.md)** — an honest rundown of what adapting it involves
- 📂 **Receiver source** — [`analysis/parallel-aa-receiver/`](analysis/parallel-aa-receiver/)
- ✅ **Portable host tests** (JDK 17, no car needed) — [`tools/car-test/`](tools/car-test/)

---

<div align="center">
<sub>Hackura is an independent research project. "Honda", "Acura", "Android Auto" and related marks belong to their respective owners.</sub>
</div>
