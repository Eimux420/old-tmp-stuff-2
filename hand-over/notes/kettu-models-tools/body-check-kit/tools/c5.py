from fast import *; from collections import Counter; import time
T,L=scene(); D=sphere(1000000); 
rows={}
for who,e in dict(driver=(-1.15,3.95,-.15),front=(1.15,3.95,-.15),rl=(-1.15,3.95,2.2),rr=(1.15,3.95,2.2)).items():
    t0=time.time(); e=np.array(e); t,I,F=cast(T,e,D); print("==",who,round(time.time()-t0,1),"s; back",(~F&(I>=0)).sum(),Counter(L[I[~F&(I>=0)]]))
    print(Counter(np.where(I>=0,L[I],"NOTHING")))
    esc=I<0; d=D[esc]; n=np.array([0,-1.03,1.70]); s=((np.array([0,3.06,-2.05])-e)@n)/(d@n); p=e+d*s[:,None]
    w=(s>0)&(p[:,1]>3.1)&(p[:,1]<4.8)&(np.abs(p[:,0])<2.45); d=d[~w]
    q=e+d*((np.sign(d[:,0])*2.45-e[0])/d[:,0])[:,None]
    print("escape not windscreen",len(d),"sr",len(d)/1e6*4*np.pi, "left",(d[:,0]<0).sum())
    for a in(-1,1):
        k=np.sign(d[:,0])==a
        for zr in((-3,0),(0,4)):
            kk=k&(q[:,2]>zr[0])&(q[:,2]<zr[1])
            if kk.any(): print("  side",a,"at x=2.45: y",q[kk,1].min().round(3),q[kk,1].max().round(3),"z",q[kk,2].min().round(3),q[kk,2].max().round(3),kk.sum())
