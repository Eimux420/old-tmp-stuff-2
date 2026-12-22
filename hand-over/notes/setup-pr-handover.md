# Setup pull request: hand-over

Written by the side session that built Phase 0, order 1, on 21 December 2026.

## Where it is

- Pull request: https://github.com/Eimux420/cold-start/pull/2 (branch `setup`, open, CI green).
  The developer merges it after playing it in Studio. Merging publishes to Cold Start Staging.
- What was agreed: `docs/specs/setup.md`. The developer's 13 answers:
  `docs/game-design/Questions to decide.md` (they win over the plan files).

## What the order 2 coders build on

- A remote is one entry in `Shared/Remotes.luau`, with its arguments, its limit per second and
  its burst (twice the limit, at least 1). Server: `NetServerService:On(name, handler)` in Init
  or Start, one handler per remote; `:Send` / `:SendAll` for the 4 server remotes. Client:
  `NetClientService:Fire(name, ...)`, and `:Listen(name, handler)`, which returns a stop
  function. Every listener hears every message, also ones that came before it listened, as long
  as it was listening when the remote arrived (register listeners in Init). Clients load their
  systems only after the server's (`WAIT_FOR_SERVER`). Net checks only kind and size; each
  handler still checks range, permission and distance.
- A repeating loop: `SchedulerSharedService:Every(name, hz, step)`. A step never yields; put waits
  in `task.spawn`. It runs on Heartbeat only, so the chassis test needs PreSimulation itself.
- Data: `Parts.TypeList` / `Parts.SlotList` to loop, `Parts.Types[id]` / `Parts.Slots[id]` to look
  up (nil when missing). Same for `Prices.List` / `Prices.Items`, `Jobs.List` / `Jobs.ById`.
  Part type ids, slot ids and extra value keys never change once a farm saves them.
- Numbers only one test uses (grip, engine model, cold start, tool speeds) stay in that test.

## How it was tried

- Specs in Studio (place Cold Start Staging, Edit mode, through the MCP): 16 files, 114 passed.
- Play test: Output shows `[Cold Start] Data OK: 55 Kettu parts, 200 bolts, 21 upgrades,
  30 remotes, 100 prices, 9 jobs`; the server makes 30 remotes (2 unreliable); the client sees
  all 30 and loads after the server; NetRouter, NetServerService and the data check stay off the
  client. No Cold Start errors.
  (Errors from the developer's own plugins, Atmos and Animation Spoofer, show in Output too.)
- The five checks in CLAUDE.md and `lune run tools/ci/build` pass. CI: 16 suites, 114 tests.
- Reviews: roblox-reviewer and the two-axis code review found nothing critical or high; the rest
  was fixed. A second roblox-reviewer pass on the rewritten Net code found four medium points,
  all fixed in commit 31c8602: the server allows 1 s of network delay in its buckets; one client
  connection per server remote passes early messages to every listener (Roblox gives them to the
  first connection only, checked in Studio); clients wait for the server to load; a spec guards
  against half surrogate pairs in text. The client logic is now the pure `NetClientRouter`.

## Studio

The developer's Cold Start Staging place in Studio holds the `setup` code, synced by Rojo and not
saved. It must not be published from Studio; merging publishes staging.

## Still open

In `docs/specs/setup.md`: 2 questions for the developer (a lower kick line for fast remotes;
slow limits such as Unstuck's 1 per 60 s as visible cooldowns), 9 design-file mismatches, and
notes for later pull requests (Dev allowlist first, SetText filtering, handler races, Fx size,
chassis on PreSimulation, the save pull request's open points, freezing shared data).

The summer design chat the developer asked for (answer 3) has not started.
