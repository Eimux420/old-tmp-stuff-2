# Where we stopped on 2026-12-22, about 13:15

The developer turned the PC off. Their words: "Yes, merge all three" and "ok finish at the ckenpoint
because i am turinin my pc off an tell others". Nobody starts again before the developer or the main
chat writes.

## What is in main

`4a2c4b4` holds all three tests, merged on the developer's word: pull request 6 (driving) at 8d19f29,
5 (cold engine) at 49d2d3a and 7 (bolts) at d20cc27. The tree is the same as the one the main chat
played. The hop when somebody gets out is gone: six exits from all four seats, 0.00 studs.

Roblox has it as the new version of Cold Start Staging (GitHub run 51041587154, second try, all green).
The first try was cancelled, because three merges in a row cancel each other's specs. So wait for
"Publish to staging" between two merges.

Because the tests are in the real place now, nobody has to write "connect the driving", "connect the
bolts" or "connect the engine" any more, and the coders' own sync servers are not needed for the
developer.

## Who goes on with what

Everybody first brings their branch up to date from origin/main.

- Main chat: open Cold Start Staging again for the developer, press Play with nothing connected, look
  that all three tests are there. Then ask what the developer wants to change.
- Coder A, first: once, after a run WITHOUT the hop fix had thrown the car over, the player sat at the
  wheel but the driving was off on their device. The cause is unknown (end of `chassis-test-findings.md`).
  Throw the car over with the fix in, sit down again, and look whether the driving comes on.
- Coder A, then: open the pull request for `place-settings` (76aa817). The developer decides about merging.
  After that `authority-test`.
- Coder B: the points under "Bolts" in `after-the-merges.md`, on a new branch from main. Then the test
  with two players, once about 8 GB of memory are free and no other Studio window is open.
- Coder C: `save-test`. The branch has no commit yet. The brief is in its chat, its notes are in
  `save-test-findings.md`.
- Model maker: `kettu-models-1` at f3c7cbf is only on the PC. What is left is in
  `kettu-models-checkpoint.md`.
- Anyone: the docs points in `after-the-merges.md`, after pull request 4 (summer plan), which still
  waits for the developer.
