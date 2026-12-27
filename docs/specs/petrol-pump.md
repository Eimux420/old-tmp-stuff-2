# The petrol pump at Mirja's shop

Branch `petrol-pump`, on top of `van-petrol`. The van burns petrol now, so there has to be a place that sells it.

## What the player sees

| When | What |
|---|---|
| In the village, just past Mirja's shop | A red pump at the edge of the street, under a street lamp, with a high sign **PETROL**. Behind it is a car park of flat snow |
| At the pump | The one button says "Fill up", and under it "2.5 D a litre". It works at any hour |
| The van stands beside the pump, on the street or on the car park | The tank is full at once, and the money is gone. The numbers on the pump run up to the litres and the dalers, and a line says "25 L of petrol for 63 D" |
| The money isn't enough for a full tank | The pump asks first: "A full tank costs 63 D, and you have 40 D. Press again for 16 L." A second press within 20 seconds buys that much |
| No van is near, the tank is full, or there is no money | One line says so, and nothing is paid |
| On the road, when the word TANK lights up | "Petrol is low. Mirja's shop has a pump", for 6 seconds. It comes once each time somebody sits down at the wheel |

## The rules

- The pump fills the nearest vehicle with an engine that is within 14 studs of it, which is about 4 metres of hose. So
  it reaches a van in the middle of the lane beside it. It has to be one that this player may use.
- A litre costs 2.5 D (file 03, section 8.1). Money is in whole dalers, so the sum is rounded, and it is at least 1 D.
  A tank that takes less than half a litre is full.
- From the first 25 litres to a full tank it is 63 D. A trip from the farm Koivuranta to the shop and back costs about 9 D.
- The server does all of it. The player's device only shows the button.

## Where it is

- `_PetrolPump` in the map builds the plain shape, and `_Village` says where it stands. Every pump has the tag
  `MapSharedService.PetrolPumpTag`, so a second one needs only a second place.
- `_PetrolPumpSetup` in the engine system finds the pumps by that tag and sells. `PumpRules` there works out the litres,
  the sum and the words, and `Display` writes the numbers on the pump.
- A finished model with the name `petrol_pump` takes the place of the plain shape. The high sign and the plate with the
  numbers stay. The plate is 2.1 studs wide and 1.7 high, with its middle 4.6 studs above the ground and 0.86 in front of the
  pump's middle.
- Nothing was uploaded.

## The test panel

In the group **Engine** there is a new button **Van to the pump**. It takes the nearest van, with nobody in it, and you to
the pump.

## Tried in Studio

On 27 December, alone, by keys on the PC and by touch on a pretend phone:

- 44.1 litres cost 110 D. The numbers on the pump ran up, and the money went from 300 D to 190 D.
- A full tank, no money, too little money and a van that is too far away each had their own line.
- The pump, its numbers and the high sign can be read by day and at night.
- On a phone of 568 x 320 a long line lies over a part of the button. A tap goes through it.
- Mended: the hose was 10 studs long, and the middle of the lane is 11 away. And the pump's question stayed on the screen
  after the answer.
- Mended too: "Petrol is low" came back for a moment after "Out of petrol".
- Not tried: two players, a real phone, and a gamepad.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the pump fill slowly, while you hold the button? | No. The tank is full at once, and only the numbers run | Nobody can drive off in the middle and lose what they paid |
| Somebody has too little money | The pump asks before it takes all of it | They may need the last dalers for a pie |
| Can somebody fill a stranger's van? | Yes, until crews come, like everything else | It costs only the one who pays |
| File 03 calls it `FuelPump` | It is `PetrolPump` here | `fuelpump` is already a part of the Kettu's engine |
| How many pumps? | One, for petrol | File 03 has two and one for diesel. Nothing burns diesel yet |
| A can of petrol to carry | Later | The post at the gate helps whoever runs out |
