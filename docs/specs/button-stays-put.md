# The big button stays under the finger

Branch `button-stays-put`, from `day-base-32`. Found on 27 December while playing five other pieces on a phone.

## What was wrong

On a phone the big yellow button did nothing at times, however often you tapped it. "Work on wheel, front left" was dead each
time the player looked straight at the wheel. It worked again after they turned their head a little.

While a finger is on the button, its tape gets 3 % smaller, as a sign that it is pressed. The whole button is 12 pixels
narrower then. Its place on the screen is worked out anew for each picture, and it depends on how wide the button is: a wide
one goes under "Bag" and "View", and a narrow one fits beside them. So in that moment the button jumped 63 pixels up, away from
the finger. The finger came up beside it, and Roblox calls that no tap.

It needs a button whose right end is just at "Bag", within 6 pixels. A player in first person looks straight at a thing, so
the button is in the middle of the screen most of the time. So for each phone there are words with just that length, and they
are dead again and again.

## What it does now

A button that somebody presses stays where it is until they let go. It doesn't follow its thing for that moment, so turning the
head or walking doesn't take it away either. That counts for the dots and for a button you hold, too.

With a mouse, a key or a gamepad nothing changes: the key E presses the button without a finger on it.

## The files

| File | What changes |
|---|---|
| `UseClientService/_Button` | It doesn't place a button that is pressed |
| `_ButtonPlace.spec` | The place of the same button at both widths, with the numbers from the phone. It shows why |

## Chosen while the developer slept

- The button still gets smaller under a finger. That is a good sign, and only the jump was wrong.
- A small branch of its own. The fault is in the game as it is now, and it has nothing to do with the other pieces.

## How it was tried

Played on 27 December in Studio by one player, on a phone (Samsung Galaxy A16, on its side).

- **Before:** with the eyes straight on the front left wheel, none of eleven taps on "Work on wheel, front left" did anything.
- **After:** five taps at the same place, and the bolts opened five times. "Work on broken battery" opened three times out of three.
- 29 presses with small turns of the head between them: the button didn't move under the finger once.

## Try it

1. Open the place in Studio and press **Play**. In the device list at the top choose a phone, for example
   **Samsung Galaxy A16**, and turn it sideways.
2. Get out of the van, go into the barn, and look straight at the front left wheel of the Kettu.
3. Tap **Work on wheel, front left**. The bolts open at the first tap.
4. Tap **Back**, and tap the button again. It works each time.
