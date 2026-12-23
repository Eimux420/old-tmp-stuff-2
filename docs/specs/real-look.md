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

Between the farm, the shop and the mailboxes the player was set down by a command. The long drive to the village was not
driven, and the pay for all six letters was not waited for.

The barn was looked at with low and with high graphics, with the van at its door and its lights on.

## Not tried

- A phone, and two players.
- Triangles and draw calls from 750 studs away.
- The choke knob, the wheel limit and the driver's eye were only seen in the van and by the specs. Nobody drove the test
  Kettu.

## Chosen while the developer slept

- The lamps of the barn are a middle way. With low graphics the barn is still a little pale.

## Left for others

- The lit windows of the village look a bit green. `GLOW` in `_WindowsViewSetup.luau` as 255, 120, 40 gave warm gold. The
  file was not part of this piece.
- Close to Mirja's counter the price cards hide the meat pie and most of the oil pump. From three steps back both show.
- The nose of the Kettu hides part of the battery while its bolts are turned. The rings show on top of it.
