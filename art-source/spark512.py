"""Blender 5.3. Original 353 spark plugs, dimensions in mm from the washer.
Compare DENSO normal, carbon, oil and extreme electrode wear photos:
https://am.denso.com/plug-global/basic/diagnosis/
Run from Shadetree400 with Blender's bpy module. Exports evaluated Blender
loop normals and game meshes without modifying the original installed plug.
"""
from pathlib import Path
from math import sin,cos,pi,tau,sqrt
import bpy, bmesh, json, sys, random
import numpy as np
from mathutils import Vector
root=Path(__file__).resolve().parent
out=root/'mod/art/shapes/shadetree_grant'
work=root.parents[1]/'outputs/Shadetree-5102'
work.mkdir(parents=True,exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.unit_settings.length_unit='MILLIMETERS'
# Use the same Collada serializer as the other parts.
writer=(root/'models.py').read_text()
exec(writer[writer.index('def save(label):'):writer.index('def ring(')])
materials=json.loads((out/'main.materials.json').read_text())
colors={
 'nickel':(.48,.48,.44,.74,.32),'plating':(.6,.63,.65,.82,.24),
 'groove':(.16,.15,.14,.64,.46),'ceramic':(.87,.855,.805,.01,.19),
 'band':(.031,.081,.16,.14,.3),'nose':(.68,.52,.33,.02,.59),
 'heat':(.27,.195,.135,.49,.51),'core':(.395,.36,.31,.69,.37),
 'dark':(.039,.033,.028,.12,.74),'ash':(.017,.014,.012,.02,.93),
 'soot':(.009,.008,.007,0,.98),'oil':(.019,.009,.004,.05,.155),
 'wet':(.047,.019,.006,.10,.19),'varnish':(.152,.061,.015,.17,.28),
 'oxidized':(.22,.142,.086,.38,.59)
}
def key(k):return 'stg_512_'+k
for name,(r,g,b,metal,rough) in colors.items():
    k=key(name)
    mat=bpy.data.materials.new(k)
    mat.diffuse_color=(r,g,b,1)
    mat.metallic=metal
    mat.roughness=rough
    mat.use_nodes=True
    bs=mat.node_tree.nodes.get("Principled BSDF")
    bs.inputs['Base Color'].default_value=mat.diffuse_color
    bs.inputs['Metallic'].default_value=metal
    bs.inputs['Roughness'].default_value=rough
    materials[k]=dict(name=k,mapTo=k,version=1.5,Stages=[dict(baseColorFactor=[r,g,b,1],metallicFactor=metal,roughnessFactor=rough),{},{},{}],**{'class':'Material'})
def face(ids,m):
    if len(set(ids))>2:
        F.append(ids)
        M.append(list(colors).index(m))

def surface(rows,m,cap=True,wrap=True):
    n=len(rows[0])
    start=len(V)
    for j,row in enumerate(rows):
        V.extend(row)
        if not j:continue
        for i in range(n if wrap else n-1):
            k=start+(j-1)*n
            a=k+i;b=k+(i+1)%n
            face([a,b,b+n,a+n],m(i,j-1) if callable(m) else m)
    if cap:
        end=len(V)-n
        face(list(reversed(range(start,start+n))),m(0,0) if callable(m) else m)
        face(list(range(end,end+n)),m(0,len(rows)-2) if callable(m) else m)

def turn(profile,m,n=32,rough=0):
    rings=[]
    for j,(r,z) in enumerate(profile):
        row=[]
        for i in range(n):
            t=tau*i/n
            noise=rough*(.6*sin(3*t+j*.4)+.2*cos(9*t)+rng.uniform(-.4,.4))
            row.append(((r+noise)*cos(t),(r+noise)*sin(t),z))
        rings.append(row)
    surface(rings,m)

def bead(x,y,z,sx,sy,sz,m):
    rows=[]
    for a in [-1.48,-.85,-.35,.35,.85,1.48]:
        rows.append([(x+sx*cos(a)*cos(t*tau/10),y+sy*cos(a)*sin(t*tau/10),z+sz*sin(a)) for t in range(10)])
    surface(rows,m)

def body():
    # Folded crush ring and beveled wrench flats. Same hex and terminal
    # heights as the fitted plug, so the boot still seats on the white end.
    turn([(10.9,0),(11.46,.22),(11.5,.7),(11,.92),(11.44,1.11),(11.42,1.76),(10.8,2),(9,2.1)],lambda i,j:'groove' if j==2 else 'plating')
    turn([(9.6,1.88),(11.98,2.85),(11.98,10.12),(10.32,11.08)],'nickel',6)
    turn([(9.6,10.8),(10.2,11.1),(10.35,11.6),(10.35,12.7),(9.1,13.2),(9.1,13.6),(9.65,13.85),(9.65,14.95),(9.1,15.7),(8.4,15.86)],lambda i,j:'groove' if j in [4,5] else 'plating')
    prof=[(8.26,15.5),(8.52,16),(8.52,19.8),(8.47,20),(8.47,20.6),(8.46,20.95),(8.46,21.34),(8.16,21.65)]
    for j in range(5):
        prof.extend((r,22+5.94*j+z) for r,z in [(7.12,0),(7.73,.57),(7.97,1.6),(7.77,2.7),(6.93,3.46),(6.72,4.6)])
    turn(prof+[(6.16,52),(6.16,55.35),(5.77,55.93),(4.2,56)],lambda i,j:'band' if j in (3,5) else 'ceramic')
    turn([(3.83,55.83),(3.83,58),(4.92,58.76),(5,59.5),(5,61.85),(4.15,62.3),(4.12,64.3),(3.46,65)],'plating',24)

def thread():
    # A single continuous thread, 1.25 mm pitch, with a rolled crest.
    pitch=1.25
    rows=[]
    for i in range(13*32+1):
        t=tau*i/32
        z=-17.45+pitch*i/32
        r=6.24+.76*min(1,i/9,(13*32-i)/9)
        rows.append([(rad*cos(t),rad*sin(t),z+dz) for rad,dz in [(6.13,-.54),(r,-.115),(r,.115),(6.13,.54)]])
    surface(rows,lambda i,j:'heat' if j<39 else 'nickel' if i==1 else 'groove')

def firing(mode):
    carbon=mode=='Carbon';oil=mode=='Oil';worn=mode=='Worn'
    shell='soot' if carbon else 'oil' if oil else 'heat' if worn else 'nickel'
    electrode='ash' if carbon else 'oil' if oil else 'oxidized' if worn else 'core'
    # Recessed annular mouth and interior. A real void around the insulator.
    turn([(4.94,-12),(4.94,-17.45),(5.13,-18),(6.11,-18),(6.31,-17.68),(6.31,-16.5),(6.31,-.6),(7.55,-.18),(7.9,.15)],
         lambda i,j:('dark' if j==0 else shell if j<5 else 'groove' if j<7 else 'nickel'))
    nose='soot' if carbon else 'oil' if oil else 'nose'
    turn([(1.54,-19.64),(2.12,-19.59),(2.48,-19.22),(2.68,-18.46),(2.9,-17.65),(3.28,-16),(3.61,-14),(3.9,-11.95)],
         lambda i,j:'ash' if carbon and j<2 else nose,32,.103 if carbon else .053 if oil else 0)
    # Inner surface of the strap at -21.95. Match the actual loupe reading.
    gap=.048 if worn else .035
    end=-21.95+25.4*gap
    center=[(.33,end),(.7,end+.08),(.96,end+.32),(1.12,end+.68),(1.22,-19.38)] if worn else [(1.04,end),(1.18,end+.085),(1.22,-19.38)]
    turn(center,electrode,24)
    # Swept rounded rectangular ground strap. Erosion leaves a thinned,
    # concave pad opposite the rounded firing pin.
    rows=[]
    path=[(5.56,-17.65,0),(5.56,-19.4,0)]
    path+=[(3.35+2.21*cos(i*pi/16),-20.515-2.21*sin(i*pi/16),i*pi/16) for i in range(9)]
    path+=[(x,-22.725,pi/2) for x in (2.55,1.64,.91,0,-.9,-1.37)]
    for ix,(x,z,a) in enumerate(path):
        cut=(max(0,1-abs(x)/3) if worn else 0)
        h=.775-.12*cut
        b=1.34-.24*cut
        if ix==len(path)-1: b-=.19;h-=.095
        row=[]
        for u,v in [(h-.14,b),(h,b-.14),(h,-b+.14),(h-.14,-b),(-h+.14,-b),(-h,-b+.14),(-h,b-.14),(-h+.14,b)]:
            u-=.12*cut
            row.append((x+u*cos(a),v,z-u*sin(a)))
        rows.append(row)
    surface(rows,lambda i,j:'soot' if carbon and j<10 else 'wet' if oil and j<7 else 'core' if worn and j>=12 else electrode)
    if oil:
        # Wet collar and asymmetrical beads catch raking light as the plug turns.
        turn([(2.45,-19.2),(2.77,-18.97),(2.9,-18.69),(2.74,-18.45)],'wet',32,.08)
        for i in range(8):
            a=i*2.4
            r=5.58
            bead(r*cos(a),r*sin(a),-17.95,.42,.51,.22+.43*rng.random(),'wet' if i%3 else 'oil')
        for x,y,z in [(5.82,-1.26,-19.28),(5.17,1.29,-20.71),(3.63,-1.31,-22.42),(-1.2,-2.1,-19.01)]:
            bead(x,y,z,.43,.35,.68,'wet')
    if carbon:
        for i in range(11):
            a=i*2.4
            bead(5.67*cos(a),5.67*sin(a),-17.98,.47,.49,rng.uniform(.13,.34),'soot')
        for i in range(7):
            a=i*2.39
            bead(2.64*cos(a),2.64*sin(a),-18.64,.29,.33,.42,'ash' if i%3==0 else 'soot')

def export(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([tuple(c*.001 for c in v) for v in V],[],F)
    for k in colors:mesh.materials.append(bpy.data.materials[key(k)])
    for f,idx in zip(mesh.polygons,M):
        f.material_index=idx; f.use_smooth=True
    bm=bmesh.new();bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges)
    for e in bm.edges:e.smooth=e.calc_face_angle()<.7
    bm.to_mesh(mesh);bm.free()
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    mesh.calc_loop_triangles()
    loops=mesh.loops; cn=mesh.corner_normals
    pair={}
    for t in mesh.loop_triangles:
        m=mesh.materials[t.material_index].name
        for i in t.loops:
            v=loops[i].vertex_index
            no=tuple(cn[i].vector)
            k=(v,no)
            if k not in pair:
                pair[k]=len(verts)
                verts.append(tuple(mesh.vertices[v].co))
                normals.append(no)
            faces.setdefault(m,[]).append(pair[k])
    print('Evaluated triangles',len(mesh.loop_triangles))
    save(name)
    return obj

for i,state in enumerate(['Clear','Carbon','Oil','Worn']):
    V,F,M,verts,normals,faces=[],[],[],[],[],{}
    rng=random.Random(512)
    body();thread();firing(state)
    obj=export('plug'+state+'512')
    obj.location.x=(i-1.5)*.025
(out/'main.materials.json').write_text(json.dumps(materials,indent=2)+'\n')

# A separate orthographic inspection sheet in the editable scene.
def face_at(obj,point):
    obj.rotation_euler=(Vector(point)-obj.location).to_track_quat('-Z','Y').to_euler()
scene.world=bpy.data.worlds.new('Softbox')
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.18,.215,.26,1)
scene.world.node_tree.nodes['Background'].inputs[1].default_value=.52
scene.render.engine='CYCLES'
scene.cycles.samples=12
scene.cycles.use_denoising=True
scene.render.resolution_x=1760
scene.render.resolution_y=650
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
for name,pos,power,color,size in [
    ('Main',(-.042,-.058,-.092),.205,(1,.935,.83),.059),
    ('Rim',(.05,.04,-.068),.35,(.8,.89,1),.048),
    ('Strip',(.065,-.09,.005),.16,(.96,.975,1),.055)]:
    light=bpy.data.lights.new(name,'AREA')
    light.energy=power;light.color=color;light.shape='RECTANGLE'
    light.size=size;light.size_y=size*.38
    obj=bpy.data.objects.new(name,light)
    scene.collection.objects.link(obj)
    obj.location=pos
    face_at(obj,(0,0,-.013))
cam=bpy.data.cameras.new('Tips')
cam.type='ORTHO';cam.ortho_scale=.101;cam.clip_start=.001
scene.camera=bpy.data.objects.new('Comparison',cam)
scene.collection.objects.link(scene.camera)
scene.camera.location=(0,-.155,-.045)
face_at(scene.camera,(0,0,-.010))
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.filepath=str(work/'Spark-plug-tips.png')
for a in bpy.context.screen.areas:
    if a.type=='VIEW_3D':
        a.spaces.active.clip_start=.0001
        a.spaces.active.region_3d.view_distance=.16
bpy.ops.wm.save_as_mainfile(filepath=str(work/'Shadetree-Plugs.blend'))
if '--skip-render' not in sys.argv:bpy.ops.render.render(write_still=True)

