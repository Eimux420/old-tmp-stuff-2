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
