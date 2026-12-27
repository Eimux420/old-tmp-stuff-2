# A soft glow on the van's headlights

Branch `soft-lamp-glow`, on top of `day-base-37`. Find 9 of the second play (`second-play`, pull request 206).

## What was wrong

The glow on each headlight and the cone of light before it were strips without a picture, so they had hard edges. From
the driver's seat that looked right. Beside the van, where every player walks to the door, one saw a stair of
see-through white squares, most of all at night.

## What you see now

- The glow is a soft round spot, from before the van and from beside it.
- The cone fades out to its sides and to its end.
- The bright patch on the road, the lamps' own light, and when they are bright or faint stay as they were.

## How it works

All of it is in `EngineSystem/Implementation/_EngineViewSetup/FarBeam`.

- The strips on the lamps wear a soft white spot. Roblox uses it for its explosions, so every device has it already.
  Nothing was made, and nothing was uploaded.
- The glow is two strips for each lamp now, a small bright one and a wide faint one. It was six. They stand upright and
  turn to the camera. Before they lay across the van, and from beside it one looked at their ends.
- The cone wears half of the spot, with its bright middle at the lamp.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| A picture of our own, or one that Roblox has? | Roblox's | An upload needs the developer's yes, and this one is as soft as it has to be |
| Does the patch on the road get the picture too? | No | It is twelve thin strips on each other, and its edges are soft already |

## Specs

- `FarBeam`: every strip before a lamp has a picture that stands still, and nothing is left when the van goes.

## Try it

1. Press **Play**, press **T** for the test panel and tap **Night**. Close the panel.
2. Start the van and press **L** for the lights. Get out, and walk around the front of the van.
3. The glow is round and soft from every side, and no squares hang in the air.
4. Sit down again and drive. The road looks as before.

## What was tried

Played in Studio on a PC's screen, at 23:00 and at noon:

- From beside the van the glow is a round soft spot with a soft beam, and from before it one sees two soft lamps. No
  squares hang in the air.
- Nothing flashes up when the lights go on.
- From behind one sees only the bright patch on the road and the red rear lamps.
- By day there is no glow.

Not tried: a phone, and a low picture quality.
