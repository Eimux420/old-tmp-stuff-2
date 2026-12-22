from lib import *
from collections import Counter,defaultdict
T0,L0=body(); rng=np.random.default_rng(1)
WH=("wheel_fl","wheel_fr","wheel_rl","wheel_rr","battery","carb")
def make(slots,f=0):
    t=[T0];l=list(L0)
    for s in slots:
        for k in PARTS:
            if k.startswith(s):
                q=PARTS[k]
                if s in HINGE and f: o,ax,d=HINGE[s]; q=(q-np.array(o))@rot(ax,d*f).T+np.array(o)
                t.append(q); l+=[k]*len(q)
    return np.concatenate(t),np.array(l)
states={"shut":make(WH+("door_l","door_r","bonnet")),"first day":make(("door_l",)),"open":make(WH+("door_l","door_r","bonnet"),1.)}
eyes=[np.array(e,float) for e in((-1.15,3.95,-.15),(1.15,3.95,-.15),(-1.15,3.95,2.2),(1.15,3.95,2.2))]
def inside_solid(T,E):
    d=np.array([.1234,.9812,.0567]);d/=np.linalg.norm(d); t,I,F=cast(T,E,np.tile(d,(len(E),1))); return (I>=0)&~F
dirs=sphere(40000)
for n,(T,L) in states.items():
    print("==",n,len(T)); G=np.array(["lass" in l and ("Glass" in l or "glass" in l) for l in L])
    N,A=nrm(T); isg=np.array([("Glass" in l) for l in L])
    # outside eyes
    E=[]
    while len(E)<700:
        r=rng.uniform(3,16); a=rng.uniform(0,2*np.pi); y=rng.uniform(.15,8); p=np.array([r*np.sin(a),y,r*np.cos(a)*1.2])
        if abs(p[0])<3 and abs(p[2])<7.6 and y<5.1: continue
        E.append(p)
    # close ones: 0.5..2 off the skin
    k=rng.choice(len(T),500,p=A/A.sum()); w=rng.random((500,2)); f=w.sum(1)>1; w[f]=1-w[f]
    C=T[k,0]+w[:,:1]*(T[k,1]-T[k,0])+w[:,1:]*(T[k,2]-T[k,0])+N[k]*rng.uniform(.3,2,(500,1)); C=C[C[:,1]>.1]
    C=C[~inside_solid(T,C)]; E=np.array(E+list(C))
    # targets: weighted on faces
    m=600; k=rng.choice(len(T),len(E)*m); w=rng.random((len(k),2)); f=w.sum(1)>1; w[f]=1-w[f]
    P=T[k,0]+w[:,:1]*(T[k,1]-T[k,0])+w[:,1:]*(T[k,2]-T[k,0]); O=np.repeat(E,m,0); D=P-O; D/=np.linalg.norm(D,axis=1)[:,None]
    t,I,F=cast(T,O,D); b=(I>=0)&~F
    print("outside eyes",len(E),"rays",len(D),"first meets a back:",b.sum(),"none hit",(I<0).sum())
    for l,c in Counter(L[I[b]]).most_common(8): q=b&(L[I]==l); X=(O+D*t[:,None])[q]; print("   back",l,c,X.min(0).round(2),X.max(0).round(2))
    # from inside
    for e in eyes:
        t,I,F=cast(T,e,dirs); b=(I>=0)&~F; miss=I<0; X=e+dirs*t[:,None]
        front=miss&(dirs[:,2]<0)
        # windscreen opening: crossing point between belt and rail
        s=(1.05/1.7); # plane z=-2.05+ (y-3.06)*1.03/1.7
        a=1.03/1.7; tt=(-2.05-e[2]+a*(e[1]-3.06))/(dirs[:,2]-a*dirs[:,1]); Y=e+dirs*tt[:,None]; ws=(tt>0)&(np.abs(Y[:,0])<2.45)&(Y[:,1]>3.1)&(Y[:,1]<4.75)
        print(" seat",e,"backs",b.sum(),"escape not through windscreen",(miss&~ws).sum(),"of",len(dirs), [ (dirs[i]).round(2).tolist() for i in np.where(miss&~ws)[0][:6]])
        c=Counter(L[I[(I>=0)&~isg[I]&~ws]]); print("   sees",{k.replace('Shell/0/',''):v for k,v in c.items()})
    # near plane: least depth in any seat view
