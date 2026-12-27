# Petrol in the van's tank

Branch `van-petrol`, on top of `petrol-in-the-save`. The developer's wish of 24 December: "add a gauge so the fuel runs
out". The pump that sells petrol is the next step, `petrol-pump`.

## What the player sees

| When | What |
|---|---|
| At the wheel | A small dial **TANK** on the dashboard, beside **ENGINE**. Its needle goes from a red **E**, empty, to an **F**, full |
| 6 litres or less are left | The word TANK lights up yellow |
| The tank runs dry on the road | The engine stops. The van rolls on, with its steering and its brake, and a warning says "Out of petrol. Let the van roll to the side" |
| The van stands with an empty tank | The line of words says "Out of petrol. The VAN post at your gate can help", and the light **Fuel** says "Empty". Start still turns the engine, but it never catches |
| Back home without the van | The VAN post at the gate says "Bring the van home", as before. Now the van comes with at least 5 litres in its tank |
| The van stands at home with an empty tank | The same post says "Get 5 L of petrol" |

So nobody can get stuck. 5 litres are enough for the way to the shop and back from both farms.

## The numbers

| | |
|---|---|
| The tank holds | 50 L |
| A new van has | 25 L. So does the van of a farm that was saved before this |
| A running engine burns | 0.12 L a minute, and 1.1 L more for every kilometre |
| The lamp comes on | At 6 L, about 5 km before the end |

From the farm Koivuranta to the shop and back is 2.8 km, which takes about 3.6 litres. So the first 25 litres last for
seven such trips. From the farm Granlund it is 3.6 km and 4.6 litres.

They are file 01's numbers for the van (sections 13 and 14.4), but for the lamp, which comes on below 5 L there.

## Where it is

- `FuelRules` holds the numbers, how petrol burns, and what an engine does without any. The server and the driver's own
  copy of the engine both ask it, so the engine stalls at the same moment on both.
- `EngineServerService` keeps the litres of each engine and writes them on the model, in the attribute `Fuel`. `SetFuel`
  fills a tank, and `Find` gives the engine of a van. The pump will use both.
- `Tank` in `_EngineSetup` puts the litres into the farm's record before each save, and takes them out of it when the van
  comes into the world. A van that belongs to no farm, as on the test ground, always starts with a new one's.
- `dialPanel` draws the dial. The glass is as big as before, and the two small dials are a little smaller. No model
  changed, and nothing was uploaded.
- `_VanHomeSetup` in the vehicle system owns the post.
- The rules of the cold start, `Shared/Sim/ColdStart`, are as they were.

For the model-maker: the dials that are painted on the finished van still show one small dial between the big ones. The
drawn glass covers them, so nothing has to change now.

## The test panel

In the group **Engine** there are three new buttons: **Full tank**, **Low tank** (6 L, so the lamp comes on) and **Last
drops** (0.1 L, which last less than a minute). The line about the engine says how many litres there are.

## Tried in Studio

On 27 December, alone, by keys on the PC and by touch on a pretend phone:

- In 30 seconds and 90 metres the engine burnt 0.160 litres. The rule gives 0.159.
- **Low tank** lit up the word TANK, and the needle stood in the red.
- The tank ran dry at 40 km/h. The engine stopped, and the van rolled on, steered and braked.
- Standing, the words, the light "Empty" and Start were as the table says. Start turned the engine for 7 seconds, and it
  never caught. With petrol in the tank again, it started.
- The post brought the van home with 5 litres, and gave 5 litres to an empty van at home.
- Mended: "Petrol is low" came back for a moment after "Out of petrol".
- Not tried: two players, a real phone, a gamepad, and the whole way to the shop by road.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Phase 1's rule "the petrol never falls below 5 litres" (file 07) | It goes | "Add a gauge so the fuel runs out" |
| How does somebody with an empty tank get to the pump? | The post at the gate gives 5 litres | A can of petrol is a piece of its own, for later. Without either, an empty van at home would stay there for good |
| What does it cost? | Nothing, like bringing the van home | Whoever stands there may have no money. The walk home is the price |
| When does the post offer petrol? | Only when the tank is empty | With "a little" it would be a free pump at home |
| Does a full throttle, the choke or the heater burn more? | No | One number is easier to learn. File 01 has them for later |
| Does the needle fall when the ignition goes off? | No. The other needles do | It would say that the tank is empty |
| Why TANK, and not FUEL? | The light **Fuel** of the start helper is about petrol on the spark plugs | Two things with one name would mix them up |

## For `docs/game-design/`

- File 07, lines 72, 94 and 232 say that the petrol never falls below 5 litres.
- File 01, section 13 lights the fuel lamp below 5 L. The van's comes on at 6 L.
