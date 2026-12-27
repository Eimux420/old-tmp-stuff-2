# The moose and its signs in the headlights

Branch `moose-in-the-lamps`, on top of `day-base-38`. Finding 7 of `second-play.md`: at night the headlights showed
neither the moose nor the sign that warns of it. The moose was a dark shape 2 seconds before the van was there, so you
drove into it.

## What you see

- **At night with the lights on**, the yellow moose sign lights up about 4 seconds before you pass it. After it the
  moose itself catches the light, brighter the nearer you come.
- **Without the lights** both stay as dark as they were. So the key **L** is worth something now.
- **By day** nothing is different.
- Everybody sees it, also a friend who stands beside the road.

## The rules

- **How far.** The headlights of a car show the moose and the signs from 321 studs on, and fully from 143 studs. These
  are the high beam and the low beam of file 01, section 12.6. At 70 km/h that is 4.5 and 2 seconds. The bright patch
  on the road still ends at 143 studs: something that stands up catches much more light than flat snow.
- **How wide.** The light is 20 studs wide at the car and gets wider with the distance. So the sign beside the road stays
  lit until the van is almost there.
- **When.** From dusk until the morning is light, in the hours of the street lamps.
- **Which car.** Every car whose headlights are on. Two cars don't make it brighter than one.

## Where it is

- `MooseSystem/SystemPackage/LampRules.luau` says how much of a car's headlights falls on a place.
- `MooseSystem/Implementation/getLampLight.luau` asks it for every car that is lit now.
- `MooseModel:SetLight` shows it on the moose, and `_MooseSignsViewSetup` on the signs.
- The map gives each moose sign the tag `MooseSign`, so that a player's device finds the signs that are there.
