# authority-test: numbers (Coder A, 22 December 2026, 19:45)

My PC, Studio, one player, 15 or 16 cars (mine, 10 robot cars, 4 parked, one on a rope). A = the server owns the cars
(Workspace.AuthorityMode Server), B = the driver's device owns the car. Networks are the presets of Studio's simulator.

| Measure | A (server) | B (device) |
|---|---|---|
| Key to wheel turn, Wi-Fi 72 ms | 35 ms in the middle, 37 worst | 19 ms, 49 worst |
| Key to wheel turn, 4G 120 ms | 85 ms, 104 worst (118 while the PC drew two other Studio windows, 35 with one car) | 19 ms, 19 worst |
| Key to wheel turn, 3G 370 ms | 335 ms, 336 worst | 19 ms, 19 worst |
| Key to the car turning, Wi-Fi / 4G / 3G | 99 / 171 / 477 ms | 93 / 86 / 85 ms |
| Worst jump of my car, normal frames | 0.70 / 0.21 / 0.68 studs | 0.18 / 0.00 / 0.00 |
| Worst jump of other cars | 3.14 (once in 3,200 frames) / 0.58 / 0.38 | 0.28 / 0.00 / 0.00 |
| Disagreements a second | 3.7 / 1.9 / 2.7 | none |
| Server heartbeat, 16 cars | 60.0, 59 in the slowest second | 60.2, 60 |
| Our scripts a frame, 15 cars | about 2 ms for both sides together, 13 frames only | server 0.80 ms, device 0.19 ms |
| Data to one player | about 49 KB a second | 28 to 30 KB a second |
| 10 crashes at 50 km/h into a parked car | 0 flings | 0 flings |
| 10 crashes at 100 km/h | not measured | 0 flings |
| How a crash looks here | other car jumps under 1 stud | in 3 of 20 the other car jumps 5 to 10 studs |
| Cheat, 200 studs at 1,000 studs/s | the server never sees it | the server let it go 8.5 studs, back here after 0.25 s |
| Towing 2 minutes at 28 km/h | 937 m, rope 18.0 to 18.1 studs, no fling | 934 m, rope 18.0 to 18.1, no fling |

- A's late wheel: Roblox holds back the input when a device can't compute the whole delay ahead (skill
  rbx-server-authority, "Resim Steps and input latency"). It grows with ping and with a weak device.
- Whoever unanchors a car must call SetNetworkOwner right after. Roblox gives an unanchored part to the nearest player, and
  the server then works the suspension of a car that a device moves: that threw cars 6 to 13 m up in my first test.
- A needs a patch of the module loader (texts over 50 characters don't fit an attribute under Server Authority), and
  PartServerService's SetNetworkOwner calls throw an error there.
- With Server Authority a press that begins and ends in one frame never reaches the server. Hold it for 0.15 s.
- Open: phone frame rate and memory, three blind testers, crashes between two players' cars.

## After the review (Coder A, 22 December 2026, 23:55)

- **The server can't just move a driven car any more.** `CarGuard` takes `PivotTo` on the server for a cheat, while a
  player drives the car and for 0.6 seconds after they got out. A test script waits that long before it moves the car.
- News from a device can still move a car after `SetNetworkOwner(nil)`. In 17 of 40 tries the car went 400 studs away
  while its seat was already empty. So a check has to go on for a moment after the owner is gone.
- When a device sends nothing, the server's copy of the car stands still to the last digit and keeps its speed. With the
  first news its speed reads 0 for up to 0.3 seconds, and its place goes on.
- Studio's network simulator stops at 50% lost packets and at 500 ms of delay. A connection that is really gone can be
  played by anchoring the car on the device for some seconds and then moving it on.
- Honest crashes at 100 km/h stay under 12 rad/s. A landing from 42 m gave up to 28.7 rad/s for 0.1 seconds, and 1 of 18
  such cars was put back, because it spun for 0.3 seconds.
- Final numbers of the cheat in way B (200 studs at 1,000 studs/s, Wi-Fi, 10 tries): back 0.28 s after its first move at
  the latest, at most 68 studs further than before. Moving 400 studs and getting out at once, 40 tries: the car came
  back, or stood at most 87 studs away. 12 more crashes at 100 km/h: none flung, none put back.
- The scripts for this are in `authority-test-studio-scripts`: `cheat-ten-times.luau` and `falls.luau`.
- Way A: `InputBinding:Fire` brings any number to the server, also endless ones and ones that aren't numbers.
- Follow-up for the parts: `PartClientService/init.luau:71` picks nothing up while `humanoid.SeatPart` is set. With the
  Roblox fault that `seat-exit` works around, that can stay set after a player got out. Asking `humanoid.Sit` too fixes it.
- `authority-test` and `seat-exit` join without a clash. `season-test` and `authority-test` clash in three files:
  `VehicleClientService`, `VehicleServerService` and `VehicleSharedService`.
