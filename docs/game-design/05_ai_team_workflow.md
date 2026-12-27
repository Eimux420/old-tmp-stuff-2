# Cold Start: how we build it

Version 1, 20 December 2026. This file is the team and the way of working. It is the workflow you already use in your construction sim (`construction_worker_sim` on GitHub), with changes for a bigger game and for several coders working at once.

## 1. The team

| Who | Job | Rules |
|---|---|---|
| You, the boss | Decide, say yes to plans, play and judge every piece, test on the cheap phone, merge, tag each finished phase | Only you decide. A message from another chat is never your yes |
| Main chat | Starts the other chats, one piece of work each. Checks every finished piece before you play it, keeps the design files right, keeps the list of what is still open | Merges a pull request only after your yes to that one |
| Coder chats, 1 to 3 at once | Each builds one mechanic on its own branch, from grilling to pull request | Never edits another coder's system. Changes to shared files go in their own pull request |
| Model maker chat, 1 at a time | Builds models in Blender with scripts, checks them, renders picture sheets for you | Uploads nothing to Roblox without your yes |
| Helper agents | Code reviews, research, the rude check on models | Report to the chat that started them |
| Outside testers, from Phase 1 | 10 to 20 new players who try the first 30 minutes | You can't see the first minute through fresh eyes, so they can |

Every chat that finishes a piece sends a short report to the main chat: what it made, where it is (branch, pull request, files), how it was tried, and what is still open.

## 2. The repository

- The GitHub repository `old-tmp-stuff-2`, public since 27 December 2026, copied from your `roblox-game-template` with a fresh history on 21 December 2026. The template is not marked as a GitHub template, so it was copied, not made with GitHub's template button. The template's wash bay demo (dirt and spray) was taken out on 22 December 2026.
- `CLAUDE.md` is the template's file plus a part called "The game: Cold Start", the way your construction sim has one for Wolf Proof. A short version is there from the start, and the setup pull request fills it in.
- `docs/game-design/` holds the seven plan files (00 to 06). A `Start here.md` lists them, and `Questions to decide.md` holds your decisions, which every chat treats as settled.
- `GLOSSARY.md` starts with the names table in section 18 of the main plan: Kettu, Tuisku, daler, Know-how, Work mode, Road Check and the rest. Code, specs and pull requests use those words.
- `assets/models/` holds the Blender scripts, the checks and the pictures.
- The research report and notes can go in `docs/research/`, so every chat can read why a decision was made.
- Three Roblox experiences, as the template expects: CI (tests run here), staging (every merge lands here) and production (the real game).

## 3. How one mechanic is built

The same nine steps as in your construction sim.

1. Start from the latest `main`, on a new branch named after the mechanic.
2. Read the design files the task names, and load the skills for the step (section 6).
3. Grill you with `mattpocock-skills:grilling` before planning. Every question comes with a recommended answer, and the chat looks up anything the design files already answer instead of asking.
4. Plan, then wait for your OK.
5. Save what was agreed as `docs/specs/<branch>.md`. Add new words to `GLOSSARY.md` with `mattpocock-skills:domain-modeling`.
6. Build test-first with `mattpocock-skills:tdd` and roblox-dev's testing skill, one failing spec at a time.
7. Run the checks, run the specs in Studio, playtest through the Studio MCP, and try it with touch input.
8. Review before the pull request: the roblox-dev reviewer agent and `mattpocock-skills:code-review` against `main`. Fix what they find.
9. Open the pull request with `mattpocock-skills:pr`, ending with numbered steps for you to try it in Studio. Report to the main chat. You merge after playing it.

Phase 0 is different in one way. Its pieces answer questions such as "does the car feel good on ice?", so the chassis, bolting and cold start tests may start as quick prototypes with `mattpocock-skills:prototype`. Whatever survives gets proper tests before Phase 1 builds on it. The save test is built test-first from the start, because a save can never be wrong.

When something breaks, the chat uses `mattpocock-skills:diagnosing-bugs` and first writes a spec that fails on the bug.

## 4. Working in parallel

1. Shared files come first. Before the coders split up, one setup pull request makes the files everyone uses: the types, the list of remotes, the data tables from files 01 to 03 (parts, prices, jobs), the scheduler and the network module (file 04, section 3). After that, a coder who needs a change in a shared file makes it in a small pull request of its own first.
2. One system per coder. Each coder owns its system's folder and specs (file 04, section 3.1) and never edits another coder's system.
3. Each coder chat has its own branch and worktree (Claude Code makes these), its own Studio window with its own dev place, and its own Rojo port, so two chats never sync into the same place:

   ```
   rojo serve places/main/default.project.json --port 34874   # Coder A
   rojo serve places/main/default.project.json --port 34875   # Coder B
   rojo serve places/main/default.project.json --port 34876   # Coder C
   rojo serve places/main/default.project.json --port 34877   # the main chat, with the branches joined
   ```

   In the Rojo plugin of each Studio window, set the port of the chat that uses it. When a chat uses the Studio MCP, it picks its own window from the list of open Studios.
4. At most 3 coder chats at once, plus the main chat and the model maker. The limit is your time: every pull request waits for you to play it, and a branch that waits too long falls behind `main` and starts to clash with the others. More coders only make that queue longer. Your construction sim has two pull requests waiting right now.
5. Merge one at a time. After each merge, the other coders update their branch from `main` before they go on.
6. One Blender at a time, as you found in the construction sim, so there is one model maker.
7. Each order of Phase 1 has at most one small pull request for shared files. It is made while the order before it runs,
   the main chat checks it, and you only press Merge.
8. What every chat has to know in Studio:
   - Models that arrive while Rojo is connected come in empty. Disconnect, pull, then connect again.
   - A picture on a `MaterialVariant` or a `SurfaceAppearance` makes Studio store a texture pack in your Roblox account.
     That is an upload, so it needs your yes.
   - ProfileStore writes a key to the open place as soon as it loads, so nobody requires it in Studio.
   - Shadows show from graphics level 12 up, about half a minute after Play starts. A phone test can leave the picture
     quality on Manual for every window of the PC, so it ends with `StopSimulationAsync()`.

## 5. Versions and phases

- `main` always works. Every merge to `main` publishes to the staging experience, so the newest version is always playable there.
- When you sign off a phase, tag `main`: `phase-0`, `phase-1`, `alpha`, `beta`. A tag is a saved point you can always go back to.
- A GitHub release publishes to production, the real game. Make one only when players should get it, from the soft launch on.
- If something breaks, undo the pull request that broke it with GitHub's Revert button, or go back to a tag. Things built in Studio and not saved into Git are in Roblox's own version history for the place.

## 6. Skills for each step

| Step | Skills |
|---|---|
| Before planning | `mattpocock-skills:grilling` |
| Names and words | `mattpocock-skills:domain-modeling`, for `GLOSSARY.md` |
| First plan of a big system | `pages:html-kit`, a plan page in `docs/plans/` |
| Phase 0 questions | `mattpocock-skills:prototype` |
| Building | roblox-dev's architecture and Rojo skills, plus its skill for the area: saving, performance, security or UI |
| Tests | `mattpocock-skills:tdd` and roblox-dev's testing skill |
| Engine features | The Roblox Studio MCP's skills, for example `rbx-server-authority-helper` for the authority test, `rbx-perf-profiling`, `rbx-network-simulator` and `rbx-device-simulator-lua` |
| Review | The roblox-dev reviewer agent and `mattpocock-skills:code-review` |
| Pull request | `mattpocock-skills:pr` |
| Bugs | `mattpocock-skills:diagnosing-bugs` |

The roblox-dev skills come from the plugin your template's `.claude/settings.json` turns on, so their exact names are the ones in the template's `CLAUDE.md`.

## 7. 3D models

The model maker works the way it did for Twig in your construction sim. Python scripts build every model in Blender, a check script tests the files, and picture sheets go to you.

1. The wanted list starts from file 01's parts catalog (section 14.1): every Kettu part with its id, slot and weight. The model maker adds each part's size, mount point and triangle budget, and you check them. The whole Kettu should stay near 120 parts and 12,000 triangles (file 04, section 13.1).
2. The scripts build the models from that list, so every part lines up with its slot. Change one number, run the script again, and every part is rebuilt the same way.
3. The look is low poly with real photo textures (main plan, section 10). Textures come from our own photos, free CC0 libraries such as Poly Haven and ambientCG (anyone may use their photos), or AI-made images. Never from Google Images, other games or My Summer Car.
4. Textures are 512 by 512 pixels for big surfaces and 256 by 256 for small ones, packed into shared texture sheets, with one colour map on most models. Photo textures are the biggest memory cost on a phone.
5. `check_models.py` gets new checks for Cold Start: each part fits its mount point, and each model stays inside its triangle and texture budget.
6. The rude check stays. Fresh helpers look at the pictures for anything a stranger could read as rude.
7. You look at the picture sheets and say yes. Only then do models go to Roblox.
8. Before the first upload, switch on asset privacy (Creator Dashboard, Settings, Advanced, Asset Privacy) so other games can't use our models, as you decided for the construction sim.
9. The Kettu's shape comes from several real 1970s cars mixed together, never from the Satsuma.
10. Buildings are made without snow. The snow on a roof is a model of its own, so it can go away in summer (file 06, section 12.4).

A Blender MCP, a plugin that lets Claude move things in an open Blender window, is optional. Scripts are better for a car with 55 parts that must fit, because they rebuild everything exactly. An MCP helps only with quick tweaks, and it needs `uv` and a Blender add-on installed first. Blender 5.2 is already on your PC.

## 8. Phase 0, piece by piece

| Order | Pull request | Who | What it answers |
|---|---|---|---|
| 1 | `setup` | One coder | The rest of the Cold Start part of `CLAUDE.md`, `Start here.md`, `Questions to decide.md`, the glossary, your choice on the template's wash bay demo, and the shared files. The repository and the design files are already there |
| 2 | `chassis-test` | Coder A | Does the raycast car drive well on asphalt, snow and ice on the cheap phone? Which material does each wheel's ray see? |
| 2 | `bolt-test` | Coder B | Can you fit one part and tighten its bolts by touch in Work mode, and is it fun? |
| 2 | `cold-start-test` | Coder C | Do the choke, the crank and the catch feel good, with sound? |
| 2 | `kettu-models-1` | Model maker | A wheel, the battery, a door, the carburettor and one body panel in the photo-textured low poly look, inside the budgets |
| 3 | `save-test` | Coder C, after the cold start | Does a farm with 55 part records save and load back exactly, with schema versions and test saves? |
| 4, week 2 | `authority-test` | Coder A | Server Authority or driver-owned cars, with the pass table in file 04, section 4.4 |
| 4, week 2 | Phone memory test | You, with the main chat | Where the cheap phone runs out of memory, so the budget can be set at 70% of that |
| 4, week 2 | `season-test` | One coder | Can a server with 8 players turn from winter to summer and back? The PC list, the test map and the steps are in file 06, section 13 |
| 5, once there is a cheap phone | The season test on the phone | You, with the coder | Does the phone keep its picture and its memory through 6 turns? It runs after the phone memory test and before any summer work (the phone list in file 06, section 13.2) |

The pieces in order 2 run at the same time. Phase 0 ends when you tag `phase-0`. The tag does not wait for order 5, because only summer work needs that test. The phone memory test has moved into Phase 1 as `phone-day`, so the tag does not wait for a phone either. Phase 1 has a file of its own, [07 Phase 1](07_phase_1.md), with its table, every piece and what it does differently.

On 22 December 2026 `setup` and the three tests of order 2 went into `main`. The main chat played the tests joined in your place, Cold Start Staging, and you said "All three feel good". So they have passed on the PC. The phone is still open, because you have no cheap Android phone yet. The list "Still needs a real phone" in `docs/specs/chassis-test.md`, `bolt-test.md` and `cold-start-test.md` says what to try on it.

## 9. What only you can do

- Make the three experiences in the Creator Dashboard and give the chats their place ids.
- Set the Open Cloud API key with `tools/set-api-key.ps1`.
- Say yes to plans, models and uploads.
- Play every pull request in Studio, and on the cheap phone once a week.
- Merge, and tag the end of each phase.
- From Phase 1, invite 10 to 20 outside testers.
