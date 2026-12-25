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
# Alder slip window. The opening and lettering face -Y.
box('stone',0,0,-.35,2.65,1.94,.44)
box('blue',0,0,.09,2.5,1.75,1)
box('denim',0,.84,1.09,2.5,.08,1.24)
for side in (-1,1):
    for end in (-1,1):
        box('ivory',side*1.2,end*.82,.08,.13,.13,2.36)
    box('glass',side*1.22,0,1.1,.05,1.58,1.24)
    for h in (.33,.49):box('paper',side*1.25,0,h,.02,1.6,.05)
    box('dark',side*1.28,-.66,2.34,.22,.31,.14)
    box('glow',side*1.28,-.67,2.33,.18,.28,.02)
    box('ivory',side*.79,-.86,1.1,.06,.06,1.3)
    box('glass',side*.97,-.86,1.12,.31,.05,1.18)
    for j in range(3):
        box('dark',side*.96,-.8,1.19+j*.36,.29,.08,.028)
box('ivory',0,-.88,.34,2.36,.04,.155)
box('paper',0,-.88,.21,2.36,.04,.045)
box('nickel',0,-.92,1.08,2.6,.43,.07)
box('ivory',0,-.92,2.24,2.66,.165,.42)
lettering('ALDER    /    TIMING',0,-1.007,2.34,2.21,.23,'blue')
box('dark',0,0,2.63,2.86,2.19,.14)
box('ember',0,0,2.57,2.85,2.18,.065)
box('blue',0,0,2.45,2.82,2.14,.12)
box('dark',-.45,-.7,1.15,.44,.4,.29)
box('rubber',-.45,-.91,1.21,.36,.075,.08)
box('ivory',-.45,-1,1.25,.24,.15,.011)
box('dark',.46,-.68,1.15,.08,.08,.38)
box('dark',.46,-.68,1.44,.51,.08,.27)
box('glass',.46,-.724,1.46,.48,.025,.23)
lettering('SLIPS',0,-.895,.63,1.1,.25,'ivory')
for i in range(5):
    box('ivory',.25+i*.018,.65,1.14,.014,.014,.25)
box('glow',0,-.4,2.42,1.66,.2,.03)
save('timing500')

# Shaped fastback with round arches and stepped window reveals. Nose +Y.
def quad(k,a,b,c,d,flip=False):
    if flip:b,d=d,b
    tri(k,a,b,c);tri(k,a,c,d)
def loft(k,rows):
    # rows along Y. Each has (y, bottomZ, bottomW, topZ, topW)
    def get(row):
        y,b,r,t,w=row
        return [(-r,y,b),(r,y,b),(w,y,t),(-w,y,t)]
    prev=get(rows[0])
    quad(k,*prev)
    for row in rows[1:]:
        curr=get(row)
        for i in range(4):quad(k,prev[i],curr[i],curr[(i+1)%4],prev[(i+1)%4])
        prev=curr
    quad(k,*prev,flip=True)
loft('ember',[(-2.46,.44,.85,.85,.83),(-2.27,.38,.96,.92,.91),(-1.4,.38,.96,.94,.91),(-.25,.38,.92,.88,.88),(1.42,.38,.97,.86,.92),(2.34,.42,.91,.79,.87)])
loft('rubber',[(-2.35,.18,.68,.45,.8),(2.2,.18,.68,.45,.8)])
loft('chrome',[(-1.9,.91,.83,.94,.81),(-.82,.86,.86,1.34,.67),(.04,.85,.84,1.34,.68),(.91,.85,.84,.885,.83)])
loft('dark',[(-1.84,.93,.85,.97,.83),(-.8,.91,.85,1.33,.684),(.02,.9,.85,1.33,.69),(.88,.88,.846,.91,.83)])
loft('ember',[(-1.2,1.205,.72,1.22,.72),(-.82,1.33,.69,1.37,.665),(-.21,1.332,.69,1.39,.64),(.06,1.328,.69,1.362,.67),(.2,1.25,.71,1.27,.695)])
for side in (-1,1):
    for x,y,z,u,v,w,r,k in [(.85,-1.65,.96,.69,-.81,1.35,.06,'ember'),(.87,-.53,.9,.685,-.53,1.34,.031,'chrome'),(.857,.87,.887,.69,.02,1.33,.025,'ember'),(.942,-1.24,.88,.934,.36,.85,.016,'chrome'),(.934,-.8,.82,.934,-.65,.82,.015,'chrome')]:
        pipe(k,[(x*side,y,z),(u*side,v,w)],r,8)
    box('chrome',side*.943,.58,.92,.144,.076,.076)
    box('dark',side*.944,.54,.928,.12,.016,.061)
    box('ember',side*.917,0,.25,.05,2.35,.182)
    box('chrome',side*.947,0,.315,.015,2,.04)
    box('ivory',side*.95,-.05,.51,.022,2.08,.1)
    for y in (-1.46,1.41):
        def ring(x,r,i):
            t=i*pi/18
            return (side*x,y+cos(t)*r,.352+sin(t)*r)
        for i in range(36):
            for x,r,w,t,k in [(.805,.351,.989,.351,'rubber'),(.989,.351,1.01,.312,'rubber'),(1.01,.312,1.01,.227,'rubber'),(1.01,.227,1.015,.197,'chrome'),(1.015,.197,1.015,.11,'dark'),(1.015,.11,1.032,0,'nickel')]:
                quad(k,ring(x,r,i),ring(x,r,i+1),ring(w,t,i+1),ring(w,t,i),side<0)
            if i<18:quad('rubber',ring(.983,.397,i),ring(.983,.397,i+1),ring(.983,.347,i+1),ring(.983,.347,i),side<0)
        for i in range(5):pipe('alloy',[ring(1.021,.09,i*7.2),ring(1.021,.2,i*7.2)],.021,7)
    for x in (.48,.64,.8):
        box('oxblood',side*x,-2.481,.585,.143,.07,.201)
        box('red',side*x,-2.521,.61,.114,.024,.147)
    box('ivory',side*.17,-2.347,.915,.19,.146,.024)
    box('ivory',side*.17,1.4,.872,.19,.84,.024)
    box('chrome',side*.72,2.343,.56,.34,.052,.194)
    box('ivory',side*.72,2.37,.58,.28,.03,.15)
    pipe('dark',[(side*.67,-2.51,.31),(side*.67,-2.13,.31)],.065,12)
box('dark',0,2.357,.573,1.05,.06,.19)
box('chrome',0,2.37,.439,1.89,.14,.094)
box('chrome',0,-2.464,.423,1.905,.172,.103)
box('dark',0,-2.483,.61,.55,.045,.15)
box('paper',0,-2.509,.612,.288,.01,.12)
box('dark',0,-2.34,.942,1.785,.16,.043)
save('raceGhost')
