# The thank-you card

The second step of `start-and-end` in `docs/game-design/07_phase_1.md`. Until now nobody told a player that the glowing
dashboard is a good place to stop, or that their farm is safe.

- **When.** The owner of a farm gets out of the Kettu while its dashboard glows, so with a good battery that is tight. The
  card comes up by itself. A friend gets none, and neither does somebody who faints in the seat.
- **Once.** It comes once in the life of a farm. The farm's save remembers it as `thanked` in the drawer of the story. A
  save without that is from before the card, so it opens as always and the card is still to come.
- **What it says.** "Thank you for playing! Your farm is saved, so you can stop here. Or play on: the engine is next." It
  leaves out what isn't true: the save while the game knows that saving fails or is off, and the engine once no goal is
  left, because then it is built.
- **How it looks.** Three strips of cream tape. There is no page of the notepad and no name, because it is from us who
  make the game, and not from Halvor.
- **How it goes.** Like a note: a tap on it, E or N, and X or right on the cross of a gamepad. In its first second it takes
  no tap and no E, because it comes by itself and only once.
- **Size.** 380 x 186 units, so it fits on 568 x 320 below Roblox's own bar. Its smallest words are 28 units high.
- **To try it.** "Thank-you card" in the group "Notes" of the test panel shows it at once. That changes nothing in the
  save.

`FarmServerService.LeftGlowingKettu` says who got out. The story system listens and decides on the server.

Not in this step: the two questions, and the eleven steps that the game will count.
