"""Shadetree 353 lower assembly. Blender 4.5 LTS, run from project root.
Reference drawings by observation of In The Garage's short-block photographs
(9, 17, 21, 25, 26): https://inthegaragemedia.com/short-block-wrap-up/
All geometry in mm. Mount points and independent fasteners from shortblock.lua.
"""
from pathlib import Path
import math, json, bmesh
from mathutils import Vector,Matrix
from math import sqrt,atan2,radians
exec(Path('undercar500.py').read_text().split('def wheel(')[0])
materials=json.loads((out/'main.materials.json').read_text())
src=Path('underhood807.py').read_text()
exec(src[src.index('def B('):src.index('def hexhead')].replace('i+sign','i-sign'))
# Populate just the fastener routines used by loose parts.
src=Path('hardware1100.py').read_text()
exec(src[src.index('def flange('):src.index('def pivot(')])
exec(src[src.index('def flipped('):src.index('def rocker(')])
def frame(start,rot,off=(0,0,0)):
    verts[start:]=list(np.asarray(verts[start:])@np.asarray(rot).T + np.array(off)*.001)
    normals[start:]=list(np.asarray(normals[start:])@np.asarray(rot).T)
def mill(mat,outline,a,b,rounding=1,axis='y'):
    """Blender forging tool. Extrude broadside outline, bevel die parting edges."""
    bm=bmesh.new()
    def p(x,z,h):return (x,h,z) if axis=='y' else (x,z,h)
    rings=[[bm.verts.new(p(*v,h)) for v in outline] for h in (a,b)]
    bm.faces.new(rings[0]);bm.faces.new(rings[1][::-1])
    for i in range(len(outline)):
        bm.faces.new([rings[0][i-1],rings[1][i-1],rings[1][i],rings[0][i]])
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if rounding:
        edges=[e for e in bm.edges if e.calc_face_angle()>radians(29)]
        bmesh.ops.bevel(bm,geom=edges,offset=rounding,segments=2,affect='EDGES',clamp_overlap=True)
    bmesh.ops.triangulate(bm,faces=list(bm.faces),ngon_method='BEAUTY')
    bm.normal_update()
    for f in bm.faces:tri(mat,*[tuple(x*.001 for x in v.co) for v in f.verts])
    bm.free()
def sheet(mat,ring):
    r=np.asarray(ring)*.001
    for j in range(1,len(r)-1):tri(mat,r[0],r[j],r[j+1])
def band(mat,a,b,reverse=False,close=True):
    assert len(a)==len(b)
    if reverse:a,b=b,a
    for i in range(0 if close else 1,len(a)):
        sheet(mat,(a[i-1],a[i],b[i],b[i-1]))
def cast_ring(m,x,z,profile,n=36):
    i=len(verts)
    L(m,x,-z,profile,n)
    frame(i,Matrix.Rotation(-pi/2,3,'X'))
def remesh(label,altnames=()):
    save(label)
    if altnames:
        t=(out/f'stg_{label}.dae').read_text()
        for alt in altnames:(out/f'stg_{alt}.dae').write_text(t.replace('stg_'+label,'stg_'+alt))
def journal(m,x,z,a,b,r,n=48):
    cast_ring(m,x,z,[(0,a),(r,a),(r,b),(0,b)],n)
def crank(stroke,suffix):
    radius=stroke*12.7
    for j in range(-2,3):
        y=j*137
        # Polished journals with a chamfer and a visible drilling on each side.
        cast_ring('steel807',0,0,[(0,y-12.8),(28,y-12.8),(30,y-11.8),(30,y+11.8),(28,y+12.8),(0,y+12.8)],48)
        for s in (-1,1):
            C('phosphate',4.2,s*29.64-.45,s*29.64+.45,0,y,16)
            C('epdm',3,s*29.82-.46,s*29.82+.46,0,y,16)
    for j in range(4):
        y=(j-1.5)*137
        t=len(verts)
        # Pin shares the axial plane with the matched rod pair, 56 mm wide.
        journal('steel807',0,radius,y-28,y+28,25)
        for k in (-1,1):
            C('phosphate',3,radius+24.4,radius+25.1,0,y+13*k,14)
            C('epdm',2,radius+24.9,radius+25.22,0,y+13*k,12)
            centre=y+k*42
            half=13.6
            # Forged cheeks flare smoothly into a continuous, radiused
            # counterweight. Keep the shoulder outboard of each bearing.
            # A 383 with standard rods puts the pin boss closer to the
            # outer throws at BDC. Turn down those counterweights 1.5 mm.
            pad=78.8 if j in (1,2) else (80.3 if suffix=='375' else 81.8)
            arc=lambda a,b,n:[(pad*cos(v),pad*sin(v)) for v in np.linspace(a,b,n)]
            outline=[(33,radius+2),(34,6),(35,-8),(42,-17),(57,-23),(65,-26)]
            outline+=arc(-.51,-pi+.51,23)
            outline +=[(-x,z) for x,z in outline[:6][::-1]]
            outline += [(33*cos(v),radius+33*sin(v)) for v in np.linspace(pi-.24,.24,15)]
            mill('iron111',outline,centre-half,centre+half,2.05)
            # A swept machined rim follows the crank throw, with dark blind
            # balance drillings. Local top/bottom profiles remove step edges.
            n0,n1=centre-half+2,centre+half-2
            pts=np.linspace(-pi+.57,-.57,28)
            def hoop(ax,r):return [(r*cos(a),ax,r*sin(a)) for a in pts]
            band('steel807',hoop(n1,pad+.15),hoop(n0,pad+.15),close=False)
            for ax in (n0,n1):
                band('phosphate',hoop(ax,pad-1),hoop(ax,pad+.15),ax==n1,False)
            for off in ((-.23,.04) if j in (0,3) else (.15,)):
                q=len(verts)
                L('phosphate',0,centre,[(0,-pad-.32),(5,-pad-.32),(6,-pad-.1),(6,-pad+.9)],20)
                C('epdm',4.45,-pad-.46,-pad-.32,0,centre,16)
                frame(q,Matrix.Rotation(off,3,'Y'))
            for side in (-1,1):
                face=centre+side*half
                journal('agedIron',0,radius,face-.48,face+.48,28.5)
                journal('steel807',0,radius,face-.64,face+.64,26.4)
            # Relief on the throw face, off-centre to clear the crankpin.
            face=centre+k*half
            journal('phosphate',0,radius,face-.75,face+.75,14,32)
            journal('oil',0,radius,face-.87,face+.87,11,32)
        frame(t,Matrix.Rotation([0,pi/2,-pi/2,pi][j],3,'Y'))
    # Keyed snout and rear bolt flange. The lower sprocket is a distinct part.
    cast_ring('steel807',0,0,[(0,284),(27,284),(27,291),(23,293),(22,295),(22,369),(18.5,371),(18.5,380),(0,380)])
    journal('oil',0,0,379.9,380.6,7.5,18)
    mill('phosphate',[(-3,316),(3,316),(3,360),(-3,360)],21,24,.65,'z')
    cast_ring('steel807',0,0,[(0,-315),(55,-315),(58,-313),(58,-305),(50,-304),(31,-304),(31,-287),(29.8,-285.6),(29.8,-284),(0,-284)])
    journal('oil',0,0,-315.6,-315,12,24)
    for a in around(6,pi/6):
        journal('phosphate',42*cos(a),42*sin(a),-315.45,-314.4,5.6,16)
        journal('oil',42*cos(a),42*sin(a),-315.6,-315,4.5,12)
    save('crankshaft'+suffix)
def halfbearing(mat,a,b,w,up):
    n=32
    rings=[]
    for t in np.linspace(0,pi,n+1):
        rings.append([(r*cos(t),y,up*r*sin(t)) for r,y in [(a,-w),(b,-w),(b,w),(a,w)]])
    for u,v in zip(rings,rings[1:]):band(mat,u,v,up<0)
    sheet(mat,rings[0][::-up]);sheet(mat,rings[-1][::up])
def shell(up):
    halfbearing('nickel',25,26.5,10.9,up)
    halfbearing('steel807',26.5,30.5,10.76,up)
    halfbearing('aluminium111',30.5,34.25,9.9,up)
    halfbearing('ash',34.25,35.25,7.8,up)
    for s in (-1,1):
        outline=[(x*s,z*up) for x,z in [(27,0),(45,0),(45,14),(42,16),(34,16),(30,21),(25,22),(25,15)]]
        mill('aluminium111',outline,-10.6,10.6,1.45)
def conrod(length,suffix):
    shell(1)
    for s in (-1,1):
        C('zinc',5.5,15.5,20.5,s*38,0,6)
        C('steel807',4.2,-26,16,s*38,0,12)
    # Concave I section. Blend a broad, ribbed shoulder into the wrist bushing.
    def section(z,w,d):
        return [(x,y,z) for x,y in [(-w+1,-d),(-w+3,-d),(-w+4,-d+1),(-w+4,-5),(-w+6,-3),
            (w-6,-3),(w-4,-5),(w-4,-d+1),(w-3,-d),(w-1,-d),(w,-d+1),(w,d-1),(w-1,d),
            (w-3,d),(w-4,d-1),(w-4,5),(w-6,3),(-w+6,3),(-w+4,5),(-w+4,d-1),(-w+3,d),(-w+1,d),(-w,d-1),(-w,-d+1)]]
    last=None
    for z,w,d in [(26,21,9),(34,17.7,9),(42,14.5,8.8),(56,12.8,8.5),(78,11.1,8.5),(102,10.8,8.5),(length-23,11.5,8.6),(length-15,13,9),(length-10,15,9)]:
        ring=section(z,w,d)
        if last:band('aluminium111',last,ring)
        last=ring
    cast_ring('brass',0,length,[(11.5,-11),(13,-11),(13,11),(11.5,11),(11.5,-11)])
    cast_ring('aluminium111',0,length,[(13,-10.8),(16.8,-10.8),(18.5,-9),(18.5,9),(16.8,10.8),(13,10.8),(13,-10.8)])
    save('conrod'+suffix)
def cap(loose):
    shell(-1)
    mill('aluminium111',[(-15,-30),(15,-30),(11,-39),(-11,-39)],-8,8,1.45)
    cast('steel807',0,0,-40.5,20,14,2,1.2)
    for s in (-1,1):
        C('steel807',7,-16,-15,s*38,0,18)
        if loose:
            i=len(verts)
            flipped(rodnut,38*s,0,-16)
            p=np.array(verts[i:])
            p[:,0]=.038*s+(p[:,0]-.038*s)*.73
            verts[i:]=list(p)
    remesh('rodCap'+('Loose' if loose else 'Work')+'1100',('rodCap',) if loose else ())
def main(loose):
    halfbearing('nickel',30,32,10.9,-1)
    halfbearing('agedIron',32,41,11,-1)
    halfbearing('iron111',41,44,7,-1)
    for s in (-1,1):
        mill('iron111',[(s*x,z) for x,z in [(32,0),(78,0),(78,-24),(70,-33),(46,-33),(32,-38),(17,-38),(28,-19)]],-11.25,11.25,2.1)
        C('steel807',10.85,-34.2,-32,58*s,0,18)
        T('iron111',4.2,[(s*28,0,-36),(s*36,0,-31),(s*45,0,-20)],10)
        if loose:flipped(lambda:screw(9.55,10),s*58,0,-34.2)
    cast('agedIron',0,0,-44.4,22,12,6,1)
    for x in (-4,0,4):cast('steel807',x,0,-44.5,2,8,1,.25)
    remesh('mainCap'+('Loose' if loose else 'Work')+'1100',('mainCap',) if loose else ())

def piston():
    # Blended forged pin bosses and relieved slipper skirt leave the wrist
    # pin accessible. Full piston flat top datum is retained for carbon decals.
    L('aluminium111',0,0,[(0,19.8),(46,19.8),(49,16),(50,16),(50,20.5),(46,20.5),(46,24.2),
        (50,24.2),(50,27.4),(46,27.4),(46,29.2),(50,29.2),(50,32.4),(46,32.4),(46,34.2),
        (50,34.2),(50,38.1),(49,39.4),(0,39.4)],64)
    for z,h in [(20.6,.95),(23.05,.95),(27.58,1.46),(32.58,1.46)]:
        L('steel807',0,0,[(46,z),(50.3,z),(50.6,z+.2),(50.6,z+h-.2),(50.3,z+h),(46,z+h)],64)
    L('phosphate',0,0,[(46,21.55),(49.25,21.55),(49.25,23.05),(46,23.05)],48)
    for t in around(46):C('zinc',.7,21.55,23.05,49.25*cos(t),49.25*sin(t),6)
    for sign in (-1,1):
        # Crown to skirt transition and relief cut on both pin-axis ends.
        def skirt(r,h,deg):
            return [(sign*r*cos(a),sign*r*sin(a),h+(4+8*(a/radians(deg))**2 if h<-25 else 0)) for a in np.linspace(-radians(deg),radians(deg),27)]
        rings=[skirt(*s) for s in [(45.5,-34,42),(49,-34,42),(49.85,-32,45),(49.85,-15,47),(49.85,-4,54),(49.9,11,57),(49.9,18,78),(45.5,18,78),(45.5,11,57),(45.5,-4,54),(45.5,-15,47)]]
        for j in range(len(rings)):
            band('ash' if j in (3,4,5) else 'aluminium111',rings[j-1],rings[j],close=False)
        for j in (-1,0):
            for indices in ((1,2,10,0),(2,3,9,10),(3,4,8,9),(4,5,7,8),(5,6,7)):
                sheet('aluminium111',[rings[i][j] for i in indices][::1 if j==0 else -1])
        t=len(verts)
        cast_ring('aluminium111',0,0,[(11.6,12),(15.6,12),(16.6,14),(16.6,39),(15.6,41),(11.6,41),(11.6,12)])
        mill('aluminium111',[(-22,18),(-16,-5),(16,-5),(22,18)],13,39,1.5)
        cast_ring('nickel',0,0,[(11.6,41),(13.8,41),(13.8,41.8),(11.6,41.8),(11.6,41)])
        journal('oil',0,0,40.9,41.2,10)
        cast_ring('steel807',0,0,[(7.8,40),(9,40),(9,42),(7.8,42),(7.8,40)])
        for sx in (-1,1):T('aluminium111',3,[(sx*37,27,14),(sx*27,31,3),(sx*16,34,-7)],10)
        if sign<0:frame(t,Matrix.Rotation(pi,3,'Z'))
    cast_ring('steel807',0,0,[(7.8,-41),(11.5,-41),(11.5,41),(7.8,41),(7.8,-41)])
    save('piston')
def pump():
    # Pump on the +Y end main cap. The drive spigot nests against the cap
    # and the inlet reaches through a flange below the pan seal.
    # The entire rotating counterweight clears the inlet shelf. The
    # upward riser is centred under the front main, beyond the last throw.
    t=len(verts)
    mill('iron111',[(6,-1),(6,-11),(11,-17),(48,-17),(53,-14),(53,20),(49,29),
                   (34,29),(32,20),(32,3),(30,1),(8,1)],-32,32,1.8)
    frame(t,Matrix.Rotation(pi/2,3,'Z'))
    cast('iron111',0,43,26,54,19,13,2)
    cast('steel807',0,44,38,45,18,5.2,1.1)
    for x in (-17,17):
        T('iron111',4,[(x,14,-3),(x,34,-4),(x,39,25)],10)
    for x in (-13,13):
        L('steel807',x,30,[(0,-23),(17,-23),(18,-21),(18,-17),(0,-17)],20)
        C('zinc',6,-27,-22,x,30,6)
        C('phosphate',3.8,-27.1,-27,x,30,14)
    for x in (-24,24):
        for y in (12,47):
            C('steel807',6,-19,-14,x,y,14)
            C('zinc',5,-24,-19,x,y,6)
    T('iron111',11,[(0,20,-10),(0,4,-13),(0,-15,-27)],16)
    journal('steel807',0,-27,-21,-15,13,24)
    save('oilPump')
    T('steel807',9,[(0,0,0),(0,-53,-2),(0,-82,-5),(0,-116,-18),(0,-145,-39),(0,-158,-57),(0,-170,-74),(0,-185,-81),(0,-195,-82)],20)
    journal('brass',0,0,-9,-4,10.2,22)
    L('steel807',0,-195,[(0,-96),(45,-96),(45,-94),(43,-94),(32,-83),(18,-79),(0,-79)],40)
    L('nickel',0,-195,[(38,-110),(43,-110),(45,-108),(45,-104),(43,-102),(43,-94),(39,-94),(38,-110)],40)
    C('phosphate',38.5,-108,-95,0,-195,40)
    for x in range(-36,37,4):
        w=(38**2-x*x)**.5
        T('steel807',.55,[(x,-195-w,-108.6),(x,-195+w,-108.6)],5)
        T('steel807',.55,[(-w,-195+x,-108.3),(w,-195+x,-108.3)],5)
    save('pickup')
def wheel(x,y,z,r,n=24):
    return [(x+r*cos(a),y+r*sin(a),z) for a in around(n)]
def flange_tile(m,x0,x1,y0,y1,cx,cy,r,z0,z1,ends=True):
    assert x0<cx<x1 and y0<cy<y1
    def frame(z):return [(x,y,z) for x,y in [(x1,y1),(x0,y1),(x0,y0),(x1,y0)] for i in range(6)]
    rings=[wheel(cx,cy,z,r) for z in [z0,z1]]
    band(m,rings[0],frame(z0))
    band(m,frame(z1),rings[1])
    band(m,rings[1],rings[0])
    if ends:
        side=lambda z:[(x,y,z) for x,y in [(x1,y1),(x0,y1),(x0,y0),(x1,y0)]]
        band(m,side(z0),side(z1))
def pan(loose):
    # One pressed shell, with a large pickup well, narrower rail returns,
    # soft transitions and an internal windage tray. 0 mm is the seal plane.
    def bottom(y):
        q=min(1,max(0,(y+157)/83))
        return -69-67*q*q*(3-2*q)
    def section(w,d,r,dz,t=0):
        ring=[]
        for j,(u,v) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for a in np.linspace(j*pi/2,(j+1)*pi/2,8):
                x=u*(w-r)+r*cos(a)
                y=v*(d-r)+r*sin(a)
                ring.append((x,y,dz+bottom(y)*t))
            if j%2:
                for y in [-157,-147,-130,-106,-86,-74][::u]:
                    ring.append((u*w,y,dz+bottom(y)*t))
        return ring
    def floor(ring,rev):
        # Side samples occupy 16..21 going down -X and 38..43 going up +X.
        assert len(ring)==44
        sheet('dark',ring[:17][::rev]+[ring[-1]][::rev] if rev==1 else [ring[-1]]+ring[16::-1])
        sheet('dark',ring[21:39][::rev])
        for i in range(16,21):
            sheet('dark',[ring[i],ring[i+1],ring[58-i],ring[59-i]][::rev])
    # CCW from above. Sweep the exterior up then descend on the inside.
    outer=[(123,263,27,0,1),(135,275,29,2,1),(144,285,30,7,1),(150,293,32,15,1),
           (157,299,32,-3,.45),(161,303,31,-14,0),(165,306,29,-8,0),(170,310,25,-7,0),
           (170,310,25,0,0),(163,305,28,-1,0),(159,301,30,-5,0),(157,300,29,-12,0),
           (153,295,29,0,.45),(146,289,29,17,1),(140,281,29,10,1),
           (133,272,27,6,1),(123,263,27,4,1)]
    last=section(*outer[0])
    floor(last,-1)
    for j,p in enumerate(outer[1:],1):
        nxt=section(*p)
        band('phosphate' if j in (6,9,10,11) else 'dark',last,nxt)
        last=nxt
    floor(last,1)
    for side in (-1,1):
        l,h=sorted([side*170,side*192.5])
        for i in range(4):
            y=(i-1.5)*180
            flange_tile('dark',l,h,max(y-90,-310),min(y+90,310),side*181,y,5.4,-8,0)
            L('steel807',side*181,y,[(5.4,-10),(10,-10),(10,-8),(5.4,-8),(5.4,-10)],24)
            if loose:
                i=len(verts)
                flipped(lambda:screw(6.5,7),side*181,y,-10)
                verts[i:]=list(np.minimum(verts[i:],[np.inf,np.inf,0]))
        for y in (-284,284):
            cast('dark',side*158,y,-6.9,33,55,6.9,5)
        cast('dark',0,side*317,-8,372,16,8,4)
        # Each tray wing has two stamped drain openings. The central slot
        # leaves at least 10 mm around the pickup bell during insertion.
        lo,hi=sorted([side*59,side*154])
        for y in (-12,123):
            flange_tile('ash',lo,hi,y-67.5,y+67.5,side*103,y,13,-49,-46.5)
            L('steel807',side*103,y,[(13,-46.4),(14,-45.2),(17,-45.2),(18,-46.5),(13,-46.5)],24)
        cast('ash',side*60.5,55.5,-60,3,268,13,1)
        # Spot-welded returns on the inner wall. The tray itself reaches
        # x=154 mm, but the swept casting has a slight positive draft.
        # A short horizontal foot and a 16 mm upright secure each corner.
        for y in (-56,168):
            cast('steel807',side*145,y,-47.4,21,29,3,1)
            cast('steel807',side*153.8,y,-46,4.4,29,16,1.3)
            for dy in (-7,7):
                C('phosphate',2.6,-44.5,-44.1,side*141,y+dy,12)
        for direction in (-1,1):
            T('ash',2.8,[(side*68,55+direction*108,-46),(side*110,55,-46),(side*142,55-direction*107,-46)],10)
        # External drawn flutes taper into the deep well.
        for y in (-45,22,89,156,223):
            T('dark',4,[(side*159,y,-22),(side*156,y,-64),(side*151,y,-100),(side*146,y,-119)],10)
        for x in (62,102):
            T('dark',3,[(side*x,-62,-135),(side*x,25,-136),(side*x,228,-135)],10)
    journal('steel807',0,-98,291,318,17,28)
    journal('nickel',0,-98,318,321,15,24)
    journal('brass',0,-98,321,335,13,6)
    journal('phosphate',0,-98,335,336,6,16)
    remesh('sump'+('Loose' if loose else 'Work')+'1100',('sump',) if loose else ())
def seal():
    for side in (-1,1):
        l,h=sorted([side*170,side*192.5])
        for i in range(4):
            y=(i-1.5)*180
            flange_tile('rubber',l,h,max(y-90,-310),min(y+90,310),side*181,y,5.4,-1,4)
        cast('rubber',0,side*317,-1,372,16,5,3)
    save('sumpSeal')
if __name__=='__main__':
    piston()
    for length,suffix in ((144.78,''),(152.4,'600')):conrod(length,suffix)
    for loose in (False,True):
        cap(loose)
        main(loose)
        pan(loose)
    seal()
    pump()
    # Engine-mounted reinforcing strips replace the legacy floating ribs.
    for s in (-1,1):
        cast('phosphate',s*163,0,-504,8,518,6,2)
        for j in range(3):
            cast('dark',s*163,180*(j-1),-518,8,23,15,3)
    save('sump155')
    for inches,suffix in ((3.51,''),(3.25,'325'),(3.75,'375'),(4.,'400')):crank(inches,suffix)
    ns={}
    native=Path('native155.py').read_text()
    exec(native[:native.index('for name in (')],ns)
    ns['add']('sump','sumpLoose1100',0,0,-.49)
    ns['add']('sump','sump155')
    ns['ns']['emit']()


