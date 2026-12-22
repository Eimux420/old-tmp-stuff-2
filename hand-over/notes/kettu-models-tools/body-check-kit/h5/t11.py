import math
# one corner of the car lands flat; numbers of Chassis.luau and VehicleCatalog, world gravity 196.2 studs/s2 in the air, 9.81 m/s2 on the wheels
for n,hz in(("front",1.4),("rear",1.6)):
    w=2*math.pi*hz; dr=9.81/w/w
    for drop in(0,.25,.5,1,1.5,2,3):
        v=math.sqrt(2*196.2*drop)*.28; c=-dr; mx=c; dt=1/2400
        for _ in range(4000):
            f=w*w*(c+dr)+2*.35*w*v+(10*w*w*(1 if v>0 else .3)*max(c-.08,0)); f=min(max(f,0),98.1); v+=(9.81-f)*dt; c+=v*dt; mx=max(mx,c)
            if v<0: break
        print(n,"drop %.2f studs -> wheel goes up %.3f studs"%(drop,mx/.28))
