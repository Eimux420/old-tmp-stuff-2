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

So nobody waits for the model maker. Once the file is in the game, the model shows up without a change in the
system, as long as three things hold:

- The pivot is the point the thing stands on, in the blocks and in the finished model, and both face the same
  way. **For the model maker:** the stove, the houses and everything else that stands in the world need this.
- The system anchors the model it gets back, and not only its own blocks.
- Car parts are different. They go by the attachment `Mount`, as `assets/models/Models done.md` says, and
  their pivot is not that point.

The names are those of the files in `assets/models/rbxm`, such as `battery_std` or `door_l`.

**The finished models are not in the game yet.** One line in `places/main/default.project.json`, in the
block `ReplicatedStorage`, brings them in:

```json
"Models": { "$path": "../../assets/models/rbxm" }
```

I left it out on purpose. With it, every Studio window that is connected gets the doors and the bonnet, and
Studio may then store more small files in the developer's account (`assets/models/Models done.md`, "For the
coders"). That is an upload, so it waits for the developer's yes. That page still calls the folder
`KettuParts` in two places. It has to be `Models`, or the game goes on showing blocks. The new name is
because houses, trees and the van go in there too.

## A map that loads around the player

Roblox calls it streaming. A player's device gets only the part of the map around it, which saves memory
and makes joining faster. The numbers are those of file 04, section 8.1.

| Setting | Value | What it means |
|---|---|---|
| `StreamingEnabled` | on | |
| `StreamingMinRadius` | 128 studs | This much around the player loads first |
| `StreamingTargetRadius` | 1,024 studs | This much is loaded when there is time. 287 metres |
| `StreamOutBehavior` | Opportunistic | What is farther away than that goes again. On a phone with little memory, nearer things go too, down to 128 studs |
| `StreamingIntegrityMode` | PauseOutsideLoadedArea | A player who gets ahead of the map stands still until it is there |
| `ModelStreamingBehavior` | Improved | An empty model isn't sent before its parts |

These come with the published file. No script and no sync can switch streaming on in a window that is
open. So a coder's Baseplate runs without it, unless somebody sets these values by hand in the properties of
Workspace.

The driving Kettu, the test van and every loose part already come as a whole or not at all (`Atomic`), and
the code on the player's device already hears when they come and go. The car of the bolt test did not. It got
one line for that, in `PartSystem/Implementation/_BoltTest/_TestCar.luau`.

Two weak spots are in the engine's folder, where others work tonight. Both are for `van-cold-start`:

- `VanView` takes the choke knob, the key and the pedal as they stand for their rest places. If the van
  goes away and comes back with the choke out, the knob may end up too far out. Nobody has tried it.
- `EngineClientService` waits for a seat without an end when a van goes away before its seat was there. It
  can't happen while every van is `Atomic`.

## The example system is out

The template's `ExampleSystem` printed a welcome line in the Output. `CLAUDE.md` now points to `NetSystem`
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
- Streaming itself has not been tried. For that, open a place built from this branch, press Play, drive
  the test Kettu to the far end of the ice and come back. How it runs on a phone with little memory shows
  only in the published place.
