"""Original bay trim, metalwork and period speed-shop enamel panels."""
from math import sin,cos,pi
def desk(box,cyl):
    for j in range(7):
        box(('walnut','wood','oak')[j%3],0,-.27+.09*j,.922,1.319,.089,.014)
    for x in (-.58,.58):
        for y in (-.24,.24):
            cyl('rubber',.052,0,.028,x,y,20)
            box('chrome',x,y,.048,.069,.069,.024)
            for i in range(8):box('rubber',x,y-.033,.22+.067*i,.012,.002,.021)
        box('dark',x,0,.82,.067,.597,.065)
        for z in (.11,.82):
            for y in (-.24,.24):
                cyl('chrome',.01,z,z+.008,x,y,6)
    box('dark',0,-.27,.81,1.28,.035,.07)
    for i in range(2):
        x=(i-.5)*.56
        box('rubber',x,-.265,.734,.556,.08,.145)
        box('blue',x,-.298,.736,.54,.022,.128)
        box('chrome',x,-.321,.762,.387,.018,.018)
        box('ivory',x+.2,-.311,.703,.063,.004,.022)
    box('dark',0,.005,.125,1.15,.48,.024)
def trim(box,cyl,pipe):
    # Grouted floor with expansion cuts and inset drain grate
    box('rubber',.825,.1,.001,8.13,8.98,.009)
    for i in range(9):
        for j in range(10):
            x,y=-2.775+.90*i,-3.95+.9*j
            box(('stone','ash','stone','slate')[(i*5+j*7+i*j)%4],x,y,.007,.895,.895,.009)
    for i in (-1,1):
        box('faded',i*1.24,-.6,.013,.037,6.55,.006)
        box('rubber',i*1.04,-3.74,.012,.244,.34,.009)
        for j in range(11):box('alloy',i*1.04,-3.893+j*.031,.018,.232,.009,.006)
    # Cable conduit, cable clamps and breaker box
    for z in (2.81,2.865):
        pipe('alloy',[(-3.04,4.37,z),(4.6,4.37,z),(4.72,4.24,z),(4.72,-4.14,z)],.013,8)
    for j in range(12):
        box('dark',-2.9+j*.66,4.37,2.837,.037,.045,.112)
    for i in (-1,1):
        x=1.7+i*.65
        box('dark',x,4.39,1.932,.028,.055,1.03)
    box('walnut',1.7,4.345,1.432,1.47,.2,.052)
    for i in range(8):
        box('alloy',1.7,4.402,1.61+.098*i,1.282,.026,.012)
    for j in range(4):
        box('dark',1.7,4.357+j*.01,2.46,.84,.04,.016)
    for x in (-2.36,3.34):
        box('rubber',x,4.335,2.704,1.96,.206,.092)
        for y in (4.26,4.32):pipe('glow',[(x-.88,y,2.654),(x+.88,y,2.654)],.014,10)
def extras(box,cyl,save,pipe):
    box('rubber',0,0,.002,1.288,.61,.005)
    for i in range(4):
        x=-.48+i*.32
        box('alloy',x,-.283,.006,.29,.023,.004)
        for j in range(i+1):box('paper',x-.122+j*.018,-.283,.009,.009,.019,.002)
        for y in (-.18,.18):
            for s in (-1,1):box('dark',x+s*.102,y,.011,.026,.071,.013)
        box('dark',x+.154,0,.008,.005,.533,.006)
    save('slotMat')
    # Racing panels on rear wall, banners and double pinstripe inlays
    glyphs={'3':[31,1,1,15,1,1,31],'5':[31,16,16,31,1,1,31],'8':[14,17,17,14,17,17,14]}
    for x,label,col in [(-1.47,'353','red'),(3.28,'383','blue')]:
        box('rubber',x,4.415,2.386,1.52,.042,.503)
        box('ivory',x,4.389,2.386,1.47,.018,.465)
        box(col,x,4.376,2.386,1.434,.013,.424)
        for side in (-1,1):
            for i in range(4):
                for j in range(6):
                    if (i+j)%2==0:box('ivory',x+side*(.44+i*.069),4.367,2.386+(j-2.5)*.067,.069,.006,.067)
        for a,c in enumerate(label):
            for j,row in enumerate(glyphs[c]):
                for k in range(5):
                    if row&(16>>k):box('ivory',x+(a*6+k-8)*.043+(3-j)*.004,4.364,2.386+(3-j)*.048,.047,.008,.0482)
    for s in (-1,1):
        box('red',s*1.32,-.6,.019,.081,6.55,.005)
        for i in range(12):
            for j in range(2):
                box('ivory' if (i+j)%2 else 'rubber',s*(1.485+.119*j),-3.78+i*.119,.02,.118,.118,.005)
    save('raceArt')
