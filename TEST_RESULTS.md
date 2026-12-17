# Mind The Van • local preview test report

18 December 2026, Karachi. **0.1.0 • cce4b4a**. First playable, still in development. All eight short Godot suites and five local browser scenarios passed. The half-hour test and two shorter windowed runs each missed one checkpoint. A full endurance pass remains outstanding.

## Reviewed packages

Both packages came from the clean source revision [cce4b4a6de0d7b53fca7f9f985bfe87d4120da39](https://github.com/MR-Shibi/mind-the-van/commit/cce4b4a6de0d7b53fca7f9f985bfe87d4120da39), before the documentation update. Both contain BUILD.txt and engine and font notices. Rebuilding may change compression timestamps and archive hashes.

|Package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|10,312,617|E14A4DDC9B3058BCAF829BD27A5E670DE3C2525FE4813E31655DA78C6E548A83|
|Mind The Van Windows.zip|39,219,378|07E48A3E870DFE6A27A48DBDAA7F6FB3CEA201662A9106850197ABD5B02983E5|

Verified 11 files in the Web root, including index.html, index.js, WASM, PCK, both worklets and three graphics. Served a new extraction on loopback. The loading screen names the revision. A separately extracted Windows x64 build ran 90 frames with a 54 ms district construction time and exit code zero. Matching hashes checked on the packaged copies and the loose Windows files. [Commands](DEPLOYMENT.md).

## Browser evidence

Playwright, installed Chromium browsers, temporary profiles, WebGL 2 on Intel UHD via ANGLE, Eco, 1280 × 720 unless noted. The test uses ordinary input and observes state via the local #qa fragment. No application console errors or failed requests in these five runs. Times from navigation to initial playable frame samples include browser and engine startup.

|Browser and scenario|Time|What passed|
|---|---:|---|
|Chrome • family|5.675 s|First driver went online, chose the 600 Cr job, drove from garage through pickup to the venue, parked, handed over, parked van and delivered. Earned 647 Cr. Replaying practice then returning left 647 and one ride.|
|Chrome • career|5.991 s|Start at zero, negotiate 370 to 420, stop and board, brake, drop off, earn 47 bonus. Extra interaction and reload left 467 and one ride. Opened wallet, map and cockpit.|
|Chrome • wedding|5.900 s|Practice from near venue to results, van handoff and trolley, zero career credits on return.|
|Edge • controls|6.200 s|Settings, touch toggle, pause and resume, garage, reverse, handbrake, forward, steering, overhead camera, help, main menu, host-simulated fullscreen entry and exit. Measured nonzero Web Audio peak 0.0228 after interaction.|
|Edge • emulated touch|5.917 s|800 × 450 landscape. Taps opened career, phone, online requests, counteroffer, pickup state and map. No physical device.|

[Title](docs/title.png) · [Street](docs/street.png) · [Phone](docs/requests.png) · [Cockpit](docs/cockpit.png) · [Payment](docs/payment.png) · [Handoff](docs/handoff.png) · [Van](docs/wedding.png) · [Unloading](docs/unload.png) · [Result](docs/paid.png) · [Settings](docs/settings.png) · [Touch](docs/touch.png). The [showroom](docs/dealership.png) and [blocked door](docs/blocked.png) use native renders from the corresponding development scenes. The latter uses deliberately positioned cars. These captures are unedited game output.

## Automated checks

|Suite|Result and scope|
|---|---|
|economy.gd|25,171 checks across 1,000 careers. Accept, reject, passenger counter, pickup, invalid speed and location, safe reward, duplicate attempts, insufficient credit, one debit, ownership, switching, Comfort jobs, JSON and fallback slot.|
|career_flow.gd|30 checks. Injected positions at stops, three jobs, store, garage, reload from disk, sedan wedding, repark and 60 rapid input cycles.|
|driving.gd|Seed 5127. 1,000 oriented rectangle comparisons with Geometry2D, 625 junction pairs, collision stopping and reverse, three valid layouts and a blocked door.|
|clearance.gd|Seed 7129. 1,260 checks, including 1,000 rotated obstruction pairs, starting envelope cases, clear routes and an impassable wall.|
|traffic.gd|90 simulated seconds, 5,005 queued vehicle ticks, zero observed overlap or recovery faults on this fixture.|
|scene.gd|District and three rigs instantiated. Each wheel pivot aligned to the wheelbase and expected steering axis.|
|loops.gd|100 cycles, 1,300 checks. Injected parking and boarding positions, pose retention, obstruction, retry, repark, push, single settlement, restart and constant node count.|
|focus.gd|10 simulated focus interruptions during unloading, missing and unwritable storage, 20 spawn poses, conflicting acceleration and braking, rapid steering, lost touch, recovery, invalid and partial parking.|

All eight passed locally. Endpoint injection tests exercise game logic. The Chrome trips additionally drove the straight introductory routes through keyboard events. A fully driven browser sedan purchase with multiple turns is pending.

## Performance and stability

Windows 11, i7-11850H, 32 GB RAM, NVIDIA RTX A2000 Laptop 4 GB for native. Short native source runs accelerated from the garage after 60 warm-up frames for six seconds at the target frame cap. Memory is Godot static memory, excluding total process and graphics allocations.

|Preset|Resolution|Limit|Mean FPS|p95 ms|Static MiB|
|---|---|---:|---:|---:|---:|
|Eco|1280 × 720|60|57.98|17.88|72|
|Balanced|1280 × 720|60|60.00|16.91|72|
|High|1920 × 1080|60|60.00|16.86|76|
|Eco|960 × 540|30|30.00|33.56|74|

Local browser samples for the five scenarios ranged from 56.6 to 60 FPS in five-second windows, with game delta p95 about 16.7 ms. Browser deltas are approximate. Earlier runs as low as 29.2 FPS and first draw up to 67.4 s show sensitivity to graphics initialization and concurrent activity. The single-pass browser shader reduced one comparable launch from 55.9 to 12.58 s. A later revision still took 28.65 s in Edge. Local cached assets and drivers can favour repeated starts. The 15 s target is unproven for fresh machines.

|Vehicle|0–30 km/h|Stop from 30 km/h|Estimated outside turn diameter|
|---|---:|---:|---:|
|City hatch|3.18 s|5.55 m|10.01 m|
|Touring sedan|2.38 s|4.55 m|11.34 m|
|Studio van|3.93 s|6.37 m|12.25 m|

The sedan has stronger braking and acceleration, a larger circle and a reduced passenger discomfort penalty. Measurements describe game physics.

### Endurance

- **FAIL** on earlier build a34cad5. Native 1280 × 720 Balanced muted, 1,800 seconds, 107,857 frames, 59.92 FPS overall. Sample p95 values 16.84–17.25 ms. Constant 902 nodes. Static memory 75 to 82 MiB and objects 2,886 to 2,943. One of 40 timed checkpoints was still in trolley mode. No crash. These observations cannot establish a memory leak or rule one out.
- A 225-second native repeat on the pre-fix scene completed five checkpoints. **FAIL** in the release source cce4b4a repeat. Four of five passed, with 13,458 frames, constant 1,197 nodes, 79 MiB static and 3,085–3,088 objects. At 175.015 s the game showed the pause page, no held controls and 36.67 of 38 path steps complete. The following cycle succeeded. The game intentionally clears input and pauses when focus is lost. This explains the captured state but is not proof of the earlier failure's cause.
- Added a separate two-cycle interruption test, retaining the same 40-second result assertion. **FAIL** in windowed mode. Both injected pauses resumed. The second cycle entered a further pause with no input at 37.47 of 38 steps. **PASS** in the isolated headless repeat with the same original deadline and two explicit interruptions, 5,399 frames and 1,197 nodes. The headless pass tests controlled resume only. The windowed failure is open.
- The soak mixes driving, idling, camera changes, phone, parking, role switches and restarts with some injected poses. No continuous CPU/GPU utilization trace, process memory measurement or browser half-hour run was recorded.

## Issue log

|ID|Priority and reproduction|Expected, actual, cause and disposition|
|---|---|---|
|01|P1 · Reload a purchased car after JSON round trip|A valid title was rejected because numbers deserialized as floats. Numeric validation corrected. Economy and disk tests pass.|
|02|P0 · Open early scene-only Web ZIP|Boot should enter menu. Missing preloaded scripts caused startup errors. Both presets now include resources and exclude tools, tests and docs. Extracted browser checks pass.|
|03|P2 · Cold Web navigation|Some early runs exceeded the screenshot timeout while waiting for graphics startup. Materials simplified, custom loading screen added. Shader compilation is a suspected contributor. Keep open across devices.|
|04|P2 · Earlier native soak between seconds 1269 and 1329|Expected result by cycle second 40, saw trolley. No exact cause established. Added input, timing and stage logging and a focus regression suite. The latest short repeat captured pause and cleared inputs. Repeat under controlled window focus before closing.|
|05|P2 · Test rotated cars with a 2.4 m rear gap|The first trolley position bypassed the clearance test. Five new cases failed. Check the start envelope before searching. All 1,260 checks now pass. Offset the modal so the red marker is visible.|
|06|P3 · End scripted renders with effects active|Transient playback references reported at forced shutdown. Integration suites drain active effects. Monitor during normal runs.|

## Limits of verification

Visual review found a partly obscured cockpit gauge, simplified passengers, limited reflective detail and visible aliasing. The HUD repeats speed and gear. Physical mobile UNTESTED. No fresh-device public link, signed-out iframe, slow public connection, human usability feedback, exhaustive button matrix, listening evaluation, adaptive traffic density, live mirrors or signal simulation verified. Hosting and competition submission remain unapproved. See [limitations](KNOWN_ISSUES.md).
