---
status: everything in the main plan is decided; the season details wait for the summer design chat
updated: 2026-12-22
---
# Questions to decide

Your answers to the questions in the plan files. Every chat treats them as settled. Where an
answer here differs from a plan file, this file wins.

## Decided on 21 December 2026

| # | Question | Answer |
|---|---|---|
| 1 | Is Cold Start a good name? | yes, keep it. No Roblox experience uses it; a small indie game on PC, Switch and Android does |
| 2 | Winter only, or summer from the start? | summer too, from the start. The year turns on every server: all players on a server share one season |
| 3 | When is summer planned? | now, beside Phase 0, because Phase 0 tests the risky parts and they are the same in summer. A separate design chat writes the summer plan, and you check it before Phase 1 starts |
| 4 | How many hours a week can you play and test? | more than 10, so up to 3 coder chats work at once |
| 5 | Hardcore mode at launch? | no, two weeks after launch, as the main plan says |
| 6 | 8 players per server? | yes |
| 7 | Do you want to change one of the big decisions (main plan, section 1)? | only the camera, number 6. The answer is the next row |
| 8 | Which camera? | first person by default, with third person one tap away. In cars, the driver's-seat view by default. Work mode keeps its close camera |
| 9 | What happens to the template's wash bay demo (dirt and spray)? | take it out, so the project starts empty (changed on 22 December 2026; before that, keep it for now). It came from an older game of yours, Night Shift Car Wash, and `roblox-game-template` still has it. The summer design chat is planning how dirt and washing come back as a small feature |
| 10 | Should Studio print a line that the game's data loaded? | yes, in Studio only, never on live servers |
| 11 | A test of the season change in Phase 0? | yes, in week 2: a test map changes season with 8 players on the cheap phone. The summer design chat writes what counts as a pass |
| 12 | Which data goes into the setup pull request? | the winter parts, prices and jobs from files 01 to 03. Summer ones come later in a small pull request. Numbers only one Phase 0 test uses (grip, the engine, the cold start, tool speeds) stay with that test |
| 13 | Who asks the season details? | the summer design chat. This file only records that the year turns |

## Decided before

| Date | Question | Answer |
|---|---|---|
| 20 December 2026 | How does the game look? | low-poly models with real photo textures, kept small for phones (main plan, section 10) |
| 21 December 2026 | Where does the code live? | in the private GitHub repository `cold-start`, copied from your `roblox-game-template` with a fresh history |
| 21 December 2026 | Keep Windows Smart App Control on, though it blocks `pesde`? | yes. `bash tools/get-packages.sh` copies in the packages CI installed instead (`CLAUDE.md`) |
| 22 December 2026 | Which feels better in a turn on snow, the grip helper on or off? | on. So driving with keys starts with it on (file 01, section 12.7). A gamepad still starts with every assist off, and touch with all of them on |

## Still open

Write new questions here, with your idea for an answer.

| Question | Idea for an answer |
|---|---|
| How long is a season, what changes in summer, and does the wash bay fit it? | the summer design chat asks you |
