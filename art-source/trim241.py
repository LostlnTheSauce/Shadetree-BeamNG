"""Blender 4.5. Contour the 353 intake casting against both 45 degree banks.

Keep the carb pad and thermostat seats from intake1100. The original flat
underside crossed the path of the pushrods. In the carb-pad frame the
compressed gasket requires |X|-Z <= 119 mm up to the top of the head.
Run before seat241.py, which bakes the driving copies in vehicle coordinates.
"""
import bmesh
from pathlib import Path
import numpy as np

original=Path('intake1100.py').read_text()
# Share the foundry profile, runner loft, and unmodified upper features.
helpers=original[:original.index('def build(')]
exec(helpers.replace('(s*126,y,38),(s*143,y,14)','(s*112,y,43),(s*122,y,22)'))
pad=original[original.index('    # Four rounded ears'):original.index('    save(name)')]
exec('def upper(k,face,dual):\n'+pad)

def contour(k,rings):
    bm=bmesh.new()
    stack=[]
    for ring in rings:
        v=[bm.verts.new(p*1000) for p in ring]
        if stack:
            prev=stack[-1]
            for i in range(len(v)):
                bm.faces.new((prev[i-1],prev[i],v[i],v[i-1]))
        stack.append(v)
    bm.faces.new(stack[0][::-1])
    bm.faces.new(stack[-1])
    bmesh.ops.triangulate(bm,faces=list(bm.faces),quad_method='BEAUTY',ngon_method='BEAUTY')
    bm.normal_update()
    for face in bm.faces:
        tri(k,*[np.array(v.co)*.001 for v in face.verts])
    bm.free()

def rail(k,s,y,length,levels):
    # Seats sit on the diagonal. The outer edge widens as the casting rises.
    rings=[]
    for z,x0,x1,r in levels:
        assert x1-z<=119
        rings.append(loop(s*(x0+x1)*.5,y,z,x1-x0,length,r))
    contour(k,rings)

def boss(k,face,s,y):
    # Project the outboard half of each foot over the rolled edge. Keep
    # the stem clear and the bright washer flush on the 24 mm land.
    x=136*s
    # Split at the shoulder tangent. Triangulating across that crease would
    # throw the middle of a chord below the gasket plane at the stud.
    seam=118.85+23.8
    angle=math.acos((s*seam-x)/12)
    angles=sorted([*around(28),angle,2*math.pi-angle])
    def ring(r,z,seat=False):
        result=[]
        for a in angles:
            u=x+r*cos(a)
            h=min(23.8,max(z,abs(u)-118.85)) if seat else z
            result.append(np.array((u,y+r*sin(a),h))*.001)
        return result
    root=ring(12,13,True)
    outer=ring(12,24)
    rim=ring(10.8,24)
    bore=ring(5.8,24)
    band(k,root,outer)
    band(k,outer,rim)
    band(face,rim,bore)
    throat=ring(5.6,23.45)
    band('steel807',bore,throat)
    cap('oil',throat)
    center=np.array([s*seam,y,23.8])*.001
    for i,p in enumerate(root):
        tri(k,center,p,root[i-1])

def build(name,dual,bright):
    k='alloy' if bright or dual else 'agedIron'
    face='chrome' if bright else 'zinc' if dual else 'steel807'
    contour(k,[loop(0,0,0,235,453,24),loop(0,0,8,249,453,25),loop(0,0,10,246,450,23)])
    casting(k,0,1,163,176,8,83,36,7)
    for e in (-1,1):
        contour(k,[loop(0,e*219,-3,228,34,9),loop(0,e*219,19,267,34,10),
                   loop(0,e*219,23,259,26,6)])
        for s in (-1,1):
            T(k,5,[(s*21,191*e,12),(s*82,201*e,12),(s*115,216*e,19)],10,1)
    for s in (-1,1):
        rail(k,s,0,470,[(1,98,119,9),(19,106,137,9),(21,108,135,7)])
        for y in (-205.5,-68.5,68.5,205.5):
            boss(k,face,s,y)
        for i,y in enumerate((-164,-104,104,164)):
            runner(k,s,y,dual and (i+(s>0))%2)
            rail(k,s,y,46,[(10,97,128,9),(26,104,144,10),(30,108,140,6)])
        T(k,10,[(s*109,0,13),(s*84,0,35),(s*50,0,55)],12,1)
        for y in (-89,89):
            L(k,s*83,y,[(0,63),(12,68),(14,84),(16,94),(0,95)])
            T(k,5,[(s*48,y*.64,58),(s*83,y,73),(s*83,y,91)],10)
    upper(k,face,dual)
    positions=np.asarray(verts)*1000
    limit=np.minimum(23.8,abs(positions[:,0])-119)
    assert (positions[:,2]>=limit-.001).all(),name
    # Check all triangle edges at the break between the diagonal and cap.
    triangles=positions.reshape(-1,3,3)
    for sign in (-1,1):
        X=triangles[:,:,0]*sign
        Z=triangles[:,:,2]
        a,b=X,np.roll(X,1,axis=1)
        crosses=(a<142.8)&(b>142.8)|(a>142.8)&(b<142.8)
        t=(142.8-a[crosses])/(b-a)[crosses]
        cut=Z[crosses]*(1-t)+np.roll(Z,1,axis=1)[crosses]*t
        assert (cut>=23.799).all(),name
    save(name)

for family in ('iron','dual'):
    for bright in (False,True):
        build(family+('Bright' if bright else ''),family=='dual',bright)
    # Foundry ribs close to the runner roots. Keep all eight stud seats clear.
    k='iron111' if family=='iron' else 'aluminium111'
    for s in (-1,1):
        for y in (-164,-104,104,164):
            T(k,4.2,[(s*106,y,-87),(s*93,y*.88,-71),
                     (s*73,y*.53,-52),(s*61,y*.45,-34)],10,2)
        for e in (-1,1):
            T(k,4,[(s*44,e*198,-100),(s*63,e*198,-78),(s*88,e*198,-95)],8,1)
    save('web155'+family)

