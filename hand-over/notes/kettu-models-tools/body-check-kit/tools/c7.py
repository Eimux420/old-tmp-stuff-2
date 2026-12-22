from fast import *; from collections import defaultdict
T,L=scene(); G=np.array([ "/".join(l.split("/")[:2]) for l in L])
N=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); A=np.linalg.norm(N,axis=1)/2; N/=2*A[:,None]
rng=np.random.default_rng(1); LIM=.02
nS=sum(1 for l in L if l.startswith(("Shell","Glass")))
# samples: 2500 per sq stud on body, 400+ per tri min 12
P=[];K=[]
for i in range(len(T)):
    n=int(np.clip(A[i]*(3000 if i<nS else 1500),15,6000)); r=rng.random((n,2)); f=r.sum(1)>1; r[f]=1-r[f]
    P.append(T[i,0]+r[:,:1]*(T[i,1]-T[i,0])+r[:,1:]*(T[i,2]-T[i,0])); K.append(np.full(n,i))
P=np.concatenate(P);K=np.concatenate(K); w=A[K]/np.bincount(K)[K]
print(len(P))
O=P+N[K]*LIM; D=-N[K]; base=np.zeros(len(P)); alive=np.arange(len(P)); hits=defaultdict(list)
for step in range(5):
    t,I,F=cast(T,O[alive]+D[alive]*base[alive][:,None],D[alive]); tt=t+base[alive]
    ok=(I>=0)&(tt<2*LIM); al=alive[ok]; ii=I[ok]; tt=tt[ok]; f=F[ok]
    same=np.einsum('ij,ij->i',N[ii],N[K[al]])>.996
    use=same&(ii!=K[al])&((G[ii]!=G[K[al]])|(np.abs(tt-LIM)>1e-4))
    for a,i,q in zip(al[use],ii[use],tt[use]):
        if K[a]<nS or i<nS: hits[(L[K[a]],L[i])].append((LIM-q,w[a],*P[a],*N[K[a]]))
    base[al]=tt+1e-5; alive=al
for k,v in sorted(hits.items(),key=lambda kv:-sum(x[1] for x in kv[1])):
    v=np.array(v); print(k,"area %.4f"%v[:,1].sum(),"height of other above: %.4f..%.4f"%(v[:,0].min(),v[:,0].max()),"box",v[:,2:5].min(0).round(3),v[:,2:5].max(0).round(3),"n",np.unique(v[:,5:].round(1),axis=0)[:4].tolist())
import pickle; pickle.dump(dict(hits),open(H+"cop.pkl","wb"))
