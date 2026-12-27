# Places on a small phone with a notch

Branch `small-phone-places`, on top of `dial-numbers`. The tester chat played on a phone of 568 x 320 with a notch, which
leaves 473 units between the two sides (pictures 54 and 55 of 27 December). The start helper lay over the buttons Lights
and View there, and the thumbs' buttons lay over the dials.

## What the driver sees there now

| When | Before | Now |
|---|---|---|
| Starting the engine | The three lights with their words covered Lights and half of View | Each light shows only its two signs, such as a battery and a tick. The buttons are free |
| Starting the engine | A long line under the lights ran under the notch | It ends at the edge, on two lines if it has to |
| Starting the engine | Start covered the speed dial and a part of ENGINE | Start covers only the speed dial, which says 0 while the van stands |
| In the first seconds | The radio's line touched the big words "PULL CHOKE" | It stands under them |
| Driving | The steering covered half of the revs, and the brake half of the speed | All four dials are free. Each arrow and pedal is 60 wide, where it was 75 |

- Phones with more room stay as they are. Each light has its word again from 566 units on, and its name too from 704 on.
- Every width is counted between the notches now. Before, it was the whole screen, which is up to 118 more.
- On a tablet of 1024 x 768 the pads are a little narrower too (265, before 276), because they touched the dials.

## Where it is

- `PedalPad.widthFor`: a pad is as wide as before, or narrower when the dials would have less than their width between the
  two pads. The van's dials are 0.6 of the screen's height wide in the seat view, measured on the tester's picture 56.
- `HelperPlace.stripsFor` and `captionWidth`: what fits on a light, and how wide the line under them can get.
- `ScreenFacts.getFreeSize`: what a phone leaves free between its notches.

## Tried in Studio

On 27 December, alone, on pretend phones, started and driven by touch:

- 568 x 320 with a notch: the lights, the buttons, the big words and the longest line stand apart, and all four dials are
  free while the van drives.
- 568 x 320 without a notch: each light keeps its word. 844 x 390 with a notch: its name too, and Start covers no dial.
- With `goal-beside-the-bread` and `screen-mends` in the same build, nothing lay on anything else but what the next line
  says.
- Still so on the phone with the notch: a hint of two lines, such as "Petrol is low", covers the sign of the handbrake for
  6 seconds.
- Not tried: a real phone.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Lights without words, or in a second row? | Without words | In the second row a warning lies over them |
| Leave Lights and View out while starting? | No | A driver starts at night, too, and a button that comes and goes is hard to learn |
| Smaller Start? | No | It is the one button that has to be found at once |

A real phone with a notch is longer than this one. The shortest we know of has 693 x 320 (an iPhone mini with larger
text), and there each light keeps its word.
