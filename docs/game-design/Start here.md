---
status: Phase 1 has started, and the last three pull requests of Phase 0 wait for your yes (the phone is still open)
updated: 2026-12-23
---
# Cold Start: start here

> Rebuild a frozen 1970s car bolt by bolt with your friends while a northern winter tries to stop
> you.

Cold Start is a co-op survival game for Roblox. A crew of one to four players moves into a free
farm in Frostvik, a snowed-in northern village in 1995, with a 1978 Nordia Kettu in pieces in the
barn. They keep warm, earn money from jobs, bolt the Kettu together until it runs, and aim to win
the Ice Cup, a race on the frozen lake.

Your decisions are in [Questions to decide](Questions%20to%20decide.md). Where they differ from a
plan file, they win. The one exception is section 17 of file 06, which settles answers that clashed.

Winter and summer take turns on every server. Files 00 to 05 describe the game in winter, and
file 06 says what is different in summer.

## Read in this order

1. [00 Game design plan](00_game_design_plan.md): the vision, the big decisions, every system in
   short, multiplayer, controls, art, money, Roblox rules, the roadmap and the risks
2. [01 Car build and driving](01_car_build_and_driving.md): the Kettu's 55 parts, bolting, tools,
   fluids, cold starts, damage, the Road Check, tuning and winter driving
3. [02 Survival, cold and health](02_survival_cold_and_health.md): clock and weather, warmth,
   hunger, thirst, energy, clothing, heating, knock-outs and revives, falling through ice
4. [03 World, people, jobs and economy](03_world_npcs_jobs_economy.md): the map, places, people,
   jobs, prices, races, quests and collectibles
5. [04 Technical plan](04_technical_plan_roblox.md): how it is built in Roblox: code, car physics,
   saving, streaming, input, security, performance and testing
6. [05 How we build it](05_ai_team_workflow.md): you as the boss and tester, the Claude chats,
   GitHub, and Phase 0 piece by piece
7. [06 Summer](06_summer.md): how the year turns, and what summer changes: light and weather, the
   open lake, mud, tyres, jobs, races, Halvor's winter list, and the season test
8. [07 Phase 1](07_phase_1.md): the first 30 minutes piece by piece, who builds what, and what Phase 1 does
   differently from the other files

## Other files

- [Questions to decide](Questions%20to%20decide.md): your answers, which every chat treats as
  settled, and the questions that wait for you
- [The glossary](../../GLOSSARY.md): the words the game, the code and the pull requests use
- [The specs](../specs/): what each pull request agreed to build, one file per branch
