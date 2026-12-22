"""Thin triangles of the shell (right half), the thinnest first: python slivers.py <npz> [limit]"""
import sys
import numpy as np
z = np.load(sys.argv[1]); limit = float(sys.argv[2]) if len(sys.argv) > 2 else 0.02
T, S, B = z["Shell_triangles"], z["Shell_surface"], z["Shell_block"]
a, b, c = T[:, 0], T[:, 1], T[:, 2]; n = np.cross(b - a, c - a); area = np.linalg.norm(n, axis=1) / 2
longest = np.max([np.linalg.norm(b - a, axis=1), np.linalg.norm(c - b, axis=1), np.linalg.norm(a - c, axis=1)], 0)
thin = 2 * area / longest; n /= 2 * area[:, None]
k = (T[:, :, 0].min(1) >= -1e-6) & (thin < limit) & (B == 0)
print("triangles", len(T), "thin ones on the right half", k.sum(), "thinnest", thin[k].min().round(5) if k.any() else None)
for i in sorted(np.where(k)[0], key=lambda i: thin[i]):
    print(f"{S[i]:8s} thin {thin[i]:.4f} long {longest[i]:.2f} n {n[i].round(2).tolist()} low {T[i].min(0).round(3).tolist()} high {T[i].max(0).round(3).tolist()}")
