"""How narrow the faces of the body are, before and after: the ten narrowest of each."""
import sys, importlib.util
sys.dont_write_bytecode = True
S = sys.argv[sys.argv.index("--") + 1]; sys.path.insert(0, S)
import bmesh, bpy
import carve
from shared import empty_scene
real = bmesh.ops.triangulate
def look(bm, **more):
    if more.get("ngon_method") == "BEAUTY":
        out = sorted((2 * f.calc_area() / f.calc_perimeter(), f.calc_center_median().to_tuple(3), round(f.calc_area(), 5), len(f.verts)) for f in bm.faces)
        for one in out[:10]: print("NARROW", *one)
    return real(bm, **more)
for name, path in (("before", sys.argv[sys.argv.index("--") + 2]), ("now", S + "/part_shell.py")):
    empty_scene()
    spec = importlib.util.spec_from_file_location("shell_" + name, path); one = importlib.util.module_from_spec(spec); spec.loader.exec_module(one)
    print("NARROW ==", name)
    carve.bmesh.ops.__class__
    class Ops:
        def __getattr__(self, n): return look if n == "triangulate" else getattr(bmesh.ops, n)
    class B:
        ops = Ops()
        def __getattr__(self, n): return getattr(bmesh, n)
    carve.bmesh = B()
    one.build()
