# Where everything stands

Written by the main chat on the laptop in the night to 23 December 2026, after Coder A, Coder B and the
model maker had saved everything and stopped. The pull requests on GitHub can be newer than this page,
so look there first: `gh pr list` in `cold-start`.

## In the game

`main` is at f11e249, and Cold Start Staging has the same version. In it: driving on four kinds of
ground, fitting parts with their bolts, the cold engine of the van, the save test, the save library
(loaded by nothing yet), the winter light, and the files of the first car models (not shown in the game
yet). The main chat played that version once after the merge.

Not tried by anybody: a real phone, a real gamepad, and two real players.

## What is not finished

| Work | Branch | How far | What is left |
| --- | --- | --- | --- |
| Getting out of a seat (Coder A) | `seat-exit`, pull request 20 | Finished at 5089de7, all checks green. Played joined with 19 on `main` | A line in a page, see below, then the developer's yes |
| Who works out the car's movement (Coder A) | `authority-test`, pull request 19 | Finished at 7629fb1, all checks green. Played joined with 20 on `main`, where the five checks and all 547 specs pass too | Two lines in a page, see below, then the developer's yes. Two real players, a cheap phone and a real gamepad stay open |
| Winter to summer with one button (Coder B) | `season-test`, pull request 12 | At 77486fc, a draft. Six clean turns in a row with one player and 7 robots, and the buttons and the list fit a phone screen | What `docs/specs/season-test.md` on the branch lists as open, a review of the code, joining it with 19, the developer's word on how summer and winter look, two real players, a cheap phone |
| The real car models in the bolt test (Coder B) | no branch yet | Not started. Coder B has read what each point needs | `notes/real-parts-in-the-bolt-test.md`, then `notes/kettu-models-handover.md`, "For Coder B" |
| The Kettu's body (model maker) | `kettu-body` | Built in grey at f0b8a76, checked by helpers | The developer's yes to the shape, then the paint. Nothing is uploaded |

The main chat played 19 and 20 joined, in one window with one player. Getting out worked in all four seats,
six times with new bodies beside the car, and ten times with real key presses, five of them with the delay
of a 4G connection. The driving keys were on exactly while the player sat at the wheel, in 12,252 of
12,252 frames. The car drove 180 studs and stopped, also over 4G, and the guard never took it from an
honest driver. A cheat that moved the car 200 studs at once was caught three times out of three and kept
57 to 78 studs of it. That is on purpose: up to 84 studs pass as a bad connection. With the player moved as
soon as `Sit` turned false, the car moved 6.32 studs, so the comment in `watchSeat.luau` is right.

Two pages need a few words before their merge. Only text changes, so nothing has to be played again, but the
five checks and CI run for the new commit:

- 20: a line about `Sit` in `docs/specs/chassis-test.md`, under "The car goes by the seat".
- 19: `docs/specs/authority-test.md`, lines 33 and 34, says that a sync server from the branch's folder has the
  patch of the module loader. A new folder doesn't have it. Say there that Git leaves the packages out, so the
  patch goes in once in each new folder and again after `tools/get-packages.sh`, with
  `git apply --directory="roblox_packages/.pesde/crusherfire_module-loader@4.0.1/module-loader" docs/specs/authority-test-loader.patch`.

Merge 19 before 12. Both change `VehicleClientService.luau`, `VehicleServerService.luau` and
`VehicleSharedService.luau`, in eight places at 7629fb1 and 61e45a0, and whoever comes second solves it
in their branch and plays the test again. 19 also puts a driven car back when the server moves it with
`PivotTo`, and the season test does that. `notes/joining-12-and-19.md` says what to do in each file.

## The chats to start on the PC

On 23 December, still on the laptop, the developer said yes to moving Coder A and Coder B ("Yes, get it
ready"), and wrote about the model maker: "and teh mooodle tell him to stop and  and start like on my pc
too". So once the PC is set up, start these three with `start_session`, on Opus 5.6. Each one's first
message says: read `CLAUDE.md`, then the notes named here
(`git show origin/move-to-pc:hand-over/notes/<file>`), then go on.

1. **The model maker.** Branch `kettu-body`, which exists already. Notes: `kettu-models-checkpoint.md`,
   `kettu-models-handover.md`, `kettu-models-next.md`. First thing: show the developer the picture of the
   grey body and ask whether the shape is right. Paint after a yes. Upload after a second yes.
2. **Coder B.** Branch `season-test` until pull request 12 is merged. Notes: `season-test-findings.md`.
   Then the real car models in the bolt test, on a new branch from `main`. Notes:
   `real-parts-in-the-bolt-test.md`, `bolt-test-findings.md`, and "For Coder B" in
   `kettu-models-handover.md`.
3. **Coder A.** What your check of 19 and 20 finds, on their own branches. Notes:
   `authority-test-findings.md`, `chassis-test-findings.md`. Then `van-body` of Phase 1, after the yes to
   the plan. With nothing to fix, start Coder A only then. How to play 19 and 20 by script:
   `authority-test-studio-scripts/how-to-use.md`.

Coder C had nothing left to do on the laptop. Start one for `phase-1-shared`, after the yes to the plan.

A new chat knows nothing of all this, so each first message also says:

- which worktree folder and which Rojo port are its own, and that `bash tools/get-packages.sh` and
  Roblox's types come first in a new folder;
- the developer's rules from `README.md`, all of them;
- to open its own Studio window with a new empty Baseplate (`open_place` with place id 95206881, Roblox's
  own template), and how many windows may be in Play at the same time on this PC;
- to commit and push after every step, and to write to you when a piece is finished or when it needs the
  developer.

## What the developer has to decide

One at a time, in this order:

1. The shape of the Kettu's grey body. The picture is
   `assets/models/pictures/Set 2, the body in grey.jpg` on the branch `kettu-body`.
2. A yes for each finished pull request, after the check.
3. The plan for Phase 1 with nine answers. They have it as a private page,
   https://claude.ai/artifact/QZbRkYg4jQQVWpdaoYK5A1, and have not answered yet.
4. Small: whether the car's brand name Nordia may stand on its back. It is one letter away from the name
   of a bank. The main chat would keep it.

## The nine answers the main chat recommends

None of them counts before the developer says yes. The reasons are in `phase-1/plan.md`.

1. The Kettu doesn't drive at the end of Phase 1. The developer drives the van.
2. Good pistons lie in the box MOTOR. Mirja sells the oil pump (140 D) and the head gasket (45 D) until
   Oskari opens. The letters come back once every day in the game.
3. The list under "What waits until later" on that page stays out of Phase 1.
4. A cheap Android phone is there before order 4.
5. The farm is gone at Stop in Studio. Real saves start at order 7, in the Roblox app.
6. The driver's device moves the car.
7. Automatic gears for everybody, and half a bar of warmth at the start.
8. A friend may ride on a box in the back of the van, and never gets a fine for it.
9. From rows 36 to 42 of `Questions to decide.md`: yes to "Loosen all" after three fits and to a short
   buzz when the engine starts, and the advice in the table for the other five.

## What comes next

1. Finish what the first table lists, with a check and a yes for each merge.
2. After the yes to the plan: a pull request `phase-1-plan`, text only. It puts `phase-1/plan.md` and the
   answers into `docs/game-design/`, and takes in the small points of `notes/after-the-five-merges.md`.
3. Then round 1 of the plan: `phase-1-shared` (Coder C) can start as soon as `phase-1-plan` is in.
   `van-body` (Coder A) waits for 19, 20 and 12, and `grey-map` (Coder B) waits for 12.
   `trial-place` is the main chat's own piece.
4. The version tag `phase-0`, once the developer has really played the three tests.
