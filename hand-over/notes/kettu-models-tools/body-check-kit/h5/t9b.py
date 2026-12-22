from t2b import *
from rays import cast as cast_np

T,L=states["shut"]
for e in eyes[1::2]:
    best=(9,)
    for yaw in np.arange(0,131,2.5):
        for pit in np.arange(-40,41,5):
            yy,pp=np.radians(yaw),np.radians(pit); f=np.array([np.sin(yy)*np.cos(pp),np.sin(pp),-np.cos(yy)*np.cos(pp)]); rr=np.array([np.cos(yy),0,np.sin(yy)]); u=np.cross(rr,f); hh=np.tan(np.radians(37.5)); K_=np.array([(x*hh*2.22,y*hh) for x in(-1,1) for y in(-1,-.5,0,.5,1)]); d=f+K_[:,:1]*rr+K_[:,1:]*u
            t,I,F=(lambda r:(r[0],r[1],r[2]))(cast_np(T,e,d)); q=t.argmin(); best=min(best,(round(float(t[q]),3),yaw,pit,L[I[q]],(e+d[q]*t[q]).round(2).tolist()))
    print("  ",e,best)
