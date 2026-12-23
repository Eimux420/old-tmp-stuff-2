# The newspaper ad while the game loads

The first step of `start-and-end` in `docs/game-design/07_phase_1.md`. Until now a new player looked at a black screen
with the words "On the way to your farm..." for as long as their farm was not ready, about ten seconds in Studio.

- **The ad.** Over those words lies the newspaper ad of the main plan, section 2: "FREE FARM. Must take the car. Car does
  not run." It is a clipping between other ads, with a strip of tape on top and a ring of red pen around it. Only text,
  plain shapes and pictures that are in our sheet already, so there is no new upload.
- **When.** Only the first time, until the player is at their place. It can be read for three seconds at least, also when
  the farm is ready sooner. Later dark screens show the words alone, as before.
- **How it goes.** The player puts the paper down: it slides out below while the dark fades. With less motion on the
  device it is gone at once.
- **Size.** It takes at most 62 % of the height and 80 % of the width. On 568 x 320 its words are 16 pixels high.

Not in this step: a loading screen from `ReplicatedFirst`, which would be there before our scripts, and the thank you.
