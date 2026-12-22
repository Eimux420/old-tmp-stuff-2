# First Kettu models: hand-over

Written by the model maker's side session (Phase 0, order 2) on 22 December 2026.

## Where it is

- Pull request 14, branch `kettu-models-1`. The developer merged it on 22 December 2026, so all of it
  is on `main`.
- For the coders: `assets/models/Models done.md`, section "For the coders". What was agreed:
  `docs/specs/kettu-models-1.md`.
- The finished parts are `assets/models/rbxm/*.rbxm`: `wheel_steel`, `battery_std`, `carb_single`,
  `door_l`, `door_r`, `bonnet_steel`. Pictures: `assets/models/pictures`.

## For Coder A

**The left wheels on the driving car.** With the half turn of the slot in `C0` of the `Motor6D` they
roll backwards. The turn belongs in `C1`. `Models done.md` has the lines ("Wheels that roll").

## For Coder B

**First the two rules in `Models done.md`, "For the coders".** Disconnect Rojo in Studio, then pull,
then connect again, or the parts come in empty. And ask the developer before a window connects with
the doors and the bonnet in it, because Studio may store one more file in the developer's account.
The wheel, the battery and the carburettor can go in first without that risk, with a line for each.

I read your part system as it is in `main` (0a954e3) and made the files fit it. The six points are
still right in 9617cc1.
`PartServerService:AddPart(record, model)` should take a clone of each as it is: a `PrimaryPart` with
`Mount`, `Bolt1` and so on, as many bolts as `Parts.luau` says, and a `Hold` attribute. I tried your
rules by hand in my own window (hands, slot, let go). I didn't run your code with my models. These six
things in your code need a look before the real parts go in:

1. **The ghost has to lose the pictures.** `newCopy` in `_Ghost.luau` sets `Color`, and a `TextureID`
   hides that. The battery, the carburettor and the wheel had no green at all. Two lines in the loop
   cure it: `TextureID = ""` on each MeshPart, and destroy each `SurfaceAppearance` (tried).
2. **A door has two models.** `door` is one part type with `door_l` and `door_r`, and `FitRules` says
   Fits on both sides. Your code keeps one model for each part: `_Ghost.Show` copies the carried one
   and `PutInSlot` welds it on. So the ghost and the fitted part have to take the model with the
   slot's name. A loose door can be either. The ghost is made on the client, so the client has to be
   able to read both doors: keep the parts in ReplicatedStorage. `Models done.md` has the line for the
   project file, and I built a copy of `main` with it (all six came in whole). A door that changes
   sides has to keep its Model, because `fit` on the client waits for `At` on that one. Change what is
   inside it. `Models done.md` says how ("A door that changes sides"). Nobody has tried it yet.
3. **Measure a fitted part from its slot everywhere.** The comment at `PartConfig.Reach` says so, and
   `findFitted` on the server does it. Three other places measure to the PrimaryPart, and on the doors
   and the bonnet its middle is 2.2 studs from `Mount`: `_Offers.luau` (7 studs), `isInReach` on the
   client and `Update` on the server (8 studs each). So about 4 studs in front of the car "Work on
   bonnet" shows, and the server drops every turn. Change all three. If only the client changes,
   `Update` stops each turn at once for a player who works on the left door from in front of the left
   headlight.
4. **Two places put a wheel down by its pivot:** `layDown` in `_BoltTest/init.luau` and the rear
   wheels in `_TestCar.luau`. For the real wheel, add `* mount.CFrame:Inverse()` at the end of the
   place there too. Without it the rear wheels sit inside out and the loose ones lie on their face.
5. **The Work camera needs a first view of its own for some slots.** Today's shows all bolts of a wheel
   and of the open bonnet, but none of a door or the carburettor, and those of the battery only from
   the left side of the car. The numbers are in `Models done.md` ("First views in Work mode"), in
   degrees, as `_WorkCamera.luau` counts them. They replace the table that stood here, which left out
   that your camera moves up a little (`Lower`). On a small phone that hid a bolt of the carburettor.
6. **Something has to open the doors and the bonnet** before their bolts can be seen, and the bonnet
   for the battery and the carburettor too. File 04 says how they open: a player drags them by a
   handle (sections 7.1 and 7.2), and they turn on a Motor6D (section 5.3). No file says yet that Work
   mode opens them.

2 to 5 come from reading your code and from sums with my files, on a grey test car
without seats or a dashboard. Nobody has played them.

## For whoever plans the next steps

- **The driver sits on the left** (the developer decided it on 22 December). The design files don't
  say it, so it belongs in `Questions to decide.md`. I left that file alone.
- File 01, section 14.1, says the model of `door` is mirrored. Roblox can't mirror a mesh, so there
  are two models, and `corner_front` will need two as well.
- NORDIA is one letter away from the bank Nordea. One of the two helpers in the rude check thought
  of it. It is a name from the design files, so it is the developer's to change, or not.
- 46 of the Kettu's own 55 slots, with 44 part types, still need a model (file 01, section 14.1).
  After them come the 21 upgrade part types from the same section, and the broken versions.
- The old tyre of this set is a summer tyre, as file 06, section 6.1, wants for the barn wheels. The
  winter tyre and the studded tyre still need their own mesh. They go on the same rim.
- File 06, section 6.8, wants a dusty and a muddy look for the bonnet and the doors in Phase 3. The
  models have only the clean one.

## For the next model maker

- **Studio stores a texture pack by itself** each time `studio.py part` paints a part in a new window.
  One came through a connected Rojo too, so at least three are in the developer's account now. The
  developer hadn't said yes to them, because I didn't know it would happen. The saved `.rbxm` files
  use one of them, and nothing uses the other two. Their numbers are in `Models done.md`, "Found out".
  Tell the developer about the pack before you paint a new sheet.
- To show finished parts in Studio, don't run `part` again. Bring the `.rbxm` files in through Rojo,
  and connect after its server runs. That may store a pack too, so say so to the developer first. The
  scripts for the grey test car and the light are in `kettu-models-tools`.
- `bolt_sides.py` and `bolt_sides_fine.py` there work out from which side a camera sees all bolts, and
  `bolt_views.py` does it in the numbers of the game's Work camera. `wheels.luau` rolls the wheel on
  the driving car's joint. `break_models.py` and `break_rbxm.luau` make the broken copies for the two
  checkers.

## Still open

- No second player has seen the private meshes and pictures in a published place. Roblox's guide says
  the owner's own games may always use them. The first build with a part in Cold Start Staging shows it.
- Studio's Assistant rights are on **Everything**. The developer chose that on 22 December. The model
  maker used them only for the 9 agreed uploads.
- The account has an old warning from Roblox (14 December, not from this game). The developer knows and
  said go on.
