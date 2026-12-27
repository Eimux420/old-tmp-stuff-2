# A speedometer on the van's dashboard

Branch `van-speed-dial`, on top of `van-lights`. Finding V2 of 24 December: "why is there a temperature, we don't care;
make a speedometer, and the temperature a small gauge like in a real car".

## What the driver sees now

| Place on the glass | What | How it reads |
|---|---|---|
| Left, big | Revs | As before, 0 to 7, red from 6 |
| Right, big | **Speed** | 0 to 120 km/h, which the van reaches, with a number every 20 and a small mark every 10 (`dial-numbers`; it went to 140 at first) |
| In the speed dial, on a small plate | **The gear** | R, N or 1 to 4. Only the driver sees it, because only their device works out the gearbox |
| Middle, small | **The engine's temperature** | From a blue C to a red H. The mark at the top is 60 °C, from which on the heater blows warm. Red from 110 °C |
| Under it, in a row | The lamps for ignition, battery and choke | As before |

- Every needle rests at its first mark while the ignition is off, and the gear is gone.
- The speed is the van's own movement along its nose, so a passenger and somebody beside the van read the same as the
  driver. Backing up counts forwards, as in a real car.
- The numbers are a bit bigger than before, for phones.

## The taped display

It said the speed and the gear a second time, right under the dials. So it is gone in the view from the seat. In the
view from behind (V) it is there as before, because nobody sees the dials there. The strips over it, which say when to
shift by hand and how long the last stop was, come in both views.

A car without these dials, such as the Kettu of the driving test, keeps the display in both views.

## Where it is

- `_EngineViewSetup/dialPanel` draws the glass and knows nothing of the van. `Dials` puts it on the part `Gauges` and
  tells it what the van does. No model changed, and nothing was uploaded.
- `DrivingCamera:GetView` says which view is on. The `Starter` of `EngineSystem` says whether the car has a speed dial.
- `nameGear` gives the gear its letter, for the dial and for the display.

## Tried in Studio

On 27 December, alone, with the finished van, at night:

- The speed dial agreed with the van's real speed to 1 km/h, and the gear and the engine's gauge moved. With the ignition
  off every needle rests.
- The taped display is gone in the view from the seat, and it is there in the view from behind.
- On a phone of 568 x 320 all three dials read well and lie free between the thumbs. Before the engine runs, START covers
  half of the speed dial there. The van stands then, and the two dials that a cold start needs are free.
- Not tried: two players, and a real phone.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Numbers on the small gauge? | No, only C and H | "We don't care" how many degrees. Cold or hot is enough |
| Does the dial go under 0 °C? | No, the needle rests at C | On every winter morning it would stand somewhere below, and that helps nobody |
| Does the speed needle fall when the ignition goes off? | Yes, like the others | One rule for the whole glass |
