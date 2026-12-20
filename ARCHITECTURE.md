# Karachi Driver Street Hustle • architecture and handoff

The motor tracks body yaw and slide angle separately. Movement and collision approach use the direction of travel. The chase camera follows that direction with a small amount of body rotation. Skid marks reuse a fixed 144-instance buffer. The district defines the island centres and radii, collision normals, GPS detours and advisory exits. The traffic curves and motorcycle lanes follow clockwise paths. Release 0.15.0 preserves the historical Windows save directory, browser keys and repository URL.

## Phone and motion

In a vehicle, main.can_phone requires zero speed, no unresolved impact or passenger transfer, and either a signed bay or the just-completed drop-off position. The exception expires on movement. The minimap opens navigation independently. district.signed_parking calls district.roadside. It tests heading, the car’s projected length and width, major junctions, the four alley entrances and the home crossing. family_call checks this again at answer time. The on-foot map and the opening at home have separate input paths. Save records retain their stop IDs. parking_pose chooses a nearby kerb when resuming.

gait.gd measures travel in metres. During stance, ankle travel cancels world motion. A cubic recovery brings the foot back through, with independent pitch and heel clearance. Two-link inverse kinematics drives the hip and knee. Seating and door poses keep their own joint targets.

## Web rendering

web_finish.gd shares one opaque and one transparent material program between solid colours, instance palettes, projected fabrics and UV portraits. Browser and driver variants still compile. The Web renderer approximates light pools, headlights and sky reflections. Desktop keeps standard materials and scene lights. Distant people share a reduced upper body mesh while the legs animate. Display resolution affects 3D scale independently of the HUD. Use the profile mode in tests/web.cjs to log shader links, slow checks and animation frame intervals in a fresh Chromium context.

## Simulation

One Godot unit represents one metre. The district uses X/Z projected to Vector2, with heading zero along negative Z. Traffic generally keeps left, with motorcycles making offset passes and occasional cuts across the centre. This fictional neighbourhood uses a 5 × 5 junction grid spaced at 72 m, a northern marquee, a garage, a dealership and eleven named stops. The usable central grid is 288 m across. There is no network dependency for requests or directions.

|File|Owns|
|---|---|
|scenes/main.tscn and scripts/main.gd|Session orchestration, fixed physics steps, mode changes, cameras and passenger transitions|
|scripts/door_motion.gd|Hatch hinge clearance, shoulder camera, hand target, sit and reverse transition|
|scripts/navigation.gd|Street pins, parked vehicle marker, car and walking routes, session-only waypoint state|
|scripts/bazaar.gd, scripts/retail.gd|Spatial counter lookup, shopkeeper pool, timed requests, quotes, payment animation and a hand-carried parcel|
|scripts/opening.gd, scripts/family_call.gd|Phone poses, per-clip timing, incoming call and persistent milk errand|
|scripts/passengers.gd|Kerb queue, staggered approach, seat poses and live mass|
|scripts/fleet.gd|Unindexed deformable traffic panels, canopy, cabins and fittings|
|scripts/on_foot.gd, scripts/workshop.gd|Camera-relative walking with 72 mm maximum movement steps, door tests, workshop clearance, key handoff and inspection|
|scripts/chapter.gd, scripts/apartment.gd, scripts/student.gd|Intro and return, stair heights, joint animation and a reusable driver rig|
|scripts/chowk.gd, scripts/forms.gd, scripts/hatch.gd|Four-way home block, cross-section geometry, batched surfaces, compact right-hand-drive hatch and cockpit|
|scripts/motor.gd|Bicycle geometry at the rear axle, signed speed, steering return, braking, collision rejection, animation inputs|
|scripts/district.gd|Obstacle rectangles, oriented footprint overlap, passenger exits, routing and unloading|
|scripts/career.gd|Offer lifecycle, counteroffers, settlement, ownership, settings and save slots|
|scripts/traffic.gd|Four circuits, yielding, low-speed passing and collision footprints|
|scripts/bike_fall.gd|Impact transfer, roll under gravity, separate rider tilt, drag and recovery|
|scripts/impulse.gd|Contact patch, velocity at contact, mass, angular inertia, friction and panel energy|
|scripts/collisions.gd|Impact substeps, secondary hits, separation checks, career and traffic synchronization|
|scripts/services.gd|Bay checks, staff poses, workshop and showroom actions|
|scripts/voices.gd|Roman Urdu captions and preloaded dialogue clips|
|scripts/people.gd|Approach prediction, dodges, fall clearance and recovery|
|scripts/reactions.gd|Witness selection, safe approach, gestures, captions and return|
|scripts/bodywork.gd|Rebuild the damaged outer mesh, displace trim and expose scuffs|
|scripts/bikes.gd and scripts/kerbside.gd|Two opposing motorcycle paths, helmeted riders and shoulder walkers|
|scripts/pavement.gd|Seeded depressions, asphalt patches, cracks and wheel height lookup|
|scripts/art.gd|Original geometry, instance batches, vehicle rigs, lighting and guests|
|scripts/hud.gd|Phone, map, screens, parking predictions, touch and mouse hit areas|
|scripts/sound.gd|Generated PCM engine, UI, landing effects, cries and completion sounds|

## Vehicle model

The car midpoint is offset from the simulated rear axle. With fixed time step, arc distance is speed times time. Heading changes by arc distance times tangent of steering lock divided by wheelbase. Rear-axle displacement uses the half-angle for the step. A new oriented footprint must be clear before accepting motion. Each tick is subdivided to bound the fastest corner motion to 14 cm. A hard boundary test covers every corner separately from the finite wall meshes. Walls, pedestrians and motorcycle contacts reject the move at the previous clear pose. A vehicle impact can instead put the car into free motion. The driver can brake during this time. Once settled, release the pedal or change gear to clear the latch. Driver-initiated impacts above 0.8 m/s can affect the safe-driving bonus.

Each wheel samples the same deterministic road depressions used to cut the asphalt mesh. Simulated pitch, roll and drop are filtered. Above 5 m/s and a wheel dip exceeding 43 mm, a crossing costs 3.8% of current speed, or 2.3% in the sedan, with a 0.68 s cooldown. Cracks and patches are visual. The driving footprint stays planar.

## Crash response

**Vehicle pairs** use relative velocity at a point on the supporting faces of two oriented rectangles. Body inertia is mass times the sum of squared width and length divided by 12. Equal and opposite normal impulses account for both lever arms. The coefficient of restitution falls with closing speed within 0.09–0.28. A second impulse limits tangential slip with a friction cap of 0.42 times the normal impulse. Half the kinetic energy lost is assigned to each body. Damage also depends on that body's mass and the affected local panel. A pair cooldown of 0.75 s suppresses repeated damage and penalties while contact persists.

Moving bodies use shared substeps based on at most 7.5 cm of initial corner motion. The solver checks scenery, people, boarding space and other vehicles. It passes impacts to secondary vehicles and rejects proposals that would interpenetrate. Longitudinal and lateral drag and angular damping bring cars to rest. A parked car starts with stronger braking. A blocked secondary slide can halt abruptly. There is no vertical crash motion, continuous sheet-metal simulation or wheel failure.

Traffic retains its own dents for the session. Its cruise target drops by up to 30% as the worst panel worsens. After settling it waits at least 1.8 s, extending to 9.5 s near a stationary player if dented. A checked curve leads it forward to the lane. Ordinary AI traffic still attempts to yield before impact.

**Static scenery, pedestrians and bikes** follow the original damage rule. The narrow phase takes the smallest overlap axis from both oriented footprints at the rejected substep. Project relative motion onto it. Weight the normal speed squared plus 7.5% of tangential speed squared by half the other object's share of combined mass. A solid wall takes a mass share of one. Values below 0.65 leave no damage. The rest convert to damage points on the nearest local panel. The original collision envelope stays conservative as the skin deforms. Dents are rebuilt from the original mesh only when condition changes.

Condition is 100 minus summed damage, clamped to zero. Engine output ranges from 52% to 100%, and forward speed limit from 70% to 100%. Brake authority falls by up to 14%. Steering uses a speed-dependent grip limit. Six forward ratios and a torque converter approximation link engine speed and wheel torque. Collision response uses planar impulses and capped corner travel. Career saves add an optional array of four integers per owned-car slot. Older files default to intact panels. Repair entry −3 includes cost, available cash paid and implicit debt. Automatic udhar repayments use −4. Replaying receipts reconstructs cash and debt.

For bikes the direction of slide combines initial travel with a mass-weighted impact impulse. The effective strike threshold is 1.45 m/s, accounting for glancing contact. An angular gravity and damping calculation tips the bike and rider at separate rates. Surface drag increases with lean. The bike can rebound briefly when it lands. Its oriented footprint expands on the falling side to include the rider. The swept space is checked at each fixed step. Obstructions can delay a fall or a merge. After about 4.2 s resting, scripted recovery returns the rider and bike upright, then guides them to the nearest clear path point. The road collision model still stops the player's vehicle and the simulation uses no injury system. This is an approximation for the game, without a full rigid-body crash or anatomical ragdoll solver.

## Street activity

Ten local cars, four rickshaws and six motorbikes use baked curves. The 84 shoulder and alley actors include stationary residents. Riders predict closest approach from relative velocity 0.34–1.65 seconds ahead. Both lateral options are checked along the path before moving. A near pass must start behind, align in direction and finish ahead within 5.8 m laterally. Speech is rate limited. Rider contact has priority over ordinary passing comments. Vehicles check their next pose against the player, one another and the boarding passenger. A queue behind a stationary player can try a short low-speed pass after 1.55 s, with clearance checks. Walkers move along the shoulder and turn back before obstructions. These are bounded local behaviours, so gridlock remains possible. Rider and pedestrian bodies remain collidable at a distance even when hidden from view.

An impact can engage up to three walkers within 10–22 m, plus a passenger or venue guest. One eligible witness within 14 m may approach a stopped vehicle. The walker checks traffic, people, reserved boarding paths and buildings before each step. An approach ends when the car drives away or after 7.5 s. A 10.5 s cooldown spaces incidents. The warning, including the cry, plays on one dialogue channel. Original lines use pre-rendered 24 kHz speech. Street volume follows distance when each line starts. The mixer lowers engine and horn levels during speech. A fast payment queues the reply until the seller finishes and the quoted price remains captioned. Mute, restart and leaving the chapter clear pending speech. The phone and opening use the actual lengths of their lines. Captions remain independent of sound. [Voice production](tools/VOICE.md) covers the offline tools.

The player car checks its projected path in either gear for an imminent threat at speeds of at least 4 m/s. A street walker can try to move sideways after a reaction delay. On a rejected step, use the actual overlapping person for impact response. Reserve a clear fall area, slide under friction, then allow the person to recover. This animation has no skeletal ragdoll. Waiting passengers and venue guests can fall but stay assigned to their locations. The boarding interaction waits for recovery.

## Workshop and showroom

Stable stop 0 sits at (−3, 91) beside Gul Garage and stop 2 at (36, 69) beside Clifton Cars. The shared service guard checks career idle state, active model, distance ≤ 5.5 m, speed below 0.05 m/s and completed walking and collision sequences. Each transaction also requires the correct open counter. GPS cannot open the workshop. Its report requires an on-foot player next to the mechanic, a completed inspection, and the same parked model and position. The foot-only shop occupies a recess behind the driving boundary. Walking reserves a separate body for street traffic and leaves car and ride state intact. Buying records one debit. A new vehicle awaits collection at home. yard.gd uses a separate ground-floor space for parked models, the first keys, family congratulations and switching. Repair clears the active car’s damage after recording the bill. Diagnosis uses the damaged panel and severity.

Each boarding passenger adds 68 kg to the car. Drive force is divided by total mass. The service brake rate scales by the square root of base mass over total mass. Collision impulses use loaded mass. The Ali family has three or four seats by vehicle, while the receipt remains one per booking. Riders use separate walking and seated poses. The saved errand advances from 0 through 3 for pending call, bakery, home and delivered. The game keeps it outside the fare ledger.

A waiting passenger picks a free shoulder spot. Boarding checks both sides of the car and, when necessary, a route around either bumper. Each leg reserves the sweep of an 88 cm square in segments up to 16 cm long. A blocked path delays the interaction. Recovery recomputes the pickup position. A paid delivery to stop 4 in the ledger unlocks the test scene on the next home visit. The opening and demo flags are optional in version 1 saves. Older profiles with at least one completed trip go straight to Continue. The new stop 10 routes to the centre of the four-way crossing. Its vehicle spawn is offset into the first lane.

## School and licence

All player-facing starts in main.gd go through the menu action handler. An unqualified profile goes to lessons.gd or, after six saved passes, licence.gd. The range has its own motor, scenery and training hatch. Replay restores the previous camera, vehicle and page. Career fixtures can initialise an already qualified profile for independent tests.

The version 1 local save also stores a name and date for the fictional driver's card. Restoring a profile validates the course count, then checks the name and calendar date. Invalid or missing details return the player to the form without clearing the ledger. Web saves use the same local slots as the wallet. Each dialogue lookup resolves the driver token at display time. The stock recordings contain no player-supplied names. QA traces exclude these fields.

## Career integrity

Offline starts with a hatchback and zero credits. Selection enters negotiation, acceptance assigns a pickup, boarding assigns the destination and a stopped arrival permits completion. The family fare follows this same path. A receipt ending at stop 4 unlocks the home demo, including earlier completed careers. Only an eligible final state can issue the next sequential receipt. Ordinary jobs have a 370–470 Cr initial offer. A 1,050 Cr sedan is affordable after at most three of those fares. The premium offer requires the sedan to be active.

Money and ownership are derived by replaying the receipt history. A sedan debit is unique. A checksum and serial identify the newest valid one of two local snapshots. The packaged Web shell also writes the same two payloads synchronously to origin-scoped localStorage. This covers an immediate reload while the Godot filesystem is still flushing. On startup, validate checksums and replay receipts from both sources, accepting only snapshots with a newer valid serial. Recovery can roll back to the last intact snapshot. Local storage is an offline convenience, with no server trust or anti-tamper guarantee. Reload abandons unfinished travel, retains completed transactions, and resumes offline at a safe stop.

## Geometry

Passenger exits use a swept walking corridor. Traffic yields to the reserved space. A blocked door needs another clear stopping position. The rider controller projects slow traffic onto the lateral axis, checks the approach and exit against nearby bodies, and retains per-tick overlap protection while steering. Congestion events have separate driver and neighbourhood cooldowns.

The bazaar indexes the 237 pedestrian entrances by spatial cell. Openings relax the building boundary only on foot between the display racks and the counter. The vehicle collision map stays solid. Shopkeepers and lights are drawn from a reusable pool. Nine mapped face meshes share one texture. The player uses a separate surface and moving eyelids.

## Integration boundaries

Public GitHub history is approved. Web hosting, dashboard saving or submission, clips and external messages each require separate approval. Keep the pre-event prototype completely isolated. The working title remains under the owner's control. Future scenarios should reuse vehicle parameters and booking states. Keep the launch district small until performance supports additional locations.

## Counter sales

Only a stationary car and on-foot player between jobs can start shopping. The counter checks position again at payment. Cancel leaves the ledger intact. A confirmed sale appends a receipt with id -2 and a stock index. Replay checks the label, price and running balance. Ride numbering and the sedan receipt stay independent. The bakery saves the debit and delivery state together. An old save already carrying milk still works. The chapter completes delivery when the player uses the home door. No store runs an external payment service.
