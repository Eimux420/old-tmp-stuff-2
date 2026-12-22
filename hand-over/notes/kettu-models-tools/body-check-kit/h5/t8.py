import os,sys,json; sys.dont_write_bytecode=True
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace(os.sep, '/') + '/'
sys.path.insert(0,B+"frozen/assets/models/scripts")
import kettu_shape as k
a=json.load(open(B+"points_before.json")); b=json.load(open(B+"frozen/assets/models/upload/points.json")); w=json.load(open(B+"frozen/assets/models/scripts/wanted.json"))
print("same whole file",a==b, a["slots"]==b["slots"], a["models"]==b["models"])
def diff(x,y,p=""):
    if isinstance(x,dict) and isinstance(y,dict):
        for q in set(x)|set(y): diff(x.get(q),y.get(q),p+"/"+q)
    elif x!=y: print("DIFF",p,x,y)
diff(a,b)
for s,o in w["slots"].items():
    q=[a["slots"][s],b["slots"][s],o,{"at":list(k.SLOTS[s][0]),"turn":k.SLOTS[s][1]}]
    print(s,all(x["at"]==q[0]["at"] and x["turn"]==q[0]["turn"] for x in q))
