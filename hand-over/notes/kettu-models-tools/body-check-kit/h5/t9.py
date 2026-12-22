from t5 import *
from rays import cast as cast_np
n0,A0=nrm(T0)
print("== nearly parallel faces, same way, <.015 (up to 11 deg)")
TT,LL=scene(); g={}
for a,h,i,q,x in coplanar(TT,LL,cosmin=.98): g.setdefault((LL[i],LL[q]),[]).append((a,h,*x))
for k_,v in g.items(): v=np.array(v); print("  ",k_,len(v),"area %.3f"%v[:,0].sum(),"h %.4f..%.4f"%(np.abs(v[:,1]).min(),np.abs(v[:,1]).max()),v[:,2:].min(0).round(2),v[:,2:].max(0).round(2))
print("== normals on flat panels")
j,m=load(); at,ix,_,_=m["Shell"][1][0]; G=at["POSITION"][ix].astype(float); NN=at["NORMAL"][ix].astype(float); fn,a=nrm(G); s=np.load(B+"kettu_shell.npz")["Shell_surface"]
ang=np.degrees(np.arccos(np.clip(np.einsum('ijk,ik->ij',NN,fn),-1,1)))
for i in np.where((s=="paint")&(ang.max(1)>8))[0]: print("  paint area %.4f"%a[i],ang[i].round(1),"n",fn[i].round(2),G[i].min(0).round(2),G[i].max(0).round(2))
for nm in("grille","arch"):
    fl=(s==nm)&(np.abs(fn).max(1)>.9999)&(ang.max(1)>1); print("  ",nm,"axis-flat faces with a turned corner",fl.sum(),"over 8",(fl&(ang.max(1)>8)).sum())
    for i in np.where(fl)[0][:14]: print("     area %.3f"%a[i],ang[i].round(1),fn[i].round(2),G[i].min(0).round(2),G[i].max(0).round(2))
print("== cushion and hump"); 
print(" tunnel top over the pan: ",[(z,[round(3-cast(T0,np.array([x,3.,z]),np.array([[0,-1.,0]]))[0][0],3) for x in(0,.3,.44,.46,.5,.6,1.0)]) for z in(1.8,2.5,2.7,3.0,3.3)])
C=lambda lo,hi:free(lo,hi)
for x0 in(0.0,.15,.45): 
    for zc in(2.3,2.4,2.5,2.7,2.85): print(" hips x %.2f-%.2f z %.2f-%.2f y1.10-1.9"%(x0,x0+2,zc-.5,zc+.5),C((x0,1.10,zc-.5),(x0+2,1.9,zc+.5)))
for top in(3.5,3.6,3.7):
    ok=[zc for zc in np.arange(2.0,3.4,.05) if C((.55,1.1+top-1.2,zc-.6),(1.75,1.1+top,zc+.6))=="free"]; print(" head 1.2 cube top",top,"free for centre z",np.round(ok[-1],2) if ok else "never")
print("== driveshaft")
def cyl2(p,q,r): q=np.array(q,float)+[1e-4,1e-4,0]; return cyl(p,q,r)
for y0 in(.85,.95,1.036):
    row=[]
    for up in(-.347,0,.05,.1,.15,.2,.286,.35): S=cyl2((0,y0,-1.2),(0,1.036+up,4.1),.14); h=tri_hits(S,T0); row.append((up,"hit "+",".join(sorted({L0[b][8:] for (a_,b),_ in h})) if h else "free"))
    print("  front end y",y0,row)
for z in(-1.0,0,1,2,3,3.5,3.7): r_=room((0,.9,z)); print("   tunnel hollow at z",z,"ceiling %.3f half width at y .9 %.3f"%(.9+r_["+y"][0],r_["+x"][0]), "at 1.15 %.3f"%room((0,1.15,z))["+x"][0])
print("== near plane, fine")
T,L=states["shut"]
for e in eyes[1::2]:
    best=(9,)
    for yaw in np.arange(0,131,2.5):
        for pit in np.arange(-40,41,5):
            yy,pp=np.radians(yaw),np.radians(pit); f=np.array([np.sin(yy)*np.cos(pp),np.sin(pp),-np.cos(yy)*np.cos(pp)]); rr=np.array([np.cos(yy),0,np.sin(yy)]); u=np.cross(rr,f); hh=np.tan(np.radians(37.5)); K_=np.array([(x*hh*2.22,y*hh) for x in(-1,1) for y in(-1,-.5,0,.5,1)]); d=f+K_[:,:1]*rr+K_[:,1:]*u
            t,I,F=(lambda r:(r[0],r[1],r[2]))(cast_np(T,e,d)); q=t.argmin(); best=min(best,(round(float(t[q]),3),yaw,pit,L[I[q]],(e+d[q]*t[q]).round(2).tolist()))
    print("  ",e,best)
