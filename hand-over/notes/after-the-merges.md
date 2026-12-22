# Small points for after the merges

Collected by the main chat on 2026-12-22 from the joined game check (5ba91cd, 49d2d3a and d20cc27 in one place) and from two rounds of
reviewers. None of them holds up a merge. "Read" means found in the code and not played. Paths start
at `places/main/src/ServerScriptService/Modules/Systems/Gameplay/`.

## Driving (Coder A)

- Played: the Kettu hops 0.35 to 0.5 studs, sometimes more than 2, each time somebody gets out. The
  cure is in `for-coder-a.md`.
- Read: `MassBlock` holds an Attachment called `Centre`. The part system takes every Attachment on a
  car's PrimaryPart as a slot, so rename it or skip it once the Kettu carries parts.
- Read, for the pull request that joins the three systems on one car: `Rpm` is written by
  `EngineSharedService` and by `ChassisRunner`, `wheel_fl` is an Attachment for the parts and a
  Motor6D for `WheelRig`, and W, X and V are used by both the van and the Kettu (the van's context
  has priority 1500 and Sink on).

## Bolts (Coder B)

- Read, and confirmed twice: a passenger in the Kettu can't switch the view with V or the View
  button. When you add it, put View to the left of the passenger's "Get out" (78 x 72, at the top
  right), or it covers that button on a phone.
- Read: on a phone a quick second tap on "Get out" lands on View, which comes up in the same place
  0.1 seconds later. Half a second of pause for View after a seat is enough.
- Read: in Work mode the right trigger also presses the button under the pointer. `DrivingControls`
  has the fix (`UnbindActivate`).
- Read: the server still gives a wheel to a player who is just sitting down (`bodyOf` asks only
  whether they live). Both orders need a check, see `docs/specs/bolt-test.md:270`.
- `docs/specs/bolt-test.md:175` still says to write "connect the bolts". Once it is in main, the
  test is in the place itself.

## Cold engine (Coder C)

- Read: the van has the same right trigger fault, with "Get out", "View" and the Test panel button.
- Read: Shift + C also flips Roblox's shift lock for players who have it switched on.
- Read: in the van the seat buttons of other cars stay on, and pressing them does nothing.
- Read: "Get out" puts you on one fixed spot without looking for room. The Kettu's
  `standBeside.luau` does look.

## All three

- Read: a player who quits while seated finds Roblox's chat closed the next time, because Roblox
  keeps that as their own setting.
- Not played: two players in the newest version. It needs about 8 GB of free memory.

## Docs, one small pull request after pull request 4 is in

- The developer's answers in the specs: grip helper on for keys, all three tests feel good. Write
  "passed on the PC, phone still open".
- New rows from 36 on in `Questions to decide.md` for the open choices of the three specs.
- Lines that the tests have answered: 04:267, 04:270, 04:317, 04:319, 04:549, 04:754, 04:756, 06:733,
  06:851 and 01:393. Leave 04:557, which is still an open choice.
