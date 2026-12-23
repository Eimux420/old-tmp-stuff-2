# A parked van stands still

Branch `van-parked`, from `order-1`. Found by coder-d: whoever walked into the side of the parked van pushed it away.

## Why it slid

A player's own device moves their body. So on the server that body can't be stopped, and it pushes a loose car along at
walking speed, whatever the brakes and the tyres do. In Studio, one second of walking pushed the van 9 studs. A parked van
was only anchored while nobody was within 30 studs, so it was loose exactly while somebody loaded it.

## What changed

1. **A car that stands still for a second is anchored,** also with people around it. After the driver gets out it takes
   about half a second. One that was loose already and gets pushed is held after 3 seconds.
2. **Three things make it loose again:** somebody sits down in it, another car comes driving towards it, or a driver right
   beside it gives gas. So a car can still bump into a parked one and push against it.
3. **In front of the van's nose the button says "Drive".** The driver's seat counts as half a stud nearer than it is. At the
   passenger's door it still says "Ride along".
4. The page `van-cold-start.md` no longer speaks of the parked Kettu, the old street van, and the speed over the dials.

## Chosen while the developer slept

- **Nobody can push a car by hand,** not even out of a ditch. For that there is **Unstuck**. Before this, one player could
  walk off with the van.

## What was tried

All 158 specs of the vehicles pass in Studio, three of them new. Played alone, on the farm, with keys:

- The same walk into the van's side: 0.00 studs instead of 9.
- In with E, start, 38 studs of driving, handbrake, out with X, and straight into its side: 0.00 studs.
- Another van, thrown at it by a script, made it loose from 40 studs away and moved it 0.4 studs. Then it was anchored again.
- A wheel loaded into the parked van stayed in its place during the next drive.
- A loose van that a player kept pushing moved 8.5 studs and was held after 3.7 seconds.
- A van that stood nose to tail behind a parked one gave gas. The parked one came loose within a second and moved 0.4 studs,
  because its brakes were on. After that it was held again.
- The button at five places along the nose, at the driver's door and at the passenger's door.

The review found the last two cases, and both are mended. Only the choice of when a car is near has specs. Holding and
letting go was tried in Play.

Not tried: a second player, a tow rope, a slope, a driver who jumps out at speed, and a phone.
