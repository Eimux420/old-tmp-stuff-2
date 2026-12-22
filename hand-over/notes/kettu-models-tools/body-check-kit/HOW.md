# How to check the Kettu's body again

The scripts of the checks of 22 December 2026, by me and three helpers. They read a copy of the models, so
the repo stays free for work while they run. Every path in them points to my old scratch folder:
`LAPTOP_SCRATCH/bodycheck2/`. Copy this folder to a new
place first and replace that path in all files.

In the new place, `$KIT` below:

1. Copy `assets/models` of the branch to `$KIT/frozen/assets/models`.
2. `bash $KIT/frozen/assets/models/scripts/blender.sh -b --factory-startup -P $KIT/make_file.py -- $KIT/frozen/assets/models/scripts $KIT`
   writes the body as it would go to Roblox. The same line with `parts_file.py` writes set 1 in its slots.
3. `python $KIT/tools/<name>.py`, without Blender. `c5` looks for holes from the four seats, `c7` for faces that
   flicker, `c8` for soft shades on flat panels, `thin` for thin walls.
4. `python $KIT/h5/<name>.py`: `t2` holes from outside in three states, `t3` doors and bonnet while they open,
   `t4` wheels and axle on their way up and down, `t5` room for later parts, `t8` slots unchanged, `t10` light
   through the seams.
5. `python $KIT/mine/places.py $KIT/mine/blocks.txt` measures the room of a plain block for each later part.
6. `view.py` takes pictures from any place. Its first lines say how. `mine/*.json` and `h5/*.json` have the
   cameras that found something.
