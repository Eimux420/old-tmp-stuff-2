"""How thick the walls of the body are: from many places on its skin straight in to the other side."""
from fast import *
T, L = scene(); k = np.char.startswith(L.astype(str), "Shell/0/"); T, L = T[k], L[k]
n = np.cross(T[:,1]-T[:,0], T[:,2]-T[:,0]); A = np.linalg.norm(n, axis=1)/2; n /= 2*A[:,None]
rng = np.random.default_rng(2); P, K = [], []
for i in range(len(T)):
    m = int(np.clip(A[i]*400, 20, 4000)); r = rng.random((m,2)); f = r.sum(1) > 1; r[f] = 1-r[f]
    P.append(T[i,0]+r[:,:1]*(T[i,1]-T[i,0])+r[:,1:]*(T[i,2]-T[i,0])); K.append(np.full(m, i))
P, K = np.concatenate(P), np.concatenate(K)
t, I, F = cast(T, P-n[K]*1e-5, -n[K])
# Only the two sides of one wall: the other face looks the opposite way.
wall = (I >= 0) & ~F & (np.einsum('ij,ij->i', n[I], n[K]) < -.5)
print("places", len(P), "nothing behind", (I < 0).sum())
seen = {}
for q, d, a, b in zip(P[wall], t[wall], K[wall], I[wall]):
    if d < 0.075 and q[0] > 0:
        key = tuple(sorted((L[a].split("/")[-1], L[b].split("/")[-1]))) + (tuple(np.abs(n[a]).round(0).astype(int)),)
        seen.setdefault(key, []).append((d, *q))
for key, v in sorted(seen.items(), key=lambda kv: min(x[0] for x in kv[1])):
    v = np.array(v); print(key, "thinnest %.3f" % v[:,0].min(), "places", len(v), "box", v[:,1:].min(0).round(2), v[:,1:].max(0).round(2))
