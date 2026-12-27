# Yellow marks for places

Piece 5 of `docs/specs/new-player-hints.md` (pull request 163), on top of `marks-keep-clear`. In my play as a new player the
card said "Light the stove", and I went into the barn to look for it. Later I stood in the village at night and didn't know
which house is the shop.

## What a new player sees

A strip of yellow tape with a word stands over the place where they go next. It is the mark of the letters, with a word in
place of the envelope, so there is one sign to learn. A place that they don't see waits at the edge of the screen, with an
arrow to the side where they have to turn.

| The card | The marks, one after the other |
|---|---|
| Light the stove | House, and inside: Stove |
| Wheels, only the first one | Barn, inside: Wheels, and with a wheel in the hands: Kettu |
| Lower the car | Barn, and inside: Kettu, over her nose, where the button is |
| Food and battery | Van, then Village at the farm gate, and in the village: Mirja's shop |
| Deliver the letters | The same way, and in the village: Jobs. With the letters their own marks take over |
| Pump and gasket | The same way to Mirja's shop |
| Battery and seat | At home: Barn |
| Any goal, in the village with a part in the hands | Van, to load it first |
| Eat something, when they starve and have no food | The same way to Mirja's shop, before everything else |

- **Only for new players** (`IsRookie`, the first 45 minutes). A friend who is not new sees none, on the same farm at the
  same time.
- **One at a time,** and never together with the marks of the letters.
- **None that leads to nothing.** When all letters are posted and the pay is on its way, the board is empty, so it has no
  mark. Whoever starves with food in the bag has no mark either: the food is with them.
- **None on the road.** The road signs say Village, and a straight line would lead through the forest.
- **None in Work mode, while they read, or when they have fainted.** It takes no taps, and it is behind gauges and buttons.
- **The first wheel's mark waits while they should eat.** Then the pointer of `pen-pointer` shows them their bag. In a seat
  there is no bag, so the mark is there at once. On foot it comes when
  they have eaten, or when they take a wheel.

## The files

| File | What it does |
|---|---|
| `StorySystem/SystemPackage/GoalPlaces` | The rule: which place comes next. It has a spec with every row of the table |
| `StorySystem/Implementation/_GoalPlaceSetup` | On the server, twice a second for each new player: where that place is. Only the server has the whole map. It writes `GoalPlace` and `GoalPlaceAt` on the player |
| `StorySystem/Implementation/_GoalPlaceViewSetup` | On the device: moves the mark with the camera |
| `Shared/Look/PlaceMark` | The yellow strip |
| `Shared/Look/MarkPlace` | Where a mark stands on the screen. It is the half of `JobSystem/MarkRules` that the letters and the places share, moved with its spec |
| `JobSystem/SystemPackage/JobServerService` | One new question, `AreOnBoard`: whether the board has the letters for this player now |
| `HudSystem/.../HudClientService/_GoalNote` | One line: the card says where it lies, so that no mark ends up behind it |
| `UseSystem/.../UseClientService/_Button`, `_ButtonPlace` | A button high up on the screen goes under the card and not over it (coder-b's) |

All files in `StorySystem` are new. `_StorySetup`, `NoteRules` and `NoteCatalog` stay as they are, and the rule reads only the
note's id, never the words of the goal line.

## Chosen while the developer slept

- **The server looks for the place, and not the device.** The device has only the part of the map around the player, and the
  shop is 1.3 km away.
- **The mark over the wheels is on the one nearest to the Kettu,** wherever it lies. So it is right as well when somebody
  carried the wheels outside.
- **Only the first wheel has marks,** as the three steps on the card are only for the first one.
- **The word at the gate is Village,** not Gate. It says where the way leads.

## What was tried

Played in Studio on 27 December, in one file with the pull requests 173, 181, 182, 187 and 188: on a PC (1869 x 926), on a
phone with a notch (844 x 390) and on the smallest one (568 x 320, with a notch).

| Mark | Seen |
|---|---|
| House, from the van at the start and on foot; Stove inside | Yes, on all three screens. In the seat it stands clear of the signs for starting |
| Barn, Wheels, and Kettu with a wheel in the hands | Yes |
| Kettu over her nose, to lower her | Yes. I told the farm by hand that she is ready |
| Van on the farm, Village at the gate, Mirja's shop by day and by night, Jobs | Yes, on the PC, and the shop on both phones |
| The letters in the bag | Their own marks show, and mine is gone. After the last letter there is none until the pay is there |
| Van in the village, with a part in the hands | Yes, with a wheel |
| Starving at 15 % | With food in the bag no mark, only the card. Without food: Village, Mirja's shop, and Van on the farm |

The first play showed three things that are mended here: the mark Kettu never came, because she isn't among the cars that
drive; over her nose it hung too high; and the button "Light the stove" lay on the sign of Halvor's note.

I jumped from place to place with the test buttons and never drove the whole way. The marks at Battery and seat, and the ones
for a friend beside a new player, are covered by the spec alone.
