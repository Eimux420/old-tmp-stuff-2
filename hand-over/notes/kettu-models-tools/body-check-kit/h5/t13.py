from lib import *
T,L=body(); n,A=nrm(T)
print("faces at the pillar's foot, x>2.55, y 2.98-3.15, z -2.1..-1.85")
for i in range(1570):
    lo,hi=T[i].min(0),T[i].max(0)
    if ((hi>=[2.55,2.98,-2.1])&(lo<=[2.9,3.12,-1.9])).all() and (hi-lo).max()<.5: print(L[i][8:],"area %.4f"%A[i],n[i].round(2),T[i].round(3).tolist())
