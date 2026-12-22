# Phase 1, shared code, part two

Branch `phase-1-shared-2`, on top of `phase-1-shared`. Finished models by name, a map that loads around the
player, the template's example out, and three new rules in `CLAUDE.md`.

## Models by name

`Shared/Models` gives a system a new copy of a finished model, or plain blocks while there is none:

```luau
local stove = Models:Get("stove", function()
	return Models.block(Vector3.new(3, 4, 3), Color3.fromRGB(60, 60, 64))
end)
```

So nobody waits for the model maker. Once the file is there, the model shows up without a change in the
system. Two things have to be the same in the blocks and in the finished model: the pivot is the point it
stands or is fitted on, and it faces the same way.

The names are those of the files in `assets/models/rbxm`, such as `battery_std` or `door_l`.

**The finished models are not in the game yet.** One line in `places/main/default.project.json`, in the
block `ReplicatedStorage`, brings them in:

```json
"Models": { "$path": "../../assets/models/rbxm" }
```

I left it out on purpose. With it, every Studio window that is connected gets the doors and the bonnet, and
Studio may then store more small files in the developer's account (`assets/models/Models done.md`, "For the
coders"). That is an upload, so it waits for the developer's yes. That page calls the folder `KettuParts`.
The name is `Models` now, because houses, trees and the van go in there too.

## A map that loads around the player

Roblox calls it streaming. A player's device gets only the part of the map around it, which saves memory
and makes joining faster. The numbers are those of file 04, section 8.1.

| Setting | Value | What it means |
|---|---|---|
| `StreamingEnabled` | on | |
| `StreamingMinRadius` | 128 studs | This much around the player loads first |
| `StreamingTargetRadius` | 1,024 studs | This much is loaded when there is time. 287 metres |
| `StreamOutBehavior` | Opportunistic | What is farther away than that goes again |
| `StreamingIntegrityMode` | PauseOutsideLoadedArea | A player who gets ahead of the map stands still until it is there |
| `ModelStreamingBehavior` | Improved | An empty model isn't sent before its parts |

These come with the published file. No script and no sync can switch streaming on in a window that is
open, so it shows only in a place that was opened from the file or published.

The test Kettu, the test van and every loose part already come as a whole or not at all (`Atomic`), and the
code on the player's device already hears when they come and go. So nothing in the vehicle, engine and part
folders had to change.

## The example system is out

The template's `ExampleSystem` printed a welcome line in the Output. `CLAUDE.md` now points to `SaveSystem`
for the layout of a system.

## The three rules

They are in `CLAUDE.md`, under "Rules". A system keeps its things by farm. It can take one farm away again.
And it shows what happens, so others can listen without touching its folder.

## Chosen while the developer slept

- The line that brings the finished models in waits for the morning, as said above.
- While a model is missing, the system that needs it says what its blocks look like. The other way would be
  a list of blocks in one shared file, which everybody would have to change all the time.
- `Models:Get` prints nothing when a model is missing. In Phase 1 most of them are, and the Output has to
  stay readable.

## How it was tested

- Specs for the models: a finished one, a missing one, and where a block stands.
- A place built from this branch has all the streaming settings in its file.
- Streaming itself has not been tried. It needs a published place.
