"""Which room the places of later parts have in the body: each part is a plain block (low, high)."""
import os, sys
import numpy as np
K = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace(os.sep, '/') + '/'
sys.path.insert(0, K + "tools")
from fast import cast
z = np.load(K + "kettu_shell.npz"); p = np.load(K + "parts_closed.npz")
body = np.concatenate([z["Shell_triangles"], z["Glass_triangles"]])
rest = np.concatenate([p[k] for k in p.files])
def dots(tris, gap=0.02):
    rng = np.random.default_rng(3); out = []
    for t in tris:
        a, b, c = t; area = np.linalg.norm(np.cross(b - a, c - a)) / 2
        n = int(area / gap ** 2 * 2) + 8; r = rng.random((n, 2)); f = r.sum(1) > 1; r[f] = 1 - r[f]
        out.append(a + r[:, :1] * (b - a) + r[:, 1:] * (c - a))
        m = np.linspace(0, 1, 40)[:, None]
        out += [a + m * (b - a), b + m * (c - b), c + m * (a - c)]
    return np.concatenate(out)
B, R = dots(body), dots(rest)
def look(name, low, high):
    low, high = np.array(low, float), np.array(high, float)
    said = []
    for what, P in (("body", B), ("set 1", R)):
        inside = ((P > low + 0.004) & (P < high - 0.004)).all(1)
        if inside.any():
            q = P[inside]; said.append(f"{what} IN IT {inside.sum()} dots {q.min(0).round(2)} {q.max(0).round(2)}")
    free = []
    for axis, names in enumerate((("left", "right"), ("below", "above"), ("front", "behind"))):
        other = [i for i in range(3) if i != axis]
        near = ((B[:, other] > low[other]) & (B[:, other] < high[other])).all(1); v = B[near][:, axis]
        a = v[v <= low[axis] + 0.004]; b = v[v >= high[axis] - 0.004]
        free += [f"{names[0]} {low[axis] - a.max():.2f}" if len(a) else f"{names[0]} open", f"{names[1]} {b.min() - high[axis]:.2f}" if len(b) else f"{names[1]} open"]
    d = np.array([[0.3, 0.9, 0.2]]); d /= np.linalg.norm(d); t, i, f = cast(body, (low + high) / 2, d)
    solid = i[0] >= 0 and not f[0]
    print(f"{name:34s} {'SOLID ' if solid else ''}{'free' if not said else ' / '.join(said)}   |  " + ", ".join(free))
for name, low, high in eval(open(sys.argv[1], encoding="utf-8").read()): look(name, low, high)
