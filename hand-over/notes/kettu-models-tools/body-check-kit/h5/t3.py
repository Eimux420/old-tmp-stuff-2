from lib import *
T0,L0=body()
def rep(h,LA,LB):
    if not h: return "free"
    X=np.array([x for _,x in h]); return f"{len(h)} crossings box {X.min(0).round(3)} {X.max(0).round(3)} {sorted({LA[a] for (a,b),_ in h})[:4]} {sorted({LB[b] for (a,b),_ in h})[:4]}"
def dist(TA,TB,n=30000,seed=0):
    # approx least distance by sampling A's points -> cheap: vertices+edge samples of A to triangles of B
    S=[TA.reshape(-1,3)]
    for i in range(3):
        for w in np.linspace(0,1,9)[1:-1]: S.append(TA[:,i]*(1-w)+TA[:,(i+1)%3]*w)
    P=np.unique(np.concatenate(S).round(4),axis=0); best=(9,None,None)
    for q in range(0,len(P),400):
        d,i=ptri(P[q:q+400],TB); k=d.argmin()
        if d[k]<best[0]: best=(d[k],P[q+k],i[k])
    return best
def ptri(P,T):
    a,b,c=T[:,0],T[:,1],T[:,2]; n=np.cross(b-a,c-a); n/=np.maximum(np.linalg.norm(n,axis=1),1e-15)[:,None]
    pa=P[:,None]-a[None]; h=np.einsum('ptk,tk->pt',pa,n); ins=np.ones(h.shape,bool); D=np.full(h.shape,1e9)
    for u,v in((a,b),(b,c),(c,a)):
        e=v-u; q=P[:,None]-u[None]; ins&=np.einsum('ptk,tk->pt',q,np.cross(n,e))>=0
        s=np.clip(np.einsum('ptk,tk->pt',q,e)/np.maximum((e*e).sum(1),1e-15),0,1); D=np.minimum(D,np.linalg.norm(q-s[...,None]*e[None],axis=2))
    D=np.where(ins,np.abs(h),D); i=D.argmin(1); return D[np.arange(len(P)),i],i
if __name__=="__main__":
    S=["door_l","door_r","bonnet"]; fixed={k:part(k) for k in("wheel_fl","wheel_fr","wheel_rl","wheel_rr","battery","carb")}
    LP={k:np.array([k]*5000) for k in S+list(fixed)}
    # parts vs body at rest
    for k,v in fixed.items(): print("rest",k,"body",rep(tri_hits(v,T0),LP[k],L0),"dist",[dist(v,T0)[0].round(4)])
    N=20
    for s in S:
        ds=[]
        for i in range(N+1):
            P=part(s,i/N); h=tri_hits(P,T0)
            if h: print(s,i/N,"BODY",rep(h,LP[s],L0))
            for k,v in fixed.items():
                h=tri_hits(P,v)
                if h: print(s,i/N,k,rep(h,LP[s],LP[k]))
            a=dist(P,T0); b=dist(T0,P); w=min(a,b,key=lambda x:x[0]); ds.append((round(w[0],4),i,np.round(w[1],2).tolist()))
        print(s,"distance to body each step",[d[0] for d in ds],"least",min(ds))
        # others shut and all combos
        for o in S:
            if o<=s: continue
            for i in range(0,N+1):
                for jx in (range(0,N+1,2)):
                    h=tri_hits(part(s,i/N),part(o,jx/N))
                    if h: print("PAIR",s,i,o,jx,rep(h,LP[s],LP[o]))
    print("bonnet vs door_l shut distance",dist(part("bonnet"),part("door_l"))[0], "both open",dist(part("bonnet",1),part("door_l",1))[0])
