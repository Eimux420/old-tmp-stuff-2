# CLAUDE.md

A Roblox game kept in Git and synced into Studio by Rojo. Each place in the experience is a folder
under `places/`, holding its Rojo project (`default.project.json`) and its code (`src/`). A new
game has one, `places/main`. pesde installs packages from `pesde.toml` into `roblox_packages/`
(`ReplicatedStorage.Packages`) and server ones into `roblox_server_packages/`
(`ServerScriptService.Packages`), and Jest from `test_packages/pesde.toml` into
`ServerScriptService.Tests.Packages`. The Module Loader runs every system: the two `Start` scripts
turn on its tag discovery and start it, and the `LOAD_MODULE` tag on `Modules/Systems` marks what
it loads. `NetSystem` shows the layout a system follows: `SystemPackage` knows nothing of this
game, and `Implementation` hands it the game's own data from a `_…Setup` module.

The `roblox-dev` plugin's skills hold this project's conventions: Luau style, comments,
architecture, Rojo, testing, performance, and UI. Load the matching skill before the first edit.

## The game: Cold Start

Cold Start is a co-op survival game about rebuilding an old car by hand. A crew of one to four
players moves into a free farm in Frostvik, a snowed-in northern village in 1995, with a 1978
Nordia Kettu in pieces in the barn. They keep warm, earn money from jobs, bolt the Kettu together
until it runs, and aim to win the Ice Cup, a race on the frozen lake. Winter and summer are both in
the game from the start: the year turns on every server.

One developer builds this game alone and is new to Roblox development. They test by playing in
Studio, not by reading code. Explain plans and results in short, plain English, and say exactly
what to click or type. When they say a step in Studio or on a dashboard is done, look at it
yourself before going on. Most Roblox players are on phones, so every mechanic has to work with
touch as well as mouse and keyboard.

### Where things are

- `docs/game-design/Start here.md` lists the plan files in reading order: 00 the main plan, 01 the
  car, 02 survival, 03 the world and economy, 04 the technical plan, 05 how a mechanic gets built
  (the nine steps in section 3, Phase 0 piece by piece in section 8), and 06 summer.
- Files 00 to 05 give the winter rules. Read 06 beside them for every mechanic, map and building.
  It says what differs in summer, how code asks which season it is (section 12.1), and how the first
  map and its buildings are made so that summer fits later (sections 12.3 and 12.4).
- `docs/game-design/Questions to decide.md` holds the developer's decisions. They are settled, and
  they win over the plan files, except on the points in file 06, section 17, where two answers
  clashed.
- `GLOSSARY.md` holds the game's words. Code, specs and pull requests use them, and a new word goes
  in with the pull request that brings it.
- `docs/specs/<branch>.md` is what each pull request agreed to build. `docs/specs/setup.md`
  describes the shared code.

### Shared code

The files every system builds on are in `places/main/src/ServerScriptService/Modules`:

- `Shared/Types.luau` holds the save types, `Shared/Remotes.luau` every remote with its arguments
  and limit, and `Shared/Data/` the parts, extra values, prices and jobs from files 01 to 03.
  Numbers only one system uses stay with that system.
- A remote is one line in `Shared/Remotes.luau`. Handle it with `NetServerService:On` and send with
  `NetClientService:Fire`: Net runs the rate limit and the argument checks before any handler.
  `NetClientService:Listen` hears a server remote and returns a function that stops it.
- A repeating loop runs through `SchedulerSharedService:Every(name, hz, step)`, which keeps one
  Heartbeat for the whole game on each side. A step never waits: one that needs to wait puts the
  wait in `task.spawn`, or the scheduler skips its loop until it finishes.
- What a farm or a player keeps lies in a drawer of its record, one for each system, through
  `SaveServerService`. `EconomySystem`'s `MoneyDrawer` is the example, and
  `docs/specs/phase-1-shared.md` explains it.
- `Shared/Places` lists every place where a thing can be, `Shared/Models` hands out models by name,
  and `Shared/Theme` has the colours and fonts. `Utilities/Signal`, `Permissions`,
  `PlayerControls` and `Screen` are for every system too.
- A player's device has only the part of the map around it. Client code can't count on anything in
  Workspace: it uses tags and hears when they come and go. A model that only works whole, such as a
  vehicle or a building, gets `ModelStreamingMode` Atomic. The server calls
  `Player:RequestStreamAroundAsync` before it moves a player far.
- `ClockSharedService` knows the hour, the air and whether the lamps are on. A button for testing goes
  on the test panel from the system's own folder, through `DevToolsClientService:AddButton` and
  `DevToolsServerService:On`, and not on a screen of its own (`docs/specs/clock-and-panel.md`).
- Money changes only through `EconomyServerService`. What a player needs on the screen all the time goes
  in a fixed place of `HudClientService`, and a refusal or a warning through `Refuse` or `Warn`, not in
  a label of its own (`docs/specs/mirja-shop.md`).
- A room, a car or anything else with an air of its own says so through
  `SurvivalServerService:AddShelter`. Only that service changes a player's warmth.
- A change to a shared file goes in its own small pull request first (05, section 4).
- Part type ids, slot ids and extra value keys are stored in saved farms, so they stay as they are
  once a farm has saved them. A new part gets a new id.

### Working beside other chats

Up to 3 coder chats work at once, each on its own branch, with its own Studio window, dev place
and Rojo port (05, section 4). Use only your own Studio window. Your dev place is a new Baseplate
you open yourself, so it starts empty. The developer's other games and their own Studio window stay
as they are.

### Rules

- A system keeps its things by farm: its drawer in the farm's record, and a table by farm id for
  what is in the world. Two farms on one server never share anything.
- A system can take one farm away again. On `SaveServerService.FarmClosed` everything it put out for
  that farm goes, and nothing of the others. The drawer is gone by then, so a system writes into it
  on `FarmSaving`.
- A system shows what happens, such as "stove lit", "bought" or "door opened", with a
  `Utilities/Signal` on its service. Others listen there, and never change its files.
- Every name in the game is our own, and never one from My Summer Car or My Winter Car (main plan,
  section 12). The content rating stays Mild: no alcohol, smoking or gambling.
- Comments, docs and names use British spelling, as the design files and the glossary do
  (`tyre`, `neighbour`, `carburettor`). This wins over the code-comments skill's American
  spelling.

## Commands

Run everything from the repo root.

- `rokit install` after `rokit.toml` changes, and `pesde install` after either `pesde.toml` changes.
- When `pesde` won't start ("An Application Control policy has blocked this file", from Windows
  Smart App Control on the developer's PC), run `bash tools/get-packages.sh` instead. It copies in
  the packages CI installed for this branch or `main`.
- `rojo serve places/main/default.project.json` syncs a place into Studio. Connect from the Rojo
  plugin in your own dev place for it.
- Specs run in Studio against the dev place, once Rojo has synced the files. Run them in Edit mode:
  they don't load during Play.

A change is done when these all pass, for each place it touches (shown for `main`; use the place's
folder name instead):

```
rojo build places/main/default.project.json -o game.rbxl
rojo sourcemap places/main/default.project.json -o sourcemap.json --absolute
luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions:@roblox=globalTypes.None.d.luau --ignore="**/roblox_packages/**" --ignore="**/roblox_server_packages/**" places/main/src
selene places tools
stylua --check places tools
```

Run each one as its own command, with nothing chained before or after it (no `; echo $?`). The
project's settings let these five run without asking only in exactly this form. The sourcemap
needs `--absolute`: Rojo writes paths relative to the place folder, and luau-lsp reads them
relative to the repo root.

`luau-lsp analyze` reads Roblox's types from `globalTypes.None.d.luau`. Download it once, and again
to pick up new engine APIs:
`curl -L -o globalTypes.None.d.luau https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau`

## Places

`places.json` maps each place folder to its place in each experience: the CI, staging, and
production universe ids, and each place's id in each of them. CI tests and publishes every place
listed there, so the three experiences need the same places. `null` means not set up yet, and the
jobs for that experience skip. Staging publishes only after the specs pass, so it also waits for
the CI experience. A place has a different id in each experience; ids are in the Creator
Dashboard URL, `.../experiences/<universe id>/places/<place id>/...`.

To add a place:

1. The person creates the place in each experience (Creator Dashboard, the experience's
   **Places** tab) and gives you its three place ids. Don't guess them.
2. Copy `places/main` to `places/<name>`, using a lowercase name with letters, digits, `_`, or
   `-`. Change the project's `name`, then remove the code and specs that belong only to `main`.
   Keep the `Start` scripts, the `Tests/Packages` project, and `Tests/Specs/jest.config.luau`.
   Keep or write at least one spec: CI fails a place whose `Tests/Specs` is missing or empty.
3. Add `"<name>": { "ci": <id>, "staging": <id>, "production": <id> }` under `places` in
   `places.json`.
4. Run the checks above for the new place. `lune run tools/ci/build` builds every place and fails
   when `places.json` and the folders disagree, or a set-up experience lacks a place's id.

Code two places share goes in a folder outside `places/` (for example `shared/`), mounted into
each place's project with a relative `$path` (`"../../shared/..."`). Add that folder to the
`selene` and `stylua --check` commands.

VS Code's luau-lsp types one place at a time, set by `luau-lsp.sourcemap.generatorCommand` in
`.vscode/settings.json`. Change its place folder to work on another place.

## CI

`.github/workflows` runs the checks above for every place and every place's specs (through Open
Cloud, in the CI experience) on each pull request. **Merging to `main` publishes every place to
the staging experience**, and publishing a GitHub release publishes them to production.
`tools/ci/README.md` covers the setup and what each failure means.

## Project specifics

- Rojo is pinned in `rokit.toml` (7.7.1) and in the `rojo` dev dependency in `pesde.toml` (7.7.0,
  the newest on pesde's registry). Change both together.
- Rojo 7.7.x can crash `rojo serve` when a folder is deleted or a folder module becomes a file
  module. Check that `rojo serve` is still running after those changes, and restart it if not.
- Write `IconTint` in a `.meta.json` with its type, `"IconTint": { "Color3": [1, 0, 0] }`. Every
  Rojo version accepts that form; 7.6.1 rejects the short one.
- `Workspace` sets `$ignoreUnknownInstances`, so Rojo syncs `src/Workspace` but leaves anything
  else in the place's Workspace alone. Things built in Studio stay out of Git until they're saved
  as files.
- Each place's `src/ServerScriptService/Tests/Packages/default.project.json` mounts
  `test_packages/roblox_packages` at `Tests.Packages`. Keep it in place.
