"""How thick the front spring may be: the room between the wheel, at each turn and height, and the body."""
import os, sys, numpy as np
K = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace(os.sep, '/') + '/'
z = np.load(K + "kettu_shell.npz"); p = np.load(K + "parts_closed.npz")
def dots(tris, gap=0.015):
    rng = np.random.default_rng(3); out = []
    for t in tris:
        a, b, c = t; area = np.linalg.norm(np.cross(b - a, c - a)) / 2
        n = int(area / gap ** 2 * 2) + 8; r = rng.random((n, 2)); f = r.sum(1) > 1; r[f] = 1 - r[f]
        out.append(a + r[:, :1] * (b - a) + r[:, 1:] * (c - a)); m = np.linspace(0, 1, 60)[:, None]
        out += [a + m * (b - a), b + m * (c - b), c + m * (a - c)]
    return np.concatenate(out)
W = dots(np.concatenate([p["wheel_fr.Tyre"], p["wheel_fr.Rim"]])); hub = np.array([2.357, 1.036, -4.286])
B = dots(z["Shell_triangles"]); B = B[(np.abs(B[:, 2] + 4.286) < 0.9) & (B[:, 0] > 0.9) & (B[:, 1] > 0.9) & (B[:, 1] < 2.38)]
for x in (1.62, 1.65, 1.67, 1.70, 1.75, 1.80, 1.86):
    near = 9
    for turn in np.radians(np.arange(-40.9, 41, 2.045)):
        c, s = np.cos(turn), np.sin(turn); q = W - hub; X, Z = c * q[:, 0] + s * q[:, 2], -s * q[:, 0] + c * q[:, 2]
        for up in (-0.453, 0, 0.286):
            y = q[:, 1] + hub[1] + up; k = (y > 1.45) & (y < 2.40)
            near = min(near, np.hypot(X[k] + hub[0] - x, Z[k]).min())
    wall = np.hypot(B[:, 0] - x, B[:, 2] + 4.286).min()
    print(f"spring around x {x}: tyre {near:.3f} away, body {wall:.3f} away, so at most {2 * min(near, wall):.2f} thick")
