from lib import *
from collections import defaultdict
T,L=body(); k=np.array([l.startswith("Shell/0/") for l in L]); T,L=T[k],L[k]; n,A=nrm(T); rng=np.random.default_rng(3); P=[];K=[]
for i in range(len(T)):
    m=int(np.clip(A[i]*1500,40,6000)); r=rng.random((m,2)); f=r.sum(1)>1; r[f]=1-r[f]; P.append(T[i,0]+r[:,:1]*(T[i,1]-T[i,0])+r[:,1:]*(T[i,2]-T[i,0])); K.append(np.full(m,i))
P,K=np.concatenate(P),np.concatenate(K); t,I,F=cast(T,P-n[K]*1e-5,-n[K]); w=(I>=0)&((n[I]*n[K]).sum(1)<-.5)&(t<.06)
g=defaultdict(list)
for q,d,a,b in zip(P[w],t[w],K[w],I[w]):
    if q[0]>0: g[(tuple(sorted((L[a][8:],L[b][8:]))),tuple(np.abs(n[a]).round(1)))].append((d,*q))
for kk,v in sorted(g.items(),key=lambda x:min(q[0] for q in x[1])): v=np.array(v); print(kk,"min %.4f median %.4f"%(v[:,0].min(),np.median(v[:,0])),"below .03:",(v[:,0]<.03).sum(),len(v),"box",v[:,1:].min(0).round(2),v[:,1:].max(0).round(2))
print("== normals in the glb")
j,m=load(); 
for nm in("Shell","Glass"):
    at,ix,_,_=m[nm][1][0]; G=at["POSITION"][ix].astype(float); NN=at["NORMAL"][ix].astype(float); fn,a=nrm(G); z=np.load(B+"kettu_shell.npz"); s=z[nm+"_surface"]; bl=z[nm+"_block"]
    ln=np.linalg.norm(NN,axis=2); print(nm,"normal lengths",ln.min(),ln.max())
    ang=np.degrees(np.arccos(np.clip(np.einsum('ijk,ik->ij',NN/ln[...,None],fn),-1,1))); mx=ang.max(1)
    d=defaultdict(list)
    for i in range(len(G)): d[(s[i],bl[i])].append(i)
    for q,v in d.items(): print(q,"worst %.2f deg"%mx[v].max(),"over 8:",(mx[v]>8).sum(),"of",len(v))
    bad=np.where((mx>8)&(a>.002))[0]
    # flat panels in arch/grille: a triangle whose coplanar neighbours exist
    for i in bad[np.argsort(-a[bad])][:25]: print("  ",s[i],bl[i],"area %.3f"%a[i],"off %.1f"%mx[i],"n",fn[i].round(2),"box",G[i].min(0).round(2),G[i].max(0).round(2))
