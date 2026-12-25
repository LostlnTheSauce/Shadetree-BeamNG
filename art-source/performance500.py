"""Build only 0.5 speed-shop meshes using the shared Shadetree geometry library."""
from pathlib import Path
import ast
# Suppress global exports in models.py, retaining shared material definitions.
src=ast.parse(Path("models.py").read_text(encoding="utf-8-sig"))
src.body=[n for n in src.body if isinstance(n,(ast.Import,ast.ImportFrom,ast.FunctionDef)) and (isinstance(n,ast.FunctionDef) or n.lineno<8) or
          n.lineno<=21 and not (isinstance(n,ast.Expr) and isinstance(n.value,ast.Call) and getattr(n.value.func,'attr','')=='write_text')]
exec(compile(src,"models.py","exec"))
def bottle_body():
    # Revolve one closed profile around the bottle axis. The curved shoulders
    # meet the straight wall at full radius, with a flat seat for the valve.
    def turn(material, profile, count=48):
        first=len(verts)
        lathe(material,profile,count=count)
        # Cycle the axes to keep outward winding and the mounting height.
        for i in range(first,len(verts)):
            x,y,z=verts[i]
            verts[i]=(z,x,y+.111)
            nx,ny,nz=normals[i]
            normals[i]=(nz,nx,ny)
    def band(m,x0,x1,r,inner):
        turn(m,[(inner,x0),(r-.0004,x0),(r,x0+.0004),
                (r,x1-.0004),(r-.0004,x1),(inner,x1),(inner,x0)])
    neck=[(.024+.060*cos(i*pi/20),-.159-.045*sin(i*pi/20)) for i in range(10,-1,-1)]
    heel=[(.084*cos(i*pi/20),.159+.048*sin(i*pi/20)) for i in range(10)]
    turn("blue",[(0,-.204)]+neck+heel+[(0,.207)])
    turn("brass",[(0,-.247),(.018,-.247),(.020,-.245),(.020,-.201),(0,-.201)],32)
    turn("nickel",[(0,-.209),(.023,-.209),(.025,-.207),(.025,-.202),(0,-.202)])
    band("ivory",-.07,.07,.085,.0835)
    for s in (-1,1):
        band("red",s*.0595-.0055,s*.0595+.0055,.086,.0845)
        band("nickel",s*.12-.01,s*.12+.01,.089,.083)
        box("dark",s*.12,0,0,.035,.206,.04)
        for j in (-1,1):cyl("chrome",.006,.04,.047,s*.12,j*.09,6)
    for i in range(-2,3):box("blue",i*.017,0,.193,.011,.066-.012*abs(i),.005)
    cyl('brass',.01,.11,.162,-.233,0,12)

def emit(k):save('p5'+k)
box("oxblood",0,0,-.028,.636,.23,.029)
box("dark",0,0,0,.627,.224,.012)
for x in [-.314,.314]:
    box("red",x,0,0,.01,.23,.031)
    box("nickel",x,-.112,-.123,.014,.024,.12)
for y in [-.11,.11]:box("red",0,y,0,.635,.011,.028)
for i in range(7):box("ash",(i-3)*.098,0,.011,.006,.205,.006)
emit("tray")
def gauge(x,y,r):
    cyl("rubber",r,-.004,.018,x,y,24)
    cyl("chrome",r*.96,.018,.02,x,y,24)
    cyl("ivory",r*.87,.02,.021,x,y,24)
    for i in range(15):
        a=-pi*.25+1.5*pi*i/14
        cyl("red" if i<3 else "dark",r*.053,.021,.022,x+r*.73*cos(a),y+r*.73*sin(a),6)
    pipe("red",[(x,y,.023),(x-r*.42,y+r*.39,.023)],.0015,6)
    cyl("brass",.003,.022,.024,x,y,8)
for name,count in [('compression',1),('leak',2)]:
    box("brass",0,-.015,.003,.04,.03,.019)
    pipe('rubber',[(0,-.013,.009),(.012,-.072,.009),(.025,-.085,.009),(.036,-.05,.009),(.036,.064,.009)],.004)
    pipe('brass',[(.036,.055,.009),(.036,.083,.009)],.007,6)
    for i in range(count):
        y=i*.052+.012
        gauge(-.007,y,.028 if count==1 else .024)
    emit(name)
cyl("nickel",.036,0,.022)
cyl("glass",.032,.022,.024)
pipe('walnut',[(0,-.03,.012),(0,-.09,.012)],.012)
emit("plug")
box("dark",0,-.025,.002,.034,.045,.051)
box("red",0,0,.045,.045,.142,.039)
for m,a,b,r in [('rubber',.055,.081,.025),('ivory',.081,.083,.021),('nickel',-.085,-.067,.019)]:
    pipe(m,[(0,a,.065),(0,b,.065)],r,18)
box("rubber",0,-.033,.084,.035,.051,.004)
for i in range(4):box("ash",0,.007+.009*i,.084,.033,.005,.002)
emit("timing")
pipe("chrome",[(0,-.074,.011),(0,.072,.011)],.006)
pipe("blue",[(0,-.092,.011),(0,-.032,.011)],.013)
cyl("nickel",.017,.001,.02,0,.077,12)
emit("magnet")
box("chrome",0,0,0,.071,.115,.011)
for i in [-1,1]:box("red",i*.032,0,.01,.008,.115,.015)
for y in [-.045,.035]:cyl("dark",.024,.012,.03,0,y,16)
pipe("alloy",[(0,-.067,.02),(0,-.089,.02)],.014)
emit("filter")
bottle_body()
cyl('red',.034,.155,.169,-.233,0,20)
for i in range(8):
    a=i*pi/4
    cyl("oxblood",.006,.155,.169,-.233+.033*cos(a),.033*sin(a),8)
emit("bottle")
for s in [-1,1]:
    box("blue",s*.107,0,-.005,.013,.23,.018)
    box("blue",0,s*.109,-.005,.202,.012,.018)
    for j in [-1,1]:cyl("nickel",.006,.013,.019,s*.107,j*.092,6)
emit('plate')
for s,col in [(-1,'blue'),(1,'red')]:
    x=s*.145
    box("alloy",x,.056,-.016,.057,.052,.029)
    cyl('dark',.025,.01,.059,x,.056,24)
    cyl(col,.026,.017,.052,x,.056,24)
    cyl('chrome',.014,.059,.066,x,.056,6)
    pipe(col,[(x,.077,.019),(x,.127,.021),(s*.085,.134,.021),(s*.07,.11,.008)],.006)
    cyl("brass",.011,.017,.035,x,.127,6)
    box("ivory",x,.082,.027,.027,.002,.017)
    emit(col)
pipe("nickel",[(.145,.056,.001),(.204,.06,-.01),(.28,.127,-.025),(.347,.12,-.07),(.41,.082,-.13)],.007)
cyl("brass",.015,-.08,-.057,.347,.12,6);emit("feedT")
pipe("blue",[(-.145,.056,.001),(-.22,.01,.019),(-.327,-.114,.012),(-.359,-.21,-.095),(-.439,-.39,-.29),(-.439,-.59,-.48),(-.439,-2.93,-.48),(-.5,-3.13,-.078)],.008)
cyl("nickel",.015,-.103,-.083,-.359,-.21,6);emit("line")
box('dark',-.43,-.29,-.052,.144,.087,.083)
box('ash',-.43,-.29,.031,.139,.081,.004)
cyl('nickel',.017,.035,.056,-.466,-.29,12)
box('ivory',-.466,-.281,.056,.003,.016,.003)
box('oxblood',-.391,-.29,.035,.043,.052,.008)
box('red',-.391,-.285,.043,.025,.029,.012)
for i in range(9):
    a=pi*i/8
    cyl('ivory',.0018,.035,.037,-.466+.024*cos(a),-.29+.024*sin(a),6)
emit('switch')
