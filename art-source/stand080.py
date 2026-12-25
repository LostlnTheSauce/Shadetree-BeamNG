"""Rebuild PRW-inspired run kit via Blender. Run from Shadetree400."""
from pathlib import Path
s=Path("stand062.py").read_text()
exec(s[:s.index("# Welded rails")])
# Narrow edge rolls on the frame and sheet steel.
def rounded(k,o,size,amount=.0025,T=0):
    vs=bmesh.ops.create_cube(bm,size=1,matrix=Matrix.Translation(o)@Matrix.Rotation(T,4,'X')@Matrix.Diagonal((*size,1)))['verts']
    edges=list({e for v in vs for e in v.link_edges})
    for v in vs:
        for f in v.link_faces:f.material_index=material(k)
    bmesh.ops.bevel(bm,geom=edges,offset=min(min(size)*.34,amount),segments=2,affect='EDGES',material=material(k))
oldbox=box
def box(k,o,size,*ang):
    if not ang and min(size)>.016:rounded(k,o,size,.004)
    else:oldbox(k,o,size,*ang)
exec(s[s.index("# Welded rails"):s.index("box('oxblood',panel")])
# Carb test rig. Gusset braces, nut plates, isolation pads and fittings.
for side in (-1,1):
    for y in [-.047,.245]:
        for x in [.325,.495]:
            cyl('nickel',(side*x,y,-.935),(side*x,y,-.923),.009,6)
    for z in [-.689,-.912]:
        for y in (.532,.646):
            cyl('zinc',(side*.281,y,z),(side*.302,y,z),.007,6)
    for y in (.537,.636):
        box('steel807',(side*.268,y,-.806),(.009,.007,.249))
    for z in [-.882,-.83,-.778,-.726]:
        box('phosphate',(side*.319,.582,z),(.006,.072,.006))
    for y in (-.169,.42):
        box('rubber',(side*.41,y,-1.002),(.049,.026,.006))
    for i in range(4):
        box('phosphate',(-.509,.01+i*.057,-.822),(.012,.016,.133))
for y in (-.04,.19):
    cyl('zinc',(.512,y,-.798),(.539,y,-.798),.011,6)
    box('nickel',(.53,y,-.795),(.005,.023,.041))
for x in (.444,.464):
    cyl('chrome',(x,.44,-.862),(x,.5,-.862),.007,6)
cyl('blue',(.454,.453,-.81),(.454,.266,-.949),.018)
cyl('blue',(.454,.451,-.831),(.25,.491,-.941),.018)
hose('rubber',.011,(.459,.449,-.034),(.489,.392,-.16),(.485,.426,-.41),(.461,.408,-.85),(.447,.319,-.925))
for z in [-.775,-.444,-.237]:
    rounded('rubber',(.466,.442,z),(.068,.084,.013))
for side in (-1,1):
    x=.422+side*.049
    cyl('alloy',(x,.08,-.722),(x,.085,-.701),.004,6)
for i in range(10):
    a=i*2*pi/10
    cyl('rubber',(.422+.038*cos(a),.083+.038*sin(a),-.706),(.422+.038*cos(a),.083+.038*sin(a),-.689),.004,7)
# Real Blender font outlines, with letter centres spaced in metres on the panel.
def legend(txt,x,z,h,d,k='ivory'):
    cv=bpy.data.curves.new('silk','FONT');cv.body=txt;cv.align_x='CENTER';cv.align_y='CENTER';cv.size=h;cv.resolution_u=2
    obj=bpy.data.objects.new('txt',cv);scene.collection.objects.link(obj)
    dep=bpy.context.evaluated_depsgraph_get();ev=obj.evaluated_get(dep);mesh=ev.to_mesh()
    vs=[bm.verts.new(fp(x-v.co.x,d,z+v.co.y)) for v in mesh.vertices]
    for f in mesh.polygons:
        bm.faces.new([vs[i] for i in f.vertices]).material_index=material(k)
    ev.to_mesh_clear();bpy.data.objects.remove(obj,do_unlink=True);bpy.data.curves.remove(cv)
rounded('phosphate',panel,(.373,.074,.231),.009,T)
rounded('oxblood',fp(0,.035,0),(.369,.012,.227),.004,T)
rounded('red',fp(0,.04,0),(.362,.004,.22),.0015,T)
for x in [-.166,.166]:
    for z in [-.097,.097]:
        cyl('phosphate',fp(x,.042,z),fp(x,.044,z),.007)
        cyl('zinc',fp(x,.044,z),fp(x,.049,z),.005,6)
        cyl('dark',fp(x,.049,z),fp(x,.0496,z),.002,6)
for x,label,units,vals in [(.111,'RPM','x 1000',[0,1,2,3,4,5,6]),(0,'OIL','PSI',[0,20,40,60,80]),(-.111,'WATER','°F',[60,110,160,210,260])]:
    for m,depth,rad in [('rubber',.046,.054),('chrome',.048,.052),('satin111',.049,.0495),('rubber',.050,.047)]:
        cyl(m,fp(x,.042,.037),fp(x,depth,.037),rad,48)
    for i in range(25):
        a=2.17-i*4.34/24
        major=i%(24//(len(vals)-1))==0
        rr=.041 if major else .043
        o=fp(x+rr*sin(a),.0504,.037+rr*cos(a))
        box('ember' if (i>20 and x!=0 or x==0 and i<5) else 'ivory',o,(.0022 if major else .0012,.0006,.009 if major else .004),T,a)
    for i,n in enumerate(vals):
        a=2.17-i*4.34/(len(vals)-1)
        legend(str(n),x+.031*sin(a),.037+.031*cos(a),.013 if x>0 else .011,.051)
    legend(label,x,.024,.010,.051)
    legend(units,x,.013,.008,.051,'paper')
    cyl('brass',fp(x,.053,.037),fp(x,.058,.037),.006)
    cyl('rubber',fp(x,.058,.037),fp(x,.06,.037),.004)
for x,m,title in [(.105,'paper','START'),(.016,'red','STOP'),(-.108,'rubber','THROTTLE')]:
    for k,r,d in [('phosphate',.033,.046),('chrome',.031,.050),('rubber',.028,.062),(m,.024,.066)]:
        cyl(k,fp(x,.041,-.056),fp(x,d,-.056),r,32)
    if x>0:
        cyl(m,fp(x,.066,-.056),fp(x,.073,-.056),.021,32)
        legend(title,x,-.056,.011,.0735,'dark' if x>.1 else 'ivory')
    else:
        for j in range(13):
            a=1.75-j*3.5/12
            box('ivory',fp(x+.038*sin(a),.043,-.056+.038*cos(a)),(.0017,.001,.005),T,a)
        legend('THROTTLE',x,-.094,.012,.043)
# Indicator in a recessed bezel
cyl('nickel',fp(-.046,.04,-.055),fp(-.046,.045,-.055),.012)
cyl('dark',fp(-.046,.045,-.055),fp(-.046,.047,-.055),.009)
legend('RUN',-.046,-.078,.01,.043)
finish('rig062')
cyl('glow',(0,0,0),(0,.004,0),.008)
lamp=finish('lamp080')
lamp.location=fp(-.046,.048,-.055);lamp.rotation_euler.x=T
# Rotating sweep lever. Its offset handle moves with the commanded throttle.
rounded('zinc',(0,.005,.015),(.012,.009,.043))
cyl('chrome',(0,.005,.031),(0,.034,.031),.005)
cyl('phosphate',(0,.019,.031),(0,.049,.031),.010)
cyl('ember',(0,.047,.031),(0,.051,.031),.008)
mark=finish('throttle062');mark.location=fp(-.108,.073,-.056);mark.rotation_euler.x=T
box('ember',(0,0,.015),(.003,.002,.049))
box('paper',(0,.0007,.031),(.0015,.001,.014))
needle=finish('needle062');needle.location=fp(.111,.054,.037);needle.rotation_euler.x=T
# Wiring terminals and worm drive clamps follow the line tangents.
original=hose
def hose(k,r,*path):
    original(k,r,*path)
    for a,b in [(path[0],path[1]),(path[-1],path[-2])]:
        v=V(a);t=(V(b)-v).normalized()
        u=t.orthogonal().normalized()
        if r>.012:
            cyl('steel807',v-t*.022,v+t*.009,r*.81)
            cyl('zinc',v+t*.016,v+t*.029,r*1.105,24)
            o=v+t*.023+u*r
            w=t.cross(u)
            cyl('nickel',o-w*.011,o+w*.009,.005)
            cyl('zinc',o+w*.009,o+w*.014,.0055,6)
        else:
            cyl('brass' if r>.008 else 'zinc',v-t*.004,v+t*.018,r*1.46,6)
            cyl('phosphate',v+t*.02,v+t*.029,r*1.19,12)
exec(s[s.index('# Bypass original'):].replace('stand062.blend','stand080.blend'))

