import os,sys; sys.path.insert(0,os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'tools'))
sys.dont_write_bytecode=True
from fast import *
def nrm(T):
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); a=np.linalg.norm(n,axis=1); return n/np.maximum(a,1e-15)[:,None],a/2
def clip(P,Q):
    # polygon intersection of convex 2D polys (ccw)
    out=list(P)
    for i in range(len(Q)):
        a,b=Q[i],Q[(i+1)%len(Q)]; inp=out; out=[]
        if not inp: return []
        sd=lambda p:(b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])
        for j in range(len(inp)):
            p,q=inp[j],inp[(j+1)%len(inp)]; s,t=sd(p),sd(q)
            if s>=0: out.append(p)
            if (s>=0)!=(t>=0): out.append(p+(q-p)*s/(s-t))
    return out
def area(P):
    if len(P)<3: return 0
    P=np.array(P); x,y=P[:,0],P[:,1]; return abs((x*np.roll(y,-1)-y*np.roll(x,-1)).sum())/2
def coplanar(T,L,dist=.015,cosmin=.999,opposite=False):
    n,A=nrm(T); lo,hi=T.min(1)-dist,T.max(1)+dist; res=[]
    for i in range(len(T)):
        if A[i]<1e-6: continue
        c=n[i+1:]@n[i]; c=-c if opposite else c
        k=np.where((c>cosmin)&(lo[i+1:]<=hi[i]).all(1)&(hi[i+1:]>=lo[i]).all(1))[0]+i+1
        if len(k)==0: continue
        u=T[i,1]-T[i,0]; u/=np.linalg.norm(u); v=np.cross(n[i],u)
        P=np.stack([T[i]@u,T[i]@v],1)
        for q in k:
            Q=np.stack([T[q]@u,T[q]@v],1)
            if opposite: Q=Q[::-1]
            I=clip(list(P),list(Q)); a=area(I)
            if a>1e-5:
                ce=np.mean(I,0); p0=ce[0]*u+ce[1]*v; 
                d=((T[q,0]-T[i,0])@n[i])
                # local distance at centre
                x=p0+n[i]*(T[i,0]@n[i]); h=((T[q,0]-x)@n[q])/(n[i]@n[q])
                if abs(h)<dist: res.append((a,h,i,q,x))
    return res
def tri_hits(TA,TB,eps=1e-6):
    """pairs of triangles that cross: edges of one through the other. returns points"""
    out=[]
    for X,Y,sw in((TA,TB,0),(TB,TA,1)):
        n=np.cross(Y[:,1]-Y[:,0],Y[:,2]-Y[:,0]); yl,yh=Y.min(1),Y.max(1)
        S=np.concatenate([X[:,[0,1]],X[:,[1,2]],X[:,[2,0]]]); ids=np.tile(np.arange(len(X)),3)
        lo,hi=S.min(1),S.max(1)
        # box filter
        g=((lo[:,None]<=yh[None]+eps)&(hi[:,None]>=yl[None]-eps)).all(2); a,b=np.where(g)
        if len(a)==0: continue
        p,q=S[a,0],S[a,1]; N=n[b]; L=np.linalg.norm(N,axis=1); 
        sp=np.einsum('ij,ij->i',p-Y[b,0],N)/L; sq=np.einsum('ij,ij->i',q-Y[b,0],N)/L
        k=(sp*sq<0)&(np.abs(sp)>eps)&(np.abs(sq)>eps); a,b,p,q,sp,sq=a[k],b[k],p[k],q[k],sp[k],sq[k]
        x=p+(q-p)*(sp/(sp-sq))[:,None]; Yb=Y[b]; nb=n[b]; ok=np.ones(len(a),bool)
        for i in range(3):
            e=Yb[:,(i+1)%3]-Yb[:,i]; ok&=np.einsum('ij,ij->i',np.cross(e,x-Yb[:,i]),nb)/np.linalg.norm(nb,axis=1)/np.linalg.norm(e,axis=1)>eps
        for i,b1,pt in zip(ids[a[ok]],b[ok],x[ok]): out.append(((i,b1) if not sw else (b1,i),pt))
    return out
def rot(axis,deg):
    a=np.radians(deg); x,y,z=axis; c,s=np.cos(a),np.sin(a); K=np.array([[0,-z,y],[z,0,-x],[-y,x,0]]); return np.eye(3)+s*K+(1-c)*K@K
HINGE={"door_l":((-2.8,2,-1.97),(0,1,0),-65),"door_r":((2.8,2,-1.97),(0,1,0),65),"bonnet":((0,3.22,-2.26),(1,0,0),55)}
PARTS=dict(np.load(B+"parts_closed.npz"))
def part(slot,f=0.):
    T=np.concatenate([v for k,v in PARTS.items() if k.startswith(slot)])
    if slot in HINGE and f:
        o,ax,d=HINGE[slot]; T=(T-np.array(o))@rot(ax,d*f).T+np.array(o)
    return T
def body():
    T,L=scene(skip=("door","bonnet","wheel","battery","carb")); return T,L
