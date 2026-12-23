# The finished farm

The finished models of the farm take the place of the grey blocks. It is the last part of `two-farms`, done early, because
the developer wants to see their models in the game. The models and their points are on the branch `farm-models`.

## How it works

`Finished` (`Shared/Finished.luau`) puts a finished model over the blocks it takes the place of.

- Without the model's file, nothing changes, and the farm looks as it does today.
- With it, the blocks are hidden, and everything else about them stays. Players and cars bump into them, buttons and doors
  hang on them, and things lie on them. So nothing moves by a hair, and nothing new can go wrong with walking and driving.
- The finished model is only there to be seen. Nothing bumps into it, and no search in the world finds it.
- The model's attachment `Mount` says where its zero point is, because Roblox turns every mesh half around.

The files belong into `ReplicatedStorage.Models`, each as one Model under its own name. The page `Models done.md` says how, and what
to look out for when Rojo is connected.

## Steps

| Step | What | State |
|---|---|---|
| 1 | House, barn, their doors, the snow on both roofs, curtains and rug, and the stove with its glow | done |
| 2 | Woodbox, logs, beds, lamps, the three boxes, the workbench | done |
| 3 | The gates of both farms with their snow, and the two name boards | done |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How are the grey blocks hidden? | With an empty mesh, and not with transparency | The camera behind a player stops only at walls that are not transparent. It would slide out through the wall of the house |
| Does the finished stove have flames? | No, it glows behind its door | The flames would come out through the iron |
| What becomes of the boards and the note on the box BODY? | They stay as they are, on the finished box | The note says why it is shut, and there is no model for it |
| What happens to the grey chimney? | It goes away when the finished house is there | The finished one is part of the house, and higher |

## How it was tested

Specs with stand-ins (`Tests/Fixtures/FarmModels.luau`): plain boxes with the names, sizes, places and points of the finished
files. Two of them compare every block that somebody can bump into, with and without the models: they are the same.

Not tried: the finished files, because they are not in Roblox yet.
