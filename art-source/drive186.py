"""Shared head of the 1.8.6 drivetrain models. Millimetres. Numbers: docs/DriveModels186.md."""
import ctypes
ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(),0x4000)
exec(open('kit160.py').read())
NX,NY,NZ=-X,-Y,-Z
want=[a for a in sys.argv[1:] if not a.startswith('-')]
def part(f):
    if not want or f.__name__ in want:f()
    return f
def machined(mat,add,cut=None,paint=None):
    """Union of overlapping closed solids minus cut, edges kept crisp. paint(centre,normal)."""
    o=_object(_collect(add))
    c=_object(_collect(cut)) if cut else None
    if c:
        _apply(o,'BOOLEAN',operation='DIFFERENCE',object=c,solver='EXACT',use_self=True);bpy.data.objects.remove(c,do_unlink=True)
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=list(b.verts),dist=.01);bmesh.ops.dissolve_degenerate(b,edges=list(b.edges),dist=.01)
    v={p:bm.verts.new(p.co) for p in b.verts}
    for f in b.faces:
        k=(paint(f.calc_center_median(),f.normal) if paint else None) or mat
        if k not in materials:materials.append(k)
        try:g=bm.faces.new([v[p] for p in f.verts])
        except ValueError:continue
        g.material_index=materials.index(k)
    b.free();bpy.data.objects.remove(o,do_unlink=True)
def box(mat,x0,x1,y0,y1,z0,z1,bevel=0):
    prism(mat,[(x0,y0),(x1,y0),(x1,y1),(x0,y1)],z0,z1,'z',bevel)
def rbox(mat,x0,x1,y0,y1,z0,z1,r,bevel=0,axis='z'):
    """Box with rounded corners in the plane across axis."""
    pts=[]
    for i,(cx,cy) in enumerate(((x1-r,y1-r),(x0+r,y1-r),(x0+r,y0+r),(x1-r,y0+r))):
        pts+=[(cx+r*cos((i+j/4)*pi/2),cy+r*sin((i+j/4)*pi/2)) for j in range(5)]
    prism(mat,pts,z0,z1,axis,bevel)
def polar(r,a,z=0):return V((r*cos(a),r*sin(a),z))
def clock(r,i,n,z=0):
    """i-th of n round z, from straight up, clockwise seen from +z... x right, y up."""
    a=tau*i/n;return V((r*sin(a),r*cos(a),z))
def onlyloc(draw,M):
    """Draw in a local frame, then move it by Matrix M."""
    k=set(bm.verts);draw();bm.verts.ensure_lookup_table()
    for v in bm.verts:
        if v not in k:v.co=M@v.co
def frame(x,y,z,o=(0,0,0)):
    M=Matrix((V(x),V(y),V(z))).transposed().to_4x4();M.translation=V(o);return M
def threads(mat,p,axis,r,l,pitch=1.6):
    n=int(l/pitch);turn(mat,p,[(0,r-.8)]+[(i*pitch/2,r-(.7 if i%2 else 0)) for i in range(1,2*n)]+[(l,r-.9)],axis,14)
def bearing(p,axis,ri,ro,w,n=16):
    """Taper roller bearing: cone, rollers, cup. Small end along +axis."""
    turn('steel807',p,[(0,ri),(0,ri+(ro-ri)*.42),(w*.1,ri+(ro-ri)*.42),(w*.14,ri+(ro-ri)*.3),(w*.9,ri+(ro-ri)*.18),(w,ri+(ro-ri)*.18),(w,ri)],axis,36,True)
    turn('steel807',p,[(w*.12,ro-(ro-ri)*.17),(w*.12,ro),(w*.96,ro),(w*.96,ro-(ro-ri)*.34)],axis,40,True)
    u,v=basis(V(axis))
    for a in around(n):
        d=u*cos(a)+v*sin(a);m=ri+(ro-ri)*.56;pin('satin111',V(p)+V(axis)*w*.13+d*(m),V(p)+V(axis)*w*.9+d*(m-(ro-ri)*.13),(ro-ri)*.19,8)
def lettering(t,z,h,mat,s,y):
    c=bpy.data.curves.new('t','FONT');c.body=t;c.size=h*1.42;c.align_x='CENTER';c.align_y='CENTER';c.resolution_u=1
    o=bpy.data.objects.new('t',c);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.update()
    me=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();k=min(1,76/max(1e-6,2*max(abs(p.co.x) for p in me.vertices)))
    v=[bm.verts.new((-s*p.co.x*k,s*y,z+p.co.y)) for p in me.vertices]
    if mat not in materials:materials.append(mat)
    for p in me.polygons:
        try:f=bm.faces.new([v[i] for i in p.vertices]);f.material_index=materials.index(mat)
        except ValueError:pass
    bpy.data.objects.remove(o,do_unlink=True)
