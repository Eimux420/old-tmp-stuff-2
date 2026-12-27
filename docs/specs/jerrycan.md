# A jerrycan of petrol

The van can run dry far from home. Until now the only help was the post at the farm's gate. Now Mirja sells a red can
with 10 litres. You carry it to the van and pour it in.

It comes in three small pull requests, one on top of the other:

| Branch | What it brings |
|---|---|
| `jerrycan-shared` | The can in the shared lists: its id, its price, and how much petrol a save remembers |
| `jerrycan` | Mirja sells it. You carry it, load it, and read how much is in it |
| `jerrycan-pour` | The petrol cap on the van, pouring, and filling the can at the pump |

## What the player sees

| When | What |
|---|---|
| At Mirja's counter | A red can on the shelf, at its right end, with the card "Jerrycan 30 D". You buy it like a battery, and it comes into your hands |
| Just after that | "Pour it into the van. Petrol cap: right side, at the back" |
| With the can in your hands | A full one is heavy: you walk slower, and can't run or jump. With less than 4 litres in it you can run |
| On the ground and in the van | "Pick up jerrycan", "Load jerrycan", "Take out jerrycan", and in small how much is in it: "10 L", "6.5 L" or "empty". It takes one of the four places in the van |
| At the van's petrol cap, with the can in your hands | The button says **Pour in petrol**, and in small "10 L". Hold it for 4 seconds, and the petrol is in the tank. A line says "Poured in 10 L. The jerrycan is empty" |
| The tank has no room for all of it | The tank is full, and the rest stays in the can: "Poured in 4 L. 6 L are left in the jerrycan" |
| The tank is full already | The button says so in small. Who presses it all the same reads it in red |
| The can is empty | There is no button at the petrol cap. The next press loads the can |
| At the petrol pump, with the can in your hands | The button says **Fill the jerrycan**, and in small what that costs, such as "10 L for 25 D". It is full at once, and the numbers on the pump run. After that the button says "it is full" in small |
| On the van | A small round petrol cap on its right side, behind the back wheel. The finished van has had one from the start |
| In a van without petrol | "Out of petrol. A jerrycan or your VAN post can help" |

## The rules

- The can holds 10 litres, and a new one is full. It costs 30 D. Filling it again costs 25 D.
- It weighs 2 kg, and 0.75 kg more for each litre.
- It belongs to the farm of the player who bought it. The save remembers where it is and how much is in it, and it is
  never lost, like every other thing.
- You can pour from 7 studs around the petrol cap, so from behind the van too. The button is there only for a player with
  a jerrycan in their hands.
- With too little money for a full can the pump asks first, as it does for a full tank: "You have only 10 D. Press again
  for 4 L."
- Anybody may pour petrol into anybody's van. It costs only the one who gives it, and it helps a stranger on the road.
- The server does all of it. It looks what is in the player's hands, how far away the van is, and how much room its
  tank has. The 4 seconds are there against slips.
- The post at the gate still gives an empty van 5 litres.

## Where it is

| File | What |
|---|---|
| `Shared/Data/Parts` | `ThingList`: what players carry and a farm saves like a part, though it fits on no car. The can is the first one |
| `Shared/Data/PartValues` | The can's own value `fuel`, from 0 to 10 |
| `ItemSystem/SystemPackage/ItemSharedService` | `Note`: a few words about a thing, which stand in small on its button |
| `ItemSystem/Implementation/PlainParts` | The plain red can. A finished model with the name `jerrycan` takes its place |
| `EconomySystem/Implementation/MirjasShop` | The can is the fourth thing on Mirja's shelf |
| `EngineSystem/Implementation/_JerrycanSetup` | On the server: how much is in each can, and how heavy it is. `CanRules` beside it works out the litres and the words, and `Cans` changes the can in somebody's hands |
| `EngineSystem/Implementation/_EngineSetup/PetrolCap` | On the server: pouring |
| `EngineSystem/Implementation/_JerrycanViewSetup` | On the player's device: what the buttons at the van and at the pump say to this player |
| `EngineSystem/Implementation/_PetrolPumpSetup` | Fills the can that somebody holds |
| `UseSystem/SystemPackage/UseClientService` | `Change`: a system can change what a button of the server says on one device, or leave it away |
| `VehicleSystem/Implementation/buildStandInValko` | The point `petrol_cap`, and a cap for the plain van |

## The test panel

In the group **Engine**: **Full jerrycan** and **Empty jerrycan** put one into your hands.

## Tried in Studio

On 27 December, alone, by keys on the PC and by touch on a pretend phone of 568 x 320:

- Mirja sold the can for 30 D. With it in the hands I walked slower, and could not run or jump.
- 10 litres went into the tank in 4 seconds. A tank with 46 litres took 4, and 6 stayed in the can. Letting go after 2
  seconds poured nothing.
- At the pump 6 litres cost 15 D. With 10 D the pump asked first, and sold 4 litres. With 0 D it said what petrol costs.
- Two cans went into the van and came out again. After "Leave and come back" both were there, one empty and one full.
- In a van without petrol the line with the jerrycan fits on the smallest phone.
- Mended after that, and tried by hand in the running game: the can shows its broad side on the shelf, its price card has
  one line, a full tank or a full can says so in small instead of in red, and the pump's question is short.
- In a second play those mends were in the build, and they hold on the PC and on the phone. After buying, a line says
  where to pour it. After 4 and after 6 litres the new words came. With the empty can I could run at once.
- With a battery in the hands, neither the petrol cap nor the pump offers anything with a can.
- Known: on the pretend phone "Drop jerrycan" covers half of the button for running while the can is empty. That phone
  is smaller than any real one with a notch. Without a notch the two stand 2 pixels apart, as far as I can work it out.
- Not tried: two players, a real phone, and a gamepad.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How much is a can with petrol? | 30 D | Ten litres are 25 D at the pump. If a new can cost the same, nobody would fill an old one, and the farm would be full of empty cans |
| File 03 has an empty can of 20 litres for 40 D | 10 litres, and full | Whoever buys one stands far from home without petrol. Two walks to the pump would be no rescue. Nobody ever saw the old one, so it is gone from the price list |
| How long does it take to pour? | Hold for 4 seconds, and all of it is in the tank | File 01 has a litre a second, in Work mode, over the filler of the Kettu. That can come with the Kettu's own tank |
| Where is the petrol cap? | On the right side, behind the back wheel | The model maker put it there on the finished van. From the back doors, where the cans are, it is one step around the corner |
| Is a can a part? | It is in the list of parts, in a group of its own | The save, the hands, the van's four places and the shop all ask that list. A second list would need a second way through all of them |

## Try it

1. Press Play. Press **T**. Tap **+ 100 D** in the group **Money**, and **Low tank** in the group **Engine**.
2. Walk into Mirja's shop. Go to the red can on the shelf and press **E**. It is in your hands.
3. Walk to the back of the van, and to its right side. The button says **Pour in petrol**. Hold **E** until the ring is
   full.
4. Sit down in the van. The dial **TANK** went up by 10 litres.
5. Get out, pick up the can, and walk to the petrol pump. The button says **Fill the jerrycan**. Press **E**.
6. Walk to the back of the van and press **E** to load it. Leave the game and come back: the can is still in the van,
   and still full.
