from t3 import *
import math
S=.28; g=9.81
for n,h in(("front",1.4),("rear",1.6)):
    w=2*math.pi*h; dr=g/w/w
    print(n,"droop studs",dr/S,"bump",.08/S,"comp at n rest loads (no anti-roll)",{q:round(((q-1)*dr+.8)/11/S,3) for q in(2,3,4,6,10)}, "load at bump stop",(.08+dr)/dr)
sl=math.tan(math.radians(35)); inn,out=[math.degrees(math.atan(2.4*sl/(2.4-s*.66*sl))) for s in(1,-1)]; print("steer inner",inn,"outer",out)
FR=9.81/(2*math.pi*1.4)**2/S; RR=9.81/(2*math.pi*1.6)**2/S
def wheel(slot,up,st):
    c=np.array({"wheel_fl":(-2.357,1.036,-4.286),"wheel_fr":(2.357,1.036,-4.286),"wheel_rl":(-2.357,1.036,4.286),"wheel_rr":(2.357,1.036,4.286)}[slot])
    # steer above 0 to the right: Angles(0,-steer,0)
    T=(part(slot)-c); T=T@rot((0,1,0),-st).T; return T+c+np.array([0,up,0])
A=np.array(["w"]*3000)
# body near wheels only
def near(T,c): k=((T.max(1)>=c-1.7)&(T.min(1)<=c+1.7)).all(1); return T[k],L0[k]
for slot in("wheel_fr","wheel_rr"):
    c=part(slot).reshape(-1,3).mean(0); Tn,Ln=near(T0,c); fr=slot=="wheel_fr"; DR=FR if fr else RR
    steers=[-out,-out/2,0,inn/2,inn] if fr else [0]   # right wheel: right turn = inner
    for up in(-DR,0,.286,.35,.45,.55):
        row=[]
        for st in steers:
            W=wheel(slot,up,st); h=tri_hits(W,Tn); d=min(dist(W,Tn)[0],dist(Tn,W)[0]) if not h else 0; row.append((round(st,1),round(float(d),3),rep(h,A,Ln) if h else ""))
        print(slot,"up %.3f"%up,row,flush=True)
# axle & drum
def cyl(c0,c1,r,n=24):
    c0,c1=np.array(c0,float),np.array(c1,float); a=np.linspace(0,2*np.pi,n,endpoint=False); ax=(c1-c0)/np.linalg.norm(c1-c0); u=np.cross(ax,[0,0,1.]); u/=np.linalg.norm(u); v=np.cross(ax,u); r/=np.cos(np.pi/n)
    R=r*(np.cos(a)[:,None]*u+np.sin(a)[:,None]*v); P,Q=c0+R,c1+R; T=[]
    for i in range(n): j=(i+1)%n; T+=[[P[i],P[j],Q[j]],[P[i],Q[j],Q[i]],[c0,P[j],P[i]],[c1,Q[i],Q[j]]]
    return np.array(T)
for a,b in((0,0),(.286,.286),(.35,.35),(.45,.45),(.55,.55),(-RR,-RR),(.286,-RR),(-RR,.286),(.35,-RR),(.55,-RR)):
    P,Q=np.array([-2.357,1.036+a,4.286]),np.array([2.357,1.036+b,4.286]); X=cyl(P,Q,.2); h=tri_hits(X,T0); d=min(dist(X,T0)[0],dist(T0,X)[0])
    ax=(Q-P)/np.linalg.norm(Q-P); out_=[]
    for nm,s0,s1 in(("drum inner",-.29,.01),("drum mid",-.15,.15)):
        D=cyl(Q+ax*s0,Q+ax*s1,.45); hh=tri_hits(D,T0); out_.append((nm,rep(hh,A,L0) if hh else round(float(min(dist(D,T0)[0],dist(T0,D)[0])),3)))
        if a==b==0: out_.append(("rim/tyre",rep(tri_hits(D,part("wheel_rr")),A,A)))
    print("axle",round(a,3),round(b,3),rep(h,A,L0) if h else "free %.3f"%d,out_,flush=True)
