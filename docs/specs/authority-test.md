# authority-test: who owns the cars

File 04, section 4.4, asks who should work out a driven car: the server (Roblox's Server Authority,
way A) or the device of the player who drives it (way B). This branch builds the same car both ways,
picked by one switch, and measures every row of the pass table that one PC can answer.

**Way A is out of the game since `van-body`.** Way B is what this page advises and what Phase 1
builds on. The developer has not said yes to it in words yet (question 6 of the Phase 1 plan), so way A
went out in one commit of its own, "Take Server Authority out of the cars", and `git revert` brings it
back, with one file (`VehicleServerService`) to join by hand. What this page says about trying way A is true for the game before that commit.

## The answer

**Keep way B: the driver's device owns the car.** The rule in the plan is "Choose B if it passes
every line. Choose A only if B fails a line that A passes." Of the lines that a PC with one player
can test, B passes all but one: no jump over 1 stud. Its cars pass that too while they drive, but in
3 of 20 crashes the parked car jumped on the driver's screen. A fails the same line, and more often.
So B stays. Its wheel turns 19 ms after the key on every network, it needs half the data, and it
works with the rest of the game as it is.

Way A passes most lines too, and a cheat can't move a car in it. But on a slow network its wheel
turns up to a third of a second late, other cars jump on the screen now and then, and two parts of
the game don't start in it.

Four things can still change the answer, because they need more than one PC: a cheap phone, crashes
between two players' cars, the cars of other players, and three testers who don't know which way
they drive. See "Still open".

## Try both ways

1. In the Explorer, click **Workspace**. In the Properties window, type `authority` in the filter.
2. Pick `Automatic` for way B or `Server` for way A. This works only while the game is stopped.
3. Press **Play** and walk east to the driving test. The blue sign beside the orange car says which
   way is on.
4. The two orange posts beside the car bring out 14 other cars and a car on a rope. Press the same
   post again and they go away.

Way A also needs a patch of the module loader, see "What way A costs". Git leaves the packages out, so
a new folder doesn't have the patch. Put it in once in each new folder, and again each time
`tools/get-packages.sh` has run, from the repo root and before the sync server starts:

```
git apply --directory="roblox_packages/.pesde/crusherfire_module-loader@4.0.1/module-loader" docs/specs/authority-test-loader.patch
```

## The pass table

Measured on the developer's PC in Studio on 22 December 2026, with one player and up to 16 cars: the
player's car, ten cars that drive by themselves, four parked cars and one on a rope. The networks
are Studio's own presets. Their pings were 72 ms (Wi-Fi), 120 ms (4G) and 370 ms (3G). Where nothing
else is said, the number is for Wi-Fi.

| Measure | Pass line | A: the server | B: the device |
|---|---|---|---|
| Phone frame rate | Median 30 fps, 1% low 20 | Open: no cheap phone | Open: no cheap phone |
| Phone memory | Under budget, under 5% growth | Open | Open |
| Key to wheel turn | Under 100 ms | 35 ms, worst 37. On 4G 85, worst 104. On 3G 335. My car alone: 35 on Wi-Fi and 4G. **Fails on 3G, and just about passes on 4G** | 19 ms, worst 49. On 4G and 3G 19. **Passes** |
| Three blind testers | All say instant | Open | Open |
| Snapping while driving | No jump over 1 stud | My car 0.7 studs at most. Other cars up to 3.5, in 14 of 10,940 frames. **Fails, but rarely** | 0.3 studs at most, for all cars. **Passes** |
| Server load | Heartbeat 59 or more (A), scripts under 10 ms (B) | 59 in the slowest second. **Passes** | 0.8 ms a frame, worst 2.4. **Passes** |
| Car crashes | 10 on purpose, no fling | 0 of 20 flung. **Passes** | 0 of 32 flung. **Passes** with a parked car, open between two players |
| Cheat: 200 studs at 1,000 studs/s | Back within 0.5 s | The server never sees it. **Passes** | 10 tries: back 0.28 s after its first move at the latest, and at most 68 studs further than before. **Passes** |
| Towing, 2 minutes | No break, no fling | 937 m at 28 km/h, rope 18.0 to 18.1 studs. **Passes** | 934 m at 28 km/h, rope 18.0 to 18.1 studs. **Passes** |

Other numbers that say what each way costs, with 15 cars:

| | A: the server | B: the device |
|---|---|---|
| Our scripts a frame, on the server | 1.0 ms, worst 2.3 | 0.8 ms, worst 2.4 |
| Our scripts a frame, on the device | 0.4 ms, worst 3.4 | 0.2 ms, worst 0.4 |
| The longest correction in one frame | 8.8 ms | none |
| Roblox's physics a frame, both sides together | 4.8 ms | 1.6 ms |
| Data to one player | 58 KB a second | 28 KB a second |
| Data from one player | 17 KB a second | 6 KB a second |

- A jump is how far a car is, in one picture, from where its speed should have brought it since the
  picture before. Pictures that took over 25 ms are left out, because they hide the car's own way.
- The crashes were 10 at 50 km/h and 10 at 100 km/h into a parked car, from ten sides, and in B 12
  more at 100 km/h with the final `CarGuard`. It put none of the cars back. A fling is a car that
  goes 6 studs up, 1.3 times as fast as the crash, or spins over 12 rad/s.
- How a crash looks differs. In B the parked car jumped 5 to 10 studs on the driver's screen in 3 of
  the first 20, because the server moves it and the news comes late. In A the driver's own car
  jumped 2 to 9 studs in 9 of 20. A part of that is the test: in A the server gives the push that
  starts a crash, and the device can't see it coming.

## Why A's wheel gets slow

In way A the device works out the car ahead of the server, for as long as the news takes to come
back. When it can't compute that far ahead, Roblox holds back what the player presses instead.

On 4G the wheel took 35 ms with my car alone, 85 ms with 14 other cars, and 118 ms with those cars
while the PC also drew two other Studio windows. So the delay grows with what the device has to
compute, and a cheap phone has the least room for it.

## What way A costs

- **The module loader doesn't start.** With Server Authority an attribute holds at most 50
  characters, and the loader keeps longer paths in attributes.
  `docs/specs/authority-test-loader.patch` keeps them in StringValues. Without it no system loads.
- **Nobody can own a part.** `SetNetworkOwner` throws an error, so carrying parts
  (`PartServerService`) doesn't start and needs another way.
- **All physics follows Roblox's rules for it.** Code that moves something runs in
  `RunService:BindToSimulation`, on both sides, and remembers nothing in a table. The car keeps its
  engine, gear and wheels in attributes for that.
- **A short press gets lost.** The server looks at the keys once a step, so it never sees a press
  that ends in the frame it began. Getting out of the car holds its press for 0.15 seconds.
- **What a device sends still has to be checked.** Half a press of the gear key put the car into gear
  2.5, and that stopped every car on the server. Now the server counts whole presses only. The car
  also drives on after endless numbers and after ones that aren't numbers.
- **Forces are pushes.** Roblox compares each property digit by digit, and the forces of two
  computers differ by a hair. With a `VectorForce` the device had to work out its last steps again
  20 times a second. With pushes it is 3 times.

## What way B costs

- **The server has to check the driver's device.** `CarGuard` does it ten times a second with the
  limits of file 04, section 5.6: 1.3 times the top speed, never below 60 km/h, and 12 rad/s for 0.3
  seconds. Over 30 rad/s it doesn't wait. A car that breaks them goes back to its last good place,
  with the other cars on its tow rope, and the server keeps them for half a second.
- **The check goes on when the driver is gone.** News from their device can still move the car after
  the server took it over, so a cheat could move the car and get out in the same moment. That is why
  the server watches the car for half a second more.
- **It must leave honest drivers alone.** Falling doesn't count, because a fall is faster than any
  car after a second. After a bad moment of the network a car may catch up half a second's worth of
  its way, and up to 3 seconds more if its connection was gone that long. A cheat gets as much. With
  the Kettu that is a jump of 84 studs, or more after a wait. It never gets further than the car
  could have driven at 1.3 times its top speed.
- **A very hard landing can still set it off.** 1 of 18 cars that fell up to 42 m was put back,
  because it spun over 12 rad/s after it hit the ground.
- **The server can't just move a driven car.** The check takes `PivotTo` on the server for a cheat
  too. The first system that has to do it, for a tow truck or a starting grid, needs a function in
  `VehicleServerService` that tells the check.
- **Nobody loses the car for cheating yet.** File 04, section 12.2, takes the ownership away after 3
  strikes. That isn't built. It belongs to the security pass over the whole game.
- **Rpm and gear are in a table on the driver's device.** File 04, section 4.3, wants them in
  attributes, so that a later switch to A stays cheap. `CarState` keeps them there in way A. In way B
  that would send 400 attributes a second for each car to every player, and nobody reads them.
- **Each car needs an owner at all times.** Roblox gives a part that is no longer anchored to the
  nearest player. If the server works that car's suspension, it goes 10 m up. That happened in my
  first crash tests, by a mistake in the test. Whoever unanchors a car sets its owner right after.
- **A crash has two computers in it.** See the jumps above. If the test with two players shows that
  this looks bad, the driver's device can also move the empty cars close to it. For two drivers no
  such way out exists.

## What was built

- One chassis for both ways. `ChassisRunner` casts the rays and works out the car, and the switch
  only decides who calls it and how the force gets to the car.
- `ServerAuthority/DriverInput` brings the driver's pedals and assists to the server as Roblox's
  input actions, and `ServerAuthority/PredictedDriving` steps every car on both sides.
- `CarGuard` for way B, and `TowRope` with an 18 stud rope for both. The car on the rope steers
  along it and brakes when it hangs. Both cars on a rope belong to the one who pulls, and
  `ServerCar` says who that is.
- `getUnmannedDriver` says what a car does that nobody drives: it follows its rope, goes round a
  loop, or stands on its brakes. It needs no data from anywhere, so both sides come to the same.
- The two posts and the sign belong to the test and go away with it.

Tried and taken out again: a limit on how fast a car can rise and spin, and a tall box round each
car that only other cars can touch. No car was thrown without them either, and with the box the
parked car still jumped in 2 of 20 crashes instead of 3.

## Still open

- **A cheap phone**: frame rate, memory, and in way A how late the wheel turns there.
- **Two players**: crashes between two driven cars, and how another player's car moves. In way A a
  device can only guess what the other driver does next.
- **Three testers** who drive both ways without knowing which one is on.
- **The full test** of section 4.4 with eight drivers.
