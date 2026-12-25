"""Blender 4.5 BMesh finish pass. The head generator supplies millimetre frames.
Shape the short-side turn, gasket edge and cored end holes as editable loops.
The resulting triangulation is used directly on the stand and baked into both banks.
"""
import bmesh
import math
from mathutils import Vector

def mill(emit, metal, frame, sections):
    bm=bmesh.new()
    mats=[]
    def face(k,vertices):
        vs=list(dict.fromkeys(vertices))
        if len(vs)<3:return
        if k not in mats:mats.append(k)
        bm.faces.new(vs).material_index=mats.index(k)
    def loop(x,y,z,w,h,r):
        assert h>=2*r and w>=2*r
        vs=[]
        for i,(sy,sz) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
            for j in range(6):
                a=(i+j/5)*math.pi/2
                co=Vector((x,y+sy*(w/2-r)+r*math.cos(a),z+sz*(h/2-r)+r*math.sin(a)))
                if not vs or (vs[-1].co-co).length>1.e-5: vs.append(bm.verts.new(co))
                else: vs.append(vs[-1])
        if (vs[0].co-vs[-1].co).length<1.e-5:bm.verts.remove(vs[-1]);vs[-1]=vs[0]
        return vs
    outer=[bm.verts.new(v) for v in frame]
    previous=[v for v in outer for k in range(6)]
    for material,profile in sections:
        nxt=loop(*profile)
        for i in range(len(nxt)):
            face(material,(previous[i-1],nxt[i-1],nxt[i],previous[i]))
        previous=nxt
    face("epdm",reversed(previous))
    bmesh.ops.triangulate(bm,faces=list(bm.faces),quad_method='BEAUTY',ngon_method='BEAUTY')
    bm.normal_update()
    assert all(f.normal.x<-.99 for f in bm.faces if all(abs(v.co.x-frame[0][0])<.0001 for v in f.verts)),'reversed intake flange'
    for f in bm.faces:
        emit(mats[f.material_index],*[[t*.001 for t in v.co] for v in f.verts])
    bm.free()

def port(emit,metal,y,w,h,z,r,frame):
    # Arced floor over the deck. Keep the existing runner width at the
    # port mouth. Material changes distinguish the milled and cast surfaces.
    def ring(x,d,rise=0):
        return ((x+77)*.285+frame[0][0],y,z+rise/2,w+2*d,h+2*d-rise,r+d)
    rise=min(h-2*r-2,19 if h>=40 else 10)
    mill(emit,metal,frame,[
        (metal,ring(-77,1.6)),('satin111',ring(-76.88,1.18)),
        ('zinc',ring(-76.32,.58)),('steel807',ring(-75.6,.22)),
        ('agedIron',ring(-73,0,2)),('epdm',ring(-69,-.25,rise*.38)),
        ('epdm',ring(-63,-.5,rise*.86)),('epdm',ring(-57,-.7,rise)),
        ('epdm',ring(-50,-1,rise))])

def end_socket(emit,metal,y,frame):
    rings=[]
    for x,r,m in [(-77,6,metal),(-76.65,5.4,'zinc'),(-75.4,4.4,'steel807'),
                  (-74.5,4.4,'oil'),(-74.25,4,'phosphate'),(-73.8,4.4,'oil'),
                  (-72.5,4.4,'oil'),(-72.25,4,'phosphate'),(-71.8,4.4,'oil'),(-58,4.4,'oil')]:
        rings.append((m,((x+77)*.42+frame[0][0],y,(frame[0][2]+frame[2][2])/2,2*r,2*r,r)))
    mill(emit,metal,frame,rings)


