# The finished Kettu and van in the game

The piece `finished-cars`: the finished models take the place of the grey blocks. The files are not in the game yet,
because an upload waits for the developer's yes. So the code is ready before them, and **without the files the game
looks as it does today**. This file grows with the steps.

## Step 1: stand-ins for the tests

`Tests/Fixtures/FinishedModels` builds a stand-in for each finished model of the Kettu and the van, out of plain boxes.
They have the names, the sizes, the places and the points of the real files. `put()` lays them into
`ReplicatedStorage.Models`, where the game looks for finished models, and gives back what takes them away. Nothing of
it is in the game itself.

They copy what is easy to get wrong with the real files:

- Roblox turns every mesh half around, so a part's main piece looks the wrong way. Only `Mount` tells where it goes.
- The pivot is the middle of the main piece, and not the zero point.
- The paint is in the `Color` of the doors, the bonnet and the body. Everything else has a picture, and its `Color`
  shows nothing.

`Data.json` beside it comes from the model maker's own lists. After a change there, run this from the top of the repo:

```
python tools/stand-ins.py origin/all-models
```

A spec holds each finished model against the game's part list: all have as many bolts as `Parts.luau` gives them, and
each has a slot of the game. So nothing that is saved has to change.

## Step 2: the parts

A part looks finished as soon as its file is there, in the hands, on the ground, in the van and on the car. Until then
it is the plain block of today.

- **Where it sits:** a finished part gets the pivot of its plain block, counted from `Mount`. So it lies, stands and
  hangs on the wall by the same numbers as today, and the bolts, the rings and the wrench go where the file has them.
- **In the hands** it sits where the model maker put it (`Hold`).
- **Left and right:** the doors, the front corners and the front seats have a model for each side. A loose one shows
  the left one. When it goes on the right side it becomes the right one, and stays that. The see-through copy on the
  car shows the right side already. The save knows only one part type, as before.
- **Broken parts:** a picture hides the colour under it. So a broken part goes without its picture and shows the rusty
  colour of today.
- **A file with a mistake** (no `Mount`, or a bolt too few or too many) is left out, with a line in the output. The
  plain block stands for it.

## Chosen while the developer slept

- A part without its picture is a plain look for a broken one. The models have no broken versions yet. A better one is a
  second picture for each sheet, and that is the model maker's.
- Parts that have no finished model yet, such as the sport ones, stay plain blocks.
