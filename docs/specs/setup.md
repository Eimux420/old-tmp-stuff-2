# Setup

Phase 0, order 1 (`docs/game-design/05_ai_team_workflow.md`, section 8). Branch `setup`. This pull
request makes the files every later chat starts from, before the coders of order 2 split up: the
rest of the Cold Start part of `CLAUDE.md`, `GLOSSARY.md`, `docs/game-design/Start here.md`,
`docs/game-design/Questions to decide.md`, and the shared code from file 04, section 3. Nothing in
it changes how the game plays. The wash bay demo stays as it is.

## What you decided

You answered on 21 December 2026. Every later chat treats these answers as settled, and
`Questions to decide.md` holds them.

| Question | Answer |
|---|---|
| Name | Keep Cold Start. No Roblox experience uses it; a small indie game on PC, Switch and Android does |
| Season | Winter and summer, from the start. The year turns on every server |
| Summer plan | A summer design chat writes it now, beside Phase 0, and you check it before Phase 1. It also asks you the season details |
| Hours a week | More than 10, so up to 3 coder chats at once |
| Hardcore mode | Two weeks after launch, as planned |
| Server size | 8 players per server, as planned |
| Camera | First person by default, third person one tap away. In cars, the driver's-seat view by default. Work mode keeps its close camera |
| The other big decisions | Kept as the main plan has them |
| Wash bay demo | Keep it for now. It is not part of Cold Start; the summer design chat looks at whether its dirt and spray fit summer |
| Data check line | Yes, in Studio only |
| Season test | Yes, in Phase 0 week 2: a test map changes season with 8 players on the cheap phone. The summer design chat writes its pass lines |
| Data in this pull request | The winter parts, prices and jobs from files 01 to 03 go in now. Summer ones come later in a small pull request. Numbers that only one Phase 0 test uses (grip, the engine model, the cold start, tool speeds, vehicle sizes) stay in that test's own folder |

## New words

They are in `GLOSSARY.md`, which starts from the names table in section 18 of the main plan.
These are the ones the shared code uses most.

- **Part type**: one kind of part in the catalog, with an id that never changes, such as
  `carb_single`. One type can fit several slots: `wheel_steel` fits all four wheels.
- **Slot**: the place on the Kettu where one part fits, such as `carb` or `wheel_fl`. The Kettu has
  55 slots for its own parts, and upgrades add 9 more.
- **Install level**: the order in which a car is rebuilt when its farm loads, level 1 first (file
  01 calls it "Order").
- **Fit first**: the slots that must be filled before a part fits in a slot.
- **Extra value**: a number in a part beyond its condition and bolts, such as `oil` or `bar`.

## What this pull request adds

### Documents

- `CLAUDE.md`: the rest of the Cold Start part. It points at the glossary, the decisions file and
  the shared code, and lists the rules every chat keeps.
- `GLOSSARY.md`: the words of the game, written with `mattpocock-skills:domain-modeling`.
- `docs/game-design/Start here.md`: the plan files, in the order to read them.
- `docs/game-design/Questions to decide.md`: your answers, and the decisions made before them.
- The main plan (00) changes where you decided differently: the season and camera rows of section
  1, the camera text of section 9, summer in the launch list of section 15, the name, and section
  17, which now points at `Questions to decide.md`. A note at its top says that file wins.
- File 05 gets the season test in Phase 0 week 2.

### Shared code

Everything lives in `places/main/src/ServerScriptService/Modules`, laid out the way the template
does it (file 04 says the template wins over its own tree).

```text
Shared/                         every module here is data or a type; clients may read it
  Types.luau                    PartRecord and VehicleRecord (file 04, section 6)
  Remotes.luau                  the list of remotes, their arguments and limits
  Data/
    Parts.luau                  part types and slots (file 01, sections 3, 4.2, 11.1, 14.1)
    PartValues.luau             extra values and their ranges (file 01, section 14.2)
    Prices.luau                 what things cost (files 01, 02 and 03)
    Jobs.luau                   what jobs pay, and their limits (file 03, sections 6 and 8.5)
Systems/Core/
  NetSystem/SystemPackage/
    NetRouter.luau              pure: rate limits, argument checks, handlers, the kick rule
    NetServerService.luau       makes the remotes, runs every message through the router
    NetClientService.luau       sends and listens, and checks its own arguments
  SchedulerSystem/SystemPackage/
    Scheduler.luau              pure: jobs at their own rates
    SchedulerSharedService.luau one Heartbeat on each side
  DevToolsSystem/
    SystemPackage/DataCheck.luau    pure: checks the data and writes one line about it
    Implementation/_DataCheck.luau  prints that line in Studio only
```

`Shared` is a new folder beside `Config` and `Utilities`, with the same settings: the Module
Loader moves it to ReplicatedStorage and never runs it, because it is data, not a system.
Later pure modules shared by both sides (file 04's `Sim`) go in `Shared/Sim`.

## The network module (Net)

File 04, sections 3.5 and 12.1.

- **One list.** `Shared/Remotes.luau` lists all 30 remotes: 26 from a client to the server and 4
  from the server to clients (`Snapshot`, `Delta`, `Notify`, and `Fx`, which is unreliable).
  `CarReport` is unreliable too. Each client remote lists its arguments and its limit in calls
  per second.
- **Made in one place.** In its Init, `NetServerService` makes a folder `Remotes` in
  ReplicatedStorage with one RemoteEvent or UnreliableRemoteEvent per name. Nothing else makes
  remotes. There are no RemoteFunctions, so the server never waits for a client.
- **Order of checks** for every message from a client, before any system sees it:
  1. **Rate limit.** Each player has a token bucket for each remote. It holds twice the limit (at
     least 1) and refills at the limit. A call with no token left is dropped and counted.
  2. **Kick rule.** Calls are counted in windows of 10 seconds, dropped ones included. A player
     who reaches 500 times the limit in one window (at least 50 calls) is kicked with a calm
     message: "Your game sent too many messages, so it was disconnected. Please rejoin." That is
     "50 times the limit for 10 seconds" from file 04. Nobody is banned.
  3. **Argument check.** Exactly the listed arguments, in order, each of its listed kind:
     - string: at most its listed length
     - number: finite (no NaN, no infinity), and where listed a whole number, at least a minimum
       and at most a maximum
     - boolean
     - Vector3: all three parts finite
     - an argument may be optional (nil), and one may allow several kinds (Settings' value)
     - never a table, an Instance or anything else
  4. **The handler**, the one function the owning system registered for that remote. A message
     for a remote with no handler yet is dropped.
- **Fail silently.** A dropped message gets no answer and no error, as file 04 asks.
- **Handlers** are registered with `NetServerService:On(name, handler)` and may be registered in
  any system's Init or Start. Registering two handlers for one remote, or a name that is not in
  the list, is a coder's mistake and errors at once.
- **Sending** to clients: `:Send(name, player, ...)` and `:SendAll(name, ...)`, only for the four
  server remotes.
- **On the client**, `NetClientService:Fire(name, ...)` checks the arguments against the same list
  and errors on a mismatch, so a coder's mistake shows in Studio before the server drops it
  silently. `:Listen(name, handler)` listens to a server remote. The client waits for the
  `Remotes` folder in the background, up to 30 seconds, so it never holds up the Module Loader.
- When a player leaves, their buckets and counts are forgotten.
- Net checks only kind and size. Each system still checks range, permission and whether the
  action is possible (file 04, section 12.1, rule 2), because only it knows the slot list, the
  shop or the distance.

### The 26 client remotes

Ids are part, item and vehicle uids (strings of at most 12 characters, file 04's example), slot ids
(at most 24) and other ids (at most 32). Limits are from file 04, section 3.5.

| Remote | Arguments | Limit |
|---|---|---|
| Interact | targetId | 5 per s |
| PickUp | itemUid | 4 per s |
| Drop | throw (boolean) | 4 per s |
| Store, Take | itemUid, containerId | 4 per s |
| FitPart | partUid, slotId | 2 per s |
| RemovePart | vehicleUid, slotId | 2 per s |
| Bolt | vehicleUid, slotId, bolt (whole number 1 to 16), mode | 10 per s |
| CarControl | vehicleUid, control, value (number) | 20 per s |
| CarReport (unreliable) | vehicleUid, rpm, throttle, gear (whole number -1 to 8) | 15 per s |
| Unstuck | vehicleUid | 1 per 60 s |
| Tow | vehicleUid | 1 per 10 s |
| Buy, Order | shop, item, qty (whole number 1 to 10) | 3 per s |
| Sell | buyer, item, qty (whole number 1 to 10) | 3 per s |
| Use | itemUid | 3 per s |
| Job | jobId, action | 5 per s |
| Revive | targetUserId (whole number, at least 1), holding (boolean) | 5 per s |
| Crew | action, targetUserId (optional), flag (optional boolean) | 2 per s |
| Ping | kind, position (Vector3) | 2 per s |
| QuickChat | lineId, position (Vector3) | 2 per s |
| SetText | field, text (at most 32 characters) | 1 per 10 s |
| Settings | key, value (boolean, number or a short string) | 5 per s |
| RoadCheck, Race | vehicleUid, action | 1 per 2 s |
| Dev | command, args (optional, at most 200 characters) | 5 per s |

Actions, modes, controls, kinds, fields and keys are short strings (at most 16 characters, keys
24). Their allowed values belong to the system that owns the remote.

## The scheduler

File 04, section 3.4.

- One Heartbeat connection on the server and one on each client runs every loop.
- A system adds a loop with `SchedulerSharedService:Every(name, hz, step)`. The scheduler calls
  `step(dt)` about `hz` times a second, where `dt` is the time since that loop last ran.
- Loops run in the order they were added. Each one is named in the MicroProfiler.
- A loop that errors does not stop the others. Its error shows in Output at most once every 10
  seconds per loop, with how many times it failed since the last warning.
- A name used twice, or a rate of 0 or less, is a coder's mistake and errors at once.

## The data

Values are copied from the design files. Where a file gives a total, a spec checks the data
against it, so a copying mistake fails CI.

### Parts (`Shared/Data/Parts.luau`)

- **Part types**: the 49 types of the Kettu's 55 parts and the 21 upgrades of file 01, section
  14.1. Each has its name, the slots it fits, its bolts (count and size), its mass, Oskari's new
  price, whether Oskari orders it, who sells it, its rebuild kit, its crash fragility and
  break-off speeds, and whether it plugs into the wiring loom.
  Head gaskets, spark plugs and brake lines are "new only": Bengt never sells them used.
  Upgrades also have their race class and whether they pass the Road Check.
- **Slots**: the Kettu's 55 slots and the 9 new slots upgrades bring (front anti-roll bar, light
  bar, the two harnesses, fire extinguisher, block heater, grille cover, skid plate, rally gauges).
  Each has its number from file 01's table, its group, its install level, its crash zones, its
  fit-first slots (section 4.2), whether its part goes on the engine (and may be fitted on the
  engine stand), whether it fits only on the stand (pistons, oil pump), whether it needs the engine
  in the car (gearbox, radiator, exhaust pipe), the part type the factory fitted, and the state of
  that part when the barn opens: good, broken or missing, and where it lies.
- **Free finds**: factory fixed finds, factory bins, Northpoint fixed finds and Northpoint crates,
  from the "Also found" column.

Kept out, because one Phase 0 test or a later system owns them: what a missing or loose part does,
the engine model numbers (section 14.3), the vehicle definitions (section 14.4) and the van's and
Tuisku's own part types, which come with the van.

### Extra values (`Shared/Data/PartValues.luau`)

Every key of file 01, section 14.2, with the part types it belongs to, its unit, its range or
allowed values, its step where file 01 gives one, and its value when new. `crk` belongs to every
part type, and `pl` to every type that plugs into the loom. `chain` belongs to `wheel_steel` but
only means something on the rear wheels. The values each vehicle keeps (`te`, `cab`, `odo`, `stk`,
`frost`, `sunk`) are listed too, with whether they are saved.

`PartValues.isValid(typeId, key, value)` says whether a value may stand in a saved part: a finite
number, inside its range, one of its allowed values where there is a list, and a whole number for
switches and counts. File 04 checks every extra value on load, and the save test will use this.

### Prices (`Shared/Data/Prices.luau`)

- Things you buy, each with an id, a name, a price and who sells it: tools and workshop items,
  fluids, consumables, rebuild kits, food, drink, clothing, heating and safety supplies, fishing
  gear, farm upgrades, racing gear, and car extras such as the limited-slip differential.
  Car parts are not repeated here; their price is in `Parts.luau`.
- Oskari's services, petrol and diesel per litre, fees (bus, tows, lake recovery, the Health Centre
  bill, holding a part at Bengt's), the slate, police fines, race entries and prizes, and the 300 D
  every player starts with.
- Bengt's used prices: `Prices.usedPrice(newPrice, condition)` gives new × (0.35 + 0.35 ×
  condition), rounded to the nearest 5 D, with condition from 0 to 100. His buying factors
  (20% of new × condition, at least 5 D) are stored as numbers only, because the design does not
  say how they round yet.

### Jobs (`Shared/Data/Jobs.luau`)

- The 9 jobs (the starter job, firewood, snow clearing, morning mail, towing and rescue, ice
  fishing, scrap, Mrs Aho's errands and neighbours' cars) with the giver, when they unlock, the pay
  range and real time of file 03's job table, and the limit per work day.
- Each job's pay table: firewood orders and tips, snow routes and pay shares, mail pay by finish
  time, tow calls, fish prices, scrap rates and errands.
- The rules for all jobs: crew pay, minimum job times, idle limits, the daily favour, half pay
  after 6,000 D in a real day, and an abandoned job going back to the board.
- `Jobs.crewPay(pay, crewSize)` gives the total and each player's share: each extra helper adds
  50%, split equally.

## The data check line

When the server starts in Studio, Output shows one line, for example:

```text
[Cold Start] Data OK: 55 Kettu parts, 200 bolts, 21 upgrades, 30 remotes, 100 prices, 9 jobs
```

If a check fails, Output shows a warning that starts with `[Cold Start] Data problem:` and names
the first problem. The line never shows on live servers.

## What the specs check

Specs run with Jest in Studio and in CI.

- **NetRouter**: each kind of argument, too few and too many arguments, NaN and infinity, long
  strings, tables, optional and mixed kinds; the bucket refilling over time; the kick at 500 times
  the limit in 10 seconds and not before; separate players and remotes; a forgotten player starting
  fresh; one handler per remote; unknown names; a message with no handler.
- **Remotes**: 26 client and 4 server remotes, unique names, a positive limit on every client
  remote, exactly `CarReport` and `Fx` unreliable, and file 04's limits.
- **Scheduler**: rates, `dt`, the order of loops, an erroring loop not stopping the others, the
  warning once every 10 seconds, bad names and rates.
- **Parts**, against file 01, section 3:
  - 55 slots numbered 1 to 55, 49 part types for them, and the 21 upgrades
  - per group: the number of parts, bolts, good, broken and missing parts, and the "New D" and
    "Cheap path D" columns; in all 200 bolts, 18 good, 12 broken, 25 missing
  - 6,490 D to buy everything new, and 3,525 D on the cheap path, worked out by the rules under the
    totals table
  - 528.8 kg for the 55 parts (file 01 rounds it to 529)
  - 27 bolts on the good parts fitted when the barn opens
  - the 9 loom plugs
  - every fit-first slot, part type and slot id exists, and nothing needs itself
- **Prices**: Bengt's used price at 40% and at 85% condition gives the "Used D" range of every part
  that has one in file 01's table, and tyres too; unique ids, no id shared with a part type, every
  price above zero, every seller known; farm upgrades add up to about 6,300 D.
- **PartValues**: every value's default passes its own check, and examples outside each kind of
  range fail.
- **Jobs**: crew pay of 200, 150, 133 and 125 D each for a 200 D job; the job table's pay ranges
  match the detailed tables.
- **DataCheck**: the line it writes, and that it reports a problem it is given.

## Trying it in Studio

1. In the dev place, play (F5). Output shows the `[Cold Start] Data OK` line and no red errors.
2. In the Explorer, ReplicatedStorage has a `Remotes` folder with 30 remotes inside.
3. The wash bay still works: walk into the bay, spray the car, and the dirt comes off.

## Questions found in the design files

These are small mismatches in the design files, left for the chat that owns each area. The data
follows the choice in brackets.

1. File 01, section 3 lists 9 loom plugs (starter, coil, alternator, dashboard, headlights, rear
   lights, wipers, heater fan, radio), but section 14.2 gives the `pl` value to only 6 part types.
   (The data follows section 3: all 9 plug in.)
2. File 01, section 14.2 gives the mixture `mix` steps of 0.2 from 11.0, which never reach the
   factory 14.5 or the Road Check's 15.5, while 13.8 and 13.0 are on the grid. (The data keeps the
   step as written, and `isValid` checks only the range.)
3. File 04 says a vehicle saves "te and the time it was set", but no file names the key for that
   time. (Left out; the save test names it.)
4. Upgrades that bring a new slot don't say what must be fitted first. (Taken from the "Fits"
   column where it names a place: the harnesses need their seat, the rally gauges the dashboard,
   the grille cover the front bumper and grille, and the block heater the block, as section 7.5
   says. The others need nothing.)
5. Upgrades that bring a new slot have no group. (Best guesses: the anti-roll bar in suspension and
   steering, the light bar in electrics, the harnesses, fire extinguisher and rally gauges in
   interior, the block heater in engine, and the grille cover and skid plate in body.)
6. Some sellers are not named: the spare wrench and the rebuild kits (Oskari), and the racing parts
   not marked for Oskari or Mirja (Greta, by section 11.1's rule).
7. Prices such as 2.5 D a litre of petrol and 1.2 D a kilogram of steel are not whole dalers, and
   no file says whether cash is rounded. (The data keeps the numbers as written.)

## Not in this pull request

- Summer: the summer design chat plans it, and its numbers come in a small pull request later.
- The wash bay demo is kept, unchanged.
- No system uses the shared code yet. The order 2 tests are the first.
