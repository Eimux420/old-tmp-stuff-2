from t2b import *
import json
r=np.random.default_rng(8)
def go(name,state,P0,P1,n=250000,dist=6,ok=None,elr=(-.1,1.3),az=(0,6.283)):
    """rays from outside through places between P0 and P1 (the mouth), what they meet behind it"""
    T,L=states[state]; ta=np.array(P0)+r.random((n,3))*(np.array(P1)-np.array(P0)); a=r.uniform(*az,n); el=r.uniform(*elr,n); d=-np.stack([np.sin(a)*np.cos(el),np.sin(el),np.cos(a)*np.cos(el)],1); O=ta-d*dist; k=O[:,1]>.1; ta,d,O=ta[k],d[k],O[k]
    t,I,F=cast(T,O,d); past=t>dist+.01; lab=np.array([L[i] if i>=0 else "NOTHING" for i in I]); c=Counter(lab[past]); print(name,"| rays past the mouth",past.sum(),c.most_common(9)); return T,L,ta,d,O,t,lab,past
# axle slots seen from the side with and without wheels
for st in("first day","shut"): 
    x=go("slot in the right rear arch from outside, "+st,st,(1.81,.62,3.97),(1.81,1.6,4.60),az=(.5,2.6),elr=(-.05,.5))
# see through whole car: level rays from the side in day one, below y 3
T,L=states["first day"]; y,z=np.meshgrid(np.arange(.63,3.0,.01),np.arange(-6.7,7.3,.01),indexing="ij"); O=np.stack([np.full(y.size,9.),y.ravel(),z.ravel()],1); t,I,F=cast(T,O,np.tile([-1.,0,0],(len(O),1))); q=I<0; print("first day, level from the right: open all the way through",q.sum()*1e-4,"studs2")
if q.any():
    for lo,hi in((-6.7,-5.6),(-5.6,-3),(-3,-1.9),(-1.9,2.3),(2.3,3.4),(3.4,5.6),(5.6,7.3)):
        w=q&(O[:,2]>=lo)&(O[:,2]<hi)
        if w.any(): print("   z",lo,hi,w.sum()*1e-4,"y",O[w][:,1].min().round(2),O[w][:,1].max().round(2),"z",O[w][:,2].min().round(2),O[w][:,2].max().round(2))
# bonnet seam
T,L=states["shut"]; y=6.; x,z=np.meshgrid(np.arange(-2.6,2.6,.005),np.arange(-6.62,-2.1,.005),indexing="ij"); O=np.stack([x.ravel(),np.full(x.size,6.),z.ravel()],1); t,I,F=cast(T,O,np.tile([0,-1.,0],(len(O),1))); Y=6-t; lab=np.array([L[i] for i in I]); low=(Y<2.68); print("bonnet seam from straight above: lowest thing seen",Y.min().round(3),Counter(lab[low]))
b=np.array(["onnet" in q for q in lab]).reshape(x.shape); 
w=(~b); print(" seam width front (z, at x=0,1,2):",[ (X_,round(float(((z[0]>-6.7)&(z[0]<-6.3)&w[int((X_+2.6)/.005)]&(Y.reshape(x.shape)[int((X_+2.6)/.005)]<2.75)).sum()*.005),3)) for X_ in(0,1,2)], "rear",[ (X_,round(float(((z[0]>-2.5)&w[int((X_+2.6)/.005)]&(Y.reshape(x.shape)[int((X_+2.6)/.005)]<2.75)).sum()*.005),3)) for X_ in(0,1,2)])
# rays through the seams that reach the bay
for nm,p0,p1 in(("bonnet right seam",(2.36,2.95,-6.2),(2.52,2.96,-2.4)),("bonnet front seam",(-2.2,2.90,-6.58),(2.2,2.93,-6.55)),("bonnet rear seam",(-2.4,3.1,-2.26),(2.4,3.17,-2.23))): go(nm,"shut",p0,p1,elr=(.1,1.5))
# door seams: the widest straight look past the jamb. from the eyes inside outwards
for e in eyes:
    D=[]; 
    for s in(-1,1):
        yy,zz=np.meshgrid(np.arange(.95,4.8,.01),np.arange(-2.1,2.3,.01),indexing="ij"); D.append(np.stack([np.full(yy.size,s*2.5),yy.ravel(),zz.ravel()],1)-e)
    D=np.concatenate(D); D/=np.linalg.norm(D,axis=1)[:,None]; t,I,F=cast(T,e,D); m=I<0; a=1.03/1.7; tt=(-2.05-e[2]+a*(e[1]-3.06))/(D[:,2]-a*D[:,1]); Y=e+D*tt[:,None]; ws=(tt>0)&(np.abs(Y[:,0])<2.45)&(Y[:,1]>3.1)
    print("eye",e,"daylight past the shut doors",(m&~ws).sum(),"of",len(D))
