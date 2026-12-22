# Van body

Phase 1, order 1 (`docs/game-design/07_phase_1.md`). Branch `van-body`, on `season-test` with
`authority-test` and `seat-exit` joined in. The Valko van drives beside the test Kettu, on the same
driving code.

## The question

**Does the van feel bigger and lazier than the Kettu, and is it still easy to drive?** As far as I can
measure, yes. On asphalt it pulls away slower, needs a little longer to stop and leans more in a bend. In
the same swerve on snow its nose turns away less than the Kettu's, and it never tipped over. How it feels is the
developer's to say.

| Played with keys, winter tyres, the grip helper on | Kettu | Valko |
|---|---|---|
| Asphalt, speed after 7 s | 61 km/h | 56 km/h |
| Asphalt, from 50 km/h to a stop | 12.8 m | 13.2 m |
| Snow, speed after 9 s | 53 km/h | 54 km/h |
| Snow, from 50 km/h to a stop | 21.5 m | 21.5 m |
| Snow, a hard left and right at 45 km/h with full gas: how far the nose turned away | 61° | 50° |
| Asphalt, the most it leaned in a swerve at 52 to 55 km/h | 4.4° | 7.8° |

On snow the tyres decide and not the engine, so there both cars go and stop alike. The two swerves on
asphalt weren't the same: the Kettu was faster and ended in the snow beside the road.

On ice the van reaches 21 km/h in 9 s and stops from there in 4 s. A calculation outside the game gives
its top speed as 117 km/h. The lanes are too short to reach it.

## What it is

- **Its numbers** are from file 01, sections 13 and 14.4: 1,250 kg, 68 hp, at most 120 km/h, three
  seats. They are in `VehicleCatalog.Valko`.
- **Its body** is plain grey blocks in the real size: 4.5 m long, 1.75 m wide and 1.95 m high. It has a
  cab with three seats and a cargo bay behind it, open to the cab. The back doors don't open yet.
- **The fourth seat** is a wooden box in the cargo bay, behind the front seats. Its button says "Sit on
  the box", and you reach it from behind or from the side.
- **Its engine** simply runs. The cold start comes with `van-cold-start`.
- **The view from behind** is further back and higher than the Kettu's, so you see the road over the
  roof. Each vehicle now has its own distance in `VehicleCatalog`.

## What the finished model needs

The model maker's van (`van-model`) takes the place of the model `Body` inside the van. Everything else
stays: the seats, the points and the hidden blocks. Its zero point is on the ground under its middle,
and its nose looks towards -z. The numbers are in studs of 0.28 m.

| Name | What it is | Where (x, y, z) |
|---|---|---|
| `DriverSeat` | Seat | -1.85, 2.30, -2.00 |
| `MiddleSeat` | Seat | 0.10, 2.30, -2.00 |
| `PassengerSeat` | Seat | 1.90, 2.30, -2.00 |
| `CargoSeat` | Seat on the box | 1.00, 3.05, 1.30 |
| `cargo_1` | Attachment on the bay's floor | -1.30, 2.10, 3.70 |
| `cargo_2` | the same | 1.30, 2.10, 3.70 |
| `cargo_3` | the same | -1.30, 2.10, 6.40 |
| `cargo_4` | the same | 1.30, 2.10, 6.40 |
| `headlight_l`, `headlight_r` | Attachments at the lamps | -2.30 and 2.30, 2.05, -8.10 |
| `wheel_fl`, `wheel_fr` | Motor6Ds | -2.59 and 2.59, 1.11, -4.64 |
| `wheel_rl`, `wheel_rr` | Motor6Ds | -2.59 and 2.59, 1.11, 4.64 |

Attachments and Motor6Ds hang on the `MassBlock`. Each cargo place has 2.3 by 2.3 studs of floor. The
numbers 1 to 4 fit the places `cargo:<vehicle>:<1 to 4>` that `phase-1-shared` is making. A wheel's
tyre is a part on its Motor6D.

## How it works

`CarBuilder` holds what every stand-in car needs: the block with the weight, the hidden hulls that touch
the world, seats with their buttons, wheels and points. `buildStandInKettu` and `buildStandInValko` say
only which blocks go where. I built the Kettu with the old and the new code and compared all 194 pieces
of it: none differs.

## What went out

**The other way of the authority test.** Your own device moves your car, so the code in which the
server moved it is gone, in a commit of its own. `docs/specs/authority-test.md` keeps the measurements,
and reverting that one commit brings the code back.

## A small fix on the way

A car that the server holds, as in the turn of the year, got its old speed back when it was let go if
the speed was cleared first. Now it is freed first and then stopped. Held and let go three times at 37
studs a second, the van moved 0.001 studs.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the code of the other way go out? | Yes | The plan recommends it, and one revert brings it back |
| Is the box in the back a fourth seat? | Yes | The plan recommends it. A crew of four fits into one car |
| How do you get to the middle seat? | Its button shows once the seat beside the door is taken | You see one button at a time, for the nearest free seat |
| Where do you stand after you got off the box? | Beside the van, as from every other seat | The back doors don't open yet |
| Do friends and cargo make the van heavier? | Not yet | Cargo comes with `hands-cargo`, and until then a full van drives like an empty one |

## How it was tested

- All 615 specs passed in Studio, and the new ones check the numbers, names, places and seats of the van.
- Played with real keys: asphalt, snow and ice, hard brakes, swerves, all four gears, in and out at
  each of the four seats, and a drive with three riders.
- Over the jump at 45 km/h. It lands level and drives on.
- Played by touch on a simulated Samsung Galaxy A06: sit down, gas, steer, brake, change the view, get
  out.

## Not tried

- A real phone and a gamepad.
- Two real players in one van. The riders were copies of my own figure.
- The van on the tow rope and on the hill.
- Its top speed.

## Seen on the way

- **A parked car is as hard as a wall.** A car that stood still for 10 seconds with nobody near is
  anchored. I drove into the parked Kettu at 79 km/h, and it didn't move a bit while the van stopped
  dead. It was that way before the van. `road-and-moose` or `van-on-the-road` should decide about it.
- **The Kettu's windscreen and rear window lean the wrong way**, against their pillars. You hardly see
  it, because the glass is almost clear. The finished Kettu model makes it go away.
