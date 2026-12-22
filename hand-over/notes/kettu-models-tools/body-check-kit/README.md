# The bare body of the Kettu, to be checked with fresh eyes

Cold Start is a co-op Roblox game about rebuilding an old car by hand. The car is the Nordia Kettu, a small
boxy two-door saloon from 1978. This is its bare body (the shell), still grey, before it gets paint. Players
bolt every other part onto it, drive it, sit in it, look under it and look into its engine bay. Most of them
play on a phone.

## Measures

- 1 stud is 28 cm. Axes of the car: x to its right, y up, z to its back. The nose is at minus z. The zero point
  lies on the ground in the middle between the four wheels. The driver sits on the left, at minus x.
- The car is meant to be 14.5 studs long, 5.7 wide and 4.9 high.
- Roblox shows a face only from its front. A face that looks the wrong way is a hole.
- In Roblox the file becomes two parts, `Shell` and `Glass`. The place of such a part is the middle of its box.

## What is settled, so don't report it

- The shape "the box": the developer picked it. Grey is right for now, paint comes later.
- The finished doors, bonnet, wheels, battery and carburettor are already in the game's account. Neither they
  nor their slots may change. The body has to fit them.
- The boot stays shut. The engine bay is open to the ground between two frame rails. The place for a badge on the
  back stays empty. The petrol cap is on the right, behind the rear wheel. The rear window and the two small side
  windows belong to the body.
- At most 2,400 triangles for the body. It has 1,762 now.
- The chrome bars of the grille belong to part 44, "Front bumper and grille", so the body has only the recess
  for them, with a window to the radiator.
- The floor is open under the engine bay. The windscreen, all seats, the dashboard, all lamps and the bumpers are
  parts of their own and come later.

## When players look at it

- On the first day the car stands in a barn on four wooden blocks. Only the left door is on it, with the front
  corners, the rear axle, the dashboard and the cracked windscreen (these have no model yet). There is no bonnet,
  no right door, no bumper, no lamp, no wheel, no battery and no engine. So players see the empty engine bay, the
  bare door frame and the cabin from close by, for hours.
- Later they work on it with a close camera, sit in it (the driver and three passengers, who can look around),
  drive it with the camera behind it, and see it from the ground beside it.

## Files in this folder (LAPTOP_SCRATCH/bodycheck2)

- `kettu_shell.glb`: the body as it would go to Roblox.
- `kettu_shell.npz`: the same triangles for numpy, in the car's axes: `Shell_triangles` (n, 3, 3),
  `Shell_surface` (what each triangle belongs to: paint, jamb, bay, cabin, under, arch, seal, gap, grille,
  cap, rubber), `Shell_block` (which closed block), and the same for `Glass`.
- `parts_closed.npz`: the triangles of the finished parts in their slots, closed, in the car's axes
  (`door_l.Door`, `door_l.Glass`, `wheel_fl.Tyre` and so on).
- `frozen/assets/models/scripts`: how the body is made. `part_shell.py` has the shape, `kettu_shape.py` the
  car's lines and the slots, `carve.py` cuts and joins, `shared.py` makes the mesh and its smooth and crisp edges, `wanted.json` has each slot with its hinge ("opens":
  the axis and the degrees when fully open), `check_models.py` is the author's own check. The author may have
  made mistakes in it, so measure in your own way.
- `points_before.json`: the slots before the body was made. `frozen/assets/models/upload/points.json`: now.
- `plan/`: the game's plan. 01 is the car (section 2 the look, section 3 the 55 parts, 4 the order of building,
  5 how parts are fitted, 11.1 upgrades). 04 is the technical plan (5.3 and 13.1 for the car).
- `code/`: the game's code that uses the car. `VehicleCatalog`, `Chassis` and `WheelRig` say how the wheels turn
  and move. `DrivingCamera` and `VehicleSharedService` say where the camera is, for the driver and the passengers. `buildStandInKettu` is the block car that the game uses
  now, with the places of the seats and the dashboard. `Parts` lists every part. `_WorkCamera` is the close
  camera for working on the car.
- `view.py`: takes pictures from anywhere, in about 5 to 10 seconds each. Its first lines explain it. Run it
  like this, with your own folder in place of h5:

  `bash "LAPTOP_SCRATCH/bodycheck2/frozen/assets/models/scripts/blender.sh" -b --factory-startup -P "LAPTOP_SCRATCH/bodycheck2/view.py" -- "LAPTOP_SCRATCH/bodycheck2/h5/views.json" "LAPTOP_SCRATCH/bodycheck2/h5"`

## Rules

- Write only into your own folder. Everything else is read only, also the repository. No git command that
  changes something, no Roblox Studio, no browser, no downloads, no uploads.
- Blender only through `blender.sh`. It lets one Blender run at a time and waits for its turn. Never start
  blender.exe yourself, and never stop another program: they belong to other people's work. Keep each run under
  two minutes, and don't run Blender where plain Python with numpy does it (`python` has numpy and Pillow).
- Use full paths and never `cd` to another folder. No waiting with `sleep`.
- Measure or look before you claim something. Look at your pictures with the Read tool. For every finding give
  the place in the car's axes and the number or the picture that shows it. Say plainly what you did not check.
- Report what is really wrong or missing, ranked by how much a player would notice it. If something is fine, say
  so in one line. Don't fill up the list with matters of taste.
- `tools/`: a fast ray caster by an earlier helper, without Blender. `from fast import scene, cast, picture` in a
  script that has `sys.path.insert(0, "LAPTOP_SCRATCH/bodycheck2/tools")`.
  `scene(skip=("door_r", ...))` gives all triangles with their names, `cast(T, eye, directions)` gives distance,
  index and whether the ray met a front. It writes its small files into `tools/`, and that is fine. `picture`
  writes there too.
