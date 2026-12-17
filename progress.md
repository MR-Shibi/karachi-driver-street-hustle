# Mind The Van — Development Progress

## 1. Project Overview
A browser-first Karachi cab career with a cooperative wedding delivery. Banao Express 2026. Godot 4.8 Standard, Compatibility, GDScript. Web and Windows x64. [Repository](https://github.com/MR-Shibi/mind-the-van). Work began 17 Dec 2026 at 22:57 PKT after approval. Deadline 20 Dec 2026 at 22:00 PKT.

## 2. Current Status
Phase 0. No playable build verified. 0% of release gates passed. About 70h56 left at 23:04 PKT. Verify initial Web export next.

## 3. Approved Development Plan
Estimates in active hours. Each phase depends on the preceding playable milestone. Preserve 12h flexible allowance and 4h final reserve. Protect career and wedding systems before optional polish.

|Phase|Hours|Acceptance|
|---|---:|---|
|0 Foundation|2|Fresh public history, clean startup and extracted Web build over HTTP|
|1 Driving|5|Connected district, two distinct stable vehicles, cameras, steering, braking and collisions measured|
|2A Cab career|6|Start offline with zero credits, explore, go online, negotiate, navigate, board, deliver and earn|
|2B Ownership|4|Buy a better sedan after 2–3 introductory fares, garage, premium jobs, saves and recovery verified|
|2C Wedding|5|Handoff preserves car, door arcs and trolley path reflect parking, retries, comparison and single reward|
|3 Environment|9|Karachi landmarks, guests, traffic, lighting, audio and cockpit reviewed in motion|
|4 Polish|6|Onboarding, responsive controls, assistance and replay checked with and without sound|
|5 QA|12|1,000 geometry, 100 loops, 30 min soak where possible, economy stress and no known P0/P1|
|6 Delivery|6|Reproducible web and desktop packages, evidence, release notes, live signed-out run after authorization|

## 4. Phase Completion Checklist
- [ ] 0 Foundation
- [ ] 1 Driving and district
- [ ] 2A Cab career
- [ ] 2B Ownership and persistence
- [ ] 2C Wedding booking
- [ ] 3 Environment
- [ ] 4 Polish
- [ ] 5 QA
- [ ] 6 Delivery

## 5. Detailed Task Tracker
All rows mandatory. Dependencies and acceptance follow section 3. Evidence in history and test reports.

|ID|Work|Status|
|---|---|---|
|BASE|Repository, editor, export presets and HTTP|In progress|
|WORLD-01, CAR-01/02/03|District and three vehicle profiles|Pending|
|CAREER-01, PHONE-01, CAB-01/02/03/04, GPS-01|Driver phone, requests, counteroffers and route|Pending|
|ECO-01/02, SHOP-01, OWN-01, GAR-01/02, SAVE-01, CAB-05|Ledger, garage, purchases, saves, premium eligibility|Pending|
|WED-01/02|Wedding booking, spatial puzzle, replay|Pending|
|QA-01|Automated, manual and release checks|Pending|

## 6. Development History
PKT. Each entry identifies a change, files, purpose, actual verification, limitations and next work. Use Git for exact per-file diffs.

- 17 Dec 23:04 · Phase 0 BASE · Initialized fresh documentation and exclusions. Verified empty public remote, Git identity and Godot 4.8 stable 6b1d9928d. Templates downloading. Next verify export.

## 7. Bug Tracker
Record ID, severity, reproduction, expected and actual, cause, fix, regression and status. No builds yet.

## 8. Performance Measurements
i7-11850H, RTX A2000 4 GB and Intel UHD, 32 GB RAM, Windows 11. Record version, GPU, resolution, preset, average FPS, p95 frame time, memory, load time and measured changes.

## 9. Testing Results
Pending automated, driving, collision, camera, parking, handoff, UI, storage, traffic, stress, browser and live tests. Physical mobile UNTESTED.

## 10. Asset Progress
Start from scratch. Log authorship, source, acquisition date, changes and rights before import.

## 11. Technical Decisions
Single-threaded WebGL 2 to avoid host isolation dependencies. No online accounts or real money. Save locally. Keep practice separate from career.

## 12. Deployment Information
No verified exports yet. Record commit, version, paths, checksum and public URL when authorized.

## 13. Known Limitations
Working title. Hosting, uploads to external video services and dashboard submission require separate approval. No dashboard draft.

## 14. Next Session Instructions
Read this file, check PKT and deadline, git status and log, retest last build, then continue the current task. Next create Godot presets and smoke-test the Web export.

- 17 Dec 23:07 PKT · Phase 0 BASE · Project, boot scene, mark and tools/build.ps1. Clean import and headless startup passed with standard data access after sandbox denied user storage. Remote 278df89 confirmed. Next recover interrupted template transfer and verify Web.

- 17 Dec 23:10 PKT · 2A/B ECO, CAB, OWN · scripts/career.gd and tests/economy.gd. 1,000 careers. BUG-01 P1 JSON numbers loaded as floats so valid saved vehicles failed the integer list test (2,001 failures). Fixed numeric checks. Rerun 25,171 checks, zero failures, including disk corruption recovery. Pending scene and browser integration.

- 17 Dec 23:19 PKT · 1/2C WORLD-01, CAR, GPS and WED · scripts/motor.gd, district.gd, tests/driving.gd. 1,000 seeded rectangle comparisons and 625 route pairs passed. At 22.5s the van was 7.38m short of the wall. Extended test drive to 30s retaining same collision assertion. 30 km/h stops 5.55/4.55/6.37m and estimated circles 10.01/11.34/12.25m. 3 success layouts and obstructed left door verified. Next connect rendering and input.

- 17 Dec 23:22 PKT · 1/3 WORLD · art.gd creates original mesh instances, shopfronts, palms, venue and vehicle rigs. tests/scene.gd instantiation and 4 wheels per model passed. Phase 0 boot ZIP extracted and verified with local Chrome WebGL 2 and no errors (00df25b). Next visual integration and UI.

- 17 Dec 23:27 PKT · 2A–C · main.gd and hud.gd integrate GPS, phone, earnings, garage, storefront, four cameras, passenger flow, van handoff, trolley and practice. tests/loops.gd exercised 100 wedding cycles (injected arrival poses) and 1,300 assertions passed, including repeated attempts, single payment and practice isolation. Next inspect Web output and playtest controls.

- 17 Dec 23:31 PKT · BUG-02 P0 · c4ae510 scene-only Web export omitted 5 scripts. Set both presets to all resources, excluding test and tooling paths. Extracted Chrome build now loads with zero errors. Inspected title, chase, phone, mobile. Found overexposed materials, missing arrow glyph and a notification overlap to address.

- 17 Dec 23:33 PKT · 3/4 Visual review · Rendered 1280x720 on RTX A2000. Changed clipped dash, cab geometry, light level, material response, distance batching and in-car gauge in art.gd. Replaced unsupported symbols and removed overlapping startup hint. Scene and startup tests passed. Browser recapture needed.

- 17 Dec 23:35 PKT · 3 Audio · scripts/sound.gd uses original PCM samples rendered at startup. Load and speed affect pitch, UI and job changes trigger tones, settings mute output. Headless start passed, listening and browser audio checks pending.

- 17 Dec 23:43 PKT · 3 Traffic · Added 8 low-speed local agents and nearby collision footprints in traffic.gd and main.gd. tests/traffic.gd ran 90 simulated seconds, 5,005 stopped-agent ticks and 0 overlap or recovery errors. All 100 handoffs still passed. Day 1 local practice clip captured via Godot viewport frames after Movie Maker crashed before start. Verified 720p WebM 30s, no upload.

- 17 Dec 23:49 PKT · 5 QA · tests/web.cjs and opt-in #qa local telemetry. Chrome completed 420 Cr negotiated ride, 467 Cr with bonus, balance unchanged on reload, wallet, map, cockpit and no errors. Cold startup 67.4 s, sampled windows 29.2–35.6 FPS. Earlier 30s screenshot timeout in Chrome and Edge, first draw too slow (P2). tests/soak.gd running on native a34cad5.

- 17 Dec 23:52 PKT · 3/5 art.gd and main.gd · Edge 800x450 touch emulation exercised career, online, negotiation, GPS without errors. Reduced preset shared district material and contact shading. 36.6 FPS in sample, first frames 56.9s, district construction 0.55s. Compare Chrome under matched conditions next. Previous Chrome wedding practice test reached result, zero career balance. Windows executable exited 0 after 90 frames.

- 17 Dec 23:55 PKT · 5 Career integration · tests/career_flow.gd passed 30 endpoint-injection checks, including purchase, switching, fresh disk reload, sedan handoff and 60 rapid input cycles. Fixed test exit while effects playing (four playback references) by stopping and draining audio at shutdown. Reran 100 wedding cycles, 1,300 checks, no errors or shutdown warnings.

- 17 Dec 23:57 PKT · 0/5/6 · tools/build.ps1, notices.gd, loading.html, ASSET_LICENSES.md and first-frame signal. Fixed helper parsing that dropped the notice path. Both archives contain engine notices and build identifiers. Local Chrome Intel UHD 1280x720 Eco sampled 33.8–41 FPS, first playable frames 55.9s (P2). Career, payment and reload pass. Static fetches below 1s individually, city creation 552ms. Still profiling startup.

- 17 Dec 23:58 PKT · 4 Parking · scripts/hud.gd previews both edges along the steered path, warns at static obstructions and respects the assist toggle. scripts/main.gd fits the trolley route above the unload button after Chrome screenshot showed the rear covered. Headless start passed, Web retest underway.

- 18 Dec 00:01 PKT · 3/5 · art.gd single-pass Web lighting. Same Chrome career QA now 12.58s first playable frames vs 55.90s before on Intel UHD. Windows remains on StandardMaterial. 32.4–50.4 FPS sampled. Paid once and reloaded balance. Wedding run on preceding lighting revision passed in 24.46s to first frames. Fixed ground fade and visually checked street colour. Fresh-cache timings vary.

- 18 Dec 00:02 PKT · 3 Art and QA · Original gate panels, licensed Noto Nastaliq Urdu signs and shared guest/planter geometry. Verified rendered welcome and 90 s traffic regression. Short offscreen capture reported two audio objects on immediate exit. Keep shutdown warning under review. Include OFL notice in both packages.

- 18 Dec 00:04 PKT · 2B GAR and SHOP · Reusable display platform and rotating models. First sedan preview clipped the front, adjusted camera and inspected full side view at 1280x720. Purchase and switch integration 30/30 passed. Working name retained provisionally per owner.

- 18 Dec 00:06 PKT · 5 QA · tests/clearance.gd verifies analytic door, overlap and loading strips on rotated pairs plus a walkway cut off by a wall. 1,227 checks passed. Full 7-script regression passed on current project. Earlier ongoing native soak recorded one missed trolley completion at a timed checkpoint. Investigate separately.

- 18 Dec 00:11 PKT · 5 QA · tests/focus.gd passed ten deliberate focus pauses and resumptions. Added checkpoint state to tests/soak.gd. Instrumented 225 s native repeat passed 5/5 on the newer game with 1,197 nodes. One earlier missed checkpoint remains unexplained.

- 18 Dec 00:13 PKT · 5 Browser QA · tests/web.cjs ran a3fa24b locally. Chrome career 467 Cr after reload, practice isolated, full wedding paid 647 Cr once after replay. Edge emulated touch and controls, steering, reverse, audio signal, host fullscreen and settings passed. Extracted Windows 90 frames exited 0. Earlier 30 min native soak finished 107,857 frames, 1 missed trolley result in 40 checkpoints.

- 18 Dec 00:16 PKT · 2C/5 BUG-05 P2 · In 5 new checks the initial trolley envelope could overlap a car despite a clear next step. Updated district.gd and tests/clearance.gd. All 1,260 clearance checks and all 8 suites now pass. Offset the warning and overhead view in hud.gd and main.gd. Inspected the obstruction marker at 1280×720. Re-export next.

- 18 Dec 00:17 PKT · 5 QA · focus.gd and scene.gd passed missing and unwritable storage, 20 owned-car spawn poses, conflicting controls, multi-touch interruption, rapid steering, recovery, partial and gate parking, and all 12 wheel pivots. Include imported test UID to label the next export cleanly. Owner requested local playable review only, no public deployment.

- 18 Dec 00:24 PKT · 6 REL-01 · tools/preview.cjs binds to 127.0.0.1 with an explicit file list and optional one-hour timeout. Confirmed cce4b4a build ID, HTTP 200 and WASM type, project.godot denied with 404, and Chrome career and phone start without test mode. No public deployment.

- 18 Dec 00:26 PKT · 5 QA BUG-04 · cce4b4a native 225 s had one failed checkpoint with pause active and no held input at 36.67 steps. Separate tests/soak.gd interrupt mode at 37 s retained the deadline. Windowed 90 s had another pause and one miss. Headless timed resume passed 2/2 in 5,399 frames. Full controlled retest remains open.
