# The sounds that were missing

The piece `sounds` of file 07, in small steps, each a pull request on the one before. This file grows with them.

## The one list

`SoundSystem/Implementation/SoundList.luau` has every sound of the game, except the engines and the two of the warnings.
`SoundClientService:Play(id, how)` plays one. It decides what is heard when many sounds come at once:

- A phone plays at most 8 at once, everything else at most 16. File 04, section 13.1, allows 32 with the engines.
- Each sound has a rank. When there is no room, the sound with the lowest rank stops, and among equal ones the quietest.
  Then the oldest.
- Each sound has a most of its own, so ten players who walk don't take all the room.
- A sound with a place in the world has a distance from where it is silent. It is full within 5 studs, a third is left at
  a third of the way, and from the end on it doesn't play at all, so it takes no room.

The sounds of the bolts and the hands play from this list too. They sound as before.

## Steps

Every player within 45 studs is heard walking: `StepSnow` on snow, `StepWood` on wooden floors, `StepHard` on roads and
concrete. A walk makes about two steps a second and a run three, and a run is louder. At most three steps of each kind
play at once. Roblox's own sound of running is silent, because it is the same on every ground. Its sounds of jumping and
landing stay.

A field is made of grass with snow painted on it, so the step asks `SeasonGround` first and the material second.

## Wind outside, quiet inside

The wind blows all the time outdoors, at 0.7 of its loudness and at 1 while it snows. Walls keep it out: it gets quieter,
and its high tones go. It glides there while the door swings.

| Where you are | Loudness | High tones up to |
|---|---|---|
| Outdoors | 0.7 | all |
| In a room with its door open | 0.35 | 2,500 Hz |
| In a car outdoors | 0.25 | 900 Hz |
| In a room with its door shut | 0.08 | 450 Hz |

`SoundClientService:SetLoop(key, id, how)` lets a sound go on and on. The wind's recording is not made to be repeated, so it
gets quieter for 2 seconds at its end and louder again at its start, like a gust.

## Doors, the stove and the shop's bell

- Every door of a house, of the barn and of the shop: the handle when it begins to open, and the latch when it has swung
  shut. The shop's door also rings its bell when it opens, for everybody near it.
- The Kettu's door: `SoundSystem` hears of it by the words on its button, "Open door" or "Close door", because the door
  tells nobody else. If the words change, `_DoorSoundsSetup` has to change with them.
- The van's front doors, with the same two sounds. `CarDoorClientService.Moved` tells of them (`van-doors`).
- The stove: its iron door when somebody lights it, and the fire for as long as it burns. The fire is heard up to 32 studs, so
  it fills the house and not the yard.

Nothing in the folders of the other systems changed.

## The tune and Mirja

- When Halvor's next note comes, a goal is done, and four bell notes go up. The tune is our own. It is one recording of one
  bell at four pitches: 0, 5, 9 and 12 half tones up.
- **Mirja's mumble is missing.** Roblox's library has no woman who mumbles. It has a man's "Hmm" (9116453396), monsters,
  robots and crowds. `MirjaMumble` stands in the list with no recording, and `_ShopSoundsSetup` already plays it when
  somebody has paid. One line in the list makes her talk.

## On the test panel

"Sound", "Next sound" plays the sounds of the list one after another, in front of you. A line at the top of the panel says
which one that was, and which sounds play right now.

## Where the recordings come from

All are by Pro Sound Effects (the maker `ProSoundEffects`, number 7462895450). It is the library that Roblox offers to every
game in its Creator Store. Nothing was uploaded and nothing was bought.

| Sound | Recording | Asset id | Seconds used |
|---|---|---|---|
| `BoltClick` | Ratchet Wrench Gear Winding 3 | 9118047781 | three clicks from 0.485 |
| `BoltTight` | Locking Wrench 7 | 9116321026 | 0.05 to 0.2 |
| `PartDone` | Synth Sparkle Tone High Pitch Bell Tone Ding 1 | 9126073318 | 0.1 to 0.9 |
| `PartFitted` | Metal Impacts Hard Clanking Hits 12 | 9116711303 | 0 to 0.36 |
| `Denied`, `PutDown` | Chair Drop 2 | 9113767320 | from 0.13 |
| `PickUp` | Metal Hatch 6 | 9116643017 | 0.1 to 0.42 |
| `StepSnow` | Snow Impact Big Hits Semi-Deep Stomping, four of them | 9125965053, 9125965076, 9125965330, 9125965109 | the stomp, about 0.4 of each |
| `Wind` | Barstow Wind Light Blustery Low Howl 2 | 9113286969 | 1 to 34 |
| `DoorOpen` | Door Latch Open And Close 4 | 9114142417 | 0 to 0.35 |
| `DoorShut` | Door Some Floor Slide On Open 3 | 9114155169 | 0.33 to 0.8 |
| `ShopBell` | Shop Door Bell Small Ceramic Teapot 1 | 9119081659 | 0.88 to 3.1 |
| `CarDoorOpen`, `CarDoorShut` | 1934 Packard Car Door Opening Closing 2 | 9112914966 | 0.2 to 0.85, and 1.85 to 2.6 |
| `StoveLight` | Stove Door 3, an old stove | 9119644575 | 1.7 to 2.25 |
| `StoveFire` | Fireplace Constant Burning Flame 4 | 9112780462 | all of it, again and again |
| `GoalNote` | Door Chime 1, a single xylophone tone | 9114132751 | 0 to 3 |
| `StepWood`, `StepHard` | Foot Stomp 3, 4, 7 and 2 | 9114523345, 9114523358, 9114523629, 9114523351 | the hit at the start |

## Chosen while the developer slept

- The engines keep their own players, because they mix many loops of one car. The limit here leaves room for them.
- The library's matches are nearly silent, so the stove's iron door says that it was lit.
- The knock and the chime of a warning stay in `HudSystem`, which another coder has open.

## How it was tried

No chat can hear. So a meter in the running game read how strong each sound is, on 23 December, with one player. The
strongest moment of a sound (its peak) goes from 0 to 1. Each was played 5 studs from the camera.

| Sound | Peak |
|---|---|
| Steps in snow | 0.10 to 0.18 |
| Steps on wood | 0.14 to 0.18 |
| Steps on a road | 0.10 to 0.14 |
| Bolt clicks | 0.19 to 0.25 |
| The last click of a tight bolt | 0.39 |
| House door: handle, latch | 0.25, 0.29 |
| Kettu's door: handle, shut | 0.19, 0.31 |
| Stove door | 0.25 |
| Shop's bell | 0.17 |
| Each of the four notes of the tune | 0.17 to 0.21 |

- **Wind**, average strength: 0.017 to 0.023 in the yard, 0.008 in the house with its door open, 0.003 to 0.004 with it
  shut, and 0.006 to 0.013 in the parked van.
- **Distance**, a step in snow: 0.13 at 5 studs, 0.10 at 10, 0.06 at 16, 0.03 at 25, and silent from 45.
- **Fire**: 0.022 on average beside the stove. In the far corner of the house, 33 studs away, it is silent.
- **Steps**: 8 in 4 seconds of walking and 11 in 4 seconds of running. Roblox's own running sound was at 0.
- **How many at once**: 60 sounds started in one moment gave 8 on a simulated iPhone 13 and 16 on a 1920 by 1080 screen.
  Walking gives 3 at most, and lighting the stove 6. A small window on a PC counts as a phone.
- With the E key: the house's door and the Kettu's door opened and shut, the shop's door opened with its bell, and the
  stove lit. Each played its sound once. The barn's doors use the same code and were not tried. The tune played when the
  first goal was done. Paying at the counter asks for Mirja's mumble.

The meter found two things that were wrong, and both are mended:

- Roblox lets the loudness of a moved emitter glide from its old distance to the new one. A step that came from far away
  was over before that, and had an eighth of its strength. Each sound now gets a new emitter.
- A player that was made in the middle of the tune had no recording yet, so notes were silent. As many players as may
  sound at once are now ready from the start.

## What to listen for with headphones

Press "Test", then "Next sound" to hear them one by one. Then play for two minutes:

1. **Snow.** Walk in the yard, then run. Does it crunch like deep snow, or thump like a box?
2. **Wood.** Walk in the house. Is it a floor under boots, and not somebody who stamps in anger?
3. **Road.** Walk on the street in the village. Is it different enough from wood? It is the same recording, faster.
4. **Wind.** Stand in the yard for a minute. After about 33 seconds it starts again. Can you hear where?
5. **The house door.** Go in and shut it. Does the wind go away softly, together with the door?
6. **The stove.** Light it. Does the iron door fit, and is the fire warm and not like rain?
7. **The tune.** Lighting the stove finishes the first goal. Is it a nice tune, and does the stove cover it?
8. **The shop.** Open its door. Is the bell too loud, or too long?
9. **The Kettu's door.** Open and shut it. Is it heavy enough for an old car?
10. **Bolts.** Turn one until it is tight. The three clicks should sound like one tool.

For each: too loud, too quiet, or wrong. Loudness is one number for each recording in `SoundList.luau`.

## Not done

- Tried with one player only, so nobody has heard another player's steps yet.
- Sixteen sounds of the list at once, all 5 studs away, reach a peak of 1.0, where a sound begins to crackle. Play never
  came near it.

- Mirja's mumble needs a recording. Making or uploading one waits for the developer.
- There are no sliders for loudness yet.

