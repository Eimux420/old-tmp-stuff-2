# Where the model maker stands

23 December 2026, shortly after midnight. Set 1 is on `main` (pull request 14). Its notes for the coders are in
`kettu-models-handover.md`.

## Set 2, the bare body of the Kettu

- Branch `kettu-body`, newest commit f0b8a76, pushed. `main` is in it. No paint, no upload, no pull request yet.
- The picture: `cold-start-models/assets/models/pictures/Set 2, the body in grey.jpg`.
- **It waits for the developer's word on the shape.** No paint before that, and no upload before a second
  yes to the painted pictures.
- 1,762 triangles: 1,726 for `Shell`, 36 for `Glass`. The plan is at most 2,400.
- Six fresh helpers looked at it in two rounds. All that was really wrong is fixed. The last two said it is
  ready for paint. After that I only cleaned up the corners of the bare door frame and measured again.

Where to read more, all in the branch:

- `docs/specs/kettu-body.md`: what the developer decided and what has to be true.
- `assets/models/Models done.md`: "When the body comes" for the coders (seats, eyes, wheels, blocks, camera,
  hulls, shadows), and "Places on the body" for every part that still comes.
- `part_shell.py` has the shape, `carve.py` cuts it and stops at a hole or a splinter, `check_models.py` fits
  set 1 onto it. Every line says yes.

How to run the checks again: `kettu-models-tools/body-check-kit/HOW.md`.

Decided by the model maker, easy to change before the paint:

- The boot stays shut, because file 04 makes it a list of things.
- The engine bay is open to the ground between two frame rails.
- The rubber strips, the rear window, the small side windows and the petrol cap (right side, behind the wheel)
  belong to the body, because the catalog has no part for them. The grille doesn't: part 44 is "Front bumper
  and grille".
- The place for the badge on the back is empty.

Next, after the yes:

1. Paint: a sheet of its own, `body_2`, see-through like `body`. The paint is faded on the roof, with a little
   rust on the sills (file 01, section 2), as worn as the doors and the bonnet. Body colour on the door
   frames too. The engine bay in the body's colour or a dull primer. A soft dark line of about 0.1 around the
   boot lid. The petrol cap about #8E9398 with a dark ring. The narrow edge around the inside of each door
   opening (`seal`) as dark as rubber. The slanted foot of the windscreen post in the same shade as the wing.
   Only photos that are in the repo already.
2. Make the shell a model like the others: a `.glb`, a line in `wanted.json`, and its middle in `points.json`.
   The slots stay as they are.
3. Pictures for the developer, one last look, pull request. Upload only after their yes. Each run of
   `studio.py part` stores one more file (a texture pack) in the developer's account, so say that too.

Nobody has checked yet, because it needs Roblox: the light on it, a real player on the seats, and whether
anything flickers on a real phone.

Open questions for the developer, later: which part brings the pedals, the front indicators and the number
plates (none of the 55 has them), and whether the name Nordia may go on the back.
