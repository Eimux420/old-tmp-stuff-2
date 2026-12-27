# Two mends in the house: the slit at the door, and blue nights

Branch `house-mends`, from `day-base-28`. It mends what the tester chat saw on 27 December in the farm house.

## What was wrong

- **The slit.** The front door had a thin gap along its hinges, from top to bottom, and the lit room showed through it. The
  wood of the finished door ends 0.02 studs before the edge of its doorway on every side.
- **The blue.** At night everything in the house that the lamp does not reach was strong blue: your back, the chairs, the
  side of the fridge and the ceiling. That is the colour of the winter night outside. The game used it for every place
  under a roof too.

## What you see now

- The shut door fills its doorway. Its wood reaches a hair into the frame on every side. The two leaves of the barn door
  are hung by the same code, so the gap between them is gone too.
- On a winter night the dark sides of things in the house are warm and a bit brighter. Outside, the night stays blue.

## How

- `buildLeaf` stretches a finished leaf by 0.035 studs on every side. The model files stay as they are, so nothing has to go
  up to Roblox. The hidden block that turns and stops players stays as it was.
- A room can have a **room light** (`SeasonSharedService.RoomLightAttribute`), a colour on the invisible part that keeps the
  snow out. The house names one. While the camera of a device is in there on a winter night, `SeasonSky` lights with that
  colour what no lamp shines at. By day the light of the day takes over, bit by bit.
- It is no new lamp. A device already sets this colour in every picture, so a phone has nothing more to draw.

## Chosen while the developer slept

- **A colour, and no second lamp in each room.** A lamp without shadows shines through the walls onto the snow, and each one
  costs a phone something.
- **The light goes by your camera.** It changes softly in about two seconds when you walk in or out. Other players see their
  own.
- **Only the house has a room light.** The barn and the shop stay as they were. Each needs one line if you want it there too.
- **Summer stays as it is.** The white night is light enough.

## How it was tried

Not played yet.
