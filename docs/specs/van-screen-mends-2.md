# Three mends on the small phone

Branch `van-screen-mends-2`, on top of `day-base-34`. Three things lay on each other on the smallest phone (568 x 320
with a notch). The ui-designer and I found them while playing on 27 December.

## What a player sees now

| Where | Before | Now |
|---|---|---|
| In the van, before the engine runs | The yellow marks of the letters looked out from behind PULL CHOKE and the choke lever | A mark stands beside the choke, the three lights, Start and the buttons at the top, or under them |
| In the van, on the road | Marks for mailboxes far ahead hid behind the buttons at the top or behind the handbrake | They stand right under or beside them |
| In the van | "Petrol is low" covered the sign of the handbrake for 6 seconds | The strip ends before the handbrake |
| On foot, at the pump | "A full tank costs 100 D, and you have 20 D. Press again for 8 L" covered most of "Fill up" | The strip stands over the button, so you see what to press again |
| On foot, with something heavy in the hands | The answer to a press covered "Drop", for 8 seconds after buying a jerrycan | It lies on the thermometer for that time, and "Drop" stays free |

The third row holds for every warning in a car, and the last two for every answer to a press on the big button. On a
larger phone or a PC most of them have room, and stay where they were.

## How it works

- **The marks** keep off things that they know by name (`ScreenThings`). The choke, the start helper, Start, the row at
  the top of a seat's screen and the handbrake have names now too.
- In a seat a mark may go down to where the pedals begin. It could not go down at all before, so between the start
  helper and the dials it had no place.
- **The warning** looks around when it comes up. On foot it keeps off the big button, what is under the thumbs and
  "Drop", and off Bag, View and the gauges when there is room for that as well. It goes no farther than it has to.
- The closed bag lies under a warning now. The open bag and the food button stay above it, as before.
- In a car it only goes sideways, off the handbrake and the choke, and it looks again four times a second: the handbrake
  comes when the engine starts.
- On the smallest phone a warning of two lines in a car is on a slim strip, as one of a single line is already. So it ends
  over the pedals.

## The files

| File | What changed |
|---|---|
| `Shared/Look/ScreenThings`, `MarkPlace` | Six names, and how far down a mark goes in a seat |
| `HudSystem/…/HudClientService/_WarningPlace` (new) | Where the strip goes. It has a spec |
| `HudSystem/…/HudClientService/_WarningView`, `init` | The strip uses it |
| `BackpackSystem/…/_BackpackViewSetup/init` | The closed bag is drawn under a warning |
| `PartSystem/…/PartClientService/_Hud` | One line: here is "Drop". Pull request 214 has the same line |
| `EngineSystem/…/_EngineScreenSetup/Controls`, `VehicleSystem/…/DrivingScreen/init`, `touchControls` | One line each: here is the choke, the helper, Start, the row, the handbrake |

## Tried in Studio

On 27 December, alone, by touch on a pretend phone of 568 x 320 with a notch:

- With the engine off I turned the van through 24 directions. 80 marks came up, and none lay on the choke, PULL CHOKE, the
  lights, Start, the gas or the buttons at the top.
- The choke and Start work with the thumb, and the engine runs after 2 seconds.
- "Petrol is low. Mirja's shop has a pump" ends before HANDBRAKE.
- The passenger's seat has View and "Get out" in their places, and the marks stand under them.
- Mended: the long question at the pump kept off "Fill up", but went behind the closed bag, and nobody could read its
  middle. It gives up the gauges first now, then View, and the bag last. And the closed bag lies under a warning. I tried
  both by hand in the running game, and then the whole question could be read.
- In a second play the mend was in the build. The pump's question stands free between "Fill up" and the closed bag. With
  the bag open a warning goes behind the bag, so the food and "Close" stay free. On a PC a warning in the van stands over
  the three lights.
- Mended in that play: the line after buying a jerrycan lay on "Drop jerrycan". I put the mend into the open window and
  played it. The line lay on the thermometer for 8 seconds, and "Drop jerrycan" was free.
- Together with pull request 214 I turned the van through 24 directions again, with 80 marks. Before the engine runs none
  lies on anything but another mark. With the engine running 26 of them touch HANDBRAKE with their tip, and 8 touch View
  or "Get out" by up to 5 pixels, because there are only 32 pixels between the two rows.
- Not tried: a real phone.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Which one moves, the warning or the button? | The warning | A button that jumps away while you want to press it again is worse |
| What may a warning cover when a small phone has no free place? | The gauges first, then View, then Bag. Never the big button | You press the big button again in the same moment. Nobody has to press the gauges, and a tap goes through the strip anyway |
| Hide the marks while the van starts? | No | Somebody who stops at a house with the engine off still looks for its mailbox |
| A warning that stays for long, such as "You are about to faint" | It looks around only when it comes up | It would hop at every thing that you look at |

## Try it

1. In Studio open the **Test** tab, turn on the **Device** emulator and pick a small phone with a notch. Press Play.
2. Take the letters at Mirja's shop, sit down in the van and stop its engine. Look around. No yellow mark looks out from
   behind the choke, PULL CHOKE or Start.
3. On the panel **Test** press **Low tank**, and start the engine. "Petrol is low" comes up, and you can read HANDBRAKE
   beside it.
4. Press **Take it all** and then **Van to the pump**, get out and press **Fill up**. The red strip stands over the button
   or under it, and you can read both.
