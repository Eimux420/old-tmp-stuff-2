# The look of the screens: tape and marker

The developer picked this look out of three on 23 December 2026: "Tape and marker". Every screen gets it, one after
the other. Until then the old colours stay in `Shared/Theme` beside the new ones, and the last step takes them out.

Branch `ui-parts` is step 1 of the table at the end: this page, the colours and fonts, and the shared parts.

## The idea

Almost nothing floats. What a player needs is written on the things themselves, on tape and with a marker pen, as
somebody would do who mends an old car in a cold barn.

1. **Cream tape** tells something, or stands for the one thing you can do here ("Open the door").
2. **Black tape** lies under the thumbs: steering, pedals, Run, Jump, Tighten, START.
3. **Red tape** warns or refuses. It always has an icon and words, too. One at a time.
4. **Grey tape with a lock** is not possible yet, and says why.
5. **The red pen** draws a ring around what is picked or switched on. **The yellow pen** marks a tight bolt.
6. **Paper** is Halvor's: the goal and his notes. **A brown envelope** is money.
7. Real things stay real things: a thermometer, a slice of bread, the food itself in the bag.

While nothing happens, only the small thermometer, the bread, the tabs at the top right and a small notepad stand there.
A new goal unfolds the notepad for some seconds. Folded or not, a tap on it opens Halvor's note. Money shows when it
changes, and in the shop.

## The shared parts, in `Shared/Look`

| Part | What it is |
|---|---|
| `Sheet` | the one picture, and where each small one lies in it |
| `Tape.tape` | a strip as the background of what it lies in. `Tape.wordsOn` has the colour of the words on it |
| `ThumbTape.ground` | tape under a thumb, with what you write on it. `ThumbTape.thumbTape` has a sign and a word |
| `SheetLoad.isLoaded` | whether that picture is on the device yet. Until then the tape is plain |
| `Icon.icon` | a sign beside the words |
| `PenRing.penRing` | the red ring around its parent |
| `Page.page` | a page of the notepad as the background, and `Page.writing` for words on its lines |
| `Picture.picture` | any other small picture as the background, such as the envelope |
| `ModelPicture.picture` | a picture drawn from a finished model, for what is open only for a while |
| `Motion.pressOn` | how a strip of tape comes in |

Each is a component of Vide without a state of its own, so a screen only says when it changes.

## Colours in `Shared/Theme`

| Name | Colour | For |
|---|---|---|
| Tape | 236, 221, 174 | cream tape |
| Ink | 27, 24, 19 | words on cream tape |
| BlackTape | 38, 40, 44 | what lies under the thumbs |
| Chalk | 251, 244, 220 | words on black and red tape |
| RedTape | 163, 42, 29 | warnings and refusals |
| GreyTape | 191, 186, 173 | not possible |
| GreyInk | 43, 39, 29 | words on it |
| Page | 251, 247, 232 | the notepad |
| PenBlue | 28, 44, 88 | words on the notepad |
| Envelope | 200, 160, 106 | money |
| RedPen | 208, 48, 31 | the ring, with a white line of 2 units around it |
| YellowPen | 227, 181, 5 | the mark on a tight bolt, with a white line around it |

## Words

- `PermanentMarker` on tape, at least 14 units, and 12.5 only for the word under an icon in a tab. Never more than
  about four words in it, because long lines read badly.
- `PatrickHand` on paper and for the small second line, at least 14 units.
- Numbers that change all the time, such as the speed, stand on a small display and not on tape: nobody writes that fast.
- Contrast at least 4.5 to 1, measured on the picture.

## Sizes

- `Finger` stays 44. Steering is 96 x 110, BRAKE 88 x 112, GAS 90 x 128, START 116 x 116, Run 72, Jump 80.
- Tape is turned by 3 degrees at most, and black tape under the thumbs hardly at all.
- A shadow of 2 units under tape and paper. No other shadow, no glow, no round corners.
- 48 units of room at the left and right edge of a phone.

## How it moves

- A new strip is pulled on from the left in 0.15 s, and pressed on with a small tap: 104 % and back.
- Pressed: the strip gets darker and a little smaller, as if pushed on. A corner that comes up has no picture yet.
- Done: it peels off to the right and falls out of the picture in 0.3 s.
- The pen ring is drawn around the thing in 0.2 s.
- With `Screen.isCalm()` all of this happens at once, without a movement.

## Pictures

One sheet, `rbxassetid://83031557865268`, 1024 x 1024, with 47 small pictures at twice their size, all drawn by us. The
developer said yes to this one upload on 23 December 2026. A changed sheet is a new upload and needs a new yes.

- The tapes, the plain ring and all icons are white, and `ImageColor3` gives them their colour.
- Right, up, down and "loosen" are other pictures, turned or mirrored.
- The red column of the thermometer is a `Frame` over the picture, and the food is the real model in a `ViewportFrame`.
- What draws the sheet and its list lies on the developer's PC, in `ui-design/sheet1.py`.

## The steps, each a small pull request with a picture before and after

| Step | What | Where |
|---|---|---|
| 1 | this page, colours and fonts, and the shared parts: Tape, PenRing, Page, Icon | `Shared/Theme`, `Shared/` |
| 2 | the button on a thing, Run, the key hint | `UseSystem` |
| 3 | goal, money, warnings and refusals | `HudSystem`, `EconomySystem` |
| 4 | thermometer and bread | `SurvivalSystem` |
| 5 | the bag | `BackpackSystem` |
| 6 | Halvor's notes. The button "Note" goes, and a tap on the goal opens the note | `StorySystem`, `PartSystem/_NoteCard` |
| 7 | driving (`ui-driving.md`) | `VehicleSystem/DrivingScreen` |
| 8 | the cold start (`ui-cold-start.md`) | `EngineSystem` |
| 9 | working on the car | `PartSystem` |
| 10 | the rest: boxes, mailboxes, fainting, arriving | `ItemSystem`, `JobSystem`, `SurvivalSystem`, `ArrivalSystem` |

Step 1 comes first. After it, steps in different systems can go at the same time. Jump and the thumbstick belong to
Roblox's own controls. Step 2 puts our pictures on them (`docs/specs/ui-buttons.md`).

## Still to find out

- How it reads on a real, cheap phone, and in white snow at noon, in the dark barn and in summer.
- The radio's words, the list of a box, a friend who is down, and the map have no drawing yet.
- `PermanentMarker` has only Latin letters. Other languages would show in another font.
