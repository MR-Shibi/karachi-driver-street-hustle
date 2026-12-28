# Karachi Driver Street Hustle

**Android playtest 0.18.0** · [Offline career, steering modes and private friend drives](ANDROID_PLAYTEST.md). The signed APK is distributed locally for testing.

**0.16.0** · [Play in your browser](https://mr-shibi.github.io/karachi-driver-street-hustle/) · [Check the published build](https://mr-shibi.github.io/karachi-driver-street-hustle/BUILD.txt) · Windows x64 and WebGL 2. Use landscape orientation.

You’re a FAST student building a game on your laptop. Ahsan’s voice note wakes you on your charpai. Step outside into a fictional Shah Latif Town, earn fares in the white hatchback and get home in time to show your friend the game.

Pass six practical lessons with Ustad Saleem to get your in-game licence. Listen to Ahsan’s note and MAMA’s call, then visit the bakery or ask Ustad about the car. The engine and horns get quieter during speech. All dialogue plays offline after the game loads. [Voice credits and rendering](tools/VOICE.md).

## Play locally

For Windows, extract the entire Windows ZIP and run **Karachi Driver - Street Hustle.exe** beside the matching PCK. For Web, extract the Web ZIP and [use the local server](DEPLOYMENT.md). The source archive is editable in Godot 4.8 Standard. These are separate downloads for the project owner.

### Frame pacing

For the smoothest tested drive, start the Windows build at 1280 × 720. All three graphics presets remain available. The local benchmark used the middle preset with shadows on and 20 moving vehicles plus 84 pedestrians. Browser and Windows performance vary by graphics adapter. See [the test report](TEST_RESULTS.md) for frame times, startup and test conditions.

## Driving school

Choose **Start driving school** on the title screen. The story, free drive and bookings unlock after your licence is issued. Press **L** when stopped to visit from your career. Practice uses a separate hatchback. Your car, bookings and wallet stay where you left them.

1. **Start and stop.** Press **E** to begin. Use **W** or Up to drive. Ease off as you approach the green bay. Centre the whole car in it and stop.
2. **Reverse parking.** Check behind you. Hold **S** or Down to reverse. The camera faces the bay. Hold **Space** to stop there.
3. **Zebra crossing.** Stop in the bay before the white line. Hold still while the pedestrian crosses. When the prompt turns green, drive through.
4. **School zone.** Tap the accelerator and coast. Stay at or below 20 km/h and stop in the bay.
5. **Traffic lights.** Stop in the bay before the white line. Wait three seconds for green, then drive through.
6. **Heavy traffic.** Leave a gap behind the dumper. Brake before you reach the end of the bay.

Each pass saves immediately. The red L plates come off after the sixth pass. Choose **Get licence**. Select **Female** or **Male**. Enter a fictional name (up to 18 characters) and use just numbers for day, month and year. Typing 29022000 fills all three boxes. You can switch the driver from the licence later and keep your progress. Select **Issue licence** to unlock the rest of the game. Find the card on the main menu or on the parked driver's phone while offline. Your details stay in this device’s local save. Anyone using the same save can see them. Open the licence and choose **Hear MAMA** to preview your name. Choose **Pronunciation** to try another Roman spelling and listen before saving. Clear the field to restore the licence spelling. This changes only the sound. Names are assembled on this device from synthetic voice clips. Uncommon spellings may sound uneven. For an unsupported script, enter a Roman pronunciation.

**Returning players** keep their 0.13.0 career on the same browser or Windows profile. A new profile starts with six lessons and zero credits.

The course simplifies the controls for a game. The observation and crossing prompts draw on the [NHMP practical driving guide](https://dla.nhmp.gov.pk/GUIDE-FOR-PRACTICAL-DRIVING-TEST-P1-PII-Final.pdf#page=15). In-game progress has no licensing effect.

## Pulling over

Brake with **S** or **Down**. Release at zero or use **Space** to stay stopped. Holding the brake for another 0.38 seconds engages reverse. **W** brings an automatically reversing car to rest before selecting drive. On touch, use **Brake + Reverse** or the separate **Stop** button. Park parallel beside a **blue P** sign to use the driver phone or answer a call. You also have phone access after a drop-off until you move. The map is separate. Click the minimap or press **M** to open it. A missed call rings again later.

## First ride

[Find the blue parking signs](docs/parking-012.png) · [See all five fare choices](docs/negotiation-012.png)

1. Choose **Start at home**. Press **E** for your phone and Ahsan’s note, then walk downstairs with **W**. Press **E** at the gate. Abbu hands you the keys to a white hatchback at 50% condition. Take the keys, walk up to the car and press **E** to get in. Drive to the striped gate with **W**, stop with **Space**, then press **E** to go outside. The gate confirms only while stationary. GPS points to Gul Garage. You have 0 Cr and Rashid offers udhar.
2. Stop beside a **P** sign, press **P**, go online and select a request. Pick the exact fare, up to 200 Cr above the offer in 50 Cr steps. A 560 Cr street booking lets you try 760 Cr, then settle at 710 Cr. Declining or losing a bid removes the request until the list refreshes.
3. Follow the mint route. Brake inside the gold ring and press **E**. Repeat at the destination to earn the agreed fare and a safe-driving bonus.
4. Save **1,050 Cr**. After two or three introductory jobs, press **B** for directions to Clifton Cars. Walk inside and buy the sedan there, then drive home to collect it. The sedan opens Comfort requests.
5. Pick up the Ali family at Chai corner. Three ride in the hatch, four in each larger car. Stop at Rose Marquee and press **E** to drop everyone off and collect one fare.

## Pehla Player

Walk freely with **WASD**. Drag on the world or use **← / →** to turn the camera. At the gate, walk forward to the crossing, then left alongside the white car. Stop your car and press **X** to get out. You can leave it behind and explore on foot. Walk back to either front door and press **E** to get in. The white hatchback needs room for the door to swing. Try the opposite side if the first one is blocked. **Space** skips to the parked car. Tap the equivalent controls on a touch screen. Existing players can use **Replay opening**. After licensing, **Q** from the menu loads the career directly, starting with Abbu on a fresh save.

**MAMA ❤️** calls after you leave home. Stop at a signed parking bay or stay stopped after a passenger drop-off. Wait for **Pull over** to change to **Phone**, then press **Y** to pick up or **N** to let her try again later. After the conversation press **E** for directions. Milk costs **30 fictional credits**. Earn a fare first if you need to, then tap Mama’s banner to resume the route.

1. Park at **Bombay Bakers**. Stop completely and use **X** or **Exit for bakery**.
2. Walk inside to the counter. Press **E** to ask for one litre of milk. Wait for the price, then press **E** to pay or **Esc** to cancel.
3. Leave the counter with **E**, get back in the car and follow GPS home. Park, get out and walk to the small brown door. Press **E** to give Mama the milk. The paid order survives a reload.

![A driver buying milk at the bakery](docs/bakery.jpg)

The first offer runs from Chai corner to Campus gate. Finishing the Ali family fare unlocks the final scene. Choose **Continue career** and follow Home GPS, or press **H** between fares. Park near the crossing, get out and walk to the small brown door. Press **E** there to go upstairs and test the demo on the laptop.

## Finding your way

Press **M** or click the minimap outdoors on foot or in the car. Tap anywhere to drop a coral pin. Tap elsewhere to move it, or choose **Clear waypoint**. The mint line follows roads, with the final drive ending at the closest street for an off-road pin. Active fares keep priority. Pins last for the current outing.

After getting out, look for the gold **MY CAR** arrow and distance. It points toward the car when it leaves the screen. **Map → Find my car** switches walking directions back to your parked vehicle and keeps the pin for your drive. Use **M** or **Esc** to close the map.

![Setting a waypoint while walking on the live site](docs/walking-map.png)

## Visiting the garage and showroom

Press **G** or tap **Garage** beside the minimap for directions to **Gul Garage**. Park in the marked bay. Press **X** or tap **Exit car** and walk into the open workshop. Find Ustad Rashid in the blue cap by the lift or workbench. He may be finishing another job. Approach and press **E** when he’s free to hand him the keys. Give him space and follow him back to your car. When he finishes, approach him again and press **E** for the keys and report. Review the price and choose whether to repair. **Back on foot** returns you to the street. The line depends on the damaged panels. Heavy front damage can prompt “Ustad, bonnet naya lagega.”

Press **B** to find the gold bay outside Clifton Cars. Exit and walk between the display cars to Imran at the sales desk. Press **E** to browse. Your parents accompany you. Compare models and ask about fares and prices. After buying, return to your current car and follow GPS home. At the signed spot near the gate, press **E** to enter. Drive into the numbered bay for your car. Stop fully inside the lines and press **E** to step out. Collect mithai from Mama, then walk up to any owned vehicle and press **E** to drive it. Press **H** for directions back to the house whenever you want to switch. Each car keeps its parking position and damage. Hold **S** to reverse out of a nose-in bay and stop on the yellow stripes at the gate before pressing **E**.

## Corners and chowrangis

Tap a steering key to correct your line in school. Hold it for a tight cut. Come off the throttle before a tight bend and release the steering just before the exit. On the north road, try an entry at 40 km/h about 12 m before the junction. At low speed you can wait longer to start turning.

For an arcade slide, hold **A** or **D** above 25 km/h and tap **Space**. On touch, hold a direction and tap **Drift**. Release the handbrake, then briefly steer the other way to catch the rear. The slide angle, tyre marks and squeal follow the car. Keep the handbrake straight to stop.

The city map labels Shah Latif, Gul, Mehran, Umeed and Saahil chowrangis. Slow down, keep the island on your right and follow the arrows clockwise. The mint line curves around the palm. The GPS shows the exit direction. A direct hit on the island can damage your car. Look for the overhead Karachi banners and blue **P** boards in all four home lanes. Press **C** to see the right-hand cockpit. The two needles show engine RPM and road speed. The centre display shows speed, gear and lights.

| Car | Price | Top speed on a clear road | Available work |
| --- | ---: | ---: | --- |
| White hatch | Starter | 70 km/h | City and Family |
| Touring sedan | 1,050 Cr | 80 km/h | Adds Comfort at 655 Cr |
| Sahil Turbo | 2,100 Cr | 104 km/h | Adds Express at 825 Cr |
| Falcon GT | 3,500 Cr | 125 km/h | Adds VIP at 1,050 Cr |

Figures are game limits for undamaged cars. Automatic shifts follow engine RPM. Wheel torque, vehicle and passenger mass, drag, grip and damage all affect acceleration or braking. The steering angle tapers with speed and is tuned to each wheelbase. Each upgrade offers its own special booking alongside City and Family. The Turbo turns more tightly. The GT is heavier, brakes more firmly and cushions rough roads. Traffic and stopping distance still matter.

The garage and showroom buttons set GPS directions when you are away. Finish or leave the current booking to use them. You can also find both destinations on the [offline phone](docs/services-phone.png). Each visit starts from your parked car.

[Visit the workshop](docs/garage-visit.jpg) · [Meet the sales team and your parents](docs/clifton-012.png)

## Driving on the new streets

The first fare covers 147 m after pickup. Later city trips reach 495 m. The request card shows the trip distance. The map and mint route also guide you to the pickup. Leave enough room on the passenger side for boarding. If the path is blocked, wait for traffic or move a little.

Five regular cars, two cargo trucks, two dumpers, a large family 4×4, four rickshaws, six bikes and 84 people share the neighbourhood. When you pass close by, the other driver can call out. Riders can try a clear escape or brake. The near-miss shout requires a rider to brake to a stop behind your car. A completed overtake has a separate pool of lines. Listen for three bike engine types and look for Urdu verse on the larger vehicles. Watch the intersection just ahead of Gul Garage for an orange dumper, and the road past Chai corner for a red cargo truck. Sudden hits can still knock them down.

Watch for motorcycles squeezing between lanes, pedestrians at the kerb and dark, broken patches of asphalt. Crossing a deep pothole quickly shakes the car and costs a little speed. The sedan smooths these out. Thin cracks are visual.

After a vehicle impact, release the accelerator and brake while the cars settle. A wall or kerb stops the car immediately. Hold **S** to back away or **W** to pull forward. Try **V** for overhead clearance or **Pause → Return to last clear spot** if stuck.

## Crash damage and recovery

A rear-end hit can push traffic into the next car. An off-centre impact can turn both vehicles. Mass, relative speed, angle and braking matter. Other cars, rickshaws and the parked cars at the marquee can be dented. Even the first player's car can move if the van strikes it. A damaged driver may wait near the scene before pulling forward into a clear lane. Background vehicle damage lasts for the current driving session.

A person in the path of a fast car can shout “Aray, bachao!” before impact. A walker who dodges may call back “Abay, dekh ke chala!” A direct hit can knock someone down. Give them room to stand up again. The waiting passenger must recover before boarding. A witness may approach a stopped driver and argue. The game uses synthetic speech and Roman Urdu captions that remain readable with sound off. [See a near miss](docs/sidestep.jpg).

A hard crash can crush panels, mark paint and darken lamps. The front, right, rear and left take separate damage. A damaged car accelerates more slowly and loses some top speed. Stop and press **I** or tap the condition meter to inspect it. Use the arrows to turn the car. Closing inspection resumes the street.

To repair, finish or leave your current job. Choose **Garage** or press **G**. Park at Gul Garage, give Rashid the keys on foot and review the quote. Repairs cost 2 Cr for each lost condition point. The wallet pays what it can, and Ustad writes down any unpaid balance as udhar. Keep the fares you earn. The dashboard and wallet show what you owe. At the next inspection Rashid asks “Pichla udhar kab doge?” Pay up to your available credits or say “Ustad, agli baar pakka.” If the wallet is empty, use that reply before reviewing the quote. Damage, ownership and the repair account survive a reload.

A sufficient hit can tip a motorcycle and its rider. The bike slides and stays on the pavement while the rider recovers. The rider then lifts the bike and rejoins traffic when clear. Give them room. The chase camera rises briefly when camera smoothing is enabled.

![A struck motorcycle beside the crossing](docs/motorcycle.jpg)

![Inspection after the north post impact](docs/condition.png)

## Rush hour and the bazaar

When a queue backs up nearby, a driver may give two short blasts and shout “Aray bhai, jaldi niklo!” Check beside the car before pulling out. Riders check the space between slow vehicles and can pass through a safe gap. A driver can ease around a stationary car.

Stop, press **X** and walk into one of the 237 open shopfronts. Look for bread trays, tea mugs, fabric rolls and tyre racks. You can ask for one signature item per shop type, from a scarf to a tyre gauge. Shopping is available between fares. The wallet keeps each receipt. Only the milk order affects the story. Vehicle purchases and repairs still use Clifton Cars and Gul Garage.

## Controls

|Action|Control|
|---|---|
|Start school or continue, skip opening once licensed|Enter, Q on menu|
|Walk freely, turn the view|WASD, drag or ← / →|
|Exit a stopped car, get back in beside a front door|X, E|
|Interact at home, skip to car|E, Space during the opening|
|Accelerate|W / Up|
|Brake and hold for reverse|S / Down|
|Driving school|L from the menu, pause screen or a stopped car|
|Steer|A D / Left Right|
|Handbrake / drift|Space / Space with A or D|
|Horn and headlights|K and J, or the onscreen controls|
|Answer Mama when parked, defer call|Y, N|
|Phone or new bookings|P while stopped at a blue parking sign or immediately after drop-off|
|Open the map|Click the minimap or press M outdoors, on foot or in the car|
|Garage, showroom, home|G, B, H|
|Interact|E|
|Inspect the stopped vehicle|I|
|Cycle cameras, overhead|C, V|
|Pause, recover, close|Esc or Tab, or tap the pause button|

Tap the steering controls for small corrections. Hold for tighter bends. Release to straighten up. On touchscreens, keep one thumb on the gas while sliding the other from left to right. Slide off a control to release it.

Mouse or touch controls operate the interface. Landscape works best on a phone. Hold the brake to reverse. The R key has no driving action. Camera, horn, lights and interaction buttons are clickable. Settings include sound, steering path guides, touch controls, camera smoothing, night lighting and three quality levels.

## Saves and privacy

Fictional credits only. Completed lessons, earnings, car ownership, story milestones and settings save on the current device. Reloading ends an unfinished job. Web saves belong to the browser and site origin. Use one game tab at a time. The packaged Web build keeps an immediate local backup alongside its usual save files. Clearing site data or blocking storage can remove or prevent saves. Windows and Web use separate profiles. No account, real rides, payments or telemetry service.

## Build and evidence

Open project.godot in Godot 4.8 Standard. Use matching export templates. See [setup and tests](DEPLOYMENT.md), [architecture](ARCHITECTURE.md), [progress](progress.md), [asset credits](ASSET_LICENSES.md), [test results](TEST_RESULTS.md), [demo script](SUBMISSION.md) and [current limitations](KNOWN_ISSUES.md). This project uses original Codex-assisted game code, model geometry, sounds and test automation. It is an entertainment game with simplified driving assumptions.

![Mama brings mithai as the family welcomes the new car at home](docs/mithai-012.png)
