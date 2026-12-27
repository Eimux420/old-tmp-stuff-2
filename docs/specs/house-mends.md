# Two mends in the house: the slit at the door, and blue nights

Branch `house-mends`, from `day-base-28`. It mends what the tester chat saw on 27 December in the farm house.

## What was wrong

- **The slit.** The front door had a thin gap along its hinges, from top to bottom, and the lit room showed through it. The
  wood of the finished door ends 0.02 studs before the edge of its doorway on every side.
- **The blue.** At night everything in the house that the lamp does not reach was strong blue: your back, the chairs, the
  side of the fridge and the ceiling. The finished house is one thin mesh. Roblox sees no roof in it, so it lit the rooms
  with the colour of the night sky, as if they stood outside.

## What you see now

- The shut door fills its doorway. Its wood reaches a hair into the frame on every side. The two leaves of the barn door
  are hung by the same code, so they meet in the middle too.
- On a winter night the dark sides of things in the house are a soft grey and the ceiling is warm. Outside, the night stays
  blue, also when you look out through a window or the open door.

## How

- `buildLeaf` stretches a finished leaf by 0.035 studs on every side. The model files stay as they are, so nothing has to go
  up to Roblox. The hidden block that turns and stops players stays as it was.
- `buildHall` puts a **light shell** into a finished building that has a light of its own: 21 plain blocks inside the walls
  and one over the ceiling, where nobody sees them. They keep the light of the sky out. You can't bump into them.
- A room can have a **room light** (`SeasonSharedService.RoomLightAttribute`), a colour on the invisible part that keeps the
  snow out. The house names one. While the camera of a device is in there on a winter night, `SeasonSky` lights with that
  colour what no lamp shines at, and takes the blue out of the picture. It is no new lamp.
- By day the room gets the light of the day, as before.

## Chosen while the developer slept

- **A colour, and no second lamp in each room.** A lamp without shadows shines through the walls onto the snow, and each one
  costs a phone something.
- **The snow outside changes a little while you are inside**, by three tenths of the way to the room light. Without that, the
  side of the fridge near the wall stayed violet. With more, the snow behind the open door turned grey and brown.
- **The light goes by your camera.** It changes softly in about two seconds when you walk in or out. Other players see their
  own.
- **Only the house has a room light.** The barn and the shop stay as they were.
- **Summer keeps its look.** The white night is light enough.

## How it was tried

Played alone in Studio on 27 December, before and after from the same places. The pictures are 15 to 20 in
`morning/house-builder/`.

- The front door, shut, at night with the lit room behind it: no slit from 9 studs in front, from both sides and from close by.
  Opened with **E**, it swings all the way, and wood and glass stay on it. The barn doors meet, seen from outside and from
  inside.
- The house at 23:00 with the colours of the picture measured. Your back went from 66, 88, 141 (red, green, blue) to 88, 84,
  97, the side of the fridge from 60, 78, 113 to 78, 74, 91, and the ceiling from 148, 141, 142 to 170, 145, 97.
- The house at noon: the shade in it is about a tenth darker than before. Side by side it is hard to see.
- In and out through the door at night: the light changes softly both ways.

Not tried: a real phone (nor measured what the 22 plain blocks of a light shell cost it), a summer night, and two players.
