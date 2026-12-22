# Save test: where it stands (Coder C, 22 December 2026)

https://github.com/Eimux420/cold-start/pull/13 (`tet`) is merged. Two are left, in the order to merge them:

1. https://github.com/Eimux420/cold-start/pull/11 `save-test`: the save rules, migrations, the fake cloud and
   the board. Ready since 19:12, at `e48f365`. Tried in Studio in Play with the mouse and with a finger on a
   simulated Galaxy A06, also the wrong presses. A review changed the rules behind the board after that try,
   and since then only the specs have run. The developer's words for the main chat: "connect the save test",
   port 34876. The sync server there runs and has the last version.
2. https://github.com/Eimux420/cold-start/pull/16 `profilestore`: ProfileStore 1.0.3 behind the same store.
   Ready since 19:14, at `da0a772`.
   It contains `save-test` and goes into `main`. Merge 11 first, and this one then shows only its own files.

## After pull request 16 is merged

`default.project.json` then points to a new folder, `roblox_server_packages`. In every checkout, Rojo
can't build and `rojo serve` stops until that folder is there. Run this once in each:

    bash tools/get-packages.sh

The `luau-lsp` check has a second `--ignore`. `CLAUDE.md` has the new line.

## For whoever builds the player data in Phase 1

- `SaveKeeper.new({ Store, Schema, OnLost, BeforeWrite })`, then `Open(key)`, `Write(key)`, `Close(key)`.
  `Open` gives the live save, and the game changes it in place. It gives nil and the words for the player
  when it can't.
- Call `Close` for every player who leaves, also when their save is still opening. It gives that up.
- `BeforeWrite(key, save)` runs right before every write. Copy the live positions of cars and items into
  the save there (file 04, section 9.3). It must not wait. After an error in it, the save is written all
  the same.
- `OnLost` means that another server has the save now, or that this one is closing. Send the player out.
- `RobloxStore.new({ Name = "..." })` is the real store. Requiring ProfileStore in Studio writes a key called
  `____PS` to the open place's data stores, so decide first what saves do in Studio. `FakeCloud` works there.
- A bad save stops every write of that player until the mistake is gone. A value Roblox can't store, such
  as a Vector3 on a part, counts as one. Nobody hears about it today except the server's log, and the same
  goes for writes that fail. The player should hear it.
- A field the rules don't know is saved as it is. So every new field needs its own rule in `SaveRules`.
- Every new part type, slot, extra value, kind of place (`at`), or changed `Default` needs a new schema and a
  test save, because an older server would refuse or drop it. `SaveSchema.luau` has the steps. The step for
  a changed `Default` writes the old one into every part that has none, or all of them jump to the new one.
- `SaveRules` turns down a part with an `at` it doesn't know. A new kind of place goes into its list.
- Every loaded save needs a real "deletion template" on Roblox's dashboard before launch. The pattern is
  `User_{UserId}` for both stores, the saves and `PreMigration`.

## ProfileStore 1.0.3, read in its source

- Issue 25 is true for us: a last write that fails once is lost when the player is back on the same server
  before the second try. `SaveKeeper:Open` waits for it.
- It waits about 45 seconds before it takes a save from a server that doesn't answer, so a loading screen
  has to be able to wait that long after a crash.
- `OnAfterSave` also fires when nothing was written, and doesn't say which write it was.
- It writes an empty profile over a key that holds something else.

## The board, seen in Studio

- It stands at (47.5, 0, -55.5) and faces the spawn, between the signs of the cold start test and of the
  driving test. x 33 to 62 and z -69 to -42 are taken.
- `user_mouse_input` counts y from below Roblox's top bar, so take 58 pixels off a `WorldToViewportPoint`.
  `WorldToScreenPoint` fits as it is, also for `VirtualInput` with `CoreUISafeInsets`.
- A `ClickDetector` needs the mouse on the button for a frame before the click. A click in the same frame
  as the first move does nothing. A tap needs no such wait.
- Near a big board, a phone doesn't show its top. Put the words people need right above the buttons.
