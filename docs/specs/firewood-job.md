# Logs for the shop

A second small job on Mirja's board, for who has done the letters: bring 8 logs from the woodpile at the edge of the
forest to her back door, for 10 D each. It is item 6 of the board of 27 December. Ritva's firewood orders (file 03,
section 6.3) are another, larger job and come later.

## What the player sees

1. The letters are paid. Halvor's next note at the board has one more line: "Mirja also pays for logs. Ask at her board."
2. The board says **Bring 8 logs**, 10 D each. One tap takes the job. Tape at the top says "Fetch 8 logs. Follow the yellow
   mark."
3. The mark **Woodpile** hangs over a pile of logs beside the road, 450 studs west of the shop on the way to the farms.
   There is room to stop a van beside it.
4. At the pile the button says **Take log**. The log is in the player's hands. They carry it, or load it into the van,
   which has four places.
5. As soon as a log is in the hands or in the van, the mark **Logs 0 of 8** hangs over the rack beside Mirja's back door.
   There the button says **Put log on the rack**, 10 D. The log lies on the rack, the envelope comes with 10 D more, and
   the mark counts along.
6. After the eighth log the tape says "All 8 logs. New work comes at 07:00."

The mark over the pile is there while the player still has logs to fetch and has nothing in their hands. Both marks can be
there at once: four logs in the van, and four on the pile. When both places are out of sight on the same side, only the
nearer one has its mark at the edge of the screen.

The logs have a paper of their own on the board, and their button is on it. Who looks at the middle of the board gets the
letters, as before.

A new player's goal card stays at Halvor's note, "Pump and gasket", and its second line says "3 of 8 logs brought".

## The rules

- The board has the logs once a day in the game, for a player who was ever paid for the letters. New ones come at 07:00,
  as the letters do.
- Each log is paid when it lies on the rack. So nobody loses pay when they leave.
- The save remembers how many logs of the day a player has brought. Who leaves after 5 and comes back can bring 3 more on
  that day.
- 07:00 doesn't break off a job that somebody is in the middle of. They bring the rest, and those are their logs for the
  new day.
- A player has at most as many logs in the world as they still have to bring. A log that lies around doesn't count as
  fetched: the pile gives another one, and if there would be too many, the one that lies farthest away is gone.
- A log is a thing of the farm of the player who took it, so the crew can carry it too and strangers can't. Who puts a log
  on the rack gets the 10 D, and it counts for their own 8. So they need the job themselves.
- The logs are never in a farm's save. They go when their player leaves, when the farm closes, and when the eighth lies on
  the rack.
- The rack shows the logs that all players of the server brought since 07:00, up to 24.
- There is no shortest time, as the letters have. A cheat could get 80 D a day in the game at most, and the server checks
  that they stand at the pile and at the rack.

## Where it is

| File | What |
|---|---|
| `Shared/Data/Jobs` | The job `logs`: how many, and the pay for each |
| `JobSystem/SystemPackage/JobDays` | When a job is back on the board. It was a part of `JobServerService`, and both jobs use it now |
| `.../LogsRules` | How many logs of the day are brought, and what the save remembers |
| `.../LogsServerService` | Who has the job, their logs, the pile and the rack |
| `.../LogsClientService` | What the player's device knows of it |
| `JobSystem/Implementation/_LogsSetup` | The uses at the board, the pile and the rack |
| `.../_LogsViewSetup` | The two marks |
| `.../LogsPaper` | The paper about the logs on the board |
| `.../LogModel`, `.../LogRack` | The log that somebody carries, and the logs that lie on the rack |
| `MapSystem/SystemPackage/MapCatalog` | `Woodpile`: where on the road it is |
| `MapSystem/SystemPackage/Logs` | How a log looks, in all three places |
| `MapSystem/Implementation/_MapSetup/_Woodpile` | The pile and the room beside it |
| `.../_BackDoor` | The back door and the rack. `_Village` says where they are |
| `StorySystem` | Halvor's line, and the count on the goal card |

The logs and the back door use two finished models that are in the game already: `log`, made a bit bigger, and
`home_door`. Two more can take the place of plain shapes later. Their names are `log_pile` and `log_rack`.

## The test panel

- **New letters** brings the logs back too.
- **Letters done** counts the letters as paid once, so the board has the logs at once.

## Chosen while the developer slept

- **A new job id, `logs`.** `firewood` is Ritva's in the table of jobs, with other pay, and ids are saved.
- **The van takes four logs and not two.** It has four places for things, and with two the job would be four trips for 80 D.
- **10 D at once for each log**, and not 80 D at the end. The player sees the money grow with every log.
- **While the letters are gone and the logs are there, the board only offers the logs.** Otherwise the first thing on it
  would be letters that it doesn't have.
- **The woodbox in the house stays as it is.** Nobody can burn these logs at home.

## Try it

1. Press Play. Press **T** and **Letters done**, and drive to the village.
2. Walk to the job board beside Mirja's door. The button says **Bring 8 logs**. Press **E**.
3. Drive west and stop at the woodpile, under the yellow mark. Get out and press **E** at the pile. A log is in your hands.
4. Walk behind the van and press **E** to load it. Do that with three more.
5. Drive back to the shop and stop at the petrol pump. Take out a log, carry it to the yellow mark at the back door, and
   press **E** on **Put log on the rack**. You have 10 D more, and the log lies there.
6. Press **T** and **New letters**. The board has letters and logs again.
