# Karachi Driver Street Hustle • Test report

## Local visual preview 0.17.0 · 29 December 2026

[Build source 8705346](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/8705346451ef1d17fb429fca0918e2b00e8bd5bd) is on `visual-pass`. The published game remains 0.16.0. The local preview uses a separate origin. No player data was migrated.

### Rendering checks

- Compared matching 1280 × 720 Windows frames in daytime, at night, outside the home, on a shop street, inside the showroom and on the inspection platform. The source textures are baked offline with `godot --headless -s tools/bake_grit.gd`. Slopes, roughness and pore occlusion share one texture, with aggregate brightness in a second texture.
- The mirror reflects selected geometry in three locations. The mirror width is capped at 576 pixels on Windows and 352 in the browser. It skips ordinary streets. Haze integrates optical depth to the scene depth and illuminates nearby volumes around lamps and headlights. The Compatibility renderer uses a reduced-resolution bright pass, so other intense highlights can also glow. The HUD is drawn separately.
- All 42 existing suites and 186 checks in `tests/visual_pass.gd` passed. A separate run of `godot --headless -s tests/district_stress.gd -- 10` passed 54,011 checks over 18,000 ticks and 1,823 metres. The argument counts 1,800-tick runs. An oversized preliminary invocation was interrupted and replaced with the completed ten-run test.

### Packaged game results

- Windows executable started and exited cleanly. The two-minute test ran `tests/rush_render.gd` against the exported Windows pack on an RTX A2000 Laptop GPU at 1280 × 720 with a 60 FPS cap. All 20 traffic vehicles and 84 pedestrians stayed present. The test covered 1,386 m, including cockpit and chase views, with three focus recoveries and no gameplay errors. The entire run averaged 58.69 FPS. The slowest startup frame took 611 ms. After the first two seconds the average was 59.20 FPS, p95 was 28.42 ms, nine frames exceeded 50 ms and the worst was 281 ms.
- Chrome on Intel UHD passed the fresh profile route. The WebGL cache prepared 71 programs. First playable frames took 10.49 s locally, compared with 7.01 s in the preceding 0.16.0 sample and 17.32 s in the unprepared 0.17.0 shader capture. The phone held 60 Hz. The four 15-second rush segments measured 44.1, 32.8, 33.9 and 35.2 Hz over 183 m and six direction changes. The 0.16.0 sample measured 36.5, 34.6, 36.6 and 41.9 Hz. A driving frame outside the rush segments took 350 ms. The headless suites overlapped the preview run, so these are individual observations under different loads. Browser performance remains below 60 FPS.
- Edge passed the touch-emulated school and licence, collection of keys, acceleration, steering in both directions, braking and map return. First playable frames took 17.98 s. A physical phone remains untested.
- All 11 local HTTP responses matched the extracted Web files byte for byte. The external comparison slider loaded all six image pairs at 1280 px and 390 px widths.

| Local archive | SHA-256 |
|---|---|
| Windows.zip | `14FEDC33E8663E6486D804CB5403B3B2E7232687355D544E32C773D03B534EA3` |
| Web.zip | `AD25D7D53F9F65A3CA2AB1D311CCA0785F5D0460AC67ED314F52D15271F6B64E` |

## Published 0.16.0 · 20 December 2026

[Play the verified release](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source 92b4f11](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/92b4f11) · [Pages 0ccca44](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/0ccca44)

The new menu shows the learner’s progress, the white hatchback and a personalised return screen. The title reads **Karachi Driver Street Hustle** on the menu, browser tab and loading page. The repository address and save identifiers are unchanged.

### Repository rename · 20 December 2026

GitHub retained repository ID 1501040399 when the owner requested the new name. All 11 files at the new Pages address matched the original 0.16.0 Web export. Chrome reached the menu from the new address. The demo closing card and poster use the new link. The performance runs below preceded the URL change.

### Package verification

| Release archive | SHA-256 |
|---|---|
| Web | `8cfaec8f3e384a9896eefebab1b1fc14ba474011ac5fb6abeb4b4da8c6199416` |
| Windows x64 | `7b4b708e88f83cba32f9aa251b97e6fabba12397a69c617293078641cadc6c3b` |

Both ZIPs passed archive integrity checks and byte comparison against the extracted files. The Windows executable completed a launch check. At 21:12 PKT all 11 files retrieved over HTTPS from Pages matched the extracted Web files by SHA-256. The public [build record](https://mr-shibi.github.io/karachi-driver-street-hustle/BUILD.txt) identifies the export as `Karachi Driver Street Hustle 0.16.0 92b4f11`. Documentation commits can follow that export.

### Tests on this build

- Godot 4.8 passed 42 automated suites covering driving and physics, reactions, the six lessons, the licence, the career ledger, the family trip, purchases, ownership, walking, the workshop, navigation and rendering. The cornering suite passed 73,702 checks and the mixed simulation passed 95,790. The district stress test ran 18,000 ticks and 54,011 checks over five simulated minutes with zero errors. It included contacts with vehicles, kerbs, traffic islands, a pedestrian and the boundary wall.
- The local Web ZIP passed the Chrome lessons and touch scenarios. On the public URL a new Chrome profile passed the menu, help, settings, six driving tests, saved driver and licence reload, spoken name preview, first car, clickable map, phone, 760 Cr rejection followed by 710 Cr acceptance and reverse-to-forward controls. The Edge touch scenario passed steering, braking, release and map checks. Both used a desktop browser on Intel UHD. Physical mobile hardware remains untested.
- Godot rendered the Web pack locally with the native engine on an RTX A2000 Laptop at 1280 × 720. The 90-second street test recorded 5,310 frames, two street impacts, two intentional focus loss and resume cycles and zero errors. That works out to approximately 59 FPS. The first 60 seconds measured 57.29 FPS with a 19.21 ms 95th-percentile frame time.

### Live Web performance

Two clean Chrome runs at 1280 × 720 used Intel UHD via ANGLE. The table shows the mean callback rate in Hz using browser animation-frame timestamps. Each rush section ran for 15 seconds. The phone freezes the 3D view while the player reads it. The open-phone rate does not measure a moving street.

| Scene | First run | Repeat |
|---|---:|---:|
| Parked | 34.5 | 43.2 |
| Seven phone switches | 55.8 | 55.8 |
| Phone open | 60.0 | 60.0 |
| Driving across the junction | 36.7 | 41.9 |
| Stopped in traffic | 23.8 | 43.5 |
| Rush 1 | 26.2 | 45.4 |
| Rush 2 | 21.4 | 49.1 |
| Rush 3 | 18.9 | 48.1 |
| Rush 4 | 18.9 | 47.9 |

The first drive covered 186.8 m with six reversals. The repeat covered 185.9 m with 6 reversals. The four rush intervals had 95th-percentile frame times of 50, 67, 67 and 67 ms on the first run and 33, 33, 33 and 33 ms on the repeat. Both browser tests completed the route checks. Stable 60 FPS in traffic remains unresolved. These observations do not isolate a cause. The original local 0.15.1 benchmark is below for context.

From navigation to the first five playable frames, the public lessons test took 13.51 s in Chrome and the touch test took 15.22 s in Edge. The Chrome profiles took 22.42 s and 13.12 s respectively. These measurements include network transfer and browser startup work on the page.

To repeat the browser scenarios from PowerShell, set `$env:MTV_PAGES="1"` and run `node tests/web.cjs <web-folder> lessons chrome <output-folder>` or `node tests/web.cjs <web-folder> thumbs msedge <output-folder>`. For the driving run set `MTV_LIGHT` and `MTV_RUSH` to `1` and use mode `profile` with Chrome. Use separate output folders for each run.

### Local demo

*The First Shift* runs 2 minutes 52 seconds. It uses the verified Web game pack with scripted inputs, planned checkpoint jumps, alternate camera angles, an extended map view and dialogue mixed after capture. The final class follows the first five passed lessons. The Falcon GT segment is a separate handling demonstration. The on-screen family trip negotiated 600 to 700 Cr, earned a 70 Cr bonus, then spent 30 Cr on milk. The wallet ended at 740 Cr with 100 Cr still owed to Ustad. All figures are fictional. The fixed-step recording is unsuitable for measuring live frame rate.

The local MP4 decoded end to end without errors. It has 5,160 video frames at 30 fps, 1440 × 810 H.264 video, 48 kHz stereo AAC, English captions, 16 chapters and a duration of 172 seconds. Its SHA-256 is `5e097279338ee3bbe244a5764a0ab3a0d158627702d90bd087751623a495338b`.

## Local 0.15.1 playtest · 20 December 2026

Build `460f4b0-pace` is a local working-tree export. Publication is on hold for owner review. All graphics presets, resolution scales, shadow settings, traffic routes, 60 Hz physics and population limits are unchanged.

### What changed

- Large groups of shop goods and residential details now use smaller spatial groups. The original group centre still determines draw distance. The camera can reject geometry outside the frame without dropping a whole row of shops early.
- Walking and collision simulation continue off camera. Limb animation uses the current camera with an extra six metres for body and shadow on desktop. The HUD reuses measured text widths. Vehicle lamps and stopped traffic skip redundant updates.
- Collision checks project the same corners onto the same separating axes while avoiding a temporary array and inner loop. A reference comparison passed 12,000 randomized pairs plus boundary cases. The render test checks the original transforms, colours, geometry and visibility transition. It passed 12,098 checks headlessly and 12,179 with hardware readback.
- Separate rendering threads and an extra occlusion pass worsened tail latency in short native tests. A separate Web shader experiment also gave less consistent results. These experiments are excluded from the playtest.

### Measured performance

The Windows ZIP was extracted and its executable ran for 100 frames. The 120-second rush test loaded the extracted Windows PCK in Godot 4.8 Standard with the Compatibility renderer, 1280 × 720 on an RTX A2000 Laptop GPU, middle preset, 20 traffic vehicles and 84 pedestrians. The external test script drives four player vehicles in chase and cockpit views over 12 approaches. It recorded 1,323 m, 45 steering events, 40 changes of direction, one focus resume and zero errors.

| Measurement | Frames | FPS | 95th percentile | 99th percentile | Slowest frame |
|---|---:|---:|---:|---:|---:|
| Entire rush run including first render | 7,177 | 59.80 | 18.23 ms | 19.15 ms | 404.65 ms |
| Every complete frame after second two | 7,082 | 60.02 | 18.23 ms | 19.13 ms | 26.54 ms |

No frame after the first two seconds exceeded 33.33 ms. The first drive still had a noticeable startup hitch. The district took 617 ms to build before the timed run. Adapter selection varied between launches. The pre-change Intel OpenGL cold run stalled for about 40 seconds and a warm pre-change RTX run averaged 58.56 FPS over 24 seconds. In another 24-second RTX run, the spatial grouping change brought the first sampled shadow geometry from 1,923,202 to 1,215,454 triangles. Route timing varies. These figures do not establish an FPS improvement of a fixed size or guarantee a locked frame rate.

### Web and gameplay checks

- Chrome with Intel UHD graphics ran the extracted Web ZIP on loopback at 1280 × 720. First playable frames took 8.2 seconds in this test. The browser refresh rate with the phone open was 60.0 Hz. Seven phone switches averaged 57.3 Hz. The four 15-second rush segments measured 51.8, 54.2, 54.0 and 54.2 Hz. The 95th percentile was 33 ms in each, with one interval over 50 ms and a worst interval of 100 ms. The car travelled 184.4 m with six reversals. Measurements use browser animation-frame timestamps with the heavy WebGL instrumentation disabled. These local results do not measure public hosting or physical mobile devices.
- All 42 headless suites passed. The 180-second mixed simulation passed 95,790 checks, with all agents moving and a maximum wait of 1.93 seconds. The independent 18,000-tick district stress run covered 1,823 m. Its 54,011 checks passed with impacts against cars, kerbs, traffic islands, a pedestrian, boundary walls and a motorcycle. It checked speed, displacement, collision clearance, stable node count and wallet state. These are simulated steps and are separate from rendered FPS.
- Local Chrome keyboard and emulated multi-touch runs passed with 676 and 561 telemetry samples. They exercised all six lessons, licence creation, reload, manual departure, map taps, the five fare choices, a lower counteroffer, forward and reverse input, touch steering in both directions and braking. A separate 45-second native run completed 2,676 frames, one controlled impact, a full passenger booking and a deliberate focus loss and resume with zero errors.
- Windows and Web game packs had identical SHA-256 hashes. Both distribution archives passed integrity checks and their extracted files were compared byte for byte. The localhost preview returned matching build metadata, Web page, script, WebAssembly and game data.

## Local 0.15.0 candidate · 20 December 2026

The test replays a representative bend on the northern boundary. The original playtest had no recorded input trace or precise junction. These runs explain the speed sensitivity and do not recreate the exact reported 54% damage event. The earlier 0.14.0 handling notes below describe a superseded controller.

### Controlled turn comparison

White hatch, x = 69 m, z = −129 m, facing north. Start steering 15 m before the cross street. Hold left or right to 88°, release, and require another 10 m of clear travel after straightening. Use the same pavement and collision geometry, with no changing traffic. The test uses the published d645c62 motor and the local controller. Results below are for coasting from the entry point, 60 Hz. Radius is the steering radius sampled after 14 ticks, rounded to 0.1 m.

| Entry | Published radius | Local radius | Published left, condition after | Local left, condition after |
| --- | ---: | ---: | --- | --- |
| 40 km/h | 16.2 m | 8.1 m | Clear, 100% | Clear, 100% |
| 49 km/h | 25.8 m | 10.3 m | Wall, 95% | Clear, 100% |
| 50 km/h | 27.0 m | 10.6 m | Wall, 91% | Clear, 100% |
| 51 km/h | 28.3 m | 10.9 m | Wall, 87% | Clear, 100% |
| 55 km/h | 33.6 m | 12.1 m | Wall, 74% | Clear, 100% |
| 70 km/h | 56.1 m | 17.2 m | Wall, 30% | Clear, 100% |

The separate comparison log includes both turn directions, coast and power, and initial panel health of 100%, 54% and 20%. The vlog uses the powered 50 km/h approach on the same street. It is an in-engine replay with staged steering, telemetry captions, synthetic Urdu speech and mixed audio. The camera and scenery come from the current project for both controllers.

### Regression evidence

- `tests/cornering.gd` passed 73,702 checks. The 12 m cue cleared this corner at all ten entry speeds from 30 to 70 km/h. Starting at 15 m cuts too soon at 30 and 35. At 70, steering just 5 m before the junction still hits the boundary. A 150 ms correction at 15–20 km/h moved the car 0.36–0.40 m over 12 m.
- `tests/bend_view.gd` passed 7,635 checks across both motion settings, left and right, at 30, 60 and 120 Hz. Peak camera angular speed on the 51 km/h test was 80.1°/s. A sustained lane departure still fails school.
- `tests/high_speed.gd` passed 62,490 checks. Clean, straight stops from maximum speed at 60 Hz took 30.3 m for the hatch, 32.3 m for the sedan, 48.3 m for the Turbo and 62.5 m for the GT. Steering is deliberately arcade tuned. The brake suite checks bounded steering, stopping distance and swept contacts. The previous lateral acceleration cap would force the old wide turn.
- `tests/chowrangi.gd` passed 3,800 checks, including radial impacts and reversing free, clockwise exits, swept clearance, slides, countersteering and low-speed handbrakes. The GPS suite covers all 169 stop pairs and all four home lanes. Map taps passed 4,801 checks.
- The rotating passenger-door fixture moved to a clear intersection. Its old origin now contains Gul Chowrangi. Both clear and obstructed door tests remain in place. The corrected encounters suite passed 9,933 checks.

### Local release checks

The release is for local review. Save identifiers are retained for continuity. The prior GitHub Pages game remains separate.

- The new controller cleared all 84 paired entries at a 15 m lead across 40, 49, 50, 51, 55, 60 and 70 km/h, left and right, coasting and accelerating, at 100%, 54% and 20% condition. This is one junction and one steering policy. Turning earlier or later can still cause contact.
- All 41 short headless suites passed across the test runs, including reruns after corrections. A 9,000-tick district stress test passed 27,006 checks. It included collisions with kerbs, the boundary, cars, a pedestrian and three island impacts. The impulse test recorded 72,006 checks over 12,000 trials.
- An early traffic test exposed coincident spawns and a bike trapped against a truck. After adjusting spacing, approach lines and motorcycle braking, the 90-second test had zero overlap or recovery faults. A 180-second mixed run passed 95,790 checks with 20 vehicles, 84 pedestrians and a 1.93 s maximum wait. The test samples every vehicle size on its full circuit.
- The Windows x64 executable started from the extracted ZIP, rendered the title and exited normally. The Web ZIP passed the local Chrome keyboard and touch scripts with 728 and 570 samples. These cover six lessons, licence save and reload, gate departure, a map tap, offers, braking and steering. Touch input was simulated in Chrome. Physical mobile hardware and a hosted 0.15.0 were not tested.
- With several tests running concurrently the native rush check averaged 21.41 FPS and printed an ObjectDB warning for two objects at shutdown. Early runs counted paused frames as errors. The updated test watches the actual window focus event, verifies that inputs were released and resumes using a fresh accelerator command. The game still pauses on focus loss. The independent focus suite passed ten cycles.
- At 1280 × 720 on the RTX A2000 Laptop, the two-minute rendered rush test with 20 vehicles and 84 pedestrians completed 1,604 m, 40 steering events and 39 direction changes without a gameplay error. It averaged 42.94 FPS. One repeat recorded 50 paused frames immediately before a focus change. The scripted runner now ignores unrelated OS shortcut key events in the gameplay shortcut handler and explicitly stops the audio players before quitting. The release itself still accepts normal controls and pauses on loss of focus. The final 120 s run completed 1,715 m, 38 steering events, 39 cuts and two focus resumes with zero errors and a clean audio shutdown. It averaged 26.54 FPS, with a 57.68 ms p95 frame time and a worst frame of 2,001 ms. The results show substantial variation. Stable 60 FPS has not been achieved.
- The vlog was decoded end to end. It contains 864 frames at 24 fps, 1280 × 720 H.264 video and 48 kHz AAC audio. Duration is 36.00 seconds.

The packaged Web ZIP has SHA-256 `520fb729d79557cf5bb0ff57ed51f34ddfd43bc9b0bceebce2aaa681eedcb55f`. The Windows ZIP has SHA-256 `112b854591fe83d6f56a791c04cfcddb46e6c96f433853e1cd41e0ee004eafdf`. See SHA256SUMS.txt in the review folder for the source and vlog.

## Local handling review · 20 December 2026

Mind The Van 0.14.0, local build 460f4b0-dev. The hosted BUILD.txt identifies d645c62. The checked-out project at 460f4b0 has identical game code to d645c62. The intervening commit changes only documentation and the Chrome harness. No change to the deployed build.

### What the tests show

The recorded runs did not identify a junction or exact input timestamps. The controlled comparison uses a representative T-junction on the north boundary. The white hatch starts at x = 69 m facing north towards (72, −144). Hold left or right to 88°, release to centre, then check the outbound lane for at least another 10 m. Use the real pavement, kerbs, car dimensions and collision substeps. Isolate the corner from traffic. A separate test runs with the full district.

For the table, start steering 15 m before the centre, release the accelerator and do not brake. Both directions gave the same clear/contact result. The last two columns give all **clear** starting distances on the left turn in a 1 m sweep from 8 to 30 m. These are measured input windows for this turn only.

| Entry speed | Published at 15 m | Local at 15 m | Published left window | Local left window |
|---|---|---|---|---|
| 40 km/h | Clear | Clear | 8–20 m | 8–19 m |
| 49 km/h | Wall | Clear | 16–24 m | 11–22 m |
| 50 km/h | Wall | Clear | 17–24 m | 11–22 m |
| 51 km/h | Wall | Clear | 18–24 m | 12–23 m |
| 55 km/h | Wall | Wall | 23–26 m | 16–25 m |
| 70 km/h | Wall | Wall | None | 30 m |

- At 51 km/h, moving the original right input from 15 to 18 m changed a crash into a clear turn. At 70 km/h the original 15 m left input left 30% condition and the edited build left 48%. The reported 54% was not reproduced exactly. Impact direction, contact speed and start point matter. Wall collision and damage rules are unchanged.
- A damaged car has reduced engine power, top speed and braking. Steering authority is preserved. With equal starting speed, 100% and 20% condition produced the same coasting line. The fixture deliberately sets entry speeds, including those above a damaged vehicle's attainable maximum.
- The old controller allowed full acceleration while consuming all lateral grip. The revised controller progressively reduces drive torque and scrubs speed near the grip limit. The 51 km/h initial full-lock radius barely changes (28.4 to 28.2 m). The line tightens as the car slows. Steering remains speed-sensitive. An earlier input can now clip the inside kerb.
- At 70 km/h the local controller still needs braking. A 0.55 s response to the new end-of-road cue, braking to 40 and turning 13 m out cleared left and right at 100%, 54% and 20% condition. This is an in-game recommendation for this example.
- At 18 km/h a 150 ms steering tap previously drifted 1.81 m over the next 12 m. It now drifts 0.43 m. Both directions passed the 20 km/h school exercise after the same correction at 15, 18 and 20 km/h. Sustained lock still fails. Lesson criteria are unchanged.
- Flat, glancing kerb hits allow a controlled slide with a single scrape event. Recovery includes nose clearance in reverse. Square hits still require reversing out. The chase camera maintains a fixed open-road reach, previews the turn and eases back out of obstructions. End arrows show available exits. The route can advise earlier braking for load or damage. No automatic steering.

### Verification

- Local comparison viewer recorded 432 paired runs, nine speeds × three conditions × two directions × four start distances × two pedal settings. Both traces use the same 60 Hz geometry. The published trace uses motor.gd from d645c62. Verified every selection, replay and mobile layout in Chrome.
- New tests/cornering.gd passed 107,882 checks covering all four purchasable or starter cars, 30/60/120 Hz, both sides, braking, damage, turn timing, kerbs and GPS. Rendered tests/bend_view.gd passed 7,639 checks with screenshots, including car visibility, wall clearance, recovery, reduced motion and school corrections.
- All 38 existing runnable headless regression scripts passed across the testing passes. The first loop started people.gd during an edit and attempted to launch visit.gd, a shared helper. The final pedestrian rerun passed 63,580 checks. The helper runs through the career and other tests. Focused reruns passed 59,294 high-speed checks, 12,476 responsiveness checks, 1,248 impact/camera checks, all four home departures and all six lessons.
- The 180 s mixed traffic test covered 20 vehicles and 84 pedestrians. The final district stress run completed 9,000 ticks with 27,006 checks and 23 impacts, zero errors.
- Fresh local Chrome sessions passed lessons and emulated touch steering against the extracted Web ZIP. The packaged Windows executable reached district ready in a headless launch. The camera captures used a rendered Godot development window. No physical handset or hosted retest of the edited code.
- Reproduce from the project root with Godot 4.8 using `godot --headless -s tests/cornering.gd`, `godot --headless -s tests/bend_view.gd` and `godot --headless -s tests/district_stress.gd -- 5`.

## 0.14.0 · Rush traffic and manual parking · 20 December 2026

[Play 0.14.0](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source d645c62](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/d645c62) · [Pages e7f8ce2](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/e7f8ce2)

20 December 2026, 16:32 PKT. All 11 files fetched from GitHub Pages matched the extracted Web release by hash. Existing 0.13 careers carry over. No competition submission or video upload.

### Chrome on Intel UHD

Both runs used 1280 × 720 and WebGL 2 on Windows, with the same 20 traffic agents, 84 pedestrians and graphics settings. Each cell lists average browser refreshes per second, the 95th percentile interval and the longest interval. Chrome's animation callback timing can differ from the rate of distinct game frames reaching the screen.

| Test | Local Web · FPS / p95 ms / max ms | GitHub Pages · FPS / p95 ms / max ms |
|---|---:|---:|
| Parked at home | 49.9 / 33 / 34 | 47.2 / 33 / 34 |
| Phone toggling | 57.8 / 17 / 33 | 57.2 / 17 / 34 |
| Phone open | 60 / 17 / 17 | 60 / 17 / 17 |
| Straight drive, 8 seconds | 55 / 33 / 50 | 53.5 / 33 / 50 |
| Stopped near shops in traffic | 56.1 / 33 / 34 | 55 / 33 / 34 |

Time to first playable frames was 6.477 seconds from the extracted local Web release and 25.393 seconds on a fresh public-site visit. The public profile passed with 887 samples. A first visit includes network transfer and shader preparation. Neither run predicts other networks or devices.

In a separate local Chrome stress segment the car shuttled 184.1 m through the home lane and across the main road with six changes of direction. The 3,406 intervals over 60.096 seconds averaged 56.7 FPS. The four consecutive 15-second periods averaged 57.2, 56.5, 55.6 and 57.4 FPS. One interval lasted 100 ms. This did not achieve a constant 60 FPS. The Windows tests below cover steering through multiple junctions.

### Steering and braking

At 7 m/s (25.2 km/h) the same held steering command took the following time to turn 90°. This is a constant-speed steering comparison at 60 physics updates per second. It excludes human reaction time, display and input latency. The final column measures a separate full stop from each car’s maximum speed, on the game's clean surface.

| Car | Time before → after | Radius before → after | Braking distance |
|---|---:|---:|---:|
| White hatch | 1.78 → 1.47 s | 7.42 → 6.12 m | 30.3 m at 70 km/h |
| Touring sedan | 1.58 → 1.40 s | 6.53 → 5.78 m | 32.3 m at 80 km/h |
| Sahil Turbo | 1.40 → 1.32 s | 5.66 → 5.40 m | 48.3 m at 104 km/h |
| Falcon GT | 1.50 → 1.23 s | 6.13 → 5.09 m | 62.5 m at 125 km/h |

The 120-second Windows repeat averaged 59.81 FPS with p95 of 17.70 ms and p99 of 18.29 ms. Both intervals longer than 50 ms came in the first half-second, 78.0 ms and 406.3 ms. The 90-second soak included two impacts and two deliberate focus interruptions, 5,372 frames and zero errors. These are development measurements. The packaged executable was separately extracted, hash-checked and launched.

### Release coverage

All 38 standard headless scripts passed, plus the district endurance run. Targeted repeats covered parking, saved workshop credit, the four cockpits, waypoints, cornering and high-speed impacts. The 59,206 high-speed assertions include emergency braking and contact with thin obstacles. The 12,476 control checks include parity of the new camera clearance checks with polygon collision tests.

The extracted Web archive passed the Chrome school route with a fresh profile, all six classes, a female driver with a leap-day birthdate, persistence across reload, audio playback, manual departure at the gate, map, phone, fare counteroffer and reverse. Chrome touch emulation at 800 × 450 covered the Go pedal, sliding to Stop, confirming at the gate, accelerating with one thumb while changing steering direction with the other, braking and opening the map. No physical phone or live observation of the owner's driving was available.

### Packages

- Windows ZIP `2B5D9BE2DD122F9AEBE47CA1668C18F63126BB7D6D0DB121524218FB979771C2`
- Web ZIP `59B0AD7E4233553C2F1DC7A34734F8346DC04BE7DC51994870C872C262C9B6D0`

### Windows and simulation

A two-minute, 1280 × 720 rendered run on the NVIDIA RTX A2000 Laptop GPU used 12 approaches with 20 traffic agents, 84 pedestrians and all four player cars. It included 38 steering changes and 1,708 metres. The car was moving in 6,791 of 7,178 frames. The mean was 59.81 FPS. The 95th percentile was 17.83 ms and the 99th was 18.39 ms. The worst single interval was 400.2 ms. This run includes first render and car creation. It used a hidden test window. It does not measure the latency of a player's physical keyboard or screen.

The separate accelerated test ran 36,000 fixed ticks and 108,021 assertions over 4,789 metres. It recorded 24 car, 27 kerb, four pedestrian, 15 boundary, two motorcycle and two rickshaw impacts. All checks passed. Static memory was 161 MiB at both the five- and ten-minute checkpoints.

Steering tests cover 30, 60 and 120 updates per second, direction changes, full lock on a held input by 167 ms at 7 m/s and centring in five 60 Hz ticks. The manual parking test found that longer cars could start beyond the rear clearance line. Moving the initial delivery position forward fixed that fault. Regression cases include a blocked rear wall, re-entry, purchase and switching, outstanding credit, deferred and one-time repayments, numeric dates and the four instrument panels.

## 0.13.0 · Traffic, controls and fresh careers · 20 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Source 7b48f3a](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/7b48f3a) · [Pages bf1ddba](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/bf1ddba)

### Frame timing

Chrome, Windows, 1280 × 720, Intel UHD. The table compares the old and new Web archives back-to-back. Each run used a clean browser session, completed school, collected keys at home, opened and closed the phone seven times, held it open on the eighth try, then drove across the junction and stopped by Karachi Mart. The test measures browser animation frames, with variable device load. The last row observes moving traffic with the player stopped. The driving window includes the approach, impact and stop. Lower p95 frame times are better. The test used `MTV_LIGHT=1` to leave WebGL calls untouched.

|Segment|0.12.0 FPS|0.13.0 FPS|p95 before / after|
|---|---:|---:|---:|
|Parked outside home|44.3|46.7|33 / 33 ms|
|Seven open and close cycles|58.7|58.0|17 / 17 ms|
|Phone open|60.0|60.0|17 / 17 ms|
|Driving through junction|50.3|49.9|33 / 33 ms|
|Traffic by the shops|50.8|51.0|33 / 33 ms|

First playable samples took 7.302 s and 6.016 s respectively, about 18% faster in this pair. Average driving and traffic FPS and frame-time percentiles were essentially unchanged. Both driving runs had a 67 ms worst frame. The old build recorded one driving frame over 50 ms, the new one recorded two. No phone frames exceeded 50 ms in this pair.

Earlier runs during development showed much larger variation. With draw counting and other work on the machine, the old build measured 6.6 FPS driving and 20.2 FPS on the phone. A visually verified 0.13 development build measured 9.8 and 30 respectively. Load changed during those tests. The difference cannot be attributed solely to the game changes.

The load measurement ends at the fifth QA sample from a local web server. Server latency and network speed affect the public page. Device load matters. In a separate run with draw counting, the open phone took 35 WebGL draws per frame, down from 930. We caught a broken early loader that left the street black, fixed the missing uniform counter, added pixel checks and discarded that run. We kept the same quality presets, pedestrian pool and 60 Hz simulation.

### Simulation and controls

- All 39 headless suites passed across development runs and focused reruns. The new 6,464-check suite covers short taps, fast steering release, opposite inputs, multi-touch, 120 phone cycles, 6,000 comparisons against the original static collision scan and the one-time save transition. The older career files remained byte-identical. A new lesson pass survived a second load.
- A 36,000-tick district simulation across five vehicle bodies covered 4,678 m and 79 impacts including pedestrians, motorcycles, rickshaws, cars, kerbs and boundary walls. All 108,021 assertions passed. The speed and emergency braking suite passed 58,490 checks. The 12,000 impact trials passed 72,006 checks.
- Windows launched from the extracted ZIP. The 90-second rendered test at 1280 × 720 on the RTX A2000 laptop GPU recorded 5,378 frames, two impacts, two deliberate pauses and resumes, and zero errors in isolation. The first minute averaged 59.62 FPS with 17.84 ms p95. Two earlier runs saw an unexpected pause at three checkpoints in total while other work was in progress. The exact cause was not isolated. Keep monitoring window focus.
- The extracted Web build passed the six-lesson Chrome route, reload after lesson one, saved licence and audio checks, keys, walking to the hatch, parking map, 760 to 710 Cr negotiation and reverse. An 800 × 450 Chrome emulation run used two simultaneous touch points. The heading changed in both directions while accelerating and sliding onto the brake brought speed to zero. Both touches released without opening a menu. The map closed and the road was visible again.
- GitHub Pages served all 11 files byte-for-byte. First playable samples on the public URL took 10.095 s including transfers. Chrome completed six lessons, the licence, keys and the full phone and traffic profile on that URL. Averages were 48.8 FPS at home, 57.3 while switching the phone, 60 with the phone open, 51.8 crossing the junction and 52.8 watching traffic at the shops. The driving p95 was 33 ms and its longest frame was 50 ms.

### Reproduction

Use the [build instructions](DEPLOYMENT.md) and run each benchmark separately. For a detailed profile leave `MTV_LIGHT` unset. For the comparison set it to `1` and run `node tests/web.cjs EXTRACTED profile chrome build/perf`. The tests did not cover physical phones or sustained play on low-power devices.

|Release ZIP|SHA-256|
|---|---|
|Web| `aedabe2450a076d4e710b03c8a433af4fdb2a40857f6b7b2361aa60317e0a016` |
|Windows| `651c27c41bc4bbd898fa159e5522fa6f46725166479fd3354a6b981c1c50908c` |

## 0.12.0 · Home parking, street fares and driving · 20 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Source 32ce174](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/32ce174) · [Pages 8e60cb0](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/8e60cb0)

### Brakes and impacts

|Career car|Limit before|Limit now|Stopping distance from new limit|
|---|---:|---:|---:|
|White hatch|50 km/h|70 km/h|30.3 m|
|Touring sedan|60 km/h|80 km/h|32.3 m|
|Sahil Turbo|84 km/h|104 km/h|48.3 m|
|Falcon GT|105 km/h|125 km/h|62.5 m|

Straight-line simulation at 60 Hz, undamaged car, no passenger load. Distances start on brake input. These figures describe the game only.

- `high_speed.gd` passed 58,418 checks. Each career car accelerated and shifted to its limit. Starting at that limit, the suite tested braking with 0 or 272 kg payload, clean and damaged fronts, three steering inputs and 10, 30, 60 and 120 Hz steps. It tested 13 approach angles into a thin barrier and checked two-car momentum, energy loss and damage on both cars.
- The separate impulse suite passed 72,006 checks over 12,000 trials. Correcting reverse torque restored the 21 failed heavy-damage escape cases. Impact and camera checks passed all 1,248 assertions.
- An earlier 108,000-tick test on three models passed. Expanding the district run to five models including the internal van caught one frame with excessive travel. The collision response had advanced the car a full tick after the motor had already moved it up to contact. The solver now uses the time left in the tick. The same 36,000-tick test passed 108,021 checks over 4,782 simulated metres and 67 impacts. There were no overlap, speed, travel or state errors. The pileup and actor suites passed 9,799 and 9,919 checks respectively.
- A separate 90-second rendered development run on an RTX A2000 Laptop GPU completed 4,907 frames and two deliberate resumes without a reported error. The test predates the last impact timing fix. The longer district runs use simulated time.

### Career and controls

- All 38 headless suites passed across the development run and targeted reruns. The street pickup fixture and the coast-to-stop test window were updated for the new routes and braking model. Route checks covered all 169 pairs. The economy suite passed 21,005 checks and the traffic test reported zero overlaps or recovery faults.
- The 31-check homecoming test exercised Abbu’s keys, a 50% starter, horn, headlights, ignored R, the busy and udhar audio streams, the 100 Cr repair with zero funds, duplicate charge prevention, ledger restore and malformed receipt rejection. It also exercised the new ride alert, a 560 Cr street pickup, a rejected 760 Cr bid, a successful 710 Cr bid, repayment once, drop-off permission and its expiry, declined request removal and rotation of lane stops.
- The sales and ownership tests exercised the showroom, returning home, collecting the new car, per-car damage and persistence. The showroom and mithai sequence were also reviewed in rendered scenes.
- The physics is planar. AI drivers follow paths and use simplified dynamics. The suite does not certify real driving behaviour, physical mobile input or performance on other hardware.

### Distribution

- Both ZIPs were extracted and each file compared to its export. The packaged Windows executable started and exited normally in a 60-frame smoke test.
- Chrome passed the same fresh-profile route on the extracted Web build (672 samples) and the public Pages site (676 samples). Both completed six classes, two reloads, licence issue and audible name preview, alternate pronunciation, Abbu’s keys, the 50% starter, the garage objective, a minimap click, the driver phone, the 760 to 710 Cr negotiation, hold-to-reverse and forward recovery. These browser checks end at pickup. The engine tests cover repairs, payment and delivery.
- On Intel UHD graphics, the first playable samples arrived in 38.1 seconds locally and 39.1 seconds on the public site. The public run logged 31.6 to 56.0 FPS across short sample windows. Local Chrome twice reported 12 FPS during the street and phone sequence. Results vary with load. These samples do not establish a sustained frame rate across the district.
- The public Pages build identifier and all 11 served files matched the Web archive by SHA-256. Retained the prior local release in build/e7aa77e.
- Windows ZIP `3B3303DF5ED4EF1C0F27450C06C341860786363220A45016D83028F9C7B68A03`
- Web ZIP `D730555450E079411A0BF9476881F337E0D2BF0104515654C425AB37F8BB3CCD`

## 0.11.0 · Spoken names and performance cars · 20 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source e7aa77e](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/e7aa77e) · [Pages f9cb9e7](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/f9cb9e7)

### Audio

- The local bank contains 532 clips split between two stock voices. The saved Roman pronunciation affects sound only. Godot compared waveforms and confirmed that all nine personalised lines lengthen, keep their final samples intact and retain captions. Checks covered Urdu and Roman spellings, unfamiliar words, paid-shop ordering, preview, stopping and the second turn of MAMA’s call. Listening examples used Shoaib and Zara Khan.
- In Chrome the six practical lessons led to a new licence. The preview after reloading measured 3.087 seconds for Zara Khan. Ali produced a shorter clip. These measurements include the full greeting. Verify any unusual names by ear. An automated audio peak check detects silence and clipping but cannot judge accent.

### Driving and stability

- All 36 headless Godot suites passed on 7b924cd. The district stress run completed 108,000 physics ticks, 324,061 checks and 9,429 simulated metres with no errors. Family capacity, progressively loaded mass and boarding passed 342 checks in the four career cars. The new suite checks title ownership, price tampering, duplicate sale prevention, switching after inspection, saved damage, repair, fare classes and barrier contact at full speed. Top speeds in an unloaded, undamaged straight-line simulation were 50.0, 60.1, 84.0 and 105.0 km/h.
- One 90-second rendered run during the headless simulations encountered a pause before the deliberate focus interruption. Retesting after the other Godot processes ended produced 5,372 frames, two deliberate resumes and zero errors. The first interval averaged 59.51 fps with p95 at 17.64 ms on the RTX A2000. Keep monitoring focus changes. The 30-minute driving simulation uses a virtual clock. A full 30-minute rendered soak remains outstanding for this revision.
- The initial garage screenshot showed replacement glyphs on the Web font. e7aa77e replaced them with Active, Drive and Showroom labels and kept the selected comparison car. Upgrades (124 checks), services, career flow, passengers, lessons, morning and dialogue passed again. The Web garage labels were visually checked. One automated drive encountered traffic before the showroom turn and finished the attempt at 93% condition. An unchanged retry arrived at 100%, played both new sales descriptions and price clips, rejected all three purchases with insufficient credits and returned to the street. The timing of this route depends on traffic.

### Release

- Both packages were extracted and the files matched their exports. The extracted Windows executable reached district ready in 421 ms. The Web data pack grew from 6,475,968 to 9,916,688 bytes, including 2,329,855 bytes for offline names. Both new car meshes are created on first use. First-load performance depends on network, device and cache.
- All 11 hosted files matched the Web package. A fresh Chrome session on the public URL passed all six lessons, issued a fictional licence, answered MAMA and detected sustained audio in all five turns including the personalised greeting. The milk order survived reload. The run recorded 686 state samples and 13.24 seconds to the first five playable samples on this connection.

| Package | SHA-256 |
| --- | --- |
| Windows | `04E95FDD84792640F8F21D58104041010F19DFE59AC319E71F06ED267400A64C` |
| Web | `29877D4257AA1E564B89BFE6113481FBF674A7FD56BBFE58118B21F19863D346` |

## 0.10.0 · First licence · 20 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source eb8ccb4](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/eb8ccb4) · [Pages fe76910](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/fe76910)

### Gameplay

- All 35 headless Godot suites passed across this change and the affected reruns. The old waypoint fixture used an unqualified profile and reached school instead of the map. Giving that test its own qualified driver restored all 4,801 checks. The entry gate itself is covered separately.
- The learner suite passed 6,151 checks, including Q and Enter before qualification, pausing and retrying, each pass, the L plates, speed and light violations, a pedestrian, the dumper, invalid dates, leap days, old save progress, the saved driver name and 1,200 samples along the route of each heavy vehicle. It passed again after the final key-label edit.
- In the first placement test a nearby stopped car trapped the dumper. A second position left another queue waiting 114.4 seconds. With the final route offset, all vehicles travelled more than 350 m over 180 simulated seconds. Maximum wait was 2 seconds, with 20 vehicles and 84 pedestrians. The separate district stress suite simulated 108,000 ticks with 324,061 checks and zero errors.
- The 90-second rendered test on the RTX A2000 ran 5,375 frames and resumed twice after simulated interruptions without errors. The first 60 seconds averaged 59.57 fps with p95 of 17.87 ms. This is a native measurement. The full 30-minute rendered test remains outstanding for this revision.

### Release

- Both ZIPs were extracted and compared against their exports. The extracted Windows executable opened the district and exited cleanly. Chrome passed all six lessons on the final local Web package, with 558 QA samples, a reload after the first pass, a second reload after issue and viewing the licence on the main menu and parked phone. The loading screen no longer mentions R. The manual gear toggle remains available while stopped.
- Edge passed the 800 × 450 touch layout, including the personalised opening, walking, pin placement, car entry, resume and replay, on c404d3b. This used emulated touch with keyboard input for school and text entry. The only subsequent gameplay change replaced unsupported arrow glyphs with words. A physical phone and its software keyboard remain unverified.
- Live checks passed on the approved GitHub Pages URL. All 11 file hashes matched. Fresh Chrome completed school and both reloads, and displayed the saved name and date with the in-game phone available (572 samples). Fresh Edge with emulated touch passed school, licence, personalised wake-up, walking, finding the parked hatch, driving map, reload and replay (740 samples). Time to the first five QA frames was 10.65 seconds in Chrome and 12.79 seconds in Edge in these runs.
- The local 39-second MP4 uses staged gameplay from this update, with cuts and accelerated transitions. The fictional driver and dates are test data. Synthetic Urdu narration, game voices, an original instrumental backing and English captions were added after capture. FFmpeg decoded all 936 video frames and the audio track. The vlog, save files and raw photographs are excluded from the release.

| Local package | SHA-256 |
| --- | --- |
| Windows | `A8ADC7C0BAE08EE53EE91E562EAF5DB14AEBBE89D7CF8EC94908BE349A38BC04` |
| Web | `A82B19C541E2C89D31FF16C4E4AAEC636BB2604472ED67E0AE096FFE37AE7795` |
| First shift MP4 | `4AA911138C9C6E1FF7BD616C95FDC68D4693F988D1E450F12202EC895857C1CC` |

## 0.9.0 · Driving school and Karachi traffic · 19 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source 279e78c](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/279e78c) · [Pages 4013b1b](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/4013b1b)

### Driving and lessons

- All 35 Godot 4.8 suites listed in [the build guide](DEPLOYMENT.md) through district_stress passed. These include the original fare, payment, ownership, family, shop, walking and roadside checks. After the last UI and speech timing edits, the affected suites passed again. The separate rendered 30-minute soak was not repeated in this update.
- 3,702 checks in lessons.gd exercise stopping before automatic reverse, forward recovery, manual reverse, touch pedals, pausing, early exit, crossing too early, retrying, completing all three, marks on both cars and their previews, old saves, replay and unchanged money. The test also samples each heavy vehicle at 1,200 positions on its route and checks the three engine loops, proximity and mute.
- The first test stopped at 14.85 m, just short of the 15 m acceptance boundary. Moved the test's braking point farther down the lane. The first browser run then exposed a real defect. JSON parsing returned a floating-point number for each saved pass count. A strict integer array lookup discarded it. The reader now accepts numerically integral values from zero through three. Missing or invalid progress starts at zero without changing the ledger.
- The exported Chrome course passed in 255 telemetry samples. After lesson one the test left the range, reloaded the game and clicked the school button. After lesson three it reloaded, checked three passes, started career driving, held S for reverse and W to return to drive. The second lesson used Down. Screenshots showed the L at the zebra crossing and its removal on the career hatch.
- Chrome checked the five-turn call and resumed the order after reload. Edge passed controls and touch emulation. These are desktop browsers. A physical phone remains untested.

### Traffic and sound

- The 474 rush checks included a lateral escape of 2.24 m with no blocked-rider remark, an actual stop behind the player with exactly one remark, separate pass and crash lines, filtering and queued traffic. The 180-second mixed test passed 73,400 checks. The accelerated 1,800-second district run covered 9,291 m in 108,000 physics steps with 324,061 checks and no failures. The 12,000 impulse trials passed 72,006 checks.
- Reviewed the coach, bay, crossing, cargo truck, tipper and 4×4 in Godot and adjusted framing and script size. The three vehicle frames in the local review folder use staged camera positions. The road, body and Urdu lettering are in-engine geometry and labels.
- Verified 73 unique signed 16-bit mono WAVs at 24 kHz, 168.59 seconds together. Maximum absolute amplitude was 0.845 on a scale to 1. The 174 dialogue checks covered playback, timing, mute and volume. Chrome detected sustained call audio on all five lines with peaks from 0.529 to 0.688. The witness test detected impact and later speech in two street encounters. All voice checks are functional. Accent and emotion still require a listener's judgement.
- MAMA, Shoaib and Ustad use stock synthetic speech with original phonetic scripts. Six impact clips combine performed [CC0 sounds](ASSET_LICENSES.md) and spoken reactions. The local 13-second conversation and 29-second school and rider samples concatenate the finished clips with short gaps, before in-game engine, distance and horn mixing.

### Delivery

- Verified the extracted 11 Web and four Windows files against the exports. Windows launched the unpacked game on an RTX A2000, reached district-ready in 423 ms and exited with code 0 after the 80-frame check.
- Web ZIP, 16,116,470 bytes, SHA-256 `BD5B81770295772DD0C1C4D3EE31706D61EF5D3C656186024D131092D6D409C1`.
- Windows ZIP, 45,023,008 bytes, SHA-256 `1B0005ED37D450E73224ADC7AF573FC626E73D7835005B229FBF36FFB82268AD`.
- All 11 files fetched from Pages matched the Web export by SHA-256. The data pack grew from 6,106,244 to 6,397,960 bytes. The hosting branch contains only the game, notices, build marker and .nojekyll.

- Live Edge played all five call turns and retained the errand after reload (218 samples). The initial live Chrome lesson test retained all three passes and showed the graduated car, but timed out on Quick drive after issuing Q immediately on the first menu telemetry. That signal can precede the end of the browser loading overlay. Updated only the test to wait for the visible menu before sending Q. The repeat passed the complete course, both reloads, automatic reverse and the return to forward driving in 272 samples on the same published build.

### Same-route live comparison

One clean Chrome session per release on this laptop. The diagnostic instrumented WebGL calls and counted browser animation callbacks, then chose Quick drive and held W for four four-second intervals. The game also logged its own five-second windows, with the opening window including entry into driving. Network time varies. These figures compare this particular route and machine.

|Measure|0.8.1|0.9.0|
|---|---:|---:|
|Ready in seconds|11.21|11.16|
|Browser animation callbacks during the drive|830|934|
|Indexed WebGL draws per callback|847|606|
|Godot FPS over three windows|46.8 / 51.4 / 51.6|53.4 / 58.4 / 58.2|
|Godot p95 frame time in milliseconds|26.3 / 25.0 / 22.2|18.6 / 18.1 / 18.1|
|Browser gaps of at least 42 ms|3|4|

Repeated limb draws and distant scenery contributed to the cost of crowded streets. Web now combines distant people into one mesh each, skips distant joint animation, shortens the Eco view, caps Eco 3D at a target width of 960 pixels and caches interface styles. The pedestrian simulation still runs. Indexed draws per callback fell 28.4%. The p95 numbers improved, although occasional pauses remain. Two startup shader checks still took about 1.06 seconds apiece, and the engine and data downloads took 4.52 and 3.85 seconds, overlapping. Startup overall was essentially unchanged.

## 0.8.1 · Dialogue and mixing · 19 December 2026

[Play](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source a1d3a04](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/a1d3a04) · [Pages 9b6e470](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/9b6e470) · [Voice production](tools/VOICE.md)

### Dialogue

- Checked all 66 final WAVs for unique sample data, signed 16-bit mono format, 24,000 Hz, duration, non-silent energy and a fade to zero at both edges. The clips total 142.05 s. Loudest raw sample was 0.753 or less on a full scale of 1. RMS ranged from 0.119 to 0.173. Listened to the opening, the call, traffic, reactions, garage, bakery and home exchanges during editing. Regional authenticity and acting remain subjective.
- The local 40-second voice preview strings selected lines together with pauses. The 13-second call preview uses the five script pauses. Both use the finished WAVs before the engine mix and remain local.
- The new dialogue test passed 160 checks for actual clip selection, pause and resume, user mute, changing street distance, engine and horn attenuation, fast payments, the five call turns and clearing queued lines. An early test quit while the audio server still held a stream and player. The test now stops playback and waits for the audio thread before quitting. The clean rerun produced no shutdown warning.
- The first market run failed at the parked hatch after restoring the bakery stop. The right door initially pointed away from the shop. The player now tries the door on the counter side first when clear. The successful path ran from the saved car at (−112, −138.2) through the door at (−112.34, −136.81) to (−113.5, −132.2). All 290 market checks passed. A fresh browser run also exercised a purchase.
- 34 headless Godot suites passed including 474 kerbside checks. The district ran 108,000 physics ticks, 324,061 checks and 30 simulated minutes with zero errors. The native Windows executable started on the RTX A2000 and exited after 80 frames with status 0.

### Delivery

Every file matched by SHA-256 after extracting both archives. The live package matched all 11 extracted Web files. The Web data pack is 6,106,244 bytes. Only the finished audio is required at runtime.

|Archive|Bytes|SHA-256|
|---|---:|---|
|Web|15,841,136|A53842EA7943F804340CDB5952A7850A8EBFB8C366F3B8FF96744B4C2203CB10|
|Windows x64|44,747,675|FF42E6BD9FBF4FD6C8820177B7D6D84E91DECA9AD7B20D4FADB620A2D27D9B71|

### Browser checks

The extracted Web game passed Chrome’s first call, sound and errand reload path, and Edge’s touch-emulated voice note, walk, driving and waypoint tests. The browser meter samples the game’s Web Audio destination. It checks for at least three samples above 0.06 per turn and no sample at full scale. It does not measure intelligibility or the speakers on a physical phone.

Public Chrome reached the first playable frames at 10.87 seconds. The five peak amplitudes seen at the Web Audio destination were 0.359, 0.691, 0.566, 0.630 and 0.533. The number of active samples in the respective turns was 6, 28, 28, 30 and 30. The driver finished the call, received directions to the bakery and retained the errand when the page reloaded. The request fit in the two caption lines.

Public Edge finished the call and a trip, earned 470 Cr, walked to the bakery, paid the shopkeeper 30 Cr and reloaded with the milk, home route and 440 Cr intact. Touch was emulated on a separate run. No physical phone was tested.

## 0.8.0 · Kerbside calls, graphics and walking · 19 December 2026

[Play the game](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Source bc2c1ff](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/bc2c1ff) · [Build identifier](https://mr-shibi.github.io/karachi-driver-street-hustle/BUILD.txt)

### Test coverage

- 33 Godot suites. The district test ran 108,000 physics ticks over 30 simulated minutes. It checked collisions and recovery, movement, boundaries, finite values and camera behavior. Dedicated checks cover both cars, groups, fare negotiation, payment, duplicate prevention, purchases, switching and disk reloads.
- 474 kerbside checks cover grid edges, both directions, all four home lanes, junctions, perpendicular stops, residual speed, reversing, impact recovery, phone actions, direct requests, call state and resume points. The first attempt exposed a Station Road save near a side street. The corrected point clears the opening. A second correction placed the return from Rose Marquee on the southbound shoulder. The waiting line at pickups was moved out of the parked car’s approach.
- 1,417 gait checks at 24, 30, 60 and 120 Hz cover foot positions, toe clearance, stance movement, stopping and the seated pose. These check the mathematical rig on level ground. Slopes, door and clothing intersections and clipped hand movements still need visual review.
- A Chrome candidate run covered the voice note, walk to the car, GPS and saved milk purchase. The extracted release passed the roadside stop and touch walking tests in Edge. A click on Answer while stopped in a junction left the phone ringing. The same click after parking by the kerb started the conversation.
- The offline copy served on localhost in Chrome passed the upgrade test. After two bookings the wallet contained 1,175 Cr. The 1,050 Cr sedan purchase left 125 Cr. After reloading, visiting Ustad, switching to the sedan and reloading once more, the driver received the 655 Cr Comfort offer. Earlier timed inputs missed the showroom or garage after the roadside spawn change. The driver now turns in from the southbound shoulder.
- The local 12-second 1280 × 720 review clip uses staged game rigs and a scripted camera. It is silent. Chrome decoded the file and advanced playback after seeking.

### Windowed stress

At 1280 × 720 with a 60 Hz limit on the RTX A2000, the final 135-second run with both street and interrupt flags completed three controlled collisions, three focus-loss and resume cycles and three family trips. It recorded 7,910 frames, 8,632 nodes, 171 MiB of static memory and zero errors. The two measured intervals averaged 56.82 and 60.00 FPS. Three earlier concurrent runs missed timed checks. Diagnostics recorded the application paused at the collision or before the scheduled interrupt. The final run avoided launching other foreground applications during the measurement. Focus loss still intentionally clears the controls and pauses play. The dedicated ten-cycle headless focus suite passed.

### Packaging

Every file in the two extracted archives matched the export directory by SHA-256. The native executable initialized the district and exited with status 0 after 80 frames. The ZIPs contain the relevant notices.

|Archive|Bytes|SHA-256|
|---|---:|---|
|Web|15,629,065|79259C84DF94688B98AF685AA6B29064EE4C1C34AFBAF6B9FF62E9FAFD10F1EE|
|Windows x64|44,535,605|1DE41E352C815E142C82FB51426FF80353B1F32736F5367478A411C7BAAD81A4|

### Live load and driving measurements

All 11 public files at [Pages revision c2060ab](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/c2060ab) matched the extracted Web ZIP by SHA-256. The following observations are from two fresh, signed-out headless Chrome sessions on this Windows laptop at 1280 × 720. Each opened the public game with telemetry enabled, waited for the loading overlay to disappear, pressed Q, waited 2.5 seconds and held W for five seconds. The WebGL instrumentation counted program links, timed API calls and sampled browser animation callbacks.

|Measurement|0.7.1|0.8.0|
|---|---:|---:|
|Data pack on disk, bytes|17,776,360|6,062,884|
|Data pack transfer including headers, bytes|17,500,618|5,784,126|
|Time until the data pack response completed|6.61 s|2.95 s|
|Time until the engine response completed|4.91 s|3.10 s|
|Time until the loading overlay cleared|57.51 s|11.64 s|
|Program links through the menu|129|51|
|Additional links when entering the street|27|5|
|Additional links during the drive|20|2|
|First in-game five-second sample, FPS|30.8|50.6|
|95th percentile frame time in that sample|124.6 ms|22.0 ms|
|Browser animation callbacks in the five-second drive|85|296|
|Longest gap between callbacks in the drive|500 ms|67 ms|

The old pack finished transferring about 51 seconds before the loading screen cleared. WebGL program status checks repeatedly blocked for seconds. Shared shaders and fewer material variants cut that wait. Two checks still took 1.29 and 1.57 seconds on the new launch. The engine transfer was unchanged at 9,681,327 bytes. The GPU, driver cache, traffic, tab focus and network can affect these times. This is one sample per build, and the car now starts closer to the kerb. The game's first sample includes the initial street view and the start of the drive. Browser callbacks measure responsiveness and do not count rendered game frames. Physical phones remain untested.

### Public playthroughs

- In a fresh Chrome session, the driver could open the phone from the initial kerb. Accelerating locked it. While stopped at a junction with MAMA calling, P, Y, M, a click on Phone and a click on Answer all left the call ringing. A second stop at the kerb allowed the same Answer click.
- In a fresh Edge session with touch emulation, the player opened the voice note, walked down the stairs, left the house, set a map pin, found the parked hatch, entered the car, changed the pin, reloaded, resumed and replayed the opening.
- Edge completed the family booking and retained one payment of 655 Cr after returning to the menu and resuming.
- Chrome took MAMA’s order, restored the errand, earned 470 Cr on a fare and walked into the bakery. Buying milk left 440 Cr. Another reload preserved the carton, route home and balance.

## 0.7.1 · Milk for Mama and map navigation · 19 December 2026

[Play on GitHub Pages](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game source 588b3d6](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/588b3d6dc834cf18385ae08eabb4068a44591fcc) · [Build identifier](https://mr-shibi.github.io/karachi-driver-street-hustle/BUILD.txt)

### Release checks

The authorized fallback is GitHub Pages, served from the root of gh-pages at e6a8657. After a clean export and extraction, all 11 public Web files matched the local release byte for byte. Files included the HTML entry, JavaScript, WebAssembly, audio worklets, game data, icons, notices and build identifier. The Windows archive matched all four original files. Its extracted executable ran for 80 frames on the RTX A2000 Laptop and exited with code 0.

|Package|Bytes|SHA-256|
|---|---:|---|
|Web|27,345,621|D4FADA1A4C61346E8AB350530B0599108048B6ACB84FC452B213A2EA33AA2ECD|
|Windows|56,252,158|FFE9404EE57D79BBA20FB2ECB4075B41A24002A9F0304C6A043A3766D8F4356F|

### Game logic

31 Godot suites passed for this revision. Waypoints and the chapter ran separately from the batch of 29. The district simulation ran 108,000 steps and passed 324,061 checks in 161.076 seconds on the test PC. The traffic test recorded no overlap or recovery faults. A separate 135-second off-screen rendered test at 1280 × 720 on the RTX A2000 Laptop ran 7,994 frames, three deliberate resumes and zero errors. Its two intervals averaged 58.21 and 60.0 FPS. The 95th percentile frame times were 17.68 and 17.35 ms with 169 and 170 MiB static memory. Economy passed 25,175 checks. The garage and free-walking suite passed 6,296.

- The map suite passed 4,801 checks. It covered taps across the district, street endpoints, map input during door motion, returning to the vehicle, fare priority, previous GPS recovery and clearing the pin.
- The 290 market checks cover all 239 counters, all eight stock types, conversation order, cancelling, moving away, payment, repeated input, low funds and mixed-ledger validation. Walking forward from the initial parking orientation reached a pier in an early test. The bakery exit view now points toward the actual counter. The same forward input passed. The morning suite passed 40 checks including old saves, the call, purchasing, restoring the bag and giving milk to Mama.
- The local 30-second development recording uses staged in-engine gameplay, selected source lines, synthetic Urdu narration and game dialogue. Travel is cut for time. Chrome decoded audio and video in the 1280 × 720 WebM. The vlog stays outside the public repository and hosted game.

### Browser tests

Each automated route opens an isolated browser context. WebGL ran on Intel UHD. The #qa fragment enables read-only console observations. First playable time is sampled after five reported frames. A separate clean Chrome visit to the plain public URL without a fragment displayed the loading screen, menu and home chapter. It took 58.069 seconds to the menu capture and reported zero console or network errors. Concurrent tests and driver initialization affect timing.

|Source|Route|First playable|Result|
|---|---|---:|---|
|Local Chrome|chapter|50.710 s|Opened the phone and voice note, walked to the parked hatch, placed a pin, found the car, cleared and replaced the pin while stopped, reloaded and replayed|
|Pages Chrome|market|52.051 s|Accepted Mama’s request, saved and reloaded, negotiated the first trip, earned 470 Cr, walked to the bakery across from campus and paid 30 Cr. Confirmed 440 Cr and the home GPS after another reload|
|Pages Edge|controls|51.639 s|Settings, fullscreen, audio, walking, mechanic inspection and key return, reverse, steering, handbrake, camera and help|
|Pages Edge|family|54.818 s|Family boarding and drop-off, 655 Cr retained after menu and restart|
|Pages Chrome|walktouch|59.552 s|800 × 450 emulated touch. Opened the walking map, dropped a pin, chose Find my car, entered the car, cleared and replaced the pin, reloaded and replayed|
|Pages Chrome|upgrade|37.687 s|Two rides, 1,175 Cr, showroom purchase, 125 Cr retained on reload. Visited the garage, switched to the sedan, reloaded and verified a 655 Cr Comfort request|

The first Chrome upgrade drive completed its first fare and stopped following a second-trip collision. Waiting longer for the family to board and crossing traffic to pass allowed a second run to finish both trips with 1,175 Cr. No save data or game state was injected.

[Touch map](docs/walking-map.png) · [Live payment](docs/bakery-receipt.png) · [Reproduction guide](DEPLOYMENT.md)

The first local automated market drive hit traffic at an intersection and stopped at 96% condition. The test now reloads the saved request before driving to align initial traffic with the ordinary first-fare test. The release code and live traffic were unchanged. The public browser test for the milk run ends with the paid order and route home. The final handoff was checked in Godot. An emulated touch screen does not establish physical phone performance. No independent playtest or competition submission is claimed.

## 0.6.0 · Rush hour · 19 December 2026

[Game source 5fdf984](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/5fdf984ef9d3dd82a725a760fa45f28a09aeb973) · [Reproduction guide](DEPLOYMENT.md). Local Web and Windows x64. Earlier reports below retain the scope of their own releases. The owner removed the wedding parking challenge in this revision.

### Career and street checks

All 29 Godot suites passed over the course of the revision. Ten relevant suites were repeated after the final clothing, helmet and staff adjustments. The district stress run used the same simulation with earlier visual details.

- 100 family trips and 600 assertions passed. Both vehicles kept their position at drop-off. The 141 passenger checks cover seating, mass, boarding, braking and one payment. The 2,022 chapter checks cover the route home, the demo, replay and restoring older career data. Economy passed 25,175 checks.
- The 239 shopfronts passed 5,499 checks covering entry, displays, counter clearance, car exclusion and the shopkeeper pool. Free walking and workshop key custody passed 6,296 checks. The service suite passed 201 checks for access and 59 voice clips.
- The first staged queue had an unrelated rickshaw at the test starting position. The capture and fixtures now clear unrelated starting traffic. Rush passed 432 checks, including initial vehicle separation, the bike threading a wide gap, refusing a narrow gap, an impatient driver pulling out, horn mute, two different callouts, cooldown and an evasive swerve. The steering planner uses local clearances and can wait in a jam.
- Passenger clearance passed 3,600 checks across 1,200 random orientations. The boundary suite passed 1,002 trials. The impulse suite passed 72,006 checks and the mixed suite passed 73,468.
- The 108,000-tick district run simulated 1,800 seconds and 9,588 metres, passing 324,061 checks in 161.371 s wall time. The separate 135 s rendered run on RTX A2000 Laptop at 1280 × 720 produced 7,993 frames. Three impact and pause cycles completed with zero errors. Intervals measured 58.2 and 60.0 FPS with p95 frame times of 18.14 and 17.51 ms. Static engine memory stayed at 159 MiB and node count at 8,245.

### Extracted release checks

|Chrome route|First playable sample|Outcome|
|---|---:|---|
|family|34.972 s|Three passengers, 600 + 55 Cr, one receipt at Rose Marquee, 655 Cr after menu and resume|
|controls|40.331 s|Settings, sound, fullscreen, mechanic search, key return, vehicle entry, brake, steering and help|
|chapter|40.069 s|Voice note, home exit, parked hatch, driving, map, reload and skip|
|homecall|50.398 s|Caller, greeting, saved bakery errand, no ride credit and peak 0.636|
|walktouch|39.285 s|Emulated touch navigation from bedroom into the car, map and replay|

Each run used a fresh local browser profile on Intel UHD. Times include initialization and can vary with concurrent work. No physical phone, human playtest, hosted page or competition submission was verified. A localhost port change starts a different Web save origin. Windows saves keep the same application name.

Windows started from the extracted package in 539 ms to district construction as measured by the game, then exited cleanly. All 4 Windows and 11 Web files matched their export folders. The local Rush hour video is a staged camera review of the project assets and traffic with a slowed motorcycle pass. Game audio was aligned afterwards. Chrome decoded both tracks at 1280 × 720 for 24 seconds.

|Archive|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|27,224,211|6D4FE290C3C6CCC69EC7793ED153752DC3E4FE986BEE2FA4A930914E456CB43C|
|Mind The Van Windows.zip|56,130,749|3AF0B3136F48C761BA6882EA2F530685CF33C4AE8D3591A7F96024CE253BCE83|

## 0.5.0 · Morning shift · 19 December 2026

[Game source 038a2b0](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/038a2b04f84f387e37cf5c5ccefb084722ff4488) · [Commands](DEPLOYMENT.md). Windows and Web remain local. This evidence covers the provisional title and the fictional neighbourhood.

- All 28 Godot suites passed. The extra door and rider assertions were rerun on the same game code. Morning passed 36 checks including both hinges, an obstructed side, seated position, pause, errand save and home delivery. Free walking passed 6,296 checks. The chapter passed 2,022. The four departure tests passed.
- The party test passed 141 checks of distinct passengers, boarding, payload, braking and recovery. The economy passed 25,175 checks. 100 wedding cycles passed 1,300 checks. All 121 stop pairs were reachable.
- Rush passed 126 checks, with a 2.24 m lateral escape. The 12 motorcycle impacts passed 21,090 checks, including rider lines with sound muted. Maximum slide was 4.38 m. Early mixed traffic tests found a queue of over 110 s. Drivers now hold farther back to yield at crossings. In the final 180 simulated seconds, 20 vehicles and 84 pedestrians completed 73,468 checks with a 1.93 s maximum wait.
- In 30 simulated minutes the district completed 108,000 ticks, 9,588 m and 324,061 checks with zero errors. This was a headless simulation. The separate 135-second rendered native interruption run initially found the game paused ahead of its first scheduled interruption and missed one trolley checkpoint. An isolated rerun completed 8,025 frames and all three resumes with zero errors. The checkpoints reported 59.59 and 59.73 FPS, p95 17.30 and 17.20 ms, 131 and 132 MiB static, and 5,833 nodes. The cause of the early pause remains unconfirmed.
- Extracted Chrome runs passed chapter (273 samples), walktouch (269), homecall (256), services (460) and upgrade (1,567). First playable samples took 31.27–45.21 s on fresh profiles. The home call registered a 0.672 Web Audio peak. After reload the bakery errand was still visible with 0 Cr and the driver offline. The city fare and paid wedding earned 1,175 Cr. Buying the sedan left 125 Cr. The saved career unlocked a 655 Cr Comfort offer.
- All 11 extracted Web files and 4 Windows files matched their export directories. The Windows executable launched. Edge decoded all 24 gallery images, verified keyboard wrap and the 390 px layout. Chrome decoded video and audio in the 54 s local 1280 × 720 WebM. It uses scripted game inputs, with original game dialogue and selected effects aligned from the event log.
- Physical phone, hosted iframe, public deployment and competition submission remain untested or pending. The occupants are stylized. Hands and legs can intersect the cabin. Passengers switch between walking and seated rigs. Sedan entry is immediate. Synthetic dialogue and simplified road physics remain audible and visible limitations.

|Local archive|SHA-256|
|---|---|
|Web|ACFC6725C4021B91A526AAD3C857530B0FD450FEC88B9FF4D7D340340CCF1ACD|
|Windows|36E2AA9C2E805CCDFF10FD080ED268EBEFA1731BFD0DC488A40A12AD6099812A|

## 0.4.0 · On foot and at Gul Garage · 19 December 2026

[Game source da9cbf1](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/da9cbf1a63e65bafa44630eced196ff4686a6a13) · [Reproduction](DEPLOYMENT.md). The owner has local builds. No public playable or submission was made.

|Local package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|24,762,907|97D8291954C79431516354352082DD472E93C9DA031F2D102542B2DA35E930D8|
|Mind The Van Windows.zip|53,669,453|553047EF2732E0908E730EF6002846DD3E8844ACB33BDAC2C72515F2714370B9|

After extraction, all 11 Web files and four Windows files matched the respective build directories by SHA-256. The Windows executable ran for 90 frames and exited 0 on the RTX A2000. District setup took 210 ms. This measures one initialization step.

### Godot checks

All 25 deterministic suites passed. The most relevant checks for this revision follow.

- **Walking and inspection** passed 6,288 checks including indoor movement, two owned vehicles, four streets, sixteen headings, exit clearance, busy and free visits, giving and collecting keys, blocked re-entry and service access. Chapter passed 724 checks, services 163, damage 112 and career integration 34.
- **Career** passed 25,175 economy checks and 100 wedding cycles using prepared poses. Routes covered 121 pairs. All four street departures using steering inputs passed.
- **Impacts** passed 1,002 crash trials, 72,006 impulse checks and 8,547 traffic and handoff checks. The district stress test advanced 108,000 physics steps, equivalent to 30 simulated minutes. It reported zero errors across 324,061 checks in 106.6 seconds of wall time.
- **Rendered interruption run** covered 135 seconds at 1280 × 720 on the RTX A2000. All three wedding cycles reached the result after simulated focus loss, resume and reapplication of input. The run logged 8,052 frames and zero errors. Both periodic readings showed 5,263 nodes and 125 MiB of engine static memory.

### Extracted Web build in Chrome

Fresh profiles on Intel UHD used loopback HTTP. Keyboard input at 1280 × 720 and held touch emulation at 800 × 450 exercised the home opening, keys, gate, walk to the hatch and entry. The keyboard test logged 180 samples and the touch test 173. Both included a reload, home GPS and replay. Results on a physical phone are unknown.

- **Shops** passed with 436 samples, including audio from the mechanic and salesperson.
- **Ownership** on the preceding 0.4.0 export [7ff0754](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/7ff07541e9371a2a5d7baabf03ee9117c48dc460) passed with 1,551 samples. The first job paid 467 Cr. After the paid wedding job the wallet held 1,164 Cr. The player bought the sedan for 1,050 Cr, parked at the garage, walked to the mechanic, handed over the keys, collected the report and switched. The final wallet held 114 Cr and a Comfort offer quoted 655 Cr. This route included browser reloads. Only the student art, mesh smoothing helper, face texture filtering and development log changed afterward. On the final export we repeated the opening, touch and service tests.
- **Performance** during these tests was 49.6–60 FPS in the logged intervals. First playable frames took 30.54–39.69 seconds in fresh profiles. Other QA processes overlapped these launches. Browser startup includes engine loading and shader compilation. Results describe this laptop and these runs only.

The local review gallery decoded all 24 staged in-engine views at 1600 × 900 in Edge. Keyboard wrap and the narrow layout passed. Chrome decoded the video and audio in the 30-second local garage demonstration. It uses a test career, timed inputs and game audio synchronized after capture. The gallery and video stay outside the source archive.

The character and hatch are still stylized. Car entry is instant and the gate changes scenes. Workshop availability and the inspection use timers. This release has no new 30-minute real-time rendering test, physical phone result or live hosting verification.

## 0.3.0 · Pehla Player · 18–19 December 2026

[Release source ed2e5b7](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/ed2e5b7a92eb5f2624f6bfac5124cfc82855fdaf) · [Reproduction](DEPLOYMENT.md). The developer’s Web and Windows archives, 15-view gallery and gameplay recordings are local. Later test and documentation changes leave the exported runtime unchanged.

|Local package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|20,543,046|9DF9ADD2F13C1F680539EC38EB14F2897B4962495B306E5EC1B94E1EAC53F97B|
|Mind The Van Windows.zip|49,449,592|D43DD38AF7826BBB2D97289C2941BA46816FE43775D084E8E0A3C0D55AD179C2|

All 11 Web files and four Windows files matched their build folders by SHA-256 after extraction. The packaged executable ran for 90 frames and exited with code 0 on Intel UHD. District construction took 238 ms. The standalone gallery decoded all 15 renders at 1600 × 900 in Edge. Keyboard wrapping and narrow layout passed.

The 30-second Pehla Player clip shows a controlled run in the game at 24 frames per second from the menu to the first online requests. The clip uses a temporary profile. Game dialogue, menu clicks and motor audio were synchronized to recorded input and speed events. Chrome decoded the video and audio locally at 1280 × 720. The WebM SHA-256 is 4DF4624084597962BCC75FB3E9DB8F05E288FB533CEEF07F6D4F2F6438DE7472.

### Chapter and driving

- All 24 deterministic Godot suites passed across the verification runs. A misplaced indentation during the last street pass prevented the career script from loading. The fixed scene was reimported and the affected checks rerun. The remaining tests use that same gameplay code.
- 722 chapter assertions include the keys and both interactions, interruption, guided walk, right-side approach, street clearances, offline spawn, campus passenger, wedding return, no extra payment, previous saves and five replays. The chapter test injects trip endpoints. The separate departure test drove from the parked position to all four exits using steering and pedals, including reversing down the starting lane. Each stopped within 0.10 m of its target with full condition and zero credits.
- GPS checked 121 pairs. 1,002 boundary trials, 25,175 economy assertions, 12,000 impulse trials and 100 wedding cycles passed. The mixed test simulated 14 traffic vehicles and 68 people for three minutes with 62,077 checks. The 30-minute district simulation ran 108,000 ticks and 324,061 checks across 10,103 m with zero errors. This test advances physics faster than real time.
- A first rendered 135-second run reached all three result screens. Its node-count baseline excluded 63 nodes created when the driver first appears. The test now constructs the shared rig before measuring, checks that a second request adds nothing, then compares the exact node count every cycle. The corrected 135-second 1280 × 720 run on the RTX A2000 rendered 7,956 frames, resumed after all three controlled interruptions, finished every delivery and held 4,895 nodes with zero errors. Two samples measured 57.61 and 59.98 FPS with 131 MiB static engine memory. The last 30-minute wall-clock rendered soak was on 0.2.2.

### Browser regression

The extracted Web archive ran over loopback in isolated Chrome profiles on Intel UHD. The keyboard route and an 800 × 450 touch emulation both opened the laptop, walked out, reached the parked hatch, began offline, opened the map, reloaded the career, replayed the opening and skipped to the car. The touch run included held touch contacts. Physical phone performance remains unverified.

|Run|First playable samples|Result|
|---|---:|---|
|Chapter, keyboard|57.27 s|Pass|
|Chapter, emulated touch|41.82 s|Pass|
|Ownership, concurrent tests|78.58 s|Timed out before the showroom turn. The car was still moving at 13.9 m/s and both payments had survived reload.|
|Ownership, isolated retry|28.36 s|Pass with the same timeout and controls|

The isolated run earned 467 Cr for the campus trip and 697 Cr for the family booking. It reloaded with 1,164 Cr, bought the sedan for 1,050 Cr at the showroom, retained the active hatch on reload, switched at the garage, then reloaded with 114 Cr, both titles and a 655 Cr Comfort fare. No credits or save data were injected. Fresh browser contexts varied substantially, with overlapping checks on the same machine. The chapter produced roughly 28–30 FPS in sampled windows. Track cold startup as BUG-03. No public host or external account was used for playback.

## 0.2.3 local preview • 18 December 2026

[Release code f4e6106](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/f4e61063ed53ce8d44f95f0f740d613fad90c9ab) · [Reproduction](DEPLOYMENT.md) · [Garage](docs/garage-visit.jpg) · [Showroom](docs/showroom.jpg) · [Near miss](docs/sidestep.jpg)

|Local package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|10,977,849|A217DA63F5D03C0739832AC908A8861D3065B702C71E1E26B0BCCAC9F09A80CD|
|Mind The Van Windows.zip|39,884,395|3FEEC1078C894BC3AF653E9AE9E804F5B7E3A1C9EE783A8E634B1D2D50C25AC6|

All 11 Web and four Windows files matched their build folders by SHA-256 after extraction. The extracted Windows application constructed the district in 198 ms on an RTX A2000 Laptop GPU, ran 90 frames and exited cleanly. The playable files and footage remain local.

### BUG-12 • Immediate reload after a wedding payment

On revision 9781f7f, a fresh Chrome profile earned 467 Cr from a negotiated City ride. A second, paid wedding brought the total to 1,164 Cr. Reloading directly from the result screen brought back the previous 467 Cr. Reproduce with the upgrade route in tests/web.cjs. The test drives the extracted build with keyboard and pointer input, including backing along the straight to reach the second pickup. It never injects a save or grants test credits.

The Web file readback alone could not ensure a completed browser storage flush. The packaged page now writes the two checksummed save slots to localStorage during the transaction. The loader also reads existing filesystem saves. It checks both sources and keeps the newest valid sequence. Four additional economy tests cover buying and switching, a delayed file write, a disabled mirror and a corrupt copy. No receipt format change was needed.

**Passed on f4e6106.** The same 467 Cr + 697 Cr was available directly after reload. At Clifton Cars the driver [bought the sedan](docs/sedan-owned.png) once and reloaded with 114 Cr and the hatch still active. The driver went to [Gul Garage](docs/both-cars.png), selected the sedan and reloaded once more. The phone then showed a [655 Cr Comfort request](docs/comfort-fare.png). Browser storage may still be blocked by privacy settings or storage limits. Windows and other browser origins have separate profiles.

### Street gameplay and shop checks

- **People** • 48,814 checks, 12 direct impacts across three vehicles, three dodges and a separate late-braking kerb strike. Checked warning, impact selection, ground pose, safe clearance, blocked boarding, recovery and muted play. The van needed an earlier brake point than the two cars. The last approach test uses each car's own braking rate.
- **Services** • 144 checks cover distance, motion, wrong counter, active bookings, wallet, switch, damage, dialogue assets and audio behaviour. In Chrome the first attempt hit a slower car 18 m from the shop. Allowing the crossing traffic to clear produced an undamaged stop, a visit with both sales advisers and a declined zero-balance purchase.
- **Career** • 25,175 economy checks, 30 integration checks, 108 damage checks and 100 wedding cycles. The 100 stop pairs, settlement, duplicate prevention, ledger replay, emergency recovery and two vehicle profiles were exercised.
- **Impacts** • 1,002 boundary trials, 1,248 impact and camera checks, 12,000 impulse trials, 8,547 traffic and handoff checks, 7,739 real actor checks, 12 bike falls, 12,495 resident checks and 1,260 clearance checks.
- **Endurance** • All 22 headless suites passed. The 30-minute simulated run covered 10,103 m in 108,000 steps. Its 324,061 checks recorded zero errors. Contacts included 66 kerbs, 13 end walls, 11 motorcycles, 10 cars, 11 rickshaws and eight pedestrians. Reported static memory stayed between 81 and 82 MiB.

### Exported browser evidence

Ten routes passed on the extracted build using Playwright, with one traffic retry. The #qa fragment logged state for assertions. Tests used disposable profiles and actual keyboard, mouse or emulated touch input.

|Route|Observed result|
|---|---|
|Chrome • upgrade|Two negotiated rides, one wedding handoff, one purchase, four reloads, one garage switch, higher fare. 1,346 samples.|
|Chrome • services|Stopped at (35.25, 65.47) with 100% condition. Audio peaks of 0.665, 0.650, 0.661, 0.672 and 0.663 during greeting, inspection, showroom greeting, price and insufficient balance. No debit.|
|Chrome • boundary|North stop −176.27 m, reverse escape −171.36 m. South stop 151.08 m, escape 145.05 m. Condition 54% then 51%, persisted, repaired to 100% and persisted again.|
|Chrome • traffic|One run failed the 0.04 m post-contact threshold at a corner hit, measuring 0.03 m from first damaged sample to rest. The unmodified retry recorded 3.79 m/s at contact, 89% condition, 1.02 m displacement and no repeated charge or damage.|
|Chrome • witness|Two encounters. Early and late peaks 0.734 / 0.672 and 0.713 / 0.681. Confirms audible output. Speech quality remains provisional.|
|Chrome • career, family, wedding|467 Cr City, 647 Cr family, practice left the career at zero. Checked reload, repeat interaction and handoff.|
|Edge • controls, touch|Settings, fullscreen, garage, steering, reverse, handbrake, audible motor, pause, help and 800 × 450 emulated touch booking and map.|

**Timing risk.** The two traffic contacts differed in angle and location. The browser reports sparse snapshots and the test cannot measure the entire slide between them. The threshold remains unchanged. Keep the failing case under observation and use the deterministic impulse and overlap suites alongside it. First playable frames took 8.57–29.89 s on the successful local profiles. Recorded browser samples ranged from 13.8 to 60 frames/s using Intel UHD with several tests running concurrently. These numbers include contention, caching and driver startup. They do not establish a device-independent frame budget.

### Rendered review

The final f4e6106 build completed 7,921 frames in 135 rendered seconds with three recoveries and zero errors. At 60 and 120 seconds the engine reported 57.08 and 59.92 frames/s, 18.73 and 17.55 ms p95, 113 and 117 MiB static memory and 4,127 nodes. This short test does not establish long-term memory stability. On the standard local URL, a separate Chrome profile reached the [offline driver phone](docs/services-phone.png) without reported errors. The server returned the correct build ID and WebAssembly MIME type.

The earlier 0.2.3 gameplay revision 9781f7f ran for 135 seconds with rendering at 1280 × 720, 8,055 frames, three controlled focus interruptions, three completed wedding cycles and zero errors. At 60 and 121 seconds the engine reported 59.31 and 59.94 frames/s, 17.95 and 17.62 ms p95, 110 MiB static memory and 4,127 nodes. The separate 30-minute rendered run below was on 0.2.2.

The local 30-second clip uses 720 staged gameplay frames at 1280 × 720. The scripted capture sets starting positions, damage and approach speed to show an inspection, repair, showroom visit, fall and escape. Dialogue clips, the alarm and impact sound were synchronized with frame events after capture. Chrome decoded the video and audio. Cuts separate the demonstration scenes. The three capture stills at the top and the clip precede the browser storage fix. The upgrade and phone screenshots show the corrected Web build. No human playtest, physical mobile test or public hosting test is claimed.

## 0.2.2 local preview • 18 December 2026

[Gameplay revision 9afede8](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/9afede81e341f596b54505c99ba9a850304cb95f) • [Reproduction](DEPLOYMENT.md) • [Street encounter](docs/exchange.jpg). Playable files and the review video remain local. The following results apply to this revision. Earlier reports below describe their own builds.

|Package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|10,382,354|0B07B4C9AB34D31ADB8B205E31C20B300C18A5235E0C2EF9DE24CCA13E1CCC92|
|Mind The Van Windows.zip|39,289,116|1184497AEE6F9391C94E0B554E79F8491DD5516C87CE8B20A5B5C382D4BF2618|

A clean export produced both archives. All 11 Web and four Windows files matched after extraction by SHA-256. The Windows app from the ZIP built the district in 186 ms at 1280 × 720 on an RTX A2000 Laptop GPU. It exited successfully after 90 frames. The local review server returned the correct build marker and WebAssembly MIME type. The normal URL opened the driver phone successfully in a temporary Chrome profile.

### Impact, crowd and regression coverage

All 20 headless suites passed with the shipped game scripts. Additional traffic-initiated checks ran against the same code after export.

- **Two-body solver** • 12,000 seeded numerical trials, 10,705 closing contacts, 72,006 checks. Linear and angular momentum were conserved within the test tolerances. No energy increases exceeded tolerance. Separating contacts did not generate impulses. At 12 m/s into a centred stationary 1,280 kg target, the hatchback, sedan and van imparted 5.99, 6.92 and 8.70 m/s respectively. Mirrored strikes produced opposite angular speeds of 0.392 rad/s.
- **Scene and traffic** • 7,739 actor checks across 37 encounters. The updated test requires displacement, damage on both sides, separation, settling and a single penalty on driver-initiated car and rickshaw contacts. The earlier immediate-stop expectation remains for direct pedestrian and motorcycle strikes. 8,547 pileup checks cover angled, rear, side and incoming hits, braking to rest, chain impacts, actual visual mesh changes, displaced courtyard cars, van handoff and rejoining. The middle car in the three-car test received front and rear damage and moved the last car 1.71 m.
- **Witnesses** • 12,497 checks. An approaching resident reached 2.23 m from the car centre and returned without crossing through people or traffic in the fixture. Covered quiet taps, a direct pedestrian hit, a wedding guest, cry and response cues, mute with caption, queue limits, cooldown, pause, no distant triggers and the synthesized waveform bounds. Ambient behaviour depends on where the player stops and available space.
- **Road stress** • 108,000 fixed physics ticks in 60 segments over 10,103 m. 1,800 simulated seconds ran in 95.61 s of wall time. 324,061 checks, zero errors. Observed 66 kerb, 11 motorcycle, 13 boundary, 10 car, 11 rickshaw and eight pedestrian impacts. Sampled engine static memory stayed at 80 MiB. Separate mixed traffic run passed 59,197 checks over 180 simulated seconds with 14 vehicles and 64 pedestrians.
- **Other coverage** • Passed 1,002 barrier trials, 1,248 camera and impact checks, 21,367 bike checks, 108 repair and damage checks, 1,260 unloading checks, 100 full wedding loops, 25,171 economy checks, 30 career integration checks, scene, road, routes, traffic, focus and handling. An intermediate wedding loop run warned of eight references at shutdown. A verbose repeat and the final full run had no such warning.

### Rendered checks

The 135-second off-screen Balanced run processed 8,093 frames with three deliberate focus interruptions and three successful wedding results. The samples showed 59.90–60.00 FPS, p95 frame time 16.79–17.23 ms, 107 MiB engine static memory and 3,900 nodes. Sound was muted in the endurance tests.

The 30-minute wall-clock run used the 0.2.2 game scripts at 1280 × 720, Balanced, 60 FPS cap, on the same Windows GPU. All **40/40 traffic impacts and 40/40 wedding results** passed. Five full district loads, 107,938 frames, 59.97 FPS overall and zero reported errors. The harness alternates the hatchback and sedan in staged crash approaches, exercises camera changes, stopping, phone, idle time, practice, van handoff, doors and trolley, then returns to the menu. It re-creates the entire game scene every eight cycles. It uses a disposable career. Standard Windows and Web play do not include these test fixtures.

- Reported windows ranged from 59.80 to 60.00 FPS with p95 frame times of 17.23–18.00 ms. Every periodic sample had 3,900 nodes. Object count ranged from 5,855 to 5,891. Engine static memory rose from 107 to 112 MiB after the first rebuild and held there across the next three reloads.
- 117 process samples at roughly 15 s intervals. Average normalized process CPU use was 2.12% of total logical processor capacity. Sampled peak 3D engine use for this process ranged from 4 to 8%. Working set ranged from 316.00 to 340.86 MiB, ending at 337.62 MiB. Private memory ranged from 390.61 to 429.18 MiB, ending at 420.79 MiB. The final values exceeded the initial warm-up readings. Periodic samples cannot rule out a slow leak or capture every transient.
- The missed trolley deadline from the earlier build did not recur. This off-screen test does not cover all desktop interruptions or guarantee the same performance in a browser.

### Browser tests on the extracted ZIP

Disposable Chrome and Edge profiles used keyboard, pointer and emulated touch input. Times are first playable samples on this machine. They include local browser setup after navigation. Browser audio metering was passive.

|Scenario|First frames|Observed result|
|---|---:|---|
|Chrome • traffic|6.853 s|Drove from the garage into an oncoming car. At the first damaged sample the hatch was still moving at 1.33 m/s. It continued 0.204 m, settled at 94% and showed a front dent with 97% power. [Impact](docs/traffic-impact.png) and [inspection](docs/traffic-dent.png).|
|Chrome • witnesses|6.168 s|Two locations. The first showed a direct contact and a cry with an audio peak of 0.669. The other produced a warning followed by an angry caption. Peaks of 0.649 and 0.590. No credit change.|
|Chrome • boundary|7.500 s|Stopped at Z −176.23 m and 151.04 m. Escaped both ends. Inspection, reload and garage repair verified 54%, 51% and 100% with unchanged wallet.|
|Chrome • career|6.601 s|420 Cr counteroffer, pickup, drop-off, 467 Cr with bonus, no duplicate on repeat, retained after reload.|
|Chrome • family|5.112 s|Paid wedding, van and equipment delivery, 647 Cr retained after replay.|
|Chrome • wedding|5.496 s|Standalone handoff and unloading passed, 0 Cr in career afterward.|
|Edge • controls|5.222 s|Web Audio peak 0.01997, settings, garage, steering, braking, cameras, fullscreen and help.|
|Edge • touch|5.209 s|Emulated touch at 800 × 450 through fare and GPS.|

### Findings and remaining limits

- **Traffic return** • Review footage showed a car drifting sideways toward its lane after the impact. The fix in 9afede8 waits near the incident and merges on a checked forward curve. Regressions verify stationary time, lateral drift, lane recovery and an obstructed player recovery location.
- **Witness test** • The first draft expected an argument after every pedestrian contact. The first location had a single affected pedestrian and no second walker within 14 m. The revised route checks the cry there and separately requires both calls next to a closer resident. This test adjustment did not change the game.
- **Review clip** • A Godot movie-writer launch with a separate recording script crashed before district creation. Capturing rendered frames without that writer worked. The local 18-second VP9/Opus clip uses scripted starting positions and a review camera. It pairs captured game frames with the game's own impact and vocal samples synchronized from logged events. It omits the continuous engine sound. Chrome decoded both tracks and verified 1280 × 720 playback. The shipped game does not use this recorder.
- **Scope** • Planar body motion, approximate panel deformation, conservative collision boxes and scripted speech and recovery. No rollover, independent occupant motion, full voice acting or authenticated real-world handling data. Physical mobile hardware is untested. No public hosting or live hosted checks. No human playtest feedback claimed.

## Historical report for 0.2.1

18 December 2026 • [0.2.1 gameplay revision cd7ae4e](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/cd7ae4e0adebbec32b54a5d27a88bf8c1433088b). See [build and test commands](DEPLOYMENT.md). Playable packages remain on the owner's PC.

|Package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|10,356,111|B4B89DE21A331D409A649AD9689D77CBE3004D745DA2BF7C7180868833EEF910|
|Mind The Van Windows.zip|39,262,873|62CB00961C2C403FFED8C5AE5B7508052A48513DC3056968D11C2E77AA911854|

Both packages came from a clean working tree. All 11 Web and four Windows files matched the respective export folders by SHA-256 after extraction. The extracted Windows game launched at 1280 × 720 on the RTX A2000, constructed the district in 175 ms and exited 0 after 90 frames. A separate 135-second rendered Godot run used the release code and simulated three focus interruptions during trolley delivery. All three checkpoints passed over 8,031 frames. Sampled windows reported 58.92–60 FPS, p95 frame times 16.8–17.85 ms, 103 MiB engine static memory and 3,051 nodes. No full 30-minute rendered test on this revision.

## Collision verification

The previous preview stopped the player's vehicle and counted bumps without changing the panels or motorcycle balance. The new version approximates panel energy, gravity-driven tip and sliding friction. The player's car still stops at contact. The collider keeps its original size as the skin deforms. Traffic cars have no individual damage system. The bike and rider use separate angular motion with shared planar clearance. Recovery is scripted. There is no full soft-body crash or human ragdoll simulation.

- **Damage and repairs** • 108 checks on the final code including all three vehicles, low speed, impact angle, mass, four directions, deformed skin, held throttle, no duplicate damage, migration from an earlier save, repair persistence, independent ownership, practice isolation, top speed and braking. No money changes on crash or repair.
- **Motorcycles** • 21,367 checks including twelve forward and reverse impacts on two opposing circuits with all three vehicles, a bike-initiated side strike, gentle contact, ground clearance, drag, remaining solid at rest and returning to the lane. Longest slide in these fixtures was 4.38 m. [Fallen bike](docs/motorcycle.jpg).
- **Driving endurance** • 108,000 ticks at 60 Hz over 60 scripted segments. 1,800 simulated seconds in 82.33 s wall time. 10,951 metres and 324,061 checks with zero failures. Recorded 91 kerb contacts, 15 motorcycles, 13 perimeter stops, 12 cars, 11 pedestrians and seven rickshaws. Static memory samples were 75 MiB. The cars stayed damaged through repeated segments.
- **Other regressions** • 1,002 crash trials, 1,248 camera checks, 5,484 actor checks, 59,197 mixed street checks, 1,260 unloading checks, 100 wedding loops, routes, road surface, scene, driving, traffic, focus, 30 career checks and 25,171 economy checks passed. All 17 deterministic suites ran during this update. The damage, fall, encounter, career and economy suites were repeated after the inspection and save-copy changes.
- **Local clip** • Verified an 18-second silent VP9 file in Chrome at 1280 × 720. The recording uses scripted approaches from selected starting positions, real gameplay physics and a separate close-up camera for the final view of the damaged hatchback. The inspection UI was added after this recording.

## Web release tests

The extracted ZIP was served on loopback. Disposable profiles used real browser inputs and the read-only #qa log. [Inspection after the first impact](docs/condition.png).

|Scenario|First frames|Result|
|---|---:|---|
|Chrome • boundary|9.772 s|North post Z −176.23 m, south wall Z 151.04 m. Stopped, held position, escaped in both directions. Keyboard and pointer inspection, 54% then 51% condition. Reload preserved damage, free garage repair restored 100% even after reload. 0 Cr throughout.|
|Chrome • career|24.033 s|Negotiated to 420 Cr. Pickup, destination, 467 Cr after bonus and reload. No duplicate payment.|
|Chrome • family|9.178 s|Paid wedding, 647 Cr retained after replay.|
|Chrome • wedding|9.236 s|Practice, park, pass controls and unload. Career balance stayed at zero.|
|Edge • controls|9.492 s|Sound signal peak 0.02276, settings, controls, garage, handbrake, overhead view, fullscreen and help.|
|Edge • touch|9.340 s|800 × 450 emulation, touch menus, online request, counteroffer, pickup state and map.|

Across 35 logged five-second windows, the engine reported 17.2–60.0 FPS on Intel UHD via WebGL 2. The highest window p95 was 65.50 ms. Some runs overlapped other tests on the same machine. Initial launch and frame times varied considerably. The normal local preview also opened in Chrome without the QA flag.

Physical mobile play remains untested. The browser test used emulation for touch. Vehicle ownership was tested in Godot. A full driven purchase through browser controls and external human usability feedback are outstanding. No public deployment, upload or competition submission.

---

## Prior 0.2.0 evidence

18 December 2026, Karachi. **0.2.0 • [0e06ee1](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/0e06ee11249050eb49e1e8ff23fb90bb0be604dd)**. Provisional title. Local review only. [Build and test commands](DEPLOYMENT.md).

## 0.2.0 packages

|Package|Bytes|SHA-256|
|---|---:|---|
|Mind The Van Web.zip|10,338,686|260BE95587599EE6BAC3B335E3752A5A8F4EAB2954B3F3D8576351CF1C11C865|
|Mind The Van Windows.zip|39,245,448|9F86EF07D9D0A33F84A90AB99FCD5563B1E83B85B58A1C6613CF832BE55330A7|

The build began with a clean checkout. All 11 extracted Web files and all four extracted Windows files matched the export folders by SHA-256. Both have BUILD.txt and NOTICES.txt. Windows x64 ran 90 frames at 1280 × 720 on the RTX A2000 and exited 0, with the district constructed in 156 ms. This is a startup check. Local review footage was captured from the same gameplay code in Godot with controlled inputs at a fixed 24 frames per second. Chrome verified the 28-second silent VP9 WebM at 1280 × 720.

## Exported Web playthroughs

Playwright used isolated profiles, ordinary inputs and the local #qa read-only state log. The browser test serves the extracted archive over loopback. Intel UHD, ANGLE, WebGL 2, Eco. Sample time includes browser page navigation, compilation and first frames. Frame windows vary with concurrent tests and caching.

|Browser and route|First frames|Observed result|
|---|---:|---|
|Chrome • boundary|9.217 s|North post stop Z −176.23 m, reversed to −171.13 m. Rear wall stop Z 151.09 m, drove out to 144.81 m. No creep under held power.|
|Chrome • career|8.501 s|370 Cr negotiated to 420. Pickup near Z 35 and drop near −112. 467 Cr including bonus, one ride after extra input and reload. Wallet, GPS and cockpit checked.|
|Chrome • family|8.574 s|Paid wedding. Drove both vehicles, door and trolley steps, 647 Cr after replay and return to career.|
|Chrome • wedding|8.800 s|Practice, park, pass controls, unload. Career balance stayed at zero.|
|Edge • controls|18.297 s|Sound signal peak 0.01996, settings, keyboard, garage, reverse, steering, brakes, overhead view, fullscreen and help.|
|Edge • touch|26.447 s|800 × 450 emulation, touch menus, online request, counteroffer, pickup state and map.|

Across 34 logged five-second windows the game reported 30.6–60.0 FPS. The highest reported window p95 was 78.61 ms. These are engine samples from these local runs. No application errors, failed requests or unexpected page errors were reported by the six scripts.

The [north post](docs/boundary.png) and [south boundary](docs/south-wall.png) checks drive from the garage in free roam. The north test hits a post before the outer wall. The south test reverses into the wall. Neither uses a teleport. The same six routes passed on ebde528, but visual inspection found the elevated rear lens looked over the wall. That prompted the camera revision and repeat.

## Roads, collision and recovery

All 15 deterministic Godot suites returned 0 on the reviewed gameplay code. The first pass on ebde528 prompted a change to the rear camera fallback. We repeated all suites, including the expanded camera tests, on that revised code.

|Suite|Observation|
|---|---|
|bounds|1,002 impacts across vehicle types, headings, direction, boundaries, fixtures, narrow and actor-sized obstacles. No penetration in the tested cases.|
|impact|1,248 checks on repeat, including 24 new rear-view visibility assertions. Feedback, no held-pedal creep, one penalty, camera clearance and escape.|
|encounters|5,484 checks. Six rickshaw cases, six car cases, 12 motorcycle cases, 12 walker or waiting-person cases and a waiting passenger. Tests recovery and passenger paths in 5° increments for hatch and sedan.|
|mixed and traffic|180 simulated seconds, 59,197 checks with 14 vehicles and 64 roadside people. Fastest bike 56.16 km/h. Longest measured stop 1.23 s in the garage fixture. Separate 90 s test with 462 stopped-agent ticks and no reported faults.|
|pavement|61 depressions, 574 crack traces and 183 fast wheel crossings. Slow-drive checks also passed.|
|routes|100 ordered pairs of stops. Nine city legs measure 147, 232, 156, 275, 495, 352, 214, 175 and 325 m. Wedding 186 m. Comfort 220 m. Distances are GPS estimates.|
|driving, scene and clearance|Steering, braking, reverse, wheel pivots, 1,000 geometric comparisons and 1,260 clearance assertions including door swing and trolley path.|
|economy and career_flow|25,171 economy checks and 30 integrated career checks. Negotiation, acceptance, pickup, payment, duplicate protection, insufficient funds, purchase, ownership, disk reload, switching and Comfort offers. The integration test positions the car at stops. Browser purchase via driving remains untested.|
|focus and loops|Ten explicit focus interruptions, input and storage cases. 100 scripted wedding cycles, 1,300 checks using injected arrival positions.|
|district_stress|108,000 physics ticks at 60 Hz, 1,800 simulated seconds. Covered 15,339 m over 60 segments in the three vehicles. 324,061 checks, zero failures. 76 kerb contacts, 56 wall contacts, 10 car, 15 rickshaw, six motorcycle and six pedestrian contacts. 74 MiB reported static memory at each 300-second sample. Wall time 83.43 s on the latest run.|

## Endurance

The 1,800-second real-time session started with the new street scene before the parked-car passing, passenger and rear camera changes. It ran headless at a 60 FPS cap and carried the earlier version stamp. The shorter runs used the 0.2.0 release code with a deliberately simulated loss of focus at second 37 of each cycle, an explicit resume and a new accelerator press. All use scripted actions and injected poses to reach the trolley, with a result deadline at second 40. They do not simulate a human driver. Static memory is the engine monitor, sampled across different moments in the cycle.

|Duration and mode|Checkpoints|Frames|Reported FPS|Window p95 ms|Static MiB|Nodes|
|---|---:|---:|---:|---:|---:|---:|
|1,800 s • headless earlier street scene|40/40|107,569|59.38–59.98|17.13–28.82|93|2588|
|90 s • headless, two interruptions|2/2|5,392|59.89–59.91|16.97–17.32|93|2588|
|135 s • rendered off screen at 1280 × 720 on RTX A2000, three interruptions|3/3|8,086|59.81–60|16.8–17.85|101|2588|

The two headless rates measure simulation scheduling only. No missed deadlines on these runs. The earlier 0.1.0 windowed miss remains documented below. Repeating 30 minutes with graphics on the exact final revision is still outstanding.

## New regression records

|ID|Observed and reproduced|Fix and remaining limits|
|---|---|---|
|07 · P1|Reported end-wall pass-through. A normal straight approach did stop in the earlier physics check. Missing prop colliders, scenery protrusions and unusually long steps could breach visible boundaries. Holding gas after a stop produced eight creep failures.|Corner bounds, bounded steps, matched props, clipped camera, throttle latch, impact notification and recovery. Tested at the perimeter and in the browser. Exact original input sequence unknown.|
|08 · P2|With the player at the garage, a vehicle waited about 153 s during a 180 s test.|Short checked detour. The same setup now waits at most 1.23 s. Arbitrary gridlock remains possible.|
|09 · P2|One pickup overlapped after recovery. A passenger crossed the body in 32 frames when the car faced the opposite direction. A first fix rejected 13 diagonal approaches.|Recompute the waiting position. Choose a clear door and reserve the approach via either bumper if necessary. Shorter sweep segments removed the false rejections.|
|10 · P2|Rear camera avoided the wall but looked above it at contact, obscuring where the vehicle stopped.|Angle downward near obstacles. Rechecked bumper and car visibility, reviewed the new frame in Chrome and drove out.|

The vehicle and character geometry is temporary. Physics uses oriented footprints with stop-on-contact and approximate tyre movement. No damage deformation or pedestrian injury is simulated. Tests cover specific cases, with no claim of exhaustive coverage. Physical mobile UNTESTED. Touch was emulated in Edge. Human playtesting, public live verification and competition submission remain outstanding. The owner requested local review only.

---

## Historical report for 0.1.0

18 December 2026, Karachi. **0.1.0 • cce4b4a**. First playable, still in development. All eight short Godot suites and five local browser scenarios passed. The half-hour test and two shorter windowed runs each missed one checkpoint. A full endurance pass remains outstanding.

## Reviewed packages

Both packages came from the clean source revision [cce4b4a6de0d7b53fca7f9f985bfe87d4120da39](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/cce4b4a6de0d7b53fca7f9f985bfe87d4120da39), before the documentation update. Both contain BUILD.txt and engine and font notices. Rebuilding may change compression timestamps and archive hashes.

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
