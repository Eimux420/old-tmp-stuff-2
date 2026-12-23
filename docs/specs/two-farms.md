# Two farms

Two players live on one server, each on a farm of their own. It is the last big piece of Phase 1.

## Steps

| Step | What | State |
|---|---|---|
| 1 | Who gets which farm. Both farms are built, each from its owner's save | done |
| 2 | A free farm stands dark and boarded up, with the sign FREE FARM | open |
| 3 | Coming and going: built a little at a time, saved at once, dark two minutes later | open |
| 4 | Nothing is shared between two farms | open |

## Who gets which farm

`PlotBook` holds the rules, and `PlotServerService` (`PlotSystem`) asks it for the players of this server.

- A player gets the free plot nearest to the village as soon as they join, before their save is open. So whoever comes first
  has the nearer farm, also when their save takes longer to load.
- While no plot is free, a player is a guest on the farm that has been here longest. They stay a guest there, also when other
  farms come and go.
- When an owner leaves, their plot goes to the guest who has waited longest. That guest's own farm is built there.
- Whose own farm comes while they are on a friend's stays where they are, and reads "Your own farm is here now: Granlund."
  It is only their home from then on: they wake up there, and what they buy belongs to it.
- Whoever joins again before the server has noticed that they left keeps their plot.

`FarmServerService:GetFarmOf(player)` now asks `PlotServerService`. While a player's own farm is still being built, it gives
nil, and no longer the farm of somebody else. So nobody arrives on the wrong farm for a moment.

When a farm goes, only the players whose home it was arrive again. The ones on the other farm notice nothing.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Nearest to what? | To the village, along the road | The plan says "nearest free one", and everything a new player needs is in the village |
| Which farm does a third player visit? | The one that has been here longest | It is the simplest rule until `crew-join` lets players choose |
| Does a guest move when their own farm comes? | No, they only read about it | They may be driving, or carrying something |

## How it was tested

Specs: `PlotBook`, `PlotServerService` and `FarmServerService`. Not played yet.
