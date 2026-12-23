# The first play with the real models

Branch `real-look`, on top of `day-base-6`. The 192 finished models are in the game. This is the first play of the first
day with them, and the mends that it asked for.

## What was mended

- A broken part keeps its picture and looks dirty and rusty over it. Before, the battery was a plain brown block.
- Wood, wallpaper and snow no longer shine as if they were wet. Roblox gives a mesh a smooth face, and the lamps mirrored
  in it. `Finished.roughen` gives the big parts a rough one. The names of these parts stand in its list `MATT`.
- The headlights no longer light up the barn through its wall. A device with low graphics draws no shadows, and then a
  light goes through everything. So each light of the van ends a little behind the wall ahead of it. On better devices
  the headlights also throw shadows now.
- The lamps in the barn are weaker (1.5 and 0.9, before 2.4 and 1.1). The Kettu looked yellow under them.
- The choke knob comes out 0.38 studs, as far as its rod is long.
- A wheel is never lifted more than 0.08 m past its place, so it stays under the wing.
- The driver of the test Kettu sits behind the wheel (`EyePoint` x -1.38).

## How it was tried

In Studio on 23 December, in a file built with the real models, with one player on a PC: choke, key and lights in the
van, the drive to the barn, the stove, a wheel with its four bolts, the battery with its three bolts, the door of the
Kettu, a meat pie from Mirja (300 D became 282 D), six letters from the board and one of them in a mailbox. The log had no
errors. It warns about some pictures while they load, and all of these showed.

The barn was looked at with low and with high graphics, with the van at its door and its lights on.

## The second look (branch `real-look-2`)

Tried on 23 December:

- The whole way from the farm to the village, on the road, about 80 seconds. A script steered. The first moose stood in
  the way and stopped the van, as it should. A van that is stuck at a fence comes free with S.
- All six letters, taken and posted with E. The pay came 90 seconds after they were taken: 300 D became 380 D. Between the
  mailboxes a script set the player down.
- The screen of the smallest phone in Studio, a Samsung Galaxy A06, by touch: choke, start, gas, brake, getting out,
  picking up and fitting the battery, one of its bolts, and the stove. At Mirja's counter only a look.
- What that phone draws, with low graphics: between 23,000 triangles at the counter and 94,000 in the yard, and at most
  253 draw calls.

Mended:

- At Mirja's counter the flat things lean towards the customer on small trays: the meat pie, the cinnamon bun, the oil
  pump and the head gasket. Their price cards hid them before.
- The camera looks down on the battery more steeply, so the nose of the Kettu no longer hides it.
- The stove's light is half as strong (0.8). With low graphics it had turned the whole room yellow.

## Not tried

- A real phone, and two players.
- Triangles and draw calls with high graphics.
- The wheel limit and the driver's eye were only seen by the specs. Nobody drove the test Kettu.

## Chosen while the developer slept

- The lamps of the barn are a middle way. With low graphics the barn is still a little pale.

## Left for others

- The lit windows of the village look a bit green. `GLOW` in `_WindowsViewSetup.luau` as 255, 120, 40 gave warm gold. The
  file was not part of this piece.
