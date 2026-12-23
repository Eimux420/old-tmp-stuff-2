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
- The stove: a match when somebody lights it, and the fire for as long as it burns. The fire is heard up to 32 studs, so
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
| `StepSnow` | Snowball Hits Lands Semi-Deep Snow 8, 2, 7 and 6 | 9119310905, 9119310356, 9119310917, 9119310649 | the hit |
| `Wind` | Barstow Wind Light Blustery Low Howl 2 | 9113286969 | 0.5 to 36.5 |
| `DoorOpen`, `DoorShut` | Wood Door Open Soft Close 1 | 9120839581 | its start and its end |
| `ShopBell` | Shop Door Bell Small Ceramic Teapot 1 | 9119081659 | 0 to 2 |
| `CarDoorOpen`, `CarDoorShut` | 1934 Packard Car Door Opening Closing 5 | 9112915602 | its start and its end |
| `StoveLight` | Wood Matches 4 | 9120930385 | 0 to 2 |
| `StoveFire` | Fireplace Constant Burning Flame 4 | 9112780462 | all of it, again and again |
| `GoalNote` | Door Chime 1, a single xylophone tone | 9114132751 | 0 to 1.2 |
| `StepWood`, `StepHard` | Foot Stomp 3, 4, 7 and 2 | 9114523345, 9114523358, 9114523629, 9114523351 | the hit |

## Chosen while the developer slept

- The engines keep their own players, because they mix many loops of one car. The limit here leaves room for them.
- The knock and the chime of a warning stay in `HudSystem`, which another coder has open.

## Not done

- Mirja's mumble needs a recording. Making or uploading one waits for the developer.
- The van has no door that opens yet, so getting in makes no sound of a door.
- There are no sliders for loudness yet.

