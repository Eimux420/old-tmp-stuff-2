from t4lib import *
# boot lid gap, ledge, front wall, seam of the arch's lower part
def ray(o,d): t,I,F=cast(T0,np.array(o,float),np.array([d],float)); return (np.array(o)+np.array(d)*t[0]).round(3).tolist(),L0[I[0]] if I[0]>=0 else None
print("lid gap across, at z 6: first y from above over x"); o=np.array([[x,5.,6.] for x in np.arange(2.14,2.31,.01)]); t,I,F=cast(T0,o,np.tile([0,-1.,0],(len(o),1))); print([(round(a[0],2),round(5-b,2)) for a,b in zip(o,t)])
o=np.array([[1.,5.,z] for z in np.arange(4.54,4.70,.01)]); t,I,F=cast(T0,o,np.tile([0,-1.,0],(len(o),1))); print("front",[(round(a[2],2),round(5-b,2)) for a,b in zip(o,t)])
o=np.array([[1.,y,9.] for y in np.arange(2.66,2.80,.01)]); t,I,F=cast(T0,o,np.tile([0,0,-1.],(len(o),1))); print("back",[(round(a[1],2),round(9-b,2)) for a,b in zip(o,t)])
print("front wall z by y (x=0.5 from inside)",[(y,ray((.5,y,-1.0),(0,0,-1))) for y in(1.5,2.0,2.4,2.5,2.57,2.6,2.8,2.95,3.05,3.15)])
print("ledge",[(z,ray((2.36,3.6,z),(0,-1,0))) for z in(-1.5,-.5,1,2.0,2.3,3.0,3.5)])
print("upper hull behind the rear seat: ",[(z,ray((1.,4.0,z),(0,-1,0))) for z in(3.6,3.8,3.9,3.95)])
print("wall thickness: front wall at x .5 y 2.2",ray((.5,2.2,-3),(0,0,1)),ray((.5,2.2,-1),(0,0,-1)),"y 2.7",ray((.5,2.7,-3),(0,0,1)),ray((.5,2.7,-1),(0,0,-1)))
print("rear arch inner wall at y1.8",ray((2.7,1.8,4.29),(-1,0,0)),"tank side y 1.0 z 5.05",ray((0,1.0,5.05),(1,0,0)),"cabin side y2 z3.1",ray((0,2.,3.1),(1,0,0)))
