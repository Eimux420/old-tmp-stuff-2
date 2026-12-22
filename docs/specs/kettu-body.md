# The bare body of the Kettu

Branch `kettu-body`. The model maker's second set: the body of the 1978 Nordia Kettu 1300, onto which
every other part is bolted. No game code changes.

## What the developer decided

| Question | Answer |
|---|---|
| Shall the model maker start with the body of the Kettu? | "Yes, make the body" (22 December 2026) |
| Which body shape? | shape A, "the box", from set 1 |
| Is the shape in grey right? | open |
| Is the painted body right, from the pictures? | open |
| Upload it to Roblox? | open |

## Chosen while the developer slept

On 23 December 2026, after midnight, the developer told the main chat to go on all night without questions.
So the body has paint before the yes to its shape. Everything comes from scripts, so all of this can change.

| Question | Taken | Why |
|---|---|---|
| Paint before the yes to the grey shape? | yes, and the shape stays as it was | the developer said go on |
| How big is the texture sheet? | `body_2.png`, 1024 x 1024, with smaller hidden places | 58 pixels for a stud outside, as sharp as the doors with 60. On 512 it would be half of that |
| The engine bay | the body's colour gone dull, with oil and battery acid | on a 1978 car the bay is painted with the body |
| Under the rear seat | plain metal in the body's colour | the seat comes later and hides it |
| Behind the bumpers | a darker band that never saw the sun, with 3 empty bolt holes in front and 2 at the back | the bumpers are missing on the first day, and file 01 says 3 and 2 bolts |
| How does the body collide in Roblox? | it doesn't. The car needs simple blocks of its own, like `HullLow` and `HullTop` today | the rough shape Roblox makes of it is one solid block without a cabin. The coders may choose something else |

The seven photo textures of set 1 are enough, so nothing was downloaded.

## What belongs to the body

- The outside with the roof and the posts, the floor, the cabin's inner walls, the engine bay, the four
  wheel arches and the underside.
- The rear window and the two small side windows. The catalog has no part for them.
- The rubber strips beside the doors, the strut towers, the battery's tray, the beam under the engine and
  the petrol cap (right side, behind the rear wheel).
- The boot lid is only drawn on it. The boot is a list of things (file 04, section 7.1), so nobody looks
  into it.

Not on the body, because they are parts of their own: the bumpers, the grille (it belongs to the front
bumper, part 44), all lamps, the windscreen, the seats, the dashboard and everything with bolts.

The badge's place on the back is empty. Whether the name Nordia may go there is a question for the
developer first.

## What has to be true

- At most 2,400 triangles, a fifth of the car's 12,000 (file 04, section 13.1). It is the biggest share,
  because players see the body from every side, also from inside.
- The doors, the bonnet, the wheels, the battery and the carburettor of set 1 fit on it without a change,
  and no slot moves. The gaps around the doors and the bonnet are 0.015 to 0.075 studs wide, no panel
  lies more than 0.06 deeper or higher than the body beside it, and no light shines through a gap.
- The doors and the bonnet open all the way without touching.
- The wheels turn and move as far as the game moves them, without touching: 41 degrees for the front wheel
  on the inside of a bend and 30 for the other, 8 cm up, and down until the spring is loose.
- The skin is closed: no open edges, no faces that look the wrong way, none that flicker, no splinters.
  The big panels have crisp edges and no dark wedges.
- It looks finished from outside, from the driver's seat, from below and through the open bonnet, also
  before the parts are on it.
- The paint can take any colour in the game, like the doors and the bonnet, and it is as worn as they are:
  faded on the roof, a little rust on the sills.
- On a small phone the driving camera shows a small boxy saloon, and the edge of the boot lid as a line.
- Each part that still comes has a free place and something to be bolted to. The list with the numbers is
  in `assets/models/Models done.md`, "Places on the body".
