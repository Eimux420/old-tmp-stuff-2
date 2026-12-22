from rays import scene,sphere
from glb import *
import subprocess,os,uuid
H=B+"tools/"
def cast(T,O,D):
    O=np.broadcast_to(O,D.shape); k=uuid.uuid4().hex[:6]; f=[H+f"_{k}{x}.bin" for x in "tro"]
    T.astype(np.float64).tofile(f[0]); np.hstack([O,D]).astype(np.float64).tofile(f[1])
    subprocess.run(["node",H+"cast.js",*f],check=True); o=np.fromfile(f[2]).reshape(-1,3)
    for x in f: os.remove(x)
    return o[:,0],o[:,1].astype(int),o[:,2]>0
COL=dict(paint=(217,100,30),jamb=(230,190,60),bay=(140,147,156),cabin=(138,122,108),under=(80,84,90),arch=(60,63,68),seal=(20,20,20),gap=(10,40,90),grille=(51,54,58),chrome=(221,225,228),rubber=(44,46,120),glass=(120,190,210))
def camera(eye,at,fov,size):
    eye,at=np.array(eye,float),np.array(at,float); f=at-eye; f/=np.linalg.norm(f); r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
    w,h=size; s=np.tan(np.radians(fov/2)); X,Y=np.meshgrid((np.arange(w)+.5-w/2)/(h/2)*s,-(np.arange(h)+.5-h/2)/(h/2)*s)
    d=f+X[...,None]*r+Y[...,None]*u; return eye,(d/np.linalg.norm(d,axis=-1,keepdims=True)).reshape(-1,3)
def picture(T,L,eye,at,fov,size,name,see=None,normals=None):
    """magenta = nothing hit; red = back face; green sky. see: labels to look through"""
    from PIL import Image
    keep=np.ones(len(T),bool)
    if see: keep=~np.array([any(s in l for s in see) for l in L])
    T,L=T[keep],L[keep]; e,D=camera(eye,at,fov,size); t,I,F=cast(T,e,D)
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n/=np.linalg.norm(n,axis=1)[:,None]
    c=np.array([COL.get(l.split("/")[-1],(150,175,150) if 'oor' in l else (150,150,190)) for l in L],float)
    lam=.45+.55*np.abs(n@(np.array([.4,.8,-.45])/1.0))
    im=np.where(I[:,None]>=0,c[I]*lam[I][:,None],[255,0,255]); im[(I>=0)&~F]=(255,0,0)
    if name: Image.fromarray(im.clip(0,255).reshape(size[1],size[0],3).astype(np.uint8)).save(H+name+".png")
    return t,I,F,D,L
