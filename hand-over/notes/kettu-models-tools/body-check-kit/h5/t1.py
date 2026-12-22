import os,sys; sys.path.insert(0,os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'tools'))
sys.dont_write_bytecode=True
from fast import *
from collections import Counter,defaultdict
j,m=load(); z=np.load(B+"kettu_shell.npz"); p=np.load(B+"parts_closed.npz")
print({k:(v[0].get("translation"),v[0].get("rotation"),v[0].get("scale"),len(v[1]),[(q[1].shape,list(q[0])) for q in v[1]]) for k,v in m.items()})
print("materials",j.get("materials"),[ (n.get("name"),n.get("mesh")) for n in j["nodes"]])
for n in("Shell","Glass"):
    at,ix,_,_=m[n][1][0]; G=at["POSITION"][ix].astype(float); Z=z[n+"_triangles"]
    print(n,len(G),len(Z),"in order max diff",np.abs(G-Z).max() if G.shape==Z.shape else None)
    blk=z[n+"_block"]; srf=z[n+"_surface"]; print(Counter(srf))
    a=np.linalg.norm(np.cross(Z[:,1]-Z[:,0],Z[:,2]-Z[:,0]),axis=1)/2; print("smallest areas",np.sort(a)[:6], "box",Z.min((0,1)),Z.max((0,1)))
    for b in np.unique(blk):
        t=G[blk==b]; key=np.round(t,4); ids={}; f=[[ids.setdefault(tuple(q),len(ids)) for q in tri] for tri in key]
        e=Counter((x[i],x[(i+1)%3]) for x in f for i in range(3)); bad=[k for k,c in e.items() if e.get((k[1],k[0]),0)!=c]
        multi=sum(c>1 for c in e.values()); vol=np.einsum('ij,ij->i',t[:,0],np.cross(t[:,1],t[:,2])).sum()/6
        deg=sum(len(set(x))<3 for x in f); dup=len(f)-len({frozenset(x) for x in f})
        print(" block",b,Counter(srf[blk==b]).most_common(2),len(t),"open edges",len(bad),"multi",multi,"vol %.4f"%vol,"degenerate",deg,"dup",dup)
        if bad:
            inv={v:k for k,v in ids.items()}; print([ (inv[a],inv[b]) for a,b in bad[:6]])
    # winding by ray parity
