# Empty project

Branch `empty-project`. On 22 December 2026 the developer asked for the coders to work on an empty
project, because the chats seemed to be working on an old game. The reason was the template's wash
bay demo. The red hatchback, the bay and the pressure washer were still in the repository, so Rojo
put them into every place it synced.

## What goes

| What | Where |
|---|---|
| The dirt and spray systems, with their 6 remotes | `Modules/Systems/Gameplay/DirtSystem` and `SpraySystem` |
| Their numbers | `Modules/Config`, which held only `WashConfig` |
| The bay, the red hatchback and the lights | `places/main/src/Workspace/WashBay` |
| Their 4 spec files | `Tests/Specs/Systems/Gameplay/DirtSystem` and `SpraySystem` |
| Their plan page | `docs/plans/spray-and-dirt.html` |

`CLAUDE.md` loses the line about the demo and says that a coder's dev place is a new Baseplate. Row
9 of `Questions to decide.md` and section 2 of file 05 say that the demo is out.

## What stays

- `Utilities/RateLimiter` came with the demo, and Net uses it now.
- `ExampleSystem` shows the layout a system follows.
- Washer fluid, oil dirt and their extra values belong to the Kettu (file 01).
- Dirt and washing are still planned. In the summer design chat the developer chose to have them as
  a small feature, built a cheaper way than the demo. That chat puts it in the summer plan.
- `roblox-game-template` still has the whole demo, and so does this repository's history up to
  8c5dcae.

## Places that were synced before

`Workspace` ignores what Rojo doesn't know, so a place that already had the wash bay keeps the model
after this change. Start from a new Baseplate, or delete `Workspace.WashBay` by hand.

## Trying it in Studio

1. Open a new Baseplate and connect Rojo.
2. Press Play (F5). You stand on a grey ground with nothing else on it.
3. Output shows the `[Cold Start] Data OK` line and no red errors.
