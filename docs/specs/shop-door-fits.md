# Doors that fill their frame

Branch `shop-door-fits`, on top of `one-wrench`. It mends what the developer found on 24 December at Mirja's shop: "there is
space between the door".

## What was wrong

The doorway of the shop is 5 studs wide and 7.6 high. The door was made 0.2 smaller both ways, and the wood of the finished
door is a little smaller still. So the lit room showed through a slit at the handle, and there was air over the door, under
it and at the hinges too. The doors of village houses 3 and 4 are built by the same code and had the same gap.

## What you see now

- The shut door of the shop fills its frame. A crack stays, so it can swing: 0.04 studs at the handle, 0.06 over the door
  and 0.03 over the mat. It was 0.12 on every side.
- Houses 3 and 4 have 0.02 at the sides, 0.04 over the door and 0.06 under it. It was 0.1 on every side.
- The doors open away from you, and shut by themselves, as before.

## How

- `Rooms` builds the plain leaf 4.96 x 7.5 studs. It was 4.8 x 7.4. It still carries the button, turns, and stops players.
- `Houses` stretches a finished door to the plain leaf, around the foot of its hinge: 3 % wider and 1 % higher. The model
  files stay as they are, so nothing has to go up to Roblox.
- A door model that comes later has to be made for a leaf of 4.8 x 7.4 studs too, like the two of today (`MADE_FOR`).

## Chosen while the developer slept

- The code stretches the doors, and the models aren't made anew. Nobody sees 3 %, and it needs no upload.
- The door still hangs in the middle of the thick wall. So from the side you see the light board of the frame beside the
  hinges. That is no gap. A board to shut against would stop the door, because it opens to both sides.

## How it was tried

In Studio, alone, on a PC. A small script measured where the wood ends, and watched it in every picture the game drew.

- The shut door of the shop shows no slit, from the street and from inside. The wood ends where this page says.
- **E** from the street opens it inwards, and **E** from inside opens it to the street. It shuts by itself after 10 seconds.
  You can walk through while it is open.
- The wood and the glass stay together all the way.
- The shut doors of houses 3 and 4 fill their frames too, and both open from the street.

Not tried: a second player, a phone, and houses 3 and 4 from inside.
