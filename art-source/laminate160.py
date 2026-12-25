"""Original fiberglass carry panels and captive hinge hardware, in metres.
Reuse only Shadetree's mesh primitives and materials. The driving car uses
the game's own installed stock-shape panels with per-vehicle mass changes.
"""
from pathlib import Path
exec(Path("undercar500.py").read_text(encoding="utf8").split("def wheel(")[0])

def strip(a,b,c,d,m):
    tri(m,a,b,c);tri(m,a,c,d)

# Red pull ring, spring post, zinc locking bar and four countersunk screws.
cyl("rubber",.027,-.014,.001,count=24)
cyl("nickel",.026,.001,.004,count=24)
cyl("dark",.015,.004,.006,count=24)
for a in around(4,pi/4):
    cyl("dark",.0025,.004,.0049,.020*cos(a),.020*sin(a),8)
    cyl("alloy",.0018,.0049,.0052,.020*cos(a),.020*sin(a),6)
cyl("chrome",.0095,.006,.023,count=16)
box("brass",0,0,.021,.034,.007,.005)
pipe("red",[(0,.016*cos(a),.039+.016*sin(a)) for a in [*around(24),0]],.0035,8)
save("retainer160")

# Thin rolled perimeter, arch crowned in both directions, bonded hinge inserts.
def surface(x,y):
    return .079-.024*(x/.65)**4-.042*(max(0,y)/.68)**2
for i in range(18):
    y=(i-9)*.075
    for j in range(16):
        x=(j-8)*.082
        a,b,c,d=[(u,v,surface(u,v)) for u,v in [(x,y),(x+.082,y),(x+.082,y+.075),(x,y+.075)]]
        strip(a,b,c,d,"slate")
        face=[(u,v,w-.012) for u,v,w in (a,b,c,d)]
        strip(*face[::-1],"ash")
        for index,edge in enumerate((i==0,j==15,i==17,j==0)):
            if edge:
                k=(index+1)%4
                strip((a,b,c,d)[index],face[index],face[k],(a,b,c,d)[k],"nickel")
for side in [-1,1]:
    x=.591*side
    box("dark",x,-.47,.024,.068,.367,.027)
    for y in (-.588,-.392):
        cyl("alloy",.021,.012,.032,x,y,16)
        cyl("dark",.011,.011,.013,x,y,16)
save("laminate160hood")

for j in range(16):
    x=(j-8)*.082
    def lip(x):
        z=.419-.016*(x/.656)**4
        return [(x,-.23,0),(x,-.21,0),(x,-.21,.263),(x,.249,z-.021),(x,.249,z),(x,-.23,.284)]
    a,b=lip(x),lip(x+.082)
    for i in range(len(a)):
        strip(a[i-1],a[i],b[i],b[i-1],"slate" if i in (0,4,5) else "ash")
    if j in (0,15):
        p=a if j==0 else b
        for i,k in ((0,2),(2,4)):
            face=[p[i],p[i+1],p[k],p[5]]
            strip(*(face if j>0 else face[::-1]),"slate")
for x in [-.55,.55]:
    box("dark",x,.196,.356,.063,.085,.015)
    cyl("nickel",.016,.347,.362,x,.196,16)
save("laminate160deck")

for side,k in ((-1,"L"),(1,"R")):
    def wing(y):
        arch=.407*max(0,1-((y-.115)/.441)**2)**.5 + (.077 if y>-.33 else 0)
        top=.66-.079*((y+.81)/1.62)**3
        return [(side*x,y,z) for x,z in ((-.024,arch),(.004,arch),(.004,top-.083),(-.036,top),(-.201,top),(-.201,top-.016),(-.054,top-.016),(-.024,top-.083))]
    for i in range(48):
        a,b=wing((i-24)*.034),wing((i-23)*.034)
        if side>0:a,b=b,a
        for j in range(len(a)):
            strip(a[j-1],a[j],b[j],b[j-1],"slate" if j in (1,2,3,4) else "ash")
        if i in (0,47):
            p=(a if i==0 else b) if side<0 else (b if i==0 else a)
            for j in range(3):
                face=[p[j],p[j+1],p[6-j],p[7-j]]
                strip(*(face if (i==0)==(side>0) else face[::-1]),"slate")
    box("paper",side*.004,.703,.361,.009,.102,.031)
    save("laminate160wing"+k)

