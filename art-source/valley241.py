"""353 lifter valley. Run after metal805 from the project root with Python + NumPy.
Dimensions here are millimetres. This only writes stand block and driving castings.
"""
from math import cos, sin, pi, sqrt
from pathlib import Path
import json

# Coordinates of the tappets in service.lua. The two rows follow alternate
# lobes on the cam. The final 2 mm of each lip belong to liftSeat150.
PITCH = 68
STAGGER = 14
SOCKET = 63
CAM_Z = -210
K = 1 / sqrt(2)
CAM_R = 27
BORE = 12.1

def draw(tri):
    # The early whole-project build runs before the extended material set.
    # The standalone pass below uses the final PBR materials.
    library = tri.__globals__.get('materials', {})
    fallback = dict(agedIron='ash', iron111='ash', phosphate='dark', steel807='alloy', aluminium111='alloy')
    def panel(material, a, b, c, d, side=1):
        if 'stg_'+material not in library:
            material = fallback.get(material, material)
        if side < 0:
            b,d = d,b
        tri(material,a,b,c)
        tri(material,a,c,d)

    def pt(x,y,z):
        return (x*.001, y*.001, z*.001)

    def strip(mat, a, b, side=1):
        assert len(a)==len(b)
        for i in range(len(a)):
            panel(mat,a[i-1],b[i-1],b[i],a[i],side)

    def along(mat, xz, start, end, side=1):
        for (x,z),(u,h) in zip(xz,xz[1:]):
            panel(mat,pt(x,start,z),pt(u,start,h),pt(u,end,h),pt(x,end,z),side)

    # Circle-to-rectangle transitions keep a continuous casting between
    # adjacent bores. Six sectors per quadrant, same as liftSeat150.
    def square(a,b,h):
        corners=[(b,h),(a,h),(a,-h),(b,-h),(b,h)]
        return [(x+(u-x)*j/6,y+(v-y)*j/6)
                for (x,y),(u,v) in zip(corners,corners[1:]) for j in range(6)]

    circle=[(cos(k*pi/12),sin(k*pi/12)) for k in range(3,27)]
    def arc(w):
        return sqrt(CAM_R**2-w*w)

    # w is transverse to the lifter, l is distance from cam along its axis.
    def roof(w):
        return sqrt(32**2-w*w) if w<=12 else 29.665+(w-12)*.228
    def local(side,w,y,l):
        return pt(side*K*(l+w),y,CAM_Z+K*(l-w))

    lo, hi = -19.1,31
    def section(w):
        return (K*(roof(w)+w), CAM_Z+K*(roof(w)-w))
    x0,z0=section(lo)
    x1,z1=section(hi)
    x2,z2=77,-204.9
    def floor_z(x):
        return z1+(x-x1)*(z2-z1)/(x2-x1)

    # Narrow longitudinal oil-feed rib. Radius transitions are visible
    # from above between the staggered bore pairs.
    along('aluminium111',[(-x0,z0),(-4.3,-175.7),(-3,-174),(-1.5,-173.35),
            (1.5,-173.35),(3,-174),(4.3,-175.7),(x0,z0)],-286,286)
    for side in (-1,1):
        def p(x,y,z):
            return pt(side*x,y,z)

        for i in range(8):
            yc=(i-3.5)*PITCH+side*STAGGER
            def band(r,l):
                return [local(side,r*u,yc+r*v,l) for u,v in circle]

            # Hollow passage through the cam tunnel roof. The bottom of
            # the sleeve opens directly into the cam gallery.
            rim=[local(side,BORE*u,yc+BORE*v,arc(BORE*u)) for u,v in circle]
            # Three radial steps keep the chord sag below the largest lobe
            # clearance, even at the corners of the rectangular patch.
            layer=rim
            boundary=square(-CAM_R*K,CAM_R*K,34)
            for t in (.38,.72,1):
                patch=[]
                for (u,v),(wr,yr) in zip(circle,boundary):
                    w=wr*t+BORE*u*(1-t)
                    patch.append(local(side,w,yc+yr*t+BORE*v*(1-t),arc(w)))
                strip('dark',layer,patch,-side)
                layer=patch
            wall=band(BORE,SOCKET-2)
            strip('oil',rim,wall,side)
            shoulder=band(16.55,SOCKET-2)
            strip('phosphate',wall,shoulder,side)
            outer=band(17.7,59.2)
            strip('aluminium111',shoulder,outer,side)
            # The webs of a pair rise together between their bores. Keep
            # the intervening channels low so oil drains into the pockets.
            def paired(y):
                return y*(1 if i%2==0 else -1)>0
            def swell(w,y):
                if not paired(y) or abs(y)<34: return 0
                return 21*max(0,1-((w-5.95)/25.05)**2)**1.4
            root=[local(side,u*(19.15 if u>=0 else 18.55),yc+v*22,45+9*v*v*paired(v)) for u,v in circle]
            strip('aluminium111',outer,root,side)
            land=[local(side,w,yc+y,roof(w)+swell(w,y)) for w,y in square(lo,hi,34)]
            foot=[tuple(.66*r+.34*l for r,l in zip(a,b)) for a,b in zip(root,land)]
            foot=[(x-.0018*side,y,z-.0018) for x,y,z in foot]
            strip('aluminium111',root,foot,side)
            strip('aluminium111',foot,land,side)

            # Alternating recessed oil returns with a radiused mouth.
            if i%2==0:
                xc=(x1+x2)*.5
                def drain(r,d):
                    return [p(xc+r*u,yc+18+r*v,floor_z(xc+r*u)-d) for u,v in circle]
                edge=[p(x,yc+y,floor_z(x)) for x,y in square(x1,x2,34)]
                rim=drain(9.5,0)
                mouth=drain(8,-.65)
                lip=drain(6.5,2.2)
                well=drain(5.4,8)
                strip('aluminium111',rim,edge,side)
                strip('iron111',mouth,rim,side)
                strip('phosphate',lip,mouth,side)
                strip('oil',well,lip,side)
                strip('oil',[p(xc,yc+18,floor_z(xc)-10)]*24,well,side)
            else:
                along('aluminium111',[(side*x1,z1),(side*x2,z2)],yc-34,yc+34,side)

            # Scalloped ribs leading from the lifter casting towards the
            # head. Each rib ends before the deck, clear of the gasket.
            rib=[(44,-189,8),(50,-193,8),(59,-199,7),(68,-203,6),
                 (74,-204,5),(79,-203.5,4)]
            last=None
            for x,z,w in rib:
                base=(floor_z(x) if x<77 else x-281.9)-4
                rim=[p(x,yc+y,h) for y,h in [(-w-2,base),(-w,z-3),(-w+3,z),(w-3,z),(w,z-3),(w+2,base)]]
                if last:
                    for j in range(5):
                        panel('aluminium111',last[j],rim[j],rim[j+1],last[j+1],side)
                else:
                    for j in range(1,5):
                        panel('aluminium111',rim[0],rim[j],rim[j+1],rim[0],side)
                last=rim
            for j in range(1,5):
                panel('aluminium111',rim[0],rim[j],rim[j+1],rim[0],-side)

        # Fill the stagger at the end of each row. The inner half of
        # the deck is left machined all the way to the outer corner.
        edge=[section(lo+(hi-lo)*j/6) for j in range(7)]+[(x2,z2)]
        gap=sorted((-side*286,-side*258))
        along('aluminium111',[(side*x,z) for x,z in edge],*gap,side)
        along('aluminium111',[(side*x2,z2),(side*113.65,-168.25)],-286,286,side)
        # Between the outer edge and the bore wall, close the underside
        # seen when the block is turned over for the crank and main caps.
        along('agedIron',[(side*26,-228),(side*51,-223),(side*63,-218.8)],-286,286,-side)
        for sign in (-1,1):
            far=sign*303
            near=sign*(272+side*sign*STAGGER)
            points=[(side*K*(arc(w)+w),CAM_Z+K*(arc(w)-w))
                    for w in [-CAM_R*K+j*2*CAM_R*K/6 for j in range(7)]]
            along('dark',points,min(near,far),max(near,far),-side)

    # Cam bore and outside of the lower tunnel.
    for r,m,a,b,normal in [(CAM_R,'dark',pi,2*pi,-1),(32,'agedIron',pi,2*pi,1)]:
        points=[(r*cos(a+(b-a)*j/24),CAM_Z+r*sin(a+(b-a)*j/24)) for j in range(25)]
        along(m,points,-303,303,-normal)

    # Front and rear cast bridges with bare gasket lands. Keep the two
    # circular cam access holes open even without the timing cover.
    for end in (-1,1):
        for j in range(48):
            def bridge(i):
                c,s=cos(i*pi/24),sin(i*pi/24)
                distance=min(114/(abs(c)+1e-9),(57 if s>0 else 42)/(abs(s)+1e-9))
                return (pt(27*c,300*end,CAM_Z+27*s),pt(distance*c,300*end,CAM_Z+distance*s))
            a,b=bridge(j)
            c,d=bridge(j+1)
            panel('ember',a,b,d,c,-end)
        shape=[(-114,-174),(-114,-154),(-110,-151),(110,-151),(114,-154),(114,-174)]
        along('ember',shape,*sorted((end*285,end*300)))
        along('steel807',[(-109,-150.8),(109,-150.8)],*sorted((end*287,end*298)))
        for side in (-1,1):
            rim=[(x,CAM_Z+sqrt(28.4**2-x**2)) for x in (0,8,14,18,22,26)]
            rim.extend([(30,-207),(47,-212),(77,-209),(114,-172)])
            for (x,z),(u,h) in zip(rim,rim[1:]):
                panel('aluminium111',pt(side*x,end*285,z),pt(side*x,end*285,-151),
                      pt(side*u,end*285,-151),pt(side*u,end*285,h),-end*side)

        # Round cast gallery at the end of the valley. The well has a
        # shadowed floor above the cam bore, like a blind oil passage.
        def neck(r,z):
            return [pt(u*r,end*270+v*r,z) for u,v in circle]
        section0=neck(0,-171)
        for m,r,z in [('oil',12,-169),('phosphate',13,-141),('alloy',14.4,-139),
                      ('steel807',19.3,-139),('aluminium111',21,-140.7),
                      ('aluminium111',21.8,-166),('aluminium111',21.8,-176)]:
            section1=neck(r,z)
            strip(m,section0,section1)
            section0=section1
        # At the base, draw the collar back towards the end rail and
        # blend it into the tunnel clear of the two outmost lifter bores.
        section1=[pt(18*u,end*276+18*v,CAM_Z+sqrt(31**2-(18*u)**2)) for u,v in circle]
        strip('aluminium111',section0,section1)

def smooth(lib):
    # Average only the little fillets and the smoothly blended cast planes,
    # keeping all machined seats, deck faces and sharp ears hard-edged.
    from collections import defaultdict
    import numpy as np
    verts=lib['verts']
    normals=lib['normals']
    buckets=defaultdict(list)
    for mat in ('stg_agedIron','stg_iron111','stg_aluminium111'):
        for i in lib['faces'][mat]:
            buckets[tuple(np.round(verts[i],7))].append(i)
    for group in buckets.values():
        n=np.array([normals[i] for i in group])
        averaged=((n @ n.T)>.45) @ n
        averaged/=np.linalg.norm(averaged,axis=1)[:,None]
        for i,row in zip(group,averaged): normals[i]=row

def rebuild():
    # Match the legacy production sequence without running projects that
    # also overwrite materials, unrelated parts, JBeam or UI assets.
    import casting035
    lib={'__file__':__file__, 'casting035':casting035}
    exec(Path('undercar500.py').read_text().split('def wheel(')[0],lib)
    base=lib['out']
    lib['materials']=json.loads((base/'main.materials.json').read_text())
    casting035.build(*(lib[k] for k in ('verts','normals','box','cyl','pipe','tri','lathe')),lambda key:None)
    # 805 deck finish, without the now obsolete row of dummy tappet
    # circles. The original block had already inherited the deck cuts.
    finish=Path('metal805.py').read_text()
    exec("for side in (-1,1):\n"+finish[finish.index("  start=len(verts)"):finish.index("  for j in range(8):")],
         dict(lib,tint='ember'))
    smooth(lib)
    lib['save']('longblock')
    master=(base/'stg_longblock.dae').read_text()
    for n in range(1,7):
        paint=master.replace('stg_longblock','stg_longblockP'+str(n)).replace('stg_ember','stg_paint'+str(n))
        (base/f'stg_longblockP{n}.dae').write_text(paint)

    # Same visibility groups and offsets as native400. Reserve a tighter
    # weld tolerance for machined surfaces on the new valley.
    native=Path('native400.py').read_text()
    script=native[:native.index("(out/'sg4.main.materials.json')")]+native[native.index('meshes=[]'):native.index("    j={'stg400_installed'")]
    script=script.replace('step=.0001 if name.startswith','step=.0008 if mat in ("sg4_agedIron","sg4_aluminium111","sg4_iron111","sg4_phosphate","sg4_steel807") else .0001 if name.startswith')
    # Large existing dark and oil groups include the tunnel surface.
    # Keep native simplification elsewhere while protecting its open holes.
    script=script.replace("            _,first,remap=", """
            # Preserve the 27 mm cam opening, including the painted ends.
            points=v[ix]
            bore=(np.abs(points[:,0])<.072)&(points[:,2]>.49)&(points[:,2]<.63)
            cells[bore]=np.rint(points[bore]/.0008).astype(int)
            _,first,remap=""")
    ns={}
    exec(script,ns)
    for i in range(1,7):
        ns['add']('casting' if i==1 else 'casting'+str(i),'longblockP'+str(i))
    ns['emit']()

def check():
    """Test the emitted triangles, including native vertex welding."""
    import numpy as np
    from xml.etree import ElementTree as ET

    def distances(faces,origin,axis):
        # Two-sided ray test, so an inverted cap still blocks a bore.
        x,y,z=faces.transpose(1,0,2)
        a,b=y-x,z-x
        h=np.cross(axis,b)
        det=(a*h).sum(1)
        keep=np.abs(det)>1e-6
        f=1/det[keep]
        s=origin-x[keep]
        u=(s*h[keep]).sum(1)*f
        q=np.cross(s,a[keep])
        v=(q*axis).sum(1)*f
        t=(q*b[keep]).sum(1)*f
        return t[(u>=-1e-7)&(v>=-1e-7)&(u+v<=1.0000001)]

    stand=Path('mod/art/shapes/shadetree_grant')
    road=Path('mod/vehicles/barstow')
    master=(stand/'stg_longblock.dae').read_text()
    for n in range(1,7):
        painted=(stand/f'stg_longblockP{n}.dae').read_text()
        assert painted.replace(f'stg_longblockP{n}','stg_longblock').replace(f'stg_paint{n}','stg_ember')==master,n

    for n in range(7):
        file=road/('sg4_casting'+('' if n==1 else str(n))+'.dae') if n else stand/'stg_longblock.dae'
        materials=json.loads((file.parent/('sg4.main.materials.json' if n else 'main.materials.json')).read_text())
        tree=ET.parse(file)
        points,normals=[np.fromstring(g.text,sep=' ').reshape(-1,3) for g in tree.findall('.//{*}float_array')]
        assert np.isfinite(points).all() and np.max(abs(np.linalg.norm(normals,axis=1)-1))<1e-5
        if n:  # Invert the driving transform from native400.
            points=(points-[0,-1.2,.75+(n-3)*.0016])*[-1,-1,1]
        batches=[]
        for g in tree.findall('.//{*}triangles'):
            assert g.get('material') in materials
            pairs=np.fromstring(g.find('{*}p').text,sep=' ',dtype=int).reshape(-1,2)
            assert pairs.min()>=0 and pairs.max()<len(points)
            batches.append(points[pairs[:,0]].reshape(-1,3,3)*1000)
        mesh=np.concatenate(batches)
        def nearby(center,d):
            return mesh[np.all(np.min(mesh,1)<=center+d,axis=1)&np.all(np.max(mesh,1)>=center-d,axis=1)]
        tunnel=nearby(np.array([0,0,CAM_Z]),np.array([27,310,27]))
        # Largest cam lobe extends 17 + .560 in * 25.4 / 1.5 = 26.483 mm.
        for a in np.arange(96)*pi/48:
            t=distances(tunnel,[26.5*cos(a),-310,CAM_Z+26.5*sin(a)],[0,1,0])
            assert not ((t>=0)&(t<=620)).any(), (file,'cam',a)
        for side in (-1,1):
            axis=np.array([side*K,0,K])
            for i in range(8):
                center=np.array([0,(i-3.5)*PITCH+side*STAGGER,CAM_Z])
                region=nearby(center+axis*36,np.array([40,15,40]))
                for a in np.arange(24)*pi/12:
                    across=np.array([side*K*cos(a),sin(a),-K*cos(a)])
                    clear=distances(region,center+11.7*across,axis)
                    stop=distances(region,center+14*across,axis)
                    assert not ((clear>5)&(clear<70)).any(), (file,'lifter',side,i,a)
                    assert (abs(stop-(SOCKET-2))<.001).any(), (file,'seat',side,i,a)
        print(file.name,'cam tunnel, 16 tappet bores and seat lands verified')


if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true',help='Check existing geometry without rebuilding')
    if not parser.parse_args().check:
        rebuild()
    check()
