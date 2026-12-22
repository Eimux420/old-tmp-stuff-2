from lib import *
T,L=body(); n,A=nrm(T)
for i in range(1570):
    P=T[i]
    if ((P.max(0)>=[2.3,3.05,-1.95])&(P.min(0)<=[2.45,3.13,-1.75])).all() and (P[:,1].max()-P[:,1].min())<.3 and np.abs(P[:,0]).min()>2.2 and P[:,0].min()<2.5: print(L[i][8:],"area %.4f"%A[i],n[i].round(2),P.round(3).tolist())
