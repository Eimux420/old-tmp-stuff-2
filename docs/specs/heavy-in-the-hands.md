# Heavy in the hands

Branch `heavy-in-the-hands`, on top of `hand-on-the-wrench`. It is the third of three small steps to hands in the game. Until
now a gearbox lay in your hands like a picture: it was fast to your view and weighed nothing.

## What you feel now

- Turn around, and the part stays behind a little and then swings back before you. A gearbox is slow and swings far. An oil
  pump follows at once.
- The part dips with every step. Stand still, and it is still.
- Pick something heavy up, and it comes up from below. Something light is in your hands at once.
- Your hands stay on the part in all of that.

## How

- `HandSway` holds the sums: a spring for the turning, a wave for the steps and a short way up at the start. It gets the
  weight of the part in kg, how far the body turned and how fast it goes.
- `_OwnView` asks it in every picture and moves the part on your own screen only. For the server and your friends the part is
  where it was, so reaching, fitting and putting down work by the same places as before.
- How fast you walk with something heavy does not change. That rule is in the game already (80 % from 5 kg, 70 % from 25 kg).
- Whoever has **Reduce motion** on in Roblox's settings gets none of it.

## Chosen while the developer slept

- Small movements: at most 12 degrees and a tenth of a stud, for the heaviest parts. More of it makes some people feel sick.
- Only the part moves, never the camera.
- Not on friends' screens yet. There the part is far away, and nobody would see it.

## How it was tried

Played on 27 December in Studio, by one player, with a quick turn of 100 degrees in 0.3 seconds:

| Part | Stays behind | Swings over | Still again after |
|---|---|---|---|
| Wheel | 5 degrees | 0.6 degrees | 0.6 s |
| Door | 9 degrees | 1.1 degrees | 0.8 s |
| Gearbox | 11 degrees | 1.4 degrees | 0.9 s |

- The hands stay on the part in all of that, to a hundredth of a stud.
- Walking with a wheel: it dips by 0.05 studs, two and a half times a second.
- Not tried: **Reduce motion** in Roblox's settings, two players at once, a real phone.
