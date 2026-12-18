# Mind The Van • architecture and handoff

## Simulation

One Godot unit represents one metre. The district uses X/Z projected to Vector2, with heading zero along negative Z. Traffic generally keeps left, with motorcycles making offset passes and occasional cuts across the centre. This fictional neighbourhood uses a 5 × 5 junction grid spaced at 72 m, a northern wedding apron, a garage, a dealership and ten named stops. The usable central grid is 288 m across. There is no network dependency for requests or directions.

|File|Owns|
|---|---|
|scenes/main.tscn and scripts/main.gd|Session orchestration, fixed physics steps, mode changes, cameras and passenger transitions|
|scripts/motor.gd|Bicycle geometry at the rear axle, signed speed, steering return, braking, collision rejection, animation inputs|
|scripts/district.gd|Obstacle rectangles, oriented footprint overlap, passenger exits, routing and unloading|
|scripts/career.gd|Offer lifecycle, counteroffers, settlement, ownership, settings and save slots|
|scripts/traffic.gd|Four circuits, yielding, low-speed passing and collision footprints|
|scripts/bike_fall.gd|Impact transfer, roll under gravity, separate rider tilt, drag and recovery|
|scripts/bodywork.gd|Rebuild the damaged outer mesh, displace trim and expose scuffs|
|scripts/bikes.gd and scripts/kerbside.gd|Two opposing motorcycle paths, temporary rider geometry and shoulder walkers|
|scripts/pavement.gd|Seeded depressions, asphalt patches, cracks and wheel height lookup|
|scripts/art.gd|Original geometry, instance batches, vehicle rigs, lighting and guests|
|scripts/hud.gd|Phone, map, screens, parking predictions, touch and mouse hit areas|
|scripts/sound.gd|Generated PCM engine, UI and completion effects|

## Vehicle model

The car midpoint is offset from the simulated rear axle. With fixed time step, arc distance is speed times time. Heading changes by arc distance times tangent of steering lock divided by wheelbase. Rear-axle displacement uses the half-angle for the step. A new oriented footprint must be clear before accepting motion. Each tick is subdivided to bound the fastest corner motion to 14 cm. A hard boundary test covers every corner separately from the finite wall meshes. A collision stops the vehicle at its last accepted pose. The held pedal cannot inch forward after impact. A gear change or releasing the pedal clears the latch. The player gets one penalty for a hit above 0.8 m/s. There is no full tyre, collision impulse or independent spring model.

Each wheel samples the same deterministic road depressions used to cut the asphalt mesh. Simulated pitch, roll and drop are filtered. Above 5 m/s and a wheel dip exceeding 43 mm, a crossing costs 3.8% of current speed, or 2.3% in the sedan, with a 0.68 s cooldown. Cracks and patches are visual. The driving footprint stays planar.

## Crash response

The narrow phase takes the smallest overlap axis from both oriented footprints at the rejected substep. Project relative motion onto it. Weight the normal speed squared plus 7.5% of tangential speed squared by half the other object's share of combined mass. A solid wall takes a mass share of one. Values below 0.65 leave no damage. The rest convert to damage points on the nearest local panel. The original collision envelope stays conservative as the skin deforms. Dents are rebuilt from the original mesh only when condition changes.

Condition is 100 minus summed damage, clamped to zero. Engine output ranges from 52% to 100%, and forward speed limit from 70% to 100%. Brake authority and steering are retained. Career saves add an optional array of four integers per owned-car slot. Older files default to intact panels. Practice uses a disposable career and the job van resets on retry. Repairs in Gul garage restore the active car with no ledger entry.

For bikes the direction of slide combines initial travel with a mass-weighted impact impulse. The effective strike threshold is 1.45 m/s, accounting for glancing contact. An angular gravity and damping calculation tips the bike and rider at separate rates. Surface drag increases with lean. The bike can rebound briefly when it lands. Its oriented footprint expands on the falling side to include the rider. The swept space is checked at each fixed step. Obstructions can delay a fall or a merge. After about 4.2 s resting, scripted recovery returns the rider and bike upright, then guides them to the nearest clear path point. The road collision model still stops the player's vehicle and the simulation uses no injury system. This is an approximation for the game, without a full rigid-body crash or anatomical ragdoll solver.

## Street activity

Four local cars, four rickshaws and six motorbikes use baked curves. Vehicles check their next pose against the player, one another and the boarding passenger. A queue behind a stationary player can try a short low-speed pass after 1.55 s, with clearance checks. Walkers move along the shoulder and turn back before obstructions. These are bounded local behaviours, so gridlock remains possible. Rider and pedestrian bodies remain collidable at a distance even when hidden from view.

A waiting passenger picks a free shoulder spot. Boarding checks both sides of the car and, when necessary, a route around either bumper. Each leg reserves the sweep of an 88 cm square in segments up to 16 cm long. A blocked path delays the interaction. Recovery recomputes the pickup position. Walking and vehicle meshes remain temporary.

## Career integrity

Offline starts with a hatchback and zero credits. Selection enters negotiation, acceptance assigns a pickup, boarding assigns the destination and a stopped arrival permits completion. Wedding jobs add parking, handoff, van, door and delivery states. Only an eligible final state can issue the next sequential receipt. Ordinary jobs have a 370–470 Cr initial offer. A 1,050 Cr sedan is affordable after at most three of those fares. The premium offer requires the sedan to be active.

Money and ownership are derived by replaying the receipt history. A sedan debit is unique. A checksum and serial identify the newest valid one of two local snapshots. Recovery can roll back to the last intact snapshot. Local storage is an offline convenience, with no server trust or anti-tamper guarantee. Reload abandons unfinished travel, retains completed transactions, and resumes offline at a safe stop. Standalone wedding practice uses an isolated in-memory career and never writes earnings to disk.

## Geometry

The parked vehicle retains its original transform, model and four corners. Two van door sweeps at 3-degree intervals check padded door rectangles through 105 degrees. A 2.3 m working strip must remain clear. A four-connected half-metre grid searches for a path to the carpet using a 1.4 m square clearance envelope, including the open doors. The player holds the accelerator to push the trolley along this checked path. Comparison views show original and final poses.

## Integration boundaries

Public GitHub history is approved. Web hosting, dashboard saving or submission, clips and external messages each require separate approval. Keep the pre-event prototype completely isolated. The working title remains under the owner's control. Future scenarios should reuse vehicle parameters and booking states. Keep the launch district small until performance supports additional locations.
