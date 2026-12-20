# Build, verify and release

**Karachi Driver Street Hustle 0.16.0** · [Play on GitHub Pages](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Read the hosted build ID](https://mr-shibi.github.io/karachi-driver-street-hustle/BUILD.txt)

## Prerequisites

Use Godot 4.8 Standard with exact matching Web and Windows templates. The runtime needs WebAssembly and WebGL 2. Install no editor to play a finished build. The source project uses GDScript, GL Compatibility, a 60 Hz simulation and single-threaded Web exports. PowerShell 7 and Git are used for packaging. Node.js with Playwright and installed Chrome and Edge are optional test dependencies.

## Build from the project root

```powershell
./tools/build.ps1 -Godot godot -Windows
```

Use the packaging script for the Web build. Its loading page includes the immediate save backup used by the reload checks. The script imports resources, generates engine and dependency notices, exports both formats and prints checksums. It puts outputs in a build subfolder named after the Git revision. Builds from a working tree with changes receive a `-release` suffix. A source archive without Git metadata is labeled local. Omit -Windows for a browser-only export. On Windows, use the console executable of the Godot editor for automated builds.

The builder preloads the WebAssembly and game pack. With the exact supported Godot Web wrapper, it also requests the faster GPU and prepares 35 matching shader programs during scene creation when parallel compilation is available. Other browsers keep the normal linking path. To test the normal linker use `?cold=1`. New engine wrappers skip this extra step until reviewed.

To regenerate the optional program data, set `MTV_STOCK_WEB=1`, build and extract Web, then run `node tests/web.cjs EXTRACTED startup chrome build/capture` followed by `node tools/pack_programs.cjs build/capture/timing.json`. Unset the variable, rebuild and check the school, home, phone and district screenshots. The export step changes only the packaged JavaScript.

## Local QA

A fresh browser context must pass all six classes. The browser suite uses the real pedals, fills a fictional licence, and in lessons mode checks two reloads and views the saved card from the menu and phone. The other career test fixtures start with an issued licence. No names or birthdates appear in the QA trace.

```powershell
godot --headless --import
godot --headless -s tests/economy.gd
godot --headless -s tests/driving.gd
godot --headless -s tests/traffic.gd
godot --headless -s tests/scene.gd
godot --headless -s tests/career_flow.gd
godot --headless -s tests/chapter.gd
godot --headless -s tests/morning.gd
godot --headless -s tests/dialogue.gd
godot --headless -s tests/upgrades.gd
godot --headless -s tests/market.gd
godot --headless -s tests/waypoints.gd
godot --headless -s tests/roadside.gd
godot --headless -s tests/gait.gd
godot --headless -s tests/passengers.gd
godot --headless -s tests/rush.gd
godot --headless -s tests/lessons.gd
godot --headless -s tests/responsiveness.gd
godot --headless -s tests/bazaar.gd
godot --headless -s tests/free_walk.gd
godot --headless -s tests/departure.gd
godot --headless -s tests/clearance.gd
godot --headless -s tests/focus.gd
godot --headless -s tests/loops.gd
godot --headless -s tests/bounds.gd
godot --headless -s tests/impact.gd
godot --headless -s tests/impulses.gd
godot --headless -s tests/pileup.gd
godot --headless -s tests/reactions.gd
godot --headless -s tests/people.gd
godot --headless -s tests/services.gd
godot --headless -s tests/damage.gd
godot --headless -s tests/falls.gd
godot --headless -s tests/routes.gd
godot --headless -s tests/pavement.gd
godot --headless -s tests/mixed.gd
godot --headless -s tests/encounters.gd
godot --headless -s tests/district_stress.gd
godot --headless --max-fps 60 -s tests/soak.gd -- 1800
godot --resolution 1280x720 --max-fps 60 -s tests/soak.gd -- 1800
godot --resolution 1280x720 --max-fps 60 -s tests/soak.gd -- 135 interrupt
godot --resolution 1280x720 --max-fps 60 -s tests/soak.gd -- 1800 street
godot --headless --max-fps 60 -s tests/soak.gd -- 90 interrupt
godot --headless -s tests/frame_budget.gd
godot --resolution 1280x720 -s tests/frame_budget.gd
godot --resolution 1280x720 -s tests/rush_render.gd
```

Morning covers the voice note, deferred and interrupted calls, pickup, reload and home delivery. Passengers checks both party sizes and payload physics. Rush checks passing, swerving, late impact and repeated dialogue. The browser homecall route captures the incoming screen, checks sustained Web Audio output for each of five turns, accepts the errand and reloads.

The free walking suite checks walls, two car sizes at 16 angles in each lane, key custody, waits and repair access. The chapter suite exercises the opening walk, four resident paths, old saves, homecoming and replay. The departure test steers a fresh hatch out through each of the four lanes. It uses the same pedals, reverse gear and steering inputs as a player. The endurance test constructs the single reusable driver rig before measuring the scene node count. Every checkpoint must match that count exactly.

The district stress script advances 108,000 physics ticks at 1/60 second across 60 driving segments, with a camera update every 12 ticks. It measures simulated driving time. The soak runs against the wall clock and records stage deadlines, held inputs and memory. Headless runs omit graphics. Keep the windowed test focused. An operating system focus loss intentionally pauses the game and clears held controls. The separate interrupt mode simulates a pause at second 37 of each 45-second cycle, explicitly resumes the drive. Use a whole number of cycles in that mode. Street mode alternates driving fixtures in the hatch and sedan. It places a traffic vehicle in the first block, checks both vehicles for damage and separation, then runs a paid family booking. It builds the district again after every eight cycles. All modes require the result by second 40. Run the 30-minute test off screen with --position 32000,32000 on Windows to reduce interruptions.

Unzip the browser package into a new empty directory. Check that index.html, JS, PCK, WASM, worklets, BUILD.txt and NOTICES.txt are present at the root. Serve that folder over HTTP with WebAssembly MIME support. Opening index.html by double-click is unsupported. Use the included Node.js server from the project root with the path to the extracted Web directory.

```powershell
node tools/preview.cjs EXTRACTED 8096
```

Open [the local preview](http://127.0.0.1:8096/). The server binds to this PC only. Press Ctrl+C to close it. Use --one-hour after the port to close automatically. If using Python instead, run this from the extracted Web folder.

```powershell
python -m http.server 8080 --bind 127.0.0.1
```

With Python, open [the local page](http://127.0.0.1:8080/). A changed origin or port uses separate site storage. For automated verification run these commands from the project root, replacing EXTRACTED with that folder's path.

```powershell
node tests/web.cjs EXTRACTED lessons chrome
node tests/web.cjs EXTRACTED chapter chrome
node tests/web.cjs EXTRACTED market chrome
node tests/web.cjs EXTRACTED homecall chrome
node tests/web.cjs EXTRACTED walktouch chrome
node tests/web.cjs EXTRACTED boundary chrome
node tests/web.cjs EXTRACTED witness chrome
node tests/web.cjs EXTRACTED traffic chrome
node tests/web.cjs EXTRACTED services chrome
node tests/web.cjs EXTRACTED upgrade chrome
node tests/web.cjs EXTRACTED roadside chrome
node tests/web.cjs EXTRACTED profile chrome build/perf
node tests/web.cjs EXTRACTED thumbs chrome build/thumbs
node tests/web.cjs EXTRACTED homecall chrome
node tests/web.cjs EXTRACTED market chrome
node tests/web.cjs EXTRACTED career chrome
node tests/web.cjs EXTRACTED family chrome
node tests/web.cjs EXTRACTED controls msedge
node tests/web.cjs EXTRACTED touch msedge
```

The thumbs route uses Chrome touch emulation. It checks simultaneous throttle and steering, a change of direction with the same finger, sliding to brake, release and map return. Set `MTV_LIGHT=1` for the profile route to record frame timing without WebGL instrumentation. This mode skips draw and shader counters.

The lessons route checks a saved licence, audio output from Hear MAMA and different playback lengths after entering a pronunciation. The services route checks workshop speech, sets showroom GPS, lets crossing traffic clear, drives to the dealer and attempts to buy all three models without funds. The longer upgrade route earns two fares, buys the sedan, reloads, visits the garage, switches, reloads again and checks the Comfort offer. Browser steering is timing-sensitive. Inspect the last state and screenshot before diagnosing a failed route. Each route starts with fresh local storage.

In 0.14 the form test selects Female, types eight digits and checks the saved driver after reloading. The home route drives to the gate and stops before pressing E. For the Web traffic endurance run, set MTV_LIGHT=1 and MTV_RUSH=1 in the test process and run the profile route. It adds four 15-second stints with forward and reverse inputs, checks distance and logs browser frame intervals. Run tests/rush_render.gd separately with a display. It uses real time for two minutes, exercises the four player cars under power with steering cuts and reports the 95th and 99th percentile frame times. Neither benchmark resets the owner's save.

The traffic route drives from Gul garage into the path of an oncoming car, verifies displacement after a dent, waits for rest and opens the inspector. The witness route uses keyboard steering at two locations on the first block. It measures the Web Audio output in two time windows and saves screenshots. The first location may have no bystander within approach range. The second must produce both a cry and a reply. The impulse suite exercises the numerical solver in isolation. The pileup suite covers actual traffic, the venue and both impact directions.

The earlier boundary, upgrade, services, witness, family, traffic, market and career browser scenarios assume the pre-0.12 garage start and manual gear selector. Keep these historical routes for reference. For this build use the lessons, roadside, chapter, walktouch, controls and homecall scenarios and the engine tests for the workshop, dealer and full-speed impacts.

## Shop checks and live verification

Run `godot --headless -s tests/market.gd`, `godot --headless -s tests/morning.gd` and `godot --headless -s tests/waypoints.gd` from the project root. Check the full logs for engine errors as well as the final failure counts.

The owner approved GitHub Pages as a fallback on 19 December. Publish only the extracted Web package at the root of the gh-pages branch with an empty .nojekyll. Compare BUILD.txt and every file with the extracted release. Set the environment variable MTV_PAGES to 1 for tests/web.cjs to visit the public project in a fresh browser context. Leave it unset for localhost.

## Publication checklist

1. Record the approved commit, ZIP checksum and build ID. Confirm separate owner authorization before hosting.
2. On itch.io use HTML game, browser play, a responsive 16:9 viewport with fullscreen, click to start, and public visibility only when authorized. Upload the complete Web ZIP with index.html at its root.
3. Verify the actual public link signed out with a cold cache in Chrome and Edge, including iframe focus, audio after interaction, network errors, full career, family drop-off, bakery, replay, fullscreen, storage and mobile. Test on a physical phone if available. Identify any unverified device explicitly.
4. Use a second browser profile and compare the build ID. If the game needs repair, reproduce locally and retest the exact replacement within approved publication scope.
5. Keep the Banao submission text offline. A complete saved draft can auto-submit at the deadline. Obtain separate explicit authorization before saving or submitting. Keep the public game available through results.
