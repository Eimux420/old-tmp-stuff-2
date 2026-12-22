from t2b import *
sys.path.insert(0,B+"frozen/assets/models/scripts"); import kettu_shape as k
from collections import defaultdict
T,L=states["shut"]; r=np.random.default_rng(5)
def poly(pts,n):
    pts=np.array(pts,float); out=[]
    for a,b in zip(pts,pts[1:]): 
        m=max(2,int(np.linalg.norm(b-a)/.02)); out.append(a+(b-a)*np.linspace(0,1,m)[:,None])
    return np.concatenate(out)
# door ring: outline of the closed door seen from the side -> rays from x=5 straight in, find where first hit is neither door nor paint
def scan(name,O,D,own):
    t,I,F=cast(T,O,D); lab=np.array([L[i].split("/")[-1] if i>=0 else "none" for i in I]); X=O+D*t[:,None]
    return t,lab,X
y,z=np.meshgrid(np.arange(.9,4.9,.004),np.arange(-2.2,2.4,.004),indexing="ij"); O=np.stack([np.full(y.size,5.),y.ravel(),z.ravel()],1); D=np.tile([-1.,0,0],(len(O),1))
t,lab,X=scan("door",O,D,"door_r"); print("straight at the right door:",Counter(lab)); 
for q in ("jamb","cabin","none","seal"):
    s=lab==q
    if s.any(): print("  ",q,s.sum()*.004**2,"studs2 box",X[s].min(0).round(2),X[s].max(0).round(2))
gapP=np.concatenate([X[(lab=="jamb")]]); gapP=gapP.copy()
s=(lab=="jamb"); pts=np.stack([np.interp(O[s][:,1],[.98,2.2,3.06,4.76],[2.7,2.8,2.66,2.32]),O[s][:,1],O[s][:,2]],1)
for f in (("door",pts),):
    n=600000; ta=pts[r.integers(len(pts),size=n)]; a=r.uniform(-1.45,1.45,n); el=r.uniform(-.5,1.2,n); d=-np.stack([np.cos(a)*np.cos(el),np.sin(el),np.sin(a)*np.cos(el)],1)
    O2=ta-d*6; ok=O2[:,1]>.1; O2,d,ta=O2[ok],d[ok],ta[ok]; t,lab,X=scan("x",O2,d,None)
    past=t>6.02; print("slanted through the door gap: rays",len(d),"deeper than the gap's mouth",past.sum(),Counter(lab[past]))
    for q in ("cabin","none","seal","glass","bay","under","arch"):
        s=past&(lab==q)
        if s.any(): 
            print("  ",q,s.sum(),"mouth places",ta[s].min(0).round(2),ta[s].max(0).round(2),"hit",X[s].min(0).round(2),X[s].max(0).round(2),"example mouth",ta[s][0].round(3),"dir",d[s][0].round(3))
            h=Counter(map(tuple,ta[s][:,1:].round(1))); print("     ",h.most_common(8))
# bonnet from above
x,z=np.meshgrid(np.arange(-2.8,2.8,.004),np.arange(-6.8,-2.0,.004),indexing="ij"); O=np.stack([x.ravel(),np.full(x.size,8.),z.ravel()],1); D=np.tile([0,-1.,0],(len(O),1))
t,lab,X=scan("b",O,D,None); c=Counter(lab); print("from above on the bonnet",c)
s=(lab!="Bonnet")&(X[:,1]<2.75); print("  gap hits",Counter(lab[s])); pts=np.stack([O[s][:,0],[k.deck(a,b) for a,b in zip(O[s][:,0],O[s][:,2])],O[s][:,2]],1)
n=400000; ta=pts[r.integers(len(pts),size=n)]; a=r.uniform(0,6.283,n); el=r.uniform(.15,1.55,n); d=-np.stack([np.cos(a)*np.cos(el),np.sin(el),np.sin(a)*np.cos(el)],1); O2=ta-d*6
t,lab,X=scan("x",O2,d,None); past=t>6.02; print("slanted: past",past.sum(),Counter(lab[past]))
for q in set(lab[past]):
    s=past&(lab==q); print("  ",q,s.sum(),"mouth",ta[s].min(0).round(2),ta[s].max(0).round(2),"hit",X[s].min(0).round(2),X[s].max(0).round(2))
# seat views: least depth along the view (Roblox near plane 0.5)
for e in eyes:
    best=(9,)
    for yaw in range(-130,131,10):
        for pit in range(-40,41,10):
            yy,pp=np.radians(yaw),np.radians(pit); f=np.array([np.sin(yy)*np.cos(pp),np.sin(pp),-np.cos(yy)*np.cos(pp)]); rr=np.array([np.cos(yy),0,np.sin(yy)]); u=np.cross(rr,f)
            h=np.tan(np.radians(37.5)); A2,B2=np.meshgrid(np.linspace(-h*2.22,h*2.22,23),np.linspace(-h,h,13)); d=f+A2.reshape(-1,1)*rr+B2.reshape(-1,1)*u
            t,I,F=cast(T,e,d); j=t.argmin(); best=min(best,(t[j],yaw,pit,L[I[j]],(e+d[j]*t[j]).round(2).tolist()))
    print("seat",e,"nearest depth in view",best)
