# When two driven cars crash

**The result for the crossing on this page is wrong.** The cars climbed a bank of snow at the edge of the test ground. The right
numbers are on the branch `stay-on-the-wheels`, on the page with the same name.

Measured on 23 December with two players on one PC, on the dry asphalt of the test ground. Each car did 50 km/h. The code on
this branch is a try and not finished. **What to do about it is the developer's choice.**

## What it looks like

- **Head on, half beside each other, from behind, and into the side of a standing car: good.** The cars stop against each
  other. In 9 crashes nothing went over 1.6 studs up, and both players saw the cars end within 4 studs of the same place.
- **At a crossing, both at 50: bad.** The cars go up and roll over. In 4 of 6 crashes with two players a car went over 5
  studs up, and the worst one went 15. In the two crashes where I looked, both drivers were still in their seats after.

It isn't the network. With both cars moved by one device the same crash threw or rolled the Kettu 6 of 6 times.

## What was tried against it

| Try | Result |
| --- | --- |
| The wheels' rays leave out all cars, so no wheel stands on another car (the code on this branch) | Not enough. 4 of 6 crossings with two players still went wrong, and 6 of 6 with one device |
| A limit: a car rises at most 4 studs a second, and tips at most 1.2 rad a second | 0 of 6 went wrong. 1.7 studs up at most, and always upright. One device moved both cars, and the limit was a script in the test only |

## The choices

1. **The limit, for a second after two cars touch (recommended).** Cars bump, slide and turn, and stay on their wheels. Hills
   and jumps feel as before.
2. **Leave it.** A hard crash at a crossing throws a car in the air. "Unstuck" helps afterwards.
3. **Cars go through each other when both are driven.** Nothing can go wrong, and it looks unreal.

Not known yet: the limit with two players, on snow, and with a car on a tow rope.
