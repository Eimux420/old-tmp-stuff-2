import json,os,struct,numpy as np
# The folder of the kit
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace(os.sep, '/') + '/'
T={5126:np.float32,5125:np.uint32,5123:np.uint16,5121:np.uint8}
N={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}
def load(path=B+"kettu_shell.glb"):
    d=open(path,"rb").read()
    m,v,l=struct.unpack("<4sII",d[:12]); assert m==b"glTF" and l==len(d)
    n,t=struct.unpack("<II",d[12:20]); j=json.loads(d[20:20+n]); o=20+n
    bn,_=struct.unpack("<II",d[o:o+8]); b=d[o+8:o+8+bn]
    def acc(i):
        a=j["accessors"][i]; bv=j["bufferViews"][a["bufferView"]]
        c=N[a["type"]]; off=bv.get("byteOffset",0)+a.get("byteOffset",0)
        assert bv.get("byteStride",0) in (0,c*T[a["componentType"]]().itemsize)
        return np.frombuffer(b,T[a["componentType"]],a["count"]*c,off).reshape(-1,c)
    out={}
    for nd in j["nodes"]:
        if "mesh" not in nd: continue
        prs=[]
        for p in j["meshes"][nd["mesh"]]["primitives"]:
            at={k:acc(i) for k,i in p["attributes"].items()}
            prs.append((at,acc(p["indices"]).reshape(-1,3).astype(int),p.get("material"),p.get("mode",4)))
        out[nd["name"]]=(nd,prs)
    return j,out
