# What works today — tested results

> **For a plain-language overview, start with the [README](README.md).** This page is the detailed, developer-facing record of what has actually been car-tested, each item with its limits. The dates below are when each observation was made; they are kept for the record. As of 2026-12-18 the project is in open beta, with the setup kit published on the [Releases page](https://github.com/bustinjon/RDX-ReverseEngineering-public/releases/latest). Some entries below are superseded by later builds: the Android-Auto-start restart loop and the audio start-up delay were fixed, configurable button mapping now reaches the **steering-wheel buttons** that a Nov 4 row lists as "not reachable," day/night now keeps tracking reliably across wireless reconnects, and an optional start-up logo now covers the first seconds of a wireless connection while the Wi-Fi link settles. See the [latest build and test plan](LATEST-TEST-PLAN.md).

## Compatibility confirmed

Hackura has now been built, installed and driven by testers across the **Acura RDX (2019–2021)** and **Acura TLX (2021–2023)** line, on cars owned by different people — including the primary development car (a 2021 RDX) and an independent tester's 2019 RDX (different phone). All use the same Gen1 "D‑generation" touchpad head unit (Android 5.1.1, 1920×720). The vehicle‑specific native library extracted from different cars came out **byte‑identical** — strong evidence the result tracks the head‑unit generation, not the model year. The refreshed **2022+ RDX/MDX** and **2025+ MDX** are out of scope (they already have full‑screen Android Auto built in).

## November 4–5, 2026

Current build: the working long-drive build plus seven car-tested changes (Maps focus, navigation voice, microphone, console track buttons, day/night, Home minimize / side-panel return, volume display). A ~25 min continuous drive on it had no drop-out. Details, hashes and limits: [current build, results and to-do](LATEST-TEST-PLAN.md).

| Area | Result on Nov 4 (receiver on screen) | Limits |
|---|---|---|
| Reverse camera | Normal camera view; AA returns afterwards | One car, parked test |
| Phone calls | Ring, answer on screen, wheel call controls, both directions | Carried by Bluetooth, not the receiver |
| Maps routes | Stay active; phone requests projected focus and receives it | — |
| Navigation voice | Prompts play in full; music ducks and returns | Fixed two receiver bugs (cleared queue on stop; internal duck reported as lost focus) |
| Assistant | On-screen mic and hotword work, also with the fan on high | No OEM mic-mode switch (privileged) |
| Console Next/Previous | One track per press; holds ignored | Long press also triggers the OEM fast-forward on its selected source |
| Steering-wheel Next/Previous and talk | Now work (later builds) | The raw OEM broadcast `autovcs.buttons_pressed` needs a system permission, so track buttons are handled through the OEM audio source and the talk button through the voice-focus path (opens Gemini) |
| Day/night | Map follows the car within ~5 s | Read-only call to the display-mode service |
| Replug | AA reconnects without the laptop | — |
| Volume level display | Works | From Android's open master-volume broadcast; the OEM amplifier broadcast is protected |
| Vehicle speed/gear signals | Not possible | Broadcasts require signature/system permissions |
| After power-off | "Start without laptop" brings the receiver and its accessibility back by itself | Needs a one-time ADB permission grant (done by the installer); car-tested working since Nov 7 |
| Return to AA after Home | Works | Home minimizes; the side-panel button returns; observed through the accessibility key filter |

## November 3 snapshot


Current source is the **Maps-only build**: the working long-drive build plus one navigation-focus method. See [build table, next test and to-do list](LATEST-TEST-PLAN.md).

| Area | Latest observation | Confidence and limits |
|---|---|---|
| Everyday use | The working long-drive build is used for real driving through a private Windows launcher: full-width picture, touchpad movement/select, audible media | Operator-reported, one car; multi-hour reliability not established |
| Diagnostics-menu failure | The combined media build was installed around a failure of the factory Diagnostics button shortcut. Rolling back, then adding runtime pieces one at a time (helper, auto-clicker, capture arming) passed each time | Original cause UNKNOWN; reinstall/power state may be confounding |
| Maps route cancellation | Static defect confirmed (always replied native focus); fix is in the Maps-only build | Route behavior with the fix not yet tested |
| Spotify compact playback row | Operator reports the **same failure in stock Android Auto** on this car | Shared phone/media-card focus behavior now the leading explanation over a receiver-only defect; not fully excluded |
| Ending a session | Unplugging the phone always ends the receiver session | Operator-confirmed; used as the safety stop in tests |
| Reverse camera, calls | **Not yet tried** with the receiver on screen. The OEM camera window is above our overlay in window policy, but the camera image is composited natively, so visibility is UNKNOWN. The OEM call card is in a status-bar window below our overlay | First item of the next session, parked |
| Track buttons, volume indicator, mic, reconnect | Investigated statically; several needed OEM permissions are signature/system-only | See the to-do table in the test plan |

## October 31 candidate (since rolled back)

Source candidate: **v6h-media-input-a**, original local APK SHA-256 `A2F4785466AD41E2459051A096B917881349EC2B64E06303D19F66DA38D4FB0F`. It passed offline checks; it was installed around the Diagnostics failure and then rolled back without a meaningful car evaluation of its new features. Its authenticated APK is not distributed; sanitized source is available for independent review/adaptation. Sanitized public builds need not reproduce the original container hash.

| Area | Latest observation / candidate change | Confidence and limits |
|---|---|---|
| Baseline video/input/audio | Earlier operator tests established useful video, movement, Select, Back and audible media | Target-specific observations, not production qualification |
| Spotify compact playback row | The row is reachable from startup app-grid focus via Right, but Down from its title/upper target fails; playlists/Maps navigation works | Root cause UNKNOWN. Candidate restores ordinary PageDown and factory-matching absolute pad mode without declaring arrow keys; this combination remains untested on hardware |
| Volume display | Adjustment worked while the OEM display was hidden; current overlay lies above the OEM volume dialog in inspected window policy | Candidate adds a noninteractive three-second display from actual OEM amplifier feedback, without altering volume or whole-window priority; delivery/rendering unverified |
| Physical Next/Previous | Observed vendor keys were not forwarded; stock code identifies seek-down/up semantics | Candidate handles known vendor signatures and standard media keys, with balanced release pairs and repeat/cancel suppression. Actual steering-wheel path and duplicate behavior require testing |
| Maps route cancellation | User reports the route ends after roughly30 seconds while AA/music continue | Installed old callback always replied native navigation focus1. Candidate preserves valid requested native1/projected2 and logs it; actual route retention still unverified |
| Untimed operation | A prepared untimed session survived beyond the previous short-test cutoff; manual log collection/cleanup completed | Not a multi-hour stability pass. Normal USB/lifecycle termination still applies |
| Offline validation |77 media/input/volume checks and10 navigation-focus requests pass; a negative control detects the original navigation-focus defect | Java tests do not simulate OEM broadcast/UI, actual JNI/native delivery, phone focus decisions or car behavior |

See the [current test plan](LATEST-TEST-PLAN.md). The detailed investigations behind these results — the diagnostics failure and rollback, the stock‑Spotify comparison, the navigation‑focus work and the candidate reports — are kept in the private research repository, along with the receiver native library, protocol material, original device logs and private captures.

## Historical bounded v5 test — October 30

Earlier tested helper: **v6h-pad-select-v5**, APK SHA-256 `98E6A0015F249960B7730F210FAFB46BDFDAFE7A31686478FD619A930C3831A4`. The following records that historical test; it does not establish a result for the current candidate.

| Area | Result and evidence | Limits |
|---|---|---|
| Video | Operator reported good geometry after active-area transformation; implementation is in VideoGeometry and AaOverlayService | Specific negotiated active area/display; another car must be measured |
| Input focus | Focusable video overlay receives hover/navigation input; operator reported movement | No general guarantee for other input stacks |
| Physical click | Ordinary touch DOWN/UP produces select key 23 DOWN/UP; nine paired native sends returned zero in the final test, and operator reported activation | One tested configuration; multi-finger/rotary behavior remains incomplete |
| Protocol audio | Focus gain requested, Android focus granted, wire state GAIN returned; AudioTrack initialized | Public STREAM_MUSIC path, not Honda's complete OEM focus manager |
| Media PCM | Final periodic counter: 1,000 received frames; 8,135,680 written bytes; two drops | Partial writes adjacent to playback stops; final totals not captured |
| Bluetooth isolation | Operator reported audible music both with Bluetooth Media audio on and off | Switch state operator-observed; phase transition timestamps not recorded; internal output route unknown |
| Cleanup | Independent watchdog completed; original accessibility settings matched; owned helper/capture/watchdog processes absent | Bounded helper test, not persistent deployment |

The final raw capture is retained privately. SHA-256: `925553B76FFEEC2171FC91F627BFA3497892CFDD0386CFBB726414DEF0F7C2B8`. The sanitized result is kept in the private research repository. These are bounded observations, not a claim that all Android Auto functions work.

## Discoveries useful for another car

1. Separate three questions: whether the USB connection survives, whether the protocol responds correctly, and whether the OEM UI/input/audio policy admits the receiver. A read timeout does not by itself identify the failed layer.
2. USB permission UI can be rejected by Diagnostics lock-task. Being physically connected through a diagnostics menu is not proof a permission prompt can appear. Qualify foreground and lock-task state before any test; use the normal Home/return UI.
3. Force-stopping Honda's projection service is not a durable ownership strategy when other factory components bind and restart it. In the tested configuration, the user's per-phone Android Auto disabled preference permitted cooperative helper operation. Do not assume that preference has identical semantics on another car.
4. A visible overlay can still leave input with the underlying Home window. Capture focus diagnostics and raw events rather than inferring routing from the image.
5. Hover movement and physical pad depression are separate event paths. Forward hover as pad movement; the tested physical press needed key-23 select transitions. An Enter-to-select key mapping alone did not fix it.
6. Protocol focus values differ from Android focus values. The previous stub always replied LOSS=3. The corrected configured path requests Android focus and reports protocol gain only when granted, with asynchronous replies outside the native incoming callback.
7. PCM reception and AudioTrack writes do not alone establish audible speakers. Combine timestamped counters with an audible test that isolates Bluetooth media while keeping the needed session connectivity.
8. Preserve complete evidence before disconnecting, and make cleanup independent of laptop connectivity. Never infer cleanup solely because the display returned Home.

The research milestone archive has its own authorization/status rules; this helper result does not automatically advance those milestones. Long-session reliability, microphone/voice, rotary controls and complete multitouch support are unresolved.
