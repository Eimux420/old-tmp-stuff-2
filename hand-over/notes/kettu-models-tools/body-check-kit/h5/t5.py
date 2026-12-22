from t4lib import *
def bx(lo,hi):
    lo,hi=np.array(lo,float),np.array(hi,float); v=np.array([[lo[0] if i&1==0 else hi[0],lo[1] if i&2==0 else hi[1],lo[2] if i&4==0 else hi[2]] for i in range(8)])
    q=[(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)]; return np.array([v[[a,b,c]] for w in q for a,b,c in((w[0],w[1],w[2]),(w[0],w[2],w[3]))])
def free(lo,hi,T=T0,L=L0):
    X=bx(np.array(lo)+1e-4,np.array(hi)-1e-4); h=tri_hits(X,T); lo,hi=np.array(lo),np.array(hi)
    ins=((T>lo+1e-3)&(T<hi-1e-3)).all(2).any()
    r=rep(h,np.array(["b"]*12),L) if h else ("verts inside" if ins else "free")
    if r=="free":
        mid=(lo+hi)/2; w=wind(T,mid[None])[0]; r="free" if abs(w)<.5 else "IN SOLID"
    return r
def room(p,T=T0,L=L0):
    D=np.array([[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[0,0,1],[0,0,-1.]]); t,I,F=cast(T,np.array(p,float),D); return {n:(round(float(a),3),L[i] if i>=0 else "-") for n,a,i in zip(("+x","-x","+y","-y","+z","-z"),t,I)}
if __name__=="__main__":
    print("drum inside wheel", rep(tri_hits(cyl((2.056,1.036,4.286),(2.3565,1.036,4.286),.45),part("wheel_rr")),A,A))
    print("roof above the rear seat (y of the first face above y 1.2), by z and x")
    zs=[2.5,2.7,2.9,3.0,3.1,3.2,3.3,3.4,3.5]; xs=[0,.4,.8,1.0,1.15,1.4,1.7,2.0,2.2]
    for z in zs:
        o=np.array([[x,2.0,z] for x in xs]); 
        o[:,1]=3.05; t,I,F=cast(T0,o,np.tile([0,1.,0],(len(o),1))); print(z,[round(3.05+a,3) if f else "x" for a,f in zip(t,F)])
    for p in((0,1.1,3.0),(1,1.1,3.0),(1,2,3.0),(1,2.6,3.0),(1,1.1,2.3),(0,1.5,2.0)): print("room at",p,room(p))
    print("back of seat z at x=1 by y",[(y,round(2.8+cast(T0,np.array([1.,y,2.8]),np.array([[0,0,1.]]))[0][0],2)) for y in(1.0,1.3,1.6,2,2.4,2.6,2.8,2.95,3.05,3.2,3.6,4,4.4,4.6)])
    print("wheel arch box in the cabin: x of first face to the right from x=0, by y at z 3.0/3.6",[(z,y,round(cast(T0,np.array([0.,y,z]),np.array([[1.,0,0]]))[0][0],3)) for z in(2.6,3.0,3.4) for y in(1.0,1.4,2,2.4,2.6,2.9)])
    print("-- radiator"); 
    g=[]
    for z0 in np.arange(-6.7,-5.2,.02):
        for y0 in np.arange(.8,1.9,.05):
            if free((-.95,y0,z0),(.95,y0+1.3,z0+.3))=="free": g.append((round(z0,2),round(y0,2)))
    g=np.array(g); print("free radiator places z0,y0",g.min(0) if len(g) else None,g.max(0) if len(g) else None, [ (z,g[g[:,0]==z][:,1].min(),g[g[:,0]==z][:,1].max()) for z in np.unique(g[:,0])[::6]] if len(g) else "")
    for p in((0,2.1,-6.0),(0,1.5,-6.0),(0.9,2.1,-6.0),(0,2.55,-6.35),(1.0,2.55,-6.0),(0,1.0,-6.0),(1.1,1.2,-6.0)): print("room",p,room(p,*states_shut))
    print("ledge faces up near the radiator (bay/grille/under, y 1.8..3, z<-6)")
    n,Ar=nrm(T0)
    for i in np.where((n[:,1]>.9)&(T0[:,:,2].max(1)<-5.3)&(T0[:,:,1].min(1)>.8)&(T0[:,:,1].max(1)<2.8)&(T0[:,:,0].max(1)>0))[0]: print("   ",L0[i],T0[i].min(0).round(3),T0[i].max(0).round(3))
    print("-- tank/silencer")
    TW=np.concatenate([T0]+[part(k) for k in("wheel_rl","wheel_rr")]); LW=np.concatenate([L0,["wheel"]*(len(TW)-len(T0))])
    for gap in(.05,.0,.1):
        for z0 in np.arange(4.9,5.4,.05):
            for x0 in(-1.65,-1.6):
                a=free((x0,.72,z0),(x0+2.6,1.14,z0+1.75),TW,LW); b=free((x0+2.6+gap,.72,z0),(x0+3.1+gap,1.16,z0+1.75),TW,LW); 
                if a=="free"==b: print("   ok gap",gap,"x0",x0,"z0",z0.round(2))
    for p in((0,.9,5.8),(1.6,.9,5.8),(0,1.4,4.4)): print("room",p,room(p))
    print("-- leaf springs x1.5 (0.2 wide)")
    for lo,hi in(((1.4,.75,3.6),(1.6,.95,6.2)),((1.4,.95,3.6),(1.6,1.1,6.2)),((1.4,.95,3.8),(1.6,1.35,4.8))): print("  ",lo,hi,free(lo,hi,TW,LW))
    for z in np.arange(3.5,6.4,.2): t,I,F=cast(T0,np.array([1.5,.3,z]),np.array([[0,1.,0]])); print("   z %.1f roof above spring %.3f"%(z,.3+t[0]),L0[I[0]] if I[0]>=0 else "")
    print("-- shaft from gearbox to axle")
    for y0,y1 in((1.036,1.036),(1.2,1.036),(1.1,1.0),(.95,1.036)):
        S=cyl((0,y0,-2.3),(0,y1,4.1),.14); h=tri_hits(S,T0); print("  ",y0,y1,rep(h,A,L0) if h else ("free",round(float(min(dist(S,T0)[0],dist(T0,S)[0])),3)))
    for up in(.286,.35): S=cyl((0,1.1,-1.2),(0,1.036+up,4.1),.14); h=tri_hits(S,T0); print("   axle up",up,rep(h,A,L0) if h else ("free",round(float(min(dist(S,T0)[0],dist(T0,S)[0])),3)))
