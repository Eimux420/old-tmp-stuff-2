# Save test

Branch `save-test`. One of the small tests of Phase 0 (file 05, section 8). The question it answers:
does a farm with 55 part records save and load back exactly, with schemas and test saves?

You stand in front of a board to the right of the van. It has a tile for each of the Kettu's 55 parts
and three big buttons. SAVE keeps the farm as it is. MIX UP gives every part another condition, and new
random values for its place, bolts and all the rest. All tiles turn red. LOAD throws that server away,
opens the save on a new one, and the board counts how many of the 55 parts are the same again.

![After MIX UP every tile is red, after LOAD every tile is green](save-test-board.jpg)

## The answer

Yes. All 55 parts come back the same, field by field, also after a hundred saves in a row.

| What was asked | What happens |
|---|---|
| A farm with all 55 parts goes out and comes back | Equal in every field, as a table and as JSON text. One farm takes 4.5 to 4.8 KB, about 85 characters a part. File 04 guessed 5 KB |
| A save from an older schema | Comes up one schema at a time. Its original is put away first |
| A save from a newer schema | Stays as it is. The player reads "The game was just updated. Please rejoin to get your farm." |
| A bad save | Is not written. The last good one stays |
| A load that fails | Never gives a farm. The player reads "Your save could not load, please rejoin." |
| Two servers with one save | The second one asks, the first one writes a last time and lets go. Only then does the second one get it |

What I would change in the real one:

- A mistake in a save stops every write until the mistake is gone. The player plays on, and nothing is
  saved. The game should then tell the player, and us. This test only writes it to the server's log.
- When a server crashes, the next server waits about 45 seconds before it takes the save. The loading
  screen has to be able to wait that long.

This test keeps everything in memory. It never touches Roblox's data stores. The pull request after
this one puts ProfileStore behind the same code.

## What a save looks like

One key holds one player: `schema`, `player`, and `farms` with `main`, and later `hardcore` beside it. A
farm has the part records and vehicle records of `Shared/Types`. Since `phase-1-shared`, each system has a
drawer of its own in `player` or in a farm, and cash is in the player's drawer `money`
(`docs/specs/phase-1-shared.md`).

These stop a save from being written (file 04, sections 6 and 9.5):

- cash that is below zero or not a number
- no schema, or no main farm
- two parts or two vehicles with one id, or one without an id
- a part type that doesn't exist, a condition outside 0 to 100, bolts that are not steps from 0 to 8, or a
  quality other than 0, 1 or 2
- a part without a place we know, or one on the ground without a position
- an extra value that `PartValues` turns down, on a part or on a vehicle
- a value Roblox can't store, such as a Vector3 somebody put on a part. Roblox would refuse every write of
  the whole save and not say why. Our log says where the value is
- more than 1,000,000 characters

The stored copy is made small. Numbers in the records get two decimals. Quality 1 and extra values that
are as in a new part are left out. The farm in the game keeps all its decimals.

These are put right when a save loads, each with a line in the server's log:

- The second part with an id that is there twice is taken out. The first one stays.
- An extra value outside its range moves to the nearest end of it, on a part and on a vehicle. One that
  doesn't belong there goes away, and counts as new. So we can make a range smaller later, and old farms
  still load.

## A new schema

`SaveSchema` holds the number of the newest schema and one step for each older one. A migration works on
a copy, so a step that breaks halfway changes nothing. Before a migrated save is handed out, its
original is put away under the same key in a store of its own, "PreMigration". When that fails, the
save doesn't open.

A change needs a new schema when an older server could not read the result, because old and new servers
run side by side during an update. That is every new shape, part type, slot, kind of place and extra
value, and every new `Default` of an extra value, because a save leaves those out.

For a new part type or slot the step is empty. For another `Default` it is not: it writes the old one
into every part that has none. Say a new battery goes from 80% to 100%. Without that step, every battery
that was saved at 80% would come back full.

`Tests/Fixtures/Saves` has a test save for each schema the game has had. Today that is one. The specs
bring each of them up to the newest schema, and fail when a schema has no test save. The steps
themselves are tried on a made-up history of four schemas (`OldSaves`): a renamed part type, `farm` and
`money` that became `farms.main` and `cash`, and a part type that went away and was paid back.

## The quick rejoin

A player leaves, and the last write fails, because Roblox's data stores are busy. The server tries it
again. One second later the player is back on the same server. ProfileStore 1.0.3 then gives out the
save from before the last write, and drops the last write for good. Someone reported this as
[issue 25](https://github.com/MadStudioRoblox/ProfileStore/issues/25). I read the source of 1.0.3, and
it is true for us. When the first try goes through, nothing is lost.

Our own code gets around it. `SaveKeeper:Open` waits until this server's own last write of that save is
through, and only then asks the store. When all of that takes more than two minutes, the player is asked
to rejoin, and the write goes on. `FakeCloud` has the same fault built in, so the specs show both: the
loss without the wait, and no loss with it.

A player can also leave while their save is still opening. `Close` gives that opening up. Otherwise this
server could take the save away from the next one they join, and that one would send them out.

One loss stays. When the player rejoins another server while the last write is stuck, that server takes
the save after about 45 seconds, and what the last write held is gone. That is the price for never
having two servers write one save.

## What I picked, and why

| Choice | Why |
|---|---|
| `farms.main` beside `farms.hardcore` | File 04 writes `farm` in section 9.4 and `farms.hardcore` in 9.6. With both under `farms`, one piece of code goes through all of them |
| No `Reconcile()` after the steps, though file 04, section 9.4 has it | It fills every hole with the save of a new player. A save that lost its farm would get an empty one, and nobody would notice. Here a step adds each new field, and a save with a hole is refused |
| A player has one original, and the next migration replaces it | File 04, section 9.1 wants the pattern `User_{UserId}` for every store, because Roblox deletes a player's data by such patterns. With the schema in the key, every schema would need its own pattern. Roblox keeps the replaced one for 30 more days |
| A part of an unknown type stops the load | Taking it out would lose it without a word. Once a type has a step, it is turned into another one or paid back |
| The first part with an id stays, the second goes | Two parts with one id come from a copy, and the list keeps its order |
| A bad save is skipped, and nothing is repaired by itself while playing | A repair would hide the mistake, and it could be the wrong one |
| An error inside the check also counts as a bad save | The check can't have words for every mistake |
| A field the rules don't know is saved as it is | Refusing it would stop the whole save, and one forgotten rule could cost a player an evening |
| An opening gives up after two minutes | ProfileStore tries that long by itself, and taking over from a crashed server needs 45 seconds of it |
| The keys in a save are short words such as `farms` and `cash`, and one or two letters in the records | There is one `cash`, and hundreds of records |
| The time when `te` was set is called `tet` and comes from `os.time()` | It is the same clock on every server. It went into the shared data with https://github.com/Eimux420/cold-start/pull/13 |

## How it is built

```
Core/SaveSystem/
├── SystemPackage/
│   ├── SaveTypes     the shape of a save, and what a store has to offer
│   ├── SaveRules     what stops a save, the small copy, what is put right
│   ├── Migration     brings a save up, one schema at a time
│   ├── SaveKeeper    opens, writes and closes saves on one server
│   └── FakeCloud     a data store in memory, with many servers on it
└── Implementation/
    ├── SaveSchema    the game's own schema and steps
    └── _SaveTest     the board, the made-up farm, and what its buttons do
```

The specs and the board use the same `SaveKeeper` as the real game will. Only the store behind it
changes.

The game changes the save that `Open` gives in place. The store asks for a checked copy right before
every write, so nobody has to remember to save. `BeforeWrite` runs just before that. There the game can
copy in what only the world knows, such as where the cars stand (file 04, section 9.3). An error in it
doesn't stop the save.

## What the specs check

- The farm: all 55 slots, every kind of place, 100 saves in a row, JSON text and back, every condition
  from 0 to 100 in steps of 0.01.
- Each mistake in the list above, one by one, and that the last good save stays.
- Each older schema, a newer one, a broken schema number, a missing step, a step that breaks.
- Eight kinds of broken text in the store, a store that is down, and an original that can't be put away.
- Two servers: taking over, a crash, a last write that is stuck, and the quick rejoin.
- A player who leaves while their save is still opening.
- The board: 20 rounds of save, mix up and load without it, and once that it gets built with its 55
  tiles and three buttons.

## What I tried in Studio

In Play, in an empty place of my own, on 22 December.

| Tried | With | What happened |
|---|---|---|
| LOAD before the first SAVE | mouse, finger | "Nothing is saved yet. Press SAVE first." |
| MIX UP before the first SAVE | mouse | The parts change, and the board asks for SAVE |
| SAVE, MIX UP, LOAD | mouse, finger | All green, all red, all green again. "55 of 55 parts are the same again." |
| SAVE two and three times quickly | mouse, finger | One save, or the same save again |
| MIX UP right after LOAD, while it still works | finger | It is ignored. 55 of 55 |
| LOAD right after MIX UP, while it still works | mouse | It is ignored. The board asks for LOAD, and the next press works |
| Going away after MIX UP | mouse | From 47 studs away nothing happens. From 27 studs away LOAD brings all 55 back |
| Walking from the spawn to the board | finger | About 3 seconds. One finger turns the view, then holds the stick |
| Turning the view with a finger that starts on a button | finger | Nothing gets pressed |

The finger was a simulated one on Studio's Galaxy A06. Every module started, on the server and on the
client, and neither log had an error.

What I changed after seeing it:

- The words with the result are right above the buttons now. They were at the top, and close to the
  board a phone doesn't show the top.
- The board stands further to the right, because the sign of the cold start test covered its corner.
- The tiles say "Lost, 73.85%". "73.85% lost" sounded as if most of the part was gone.

After these changes I did SAVE, MIX UP and LOAD again. The other rows of the table are from before them.
Later that evening a review changed the rules and `SaveKeeper` once more. Since then only the specs have
run, in Roblox's own engine. They also do 20 rounds of the board's three buttons.

![The board on a simulated Galaxy A06, seen from where you press](save-test-phone.jpg)

The picture is from before the tiles got their new words.

Not tried: two players at the board together, and a real data store.

## Still needs a real phone

- Whether you can read the words above the buttons from where you stop.
- Whether a real thumb hits the buttons from there.

## Not in this pull request

These come with the real player data in Phase 1: joining and leaving players, the kick, closing servers,
the write every minute, extra saves after a purchase, the switch that stops all writes, and going back
to an older version of a save.
