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

## Chosen while the developer slept

- The engines keep their own players, because they mix many loops of one car. The limit here leaves room for them.
- The knock and the chime of a warning stay in `HudSystem`, which another coder has open.

## Not done

- There are no sliders for loudness yet.

