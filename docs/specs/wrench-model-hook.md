# A place for the finished wrench

Branch `wrench-model-hook`, on top of `shop-door-fits`. The developer wrote on 24 December that the wrench needs a model.
Until now it was five plain blocks, and the game never looked for anything else. This is the code side. The model maker makes
the wrench itself (`van-models-2`).

## What it does

- When you turn a bolt, the game looks for a finished model called `wrench` in `ReplicatedStorage.Models`. It takes that one,
  and the five blocks only while there is none. So the finished wrench shows up by itself with its file.
- Nothing else changes: it is on the bolt that turns, goes round once for all eight steps, and leans out to you. Nobody
  bumps into it and it throws no shadow.
- The socket set and the ratchet work the same way, as `socket_set` and `ratchet`. They have no model yet.

## What a finished tool must be like

- Its point `Mount` sits in the middle of the bolt's head. -Z looks out to the player, and the handle goes up along +Y.
- It is straight. The code leans the wrench by 8 degrees (`LEAN` in `_HandTool`), so the hand has room.

## When the file is there

1. `wrench.rbxm` goes into `places/main/src/ReplicatedStorage/Models`. The code needs no change.
2. `tools/stand-ins.py` gets `tools` in its list `WORLD`, and runs once on the model maker's branch. Then `RealModels.spec`
   also looks whether the saved wrench is the one that was made. Not before: that spec fails for a file that isn't there.

## How it was tried

In Studio, alone, on a PC, on the front left wheel of the Kettu. The test build had the model maker's finished
`wrench.rbxm` in it. This branch doesn't have that file.

- The finished wrench sits on the middle of the bolt at every step and goes round with it.
- There was never more than one, with clicks from ring to ring, the button held down, right clicks and Tighten all.
- It is anchored, nobody bumps into it, and it throws no shadow.
- Without the file the five plain blocks are back.

Not tried: a second player, a phone, and a finished socket set or ratchet, because there is none yet.
