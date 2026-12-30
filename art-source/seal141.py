"""Blender valve cover witness and torn cork. Run ../render143/runtime/python.exe seal141.py after cool550.py.
Reference https://www.felpro.com/gaskets-101/common-oil-gasket-leaks.html
Coordinates in mm. Both banks rotate the same local outer edge toward the exhaust.
"""
from pathlib import Path
src=Path("workshop140.py").read_text()
exec(src[:src.index("root=Path(")]+src[src.index("def cyl("):src.index("def finish(")])
import re
bounds=Path("mod/lua/ge/extensions/shadetree/bounds1000.lua")
dest=Path("../../outputs/Shadetree-v1.4.1").resolve()
dest.mkdir(parents=True,exist_ok=True)
def export(name,x):
    asset(name,(x,0,0))
    xyz=np.concatenate([a[1] for a in soup]).reshape(-1,3)*.001
    lo,hi=xyz.min(axis=0),xyz.max(axis=0)
    fields=[*(lo[:2]+hi[:2])/2,lo[2],*(hi-lo)]
    line='  ["'+name+'"]={'+','.join(f'{k}={round(float(v),4):g}' for k,v in zip('xyzwlh',fields))+'},'
    doc=bounds.read_bytes()
    data,n=re.subn(rb'  \["'+name.encode()+rb'"\]=\{[^}]*\},',line.encode(),doc)
    assert n==1
    bounds.write_bytes(data)
    emit(name)
def ribbon(k,rows):
    # Shallow lenticular cross-sections wrap the vertical face of the casting.
    bm=bmesh.new()
    prev=None
    for x,y,z,w,t in rows:
        loop=[bm.verts.new((x+t*cos(i*pi/4),y+w*sin(i*pi/4),z)) for i in range(8)]
        if prev is None:bm.faces.new(loop)
        else:
            for i in range(8):bm.faces.new((prev[i-1],prev[i],loop[i],loop[i-1]))
        prev=loop
    bm.faces.new(prev)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    take(bm,k,Z,65)
def bead(k,at,scale):
    bm=bmesh.new()
    bmesh.ops.create_icosphere(bm,subdivisions=2,radius=1)
    bm.transform(Matrix.Diagonal((*scale,1)))
    take(bm,k,at,76)
# Outer rolled lip at X=71.5. The head face is X=73 at its widest.
# Used oil fans along the lip then narrows as it crosses the casting.
ribbon('oil',[(71,47,4,8,1.4),(71,46,1,25,1.9),(71,49,-3,39,2.7),
 (71,44,-7,47,3.5),(71.5,41,-11,41,3.1),(71,43,-15,24,3.2),
 (70,42,-24,16,4.4),(69,46,-38,11,5.2),(69,44,-48,5,5),(69,42,-57,1,4)])
ribbon('512_oil',[(72,43,1,4,1.3),(72,45,-4,17,2.5),(73,43,-10,17,2.7),
 (73,43,-17,10,2.9),(72,42,-25,6,3.6),(72,45,-38,5,3),(72,46,-48,3,2.8),
 (72,44,-56,2.4,2.5),(72,44,-68,1.1,1.9)])
ribbon('oil057Brown',[(74,38,-5,7,1),(74.5,41,-11,4,1.8),(74,42,-22,2.5,2.4),
 (74,41,-29,1.4,2),(74,44,-38,1.1,1.8),(74,45,-44,.65,1.2)])
for y,z,w,h in [(14,-12,4,5),(65,-14,8,4.4),(77,-11,4,4),(43,-68,3.6,5.6),(35,-32,2.2,3.5)]:
    bead('512_oil',(72,y,z),(3,w,h))
# Wet sheen follows the turnover of the lip. A bead caught at the rolled
# rim remains visible from above the plug leads, e.g. with headers in place.
ribbon('oil057Brown',[(71,49,6,6,1.4),(72,48,4,21,1.4),(72,48,1,31,2.2),
 (72,46,-3,27,2.8),(73,44,-6,12,2.5),(74,42,-10,4,1.8)])
for y,z,w,h in [(13,2,7,2.2),(29,4,10,2.4),(45,4.7,8,2.8),(69,2,12,3.2),(81,0,6,1.6)]:
    bead('512_oil',(72,y,z),(2.4,w,h))
# Oil wicks along the presswork, visible from above even with spark leads attached.
# Top edge of the roll is at z=8, shell begins at x=67 above it.
ribbon("oil",[(66,33,21,4,1),(66,35,18,11,1.5),(66,42,15,21,1.9),
 (66,40,13,39,2.1),(66,45,10,54,2.5),(67,41,9,61,4.3),(69,39,7,67,4.1),
 (70,43,5,61,4.5),(71,47,2,44,4.8),(72,49,-3,34,3.6),(73,46,-7,21,2.5)])
ribbon("oil057Brown",[(67,38,15,6,1.2),(67,49,12,13,1.7),
 (68,44,10,33,2.1),(69,42,8,43,4.8),(71,43,6,51,4.2),
 (71,40,3,37,5.7),(72,44,0,22,5.4),(73,40,-6,10,4.2),(74,43,-14,3,2.8)])
for y,z,w,h in [(5,7.8,8,2.2),(21,8,13,2.9),(43,7.6,18,3.6),(74,7.2,12,2.2),(95,6,6,1.6)]:
    bead("512_oil",(70.4,y,z),(3.2,w,h))
for y,z,w,h in [(23,8.8,6,.8),(43,9.2,11,1.2),(75,8.6,6,.6),(59,5.6,9,.9),(33,4,6,.8)]:
    bead("oil057Amber",(73.5 if z>8 else 76,y,z),(1.2,w,h))
for _,xyz,_ in soup: xyz[:,:,1]-=44
export('cool550CamBox',0)
# Reuse unbroken stretches of the original stamping. Replace the failed segment
# with two ragged cork faces and a dark saturated border on both sides.
for k,xyz,nn in old("cool550CoverSeal"):
    centers=xyz.mean(axis=1)
    keep=~((centers[:,0]>50)&(abs(centers[:,1])<137))
    add(k,xyz[keep],nn[keep])
for rim,pts in [(23,[(52,35),(56,31),(59,37),(63,33),(72,40),(70,31)]),
                (69,[(69,55),(64,61),(59,57),(56,63),(51,52),(52,61)])]:
    lo,hi=(-137,rim-44) if rim==23 else (rim-44,137)
    block("walnut",60,(hi+lo)*.5,2,16,hi-lo,4,.22)
    corners=([(68,23),(52,23)] if rim==23 else [(52,69),(68,69)])+pts
    bm=extrude([(x,y-44) for x,y in corners],0,4)
    bevel(bm,.3,1)
    take(bm,'oil057Brown',Z)
    for edge in [0,4]:
        stain=([(56,23),(57,16),(59,22),(61,12),(63,21),(68,17),(68,23)] if rim==23 else
               [(67,69),(64,76),(61,74),(58,81),(55,74),(54,69)])
        take(extrude([(x,y-44) for x,y in stain],edge-.14,edge+.14),'oil057Brown',Z)
# Compression split with dark oil soaked edges and exposed cork fibres.
for pts in [[(64,30),(69,29),(79,37),(73,38),(76,44),(71,41)],
            [(61,63),(51,50),(52,56),(45,52),(50,61),(47,60),(56,67)]]:
    take(extrude([(x,y-44) for x,y in pts],.4,3.7),'grain',Z)
export('cool550CoverTorn',.23)
bpy.ops.wm.save_as_mainfile(filepath=str(dest/'Cover141.blend'))
