# Friends hear how fast your engine really turns

Branch `friends-hear-engine`, the second step of `friends-see-you` (07). It stands on `friends-see-wheels`.

Until now everybody but the driver heard a guess, worked out from the van's speed. While the van pulled away, and in every
change of gear, the guess was up to 650 rpm off.

## What the player can do now

Stand at the road and hear a friend change gears. The sound, the smoke and the needle in the dashboard follow the real
engine. Whoever rides along hears the same as the driver.

## How it works

- **The driver's device reports the engine's speed** with the message `CarReport`, which was in the list already: at most
  10 times a second, and the same number again only every half second. `RevReport` holds those rules.
- **The server passes it on** in the attribute `Rpm`, and everybody else's device takes that. After 1.5 seconds without a
  report, or once the driver gets out, the server guesses again as before.
- **The server's cold start doesn't trust the report.** A cheater can only make their own van sound odd.
- **Only what is near runs.** `EngineClientService:Follow` now takes a reach in studs from the camera: 225 for the sound,
  300 for the smoke and the dials, 500 for the headlights. Farther away the parts are taken down, and they come back when
  the camera does.

## Chosen without asking

- **No most number of engines at once.** Phase 1 has a van for each farm, so there are at most a few.
- **The gear and the gas in the report are not used yet.** The gas reaches the server with CarControl already.

## What was tried

Specs for when a report is due, how long it counts, and the reach. Played alone in Studio, from standing up to 30 km/h in
first gear, on the server beside the driver's own number:

| km/h | Driver | Server now | Old guess |
| --- | --- | --- | --- |
| 5 | 1351 | 1400 | 1900 |
| 15 | 2366 | 2250 | 2016 |
| 23 | 3601 | 3500 | 3068 |
| 30 | 4723 | 4650 | 4076 |

With the camera 250 studs away the sound was gone, at 370 the smoke too, and both came back. After getting out the van
kept running, with its sound, smoke and lights.

Not tried: two players, a phone, and the sound by ear. Chats can't hear.
