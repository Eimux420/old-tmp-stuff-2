# Two farms

Two players live on one server, each on a farm of their own. It is the last big piece of Phase 1.

## Steps

| Step | What | State |
|---|---|---|
| 1 | Who gets which farm. Both farms are built, each from its owner's save | done |
| 2 | A free farm stands dark and boarded up, with the sign FREE FARM | done |
| 3 | Coming and going: built a little at a time, saved at once, dark two minutes later | done |
| 4 | Nothing is shared between two farms | done |

## Who gets which farm

`PlotBook` holds the rules, and `PlotServerService` (`PlotSystem`) asks it for the players of this server.

- A player gets the free plot nearest to the village as soon as they join, before their save is open. So whoever comes first
  has the nearer farm, also when their save takes longer to load.
- While no plot is free, a player is a guest on the farm that has stood longest. They stay a guest there, also when other
  farms come and go. While none stands yet, they wait, and are tied to none.
- When an owner leaves, their plot goes to the guest who has waited longest. That guest's own farm is built there.
- Whose own farm comes while they are on a friend's stays where they are, and reads "Your own farm is here now: Granlund."
  It is only their home from then on: they wake up there, and what they buy belongs to it.
- Whoever joins again before the server has noticed that they left keeps their plot.

`FarmServerService:GetFarmOf(player)` now asks `PlotServerService`. While a player's own farm is still being built, it gives
nil, and no longer the farm of somebody else. So nobody arrives on the wrong farm for a moment.

When a farm goes, the players whose home it was arrive again, and so does a friend from the other farm who sits in its van.
They read who has left. Everybody else notices nothing.

## Coming and going

- **Coming.** A farm is built in steps, and the server goes on with the game between them (`newRest`, as for the map). The
  player only arrives when all of it stands.
- **Leaving.** The farm is saved at once, and its owner can join another server right away. The farm itself stays for two
  more minutes, and then it goes dark.
- **The two minutes.** Doors, seats, the stove and carrying still work. Nobody can fit or loosen a part on its cars, because
  it would be lost, and whoever tries reads why. Its guests, whoever sits in its van and whoever stands on its land read "Anna
  has left. Their farm and van go in two minutes, and nobody can work on their cars any more."
- **Back in time.** An owner who is back within the two minutes gets the same plot. What still stands there goes, and the farm
  is built from its record. So nothing is lost, and nothing is there twice. A friend from the other farm who sat in the van
  arrives at home and reads that Anna is back.
- Nobody new becomes a guest on a farm whose owner has gone, as long as another farm stands. When both owners have gone, a new
  player comes to the farm that goes last, and reads that it goes soon. What a guest buys then belongs to their own farm.
- A farm that could not be built doesn't stay. It goes as soon as its owner has been sent out, and the plot is free.

## Nothing is shared

All systems were read for places that still think there is only one farm. Stoves, doors, buttons, boxes, stands, cars and
things carry the id of their farm, and so do the notes and the goal. Two places mixed two farms up:

- What a guest buys or earns while the farm's owner has gone now counts for the guest's own farm, the thing and the note
  alike. Before, the note of the farm that goes away heard of it (`FarmServerService:GetKeeperOf`).

- "Read" on the paper of the other farm opened the card with the reader's own note, and that one counted as read. Now the card
  shows what is on the paper, and the ring at the goal stays until the reader's own note is read.

`twoFarms.spec` builds two whole farms next to each other. It looks at every button, thing, box and car, lights one stove,
opens one door, and takes one farm away.

## The van and a friend from the other farm

- The van comes home with a player who faints, or who asks for it at the gate, only when nobody else needs it out there
  (`isVanNeeded`). Somebody needs it while nothing else that helps them is nearer: their own farm, this farm, or their own van.
- When another car stands in the van's place at the gate, the van goes farther in along the lane (`FarmLayout.VanPlaces`).

## A free farm

A plot that nobody has shows the same house and barn as every farm (`FreeFarm`).

- No lamp is on, and boards cover all seven windows.
- The doors are shut and have no button, so nobody gets in, and nothing in there can be taken.
- The sign FREE FARM stands inside the gate, beside the lane, turned to whoever comes.
- There is no van, no Kettu, and nothing that can be carried. No other system knows of it.
- It goes away in the moment that somebody's own farm is built there.
- Whoever is still in the house or in the barn when a farm gets free is set down at the gate. Things of the other farm come
  out beside the lane, and so does a van that stands in the barn or in its doorway.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Nearest to what? | To the village, along the road | The plan says "nearest free one", and everything a new player needs is in the village |
| Which farm does a third player visit? | The one that has stood longest | It is the simplest rule until `crew-join` lets players choose |
| Where does the sign stand? | Inside the gate, on the left, 8.5 studs from the middle of the lane | It is the place in the model maker's picture. A van still gets past it |
| Is there snow up to the windows, a full mailbox and a snowed-in Kettu? | Not yet | File 03 wants them, but there are no models for them in Phase 1 |
| Does an owner who is back early walk into the farm that still stands? | No, it is built again from the record | The two could differ, and then something would be there twice |
| What can friends do in the two minutes? | Everything except work on the cars | They have to get out of the van and the house. Work on a car would be lost |
| Where does a new player go when both owners have gone? | To the farm that goes last, as a guest like any other | Better a warm house for a minute than two minutes of a dark screen |
| Do the buttons for the bolts go away in the two minutes? | No, but whoever presses one reads why nothing happens | The words come from the server, which knows it. The screen would have to learn it first |
| Does a guest move when their own farm comes? | No, they only read about it | They may be driving, or carrying something |

## How it was tested

Specs: `PlotBook`, `PlotServerService`, `FarmServerService`, `VanRules`, the van's place (`Arrival`) and `FreeFarm`, which is tried grey and with the stand-ins of the
finished models. `SaveServerService` covers the two minutes, and `twoFarms` two whole farms side by side.

Played with one player, in a built file with `day-base-11` (23 December):

- From the start: the van, the stove, the barn, the engine, and out to the first bend. No red line.
- Granlund by day and by night: boards on the windows, no light, the sign beside the lane. The van drives past the sign, and
  the shut door of the house holds.
- Building a farm: the longest single step held the server for 89 ms, and a free farm for 63 ms.
- The two minutes, with the save closed by hand: back after 5 seconds, the farm had its 30 things again, also the one that
  was taken away meanwhile, and none twice. Then it went dark after 120 seconds, and van and things were gone. Back after
  that, it stood again with all 30.

Played again with one player and `day-base-11` after the review (23 December), with made-up owners who came and left by a
server command:

- As a guest: arriving in the passenger seat of Ben's van. When Ben left, the news came at once, and a wheel in the hands
  didn't go on his Kettu any more and said why.
- Both owners gone: a new player came to the farm that was left and read that it goes soon. When it went, they were on their
  own farm.
- A rider in Anna's van, while Anna left and came back: at home, with the words that Anna is back.
- 60 pictures a second everywhere, on the farm and on the road, in Studio on the developer's PC. That is Studio's limit, and
  the PC needed at most 15 of the 16.7 ms.

Not played: everything that needs two real players.
