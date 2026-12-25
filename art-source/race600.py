"""Original timing kiosk and non-contact lane car."""
from pathlib import Path
import ast
src=Path('models.py').read_text()
tree=ast.parse(src)
tree.body=[s for s in tree.body if (s.lineno<=21 and s.lineno!=20) or isinstance(s,ast.FunctionDef) and s.name in ('tri','box','save','pipe','cyl','lathe')]
exec(compile(tree,'models.py','exec'))
from PIL import Image,ImageDraw,ImageFont
def lettering(word,x,y,z,w,h,mat):
    f=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',22)
    l,t,r,b=f.getbbox(word)
    im=Image.new('1',(r-l,b-t))
    ImageDraw.Draw(im).text((-l,-t),word,1,font=f)
    dx=w/im.width;dz=h/im.height
    for j in range(im.height):
        a=None
        for i in range(im.width+1):
            if i<im.width and im.getpixel((i,j)):
                if a is None:a=i
            elif a!=None:
                box(mat,x-w/2+(a+i)*dx/2,y,z+h-(j+1)*dz,(i-a)*dx,.007,dz*1.01)
                a=None
# Modular truss across the West Coast short and long flying start.
for x in [-10.65,10.65]:
    box("dark",x,0,-.4,1.03,1.1,.85)
    for y in [-.32,.32]:
        for u in [-.28,.28]:
            pipe("alloy",[(x+u,y,0),(x+u,y,7.15)],.064,10)
        for i in range(8):
            pipe("alloy",[(x-.28,y,.4+i*.81),(x+.28,y,1.21+i*.81)],.026,8)
        for z in [1.18,2.05,2.88,4.4,5.95]:
            box("chrome",x,y,z,.69,.06,.05)
    box("blue",x,0,.37,.77,.83,2.2)
    for i in range(5):box("paper" if i%2 else "ivory",x,0,.81+i*.245,.8,.86,.12)
for y in [-.35,.35]:
    for z in [5.53,7.02]:pipe("alloy",[(-10.9,y,z),(10.9,y,z)],.08,10)
    for i in range(17):
        pipe("alloy",[(-10.625+i*1.25,y,5.53),(-9.375+i*1.25,y,7.02)],.043,8)
box("dark",0,0,5.65,21.8,.86,1.32)
box("ember",0,0,5.56,21.8,.91,.13)
for side in (-1,1):
    box("blue",side*7.9,0,5.69,5.8,.88,1.26)
    for i in range(4):
        for j in range(4):
            box("ivory" if (i+j)%2 else "rubber",side*(9.79+.293*i),0,5.73+j*.294,.296,.901,.296)
    lettering("WESTLINE",side*7.19,-.455,6.18,3.59,.42,"paper")
lettering("C O A S T   C U P",0,-.454,5.95,8.88,.79,"ivory")
for x in [-7,-4,0,4,7]:
    box("dark",x,0,5.43,1.08,.31,.14)
    box("glow",x,0,5.408,.95,.235,.033)
save("westline600")

# Alder sponsor display in the gap between the guardrail and the return road.
for x in (-1.8,1.8):
    box("stone",x,0,-.15,.63,.68,.32)
    pipe("chrome",[(x,0,.15),(x,0,3.15)],.056,10)
    pipe("chrome",[(x,.26,.15),(x,.025,1.75)],.035,10)
box("blue",0,0,1.4,4.88,.17,1.57)
box("paper",0,0,1.4,4.9,.2,.13)
box("ember",0,0,2.88,4.9,.2,.12)
lettering("HARBOR",0,-.095,2.22,3.94,.48,"ivory")
lettering("S P E E D",0,-.095,1.74,2.62,.31,"paper")
for side in (-1,1):
    pipe("alloy",[(side*2.46,0,.18),(side*2.46,0,4.95)],.035,10)
    for i in range(6):
        for j in range(4):
            box("ivory" if (i+j)%2 else "dark",side*(2.56+i*.18),0,4.16+j*.18,.181,.019,.181)
    box("dark",side*1.15,-.21,3,.56,.54,.121)
    box("glow",side*1.15,-.29,2.985,.52,.35,.02)
save("harbor600")
