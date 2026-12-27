# The big button falls off where it was

Branch `button-keeps-its-place`, from `day-base-38`. Find 14 of the second play (`docs/specs/second-play.md`).

## What was wrong

You hold E at the nose of the Kettu, and the car comes down on its wheels. For a moment the button "Lower the car" jumped to the
edge of the screen, and it fell off there.

The button floats over a point on the car. When the car comes down, the server takes that point away. The button looks for the
best thing in reach ten times a second, but it follows its point in every picture. So for up to a tenth of a second it followed a
point that was gone. Such a point says that it is at the middle of the map, far away from the farm.

## What it does now

While the thing of a button is gone from the world, the button stays where it was. The next look takes it away, and it falls off
in that place. That counts for every button and dot in the game, not only for this one.

## The files

| File | What changes |
|---|---|
| `UseSharedService` | `isInWorld` says whether the thing of a use still stands in the world |
| `UseClientService/_Button` | It doesn't move a button whose thing is gone |

## Chosen while the developer slept

- **A small branch of its own**, and not a part of `sits-when-it-arrives`. The two have nothing to do with each other.
- **The server still takes the point away at once.** So nobody can lower the car twice.

## Try it

1. Press **Play**, get out of the van and go into the barn.
2. Put the four wheels on the Kettu, and turn all their nuts tight.
3. Stand in front of the car's nose. Hold **E** (on a phone, hold the button) until it is full.
4. The car comes down. The button falls off right there, in front of the car.
