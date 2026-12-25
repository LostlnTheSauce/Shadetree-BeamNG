"""Bake the 353 timing tab, cap finishes and stock routing on the Barstow.
Run from Shadetree280 with desktop Python after Blender timing260.py.
The driving proxies are static. Workshop lead endpoints remain dynamic.
"""
from pathlib import Path
import math,re
exec(Path("front1100.py").read_text().split("# Drawn-steel cover")[0])
dress=Path("dress400.py").read_text()
exec(dress[dress.index("def variant("):dress.index("def valve_shell(")])
native=Path('native155.py').read_text()
bake={}
exec(native[:native.index("for name in (")],bake)
add=bake["add"]
add("timingCover","timingCover",0,.314,-.21)
mounts=Path('mod/lua/ge/extensions/shadetree/front1100.lua').read_text()
holes=re.search(r'points=\{(.*?)\}\}',mounts,re.S)[1]
for hole in re.findall(r'\{([^}]+)\}',holes+'}'):
    add("timingCover","hex105",*map(float,hole.split(',')))
order=[1,5,4,2,6,3,7,8]
def span(a,b,c,d,steps=4):
    a,b,c,d=map(np.array,(a,b,c,d))
    return [a*(1-t)**3+b*3*t*(1-t)**2+c*3*t*t*(1-t)+d*t**3 for t in np.linspace(0,1,steps+1)[1:]]
for finish in range(1,7):
    code=str(finish)
    variant("cap","capP"+code,{"red":"paint"+code})
    add("cap"+code,"capP"+code,0,-.315,-.013)
    for i in order:
        theta=-order.index(i)*pi/4
        j=(i-1)%4
        side=-1 if i<=4 else 1
        x=side*(380+13*j)
        y=(j-1.5)*137
        a=np.array([40*cos(theta),-315+40*sin(theta),61])
        mid=np.array([side*(302+9*j),-345-j*12,12+j*7])
        comb=np.array([x,-265,-62])
        takeoff=np.array([x,y-(37 if j<2 else 90),-62])
        socket=np.array([side*307,y+(34 if j<2 else -34),-212])
        axis=np.array([side*sin(math.radians(81)),0,cos(math.radians(81))])
        end=socket+axis*79
        tip=end+[side*10,0,6]
        pts=[a]
        pts+=span(a,a+[0,0,49+j*6],(side*205,-373-j*12,61+j*8),mid,5)
        pts+=span(mid,mid+[side*54,8,-26],comb+[0,-55,3],comb)
        pts+=[takeoff]
        pts+=span(takeoff,takeoff+[side*14,57,-11],tip+[side*52,0,7],tip,6)
        pts+=[end]
        T("paint"+code,4.25,pts,8)
        pin("epdm",9,socket+axis*20,end,12)
        pin("phosphate",8,a-[0,0,14],a+[0,0,3],10)
    save("loomP"+code)
    add("loom"+code,"loomP"+code)
bake["ns"]["emit"]()

