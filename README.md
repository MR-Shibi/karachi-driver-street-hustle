# Mind The Van

Take a fare in Karachi. Get the family to a wedding, leave the car where you choose, then see if the photographer can get the gear through.

The local 0.2.2 preview includes a free-roaming district, a cab career and a same-device wedding challenge. You can play both roles or pass the controls to a friend. Mind The Van is the working title for Banao Express 2026.

## Play locally

For Windows, extract the entire Windows ZIP and run **Mind The Van.exe** beside the matching PCK. For Web, extract the Web ZIP and [use the local server](DEPLOYMENT.md). The source archive is editable in Godot 4.8 Standard. These are separate downloads for the project owner.

## First ride

1. Choose **Start career**. You own the city hatch and have 0 Cr. Explore offline for as long as you like.
2. Stop, press **P**, go online and select the first request. Accept or make a counteroffer.
3. Follow the mint route. Brake inside the gold ring and press **E**. Repeat at the destination to earn the agreed fare and a safe-driving bonus.
4. Save **1,050 Cr**. After two or three introductory jobs, use **M** to find Clifton cars. Stop there, press **E**, compare cars and buy the sedan. Follow the GPS to Gul garage to switch. The sedan opens Comfort requests.
5. Accept the Ali family booking to play the full wedding trip. The main menu's **Wedding challenge** begins near the venue for a quicker, separate practice run.

## Driving on the new streets

The first fare covers 147 m after pickup. Later city trips reach 495 m. The request card shows the trip distance. The map and mint route also guide you to the pickup. Leave enough room on the passenger side for boarding. If the path is blocked, wait for traffic or move a little.

Watch for motorcycles squeezing between lanes, pedestrians at the kerb and dark, broken patches of asphalt. Crossing a deep pothole quickly shakes the car and costs a little speed. The sedan smooths these out. Thin cracks are visual.

After a vehicle impact, release the accelerator and brake while the cars settle. A wall or kerb stops the car immediately. Once stopped, press **R** to reverse out of a forward collision or **F** to drive out of a reverse collision, then accelerate. On touch, tap the current gear to switch. Try **V** for overhead clearance or **Pause → Return to last clear spot** if stuck.

## Crash damage and recovery

A rear-end hit can push traffic into the next car. An off-centre impact can turn both vehicles. Mass, relative speed, angle and braking matter. Other cars, rickshaws and the parked cars at the marquee can be dented. Even the first player's car can move if the van strikes it. A damaged driver may wait near the scene before pulling forward into a clear lane. Background vehicle damage lasts for the current driving session.

Nearby people may call out, recoil or approach a stopped car to argue. A person directly struck steps back when there is space. Give witnesses time to clear the road. The exchanges use short synthetic cries and Roman Urdu speech bubbles. They remain readable with sound off. [See a street encounter](docs/exchange.jpg).

A hard crash can crush panels, mark paint and darken lamps. The front, right, rear and left take separate damage. A damaged car accelerates more slowly and loses some top speed. Stop and press **I** or tap the condition meter to inspect it. Use the arrows to turn the car. Closing inspection resumes the street.

To repair, finish or leave your current job. Choose **Find my garage** on the phone. At Gul garage stop, press **E** and choose **Repair active car**. Repairs are free. Going offline, recovering a stuck car, switching vehicles or reloading the game preserves damage on each owned car. Practice is separate. Retrying the photography van supplies a fresh van.

A sufficient hit can tip a motorcycle and its rider. The bike slides and stays on the pavement while the rider recovers. The rider then lifts the bike and rejoins traffic when clear. Give them room. The chase camera rises briefly when camera smoothing is enabled.

![A struck motorcycle beside the crossing](docs/motorcycle.jpg)

![Inspection after the north post impact](docs/condition.png)

## Wedding

After drop-off, park entirely inside the courtyard, clear of the carpet. Press **E** to commit the exact car position. Change seats or pass the controls. Park the van with space for its doors, 2.3 m of working room and a route to the gate. Press **E** to open, then **E** to unload. Hold **W** to push the trolley. The comparison shows the first and final arrangements. Use Pause to retry the van or move the first car.

## Controls

|Action|Control|
|---|---|
|Accelerate or push trolley|W / Up|
|Brake|S / Down|
|Steer|A D / Left Right|
|Handbrake|Space|
|Drive or reverse|R while stopped, or F for drive|
|Phone, map|P, M while stopped|
|Interact|E|
|Inspect the stopped vehicle|I|
|Cycle cameras, overhead|C, V|
|Pause, recover, close|Esc or Tab, or tap the pause button|

Mouse or touch controls operate the interface. Landscape works best on a phone. Gear, camera and interaction buttons are clickable. Settings include sound, steering path guides, touch controls, camera smoothing and three quality levels.

## Saves and privacy

Fictional credits only. Completed earnings, car ownership and settings save on the current device. Reloading ends an unfinished job. Web saves belong to the browser and site origin. Clearing site data or blocking storage can remove or prevent saves. Windows and Web use separate profiles. No account, real rides, payments or telemetry service.

## Build and evidence

Open project.godot in Godot 4.8 Standard. Use matching export templates. See [setup and tests](DEPLOYMENT.md), [architecture](ARCHITECTURE.md), [progress](progress.md), [asset credits](ASSET_LICENSES.md), [test results](TEST_RESULTS.md), [demo script](SUBMISSION.md) and [current limitations](KNOWN_ISSUES.md). This project uses original Codex-assisted game code, model geometry, sounds and test automation. It is an entertainment game with simplified driving assumptions.

![Hatchback on the revised streets in 0.2.0](docs/roads.png)

Older preview views of the wedding, dealership and obstruction check follow.

![Wedding challenge](docs/wedding.png)

![Comparing vehicles in Clifton cars](docs/dealership.png)

![The hatchback obstructs the van door](docs/blocked.png)
