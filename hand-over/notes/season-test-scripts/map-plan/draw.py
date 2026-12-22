# Draws plan.png (winter on the left, summer on the right) from what draw.luau wrote.
import os, sys
import numpy as np
from PIL import Image
os.chdir(sys.argv[1])
s = np.frombuffer(open("slots.bin","rb").read(), np.uint8); n=int(len(s)**.5); s=s.reshape(n,n)
h = np.frombuffer(open("heights.bin","rb").read(), np.float32).reshape(n,n)
winter={23:(206,218,232),24:(196,208,224),25:(228,234,242),26:(206,218,232),27:(238,243,250),28:(238,243,250),29:(224,232,240),30:(232,238,246),31:(232,238,246),32:(86,88,94),33:(140,138,130),34:(186,198,214),6:(168,204,224),12:(150,190,214)}
summer={23:(74,76,82),24:(156,134,104),25:(112,102,62),26:(84,66,48),27:(74,70,42),28:(104,146,62),29:(70,96,46),30:(204,184,142),31:(178,158,124),32:(86,88,94),33:(140,138,130),34:(104,80,54),6:(80,140,160),12:(48,100,140)}
gy,gx=np.gradient(h); light=np.clip(1+ (gx*0.12+gy*0.08),0.6,1.4)
out=[]
for t in (winter,summer):
    im=np.zeros((n,n,3),float)
    for k,c in t.items(): im[s==k]=c
    out.append(np.clip(im*light[...,None],0,255).astype(np.uint8))
Image.fromarray(np.concatenate(out,1)).save("plan.png")
print("heights", h.min(), h.max(), "slots", sorted(set(s.ravel().tolist())))
