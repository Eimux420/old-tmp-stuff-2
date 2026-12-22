"""Writes the bare body the way the finished models are written: a .glb with the meshes Shell and Glass."""
import sys
sys.dont_write_bytecode = True
import os
SCRIPTS, OUT = sys.argv[sys.argv.index("--") + 1 :]
sys.path.insert(0, SCRIPTS)
import numpy as np
import part_shell, shared
shared.empty_scene()
made = part_shell.build(); meshes = made["meshes"]
things = [shared.make_mesh(name, shapes, None, "body_2", made["soft"]) for name, shapes in meshes.items()]
print("bytes", shared.save_glb(things, os.path.join(OUT, "kettu_shell.glb")))
table = {}
for name, shapes in meshes.items():
    corners, kinds, blocks = [], [], []
    for number, shape in enumerate(shapes):
        for face in shape:
            p = [tuple(q) for q in face.points]
            for i in range(1, len(p) - 1):
                corners.append((p[0], p[i], p[i + 1])); kinds.append(face.surface); blocks.append(number)
    table[name + "_triangles"] = np.array(corners, np.float64)
    table[name + "_surface"] = np.array(kinds)
    table[name + "_block"] = np.array(blocks)
    print(name, len(corners), "triangles,", len(shapes), "closed blocks")
np.savez(os.path.join(OUT, "kettu_shell.npz"), **table)
