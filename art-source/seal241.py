"""Graphite intake gasket. Millimetres, +X towards the valve cover.
The same strip lies flat on a bench and rotates onto either intake face.
Each cutout clears the largest head in heads241.py.
"""
from pathlib import Path
import json
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
base='phosphate'
height=1.3

def point(y,x,h):
    return np.array((x-46.5,y,h))*.001

def quad(mat,a,b,c,d):
    tri(mat,a,b,c)
    tri(mat,a,c,d)

def annulus(mat,inner,outer):
    # Loops progress clockwise as viewed from the top.
    for i in range(len(inner)):
        quad(mat,inner[i-1],inner[i],outer[i],outer[i-1])

def tile(a,b,low,y,x,w,h,r,bead=True):
    def loop(delta,z):
        return [point(y+sy*(w/2-r)+(r+delta)*cos(t),
                      x+sx*(h/2-r)+(r+delta)*sin(t),z)
                for i,(sy,sx) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1)))
                for t in np.linspace(i*pi/2,(i+1)*pi/2,6)]
    def frame(z):
        return [point(yy,xx,z) for yy,xx in [(b,76),(a,76),(a,low),(b,low)] for _ in range(6)]
    annulus(base,frame(0),loop(0,0))
    annulus('agedIron',loop(0,0),loop(0,height))
    prev=loop(0,height)
    if bead:
        for delta,z,mat in ((.55,1.3,base),(.83,1.53,'blue'),(1.61,1.53,'blue'),(1.9,1.3,'blue')):
            nxt=loop(delta,z)
            annulus(mat,prev,nxt)
            prev=nxt
    annulus(base,prev,frame(height))

def bridge(a,b,low,other,fill):
    def level(y,h,z):return point(y,h,z)
    if fill:
        quad(base,level(a,low,height),level(a,76,height),level(b,76,height),level(b,other,height))
        quad(base,level(b,other,0),level(b,76,0),level(a,76,0),level(a,low,0))
    quad('agedIron',level(a,low,0),level(a,low,height),level(b,other,height),level(b,other,0))
    quad('agedIron',level(b,76,0),level(b,76,height),level(a,76,height),level(a,76,0))

# Same eased scallops as the bare head. Leave the intervening valley open.
outline=[(0,19,27),(41,75.5,51),(80,134,17),(134,188,17),
         (198,215,51),(233,276,17),(283,298,49)]
tile(-19,19,27,0,46,30.6,27.6,5.8)
for s in (-1,1):
    for i,(a,b,low) in enumerate(outline):
        if i:
            prev,old=outline[i-1][1:]
            x0,h0=prev,old
            for t in np.linspace(0,1,11)[1:]:
                x1=prev+(a-prev)*t*(3-6*t+4*t*t)
                h1=old+(low-old)*t*t*(3-2*t)
                if x0!=x1:
                    if s==1:bridge(x0,x1,h0,h1,True)
                    else:bridge(-x1,-x0,h1,h0,True)
                x0,h0=x1,h1
        left,right=sorted((a*s,b*s))
        bridge(left,right,low,low,False)
        if a in (41,198,283):
            tile(left,right,low,s*{41:68.5,198:205.5,283:290.5}[a],62.5 if a==283 else 63,12,12,6,False)
        elif a==233:tile(left,right,low,255*s,43,33.6,34.6,6.8)
        elif a in (80,134):tile(left,right,low,s*(104 if a==80 else 164),45,43.6,49.6,6.8)
    rim=[point(298*s,x,z) for x,z in ((49,0),(49,height),(76,height),(76,0))]
    quad('agedIron',*(rim if s>0 else rim[::-1]))
save('seal')
