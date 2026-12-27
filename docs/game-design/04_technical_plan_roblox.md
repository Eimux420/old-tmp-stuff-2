# Cold Start: technical plan for Roblox

Version 1, 20 December 2026. This is file 04 of the design plan: how to build Cold Start in Roblox. The main plan (00_game_design_plan.md) fixes the names, decisions and target numbers, and this file follows them. Files 01, 02 and 03 are written at the same time, so every system here is data-driven: the design files fill in tables, and the code reads them. All numbers are starting values to test.

"Server" means the Roblox game server. "Client" means one player's device. "Test" marks something we have not confirmed on Roblox, and every test goes on the Phase 0 checklist.

File 06, section 12, says how the turn of the year is built. Three of its rules matter from the first map and the first system on. Every kind of ground gets a terrain slot of its own, even where two kinds look the same in winter. Buildings are made without snow, and the snow on a roof is a model of its own. Every system asks the server which season it is.

## How this plan was checked

No Roblox Studio was connected, so no Studio tools were used. Engine facts come from the Creator Hub docs as read on 20 December 2026, two DevForum threads and research note 09. The pages behind the biggest decisions are [Server Authority](https://create.roblox.com/docs/projects/server-authority), the [Server Authority deep dive](https://devforum.roblox.com/t/server-authority-tech-deep-dive-engineering-insights/4624565), a [July 2026 bug thread](https://devforum.roblox.com/t/multiple-server-authority-game-breaking-bugs/4738901), the [Input Action System](https://create.roblox.com/docs/input/input-action-system), [custom terrain materials](https://create.roblox.com/docs/parts/custom-terrain-materials), [streaming](https://create.roblox.com/docs/workspace/streaming), [data store limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits), [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService) and the [ProfileStore API](https://madstudioroblox.github.io/ProfileStore/api/).

## 1. Goals and limits

### 1.1 What the technology must deliver

1. It runs on a 2 to 4 GB Android phone. Android is about 65% of Roblox players, and about 60% of those phones have 2 to 4 GB of memory (note 09).
2. Nobody loses a save. Lost saves and reset bolts were My Summer Car's (MSC's) worst technical failure.
3. The car is data first. Each part is a record on the server, and the 3D car is built from the records.
4. A few central loops do the work. My Winter Car runs about 1,900 visual-script state machines every frame and stutters. Cold Start has about 15 loops.
5. Touch comes first. Every action works with one thumb.

### 1.2 Targets

| Item | Target |
|---|---|
| Test phone | A 2 to 4 GB Android phone from Roblox's test list, such as a Moto G05 or Oppo A18 |
| Frame rate | 30 fps steady on that phone, 60 fps on mid phones and PC |
| Draw calls and triangles in view | Under 1,000 and under 1 million (main plan). On the low phone, 600 and 500,000 |
| Client memory | Under 1,200 MB on a 3 GB phone: our start value, checked against the real crash point in week 2 |
| Server | 8 players, 8 farm plots, crews of 1 to 4 |
| Vehicles | About 16 with physics running at once. Parked vehicles are anchored |
| Loose items | 150 per farm, 600 per server |
| Speed | 1 km/h is about 1 stud per second (1 stud is 28 cm). Stock Kettu 130 km/h, race build 170 km/h |
| Saving | Autosave every 60 seconds. Under 100 KB per player (the limit is about 4 MB) |
| Join time | Under 20 seconds to the van seat on the low phone over 4G |

### 1.3 What the design files must give the programmers

| File | What we need, as tables | Needed by |
|---|---|---|
| 01 | Part catalog: id, slot, install order, bolt count and size, mass, prices, damage zone, fragility, break-off or break-in-place, and each part type's extra values with units and ranges (for example oil level, grade and dirt; mixture; battery charge; tyre wear, pressure and type) | Ids, slots and bolts for all 55 parts in Phase 0. Full data for 12 parts by Phase 1, all by Alpha |
| 01 | Engine model (torque curve, idle, redline, gears, cold start rules, fuel use, heat, wear, failure limits), grip by surface and tyre, vehicle weights, crash damage bands, and the 20 Road Check tests as rules on part state | Engine and grip in Phase 0 week 1 |
| 02 | Weather and temperature tables, need drain and refill rates, effects of low bars, KO and revive, heat sources (radius and output), clothing, food, falling into water. Sleep refills energy, and skips the night only when everybody on the server is in bed, because 8 players share one clock | Phase 1 |
| 03 | Map data placed in Studio: road segments with surface type, plow routes, plots, interaction points, the Ice Road lane, thin ice zones, race checkpoints, traffic routes. Shops, prices, jobs as step lists, police rules, quests. All 8 plots use the same house, barn, shed and sauna models, because a farm loads onto any free plot | One job in Phase 1, all by Alpha |

Every trigger must be something the server can see, such as "part X installed", "engine started", "entered zone Y" or "time is 06:00".

## 2. Project setup

Start from the developer's own `roblox-game-template` repository (file 05). It already has Rojo, rokit, pesde, Jest specs, Selene, StyLua, luau-lsp and GitHub Actions that test every pull request in a CI experience and publish each merge to a staging experience. Where its layout and Module Loader differ from the tree below, the template wins. Keep the ideas: one module per system, pure Sim modules shared by client and server, and no server code where clients can read it.

Recommendation: Rojo and Git for code, Team Create for the world. Rojo is a free tool that syncs script files from your computer into Studio. Git records every change with its author, so the team can review and undo changes. Working in Studio only keeps no code history and allows no automatic checks. Roblox's Rojo page recommends this "partially managed" setup for most teams that use Git: Rojo manages the code, and builders keep editing the map, models and UI in Team Create. Studio's own Script Sync is still beta.

- Pin tool versions in `rokit.toml`: Rojo 7.7, luau-lsp (type checking), Selene (linting), StyLua (formatting) and Lune (runs pure Luau tests outside Roblox). GitHub Actions runs them all on every push. The template already runs Jest specs inside Studio.
- Set `$ignoreUnknownInstances` on services that Rojo and builders share, so Rojo never deletes a builder's work. List only the test place in `servePlaceIds`.
- Use three experiences, as the template does: CI, staging and production. Data stores belong to an experience, so tests never touch real saves.

```text
src/
  first/         -> ReplicatedFirst            loading screen
  shared/        -> ReplicatedStorage.Shared
    Types.luau     save and payload types
    Remotes.luau   the list of remote names
    Data/          catalogs from files 01 to 03 (parts, vehicles, items, prices)
    Sim/           pure modules: EngineSim, ColdStart, Chassis, Grip, Needs, IceLoad, Bolting
  server/        -> ServerScriptService.Server
    init.server.luau   Systems/   Vendor/ProfileStore
  serverStorage/ -> ServerStorage               vehicle templates, dev panel
  client/        -> StarterPlayerScripts.Client
    init.client.luau   Controllers/
tests/
  fixtures/saves/  one real save from every schema version, kept forever
```

- There is one Script and one LocalScript. Everything else is a ModuleScript (a script loaded with `require`).
- Every file starts with `--!strict`. Save and payload types live in `shared/Types.luau`. CI fails on any warning.
- Players can read everything in ReplicatedStorage, ReplicatedFirst, StarterPlayerScripts and StarterGui. Server code goes in ServerScriptService, and templates and the dev panel go in ServerStorage. Never send the developer allowlist, unreleased content or anti-cheat thresholds to clients. API keys go in Roblox's secrets store (`HttpService:GetSecret`) and GitHub Secrets, never in Git.

## 3. Architecture

Every system (server) and controller (client) is a module with two functions: `init()`, which sets up and must not wait, and `start()`, which begins loops and listeners. The entry script runs every `init()` first, then every `start()` in a fixed order.

### 3.1 Systems and controllers

| Server system | What it owns |
|---|---|
| Net | All remotes, created from one list. Rate limits and type checks run before any handler |
| Scheduler | The single Heartbeat loop |
| PlayerData | ProfileStore sessions, schema upgrades, autosave |
| LiveConfig, Analytics | ConfigService values with defaults, AnalyticsService calls |
| Plots and Crews | Plot assignment, crews, permissions, parties |
| Farms, Items | Building and unloading farms; loose items, holding, containers, Lost and Found |
| Parts | Part records, fitting, bolt timers, know-how |
| Vehicles, Engines, Damage | Spawning, ownership, movement checks, Unstuck, towing; slow engine state and cold starts; impacts and breaking parts |
| Clock, Weather, Roads and Ice | Time, weather, temperature; snow depth, plowing, ice capacity |
| Survival | Needs, heat, wetness, KO and revive |
| Economy | Money, shops, bills, orders, scrapyard stock |
| Jobs, Police, Races, Story | Job state machines, fines, races and AI drivers, notes, tapes, badges, Road Check |
| Monetization, Security, DevTools | Passes and receipts; strikes and ghost mode; the developer panel |

Objects with shared behaviour (stoves, doors, beds, fuel pumps, block heater posts) get one manager each, which finds them by CollectionService tag. No object has its own script.

Client controllers: Input, Camera, Hud and Touch, Interaction and Carry, WorkMode, Drive (runs the chassis of your car), VehicleVisuals, Audio, World (lighting and weather effects), Traffic, Menus, Social, Quality (picks effect levels from frame time) and DevPanel.

### 3.2 How systems talk

- Server systems call each other's functions and announce events with signals, for example `Parts.Installed`. Nobody uses `_G`.
- Attributes (named values on an instance, copied to every client) carry shared state: a car's rpm and lights, the clock, the weather.
- Private state (money, needs, know-how) goes only to its player and crew: a `Snapshot` on join, then batched `Delta` messages at most 10 times a second.
- Effects such as sparks use an UnreliableRemoteEvent, which may drop messages.

### 3.3 Startup order

1. Server `init()` creates remotes and collision groups and loads the catalogs. Then `start()` runs: LiveConfig, Clock and Weather, Roads and Ice, Plots, Economy, Vehicles, Items, Parts, Survival, Jobs, Races, Story, Monetization, Analytics, and last PlayerData.
2. For each player, start a ProfileStore session. **If loading fails, kick the player with "Your save could not load, please rejoin". Playing on a blank profile would overwrite the real save.** Then upgrade the schema, check passes and policy, join a crew, assign a plot and build the farm over several frames.
3. `Players.CharacterAutoLoads` is false. When `Player.Presence` becomes `Connected` (loading is done and no pre-roll ad is showing), call `Player:LoadCharacterAsync()` and seat the player in the van.
4. The client shows the loading screen from ReplicatedFirst, builds its UI and input contexts (all disabled), waits for `Snapshot` (asking again after 10 seconds), and then starts.

### 3.4 Central update loops

One Heartbeat connection on each side runs every system at its own rate. Each job is tagged for the MicroProfiler (Roblox's frame-timing tool), so a slow system shows by name.

```lua
--!strict
local RunService = game:GetService("RunService")

type Job = { name: string, interval: number, acc: number, step: (dt: number) -> () }
local jobs: { Job } = {}
local Scheduler = {}

function Scheduler.every(name: string, hz: number, step: (dt: number) -> ())
	table.insert(jobs, { name = name, interval = 1 / hz, acc = 0, step = step })
end

function Scheduler.start()
	RunService.Heartbeat:Connect(function(dt)
		for _, job in jobs do
			job.acc += dt
			if job.acc >= job.interval then
				debug.profilebegin(job.name)
				local ok, err = pcall(job.step, job.acc) -- one broken system must not stop the rest
				debug.profileend()
				if not ok then warn(job.name, err) end
				job.acc = 0
			end
		end
	end)
end

return Scheduler
```

| Loop | Where | Rate |
|---|---|---|
| Chassis and engine of a driven car | Driver's device | Every physics step |
| Cars without a driver, AI racers | Server | Every physics step, only while awake |
| Movement checks | Server | 10 per second |
| Slow engine state, jobs, police | Server | 2 per second |
| Needs, heat, wetness | Server | 1 per second |
| Ice load | Server | 4 per second, only for vehicles on the lake |
| Item cleanup | Server | Every 30 seconds |
| Engine sound | Client | Every frame for your car, 20 per second for others |
| HUD and lighting | Client | 10 and 2 per second |

### 3.5 Remote events

A RemoteEvent carries a message between client and server. Every handler first passes Net's rate limit and type checks (section 12), then the checks below. Distances are in studs.

| Remote | Arguments | Server checks | Limit |
|---|---|---|---|
| Interact | targetId | Target exists, within 10, permission, player not KO | 5/s |
| PickUp, Drop | itemUid; throw | Item free, within 8, hands empty, own or crew item. The server sets the throw speed | 4/s |
| Store, Take | itemUid, containerId | Within 8, container permission, free space | 4/s |
| FitPart | partUid, slotId | Holding that part, slot within 8, part fits, install order, crew may fit, not driving | 2/s |
| RemovePart | vehicleUid, slotId | All bolts loose, owner's "remove parts" switch, hands empty | 2/s |
| Bolt | vehicleUid, slotId, bolt, mode | In reach, owns a tool, crew member, one bolt at a time. Loosening needs the owner's "remove parts" switch. Progress comes from a server timer | 10/s |
| CarControl | vehicleUid, control, value | Sender is the driver, control in the list, value in range | 20/s |
| CarReport (unreliable) | vehicleUid, rpm, throttle, gear | Sender drives the car. Values clamped, used for sound only | 15/s |
| Unstuck | vehicleUid | Crew member, car stuck by the server's own raycasts, cooldown | 1 per 60 s |
| Tow | vehicleUid | Crew member, not racing, and owns a tow call or can cover 150 D with cash plus room on the slate (file 03) | 1 per 10 s |
| Buy, Order, Sell | shop or buyer, item, qty | At the counter or farm phone, in stock, qty 1 to 10, server price, enough money, owner's switch for selling farm items | 3/s |
| Use | itemUid | In hand or backpack, usable, cooldown | 3/s |
| Job | jobId, action | The job's state machine allows it, right place, right items | 5/s |
| Revive | targetUserId, holding | Target is KO, within 6, the server times the hold | 5/s |
| Crew | action, targetUserId, flag | Owner-only actions, crew of 4 or less, target on this server | 2/s |
| Ping, QuickChat | kind or lineId, position | Id from a fixed list, position near the sender. Sent to crew and nearby players | 2/s |
| SetText | field, text | Field in the list, pass owned, length, TextService filter | 1 per 10 s |
| Settings | key, value | Key in the list, type and range | 5/s |
| RoadCheck, Race | vehicleUid, action | At Oskari's or Greta's hut, rules met, fee paid | 1 per 2 s |
| Dev | command, args | Allowlisted UserId or Studio. Every call logged | 5/s |

Server to client: `Snapshot`, `Delta`, `Notify` (a message id and values) and `Fx` (unreliable effects).

## 4. Authority and networking

### 4.1 The two options

Every moving assembly (parts welded into one physics body) is simulated by one machine, its network owner.

- Option A, Server Authority. `Workspace.AuthorityMode` is set to `Server`, which also turns on Next Generation Replication (still beta), fixed simulation, deferred signals, streaming and IAS player scripts. The server simulates everything. Clients predict ahead and roll back when they were wrong. Simulation code runs in `RunService:BindToSimulation()`, and input reaches the server only through InputActions.
- Option B, driver ownership. The server gives a car to its driver with `SetNetworkOwner`. The driver's device simulates it with no delay, and the server checks the results.

### 4.2 Comparison

| Question | A: Server Authority | B: driver owns the car |
|---|---|---|
| Driver's input delay | Predicted. Corrections can snap | None |
| CPU on a cheap phone | Higher. Roblox's deep dive names re-simulation as the main extra cost on clients | Lowest |
| Other players' cars | Inputs copied into attributes, as in the Racing template. Car-to-car hits often mispredict | Seen slightly late |
| Car cheating | Impossible | Possible (teleport, fling, NaN values), so the server checks |
| Client-side traffic (main plan) | Traffic that exists on one client cannot match the server, so it must run on the server or not collide | Works |
| Towing | Simple: the server owns both cars | Both cars get one owner (section 4.5) |
| Maturity | Released July 2026 on beta replication. July 2026 reports: cars floating with VectorForce, steering by moving attachments not predicted, state in Luau tables drifting | Stable for years |
| Code rules | Simulation only in `BindToSimulation`, state in attributes (first 64 per instance), no `Destroy` inside, time from `time()` | Normal scripting plus one checking module |

### 4.3 Recommendation

Build on option B. It fits the cheap phone, the small team and client-side traffic. Money, items, part records and saves belong to the server in both options. Server Authority mainly adds fair movement physics, and our one competitive mode, racing, is protected by server lap checks.

Fallback: switch to A if B fails a line of the week-2 test that A passes. Two rules keep the switch cheap. The chassis, engine and cold start are pure modules in `shared/Sim` (state, input and time step in, new state out), used by both options. A car's fast state (rpm, gear, choke, running) lives in attributes, never in hidden Luau tables. Look at A again when Next Generation Replication leaves beta.

### 4.4 The week-2 test

Make two copies of one test place, one with `AuthorityMode` set to `Server`. Each has a 2,000 by 2,000 stud map with asphalt, snow, a frozen lake, a ditch and a farm with 150 loose items, plus 16 vehicles (8 driven, 4 parked, 2 AI, a tow pair). Eight clients join: the cheap phone on 4G, a 4 GB phone on Wi-Fi and 6 PCs, three of them on the Network Simulator's "Standard Mobile (4G/LTE)" or "Bad Connection (3G)" presets. Each 15-minute run covers driving, a crash, 2 minutes of towing, carrying parts, a cold start and driving on ice.

| Measure | How | Pass line |
|---|---|---|
| Phone frame rate | Performance Stats, MicroProfiler | Median 30 fps, 1% low 20 |
| Phone memory | Developer Console at minutes 1, 5 and 15 | Under budget, under 5% growth |
| Input feel | Slow-motion video, 3 blind testers | Under 100 ms from touch to wheel turn. All 3 say it feels instant |
| Snapping | Watch your own and other cars | No visible jump over 1 stud |
| Server load | Server Authority visualizer (Ctrl+Shift+F6) for A, frame time for B | Heartbeat 59 or more (A). Our scripts under 10 ms per frame (B) |
| Car-to-car crashes | 10 on purpose | No fling |
| Exploit check (B) | A dev cheat moves the car 200 studs at 1,000 studs/s | Snapped back within 0.5 s |
| Towing | 2 minutes at 30 km/h | No break, no fling |

Choose B if it passes every line. Choose A only if B fails a line that A passes.

### 4.5 Ownership rules for option B

1. A driven car belongs to its driver. The server sets this when an allowed driver sits down. A passenger who sat first never owns it.
2. A car with no driver belongs to the server. After 10 seconds standing still with no crew within 30 studs, it is anchored, so nobody can push it into the lake.
3. Cars joined by a tow rope share one owner, so a towed car follows the tow car's driver, and its own driver rides as a passenger until the rope comes off. Test this.
4. Loose items are set to server ownership when they spawn. Held items and cargo are welded in.
5. AI racers, the police car and Bengt's truck belong to the server.

## 5. Vehicles

### 5.1 Which chassis

| | Racing template car | A-Chassis 1.7.2 | Custom raycast chassis |
|---|---|---|---|
| What it is | Roblox's endorsed dune buggy, tuned with attributes. DevForum posts say it uses spring and cylindrical constraints | Popular community kit, MPL-2.0 licence | Ours: one rigid body, each wheel a ray with a spring and tyre forces |
| Server Authority | Built for it | Unknown | Works if forces come from shared code |
| Winter grip | Only Roblox material friction | Own tyre model, needs rework | Full control from our tables |
| Parts that change mass and power | Not designed for it | Large codebase to change | Designed for it |
| Phone cost and fling risk | Several constraints per wheel; wheel joints can explode | Same | 4 raycasts, one force and one torque; no wheel joints |

Recommendation: a custom raycast chassis. Winter grip is a core mechanic, the car changes with every part, and phones need the cheapest physics. Use the Racing template and A-Chassis as references for how driving should feel.

### 5.2 How the raycast chassis works

A raycast sends an invisible line and reports what it hits. Each physics step, on the car's owner:

1. Cast a short ray down from each wheel point (a sphere cast at snowbank edges), ignoring the car itself.
2. Turn the hit distance into a spring and damper force, clamped so a deep hit never launches the car.
3. Compute drive, brake and cornering forces at the contact point, limited by grip (section 5.8) times the load on that wheel.
4. Add up the forces of the four wheels and put them on the car with one `VectorForce` and one `Torque`. `chassis-test` compared this in a simulation with a push each frame (`ApplyImpulseAtPosition`). With the push, a parked car hangs 34 to 94 mm too high and shakes.
5. Below 0.5 studs/s with the brake on, hold the car still so it does not creep.

The body collides through 2 to 6 simple parts, and the wheels are only visual. Keep the default gravity (196.2 studs/s², about 5.6 times real), because changing it also changes jumping. The car itself lives in real gravity: while its wheels carry it, the chassis holds up the rest of Roblox's pull. So file 01's real-world numbers for grip, springs and weight work as they are, and nothing is divided by 5.6. In the air the car falls like everything else in Roblox. How the test's car does all this, with its measured numbers, is in `docs/specs/chassis-test.md`.

### 5.3 How installed parts join the car

- The server clones the part model, lines up its "Mount" attachment with the slot's attachment, and welds it to the car's root part with a WeldConstraint. The car stays one assembly.
- Installed parts have `CanCollide`, `CanTouch` and `CastShadow` off and `Massless` on. Turning off collisions on bolted parts was MSC's best optimisation. The body itself throws the shadow for the whole car, and only the doors and the wheels add theirs.
- Weight comes from data. After every fit or removal, the server recomputes the build stats and resizes an invisible `MassBlock` to the total mass and centre of mass. Seated characters are massless and count as 75 kg. One of Roblox's mass units is 21.952 kg (`Units.luau` in `VehicleSystem`).
- Doors and the bonnet turn on a Motor6D that clients animate from an attribute.
- Seats are plain `Seat`s, not `VehicleSeat`s, because our input actions drive the car and the server sets ownership.

### 5.4 How the engine simulation drives the chassis

One pure module, `EngineSim.step(state, input, stats, dt)`, serves every vehicle and the AI. File 01 owns its rules.

1. When parts change, the server computes build stats from the records (torque, idle, redline, gears, final drive, brakes, mass, tyres, cooling, starter) and copies them to attributes.
2. Fast loop, on the driver's device every physics step: throttle goes in, and torque at the current rpm comes out through the clutch and gearbox to the rear wheels, limited by grip. Wheel speed feeds back into rpm.
3. Slow loop, on the server twice a second: fuel, temperatures, battery and wear, from the server's own view of speed and distance plus the clamped reported throttle. The results return through attributes, so an overheated engine loses power.
4. Cold start: the driver's device runs `ColdStart` for instant feel and sends the choke and crank inputs as `CarControl`. The server runs the same module with the same random seed and has the final word. If the two disagree, the engine stalls, which reads as a failed start.
5. Steering assist and the automatic gearbox sit between the input and the chassis.

### 5.5 Crash damage and parts breaking off

RigidConstraint and WeldConstraint have no break force, so breaking is scripted.

1. The server samples each moving vehicle's velocity 10 times a second. A change of more than 4 m/s between samples (about 4 g, far beyond braking) is an impact. Its direction gives the zone (front, rear, sides, roof, underbody), and its size gives the severity.
2. Parts in that zone take damage by their fragility (file 01). Past its break limit, a part breaks off. Loose bolts lower the limit: limit = minimum + (maximum - minimum) x tightness, the rule MSC uses.
3. To break a part off, the server removes its weld. The part becomes a server-owned loose item with collision and mass, its speed capped at 80 studs/s, and its record moves to "world". At most 3 parts break off in 2 seconds. Extra damage breaks parts in place.
4. Damage from another crew's car, found by distance and closing speed, is multiplied by 0.25 (main plan).
5. Loose bolts can let a part drop off while driving. Work mode shows loose bolts as yellow rings, so this never feels random.
6. Traffic cars exist only on players' devices, so the server cannot see them. The driver's device reports a hit by its own traffic car, and the server counts that impact as Light at most (file 01, section 9.1). The server can check the claim, because it can work out the traffic schedule from the same seed (section 8.5).

### 5.6 Anti-fling limits

- The chassis clamps its own forces.
- The server checks driven cars 10 times a second. On NaN or infinite values, spin over 12 radians per second for 0.3 seconds, or speed over the build's limit (1.3 times its top speed, and never less than 60 km/h, from file 01), it takes ownership, stops the car, sets it upright at its last good position and hands it back.
- Server-owned loose items faster than 150 studs/s are slowed to 50.
- Collision groups set what hits what: held items hit nothing, loose items and debris ignore characters, and the "Ghost" group hits only the world. A player who rams other crews 3 times in 2 minutes becomes a ghost for 2 minutes (main plan).

### 5.7 Unstuck button

The button is free, has a 60-second cooldown and works for any crew member. The server confirms the car is stuck with its own raycasts: upside down, no wheel on the ground for 3 seconds, or no progress for 10 seconds at full throttle. Then it lifts the car 3 studs and sets it upright. In a ditch, it moves the car to the nearest road point within 25 studs, never across ice. It does not work in races or police stops.

### 5.8 Winter grip

Our wheels never touch the ground physically, so Roblox's material friction does not apply to cars. Grip = surface grip x tyre factor x tyre condition x pressure factor x temperature factor. File 01 sets the numbers in its section 12.1 (see section 19, item 1).

- On a road, the road segment gives the surface in both seasons: its own ground, and its snow or mud level (file 06, section 12.3). A bridge counts as its road segment. Off the road, each wheel ray's `RaycastResult.Material` gives it: Asphalt is dry road, Glacier is packed snow, Snow is fresh snow, Mud is slush, and Ice is ice. That is the winter reading, and file 06, section 12.3, has summer's. Garage floors carry a `Surface` attribute.
- Custom terrain materials (`Terrain:SetMaterialSlot`) keep their base material's physics. The docs say a MaterialVariant's physical properties "aren't yet respected" on terrain slots. A wheel ray returns the slot's base material: `chassis-test` tried it with Snow, Ice and Asphalt. So our own terrain looks work with the grip table, but two slots with the same base look the same to a wheel. On a road that does not matter, because the segment gives the surface. Off the road the slot's number tells them apart, read with `ReadVoxelChannels` (file 06, section 13.6). `ReadVoxels` does not help: it reports every custom slot as Grass.
- Deep snow adds drag from the road segment's snow depth (section 8.3).

### 5.9 Thin ice

- The lake surface is a grid of anchored "LakeIce" parts over terrain water, so one car can fall through one spot.
- Each lake cell holds 2 x (ice thickness in cm)² x file 02's ice strength for the weather, in kg (file 01, section 12.8). File 03 gives each zone's thickness. Cells on the lanes never break, except on the last evening of winter (file 06, section 2.3).
- Four times a second, the load of each vehicle on the lake (mass, cargo, occupants) is compared with the capacity. Over capacity for 2 seconds, the ice cracks, and 3 seconds later it breaks. Each vehicle has its own timer, which resets after 1 second on safe ice.
- The car moves to a "Sinking" collision group that does not hit LakeIce, and it drops into the water. File 02's rules handle the people. The car is then hidden and marked sunk until Bengt recovers it with water-damaged electrics (section 19, item 3).

### 5.10 Other vehicles

The van, Tuisku the tractor, the plow truck, AI racers, the police car, Bengt's truck and the snowmobile use the same chassis with definitions from file 01. The kick-sled is a light body pushed by kick impulses. Pushing a car adds a small force through the car's owner. Nobody drives the bus: a ride is a short scene, and at the end the server takes the fare and moves the player to their stop (file 03).

## 6. Car part data

A part type is static data from file 01 (`shared/Data/Parts.luau`). A part record is one real part in one farm's save.

```lua
--!strict
export type PartRecord = {
	u: string,        -- unique id on this farm, for example "k3f"
	t: string,        -- part type id from file 01, for example "carb_single"
	at: string,       -- where it is: "car:v1:carb", "stand:s1:carb", "box:c4", "bp:12345", "lost", "world"
	b: string?,       -- bolts, one digit each from 0 (loose) to 8 (tight), for example "8880"
	c: number,        -- condition 0 to 100, with up to 2 decimals so slow wear survives a reload
	q: number?,       -- quality: 0 used, 1 new (default, not saved), 2 racing
	x: { [string]: number }?, -- extra values, for example { oil = 3.2, grade = 1, dirt = 4 }
	p: { number }?,   -- position relative to its building, only when at is "world"
}

export type VehicleRecord = {
	v: string,        -- vehicle id on this farm, for example "v1"
	k: string,        -- kind from file 01: "kettu", "van", "tuisku" or "kicksled"
	x: { [string]: number }, -- file 01 section 14.2: te and the time it was set, odo, stk, frost, sunk, and the van's and Tuisku's fluids
}
```

- A part is installed when `at` starts with "car:". "Installed" is not stored separately, so the record cannot contradict itself.
- Records hold no Instances, CFrames or Color3 values. Every extra value is checked against file 01's ranges on load.
- On load, the server rebuilds each vehicle from its records (the body, then parts in install order) with the car anchored, and releases it only when it is complete. Saved physics positions are never the truth, which removes MSC's "parts fall off after loading" bugs.
- Short keys, condition with at most 2 decimals, bolts as digits and missing defaults keep a record at 60 to 100 characters, so the Kettu is about 5 KB. Ids come from a base-36 counter. Roblox compresses saves itself, so we do not.
- Duplicate ids are removed and logged on load. A duplicate is a bug, and it must never become free parts.
- Part type ids from file 01 never change after launch, because every save stores them. A part's name on screen can change, but never its id.

## 7. Items and carrying

### 7.1 Kinds of item

| Kind | Examples | How it exists |
|---|---|---|
| Backpack | Food, spark plugs, bulbs, tapes | Data only. Big Backpack adds 4 slots |
| In your hands | Wheels, battery, doors, engine parts, logs | A real object welded to the character |
| Handles | Doors, bonnet, choke lever, hoist chain | DragDetector |
| Containers | Shelves, fridge, boot, Lost and Found crate | Data lists with a few props |

Personal items save in the player's profile, and farm items save in the farm. On a KO, carried items drop where the player fell, with a map marker (main plan).

### 7.2 Carrying and handles

Recommendation: a server-controlled hold for carrying, and DragDetector for handles. A DragDetector makes a part draggable on every device without extra code, which suits doors and levers. For carrying parts across a farm on a phone, a hold is more reliable and easier to secure. A tap, a click, E or gamepad X sends `PickUp`. The server checks it and welds the item to the hands with collision and mass off. `Drop` removes the weld, sets server ownership and gives the item the player's velocity, capped. DragDetectors keep `RunLocally` false, so the server runs the drag, and use `PermissionPolicy` `Scriptable`, so only the crew can move farm handles.

Items of 25 kg or more, and glass, have two handles. With a crewmate on each handle, both walk at 70% speed, and either one can fit the part (file 01, section 5.5). The parts trolley is a cart that one player pushes at 50% speed with one heavy item on it.

### 7.3 Fitting and bolting

1. Near the car, the client shows a ghost outline on the nearest empty slot within 6 studs that accepts the held part.
2. "Fit" asks the server, which fits the part with all bolts at 0.
3. In Work mode, holding a bolt ring sends "tighten" and releasing sends "stop". The server times the bolt at the tool's speed, so a hacked client cannot bolt instantly. The client shows progress at once and corrects it to the server's answer.
4. From Know-how 2, which is 3 fits (file 01, section 5.4), a long press tightens all bolts in order.

### 7.4 Limits, cleanup and Lost and Found

- Loose items are server-owned and fall asleep when still, so 150 resting items cost little. Items put in the van snap to cargo slots and weld in.
- Past 150 loose items per farm or 600 per server, new items go into a container as data.
- Empty bottles and wrappers despawn after 5 minutes. Car parts and tools never do.
- Items below the world, in water, or untouched for 30 minutes away from their farm go to Lost and Found, as do a farm's stray items when it unloads. The crate is a data list, and taking an item spawns it into your hands. Nothing owned by a farm is ever deleted.

### 7.5 Character animation

Carrying, pushing, wrenching and shovelling need blended animations. Build them as one Animation Graph per rig (an `AnimationGraphDefinition` from Studio's graph editor) and drive it with `AnimationTrack:SetParameter`, for example `Carry` and `CarryWeight`, instead of hand-blending tracks with `AdjustWeight`. Stay within the docs' soft limit of 16 parameters, prefer numbers and booleans to strings, and test one graph on the low phone in Phase 1.

## 8. The world

### 8.1 Streaming

Instance streaming sends each client only the nearby part of the map, which saves memory and join time.

| Setting | Value | Why |
|---|---|---|
| `StreamingMinRadius` | 128 (test 64) | The area around a fast car loads first |
| `StreamingTargetRadius` | 1,024 | About 6 seconds of driving at race speed |
| `StreamOutBehavior` | Opportunistic | Frees memory beyond the target radius (docs recommend it) |
| `StreamingIntegrityMode` | PauseOutsideLoadedArea | Main plan: pauses a player who outruns streaming |
| `ModelStreamingBehavior` | Improved | Docs recommend it |
| Vehicles and farm buildings | `ModelStreamingMode` Atomic | A whole car or nothing |

Use Persistent models rarely, as the docs warn. Before teleports (health centre, tow, Unstuck), call `Player:RequestStreamAroundAsync`. Show our own pause screen while `Player.GameplayPaused` is true, and test pauses at 170 km/h on 4G.

### 8.2 Farm plots

- A farm loads onto any free plot, so its contents are saved relative to their buildings. Unused plots look abandoned (main plan). Loading builds a few hundred instances per frame.
- Vehicles left away from the farm are parked at the farm on the next load, because their old spot on a public road may be taken. Items left away go to Lost and Found (main plan).
- When the owner leaves, the server saves and releases their profile at once, and farm items held by the crew go into the saved Lost and Found. The farm stays for 2 minutes, read-only, so the crew can get out of the cars, then unloads (section 19, item 4).
- If `Player.PartyId` is set, `SocialService:GetPlayersByPartyId` finds party members on the server, and the newcomer joins their crew. Test whether Roblox puts a whole party on one server (Studio has a Party Simulator).

### 8.3 Terrain, SLIM and procedural models

- Road snow: the server stores the snow depth (0 to 30 cm) of each road segment from file 03. Blizzards add snow, and plows and Tuisku's blade remove it. Clients scale a snowbank mesh per segment.
- Tyre ruts and footprints are client-only pooled strips that fade (200 per device, 60 on the low tier). We do not deform terrain or use EditableMesh.
- Custom terrain materials add looks such as dirty roadside snow and dark ice. Scripts can use them in any place; only Studio's terrain tools need Expanded Terrain. Each kind of ground gets a slot of its own, because the turn of the year restyles whole slots (file 06, section 12.3).
- For whoever builds the map, from `chassis-test`: the surface of terrain stands 2 studs above the block that fills it, and Ice terrain is bumpy, up to 0.55 studs (15 cm). So smooth ice is made of parts, like the lake (section 5.9).
- SLIM gives distant models light versions built in the cloud (`Model.LevelOfDetail`). Use it for village house shells, the church, the factory ruins, the radar station, forests and the far shore. It needs streaming, a published place and Team Create, and skips anything that moves by physics, animates, or has particles or a Humanoid, so never use it on farms or vehicles. A script may move a whole model with `PivotTo`, and the turn of the year does. Buildings are built without snow, and their snow caps are far models of their own (file 06, section 12.4).
- Procedural models (models built from parameters) speed up fences, spruce markers, log piles and power lines in Studio.
- Thin ice zones are invisible anchored parts with `IceCm` and `Lane` attributes (section 5.9).

### 8.4 Clock, weather and light

- The project file sets the light every device starts with (`docs/specs/light-settings.md`). `LightingStyle` is Realistic, because only that gives car lights clear shadows. `PrioritizeLightingQuality` is off, so a weak phone gives up shadows before view distance. The sun stands at a winter noon until the clock moves it. A game can't change `LightingStyle` while it runs, not even for one device: Studio refused it when `clock-and-panel` tried ("lacking capability PluginOrOpenCloud"). So every device gets the style that the place is published with. The phone test tries Soft by publishing the test place a second time with it.
- `Lighting.ClockTime` does not move by itself. The server publishes a clock anchor as attributes. Clients compute the time from `Workspace:GetServerTimeNow()` with the main plan's curve (75 seconds per in-game hour by day, twice as fast at night). A second curve maps hours onto `ClockTime`, so the sky is light from about 08:30 to 15:30. Tune `GeographicLatitude` for a low sun.
- The server publishes the season, the weather type, the next type and blend times, sets `Workspace.GlobalWind`, and computes the temperature used for survival. Clients drive Atmosphere, Clouds and snow particles.
- Nights are blue, never black, with northern lights on clear nights. Only the 8 nearest car lights are real SpotLights (4 on the low tier), and only your own car's lights cast shadows. Windows glow with emissive surfaces.

### 8.5 Traffic on players' devices

Each client runs its own traffic within 600 studs (3 cars on the low tier, 6 on others), anchored and moved along road lines. Schedules come from server time and a shared seed, so players see similar traffic. Just before a collision, the traffic car is unanchored with its current velocity, so the crash is physical. The server sees the crash from the player's car's velocity change (section 5.5). Pekka's plow, Constable Nyberg's police car and checkpoints, and the moose are server objects, because they clear road snow, give fines and count for badges (file 03). The server moves them along road lines on a timeline, which costs little.

## 9. Saving

### 9.1 Keys, locks and ProfileStore

- One key per player, `User_{UserId}`, holds the profile and the farm.
- A session lock lets only one server own a save at a time. Without it, a quick rejoin on another server can duplicate or erase items.
- Recommendation: ProfileStore, a free, open-source module by MadStudio and the successor to ProfileService. It handles locks, retries, release on shutdown and version queries, and it writes with `UpdateAsync`. Its default autosave period is 300 seconds. We set 60 with `ProfileStore.SetConstant("AUTO_SAVE_PERIOD", 60)`.
- Before launch, register a right-to-be-forgotten deletion template, `User_{UserId}`, for every store.

### 9.2 Size and budgets

| Part of the save | JSON size |
|---|---|
| Player: money, the slate (file 03), stats, settings, badges, know-how, clothing, tools, backpack, tapes and caches found, licence stamps, work day and job limits, daily favour and real-day pay, loot pickup times, last 100 receipt ids | 6 to 10 KB |
| Kettu, van, Tuisku and kick-sled | 8 to 12 KB |
| Farm items (up to 150 loose, 300 stored) | 15 to 30 KB |
| Upgrades, orders, Lost and Found, quests, Bengt's top-up number (file 03), crew permissions, the "Visitors welcome" switch | 2 to 4 KB |
| Total, one farm (with a Hardcore farm) | About 30 to 55 KB (60 to 110 KB) |

A key holds up to 4,194,304 characters. Storage per game is 500 MB plus 1 MB per player who ever joined, so we use about a tenth of it.

| Budget per server per minute, 8 players | Limit | Our use |
|---|---|---|
| Writes (`UpdateAsync` counts as a read and a write) | 60 + 40 x 8 = 380 | About 8 autosaves plus purchase saves |
| Ordered data store writes | 30 + 5 x 8 = 70 | Race results |
| Sorted reads (`GetSortedAsync`) | 5 + 2 x 8 = 21 | 7 boards (Stock lap times built in, 6 on Greta's wall), each refreshed every 60 seconds: 7 reads |

Autosaves are spread out by UserId. Extra saves follow Robux purchases, "First spark", Road Check passes and purchases for a friend's farm, at most once every 10 seconds per player.

### 9.3 Shutdowns and updates

`game:BindToClose` gives about 30 seconds when a server closes, and ProfileStore saves and releases every session in that time. Our `OnSave` handler, which must not wait, copies the live positions of cars and items into the profile before each save. Updates go out with Roblox's "Migrate to Latest Update" option.

### 9.4 Schema versions

Every save stores `schema`, a whole number for the shape of its data. Each release lists the steps that upgrade one version to the next.

```lua
--!strict
local MIGRATIONS: { [number]: (data: any) -> () } = {
	[4] = function(data) -- version 4 to 5: part type "carb_old" was renamed
		for _, part in data.farm.parts do
			if part.t == "carb_old" then
				part.t = "carb_single"
			end
		end
	end,
}
```

1. **A server never loads a save with a newer schema than it knows.** During an update, old and new servers run side by side. An old server ends the session with the data unchanged and asks the player to rejoin.
2. Before upgrading, copy the raw data to a "PreMigration" store.
3. Run each step from the save's version to the current one, then `Reconcile()` to add new fields.
4. Removed part types are mapped to new ones or refunded, never silently deleted.
5. Every release adds a fixture save, and CI upgrades every fixture from every old version.

### 9.5 Backups and rollback

- Roblox keeps the first write of each key in each UTC hour as a version, for 30 days after it is overwritten.
- The rollback command in the dev panel finds a version with `ProfileStore:VersionQuery`, kicks the player if online, and writes the version back with `Profile:SetAsync()`. Restores are logged, and the replaced data is kept. Practise this before launch.
- Kill switch: `SaveWritesEnabled` in ConfigService stops all writes if an update corrupts data.
- Every save is checked first: money is finite and zero or more, there are no duplicate ids, and the size is under 1 MB. A failed check skips that save and keeps the last good one.

### 9.6 Crews, Hardcore and leaderboards

- Crew work on a farm changes the owner's profile. Money, know-how, clothing and badges stay in each player's own profile. A purchase of 100 D or more for a friend's farm saves both profiles at once.
- A Hardcore farm is a separate slot, `farms.hardcore`, in the same key. When it ends, `HardcoreFarm.endFarm` moves it to `farms.hardcoreEnded`, hidden for 30 days (section 19, item 5). A Hardcore farm never ends from falling out of the world, a server hiccup or a disconnect.
- Roblox's built-in Friends and Global leaderboards read one registered OrderedDataStore, and only one can be active. Use it for Stock class lap times, in whole milliseconds, and test its sort order. Other boards are in-game at Greta's hut (section 19, item 2). Only the Races system writes scores, from laps the server timed. Weekly boards use a new store name each week, such as WeekendPoints_2026W51, so the Monday reset needs no deletes.

## 10. Input and UI

### 10.1 Input Action System contexts

In the Input Action System (IAS), an InputContext is a set of controls that is switched on or off, an InputAction is one action such as "Throttle", and an InputBinding links an action to a key, stick or screen button.

| Context | Priority | Sink | On when | Main actions |
|---|---|---|---|---|
| Menus | 3000 | Yes | A full-screen menu is open | Navigate, Confirm, Back |
| WorkMode | 2000 | Yes | In Work mode | Pick area, Tighten, Loosen, Tighten all, Next bolt, Exit |
| ColdStart | 1500 | Yes | Driver seat, also while the engine runs: the choke still needs a hand then, and the Start button stops the engine | Choke (Direction1D), Crank (Bool, hold), Ignition |
| Driving | 1000 | Yes | Driver seat | Throttle and Brake (Direction1D), Steer (Direction2D, X used), Handbrake, Shift, Lights, Horn, Camera, Exit |
| Carrying | 600 | No | Holding something | Drop, Throw, Fit |
| OnFoot | 500 | No | Walking | Interact, Grab, Sprint, Push |
| Always | 100 | No | Always | Ping wheel, Map, Notebook, Quick chat |

A context that sinks blocks its inputs from lower contexts. It must outrank Roblox's default player contexts, or Space throws the driver out of the seat: priority 1000 is enough (`chassis-test`). Read analog values with `GetState()` every frame.

When the cold start and the driving come together in one car, both contexts are on at once, and ColdStart takes its keys away from Driving. So the gas (W and the right trigger, which are in both today) belongs to Driving only, and the cold start reads it there. D-pad down is used twice: it pushes the choke in, and it puts the car back on its wheels. One of the two needs another button. Both tests also have their own keys for getting out and changing the view, and one of each is enough.

### 10.2 Touch driving and the June 2026 gap

In June 2026 developers reported that four on-screen buttons could not feed one direction action. The reason: `UIButton` bindings work only with Bool actions, and `Up`, `Down`, `Left` and `Right` take only key codes. The documented way around it is to give each analog action an extra InputBinding with `Type` set to `Scriptable`, and feed it from our own touch controls with `InputBinding:Fire()`.

```lua
--!strict
local throttle = drivingContext:WaitForChild("Throttle") :: InputAction -- Direction1D

local touchThrottle = Instance.new("InputBinding")
touchThrottle.Type = Enum.InputBindingType.Scriptable
touchThrottle.Parent = throttle

-- Called by our pedal widget: 0 to 1, from how far up the pedal the thumb is
local function onPedal(amount: number)
	touchThrottle:Fire(math.clamp(amount, 0, 1))
end
```

- `Fire` throws an error on a binding that is not Scriptable, and it is ignored while the action or context is off.
- The pedals read the thumb's height, so touch players get part throttle. Steering uses buttons or optional tilt (`UserInputService:GetDeviceGravity()`), sent as `Fire(Vector2.new(x, 0))`.
- What `chassis-test` and `cold-start-test` showed in Studio: in its phone simulator, `Fire` moves the pedals, the steering, the choke and Start by touch, and `GuiService.TouchControlsEnabled = false` hides the walking thumbstick. Gamepad triggers do move a Direction1D action, though Roblox's docs don't say so: half a pull is half gas, and the first tenth of the way does nothing.
- Still open: the same by touch on a real phone, and for option A, whether `Fire` values reach `BindToSimulation`.

### 10.3 Other input and UI rules

- `UserInputService.PreferredInput` (Touch, Gamepad or KeyboardAndMouse) decides which buttons and prompt icons to show. Do not check `TouchEnabled`.
- Walking speed is 12 studs/s, 10 on ice and 18 when sprinting, before file 02's slowdowns. File 03's travel times and heat-point spacing use these numbers.
- Low bars slow walking (main plan). The Character Controller Library is meant to replace `WalkSpeed` changes, but it is a Studio beta, so the server sets `WalkSpeed` in one function until the library ships.
- UI uses Scale sizes with aspect ratio and text size constraints, and stays inside `ScreenGui.ScreenInsets`. Check every screen in the Device Simulator on the smallest phone, a tablet and a PC.
- No button is smaller than Roblox's jump button, and the pedals are the biggest. A text size setting scales the HUD, and every hold can be a toggle (main plan). The dashboard is part of the car model, so the driving HUD stays almost empty.

## 11. Audio

In the Audio API, an AudioPlayer plays a file, Wires carry its sound through effects (AudioEqualizer, AudioDistortion, AudioFader) to an AudioEmitter (a speaker in the world), and an AudioListener at the camera hears it.

Engine sound is built on clients from the car's rpm, throttle, running and damage attributes:

| Layer | Reacts to |
|---|---|
| Starter motor | Battery charge lowers its pitch |
| Idle, low, mid and high loops | Crossfaded by rpm. `PlaybackSpeed` (0 to 20, also changes pitch) is scaled from each sample's recorded rpm |
| On-load and off-load | Throttle and engine load |
| Missing silencer | Louder, more bass, exhaust pops |
| Worn bearings, cold engine | A knock that speeds up with rpm; wobble and misfires until warm |
| Overheating, loose fan belt | Hiss and squeal |

Your car and the 3 nearest get full sound, cars within 300 studs get one loop, and cars beyond are silent. Radios are AudioPlayers wired to emitters. The playlist position comes from server time, so friends hear the same song, and the blizzard warning plays about 2 minutes ahead. Music, vehicles, world and interface have separate volume sliders. Voice chat uses `VoiceChatService.UseAudioApi`.

## 12. Security

### 12.1 Rules for every remote

1. The server owns every important fact. Clients only ask.
2. Check the type, then the range, then permission, then whether the action is possible.
3. Reject NaN (`x ~= x`) and infinite numbers, cap string lengths, and accept no tables.
4. Re-check the world on the server: distance, ownership, state.
5. Fail silently. Never use `InvokeClient`, because a client that never answers would freeze a server thread.

```lua
--!strict
-- Net.on adds the rate limit and logging before the handler runs
Net.on("FitPart", { rate = 2, burst = 4 }, function(player: Player, partUid: unknown, slotId: unknown)
	if typeof(partUid) ~= "string" or typeof(slotId) ~= "string" then return end
	if #partUid > 12 or #slotId > 24 then return end
	local held = Items.getHeld(player)
	if not held or held.uid ~= partUid then return end -- must be holding that part
	local car, slot = Vehicles.findSlotNear(player, slotId, 8)
	if not car or not slot or not Crews.can(player, car.farmId, "FitParts") then return end
	if not Parts.canFit(car, slot, held) then return end -- type, install order, slot empty
	Parts.fit(car, slot, held, player) -- changes the record first, then the 3D model
end)
```

Every remote has a token bucket per player: a store of allowed calls that refills at a fixed rate. Extra calls are dropped and counted, and 50 times the limit for 10 seconds means a kick. Nobody is banned automatically, because phone lag causes bursts. Repeat cheaters found in the logs are banned by hand with `Players:BanAsync`.

### 12.2 Exploits and defences

| Exploit | Defence |
|---|---|
| Fake job pay | Jobs are server state machines. Place and items are checked, and pay comes from the server's table |
| Selling one item many times | The item is consumed in the same step |
| Duplicating items by rejoining during a save | Session locks. Duplicate ids are removed on load |
| Server hopping for better scrapyard stock | Stock is seeded by the real date and the farm, so every server shows the same stock |
| Two players grabbing one item | Each item has one state (free, held, stored). The first valid request wins |
| Taking another crew's parts or driving their car | Ownership and crew permissions on every request. The seat ejects drivers without permission |
| Teleporting or speed-hacking a car (B) | Server checks 10 times a second, snap back, ownership taken after 3 strikes |
| Fake race times | The server times laps from its own checkpoint checks and rejects laps under each class's minimum |
| Flinging, or pushing other crews' cars into the lake | Speed caps, NaN checks, ghost mode, parked cars anchored, damage from other crews x 0.25 |
| Instant bolting or Unstuck as a teleport | Server timers. Unstuck only lifts, or snaps to a road within 25 studs |
| Fake revives | Distance check, and the server times the hold |
| Fake purchases | No grant remote exists. Only receipts grant products |
| Debug commands | Server allowlist in every Dev handler |
| Walk speed hacks | The server checks character speed over time, and every valuable action is distance-checked |

Plate text, the dog's name and crew names go through `TextService:FilterStringAsync` and `GetNonChatStringForBroadcastAsync`, and saved text is filtered again when it loads. Quick chat uses fixed lines only.

## 13. Performance

### 13.1 Budgets

| | Low phone (2 to 4 GB) | Mid phone or tablet | PC and console |
|---|---|---|---|
| Frame rate | 30 fps | 60 fps | 60 fps |
| Our scripts / physics per frame | 4 ms / 4 ms | 3 ms / 3 ms | 2 ms / 2 ms |
| Draw calls | 600 | 1,000 | 1,000 |
| Triangles in view | 500,000 | 1,000,000 | 1,000,000 |
| Traffic cars, rut strips, real car lights | 3, 60, 4 | 6, 200, 8 | 6, 200, 8 |

| Item | Budget |
|---|---|
| Instances streamed in on the low phone | 60,000 |
| One loaded farm, without the map | 4,000 instances |
| Full Kettu | 120 BaseParts, 400 instances, about 12,000 triangles |
| Vehicles with physics running | 16 per server. Over that, the oldest idle one is anchored |
| Awake loose bodies | 40 |
| Particle emitters and AudioPlayers active per client | 20 and 32 |

The Quality controller picks Low, Medium or High for our effects from the frame time in the first 20 seconds. Bolts are not instances: they exist only as rings in Work mode.

### 13.2 Rules

- Never write properties every frame on parked cars or resting items, because that wakes them. Anchor whatever does not move.
- Reuse meshes, textures and materials so the renderer can batch them. Textures are 512 by 512 for big surfaces and 256 by 256 for small ones (main plan). Only big objects cast shadows.
- Roblox publishes no memory limits, and Studio's emulator is not accurate for memory. In week 2, add content on the 3 GB phone until it crashes, and set the budget at 70% of that. Memory that rises while idle means a leak, so every system cleans up after players and objects.

### 13.3 Testing on a real phone

Every week, play the published test place on the low phone for 15 minutes with 7 other players. Record the median and 1% low frame rate, memory at minutes 1, 5 and 15, and ping. A frame rate that falls over time means the phone is overheating. Tools: the MicroProfiler (Ctrl+F6; on phones, turn it on in Roblox's settings menu), the Developer Console (F9) for memory, the Performance Stats overlay, the Creator Hub performance dashboard, and Studio's Device and Network Simulators.

## 14. Analytics and live config

### 14.1 AnalyticsService events

Events work only from the server and only in published games. We log each one after the action has succeeded.

| Need (main plan) | Call | Details |
|---|---|---|
| First-hour funnel | `LogOnboardingFunnelStepEvent(player, step, name)` | 1 joined, 2 van started, 3 reached the farm, 4 stove lit, 5 barn opened, 6 wheels on, 7 first drive to the village, 8 first purchase, 9 first job. Each step once per player |
| Build funnel | `LogFunnelStepEvent(player, "KettuBuild", farmId, step, name)` | 1 engine assembled, 2 engine in the car, 3 "First spark", 4 first drive, 5 Road Check passed, 6 first race, 7 Ice Cup won. Test whether a funnel session can last weeks |
| Money | `LogEconomyEvent` | Currency "Daler". Sources: jobs and prizes (Gameplay), sales (Shop), the 300 D start (Onboarding). Sinks: parts, food and petrol (Shop); repairs, bills, fines and tows (ContextualPurchase) |
| KOs and sessions | `LogCustomEvent(player, "KO")`, `LogCustomEvent(player, "SessionEnd", minutes)` | Custom fields: cause, area, crew size; device type (PreferredInput) |

Limits: 3 custom fields per event (check the Custom fields page for the code), 100 custom event names, 10 funnels, 10 economy resource types, and 120 + 20 x concurrent players events per minute for the whole game.

### 14.2 ConfigService and experiments

ConfigService (server only) changes values on live servers without a restart. LiveConfig wraps `GetConfigAsync()` in a pcall with defaults from `shared/Data`, and refreshes when `UpdateAvailable` fires. Live values include job pay, prices, scrapyard stock, the KO bill, need drain rates, blizzard frequency, ice thickness, traffic density, feature switches and `SaveWritesEnabled`.

Experiments use `GetConfigForPlayerAsync(player)`. Read the value only when the player reaches the feature. An experiment runs 14 to 60 days with up to 2 variants and a control. Games under about 1,000 daily players struggle to get results, so start after the soft launch. First tests: starting money (300 or 400 D), warmth drain, and how forgiving the first cold start is.

## 15. Testing

- Unit tests: `shared/Sim` and the economy maths use no Roblox services, so Lune runs their tests in CI. Randomness is passed in, so tests use fixed seeds. Test money, migrations, receipts and the cold start first.
- Multi-client tests: run Studio's "Server & Clients" mode with 4 players for every shared feature, with both join orders, leaving in the middle of an action, and streaming out and back in. Before each phase ends, run a Team Test with 8 people and the cheap phone.
- Network and devices: the Network Simulator (beta) adds latency, jitter and packet loss. The Device Simulator and Controller Emulator cover screens and gamepads. None of them replaces the weekly phone test.
- Debug panel: it is kept in ServerStorage and copied only to allowlisted UserIds, or in Studio. **Every Dev command re-checks the allowlist on the server, because remote names are public.** Commands reuse gameplay functions (money, parts, condition, time, weather, needs, ice, KO, teleport, save, restore, loading a fixture, `ConfigService:SetTestingValue`, chassis debug lines), and every use is logged.

## 16. Payments

### 16.1 Game passes

| Pass (main plan) | Robux | Grant |
|---|---|---|
| Big Backpack | 99 | 4 more backpack slots |
| Paint and Sticker Shop | 149 | Paint menu. Plate text is filtered |
| Radio Mixtapes | 99 | Extra radio tracks |
| Farm Dog | 249 | A server-run dog that follows you, barks when warmth is low and finds lost items and tapes. AnimationController, no Humanoid. Its name is filtered |
| Big Garage | 199 | More storage and a second car bay |
| Starter Pack | 149 | Jacket, socket set and 2 tow calls, granted once and remembered in the profile |

Check passes on join with `MarketplaceService:UserOwnsGamePassAsync` in a pcall. If the check fails, try again in 30 seconds, and never remove a pass because a check failed. Purchases during play arrive through `PromptGamePassPurchaseFinished` on the server.

### 16.2 Developer products and receipts

A product only adds a token or an item to the save: Tow Truck 29, Quick Revive 25, cosmetics 25 to 149, or support 25 to 1,000 (a flag that awards the thank-you badge). Using a token is normal gameplay, so a grant never fails because of game state. A Tow Truck call is used at once. Without Robux, the same tow costs 150 D in the game (main plan).

Receipts go through `MarketplaceService:BindReceiptHandler`, the newer alternative to `ProcessReceipt`. Roblox delivers a receipt again until the handler returns `Processed`, so a second delivery of the same receipt must change nothing.

```lua
--!strict
local MarketplaceService = game:GetService("MarketplaceService")

MarketplaceService:BindReceiptHandler(Enum.ReceiptType.DeveloperProduct, function(receipt)
	local profile = PlayerData.getActive(receipt.PlayerId)
	if not profile then
		return Enum.ReceiptDecision.NotProcessedYet -- delivered again later
	end
	local data = profile.Data
	if data.receipts[receipt.PurchaseId] == nil then
		Products.grant(data, receipt.ProductId) -- adds a token or item, nothing else
		data.receipts[receipt.PurchaseId] = os.time()
	end
	if not PlayerData.saveAndWait(profile, 15) then -- waits for OnAfterSave, 15 s at most
		return Enum.ReceiptDecision.NotProcessedYet
	end
	return Enum.ReceiptDecision.Processed
end)
```

- The receipt id is saved in the same write as the grant, so a crash loses both or neither.
- Only the server that holds the player's session lock can grant, so two servers cannot both grant one receipt.
- The enum names follow the December 2026 reference. Check them in week 1.

### 16.3 PolicyService and private servers

On join, call `PolicyService:GetPolicyInfoForPlayerAsync` and keep `ArePaidRandomItemsRestricted` and `IsPaidItemTradingAllowed`. The launch has no paid random items and no trading, but any later feature must check these first and show odds adding up to 100%. Rewarded ads must never give random items. Free private servers are a Creator Hub setting (price 0) and run the same rules. Menus show prices from `GetProductInfoAsync` (which replaces the deprecated `GetProductInfo`), because regional pricing can change them.

## 17. Build order

| Phase (main plan) | Technical work | Exit test |
|---|---|---|
| 0. Pre-production, 2 weeks | Week 1: repo, Rojo and CI; terrain material test; raycast chassis on asphalt, snow and ice; IAS contexts with Scriptable touch bindings; fit and bolt one part by touch; cold start with sound; save of a fake 55-part farm. Week 2: the authority test, the memory crash point and the season test (file 06, section 13) | The main plan's "done when" list, including a 55-part car that reloads with every record equal |
| 1. Vertical slice, 6 weeks | Net, Scheduler, PlayerData with migrations, LiveConfig, Analytics, DevTools; plots and farm loading; clock, season value (always winter for now) and weather; the van; carrying; 12 parts, Work mode, know-how; the village shop and one job; warmth and hunger; one Animation Graph; crews and permissions; the first-hour funnel | 10 to 20 outside testers, no lost saves, 30 fps on the low phone |
| 2. Alpha, 8 weeks plus summer | All 55 parts, damage, fluids, Road Check; all launch jobs, scrapyard and orders; blizzards, road snow and ice; traffic and police; KO and revive; Lost and Found; Tuisku, kick-sled and towing; engine sound; summer (file 06, section 14); a security pass on every remote | A full Kettu build saved and reloaded on the low phone. Every remote has a test |
| 3. Beta and soft launch, 4 to 6 weeks plus summer | Races, AI drivers, lap checks, leaderboards; the gravel track; Ice Road and Northpoint streaming; car dirt and washing; passes, products and receipts; full analytics and live config; deletion templates; rollback drill | Rollback drill done. Receipts tested with real purchases in the test universe |
| 4. Launch | Shutdown save test, migration fixtures, kill switch drill, monitoring | Released with [EARLY ACCESS] |
| 5. Updates every 2 to 3 weeks | Each update ships a schema bump with a migration and a fixture. Hardcore slot ([HARDCORE], week 2), snowmobile, more Northpoint | No update ships with failing fixture tests |

Every phase ends with a pass on the low phone.

## 18. Risks and open technical questions

| Risk or question | Impact | Plan |
|---|---|---|
| Server Authority not ready for complex cars on cheap phones | We stay on option B with our own checks | Week-2 test. Shared Sim code keeps a later switch open |
| Scriptable bindings on phones and under Server Authority | Touch driving is the core control | They work in Studio's phone simulator (section 10.2). A real phone and the week-2 test are still to come |
| What `RaycastResult.Material` returns on custom terrain slots | Wrong grip on custom-painted roads | Answered by `chassis-test`: the slot's base material. On a road the segment gives the grip anyway. Off the road the slot's number tells two slots with the same base apart (section 5.8) |
| The Character Controller Library is a beta | Not usable at launch | WalkSpeed set in one function |
| VectorForce floating bug under Server Authority | Our chassis uses VectorForce | Test in the A copy. `ApplyImpulseAtPosition` as plan B, though a parked car shakes with it (section 5.2) |
| Streaming pauses at race speed on 4G | Pauses during races | Test at 170 km/h. Larger minimum radius, stream ahead of fast cars |
| The turn of the year on a cheap phone | A long hang or a memory crash when the whole map changes | The season test, on the PC in week 2 and on a real phone before summer is built, and two ways out (file 06, sections 13.2 and 13.5) |
| Unknown memory limit of 2 to 3 GB phones | Crashes on the most common devices | Find the crash point. Budget at 70% |
| Towing between players under option B | The towed car's driver loses control | Accepted by design |
| Built-in leaderboard sort order, week-long funnel sessions | Wrong lap order, missing build funnel data | Test both. In-game boards and custom events as backup |
| Parties landing on one server | Friends land apart | Party Simulator and a live test |
| ProfileStore is a community module | A bug there hits saves | Pin the version, keep fixtures and the rollback tool |
| Improved Physics Replication becoming the default (planned for 11 January, year not stated) | Car replication may change | Retest cars when it changes |

## 19. Proposed changes to the main plan

All five were accepted on 20 December 2026, and the main plan now follows them.

1. Grip comes from our own tables, not from Roblox terrain friction. The main plan says terrain gives ice 0.02, snow 0.3 and asphalt 0.8, with tyres tuned on top. With a raycast chassis, wheels never touch the ground physically, so these values do not apply to cars, and 0.02 would make ice undrivable even on studded tyres. We keep the order (ice slipperiest, asphalt grippiest), and file 01 sets drivable numbers.
2. Only one leaderboard can use Roblox's Friends and Global display. The main plan names two (lap times and the longest trip), and the Hardcore update adds a third. Proposal: lap times use the built-in display, and the others are in-game boards at Greta's hut. Reason: the platform shows one active leaderboard at a time.
3. "The next in-game morning" needs a rule that works across servers. Each server has its own clock, and a player may leave before morning and join a server where the time is different. Proposal: ordered parts, and sunk cars recovered by Bengt, arrive at the next 07:00 on the current server. If the player has left, they arrive when the farm next loads, once at least 10 real minutes have passed.
4. Save when the owner leaves, not after the 2 minutes. The main plan keeps the farm for 2 minutes, then saves and unloads it. Proposal: save and release the profile the moment the owner leaves, and keep the farm visible and read-only for those 2 minutes. Reason: the owner may join another server at once, and that server needs the save unlocked.
5. Ended Hardcore farms are kept hidden for 30 days. To the player the farm is gone for good, as the main plan says, but support can restore it if a bug caused the KO. Reason: the main plan's promise that nobody loses work to a bug.
