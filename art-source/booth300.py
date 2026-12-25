"""Free-standing open-front dynamometer bay. Coordinates relative to floor at shaft."""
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
def shaft(k,x,y,z,r,length):
    pipe(k,[(x,y,z),(x,y+length,z)],r,32)
    for j in range(32):
        def pt(i,t):
            return x+r*cos(i*pi/16),t,z+r*sin(i*pi/16)
        tri(k,(x,y,z),pt(j,y),pt(j+1,y))
        tri(k,(x,y+length,z),pt(j+1,y+length),pt(j,y+length))
box('stone',0,-.75,-.075,3.95,5.4,.094)
box('slate',0,-.75,3.12,4.08,5.6,.13)
box('ivory',0,1.91,0,3.94,.11,3.15)
for s in [-1,1]:
    box('ivory',s*1.92,-.75,0,.11,5.4,3.15)
    for z,h,m in [(0,.87,'blue'),(.91,.09,'ember'),(1.03,.022,'nickel')]:
        box(m,s*1.85,-.75,z,.04,5.4,h)
        if s==1:box(m,0,1.83,z,3.68,.05,h)
    for j in range(7):
        box('dark',s*1.86,-3.39+j*.86,0,.13,.09,3.12)
    box('dark',s*.99,-.68,3.01,.26,3.96,.11)
    for j in [-.065,.065]:box('glow',s*.99+j,-.68,2.995,.045,3.82,.02)
    box('paper',s*.84,0,.019,.039,2.75,.004)
    for i in range(15):
        box('dark',s*(.16+i*.104),1.78,1.32,.091,.095,1.42)
    for j in range(3):
        x=s*(.65+.16*j)
        pipe('chrome' if j==0 else 'nickel',[(x,.2,.57),(x,1.37,.57),(x,1.5,.69),(x,1.5,2.94)],.053)
        for z in [.8,1.2,1.6,2,2.4]:cyl('dark',.064,z,z+.04,x,1.50)
box('slate',0,-3.48,3.04,3.96,.15,.11)
box('dark',0,0,.025,1.48,2.5,.09)
for s in (-1,1):
    box('blue',s*.39,0,.115,.103,2.39,.092)
    for y in [-1,-.72,.72,1]:cyl('chrome',.032,.207,.23,s*.39,y,6)
    box('blue',s*.29,0,.21,.085,.29,.57)
    box('nickel',s*.29,0,.78,.17,.36,.036)
box('denim',0,-.82,.2,.7,.56,.52)
shaft('dark',0,-1.14,.84,.285,.61)
for i in range(12):shaft('nickel',0,-1.12+i*.046,.84,.31,.014)
shaft('chrome',0,-.56,.84,.094,.22)
shaft('blue',0,-1.19,.84,.2,.05)
lettering('ABSORBER',0,-1.197,.818,.29,.042,'ivory')
# Front operator's desk, perforated base, instrument cluster and two-tone display
x=-1.24
box('blue',x,-2.42,.04,.88,.62,.92)
for i in range(8):box('dark',x,-2.74,.18+i*.043,.62,.02,.022)
box('nickel',x,-2.42,.96,1,.75,.049)
box('dark',x,-2.26,1.01,.14,.17,.42)
box('rubber',x,-2.31,1.17,.91,.11,.54)
box('blue',x,-2.373,1.203,.846,.011,.474)
lettering('LOAD   /   01',x,-2.388,1.57,.62,.057,'ivory')
for i in range(29):
    h=.06+.21*sin(i*.085)
    box('paper',x-.36+i*.025,-2.389,1.245,.018,.01,h)
box('dark',x,-2.62,1.014,.72,.24,.051)
for j in range(4):
    for i in range(12):box('slate',x-.318+i*.041,-2.698+j*.051,1.065,.037,.039,.008)
cyl('paper',.065,1.065,1.08,x+.24,-2.62)
cyl('red',.047,1.08,1.126,x+.24,-2.62)
save('loadCell')
