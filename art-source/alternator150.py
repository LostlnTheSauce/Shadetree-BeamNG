"""Blender 1.5.0 alternator, V sheave and installed group. Bake after front250.
Run from the source directory, followed by python front250.py --check.
The housing is local to the shaft. Keep the fixed post and moving nuts separate.
"""
from boost150 import (SHOP, ET, V, X, Y, Z, cos, sin, pi, around, turn, loft,
                      ring, pad, pin, screw, export, write, np, tube)

def alternator():
    p=V((0,0,0))
    # Laminated stator between open end bells. The rotor sits behind the slots.
    turn('phosphate',p,[(-136,29),(-122,43),(-58,43),(-41,29)],Y,36)
    ring('dark',-103*Y,Y,27,64,43,40)
    for y in (-102,-97,-92,-87,-82):ring('steel807',y*Y,Y,2,65,62,36)
    for a in around(16):
        u=X*cos(a)-Z*sin(a)
        v=Y.cross(u)
        # Paired enamel windings, curved back through the armature slots.
        for d in (-1,1):
            start=-103 if d<0 else -76
            for j in (0,1):
                r=51+j*6
                points=[r*u+(start+d*h)*Y+w*v for w,h in [(-8,-1),(-8,13),(0,23-j*5),(8,13),(8,-1)]]
                tube('lead111_2',points,3.1,6,0)
    for back in (False,True):
        v=-Y if back else Y
        base=Y*(-103 if back else -76)
        turn('alloy',base,[(0,66),(2,68),(7,68),(8,66),(8,58),(0,58)],v,40,True)
        turn('nickel',base,[(29,65),(31,66),(36,65),(39,61),(39,56),(30,56)],v,40,True)
        for a in around(16):
            radial=X*cos(a)-Z*sin(a)
            width=v.cross(radial)
            # A single casting rib sweeps around the corner, leaving both
            # end and side windows clear down to the winding bundle.
            rows=[]
            for h,r,w in ((5,63,5),(28,62,4),(35,60,4),(39,52,4),(42,39,3),(44,23,3)):
                c=base+v*h+radial*r
                inward=(radial*max(0,r-52)+v*max(0,min(h-23,10))).normalized()
                rows.append([c+width*x+inward*z for x,z in [(-w,-3),(w,-3),(w,2),(w-1,3),(1-w,3),(-w,2)]])
            # Rib profile normal points toward -v while stations follow v.
            loft('alloy',rows[::-1])
        turn('steel807',base,[(27,22),(36,27),(45,26),(49,22)],v,28)
        ring('nickel',base+v*47,v,4,22,15)
    # Pivot and adjuster ears take the retained bracket sleeves.
    for sign in (-1,1):
        x=74*sign
        ring('alloy',(x,-97,0),Y,49,14,9.3,22)
        ring('nickel',(x,-50,0),Y,5,14,9.3,22)
        for h in (-8,8):pin('alloy',(sign*56,-88,h),(x,-66,h),5,10)
    # The four installed tie rods are alt155. Shoulders stop at the washer.
    for a in around(4,.78):
        u=X*cos(a)+Z*sin(a)
        turn('alloy',60*u,[(-42,7),(-26,7),(-11,6),(-10,5),(-10,3.5),(-42,3.5)],Y,12,True)
        screw(60*u-Y*140,-Y,4,'zinc')
    turn('phosphate',p,[(-153,17),(-152,19),(-150,19)],Y,24)
    pin('zinc',-154*Y,-153*Y,11,16)
    # Insulated rear auxiliary terminal and two-blade regulator socket.
    pin('alloy',(30,-122,23),(30,-145,23),13,14)
    pin('red',(30,-145,23),(30,-153,23),12,16)
    pin('brass',(30,-153,23),(30,-163,23),5.5,12)
    pin('plated',(30,-154,23),(30,-159,23),8,6)
    pad('rubber',-28,-144,8,31,19,18,4,1)
    for x in (-35,-22):
        pad('brass',x,-156,15,6,6,2,.75)
    # External stamped fan on the bearing shoulder. Leave the tie rods clear.
    turn('phosphate',p,[(-28,16),(-26,26),(-22,34),(-20,33),(-24,23),(-26,16)],Y,36,True)
    for a in around(12):
        u=X*cos(a)-Z*sin(a)
        v=Y.cross(u)
        rows=[]
        for r,w,edge in ((24,0,-21),(37,3,-13),(52,11,-10)):
            rows.append([r*u+(w+offset)*v+h*Y for offset,h in [(-1,-25),(1,-25),(1,edge),(-1,edge)]])
        loft('steel807',rows)
    # Existing belt center Y=430. Keep 32 mm pitch and flank clearance.
    turn('phosphate',p,[(-6.4,33.4),(-5.6,35),(-4.5875,35),(-1.5,25.5),(3.5,25.5),
                         (6.5875,35),(7.6,35),(8.6,33),(19,33),(20,31),(20,22),(6,15),(-5,15)],Y,48,True)
    turn('dark',p,[(-27,15),(-24,17),(-8,16),(6,16),(13,19),(18,16),(21,16)],Y,28)
    ring('nickel',21*Y,Y,2,15,8)
    turn('chrome',p,[(23,11),(31,11),(33,9)],Y,6)
    pin('phosphate',Y*33,Y*34,6,12)
    export('auxAlternator',road=False)

def driving():
    # Consolidate only the independent native155 alternator visibility group.
    # All offsets are in meters. hex105 defaults to Z up in workshop space.
    vertices=[]
    normals=[]
    faces={}
    for name,offset in [('auxAlternator',(-.226,.429,-.146)),('frontBracket1100',(0,0,0)),
                        ('hex105',(-.300,.390,-.146)),('hex105',(-.152,.390,-.146)),('alt155',(0,0,0))]:
        d=ET.parse(SHOP/f'stg_{name}.dae')
        p,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in d.findall('.//{*}float_array')]
        if name=='hex105':
            p=p[:,[0,2,1]]*(1,1,-1)
            n=n[:,[0,2,1]]*(1,1,-1)
        for t in d.findall('.//{*}triangles'):
            dst=faces.setdefault(t.get('material')[4:],[])
            dst.extend((np.fromstring(t.find('{*}p').text,sep=' ',dtype=int)[::2]+len(vertices)).tolist())
        vertices.extend(p+offset)
        normals.extend(n)
    _,first,ids=np.unique(np.column_stack((vertices,normals)),axis=0,return_index=True,return_inverse=True)
    groups={k:ids[v].tolist() for k,v in faces.items()}
    write('alt',np.asarray(vertices)[first],np.asarray(normals)[first],groups,shop=False)

if __name__=='__main__':
    alternator()
    driving()
