from lib import *
from collections import Counter
src=open(B+"h5/t2.py").read().split("dirs=sphere")[0]; exec(src.replace("from lib import *",""))
def wind(T,P):
    a,b,c=[T[None,:,i]-P[:,None] for i in range(3)]; la,lb,lc=[np.linalg.norm(x,axis=2) for x in(a,b,c)]
    d=np.einsum('ptk,ptk->pt',a,np.cross(b,c)); e=la*lb*lc+(a*b).sum(2)*lc+(b*c).sum(2)*la+(c*a).sum(2)*lb
    return (2*np.arctan2(d,e)).sum(1)/4/np.pi
if __name__=="__main__":
  for n,(T,L) in states.items():
    N,A=nrm(T); E=[]
    while len(E)<900:
        r=rng.uniform(2.9,18); a=rng.uniform(0,2*np.pi); p=np.array([r*np.sin(a),rng.uniform(.15,9),r*np.cos(a)*1.2])
        if abs(p[0])<3 and abs(p[2])<7.6 and p[1]<5.1: continue
        E.append(p)
    k=rng.choice(len(T),900,p=np.sqrt(A)/np.sqrt(A).sum()); w=rng.random((900,2)); f=w.sum(1)>1; w[f]=1-w[f]
    C=T[k,0]+w[:,:1]*(T[k,1]-T[k,0])+w[:,1:]*(T[k,2]-T[k,0])+N[k]*rng.uniform(.2,2,(900,1)); C=C[C[:,1]>.1]; E=np.array(E+list(C))
    W=np.abs(np.concatenate([wind(T,E[i:i+100]) for i in range(0,len(E),100)])); inside=W>.5; E=E[~inside]
    m=900; k=rng.choice(len(T),len(E)*m); w=rng.random((len(k),2)); f=w.sum(1)>1; w[f]=1-w[f]
    P=T[k,0]+w[:,:1]*(T[k,1]-T[k,0])+w[:,1:]*(T[k,2]-T[k,0]); O=np.repeat(E,m,0); D=P-O; D/=np.linalg.norm(D,axis=1)[:,None]
    t,I,F=cast(T,O,D); b=(I>=0)&~F
    print(n,"eyes in the open",len(E),"thrown out",inside.sum(),"rays",len(D),"backs",b.sum())
    if b.sum(): print(Counter(L[I[b]]).most_common(6),"eyes",len(np.unique(np.where(b)[0]//m)), (O+D*t[:,None])[b][:5].round(3), O[b][:3])
