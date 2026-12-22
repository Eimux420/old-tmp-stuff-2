# Where the model maker stands

23 December 2026. This note is for the new model maker, who goes on with the Kettu's body on another PC and
has seen none of it before.

## Finished

- **Set 1** (wheel, battery, carburettor, both doors, bonnet) is painted, uploaded and on `main`, with pull
  request 14.
- **Set 2, the bare body of the Kettu,** is built in grey. It is on the branch `kettu-body`, last commit
  f0b8a76, with `main` in it. It has no paint, no upload and no pull request yet.
- The body has 1,762 triangles: 1,726 for `Shell` and 36 for `Glass`. It may have 2,400.
- Every check says yes. Six fresh helpers looked at it in two rounds, and what was really wrong is fixed.
  After them I cleaned up the corners of the bare door frame and ran the checks again.

Read these on the branch, in this order:

1. `docs/specs/kettu-body.md`: what the developer decided, and what has to be true.
2. `assets/models/Models done.md`: the guide. "When the body comes", "Places on the body", "Building and
   checking" and "Found out" matter most.
3. `assets/models/scripts`: `part_shell.py` has the shape, `kettu_shape.py` the car's lines and the slots, and
   `carve.py` cuts and joins.

## What the developer still has to say yes to

Ask for each one on its own, in this order:

1. **The shape of the grey body.** I asked on 23 December with
   `assets/models/pictures/Set 2, the body in grey.jpg`, and there is no answer yet. No paint before this yes.
2. **The painted body**, with new pictures.
3. **The upload.** Name the model, and say that it stays in their Roblox account until they delete it. It is
   one `.glb` and one picture. Studio also stores a texture pack by itself each time `studio.py part` runs.

The developer merges the pull request.

The yes they gave covers the bare body only. The front corners, the rear axle, the rear brakes and the steering
rack each need their own yes, and so does any new download. The slots in `points.json` stay as they are.

## What the PC needs

- Blender 5.2.1 LTS. `blender.sh` looks in `C:\Program Files\Blender Foundation\Blender 5.2\`. If it is somewhere
  else, put `BLENDER="<its path>"` in front of the command.
- Git Bash, for all commands in the guide.
- Python 3.12 with numpy (2.5.5 here) and Pillow (13.0.0 here). Blender brings its own Python for the building.
- Node.js, only for the check kit. It was version 26 here, and any version should do.
- The Windows fonts Arial and Arial Bold, for the words on the pictures.
- `rokit install`, for Rojo and for lune, which runs `check_rbxm.luau`.
- Roblox Studio with its MCP server, only for the upload and the last look. Only the developer changes Studio's
  rights.

The seven photo textures are on the branch, in `assets/models/textures/photos`. They come from polyhaven.com and
are free to use (CC0). The guide lists their pages under "The texture sheets". The developer allowed these seven,
so nothing has to be downloaded.

I built everything from a clean copy of GitHub, once as if on an older processor, and each file came out the same
to the last byte. If set 1 comes out different on the new PC, don't commit it, because the models in Roblox were
made from the files on the branch.

## How to paint the body

Each part has `build()`, which gives the shapes with a surface name on every face, and `SURFACES`, which has one
paint rule for each surface name. A rule gets the pixels of its surface and returns a `Coat`. `coats.py` has
the ready ones: `car_paint`, `metal`, `oily`, `rust_on`, `leather` (brown vinyl) and `COMMON`. `part_door.py`
and `part_bonnet.py` show how to use them. `Coat(some)` without a colour is see-through, so the part's own
colour in Roblox shows there. The painted places of the body need that, like the doors and the bonnet.

The scripts can't take the body as a finished model yet. This is missing:

1. `part_shell.py`: `SURFACES` with a rule for arch, bay, cabin, cap, gap, grille, jamb, rubber, seal and under.
   The rule for paint is in `COMMON`.
2. `set_01_kettu.py`: `body_2` in `SHEETS`, and a line for `kettu_shell` in `PARTS` with the script
   `part_shell`. `model_meshes` also has to give `made.get("soft")` to `make_mesh`, as `make_file.py` in the check
   kit does. Without it the roof and the sides get soft dark wedges.
3. `wanted.json`: an entry for `kettu_shell`, `body_2` under `car.sheets`, and `car.triangles_at_most` up from 3,500
   to 5,900.
4. `check_models.py`: a new `zero_point` kind for "on the ground in the middle between the wheels", no
   `check_hands` for a model without `held`, and no slot asked for the body.
5. `studio.py` and `check_rbxm.luau` want `held` for every model too. `studio.py` also gives every mesh the
   collision shape `Hull`, which makes the body one solid block. Ask the coders how the body should collide.
6. `pictures_01_kettu.py` needs entries in `VIEWS` and `ROW`, and `sheet.py` in `NAMES` and `SET`. `on_the_car` draws the
   grey body, so leave that one out when the painted one is there.

I tried 1 to 4 in a throwaway copy with plain grey in place of paint, without the `soft` line. The build took 16
seconds, set 1 stayed the same, and only the zero point and the slot said no.

The doors and the bonnet have 60 pixels for a stud. The body gets this many:

| `sizes` in `build()` | Sheet of 512 | Sheet of 1024 |
| --- | --- | --- |
| everything the same | 22 | 47 |
| hidden places smaller: under 0.35, arch, seal, gap and cross 0.4, grille, tray, tower and strip 0.5 | 28 | 58 |
| the inside smaller too: cabin 0.5, bay 0.6, jamb 0.7 | 34 | 71 |

On a sheet of 512 the body would look only half as sharp as the doors beside it, so I would take 1024 with
smaller hidden places. Nobody has decided that yet.

Both halves of the car share their pixels, and so do the front and the rear wheel arches. Rust or dirt on one
side is on the other side too, and writing would be mirrored.

How it should look:

- As worn as the doors and the bonnet, faded on the roof, with a little rust on the sills (file 01, section 2).
- Body colour on the door frames (`jamb`), and body colour or a dull primer in the engine bay (`bay`).
- Brown vinyl inside, and dark arches and underside. The narrow edge around each door opening (`seal`) is as
  dark as rubber.
- The slanted foot of the windscreen post in the same shade as the wing.
- A soft dark line of about 0.1 around the boot lid, and a petrol cap of about #8E9398 with a dark ring.
- Nothing on the place for the badge at the back.
- Colours look a little lighter in Roblox's daylight than in Blender.

## The checks, in this order

1. Look at it yourself: `look_shell.py` and `sheet_shell.py` while it is grey, `look.py` once it is in `PARTS`.
2. `check_models.py`. Every line has to say yes.
3. The check kit after each change of the shape: `kettu-models-tools/body-check-kit/README.md`. It takes 5 minutes.
4. One or two fresh helpers, when you think it is finished. Their text is `brief-for-a-helper.md` in the kit.
5. The pictures, and the developer's yes.
6. Before an upload `rude_check.py`, then "Getting a model into Roblox" in the guide, and `check_rbxm.luau` after it.

## What cost the most time

- Roblox shows a face only from its front, so every piece has to be a closed block. A single sheet is a hole
  from behind.
- Blender's solver `EXACT` lost the whole body without a message. `carve.py` uses `MANIFOLD` and looks after every
  cut.
- Lines that nearly meet leave splinters, most of all at the corners of the door frame. `carve.py` stops at them.
- I first turned the wheels by 35 degrees. In the game the inner front wheel turns 40.9 and the outer one 30.4. They go up 0.286 studs
  and hang down 0.453 in front and 0.347 at the back.
- The rear seat was too high at first, and heads went through the roof.
- A gap of 0.03 studs looks like a row of dots on a phone. The gap of the boot lid is 0.06 because of that.
- Blender stands still when Studio windows fill the graphics card. `DRAW_ON=cpu` in front of the command helps.
- Run `studio.py part` only once for each upload, because each run stores another texture pack.
- The clicks for Studio's rights took hours. The list of upload folders never showed ours, and the uploads
  worked all the same.
- One check had the triangle count of an older body typed into it and reported faults that weren't there. Pick
  faces by their name.
- The laptop has shut off from heat. Run one Blender at a time and close the windows you don't need.

## What nobody has checked

The body has never been in Roblox. So the light on it, a real player on the seats and flickering on a real phone
are all still open.

## What I decided, easy to change before the paint

- The boot stays shut, because file 04 makes it a list of things.
- The engine bay is open to the ground between two frame rails.
- The rubber strips, the rear window, the small side windows and the petrol cap (right side, behind the wheel)
  belong to the body, because the catalog has no part for them. The grille belongs to part 44, "Front bumper and
  grille".

## Questions for the developer, later

- Which part brings the pedals, the front indicators and the number plates? None of the 55 has them.
- May the name Nordia go on the back? It is close to the name of a bank.

## The files beside this note

- `kettu-models-handover.md`: set 1, for the coders.
- `kettu-models-next.md`: the sets that come after the body.
- `kettu-models-tools/`: the check kit, the scripts and pictures from Studio, `break_models.py` and
  `break_rbxm.luau`, which break a finished model on purpose to see whether the checks notice, and the log of
  the uploads.
