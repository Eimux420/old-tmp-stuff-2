# ProfileStore

Branch `profilestore`, on top of `save-test`. It brings ProfileStore 1.0.3 into the project and puts it
behind the same `Store` as the save test's fake cloud. File 04, section 9.1 recommends it: it keeps a
save with one server at a time, tries again when Roblox's data stores fail, and writes a last time when
a server closes.

Nothing in the running game uses it yet. The player data of Phase 1 will be the first.

## The answer

It fits. A farm with all 55 parts goes out through ProfileStore's own code and comes back the same.
Everything `docs/specs/save-test.md` promises holds here too: old schemas, newer ones, bad saves, failed
loads, two servers, and the quick rejoin.

The specs use ProfileStore's mock store, which is the memory of the server they run on. No spec writes to
a real data store.

## The package

- It comes from Wally as `lm-loleris/profilestore`, by its own author, pinned to 1.0.3.
- pesde puts server packages into a folder of their own, `roblox_server_packages`. In the game they are
  under `ServerScriptService.Packages`, so players never get them.
- pesde can't run on this PC, so I wrote the entry in `pesde.lock` by hand. CI installs from it with
  `--locked`, and the file it gets is the same as the one I read before.
- `luau-lsp` and selene skip the new folder, as they do for the other packages. ProfileStore's own code
  has type errors in strict mode.

## What `RobloxStore` adds

ProfileStore does most of the work. Four things it leaves to us:

- **When the last write is through.** ProfileStore says that a write is through, but not which one, and
  it says so even when it wrote nothing. So every write carries a stamp in the key's metadata, with the
  session and a number. `SaveKeeper` needs this to wait before a quick rejoin.
- **A key that holds something else.** ProfileStore writes an empty profile over it. That would look like
  a new player, and they would start again with nothing. Here it counts as a load that failed, now and
  every time after. One gap is left, in the moment between ProfileStore's empty profile and our mark. If
  the server dies or closes just then, or the player leaves, the next server sees a new player. What was
  there before is then only in Roblox's own history of the key, which goes back 30 days.
- **The original of a migrated save.** It goes into a second store called `PreMigration`, under the same
  key.
- **A player who leaves while their save is opening.** ProfileStore is told, and stops trying. Otherwise it
  could take the save away from the next server they join. Its mock store ignores this, so the specs hand
  it on themselves.

It also sets the write every minute, where ProfileStore's own setting is every five.

## Never in Studio

As soon as Studio requires ProfileStore, it writes a key called `____PS` to the open place's real data
stores, to find out whether it may use them. That happens with the mock store too. So its specs are
skipped in Studio and run in CI. Before Phase 1 lets the game use `RobloxStore`, somebody has to decide
what saves do in Studio. My advice is `FakeCloud` there: no test can then harm a real save, and the
experience's API settings can stay as they are.

## Quick rejoin, on the real code

Two specs show issue 25 on ProfileStore 1.0.3 itself. Without the wait, the last write is lost. With
`SaveKeeper`, it isn't. When a later version fixes this, the first of the two specs fails, and that is
the sign to take the fault out of `FakeCloud` as well.

## What Phase 1 still has to do

`live-save` did the first one (docs/specs/live-save.md). The second one stays a rule.

- Tell the player when saving stops working. A write that fails only gives a line in the server's log
  today. `ProfileStore.OnError` says which key it was. The game goes on, and what the player does is only
  saved once a later write gets through.
- Never delete or edit a save by hand while its player is in the game. All further writes of that server
  fail, and the player isn't told.

## Not checked

- Roblox's real data stores: two real servers with one save, a server that closes, a real outage, and how
  long a load takes. That needs a published place with saves in it. File 04 plans it for Phase 1.
- What happens above 1 MB on the real store. The rules stop a save before that.
