from t3 import *
from t2b import wind,states
import math
S=.28; g=9.81
for n,h in(("front",1.4),("rear",1.6)):
    w=2*math.pi*h; dr=g/w/w
    (lambda *a:None)(n,"droop studs",dr/S,"bump",.08/S,"comp at n rest loads (no anti-roll)",{q:round(((q-1)*dr+.8)/11/S,3) for q in(2,3,4,6,10)}, "load at bump stop",(.08+dr)/dr)
sl=math.tan(math.radians(35)); inn,out=[math.degrees(math.atan(2.4*sl/(2.4-s*.66*sl))) for s in(1,-1)]; (lambda *a:None)("steer inner",inn,"outer",out)
FR=9.81/(2*math.pi*1.4)**2/S; RR=9.81/(2*math.pi*1.6)**2/S
def wheel(slot,up,st):
    c=np.array({"wheel_fl":(-2.357,1.036,-4.286),"wheel_fr":(2.357,1.036,-4.286),"wheel_rl":(-2.357,1.036,4.286),"wheel_rr":(2.357,1.036,4.286)}[slot])
    # steer above 0 to the right: Angles(0,-steer,0)
    T=(part(slot)-c); T=T@rot((0,1,0),-st).T; return T+c+np.array([0,up,0])
A=np.array(["w"]*3000)

def cyl(c0,c1,r,n=24):
    c0,c1=np.array(c0,float),np.array(c1,float); a=np.linspace(0,2*np.pi,n,endpoint=False); ax=(c1-c0)/np.linalg.norm(c1-c0); u=np.cross(ax,[0,0,1.]); u/=np.linalg.norm(u); v=np.cross(ax,u); r/=np.cos(np.pi/n)
    R=r*(np.cos(a)[:,None]*u+np.sin(a)[:,None]*v); P,Q=c0+R,c1+R; T=[]
    for i in range(n): j=(i+1)%n; T+=[[P[i],P[j],Q[j]],[P[i],Q[j],Q[i]],[c0,P[j],P[i]],[c1,Q[i],Q[j]]]
    return np.array(T)

states_shut=states['shut']
