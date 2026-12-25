"""Mechanic figure for friends in the garage. Run with ../render143/runtime/python.exe person100.py
Coveralls, cap, boots and gloves. Faces +Y, feet at 0, 1.80 m to the cap. Arms and legs hang from
their own joints so the game can swing them. One coverall colour per player."""
from pathlib import Path
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
import json as J
mats={}
for k,c,r in (('skin100',(.42,.235,.15),.62),('hair100',(.035,.022,.014),.7),('cover100a',(.20,.030,.022),.86),('cover100b',(.030,.065,.17),.86),('cover100c',(.055,.105,.050),.86),('boot100',(.045,.026,.015),.6),('glove100',(.30,.215,.12),.85),('sole100',(.012,.012,.012),.9)):
    mats['stg_'+k]=dict(name='stg_'+k,mapTo='stg_'+k,**{'class':'Material'},version=1.5,Stages=[dict(baseColorFactor=[*c,1],metallicFactor=0,roughnessFactor=r),{},{},{}])
(out/'crew100.main.materials.json').write_text(J.dumps(mats,indent=1),newline='\n')
materials.update(mats)
def ball(p,r):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=16,radius=1,location=p)
    bpy.context.object.scale=r if isinstance(r,tuple) else (r,r,r)
    return bpy.context.object
def limb(a,b,ra,rb,flat=1):
    a,b=V(a),V(b);o=[]
    n=max(2,int((b-a).length/min(ra,rb)*2.2))
    for i in range(n+1):
        t=i/n;r=ra+(rb-ra)*t;o.append(ball(a.lerp(b,t),(r,r*flat,r)))
    return o
def solid(mat,parts,voxel=.0075,keep=.35,cut=None,soft=7):
    objs=[x for p in parts for x in (p if isinstance(p,list) else [p])]
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    bpy.ops.object.join();o=bpy.context.object
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    for kind,args in (('REMESH',dict(mode='VOXEL',voxel_size=voxel)),('SMOOTH',dict(factor=.5,iterations=soft)),('DECIMATE',dict(ratio=keep*.24))):
        m=o.modifiers.new(kind,kind)
        for k,v in args.items():setattr(m,k,v)
        bpy.ops.object.modifier_apply(modifier=m.name)
    mesh=o.data;mesh.calc_loop_triangles()
    vn=[v.normal.copy() for v in mesh.vertices]
    stream=faces.setdefault('stg_'+mat,[])
    for t in mesh.loop_triangles:
        c=t.center
        if cut and not cut(c):continue
        for j in t.vertices:
            stream.append(len(verts));verts.append(tuple(mesh.vertices[j].co));normals.append(tuple(vn[j]))
    bpy.data.objects.remove(o,do_unlink=True);bpy.data.meshes.remove(mesh)
stash={};write=save
def save(k):
    stash[k]=(list(verts),{a:list(b) for a,b in faces.items()});write(k)
for tag in 'abc':
    m='cover100'+tag
    solid(m,[ball((0,-.005,.97),(.165,.118,.13)),ball((0,0,1.10),(.150,.108,.15)),ball((0,.004,1.24),(.172,.118,.16)),ball((0,-.008,1.36),(.180,.112,.11)),
        limb((-.150,-.01,1.400),(.150,-.01,1.400),.066,.066),ball((0,-.012,1.46),(.085,.075,.045)),limb((0,0,.98),(0,0,1.36),.128,.140,.78)],soft=40)
    # collar, zip, pocket and name patch
    solid(m,[limb((-.070,-.03,1.480),(-.045,.052,1.462),.017,.015),limb((.070,-.03,1.480),(.045,.052,1.462),.017,.015),limb((-.070,-.03,1.480),(.070,-.03,1.480),.018,.018)],.005,.4)
    block('dark',0,.1195,1.20,.006,.006,.40,.001)
    block('ivory',.085,.113,1.315,.062,.006,.026,.002);block('dark',.085,.1165,1.315,.040,.001,.006)
    block(m,-.085,.112,1.295,.075,.010,.080,.004)
    solid('skin100',[limb((0,-.012,1.45),(0,.002,1.56),.052,.050),ball((0,.012,1.655),(.074,.090,.108)),ball((0,.040,1.600),(.052,.056,.048)),ball((0,.103,1.640),(.013,.017,.022)),ball((-.075,.005,1.645),(.012,.020,.029)),ball((.075,.005,1.645),(.012,.020,.029))],.0055,.5)
    solid('hair100',[ball((0,-.012,1.668),(.079,.090,.098))],.006,.4,lambda c:c[1]<.012+(c[2]-1.66)*.5 and c[2]>1.585)
    for s in(-1,1):block('dark',s*.029,.0935,1.664,.014,.006,.008,.002);block('hair100',s*.029,.0955,1.682,.028,.006,.005,.001)
    solid(m,[ball((0,-.002,1.700),(.086,.099,.075))],.0055,.4,lambda c:c[2]>1.693)
    solid(m,[limb((-.050,.095,1.697),(.050,.095,1.697),.018,.018),limb((-.036,.130,1.692),(.036,.130,1.692),.016,.016)],.005,.5,lambda c:c[2]>1.691)
    save('crewBody100'+tag)
    solid(m,[ball((0,0,-.012),.064),limb((0,0,-.02),(0,-.012,-.27),.062,.049),limb((0,-.012,-.27),(0,.020,-.49),.049,.040)])
    solid(m,[limb((0,.017,-.475),(0,.021,-.500),.0435,.0435)],.006,.5)
    solid('glove100',[limb((0,.022,-.505),(0,.030,-.575),.033,.040,.62),limb((0,.032,-.585),(0,.050,-.660),.034,.024,.62),limb((0,.055,-.545),(0,.078,-.600),.014,.012)],.005,.5)
    save('crewArm100'+tag)
    solid(m,[ball((0,0,-.01),(.092,.100,.09)),limb((0,0,-.03),(0,.010,-.42),.088,.064),limb((0,.010,-.42),(0,-.012,-.80),.064,.060)])
    solid('boot100',[limb((0,-.010,-.74),(0,-.006,-.86),.050,.050),limb((0,-.010,-.87),(0,.105,-.888),.050,.043),ball((0,.125,-.885),(.047,.060,.038))],.006,.45,lambda c:c[2]>-.915)
    block('sole100',0,.055,-.922,.092,.255,.026,.010)
    save('crewLeg100'+tag)

if '--look' in sys.argv:
    def put(k,at,rx=0):
        from mathutils import Matrix
        vs,fs=stash[k]
        for mat,ix in fs.items():
            me=bpy.data.meshes.new(k);me.from_pydata([vs[i] for i in ix],[],[(i,i+1,i+2) for i in range(0,len(ix),3)]);me.update()
            o=bpy.data.objects.new(k,me);bpy.context.scene.collection.objects.link(o);o.matrix_world=Matrix.Translation(at)@Matrix.Rotation(rx,4,'X')
            c=materials[mat]['Stages'][0].get('baseColorFactor',[.5,.5,.5,1]);o.color=[x**.4545 for x in c[:3]]+[1]
            o.data.polygons.foreach_set('use_smooth',[False]*len(me.polygons))
    from math import radians
    for i,t in enumerate('abc'):
        x=(i-1)*1.0;q=[0,.42,-.2][i]
        from mathutils import Matrix
        put('crewBody100'+t,(x,0,0))
        for s in (-1,1):
            put('crewArm100'+t,(x+s*.215,-.01,1.395),-q*s);put('crewLeg100'+t,(x+s*.093,0,.935),q*s)
    sc=bpy.context.scene;sc.render.engine='BLENDER_WORKBENCH';sc.display.shading.color_type='OBJECT';sc.display.shading.light='STUDIO';sc.display.shading.show_cavity=True
    cam=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cam);sc.collection.objects.link(co);co.location=(1.3,4.6,1.6);co.rotation_euler=(V((0,0,.95))-V(co.location)).to_track_quat('-Z','Y').to_euler();cam.lens=40;sc.camera=co
    sc.render.resolution_x=1200;sc.render.resolution_y=800;sc.render.filepath=str(Path('../../outputs/Shadetree-v1.0.0/person.png').resolve());bpy.ops.render.render(write_still=True)
