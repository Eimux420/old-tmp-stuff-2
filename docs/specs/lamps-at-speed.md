# The headlights at speed

Branch `lamps-at-speed`, on top of `day-base-15`.

## What was wrong

At night on a weak phone the cab turned milky white at 50 km/h, and at 70 km/h the road was dark. Once the lights stayed
dark at a stop, until you switched them off and on.

All lamps were on in the data each time. On the highest quality level the beam was right at 50 and 70 km/h. On the lowest
level Roblox lights the world piece by piece, and renews the pieces too slowly for a van that drives: the light falls
into the cab, or stays behind the van.

## What you see now

- **A bright patch on the road**, from the van to 143 studs ahead, soft at its edges and at both ends. It shines by
  itself, so it is there at every speed and on every device.
- **A soft cone** before each lamp, 26 studs long, and a glow on the lamp itself for whoever looks at the van.
- **The light of the lamps themselves** only helps at a stop and at walking pace. It fades between 15 and 30 km/h, and
  then it is off. So nothing can light the cab at speed.
- The patch ends right before a wall and behind a hill, and it lies on the ground under a roof, too. It goes past trunks, poles, people and cars that drive.
  At a parked car it ends.
- Each player's device shows it for every van within 500 studs, so a friend by the road sees the same.
- By day only a tenth of the patch is left. It comes with the dusk, from 15:30 to 17:00, and goes from 07:00 to 08:30.

There is no picture in it, so nothing had to be uploaded.

## Unstuck, far from a road

The trees are solid now, so a van can hang on one far from the road. **Unstuck** only looked 25 studs far, did nothing
there and still counted down 60 seconds. Now it brings the van to the nearest road, however far. If a lake lies in
between, it takes the next place on a road that it can reach over land. It never sets a van down behind the wall of
snow at the end of the loop road.

It still sets a van upright where it is when the van stands on a road, or on a lake.

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| Keep Roblox's own light at speed on strong devices, where it is right? | No | A game can't ask how strong a device is set. Everybody sees the same |
| Do trees and houses beside the road light up at speed? | No, only the ground | Only Roblox's own light can do that. The white bands on the poles shine by themselves, and that is enough |
| How wide is the patch? | About as wide as the lane, 21 studs | A wider one hung in the air behind the snow bank |
| How far can Unstuck bring a van? | As far as it takes | A van on a tree has no other way out. It has to be stuck first, and it is once in 60 seconds |
| Does Unstuck cost time or money for a long way? | No | It says 60 seconds on the button, and nothing else |

## What was tried

In Studio at 23:00, in snowfall and without, at the lowest quality level and at the highest one:

- At a stop, from inside, from the side and from the front. More lamp light burnt out the snow in front, so it is weak now.
- At 30, 50 and 70 km/h from inside: the road is lit and the cab is dark. The van was pushed to these speeds by a script.
- From behind at 50, and from beside the road at 70 while the van went by, both at the lowest level. The beam comes
  first, then the two lamps.
- Up to the shop, up to a farmhouse and up to a parked van: the patch ends before each of them.
- Out of the barn: the patch lay on the yard all the time. The barn's doors were taken out by a script for this.
- **Unstuck** with the R key, with the van on its side: 215 and about 320 studs from the road, the second time down a
  hill. Both times it stood upright on the loop road, with the driver at the wheel.

Not tried: a real phone, a second player, a van that really hangs on a tree (it lay on its side instead), and a lake
between the van and the road (only by a spec).
