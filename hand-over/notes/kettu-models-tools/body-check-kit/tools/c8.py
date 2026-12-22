from glb import *
j,m=load(); z=np.load(B+"kettu_shell.npz")
at,ix,_,_=m["Shell"][1][0]; P=at["POSITION"][ix].astype(float); V=at["NORMAL"][ix].astype(float)
su,bl=z["Shell_surface"],z["Shell_block"]
n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]); A=np.linalg.norm(n,axis=1)/2; n/=2*A[:,None]
print("normal length",np.linalg.norm(V,axis=2).min(),np.linalg.norm(V,axis=2).max())
dev=np.degrees(np.arccos(np.clip(np.einsum('tk,tvk->tv',n,V),-1,1)))
spread=np.degrees(np.arccos(np.clip(np.min([np.einsum('tk,tk->t',V[:,a],V[:,b]) for a,b in((0,1),(1,2),(0,2))],0),-1,1)))
print("max dev",dev.max(),"tris with dev>1:",(dev.max(1)>1).sum(),">5",(dev.max(1)>5).sum(),">10",(dev.max(1)>10).sum(),">20",(dev.max(1)>20).sum())
for s in np.unique(su):
    k=su==s; print(s,"area %.1f"%A[k].sum(),"area with corner dev>3: %.2f"%A[k&(dev.max(1)>3)].sum(),">8 %.2f"%A[k&(dev.max(1)>8)].sum())
# score: area * spread
for key,o in (("area*maxdev",np.argsort(-(A*dev.max(1)))),("dev",np.argsort(-dev.max(1)))):
    print("--",key); c=0
    for i in o:
        if P[i,:,0].mean()<0: continue
        print("%d %s A=%.3f dev=%s spread=%.1f n=%s c=%s size=%s"%(i,su[i],A[i],dev[i].round(1).tolist(),spread[i],n[i].round(2).tolist(),P[i].mean(0).round(2).tolist(),np.ptp(P[i],0).round(2).tolist())); c+=1
        if c>=45: break
