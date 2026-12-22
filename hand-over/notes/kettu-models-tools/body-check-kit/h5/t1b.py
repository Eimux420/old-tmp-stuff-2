from lib import *
j,m=load(); z=np.load(B+"kettu_shell.npz")
for n in("Shell",):
    at,ix,_,_=m[n][1][0]; G=at["POSITION"][ix].astype(float); Z=z[n+"_triangles"]
    kg={frozenset(map(tuple,np.round(t,3))) for t in G}; kz={frozenset(map(tuple,np.round(t,3))) for t in Z}
    print(len(kg),len(kz),"only glb",len(kg-kz),"only npz",len(kz-kg))
    pts=lambda k:{p for t in k for p in t}
    print("verts same",pts(kg)==pts(kz))
    d=[i for i in range(len(G)) if frozenset(map(tuple,np.round(G[i],3))) not in kz]
    ng,ag=nrm(G); nz,az=nrm(Z)
    dd=[i for i in range(len(Z)) if frozenset(map(tuple,np.round(Z[i],3))) not in kg]
    print("area",ag[d].sum(),az[dd].sum(),"max normal diff in pair order",np.degrees(np.arccos(np.clip((ng*nz).sum(1),-1,1))).max(), [ (i,z['Shell_surface'][i],z['Shell_block'][i]) for i in d[:30]])
T,L=scene(); print(len(T))
r=coplanar(T,L)
from collections import defaultdict
g=defaultdict(list)
for a,h,i,q,x in r: g[(L[i],L[q])].append((a,h,*x))
print("SAME WAY within .015")
for k,v in g.items(): v=np.array(v); print(k,len(v),"area %.4f"%v[:,0].sum(),"h",v[:,1].min().round(4),v[:,1].max().round(4),"box",v[:,2:].min(0).round(2),v[:,2:].max(0).round(2))
# self crossing of the skin
S=T[np.array([l.startswith("Shell/0/") for l in L])]; h=[q for q in tri_hits(S,S)]; print("self crossings of the skin",len(h)//2,[x[1].round(3) for x in h[:6]])
