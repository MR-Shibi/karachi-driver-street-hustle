# Karachi Driver Street Hustle — Development Progress

## 1. Project Overview
A browser-first Karachi cab career with an open neighbourhood. Banao Express 2026. Godot 4.8 Standard, Compatibility, GDScript. Web and Windows x64. [Repository](https://github.com/MR-Shibi/karachi-driver-street-hustle). Work began 17 Dec 2026 at 22:57 PKT after approval. Deadline 20 Dec 2026 at 22:00 PKT.

## 2. Current Status

**0.18.0 private Android build ready** | Exported and verified the local 61,855,465-byte APK from the code in 80443bb. SDK v2/v3 signatures, alignment, manifest, packaged voices and scene startup passed. 47 suites passed, including an 18,000-tick district run. Ten suites passed on extracted APK content in desktop Godot. The landscape touch simulation passed 35 checks. Balanced mobile profile on the laptop GPU averaged 59.21 FPS over two minutes and 59.94 after two seconds, with a 1.27 s startup hitch. Next verify the physical phone, offline restart, sensor direction and separate-device room connectivity. See [Android playtest notes](ANDROID_PLAYTEST.md). Live release unchanged.

**Android controls and free drive integration** | Connected buttons, wheel and calibrated tilt to lessons, home manoeuvres and free driving. Added walking stick, camera drag, saved sensitivity, tilt inversion, safe area margins and Android Back. Fixed numeric settings after JSON reload. Eco starts at a 30 FPS cap, Balanced and High target 60. After the licence, Drive with friends opens a keypad and a separate unsaved session. Direction markers track nearby drivers. Focus loss closes the room. Desktop checks passed for touch inputs, two complete game instances, connection loss and preservation of both careers.

**Direct friend rooms** | Added 15 Hz ENet free drives with a six-digit room code, one host and up to three guests. Only numeric car poses, stock IDs, brake lights, headlights and horn signals are exchanged. No licence names, dates or ledger entries. Four loopback peers passed wrong-code, malformed state, roster, timeout and reconnect tests. Requires a reachable host. No relay, matchmaking or external service.

**Android playtest 0.18.0 · export and rendering** | Android first, local testing before any release. The separate playtest package targets both ARM variants, bundles spoken names and uses the shared lightweight material path, distance batching and smaller mirrors. A signed trial export verified with Android SDK tools. Previewed the phone profile on the desktop GPU at 1560 × 720. Physical phone testing is pending.

**29 Dec 2026 · Verified 0.17.0 preview** · [Source 8705346](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/8705346451ef1d17fb429fca0918e2b00e8bd5bd) backed up on `visual-pass`. All 43 suites, 18,000 district ticks, Windows startup, Windows rush driving, Chrome keyboard and Edge touch emulation passed. Six matching before and after scenes are available locally. Windows averaged 58.69 FPS at 1280 × 720 and Chrome rush segments measured 32.8–44.1 Hz. Startup and occasional slow frames remain concerns. See [test report](TEST_RESULTS.md) for timings and hashes. Next review the local preview. Production stays on 0.16.0.

**29 Dec 2026 · Local 0.17.0 preview** · Captured 71 distinct scene and post-process programs from a fresh unmodified WebGL export. Rebuilt the exact-source warmup bank and added capture validation. Builds now read the version from project.godot. No live deployment. Next run the release suites, driving profiles and package checks.

**29 Dec 2026 · Night lighting and atmosphere** · Integrated height fog and finite light volumes up to the visible geometry in Compatibility. Added highlight extraction and diffusion at reduced resolution, a day and night colour grade below the UI, and lower windscreen glare. Kept the apartment, school and turntable clear of street haze. Checked day and night on the RTX A2000. Visual checks 186, chapter 2,022, learner 6,151 and rendering and collision equivalence 12,098 passed. A raw Chrome startup capture took 17.3 s without prewarming. Next regenerate the WebGL startup cache and verify both local exports.

**29 Dec 2026 · Planar reflections** · One mirrored camera serves the home puddles, walking showroom and rotating car inspection platform. Local rendering only. The main streets skip the pass and the parked menu caches it. Checked mirrored ray registration, layer isolation, late-loaded cars, pause and camera transitions in 174 visual checks. Services, market and upgrades passed. Compared reflected frames against the original on the RTX A2000. Next check colour, bloom, haze and browser cost.

**29 Dec 2026 · Surface and building pass** · Local development after 0.16.0. Baked original tileable aggregate and packed slope, roughness and occlusion data. Added lit window and lamp batches, balcony ironwork, air conditioners and rooftop details without changing the collision mesh or street seed. Compared ten 1280 × 720 RTX A2000 frames. Scene, pavement (61 holes, 574 cracks), damage and bazaar checks passed. Next check Web rendering and the reflective surfaces.

**0.16.0 · Live on GitHub Pages · 20 Dec 2026** · [Play Karachi Driver Street Hustle](https://mr-shibi.github.io/karachi-driver-street-hustle/). Released game source `92b4f11` to Pages `0ccca44`. All 11 hosted files matched the Web archive. Fresh Chrome and Edge sessions passed the release checks. The local 2m52s demo is ready for owner review. The contest form and video upload remain pending separate authorization.

**0.15.1 · Local playtest · 20 Dec 2026** · Kept the graphics presets, shadows and full street population. Split dense shop and residential geometry into smaller groups with their original draw distances, skipped off-camera limb work, cached HUD text measurements and lamp state, and checked the collision calculations against the previous implementation. All 42 automated suites and a separate 18,000-tick district run passed. The two-minute RTX run at 1280 × 720 averaged 59.80 FPS including startup. Intel UHD browser rush segments measured 51.8–54.2 Hz. The owner will play the build before any publication.

**0.15.0 · Local release candidate · 20 Dec 2026** · The owner chose **Karachi Driver Street Hustle**. Restored the early hatchback steering curve, tuned the buyer cars, kept low-speed control, added an optional handbrake slide and built five clockwise chowrangis with physical islands. The 36-second development vlog is local. The separate demo comes after review.

The 0.15.x playtests stayed local while the public preview ran 0.14.0. Existing save keys and the Windows data directory are retained.


## 3. Approved Development Plan

20 Dec, PKT · 0.16.0. Published the approved build, verified its contents and tested the live career before recording a separate gameplay demo. Keep the demo local until the owner approves its use.

20 Dec, PKT · 0.15.1. Profile actual rendered driving, preserve every graphics option and traffic participant, stress test both packages locally and give the owner the verified files for playtesting. Keep publication on hold.

20 Dec, PKT · 0.15.0. Compare the corner at multiple speeds and damage levels, check school response, drift and recovery, direct hits, camera sightlines, GPS, vehicles and bikes through the new islands. Verify local Windows and Web packages and capture a short development diary. Reserve the final demo and submission for separate review.

20 Dec, PKT · 0.14.0. Final pre-submission pass requested by the owner. Target stable 60 Hz in rush traffic while preserving resolution, traffic, pedestrian counts and graphics. Test late and wide cuts, manual parking in both directions, all home streets, workshop debt conversations, female driver selection, easier numeric dates, cockpit instruments, Karachi banners and wall lettering. Publish a tested game update only.

20 Dec, PKT · 0.13.0. Improve frame pacing in dense traffic, phone responsiveness, steering and startup while keeping the graphics presets and full street population. Start a fresh local career once for everyone. Preserve older slots separately. Stress test the controls, saves, collisions and rendered releases before deployment.

20 Dec, PKT. Raise all four playable limits by 20 km/h, model power and automatic shifts, verify loaded and damaged emergency stops and oblique impacts, then test the complete licence, Abbu, repair, street fare, walk-in sales, home delivery and mithai sequence. Validate signed parking, the drop-off exception and the five exact fare choices. Preserve older saves and the retired wedding challenge. Test exports before updating the approved Pages deployment.

20 Dec, PKT. The owner requested audible licence names, more realism for cars and people and faster showroom choices. Keep voice generation offline, test alternate spellings and timing on real dialogue, verify each title, price, fare class, brake response and saved condition. Inspect the models in the game. Check both exports before publishing the Web release.

20 Dec, PKT. The owner requested mandatory school before other gameplay, followed by a personalised licence. Keep three prior passes, add school-zone speed, lights and safe stopping behind a dumper, then store a role-play name and birthdate locally with the career. Remove the loading-screen R hint. Make decorated trucks easier to find, check the player can finish school on Web, check the save on reload and make a local 30–40 second gameplay vlog.

19 Dec 19:22 PKT. The owner requested three beginner lessons with a driving ustad. Practise stopping, reversing into a bay and yielding to someone crossing. Keep free driving open, persist progress and keep front and rear L boards on both owned cars until the last pass. Distinguish bike engines and brake-to-stop calls from overtakes, add heavier vehicles with Urdu verse, refine MAMA and Shoaib and compare frame times on the same drive.

19 Dec 18:48 PKT. Improve the existing voices, pronunciation, conversation timing and in-game mix. Use stock styles offline, keep all text available when muted and compare the result in the game. No new gameplay systems.

19 December, 14:19 PKT. Measure cold start separately from driving performance. Reduce Web shader stalls and texture transfer, refine the white hatch, Shoaib and residents, and keep feet planted through a stride. Allow driver phone use only when fully parked beside the road and clear of junctions. Retest both careers, saved stops, calls, walking, shopping and display performance before updating Pages.

19 December, 13:50 PKT. Add the requested parked vehicle marker, off-screen directions, walking map, and tap-to-place waypoints. Keep active bookings and milk progress intact. Verify map input and a return to the parked car in the Web build.

19 December, 12:44 PKT. Add the on-foot purchase, named dialogue, save validation and delivery first. Review the bakery scene, record a local development vlog, package both platforms, verify the extracted ZIP and publish the tested Web build. Check the public URL in clean browsers.

Earlier plan, 19 December, 12:15 PKT. Keep the whole driver career and Pehla Player. Retire the parking challenge, check both vehicles and old receipts, improve Shoaib and the residents, let riders filter safely, add queue dialogue and open the shopfronts. Review local renders before export. No public playable hosting or competition dashboard changes.

1. Rebuild the starter silhouette, lamps, glazing, hinged front doors and cabin. Verify access on both sides, seated poses, collision clearance, interruption and return to driving. Tie steps to ground distance.
2. Extend Pehla Player with a wake-up voice note, Shoaib’s response and a family call with a return-home errand. Check sound off, subtitles, repeat play and older saves.
3. Seat a group for family fares, account for passenger mass, improve traffic and people, increase density, and test changes to braking, avoidance and rider dialogue.
4. Inspect real rendered views, run local regression tests and verify fresh packages. Keep any unrelated additions subject to approval.

19 December revision for the approved art and walking work. Keep the home chapter and entire cab career. Verify free movement, exits from both owned vehicles, waiting for Rashid, key custody, inspection and repairs before packaging the revised room, student, hatch and four lanes. Ask before expanding feature scope.
Estimates in active hours. Protect the driver career and free exploration.

|Phase|Hours|Acceptance|
|---|---:|---|
|0 Foundation|2|Fresh public history, clean startup and extracted Web build over HTTP|
|1 Driving|5|Connected district, two distinct stable vehicles, cameras, steering, braking and collisions measured|
|2A Cab career|6|Start offline with zero credits, explore, go online, negotiate, navigate, board, deliver and earn|
|2B Ownership|4|Buy a better sedan after 2–3 introductory fares, garage, premium jobs, saves and recovery verified|
|2C Family fare|Revised|Direct drop-off in either car, one settlement and a route back home|
|3 Environment|9|Karachi landmarks, guests, traffic, lighting, audio and cockpit reviewed in motion|
|4 Polish|6|Onboarding, responsive controls, assistance and replay checked with and without sound|
|5 QA|12|1,000 geometry, 100 loops, 30 min soak where possible, economy stress and no known P0/P1|
|6 Delivery|6|Reproducible web and desktop packages, evidence, release notes, live signed-out run after authorization|

The first competition build requires the cab career, a zero-credit hatchback start, voluntary free roam, persistent upgrades and a paid family trip. Currency remains fictional.

### 18 December street gameplay update

Before detailed art, improve ride length, show worn roads, add tyre response, fast motorcycles and roadside people. Protect the existing economy and family trip. Verify end barriers from both directions, corner clearance, actual actor contact, pickup, recovery and stable mixed traffic. Keep temporary models while the owner reviews the proposed characters and cars.

The owner added vehicle damage and motorcycle falls before the modelling decision. Track physical wear per vehicle, inspect and repair without changing the wallet, handle both impact directions and keep other traffic clear during the fall and recovery.

Before any asset overhaul the owner also requested two-way crash damage, movement based on speed and angle, and audible street reactions with occasional verbal arguments. Exercise rear, side, oncoming, queue and venue impacts, check safe recovery and rerun the 30-minute rendered test.

### 18 December service and pedestrian update

Before detailed models, make the garage and showroom visible from the road and the phone. Require a parked vehicle at the correct location, keep free repairs and in-game sedan purchases, and give the mechanic and sales advisers spoken dialogue with Roman Urdu captions. Distinguish danger, successful evasion and impact. Test a checked fall and recovery, pickup safety, boundaries, ownership, muted play and both exports.

### Approved chapter • Pehla Player

1. **3A** Build the crossing inside a fictional Shah Latif Town block. Open all four lanes to the existing district, with kerbs, parked vehicles, surface detail, gates, wires, route finding and collision checks.
2. **3B** Model the white compact five-door starter with right-hand drive and damage support. Keep the 1,050 Cr sedan, driver phone, rides, service counters and workshop.
3. **3C** Introduce the student and the walk from his charpai past the hall and down to the street. Use the laptop with one cooling fan. Allow skipping, replay and old career continuation. Keep source photos, private artwork and real identifiers out of the repository.
4. **3D** Connect the first campus passenger, optional free roaming and the paid family ride. Verify geometry, movement, save compatibility, wallet, local Web and Windows builds. Keep hosting and submission separate.

## 4. Phase Completion Checklist

- [x] 0 Foundation
- [x] 1 Driving and district baseline
- [x] 2A Cab career baseline
- [x] 2B Ownership and persistence baseline
- [x] 2C Family ride, direct payment and demo route
- [x] 2D Six required lessons, personalised licence and career unlock
- [x] 0.15 Local handling pass, drift, five physical chowrangis and final title
- [x] 20 December development vlog, local only
- [x] 0.16 Redesigned menu, final title, release checks, Pages publication and local demo
- [ ] 3 Environment and realism
- [ ] 4 Visual and gameplay polish
- [ ] 5 Stress testing and remediation
- [x] 6 Live verification and local delivery

## 5. Detailed Task Tracker

|ID|Priority|Description and dependency|Acceptance and status|Evidence|
|---|---|---|---|---|
|RUSH-14|P0|Control and pacing, all cars and original traffic|Measure moving frames, direction changes, frame percentiles and collisions in the actual renderer.|rush_render.gd, responsiveness.gd, district_stress.gd, web.cjs|
|HOME-14|P0|Manual bays, driver and workshop credit|Check manual return and departure, saved driver choice, clear or defer udhar.|homecoming.gd, upgrades.gd, lessons.gd, roadside.gd|
|PERF-13|P0|Faster loading, traffic, parked phone and controls with a one-time fresh career|Passed 39 engine suites, rendered stress and exported Web and Windows checks.|responsiveness.gd, district_stress.gd, soak.gd, web.cjs|
|LICENCE|P0|Require six practical passes, name and date|Pass. Keyboard gates, invalid dates, saved name, mobile controls and legacy passes|lessons.gd, web.cjs|
|BASE|P0|Fresh history, engine and matching templates|Pass. HTTP Web start, native start|[Build guide](DEPLOYMENT.md)|
|WORLD-01, CAR-01/02/03|P0|Metric map, steering and obstacles after BASE|Pass baseline. Drive, brake, reverse and steer all three profiles in simulation|driving.gd, scene.gd, street.png|
|CAREER-01, PHONE-01, CAB-01/02/03/04, GPS-01|P0|Request, fare and navigation after WORLD|Pass. Stay offline, receive multiple offers, accept or counter, stop to board, receive one payout|economy.gd, web.cjs career|
|ECO-01/02, SHOP-01, OWN-01, GAR-01/02, SAVE-01, CAB-05|P0|Persistent wallet and sedan after CAREER|Pass. Buy by third city ride, prevent double spending, reload both titles, switch and unlock Comfort|economy.gd, career_flow.gd|
|FAM-01|P0|Family fare after CAB and CAR|Drop off three or four riders, pay once, retain the active car|passengers.gd, loops.gd, web.cjs family|
|RUSH-02|P1|Congestion and shops|Gap checks, honking, subtitle and mute, open counters, merchant pool|rush.gd, bazaar.gd|
|ENV-01|P1|Characters and traffic after WORLD|Street gameplay implemented. 14 moving vehicles, 68 people on the shoulders, waiting passenger, checked boarding paths. Temporary models remain|mixed.gd, encounters.gd and [render](docs/roads.png)|
|ROAD-01|P1|Street conditions and longer trips after GPS|61 depressions and 574 crack traces. 147–495 m city routes. Tyre and stop-pair checks pass|pavement.gd and routes.gd|
|WALL-01|P0|Stop and recover at end walls, corners, people and vehicles|1,002 crash trials and 1,248 camera and escape checks pass. Forward post and reverse wall stops in exported Chrome build|bounds.gd, impact.gd, web.cjs boundary|
|CRASH-01|P1|Crash consequences after WALL|Per-panel deformation, independent saves, power loss, garage repair and bike falls implemented. Rider motion remains simplified.|[Damaged car](docs/condition.png), [fallen bike](docs/motorcycle.jpg), damage.gd and falls.gd|
|CRASH-02|P1|Traffic impact and reaction after CRASH-01|Two-body impulse and spin, chain impacts, traffic and lot dents, blocked recovery and handoff tests passed|impulses.gd, pileup.gd, [oncoming car](docs/traffic-impact.png)|
|CROWD-01|P1|Witnesses and street dialogue|Temporary gestures, synthesized cries and Roman Urdu captions. Simulated and browser checks passed|reactions.gd, web.cjs witness and [street response](docs/exchange.jpg)|
|SHOP-02|P0|Physical service bays, navigation and sales staff|Pass. Parked-only actions, repairs, purchase and vehicle selection at the right counter|services.gd, [mechanic](docs/garage-visit.jpg) and [advisers](docs/showroom.jpg)|
|CROWD-02|P1|Warnings, spoken responses and safe movement|Pass. 73 voiced lines across shops, street and story, 12 direct impact tests and three dodges|people.gd, [escape](docs/sidestep.jpg) and web.cjs witness|
|UI-01|P1|Controls and feedback after FAM|In progress. Touch and keyboard baseline. Need physical device and new-player checks|focus.gd and web.cjs controls|
|3A–D|P1|Pehla Player|Playable. Four drivable exits, right-hand-drive starter, student and laptop, on-foot route, home GPS, first passenger and post-ride demo. Further realism pending.|chapter.gd, departure.gd, routes.gd, Web chapter and walktouch|
|WALK-01|P0|Walk independently, enter and leave parked vehicles and find the mechanic|Pass. 6,296 checks, two vehicles, four lanes, timed work and inspection, key return, proximity and damage guards|free_walk.gd, chapter.gd, web.cjs services|
|NAV-01|P0|Outdoors|Walking and driving pins, parked-car return and fare priority passed 4,801 checks|[Waypoints](tests/waypoints.gd)|
|SHOP-01|P0|Between rides|On-foot shopping and delivery implemented. 290 market and 40 morning checks passed|[Market](tests/market.gd)|
|PHONE-02|P0|Roadside stop, safe approach and incoming calls|Pass. The car must be stationary and parallel to either kerb outside the junction. The full in-car map follows the same rule.|[Roadside checks](tests/roadside.gd), browser roadside test|
|WALK-02|P1|Natural stride and weight shift|Pass on level ground. Feet follow distance travelled, knees bend and ankles roll through each stride.|[Gait tests](tests/gait.gd)|
|LEARN-01|P1|Three lessons, learner boards and automatic reverse|Passed in Godot and in the Chrome preview, including reload and early departure.|[Lessons](tests/lessons.gd), web.cjs lessons|
|RUSH-03|P1|Three vehicle sizes, separate motorcycle engines, stop and pass events|Inspected Urdu lettering and tested the full circuit for each new footprint.|[Rush](tests/rush.gd), [fleet](scripts/haulers.gd)|
|VOICE-01|P1|Dialogue, street calls and shop audio|73 finished lines. Playback, cue timing, captions, queue and mixer tests passed.|[Source cues](tools/dialogue.json), [playback test](tests/dialogue.gd)|
|QA-01|P0|QA after playable integration|34 Godot suites, packaged Web, focus and signed-out browser checks. Physical phone outstanding|[Test log](TEST_RESULTS.md)|
|REL-01|P0|Packaging after QA|[GitHub Pages](https://mr-shibi.github.io/karachi-driver-street-hustle/) active. All 11 hosted files match the Web package|[Instructions](DEPLOYMENT.md)|

## 6. Development History

20 Dec · 0.16.0. Reframed the title screen around the hatchback and KD emblem. Added progress for learners and a personalised return screen. Removed the title colon from the game and new build materials. Verified the local exports and published the Web files after authorization.

20 Dec · 0.15.0. Confirmed the final title, updated the KD mark, menu, Web loader, exports and local submission text. A 50 km/h coasting left turn at a fixed north junction changed from a 27.0 m steering radius to 10.6 m at tick 14. A brief handbrake input adds a recoverable slide with tyre sound and marks. Five new islands have physical kerbs, clockwise arrows and GPS guidance. Recorded a separate 36-second developer vlog.

20 Dec · Reproduced timing-sensitive wall impacts at a fixed north junction. Smoothed short steering inputs, balanced acceleration against corner load, added shallow kerb recovery, steadied the chase camera and added braking cues and end arrows. Varied the existing instanced façades and skyline, keeping the low-poly style. The post-change school test retains the original pass conditions.

20 Dec, PKT · 0.14.0. Improved steering take-up, dry low-speed cornering and camera response. Removed an extra Web depth pass, specialised plain materials, shared identical mesh vertices and batched parking paint. Kept simulation at 60 Hz and retained the existing quality presets. Added five named chowrangis, Karachi banners, Bangash Baba signs in Urdu and Roman Urdu, blue P boards on all four local streets, rendered right-hand instruments on all four career cars, numeric date boxes and saved female character and voice selection. Rashid asks about outstanding credit in person. The next fare stays in the wallet. Home parking and gate departure use pedals, steering, wall and parked vehicle collisions and explicit confirmation. Repaired cars stay in the roadside bay.

20 Dec, PKT · 0.13.0. Indexed static obstacles, reused routes while stopped, typed moving actors and moved visible pedestrian posing to once per rendered frame. The simulation still runs at 60 Hz. Menus reuse the last street frame on the GPU. Restored faster steering release and added simultaneous touch sliding. The new profile uses karachi-2 slots and leaves karachi-1 on the device. Web builds defer display cars and overlap shader compilation with district loading.

20 Dec, PKT • 0.12.0. All four career cars now have higher limits, automatic gearing, a tachometer and speed-sensitive steering. Brake and impact tests caught weak reverse acceleration after heavy damage. Raising reverse torque resolved all 21 escape failures. GPS now handles both new lane stops at all 169 origin and destination pairs. The signed parking policy grants temporary phone access at drop-off. Ustad speaks while busy, quotes repairs and can extend udhar. New drivers meet Abbu at home. The two central retail units at Clifton Cars became a walk-in car display with a staffed desk. Buyers drive home to collect mithai and choose a vehicle inside. New audio uses the existing offline tools. The game title stays provisional.

- 20 Dec, 0.11.0. Added local spoken-name assembly and licence playback, two performance cars and four new sales recordings. The original sedan and both additions use new bodywork, interior, wheels, lights and glazing. Added close-range blinking, talking gestures, jaw motion, walking sway and steering movement. Kept the previous save and receipt format, reserving ID 2 for the test van. Extra models load on first use.

- 20 Dec, PKT · Published 0.10.0, source eb8ccb4 and Pages fe76910. Chrome passed the live six lessons and licence flow with two reloads. Edge passed the home, map and car flow with emulated touch. The same chosen name appeared on the saved licence and in Ahsan’s caption. A key-label pass removed an unsupported glyph in the Web font. The 39-second local First shift MP4 has synthetic Urdu narration, staged in-game footage and English captions. No media upload or competition submission.

- 20 Dec, PKT · Added mandatory school, a fictional local licence and personalised captions. Eight voice lines no longer say the previous fixed name. Added three instructor clips. Both traffic circuits now have decorated cargo trucks and dumpers. The first dumper position jammed a stopped-car test. Moving its approach farther back reduced the longest wait in the 180-second mixed test to 2 s. Moved subtitles away from the signal and truck artwork during video review. Updated the career and waypoint fixtures to use a qualified driver.

- 19 Dec 19:50 PKT · Live Chrome passed the course with two reloads, 272 samples and tested S and W from a fresh career start. The initial automation saw three saved passes but sent Q too early on the second reload and remained on the menu. The repeat waited for the Web loading overlay to disappear. Only tests/web.cjs changed in this check. Edge passed the family call and resumed the errand on the public URL, 218 samples.

- 19 Dec 19:47 PKT · Published [0.9.0](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/279e78c) on the approved [Pages branch](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/4013b1b). Checked all 11 live file hashes. The drive used 28% fewer indexed draw calls per browser callback. Startup remains about 11 seconds on the measured laptop, with some intermittent frame gaps. Local game ZIPs, Windows files, two dialogue samples and the driving school review frames are in outputs. The public project has no raw home photos or voice preview compilation. Next test a physical phone and collect owner feedback on pronunciation.

- 19 Dec 19:40 PKT · Implemented Ustad Saleem’s practice range, automatic reverse, revised call and road clips, two performed impact sources, three bike engine timbres, larger vehicles and learner UI. Initial Chrome testing exposed a JSON numeric-type mismatch after reload. Corrected the progress validation and repeated the course with reloads after one and three passes. The second run retained both milestones. Verified the Urdu lettering in Godot and moved the coach into view. Next verify the packaged exports and compare live frame times.

- 19 Dec 19:08 PKT · Published [the voice update](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/a1d3a04) in Pages revision 9b6e470. Verified all 11 files. In a fresh public Chrome session the five lines played with a peak below 0.70 each and the milk order persisted across a reload. The remote call and traffic speech still need native speaker feedback. About 26 h 52 min remained before the competition deadline at publication.

- 19 Dec 19:03 PKT · VOICE-01. Listened to the old dry formant clips, cast stock neural voices, adjusted individual vowels and phrasing, and processed the phone, shop and street parts separately. Removed the synthesized alarm layer. Aligned captions, prices and MAMA’s pauses with the recorded lengths. The first bakery test found Shoaib facing across his parked car on a saved approach. He now tries the door facing the counter first, with the same obstruction checks. The retry passed 290 market checks. Verified 66 distinct clips and 160 playback assertions. A simple local preview concatenates the new dialogue with pauses.

- 19 Dec 14:50 PKT · 0.8.0 published to the approved GitHub Pages site. Verified all 11 live files against the extracted Web ZIP. The load test measured 11.64 s to the menu in Chrome. The local review clip shows the animated character, nearby residents and white hatch. At publication, about 31 h 13 min remained to the competition deadline. Test a physical phone next.

- 19 Dec 14:36 PKT · 0.8.0 candidate. A signed-out profile showed repeated graphics compilation stalls. Shared materials, smaller textures and distance limits reduced local first load. Changed the phone, call and in-car map checks. Moved resume spots toward the kerb and passenger queues clear of those approaches. A first test caught the Station Road save too close to a residential crossing. Moved the spot clear, then verified all 11 stops for both vehicles. Added 474 roadside and 1,417 walking checks. Chrome blocked P, Y, M and clicks while stopped at the first junction, then allowed the same call further down the kerb. The release passed its local tests. Chrome then completed two bookings, a sedan purchase, the walk to Ustad and a saved switch to Comfort.

- 19 Dec 14:08 PKT · Live verification. Retested a traffic-interrupted drive with a longer boarding pause. Two rides, purchase, garage switch and a Comfort offer passed on Pages. Verified nine English caption cues in the local player. The release keeps the same game files at 588b3d6. No dashboard activity or vlog publication.

- 19 Dec 14:04 PKT · Phases 3 and 6 · [Shop and voice changes](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/80b03f1) and [navigation release](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/588b3d6). Implemented map navigation on foot, the parked-car arrow and pins. Verified the 0.7.1 Web and Windows files, published the approved Web build to GitHub Pages and compared the 11 hosted files. Reviewed the public menu and room in a fresh browser and tested Chrome, Edge and touch emulation. A first automated market drive collided with traffic. Repeating after a normal save reload completed the purchase. The development vlog is local. 31 h 56 m to the competition deadline. Next check startup on a physical phone and retain the provisional title.

- 19 Dec 12:15 PKT · Phase 3 · Removed the old parking stages. Reused the existing family receipt. Three new queue remarks ship with a two-tone horn and a cooldown. Nine fictional faces, more articulated walkers, revised student details and 239 shopfronts are in local review. First inspection caught shadowed counters and overlapping facial accessories. Added pooled counter lights and refitted uniforms. Restored the service test after updating its expected clip count to 59.

Each linked change includes its technical diff. All times are PKT. Earlier status statements below describe their own revision.

- 17 Dec 23:04 · [278df89](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/278df89) · Phase 0 BASE · Initialized fresh documentation and exclusions. Verified empty public remote, Git identity and Godot 4.8 stable 6b1d9928d. Templates downloading. Next verify export.

- 17 Dec 23:07 PKT · [01df0bf](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/01df0bf) · Phase 0 BASE · Project, boot scene, mark and tools/build.ps1. Clean import and headless startup passed with standard data access after sandbox denied user storage. Remote 278df89 confirmed. Next recover interrupted template transfer and verify Web.

- 17 Dec 23:10 PKT · [4c73246](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/4c73246) · 2A/B ECO, CAB, OWN · scripts/career.gd and tests/economy.gd. 1,000 careers. BUG-01 P1 JSON numbers loaded as floats so valid saved vehicles failed the integer list test (2,001 failures). Fixed numeric checks. Rerun 25,171 checks, zero failures, including disk corruption recovery. Pending scene and browser integration.

- 17 Dec 23:19 PKT · [00df25b](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/00df25b) · 1/2C WORLD-01, CAR, GPS and WED · scripts/motor.gd, district.gd, tests/driving.gd. 1,000 seeded rectangle comparisons and 625 route pairs passed. At 22.5s the van was 7.38m short of the wall. Extended test drive to 30s retaining same collision assertion. 30 km/h stops 5.55/4.55/6.37m and estimated circles 10.01/11.34/12.25m. 3 success layouts and obstructed left door verified. Next connect rendering and input.

- 17 Dec 23:22 PKT · [f2f7435](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/f2f7435) · 1/3 WORLD · art.gd creates original mesh instances, shopfronts, palms, venue and vehicle rigs. tests/scene.gd instantiation and 4 wheels per model passed. Phase 0 boot ZIP extracted and verified with local Chrome WebGL 2 and no errors (00df25b). Next visual integration and UI.

- 17 Dec 23:27 PKT · [c4ae510](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/c4ae510) · 2A–C · main.gd and hud.gd integrate GPS, phone, earnings, garage, storefront, four cameras, passenger flow, van handoff, trolley and practice. tests/loops.gd exercised 100 wedding cycles (injected arrival poses) and 1,300 assertions passed, including repeated attempts, single payment and practice isolation. Next inspect Web output and playtest controls.

- 17 Dec 23:31 PKT · [171dcbe](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/171dcbe) · BUG-02 P0 · c4ae510 scene-only Web export omitted 5 scripts. Set both presets to all resources, excluding test and tooling paths. Extracted Chrome build now loads with zero errors. Inspected title, chase, phone, mobile. Found overexposed materials, missing arrow glyph and a notification overlap to address.

- 17 Dec 23:33 PKT · [bdf5091](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/bdf5091) · 3/4 Visual review · Rendered 1280x720 on RTX A2000. Changed clipped dash, cab geometry, light level, material response, distance batching and in-car gauge in art.gd. Replaced unsupported symbols and removed overlapping startup hint. Scene and startup tests passed. Browser recapture needed.

- 17 Dec 23:35 PKT · [ddb963a](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/ddb963a) · 3 Audio · scripts/sound.gd uses original PCM samples rendered at startup. Load and speed affect pitch, UI and job changes trigger tones, settings mute output. Headless start passed, listening and browser audio checks pending.

- 17 Dec 23:43 PKT · [a34cad5](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/a34cad5) · 3 Traffic · Added 8 low-speed local agents and nearby collision footprints in traffic.gd and main.gd. tests/traffic.gd ran 90 simulated seconds, 5,005 stopped-agent ticks and 0 overlap or recovery errors. All 100 handoffs still passed. Day 1 local practice clip captured via Godot viewport frames after Movie Maker crashed before start. Verified 720p WebM 30s, no upload.

- 17 Dec 23:49 PKT · [26ea145](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/26ea145) · 5 QA · tests/web.cjs and opt-in #qa local telemetry. Chrome completed 420 Cr negotiated ride, 467 Cr with bonus, balance unchanged on reload, wallet, map, cockpit and no errors. Cold startup 67.4 s, sampled windows 29.2–35.6 FPS. Earlier 30s screenshot timeout in Chrome and Edge, first draw too slow (P2). tests/soak.gd running on native a34cad5.

- 17 Dec 23:52 PKT · [56b8cdc](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/56b8cdc) · 3/5 art.gd and main.gd · Edge 800x450 touch emulation exercised career, online, negotiation, GPS without errors. Reduced preset shared district material and contact shading. 36.6 FPS in sample, first frames 56.9s, district construction 0.55s. Compare Chrome under matched conditions next. Previous Chrome wedding practice test reached result, zero career balance. Windows executable exited 0 after 90 frames.

- 17 Dec 23:55 PKT · [e4d8f17](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/e4d8f17) · 5 Career integration · tests/career_flow.gd passed 30 endpoint-injection checks, including purchase, switching, fresh disk reload, sedan handoff and 60 rapid input cycles. Fixed test exit while effects playing (four playback references) by stopping and draining audio at shutdown. Reran 100 wedding cycles, 1,300 checks, no errors or shutdown warnings.

- 17 Dec 23:57 PKT · [2e66798](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/2e66798) · 0/5/6 · tools/build.ps1, notices.gd, loading.html, ASSET_LICENSES.md and first-frame signal. Fixed helper parsing that dropped the notice path. Both archives contain engine notices and build identifiers. Local Chrome Intel UHD 1280x720 Eco sampled 33.8–41 FPS, first playable frames 55.9s (P2). Career, payment and reload pass. Static fetches below 1s individually, city creation 552ms. Still profiling startup.

- 17 Dec 23:58 PKT · [84a70e4](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/84a70e4) · 4 Parking · scripts/hud.gd previews both edges along the steered path, warns at static obstructions and respects the assist toggle. scripts/main.gd fits the trolley route above the unload button after Chrome screenshot showed the rear covered. Headless start passed, Web retest underway.

- 18 Dec 00:01 PKT · [76b7ffb](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/76b7ffb) · 3/5 · art.gd single-pass Web lighting. Same Chrome career QA now 12.58s first playable frames vs 55.90s before on Intel UHD. Windows remains on StandardMaterial. 32.4–50.4 FPS sampled. Paid once and reloaded balance. Wedding run on preceding lighting revision passed in 24.46s to first frames. Fixed ground fade and visually checked street colour. Fresh-cache timings vary.

- 18 Dec 00:02 PKT · [43d2327](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/43d2327) · 3 Art and QA · Original gate panels, licensed Noto Nastaliq Urdu signs and shared guest/planter geometry. Verified rendered welcome and 90 s traffic regression. Short offscreen capture reported two audio objects on immediate exit. Keep shutdown warning under review. Include OFL notice in both packages.

- 18 Dec 00:04 PKT · [4f9cadd](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/4f9cadd) · 2B GAR and SHOP · Reusable display platform and rotating models. First sedan preview clipped the front, adjusted camera and inspected full side view at 1280x720. Purchase and switch integration 30/30 passed. Working name retained provisionally per owner.

- 18 Dec 00:06 PKT · [a3fa24b](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/a3fa24b) · 5 QA · tests/clearance.gd verifies analytic door, overlap and loading strips on rotated pairs plus a walkway cut off by a wall. 1,227 checks passed. Full 7-script regression passed on current project. Earlier ongoing native soak recorded one missed trolley completion at a timed checkpoint. Investigate separately.

- 18 Dec 00:11 PKT · [8a7fdd0](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/8a7fdd0) · 5 QA · tests/focus.gd passed ten deliberate focus pauses and resumptions. Added checkpoint state to tests/soak.gd. Instrumented 225 s native repeat passed 5/5 on the newer game with 1,197 nodes. One earlier missed checkpoint remains unexplained.

- 18 Dec 00:13 PKT · [b18005b](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/b18005b) · 5 Browser QA · tests/web.cjs ran a3fa24b locally. Chrome career 467 Cr after reload, practice isolated, full wedding paid 647 Cr once after replay. Edge emulated touch and controls, steering, reverse, audio signal, host fullscreen and settings passed. Extracted Windows 90 frames exited 0. Earlier 30 min native soak finished 107,857 frames, 1 missed trolley result in 40 checkpoints.

- 18 Dec 00:16 PKT · [fc634ef](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/fc634ef) · 2C/5 BUG-05 P2 · In 5 new checks the initial trolley envelope could overlap a car despite a clear next step. Updated district.gd and tests/clearance.gd. All 1,260 clearance checks and all 8 suites now pass. Offset the warning and overhead view in hud.gd and main.gd. Inspected the obstruction marker at 1280×720. Re-export next.

- 18 Dec 00:17 PKT · [cce4b4a](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/cce4b4a) · 5 QA · focus.gd and scene.gd passed missing and unwritable storage, 20 owned-car spawn poses, conflicting controls, multi-touch interruption, rapid steering, recovery, partial and gate parking, and all 12 wheel pivots. Include imported test UID to label the next export cleanly. Owner requested local playable review only, no public deployment.

- 18 Dec 00:24 PKT · [6eb4338](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/6eb4338) · 6 REL-01 · tools/preview.cjs binds to 127.0.0.1 with an explicit file list and optional one-hour timeout. Confirmed cce4b4a build ID, HTTP 200 and WASM type, project.godot denied with 404, and Chrome career and phone start without test mode. No public deployment.

- 18 Dec 00:26 PKT · [12fe2da](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/12fe2da) · 5 QA BUG-04 · cce4b4a native 225 s had one failed checkpoint with pause active and no held input at 36.67 steps. Separate tests/soak.gd interrupt mode at 37 s retained the deadline. Windowed 90 s had another pause and one miss. Headless timed resume passed 2/2 in 5,399 frames. Full controlled retest remains open.

- 18 Dec 00:26 PKT · Phases 3–6 REL-01 · Review package cce4b4a. Updated README, screenshots, test evidence, licensing links, architecture, deployment, limitations and demo plan. Verified local archives against build IDs. Keep the executable and Web ZIP local. Reproduce BUG-04 next.

- 18 Dec 00:59 PKT · [f2c6d5d](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/f2c6d5d) · 1/5 BUG-07 · Owner reported crossing end walls. Reproduced missed poles, protruding scenery and long-step skips. Added bounded movement, perimeter and prop checks, impact sound and guidance, camera clipping and throttle latch. 1,002 crash trials and 1,224 camera and recovery checks pass. Previous eight creep failures fixed. Native wall screenshot shows one bump, zero speed. Ignored generated screenshot imports. Controlled 30 min headless diagnostic running on the pre-latch snapshot. Next extend rides and stress street traffic. Realism awaits owner review.

- 18 Dec 01:01 PKT · [febffd2](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/febffd2) · 2A GPS · Extended city routes to 147–495 m, introductory trip 71 to 147 m. Preserve IDs and sedan affordability. Show trip distance before accepting and turning hints when driving. All 100 stop pairs passed GPS sampling in tests/routes.gd. Economy, career, focus and driving passed. Browser drive target updated. Next add broken pavement and road users.

- 18 Dec 01:05 PKT · [a4f601a](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/a4f601a) · 1/3 Roads · pavement.gd shared seeded geometry and tyre samples. 61 hollows, 574 fracture traces, irregular kerb paint and repairs. Tyre travel, body roll, subtle speed loss and sound on hard crossings. Resolved local variable name conflict and improved surface contrast after overhead review. All 183 fast contacts and slow cases plus impact, focus and 100 loops passed. Next moving bikes and pedestrians, keeping existing provisional designs.

- 18 Dec 12:15 PKT · [d0eab98](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/d0eab98) · 3/5 Street traffic · Six motorbikes and 64 kerbside characters. Added moving collision bodies and passing checks. BUG-08 garage queue held for 153 s. Mixed test rerun 180 s, 59,197 checks, no overlap, longest stop 1.23 s. Existing traffic, impact, loops, career and focus tests passed during integration. Earlier interrupted soak ended at 1,269 s. Controlled repeat underway on pre-avoidance scene. No detailed modelling before owner review.

- 18 Dec 12:25 PKT · [ebde528](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/ebde528) · 2A/5 BUG-09 · Real actor checks caught a recovery overlap and a passenger crossing the car. Recompute the waiting position, test and reserve a clear path around either bumper, clarify keyboard and touch escape. Tightened diagonal sampling after 13 false door blocks. 5,484 encounter checks pass. A separate 108,000 tick stress drive covered 15,339 m without overlap or balance drift. Local 0.2.0 export and final regression set next.

- 18 Dec 12:32 PKT · [0e06ee1](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/0e06ee1) · 1/5 BUG-10 · Chrome south-wall stop at 151.09 m showed empty scenery beyond the wall. Changed the blocked lens to a downward clearance view. 1,248 camera and impact assertions with 24 new visibility checks and 5,484 actor checks passed. All 15 Godot suites passed on ebde528 before the camera change. Documented the extended test set, roads and controls. Local release rebuild next.

- 18 Dec 12:41 PKT · 5/6 QA and local delivery · Checked versioned ZIPs, extracted Windows startup and browser input on 0e06ee1. Verified 28 seconds of locally recorded gameplay. Passed 40/40 checkpoints on the earlier 30-minute headless scene and 3/3 on a 135-second rendered test of this revision. Detailed asset work awaits owner review.

- 18 Dec 13:07 PKT · [c806fe8](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/c806fe8) · 1/2B Damage · Owner asked for physical crash consequences before detailed modelling. Impact axis and relative energy drive body dents, lamps, trim, power loss and condition. Free garage repair and per-car saves with legacy migration. Passed 94 damage checks, economy and collision tests. Next simulate motorcycle and rider falls before exporting.

- 18 Dec 13:13 PKT · [cd7ae4e](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/cd7ae4e) · 1/5 Impact response · These changes keep the temporary models. Speed, mass and direction affect bike impulse, roll and slide, with separate rider movement, checked recovery, sound and an elevated chase view. Condition meter or I opens inspection while stopped. Tests passed 21,367 motorcycle checks across forward, reverse and side contacts plus vehicle damage, actors, career and economy. Recorded an 18-second local demonstration. Next verify the exported archives and persistent damage with real browser inputs.

- 18 Dec 13:19 PKT · [93a7819](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/93a7819) · 1/5/6 · Added per-car garage and power tests, now 108 checks. The final browser damage route reached 54%, 51% then 100% with no credit change. Verified a separate local 18 s impact clip and the release ZIPs. No public playable or concept upload. Next get owner feedback on collision behaviour before any detailed art.

- 18 Dec 13:33 PKT · [b974cb9](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/b974cb9) · Impact exchange · Implemented two-body planar impacts for traffic, rickshaws and movable parked cars. Added panel deformation, spin, braking and secondary hits. Passed 12,000 impulse trials, 37 actor encounters and 6,721 pileup checks including wedding handoff. Initial 108,000-tick street run passed before final steering transfer, scheduled for repeat. Next up are street reactions.

- 18 Dec 13:38 PKT · [5c286d0](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/5c286d0) · Street reactions · 0.2.2. Added audible synthesized cries, gestures and short Roman Urdu arguments by nearby residents. Passed 12,497 witness checks and all 20 headless suites including 30 simulated minutes. One shutdown warning on the 100 wedding loop run was absent on verbose retry. Gameplay review identified early traffic lane recovery to address. Physics commit b974cb9 verified on GitHub.

- 18 Dec 13:40 PKT · [9afede8](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/9afede8) · Road recovery · Verified 5c286d0. Review footage showed traffic sliding back to its lane during an argument. Pause damaged cars briefly near a stopped driver, merge on a forward curve and check displaced obstacles before recovery. Pileup checks increased to 8,178, all passed along with impact, encounter and witness checks. Repeated both scripted crash captures successfully.

- 18 Dec 13:49 PKT · [92a8ee8](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/92a8ee8) · Export validation · Gameplay build 9afede8 passed all 20 deterministic suites, 135 s rendered with three focus interruptions, Windows launch, eight real browser input routes and ZIP checks. Traffic initiated hits brought pileup.gd to 8,547 checks. A single direct pedestrian cry led to separate browser checks for lone and nearby witnesses. No changes to gameplay after export. A longer rendered test is running.

- 18 Dec 14:17 PKT · 3/5/6 · Endurance and release record. Completed 40/40 impact and wedding cycles over 30 minutes of rendered gameplay, including five district loads. Recorded timing and memory, verified both packages and reviewed a local traffic clip with audio. Public GitHub through 92a8ee8 verified. Future work includes physical mobile testing and owner review of art direction.

- 18 Dec 14:57 PKT · [7772aa9](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/7772aa9) · Service visits · 0.2.3 candidate. Aligned the garage with its bay, provided street and phone controls, and added staff, recorded synthetic prompts and location checks. 144 service and audio checks, 108 damage checks, 30 career checks, routes and 100 wedding loops passed. Reviewed the 3D counters. Next add advance warning, pedestrian evasion and fall response.

- 18 Dec 18:12 PKT · [9781f7f](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/9781f7f) · Added predictive warnings and screams, side steps, impact falls, protected recovery and distinct spoken replies. Fixed the van test braking distance and retained late braking as a kerb contact regression. All 48,814 pedestrian checks passed across 12 direct impacts and three escapes. Full district and export checks continue.

- 18 Dec 18:20 PKT · [416947f](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/416947f) · Service and street review on 9781f7f. All 22 headless suites, 135 rendered seconds with three interruptions, Windows startup and nine browser routes passed. New tenth browser test exposed BUG-12. Reload just after paid wedding restored 467 Cr instead of 1,164 Cr. Hold release and fix browser durability before handoff. Added local reproduction and instructions.

- 18 Dec 18:22 PKT · [f4e6106](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/f4e6106) · BUG-12 candidate fix. Mirror both checksummed saves synchronously in browser storage and restore the latest valid sequence including existing filesystem saves. Added four regression checks for stale, blocked and corrupt storage. All 25,175 economy, 30 career, 108 damage, 10 focus and 144 service checks passed. Repeat the exported two-ride test before closing the issue.

- 18 Dec 18:29 PKT · Phase 3 review · Verified public source through f4e6106, built local Web and Windows packages and reviewed the 30-second shop and street demonstration. Confirmed the two-job purchase and garage visit in a clean browser profile. Retain local-only hosting and the temporary models pending owner review.

## 7. Bug Tracker

0.15.0 · The prior lateral acceleration cap made high-speed turns widen too quickly. Reinstated the original hatchback curve and tuned each wheelbase. The turn still needs a suitable entry point. The traffic test found a motorcycle and truck sharing too little road through Gul Chowrangi. The truck opens its line earlier and bikes keep to the inside.

0.14.0 · Fixed delivery of longer cars too close to the parking-room back wall. Verified the full purchase and switch path. The hatchback stays inside the existing turning diameter test. Payment can no longer bypass a pending workshop conversation. Chrome frame pacing is still device-dependent.

BUG-15 · An experimental loader lost the WebGL uniform counter on prepared programs. Menus worked over a black street. Restoring the counter fixed the scene. Browser tests now check actual 3D pixels at the handover and after driving. Exclude the broken run from timing comparisons.

BUG-14 · Chrome rendered missing glyphs on the garage buttons. Replaced the symbols with two-line text labels. On the same pass, returning from the hatchback comparison now restores the selected upgrade.

BUG-13 · A staged rush demonstration placed the queue on top of an existing rickshaw. Corrected the capture positions and added starting overlap assertions for every actor in the three test fixtures. The 432 checks pass. No runtime collision change was needed.

[Full reproduction notes and regressions](TEST_RESULTS.md). BUG-01 saved number conversion, BUG-02 omitted exports and BUG-05 initial trolley clearance fixed. BUG-03 variable launch time remains open. BUG-04 recurred during a concurrent test. The 135 s isolated retry passed all three cycles. Keep monitoring focus loss. BUG-11 early traffic drift after contact fixed with a delayed forward merge in 9afede8. BUG-07 end boundaries, BUG-08 parked queue, BUG-09 passenger recovery and approach, and BUG-10 reversing visibility have targeted fixes and regressions. BUG-12 on 9781f7f dropped a just-earned Web payment on immediate reload. Fixed in f4e6106 and verified by earning 1,164 Cr, spending 1,050 Cr and reloading with both cars and 114 Cr. One browser impact check missed its movement threshold. The unchanged retry passed. Track contact angle and telemetry timing.

## 8. Performance Measurements

20 Dec · 0.16.0. The 90-second rendered street run averaged about 59 FPS on the RTX A2000. Chrome on Intel UHD varied with workload. See [live measurements](TEST_RESULTS.md). A locked 60 FPS remains unconfirmed.

20 Dec · 0.15.0. At 1280 × 720 on the RTX A2000 Laptop, the two-minute rendered rush test with 20 vehicles and 84 pedestrians completed 1,604 m, 40 steering events and 39 direction changes without a gameplay error. It averaged 42.94 FPS. One repeat recorded 50 paused frames immediately before a focus change. The scripted runner now ignores unrelated OS shortcut key events in the gameplay shortcut handler and explicitly stops the audio players before quitting. The release itself still accepts normal controls and pauses on loss of focus. The final 120 s run completed 1,715 m, 38 steering events, 39 cuts and two focus resumes with zero errors and a clean audio shutdown. It averaged 26.54 FPS, with a 57.68 ms p95 frame time and a worst frame of 2,001 ms. The results show substantial variation. Stable 60 FPS has not been achieved. The 36 s vlog uses fixed-step capture. It does not measure real-time performance.

0.14.0 · 1280 × 720, full traffic and original graphics. The two-minute Windows rush test on RTX A2000 Laptop averaged 59.81 FPS with startup hitches. Local Chrome on Intel UHD averaged 56.7 FPS in a one-minute traffic shuttle with one 100 ms interval. GitHub Pages in the same browser averaged 53.5 FPS driving, 57.2 switching the phone and 60 with the phone open. First playable frames took 6.477 s locally and 25.393 s on the public visit. These browser figures use animation callback intervals. A locked 60 FPS remains out of reach on this Web test.

0.14.0 · Windows at 1280 × 720, RTX A2000 Laptop GPU, 120 seconds of driving on 12 approaches. 20 traffic agents and 84 pedestrians. 7,178 frames at 59.81 FPS, p95 17.83 ms, p99 18.39 ms, maximum 400.2 ms. Distance 1,708 m with 38 changes of steering direction. The Web version uses Intel UHD on this machine. See TEST_RESULTS.md for browser timings.

0.13.0 · Back-to-back local Chrome runs at 1280 × 720 reached the first playable samples in 7.302 s and 6.016 s. In this pair the old and new builds were close in the junction, at 50.3 and 49.9 FPS, and both reached 60 FPS with the phone open. A busier machine can run much slower. The parked phone took 35 draws per frame in a separate detailed profile, down from 930. The isolated Windows test recorded 5,378 frames in 90 seconds. [Timings and caveats](TEST_RESULTS.md).

0.11.0 • The name bank uses 2,329,855 bytes. The Web pack now measures 9,916,688 bytes including dialogue, models and scripts. The isolated 90-second native test rendered 5,372 frames at 1280 by 720 with no errors. Read the timings and the earlier concurrent pause in [the report](TEST_RESULTS.md).

0.9.0 • Same live Chrome route and input as 0.8.1 on this laptop. Indexed WebGL draws per browser callback fell from about 847 to 606. Godot reported 53.4, 58.4 and 58.2 FPS against 46.8, 51.4 and 51.6 FPS. The slowest p95 sample dropped from 26.3 to 18.6 ms. There were four browser gaps of 42 ms or more against three previously. Readiness was essentially unchanged at 11.16 seconds. See [conditions and caveats](TEST_RESULTS.md).

0.8.1 • The Web pack grew by 43,360 bytes to 6,106,244 bytes. The first playable frame measurement for the live Chrome call check was 10.87 s. The voice model runs only during development.

0.8.0 • The data pack fell from 17,776,360 bytes to 6,062,884 bytes. In one clean Chrome run per build on Pages the load time fell from 57.51 s to 11.64 s. The first in-game sample improved from 30.8 to 50.6 FPS. The longest browser frame gap during a five-second drive dropped from 500 ms to 67 ms. An isolated 135-second native run on the RTX A2000 rendered 7,910 frames. Two intervals averaged 56.82 and 60.00 FPS. The node count stayed at 8,632. All three impacts and three deliberate focus interruptions passed. See TEST_RESULTS.md for live measurements and concurrent-run failures.

Windows 11, i7-11850H, 32 GB RAM, RTX A2000 Laptop 4 GB and Intel UHD. On the 0.7.1 rendered interruption test the two measured intervals averaged 58.21 and 60.0 FPS with 8,310 nodes and 169–170 MiB static memory. All three deliberate resumptions succeeded across 7,994 frames in 135 seconds. Signed-out browser starts in concurrent fresh profiles took around a minute. See [the measurements](TEST_RESULTS.md).

## 9. Testing Results

20 Dec · 0.16.0. All 42 suites passed, plus 54,011 district checks, local archive verification, Chrome and Edge live tests and a 90-second rendered trip with two focus resumes. See [results](TEST_RESULTS.md).

20 Dec · 0.15.0. All 84 controlled runs cleared the representative north turn with the restored steering curve at a 15 m lead. The earlier public motor could strike the wall at the same speed and input. Late steering can still hit the wall. The 90-second crossing test initially caught nine vehicles held in a queue at the end of the run. Earlier bike braking left clearance beside the truck. The repeat had zero faults. A separate 180-second test with 20 vehicles and 84 pedestrians recorded a longest wait of 1.93 seconds. See [current release tests](TEST_RESULTS.md).

20 Dec · Local handling patch. The 51 km/h coasting trial cleared the north turn at the 15 m marker with the edited controller. The 70 km/h trial still required braking. The 432 paired runs, school corrections, local Web and Windows checks and limitations are in [TEST_RESULTS.md](TEST_RESULTS.md).

0.14.0 · All 38 standard headless tests passed. The ten-minute simulated district run passed 108,021 assertions. A 90-second rendering soak covered two collisions and two interruptions without errors. The hatch’s controlled 25.2 km/h turn tightened from 7.42 to 6.12 m and a 90° turn went from 1.78 to 1.47 s. Windows blocked screen observation, so testing used controlled input. Verified the six lessons, female licence, leap-day input, persistence, manual parking, phone, map, negotiation, touch emulation and a public Chrome gameplay run. [Full measurements](TEST_RESULTS.md).

20 Dec · 0.14.0. District stress completed 36,000 physics ticks, 108,021 checks and 4,789 metres in 600 simulated seconds, with static memory reported at 161 MiB at both checkpoints. All six collision categories exercised. No assertion failures.

20 Dec · 0.13.0. All 39 engine suites passed across development runs and focused repeats, including 6,464 responsiveness checks and 36,000 district ticks. The extracted Web game passed lesson and licence reloads and the full phone profile. The isolated Windows run passed after two earlier runs recorded unexpected focus pauses. Keep BUG-04 under observation.

20 Dec · 0.12.0. The 38 engine suites passed across development runs and targeted reruns. The brake and collision suite passed 58,418 checks. The expanded traffic run revealed a double step on contact. After limiting the collision response to the remaining frame time, the same 36,000-tick route passed 108,021 checks. The packaged Windows build launched and closed cleanly. Local Chrome completed all six lessons, licence persistence, the walk to Abbu’s car, parking map, 760 to 710 Cr negotiation and reverse. See the [release test report](TEST_RESULTS.md) for distances, limits and Web observations.

20 Dec · 0.11.0. All 36 headless suites passed across the release and affected reruns. The new 124-check suite covers audio playback, alternate pronunciations, the dealership, independent damage and title persistence. The Web garage labels were visually checked. One automated drive encountered traffic before the showroom turn and finished the attempt at 93% condition. An unchanged retry arrived at 100%, played both new sales descriptions and price clips, rejected all three purchases with insufficient credits and returned to the street. The timing of this route depends on traffic. All 11 hosted files matched the Web package. A fresh Chrome session on the public URL passed all six lessons, issued a fictional licence, answered MAMA and detected sustained audio in all five turns including the personalised greeting. The milk order survived reload. The run recorded 686 state samples and 13.24 seconds to the first five playable samples on this connection.

20 Dec · 0.10.0. All 35 headless suites passed after updating the existing unlicensed waypoint fixture. The 108,000-tick district simulation and 90-second interrupted native run reported no errors. The final Windows build started normally. Chrome completed six lessons, registered the test driver, reloaded and opened the card on the phone. See [the report](TEST_RESULTS.md).

0.9.0 • All 35 Godot suites passed. The 3,702 learner and fleet checks cover all three exercises, each heavy vehicle along its route, pedal behaviour, engine variety and saved progress. Chrome on the exported build completed the course across two reloads, checked all five MAMA exchange turns and heard two street encounters. Edge controls and emulated touch passed. The 108,000-step district simulation completed with no overlap faults. Windows started from the extracted release.

0.8.1 • 34 Godot suites passed. The new 160 dialogue checks covered playback, natural pauses, the shop reply queue and sound levels. The 30-minute district simulation recorded 324,061 checks and zero errors. Chrome verified all five dialogue turns and errand restoration. Edge tested touch walking on the extracted game and the bakery purchase on the live site. A reload preserved the 440 Cr balance, paid milk and route home. [Audio evidence and checksums](TEST_RESULTS.md).

0.8.0 • On the public game, Chrome passed the stopped call test and saved milk purchase with 440 Cr remaining. Edge passed the 655 Cr family booking, touch walking, locating the car, stepping inside, waypoint editing and opening replay. All 33 Godot suites passed, including 324,061 district checks in 30 simulated minutes, 474 roadside checks, 1,417 gait checks, 10 focus cycles and 100 family bookings. The extracted Windows version started and exited cleanly. Edge passed keyboard, click and emulated touch paths on the Web package. Physical phone testing remains open.

31 Godot suites passed on 0.7.1. Signed-out Chrome on Pages passed the milk purchase and saved home route, plus emulated touch walking, pin placement, finding the car, entering it and changing the pin. A second Chrome upgrade drive earned 1,175 Cr and bought the sedan with 125 Cr remaining. After switching in the garage and reloading, Comfort offered 655 Cr. Edge passed the family trip and garage, controls, audio and fullscreen checks. The district stress run simulated 30 minutes. Physical phone checks remain open. See [test results](TEST_RESULTS.md).

## 10. Asset Progress

20 Dec · 0.15.0. In-house KD vector mark, final wordmark, palms, striped kerbs, lane arrows, tyre strips and a synthesised skid loop. The 36-second diary uses 864 local game frames at 24 fps, the existing offline voice tools and original mixed audio. No third-party street footage or personal photographs are in the diary.

0.12.0 adds three physical display cars, showroom staff and parents, the four-bay parking room at home, Mama’s mithai tray, signed parking, the bakery credit sign and recorded synthetic dialogue. [Showroom](docs/clifton-012.png) · [Mithai at home](docs/mithai-012.png) · [Parking map](docs/parking-012.png) · [Fare negotiation](docs/negotiation-012.png).

0.8.0 retains the original portraits and fictional neighbourhood. The car has a new fictional registration, reflector facets, roof and window seals, wheel and tyre details, rear lighting and a deeper sill. Refined hair, cheeks, ears, collars, hands, shoes and a watch. The animation rig solves knee flexion from the desired ankle position and coordinates the hips, shoulders, arms and backpack.

[Register and license sources](ASSET_LICENSES.md). Original starter, cockpit, student rig, room, home and street geometry with original texture maps. Environment props use instance batches. Bundled dialogue uses 73 original lines and two CC0 impact recordings. The lines and phonetic spellings live in tools/dialogue.json and the offline renderer in tools/render_dialogue.py. Free walking, vehicle exits and on-site garage inspection are implemented. A nine-face atlas, articulated limbs and eight stocked shop types now appear on the streets. Models remain stylized. More animation and surface work remain. OFL and engine notices travel with the packages.

## 11. Technical Decisions

- Power limits, the torque curve, shift points, gear ratios, wheel radius, weight, drag, tyre grip and panel damage feed the career driving model. Steering gets less sensitive at speed. The neighbourhood keeps a separate top speed for each car.
- Vehicle selection lives at home. The workshop handles keys, inspection and a damage-based quote. Unpaid repair credit is saved and deducted from later fares. Existing saves keep their vehicles, condition and progress.
- A stop alongside a signed parking space unlocks the phone. A completed drop-off grants access until movement. The map has its own input and remains available outdoors.

- Use separate map state for the parked car, street approach and exact tap. Current fares keep driving priority. Find my car changes the walking target without losing the pin.
- Shop receipts use a negative id and validated product index. The milk charge and delivery flag save together. The same order cannot charge again while it is awaiting delivery.

- Standard GDScript and single-threaded WebGL 2 keep the host requirements small. The trade-off is limited CPU parallelism.
- A fixed-step bicycle model supports precise parking with bounded corner motion. Wheels sample a shared road height field. Detailed tyre and suspension dynamics remain future work.
- Vehicle pairs use a planar impulse with angular and linear mass, contact friction and separate panel wear. Background damage lasts one session. Direct impacts with scenery still reject forward motion.
- Persist receipts in two local snapshots for offline play and fallback after corruption. The packaged browser page writes an immediate backup on the same origin to survive a reload before a filesystem flush. Mid-trip state resets on reload.
- Pay the family at their destination using the standard receipt. A completed trip to stop 4 still enables Ahsan’s home scene. See [architecture](ARCHITECTURE.md).

## 12. Deployment Information

20 Dec 2026 · Renamed the repository to karachi-driver-street-hustle at the owner's request. Git history, the gh-pages build and browser save keys are unchanged. Updated the public homepage, Git remotes, documentation, browser test, local poster and demo end card. Verified all 11 hosted files and Chrome startup at the new address.

[Play 0.16.0](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Game 92b4f11](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/92b4f11) · [Pages 0ccca44](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/0ccca44). Verified at 21:12 PKT. The repository and on-disk save directory retain their original identifiers.

Historical 0.14.0 · [Game source d645c62](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/d645c62) · [Pages e7f8ce2](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/e7f8ce2)

20 December 2026, 16:32 PKT. All 11 files fetched from GitHub Pages matched the extracted Web release by hash. Existing 0.13 careers carry over. No competition submission or video upload.

[Play version 0.13.0](https://mr-shibi.github.io/karachi-driver-street-hustle/) from the gh-pages branch at [bf1ddba](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/bf1ddba). [Game source 7b48f3a](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/7b48f3a) produced the packages in build/7b48f3a. All 11 hosted files matched the extracted Web ZIP. [Checksums and evidence](TEST_RESULTS.md) · [Build procedure](DEPLOYMENT.md). The competition form and video uploads remain untouched.

## 13. Known Limitations

See [current limitations](KNOWN_ISSUES.md). This is a small stylized prototype. Gate transitions, instant entry for the three upgrades, articulated limbs and the timed inspection remain visible simplifications. The driving school uses a practice course. Belt and mirror checks are prompts. Speaker delivery is synthetic apart from the performed impact effects. Web distant crowds switch to a single silhouette per person. The local Morning shift gallery has 24 in-engine views. The 54-second clip uses captured gameplay and game audio aligned afterwards. The garage demonstration uses timed inputs and game audio aligned after capture. Live mirrors, complex traffic signals, broader city, online multiplayer and polished character animation are deferred to protect the career and family trip. The 0.7.1 vlog uses staged game footage with synthetic Urdu narration and cuts between locations. The shops and streets clip combines staged game footage with the game's own synchronized dialogue and effects. People use scripted falls, synthetic voices and temporary models. A plug diagnosis reflects panel wear. The local traffic clip shows two staged impacts, actual gameplay physics, a witness and a pileup. Original synthetic effects were aligned from the event log. The collision clip shows 0.2.1 damage and motorcycle behaviour. The street test clip uses 0.2.0. Day 1 wedding footage is from the earlier prototype build for this competition. The owner confirmed the release title on 20 December.

## 14. Next Session Instructions

1. Check PKT and the 20 Dec 22:00 deadline. Read this file, git status -sb and git log -5 --oneline. Confirm the working game and clean source against the latest push.
2. The character, home, street and car direction has owner approval. Keep large tool installations subject to separate approval. Keep BUG-04 under observation. The 0.2.2 full rendered run and 0.4.0 controlled focus test passed. Keep new features subject to explicit owner approval.
3. Monitor Web shader and frame times using the profile test. Keep the browser upgrade test as a regression. Next compare first-contact and rest telemetry at different browser input timings. Test mobile landscape on hardware, blocked storage, focus recovery, difficult turns and character clearance. Use the human checklist in [competition notes](SUBMISSION.md).
4. Review the 2m52s local demo and the live game with the owner. Keep video uploads and the competition form pending explicit authorization. Use the build identifier and archive hashes in TEST_RESULTS.md.

- 18 Dec 19:58 PKT · 3A • Approved scope recorded and three original material textures imported. All three drivetrains passed the scene test.

- 18 Dec 20:03 PKT · 3A • Replaced one block with the chowk, homes, lights, utilities, collidable vehicles and four exits. Campus retains stop 3, home adds stop 10. GPS 121 pairs plus four lane sweeps, scene and 1002 crash checks passed.

- 18 Dec 20:05 PKT · 3A • Rendered four street cameras and exterior. Fixed a carried transform on the roadside slabs and an adjoining wall covering the gates. Reviewed the corrected local Godot frames.

- 18 Dec 20:08 PKT · 3B • Custom body and window sections, two-tone dashboard, animated wheel pivots, folding damage and functional instruments. Rendered cockpit and street, fixed dashboard occlusion. Scene, 108 damage, 8547 collision, 144 service and 30 career checks passed. Earlier district run completed 108000 ticks with no errors.

- 18 Dec 20:14 PKT · Synthesized demo, chai, campus and return-home lines locally with corresponding Roman Urdu text. All 40 lines loaded and 152 service and voice assertions passed.

- 18 Dec 20:17 PKT · Reviewed local Godot frames of the new apartment and the original articulated student. Mapped a fictional character texture onto sculpted head geometry. Kept the laptop and one fan on the charpai, changed bedding and lighting after review. Scene integration follows.

- 18 Dec 20:21 PKT · Added playable intro, keys, guided walk to the right-hand seat, optional skip, Home GPS and wedding-inspired demo with persistent progress. Old saves and quick drive remain available. Standalone chapter 389 checks, career 30, economy 25,175 and focus checks passed. Added browser input cases for release verification.

- 18 Dec 20:25 PKT · Reviewed the actual in-game home and driver-side walk. Added switchable night lighting, the starter’s damage-sensitive beam and shared shaped walking figures. 68 residents now include four walkers near home. New lighting and residents passed 62,077 mixed checks, 48,814 pedestrian tests, 389 story checks and 152 service checks. The earlier 3176849 export passed both intro browser routes.

- 18 Dec 20:29 PKT · Added a miniature two-bay scene to the screen, soft tyre shadows, shaped reflector trim, roof tanks, wiring, curb weathering and litter. Corrected a street mesh indentation error found during capture and reran chapter and career successfully. Chapter checks now include all four resident paths and lighting settings, 716 passed. Starting release verification.

- 19 Dec 01:44 PKT · Each of three timed tests reached the result with 4,895 nodes. The old baseline of 4,832 was recorded before constructing the driver. Prepare once before measuring, verify a second request reuses him, and keep exact per-cycle equality. 722 chapter checks passed including five replays without node growth. Repeating timed runs and the browser purchase route separately. No changes to packaged code.

- 19 Dec 01:48 PKT · Delivered local Web and Windows ed2e5b7. Live steering inputs cleared four lanes with no damage. All 24 deterministic suites, the isolated ownership route and both browser intro routes passed. 135 s controlled focus run finished 7,956 frames without errors. The earlier concurrent timeout and variable startup are recorded in TEST_RESULTS.md. Checked playback of the 30 s local opening clip and all 15 gallery views. The title remains provisional.

- 19 Dec 02:05 PKT · Approved movement and workshop scope. Replaced scripted footsteps with free indoor and outdoor controls and physical car entry. Added an open garage, limited wait, key custody, on-site inspection and guarded repairs. Fixed the home checkpoint and brought the passenger test online after a menu reset. Passed 6288 walking, 724 chapter, 163 service, 112 damage, 34 career checks and four departure drives. Browser and visual review next.

- 19 Dec 02:12 PKT · New bedding folds, fabric and plaster materials, marble stair flight, student appearance and gait, textured facades and lane lighting. Revised white hatch lights, wheel trim and cockpit. Added visible key exchange before Rashid walks out. Gameplay revision fddfca4 passed Chrome keyboard, touch and on-site service routes. This revision passed free walk, chapter, departure, service, damage and career suites. Running the remaining tests and checking packages locally.

- 19 Dec 02:23 PKT · Verified 7ff0754 in four Chrome routes, both archives, 25 suites and three interrupted wedding runs. The staged close-up exposed a jagged beard, floating collar edge and noisy face. Adjusted hair and jaw contours, skin texture filtering, clothing, straps and arm surfaces. Checked three angles and rerendered the gallery. Scene, free walking, chapter, all four departures, services, damage and career checks passed. Re-export the refined version locally.

- 19 Dec 02:28 PKT · Verified and delivered local 0.4.0 build da9cbf1. All 25 suites passed, including 6288 walking and key custody checks, 108000 simulated district ticks and four steering departures. Three controlled interruptions passed over 8052 rendered frames. Fresh Chrome profiles passed the chapter, touch emulation and full shop visit. Checked packaged files, Windows startup, 24 gallery views and the 30 s inspection video. Next refine motion and cold loading within approved scope. New features need owner approval.

- 19 Dec 02:52 PKT · Replaced overlapping lamps and continuous hatch sides with fitted glazing, hinged doors, sill and trim. Checked driver hand targets and side-dependent door clearance in local renders. Fixed the return-home test to wait for the physical exit. Free walking 6295, chapter 724, services 163, damage 112, career 34 checks and all departures passed. The sedan still uses the original entry.

- 19 Dec 02:55 PKT · Added local synthetic voice notes, road lines and an answerable call between rides. Deliver milk without spending credits or changing bookings. Rendered the room, phone, call and order. Passed 22 story checks including interruption, legacy loads and practice isolation. All 56 sounds passed service checks. Chapter, walking, career and economy checks passed.

- 19 Dec 03:00 PKT · Three hatch passengers or four sedan passengers queue, board in order and change vehicle mass, acceleration, braking and impact response. Family, career, chapter, encounters, walking, damage and 100 wedding cycles passed.

- 19 Dec 03:07 PKT · 0.5.0 candidate. Twenty moving vehicles and 84 residents. Refined hatch pillars, curved traffic bodies, clothed passengers, rider geometry, brake and swerve prediction, and rider and passing lines. Fixed a crossing deadlock by leaving space before passing a stopped car. The 180 s simulation finished with 1.93 s maximum wait, no overlaps. The 300 s district stress run and targeted render retests passed.

- 19 Dec 11:45 PKT · Verified 0.5.0 game source 038a2b0 and the extracted Web and Windows releases. Added regression checks for the seated position, opening and blocking both doors, and speech in all twelve motorcycle collisions. Local review only. Next work is cold start, focus stability and visual refinements within the approved scope.

- 19 Dec 12:24 PKT · [5fdf984](https://github.com/MR-Shibi/karachi-driver-street-hustle/commit/5fdf984ef9d3dd82a725a760fa45f28a09aeb973) · Phase 3 local release 0.6.0. The family booking pays once at the marquee. Tested all entrances and updated resident faces, clothing, poses and horns. Verified the Windows and Web archives, five Chrome flows and a local 24 s staged video. See TEST_RESULTS.md for hashes, limitations and the new fixture regression. 33 h 36 m remaining. Next improve Web startup and test on a physical phone. Keep the title provisional and public hosting on hold.

- 19 Dec 12:44 PKT · Phase 3. Replaced the old nickname in speech and captions. Added 8 products, counter interaction and receipt checks. Fixed the view on exit after a straight walk reached a pier. Tested the connected walk again and captured the shop, payment, bag and home in Godot. Next verify both packages and the public URL.
