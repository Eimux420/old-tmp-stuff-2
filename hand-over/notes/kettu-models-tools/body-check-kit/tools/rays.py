from glb import *
def scene(skip=()):
    j,m=load(); z=np.load(B+"kettu_shell.npz"); p=np.load(B+"parts_closed.npz")
    T=[];L=[]
    for n in("Shell","Glass"):
        at,ix,_,_=m[n][1][0]; T.append(at["POSITION"][ix].astype(float)); L+= [f"{n}/{b}/{s}" for b,s in zip(z[n+"_block"],z[n+"_surface"])]
    for k in p.files:
        if any(k.startswith(s) for s in skip): continue
        T.append(p[k]); L+=[k]*len(p[k])
    return np.concatenate(T),np.array(L)
def cast(T,O,D,far=1e9,near=1e-6):
    """first hit: distance, index, front?"""
    O=np.broadcast_to(O,D.shape); a=T[:,0]; e1=T[:,1]-a; e2=T[:,2]-a; N=np.cross(e1,e2)
    t=np.full(len(D),np.inf); I=np.full(len(D),-1); 
    for s in range(0,len(D),1500):
        o=O[s:s+1500];d=D[s:s+1500]
        # det = -d.N
        det=-(d@N.T)
        # o-a
        oa=o[:,None]-a[None]
        q=np.cross(oa,d[:,None])   # (r,t,3)
        with np.errstate(divide="ignore",invalid="ignore"):
            u=np.einsum('rtk,tk->rt',q,e2)/det; v=-np.einsum('rtk,tk->rt',q,e1)/det
            tt=np.einsum('rtk,tk->rt',oa,N)/det
        ok=(np.abs(det)>1e-12)&(u>=-1e-9)&(v>=-1e-9)&(u+v<=1+1e-9)&(tt>near)&(tt<far)
        tt=np.where(ok,tt,np.inf); i=tt.argmin(1); r=np.arange(len(d))
        t[s:s+1500]=tt[r,i]; I[s:s+1500]=np.where(np.isfinite(tt[r,i]),i,-1)
    F=np.where(I>=0,np.einsum('ij,ij->i',D,N[I])<0,True)
    return t,I,F
def sphere(n):
    i=np.arange(n)+.5; y=1-2*i/n; p=np.pi*(1+5**.5)*i; r=np.sqrt(1-y*y)
    return np.stack([r*np.cos(p),y,r*np.sin(p)],1)
