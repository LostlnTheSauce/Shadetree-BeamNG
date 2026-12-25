"""Assemble worn ring and skirt variants in Blender, preserving each original split normal.
Dimensions in mm. Skirt marks and worn flanks reference Motorservice's Piston damage guide
https://www.ms-motorservice.com/trbfep/en/technipedia/piston-damage-1518
Run from Shadetree400 with bpy and numpy in the build Python environment.
"""
from pathlib import Path
import bpy
exec(Path('wear510.py').read_text(encoding='utf8').split("def valve(j=None):")[0])
bpy.ops.wm.read_factory_settings(use_empty=True)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    groups=[(m,[ids[i:i+3] for i in range(0,len(ids),3)]) for m,ids in faces.items()]
    mesh.from_pydata(verts,[],[f for _,ls in groups for f in ls])
    mesh.polygons.foreach_set("material_index",np.array([i for i,(_,ls) in enumerate(groups) for f in ls],dtype='i'))
    for m,_ in groups:
        mat=bpy.data.materials.get(m) or bpy.data.materials.new(m)
        s=materials[m]['Stages'][0]
        mat.diffuse_color=s.get('baseColorFactor',[.25,.25,.25,1])
        mat.roughness=float(s.get('roughnessFactor',.55))
        mat.metallic=float(s.get('metallicFactor',0))
        mesh.materials.append(mat)
    obj=bpy.data.objects.new(name,mesh)
    obj.location.x=len(bpy.data.objects)*.13
    bpy.context.collection.objects.link(obj)
    print(name,len(mesh.polygons))
    save(name)
def polar(a,r,z):
    return r*cos(a),r*sin(a),z
def worn(z,h,outer,angle):
    # Recessed flank, polished upper edge and separated ends. No underlying solid ring.
    inner=outer-4.55
    section=[(inner,0),(outer-.33,0),(outer,.26),(outer,h*.69),(outer-.18,h),(inner,h)]
    section.append(section[0])
    def pt(a,i):return polar(a,section[i][0],z+section[i][1])
    angles=np.linspace(angle+.018,angle+2*pi-.018,112)
    for j,(a,b) in enumerate(zip(angles,angles[1:])):
        for i,m in enumerate(['oil','512_heat','phosphate','scuff','512_soot','agedIron']):
            if i==2 and (j<7 or j>103 or 48<j<53):m='512_oil'
            if i==4 and 12<j<31:m='steel807'
            quad(m,pt(a,i),pt(b,i),pt(b,i+1),pt(a,i+1))
    for a,flip in [(angles[0],False),(angles[-1],True)]:
        for i in range(1,len(section)-2):
            t=np.array([pt(a,0),pt(a,i),pt(a,i+1)])*.001
            tri('scuff',*(t[::-1] if flip else t))
def tracks():
    for lo,hi in [(24.25,27.4),(29.24,32.4),(34.4,38.4)]:
        for a in (-1.64,1.8,.23,-.94):
            for j in range(20):
                t=a+rng.uniform(-.15,.15)
                r=50.09+j*.012
                ribbon('512_soot' if j%3 else '512_heat',lambda z,w:polar(t+w/50,r,z),
                       (lo+.4*rng.random(),hi-.3*rng.random()),rng.uniform(1.7,3.25),5)
for suffix,scored,cracked,rings in [('Scuffed',1,0,0),('Rings',0,0,1),('ScuffedRings',1,0,1),('CrackedRings',1,1,1)]:
    def keep(m,p):
        if not cracked and p[:,2].min()>40:return False
        return not (rings and m=='steel807' and p[:,2].min()>27.5)
    stock('pistonWorn510' if scored else 'piston',keep)
    if rings:
        worn(27.58,1.25,50.6,-.95)
        worn(32.58,1.25,50.6,-1.64)
        tracks()
    finish('piston'+suffix+'513')
for i,a in enumerate([-1.64,-.95,1.8]):worn(12*i,2.65,51,a)
finish('ringPackWorn513')
dest=Path('../../outputs/Shadetree-5103').resolve()
dest.mkdir(exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(dest/'Teardown.blend'))

