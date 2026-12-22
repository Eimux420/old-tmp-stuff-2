# Where everything stands

Written by the main chat on the laptop on 23 December 2026 at 00:10, while Coder A and Coder B were
still working. The pull requests on GitHub are newer than this page, so look there first:
`gh pr list` in `cold-start`.

## In the game

`main` is at f11e249, and Cold Start Staging has the same version. In it: driving on four kinds of
ground, fitting parts with their bolts, the cold engine of the van, the save test, the save library
(loaded by nothing yet), the winter light, and the files of the first car models (not shown in the game
yet). The main chat played that version once after the merge.

Not tried by anybody: a real phone, a real gamepad, and two real players.

## What is not finished

| Work | Branch | How far | What is left |
| --- | --- | --- | --- |
| Getting out of a seat (Coder A) | `seat-exit`, pull request 20 | Ready at 5089de7 | The main chat's check, then the developer's yes |
| Who works out the car's movement (Coder A) | `authority-test`, pull request 19 | Ready at 7629fb1 | The same. It joins with 20 without a clash |
| Winter to summer with one button (Coder B) | `season-test`, pull request 12, draft | The turn runs, at 61e45a0. The last measuring run was going on | Its numbers, a picture for the developer, one review, then out of draft |
| The real car models in the bolt test (Coder B) | no branch yet | Not started | `notes/kettu-models-handover.md`, "For Coder B" |
| The Kettu's body (model maker) | `kettu-body` | Built in grey at f0b8a76, checked by helpers | The developer's yes to the shape, then the paint. Nothing is uploaded |

Merge 19 before 12. Both change `VehicleClientService.luau`, `VehicleServerService.luau` and
`VehicleSharedService.luau`, in eight places at 7629fb1 and 61e45a0, and whoever comes second solves it
in their branch and plays the test again. 19 also puts a driven car back when the server moves it with `PivotTo`, and the
season test does that.

At 00:10 three files of the season test were only on the laptop: `docs/specs/season-test.md`,
`docs/specs/season-test-seasons.jpg` and a change in `docs/game-design/Questions to decide.md`. If
`git ls-tree origin/season-test docs/specs/season-test.md` prints nothing, ask the developer to write
"commit and push everything" to the chat of Coder B on the laptop, before you start a new Coder B.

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
   Then the real car models in the bolt test, on a new branch from `main`. Notes: `bolt-test-findings.md`,
   and "For Coder B" in `kettu-models-handover.md`.
3. **Coder A.** What your check of 19 and 20 finds, on their own branches. Notes:
   `authority-test-findings.md`, `chassis-test-findings.md`. Then `van-body` of Phase 1, after the yes to
   the plan. With nothing to fix, start Coder A only then.

Coder C had nothing left to do on the laptop. Start one for `phase-1-shared`, after the yes to the plan.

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
