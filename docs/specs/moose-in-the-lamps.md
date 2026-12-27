# The moose and its signs in the headlights

Branch `moose-in-the-lamps`, on top of `day-base-38`. Find 7 of [the second play](second-play.md): at night the
headlights showed neither the moose nor the sign that warns of it. The moose was a dark shape 2 seconds before the van
was there, so you drove into it.

## What you see

- **At night with the lights on**, the yellow moose sign lights up a few seconds before you pass it. After it the moose
  stands out as a light brown shape, about 4 seconds ahead. Nearer, you see its fur, its legs and the bright snow at
  its feet.
- **Without the lights** both stay as dark as they were. So the key **L** is worth something now.
- **By day** nothing is different.
- Everybody sees it, also a friend who stands beside the road.

## The rules

- **How far.** The headlights of a car show the moose and the signs from 321 studs on, and fully from 143 studs. These
  are the high beam and the low beam of file 01, section 12.6. At 70 km/h that is 4.5 and 2 seconds. The bright patch
  on the road still ends at 143 studs: something that stands up catches much more light than flat snow.
- **How wide.** The light is 20 studs wide at the car and gets wider with the distance. So the sign beside the road
  stays lit until the van is almost there.
- **When.** From dusk until the morning is light, in the hours of the street lamps.
- **Which car.** Every car whose headlights are on. Two cars don't make it brighter than one.

## How it shines

While a car's headlights reach the moose or a sign, it gets two things of its own:

- **A small lamp.** It lights the fur, the picture on the sign and the snow below.
- **A colour that lies thinly over it.** It needs no light.

| | The moose | A sign |
|---|---|---|
| Where its lamp stands, seen from the car | 14 studs to the right, 14 nearer, 7 up | 6 studs nearer, 14 up |
| How much colour from 120 studs and more | 60 %, light brown | 25 %, yellow |
| How much colour from 30 studs and less | 25 % | 25 % |

In the lowest picture quality Roblox shows the light of a lamp that moves seconds too late, and the moose's lamp walks
along with it. So there the colour alone shows the moose.

## Where it is

- `MooseSystem/SystemPackage/LampRules.luau` says how much of a car's headlights falls on a place.
- `MooseSystem/Implementation/getLampLight.luau` asks it for every car that is lit now.
- `MooseSystem/SystemPackage/setShine.luau` hangs the lamp and the colour on a thing, and takes them away again.
- `MooseModel:SetLight` uses it for the moose, and `_MooseSignsViewSetup` for the signs. Their numbers are there.
- The map gives each moose sign the tag `MooseSign`, so that a player's device finds the signs that are there.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How do they shine? | A small lamp and a thin colour | The van's own light doesn't reach that far. A part with a picture doesn't shine as Neon, and a colour alone looks cut out of paper |
| Where does the lamp stand? | Beside the moose, and above the sign | On the line of the driver's eyes the flat side of the moose threw a white spot back, like a mirror |
| What about a weak phone? | More colour over the moose from far away | Its lamp is too late there, and nobody sees fur from so far |
| Does a sign get more colour, too? | No | Its lamp stands still, so its light is in time. More colour hid the red rim |

## Specs

- `LampRules`: how much light falls on a place, by its distance and its side.
- `getLampLight`: only at night, only from a car whose lights are on, and from the one that shows the place best.
- `setShine`: where the lamp stands, how bright it is, how much colour there is, and that nothing stays when the car is
  gone.
- `MooseModel`: the moose stands in the light wherever it walks.

## Try it

1. Press **Play** (F5). Wait for the newspaper to go away. You sit in the van.
2. Press **T**. Under **Time** click **Night**. Under **Moose** click **Near the moose**. Press **T** again.
3. Press **C** three times, and hold **F** until the engine runs.
4. Press **L** for the lights and drive with **W**. The sign on the right lights up, and then the moose on the road.
5. Do steps 2 to 4 once more without **L**. Both stay dark.

## What was tried

In Studio on a PC's screen, with a script at the wheel, at up to about 55 km/h towards the sign and the moose:

- **At 23:00 in a high picture quality.** The sign was plain to see from about 125 studs. The moose stood out from about
  230 studs. At 40 studs one saw its fur and legs, without a white spot, and the van's cab stayed dark.
- **At 23:00 in a low picture quality.** Studio goes down to it by itself after some minutes in the background. The snow
  at its feet stays dark there, and still the moose stood out all the way from about 200 studs.
- **At 23:00 with the lights off, and at 12:00 with the lights on.** Nothing shines.
- The sign's last amount of colour was set by hand in the running game, and then written into the code.

Not tried: a real phone, a small screen, the lowest picture quality set by hand, two cars, and a friend beside the road.
