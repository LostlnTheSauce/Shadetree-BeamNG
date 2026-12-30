"""Blender production source for both Group 24 batteries. Dimensions in mm.
From this directory, with ../blender9 on PYTHONPATH and Python 3.13:
    python battery142.py [--render FOLDER]
1: 55 Ah flooded, square black case, gray lid, six vent caps, lifting ledges.
2: 80 Ah sealed AGM, clipped corners, blue lid, folding handle, side fins.
Origin, posts and outer dimensions match battery120.py, so bounds1000 still fits.
Writes only the six battery meshes, after every check has passed.
"""
from pathlib import Path
import argparse

args = argparse.ArgumentParser(description='Build both 353 batteries')
args.add_argument('--render', type=Path, metavar='FOLDER', help='also save comparison views here')
args = args.parse_args()

# Reuse the Blender mesh tools and the exact tapered posts. Nothing here writes.
tools = Path('battery120.py').read_text(encoding='utf8')
exec(tools[:tools.index('new={')] + tools[tools.index("source=Path('models.py')"):tools.index('def clamp(')])
materials.update(json.loads((out/'battery120.main.materials.json').read_text()))
car = Path('mod/vehicles/barstow')
carMaterials = json.loads((car/'sg4.main.materials.json').read_text())
carMaterials.update(json.loads((car/'battery120.materials.json').read_text()))
Z = (0, 0, 0)

# Right, up and outward for each printed face. topBack reads from the radiator.
frames = dict(front=((1,0,0),(0,0,1),(0,-1,0)), back=((-1,0,0),(0,0,1),(0,1,0)),
              right=((0,1,0),(0,0,1),(1,0,0)), left=((0,-1,0),(0,0,1),(-1,0,0)),
              top=((1,0,0),(0,1,0),(0,0,1)), topBack=((-1,0,0),(0,-1,0),(0,0,1)))

def outline(hx, hy, r, n, cut=0, floor=None):
    """Counterclockwise case outline. floor adds the two hold-down notches."""
    half = [(-hx,-hy+cut,r,n),(-hx+cut,-hy,r,n)] if cut else [(-hx,-hy,r,n)]
    if floor is not None:
        half += [(-16.5,-hy,1.2,2),(-15,-floor,1.2,2),(15,-floor,1.2,2),(16.5,-hy,1.2,2)]
    half += [(hx-cut,-hy,r,n),(hx,-hy+cut,r,n)] if cut else [(hx,-hy,r,n)]
    return half + [(-x,-y,a,b) for x,y,a,b in half]

def ring(poly, inset, z):
    """Offset an outline and round its corners. The point count never changes."""
    pts = []
    for i,(x,y,r,n) in enumerate(poly):
        b = np.array((x,y),float)
        a = np.array(poly[i-1][:2],float)
        c = np.array(poly[(i+1)%len(poly)][:2],float)
        d = (b-a)/np.linalg.norm(b-a)
        e = (c-b)/np.linalg.norm(c-b)
        n1,n2 = np.array((d[1],-d[0])),np.array((e[1],-e[0]))
        q = b-(n1+n2)/(1+n1@n2)*inset
        turn = d[0]*e[1]-d[1]*e[0]
        if abs(turn) < 1e-6:
            pts += [(*(q+d*.15*(j-n/2)),z) for j in range(n+1)]
            continue
        side = 1 if turn > 0 else -1
        r = max(.3,r-side*inset)
        angle = np.arccos(np.clip(d@e,-1,1))
        start = n1*r*side
        center = q-d*r*np.tan(angle/2)-start
        for j in range(n+1):
            t = side*angle*j/n
            pts.append((center[0]+start[0]*cos(t)-start[1]*sin(t),
                        center[1]+start[0]*sin(t)+start[1]*cos(t),z))
    return pts

def loft(rings, bottom=False, top=True):
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in r] for r in rings]
    for a,b in zip(rows,rows[1:]):
        for i in range(len(a)):
            j = (i+1)%len(a)
            bm.faces.new((a[i],a[j],b[j],b[i]))
    if bottom: bm.faces.new(rows[0][::-1])
    if top: bm.faces.new(rows[-1])
    return bm

def lathe(k, profile, x, y, n=28, flute=0):
    take(loft([[(x+(r-flute*(i%2))*cos(2*pi*i/n),y+(r-flute*(i%2))*sin(2*pi*i/n),z)
                for i in range(n)] for r,z in profile]),k,Z)

def put(bm, k, face, u, v, w):
    a,b,c = [V(x) for x in frames[face]]
    bm.transform(Matrix.Translation(a*u+b*v+c*w)@Matrix((a,b,c)).transposed().to_4x4())
    take(bm,k,Z)

def pad(k, face, u, v, w, h, low, high, r=1.2, edge=.3, n=2, poly=None):
    """Raised plate with a softened edge. Its hidden back is left open."""
    poly = poly or outline(w/2,h/2,r,n)
    put(loft([ring(poly,0,low),ring(poly,0,high-edge),ring(poly,edge,high)]),k,face,u,v,0)

def rib(k, face, pts, u, width, soft):
    """Side profile as (outward, up), extruded along the face."""
    bm = extrude(pts,-width/2,width/2)
    bevel(bm,soft)
    a,b,c = [V(x) for x in frames[face]]
    bm.transform(Matrix.Translation(a*u)@Matrix((c,b,-a)).transposed().to_4x4())
    take(bm,k,Z)

def text(body, k, face, u, v, w, h, width, depth=0, res=2, shear=0, weight=0):
    """Lettering centered on u, v. Print is flat, molded names have sides."""
    curve = bpy.data.curves.new('label','FONT')
    curve.body,curve.size,curve.resolution_u = body,1,res
    curve.shear,curve.offset = shear,weight
    ob = bpy.data.objects.new('label',curve)
    bpy.context.scene.collection.objects.link(ob)
    mesh = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.curves.remove(curve)
    bpy.data.meshes.remove(mesh)
    assert len(bm.faces),('No filled letters',body)
    bm.normal_update()
    down = [f for f in bm.faces if f.normal.z < 0]
    if len(down) == len(bm.faces): bmesh.ops.reverse_faces(bm,faces=down)
    elif down: bmesh.ops.delete(bm,geom=down,context='FACES')
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=1e-5)
    p = np.array([x.co for x in bm.verts])
    low,high = p.min(0),p.max(0)
    s = min(h/(high[1]-low[1]),width/(high[0]-low[0]))
    for x in bm.verts:
        x.co = ((x.co.x-(low[0]+high[0])/2)*s,(x.co.y-(low[1]+high[1])/2)*s,depth)
    if depth:
        rim = [(e.link_loops[0].vert,e.link_loops[0].link_loop_next.vert) for e in bm.edges if len(e.link_loops)==1]
        base = {x:bm.verts.new((x.co.x,x.co.y,0)) for pair in rim for x in pair}
        for a,b in rim: bm.faces.new((base[a],base[b],b,a))
    put(bm,k,face,u,v,w)

def barcode(face, u, v, w, h):
    bm = bmesh.new()
    x = 0
    for i,c in enumerate('1121311213211123112131122'):
        if i%2 == 0:
            bm.faces.new([bm.verts.new(p) for p in ((x,-h/2,0),(x+int(c)*.75,-h/2,0),(x+int(c)*.75,h/2,0),(x,h/2,0))])
        x += int(c)*.75
    put(bm,'rubber',face,u-x/2,v,w)

def polarity(s):
    # Read past either end of the cable clamp.
    for y in (-66,45):
        cross = [(-5.5,-1.5),(-1.5,-1.5),(-1.5,-5.5),(1.5,-5.5),(1.5,-1.5),(5.5,-1.5),
                 (5.5,1.5),(1.5,1.5),(1.5,5.5),(-1.5,5.5),(-1.5,1.5),(-5.5,1.5)]
        poly = [(a,b,.3,1) for a,b in cross] if s > 0 else outline(5.5,1.5,.4,1)
        pad('ivory','top',s*77,y,0,0,17.2,18.4,edge=.25,poly=poly)

def bushing(s):
    lathe('lead120',[(15,22.8),(15,23.7),(14.3,24.3)],s*77,0)

def standard():
    """55 Ah. Everything is square, bolted together looking and serviceable."""
    case = outline(106,72.4,9,5)
    take(loft([ring(case,i,z) for i,z in [(3,-152.5),(.9,-151.8),(0,-150),(0,-144.5),
          (2.2,-141.5),(2.2,-19),(0,-15.5),(0,-1)]],bottom=True,top=False),'rubber',Z)
    lid = outline(110,77.5,10,5,floor=72.5)
    take(loft([ring(lid,i,z) for i,z in [(5,-4),(.6,-4),(0,-3.2),(0,4),(1,5),(1,6.5),
          (0,7.5),(0,14.2),(.5,16),(1.6,17.1),(3.3,17.5)]]),'scuff',Z)
    deck = outline(54,68.8,6,4)
    take(loft([ring(deck,i,z) for i,z in [(0,17.2),(0,19.9),(.35,20.7),(1.1,21)]]),'scuff',Z)
    for x in (-35,35):
        for y in (-42,0,42):
            lathe('oxblood',[(12,20.8),(12,22.3),(11.2,23)],x,y,24,.7)
            pad('oxblood','top',x,y,15,3.2,22.8,24.6,1.2,.5)
    for s in (-1,1):
        lathe('red' if s > 0 else 'rubber',[(22,17.2),(22,21.6),(21.2,22.6),(20,23)],s*77,0,32)
        bushing(s)
        polarity(s)
    for face in ('front','back'):
        for s in (-1,1):
            # Lifting ledge on both sides of the hold-down upright.
            rib('rubber',face,[(69,-40.6),(84,-42.5),(88,-46),(88,-51),(84,-53.5),(69,-55)],s*41,38,.8)
            for u in (29,53): rib('rubber',face,[(69,-53),(82,-53),(69,-67)],s*u,3,.4)
            for u in (90,96): pad('rubber',face,s*u,-81,2.6,114,70,72.2,1,.5)
        pad('ivory',face,-49,-91.5,66,45,70,71.6)
        pad('red',face,-49,-81.5,64,23,71.3,72,1)
        text('SPARK','ivory',face,-49,-81.5,72,13,56,.4,3,weight=.008)
        text('STANDARD','rubber',face,-49,-99.5,71.95,5,54)
        text('12 VOLT  TOP POST','rubber',face,-49,-108,71.95,3.4,56)
        pad('ivory',face,49,-91.5,66,45,70,71.6)
        text('55 AH','rubber',face,49,-82,71.6,15,56,.4,3,weight=.008)
        pad('red',face,49,-94.5,58,1.6,71.3,71.95,.3,.15)
        text('GROUP 24','rubber',face,49,-101,71.95,4.6,54)
        text('LEAD-ACID','rubber',face,49,-109,71.95,3.4,54)
        pad('paper',face,-49,-128,66,18,70,71.4)
        pad('rubber',face,-73,-128.5,0,0,71.2,71.8,edge=.2,poly=[(-7,-5.5,.8,2),(7,-5.5,.8,2),(0,6.5,.8,2)])
        text('!','paper',face,-73,-129,72.1,6.5,4)
        text('EXPLOSIVE GAS','rubber',face,-40,-125,71.75,4,42)
        text('SHIELD EYES','rubber',face,-40,-131.5,71.75,3.2,42)
        pad('ivory',face,49,-128,66,18,70,71.4)
        barcode(face,37,-128,71.75,12)
        text('SP24-055','rubber',face,68,-128,71.75,3.2,24)
    for face in ('left','right'):
        for u in (-54,-36,36,54): pad('rubber',face,u,-81,2.6,114,103,105.6,1,.5)
        text('24','rubber',face,0,-62,103.4,20,36,1.2,2)
    for face in ('top','topBack'):
        text('SPARK','ivory',face,-34,-61.5,20.95,6.5,31,.35)
        text('55 AH','ivory',face,34,-61.5,20.95,6.5,31,.35)

def reserve():
    """80 Ah. Clipped corners, a sealed one-piece lid and a flush handle."""
    case = outline(105.5,72.4,2.5,2,cut=12)
    take(loft([ring(case,i,z) for i,z in [(2.6,-152.5),(.7,-151.7),(0,-149.8),(0,-147),
          (1.2,-145.2),(1.2,-12.5),(0,-10.7),(0,-4)]],bottom=True,top=False),'slate',Z)
    # One surface runs over the shoulder, up the deck and down into the recess.
    lid = outline(110,77.5,2.5,2,cut=14,floor=72.5)
    deck = outline(54,64,2.5,2,cut=10,floor=64)
    well = outline(48,47,2.5,2,cut=6,floor=47)
    take(loft([ring(lid,i,z) for i,z in [(5,-7),(.6,-7),(0,-6.2),(0,11.5),(.6,12.8),(4.4,16.9),(5.2,17.5)]]
             +[ring(deck,i,z) for i,z in [(0,17.5),(0,20.1),(.4,20.9),(1.2,21.2)]]
             +[ring(well,i,z) for i,z in [(-1,21.2),(-.3,20.9),(0,20.1),(.8,10)]]),'blue',Z)
    handle = [(-44,32,4,3),(-44,-43,9,5),(44,-43,9,5),(44,32,4,3),
              (33,32,4,3),(33,-31,4,3),(-33,-31,4,3),(-33,32,4,3)]
    take(loft([ring(handle,i,z) for i,z in [(.9,12.4),(0,13.3),(0,19.2),(.35,20.1),(1.2,20.6)]],bottom=True),'rubber',Z)
    for s in (-1,1):
        for x in (18,22,26,30): pad('dark','top',s*x,-37,1.7,8,20.4,21,.5,.2)
        take(cone(2.6,2.6,(s*30,26,16.4),(s*47,26,16.4),14),'steel807',Z)
        lathe('rubber',[(6.5,9.8),(6.5,11.2),(5.9,11.7)],s*17,6,20)
        pad('red' if s > 0 else 'rubber','top',s*77,0,0,0,17.2,23,edge=1,poly=outline(20.5,20.5,2,2,cut=8))
        bushing(s)
        polarity(s)
    for face in ('front','back'):
        for s in (-1,1):
            for u in (22,34.5,47,59.5):
                rib('slate',face,[(70,-114),(83,-111.5),(88,-106),(88,-52),(83,-45),(70,-42)],s*u,4.8,1)
        # Wide label sits above the fins, under the edge of the lid.
        pad('rubber',face,-53,-26.5,74,25,71,72.7)
        text('SPARK','ivory',face,-55,-22,72.7,11,58,.4,3,.22,.008)
        pad('blue',face,-53,-30,66,1.4,72.4,73,.3,.15)
        text('RESERVE AGM','ivory',face,-53,-34.7,73,4.4,62)
        pad('nickel',face,53,-26.5,74,25,71,72.7)
        text('80 AH','rubber',face,43,-26.5,72.7,13,46,.4,3,.22,.008)
        text('12 VOLT','rubber',face,79,-22.5,73,3.6,18)
        text('GROUP 24','rubber',face,79,-30.5,73,3.6,18)
        pad('ivory',face,-53,-130,74,20,71,72.6)
        text('SEALED  NON-SPILLABLE','rubber',face,-53,-126.5,72.95,4,66)
        text('DO NOT OPEN','rubber',face,-53,-133.5,72.95,3.4,60)
        pad('ivory',face,53,-130,74,20,71,72.6)
        barcode(face,39,-130,72.95,14)
        text('SP24-080','rubber',face,74,-130,72.95,3.4,26)
    for face in ('left','right'):
        pad('blue',face,0,-55,104,44,103.8,105.4,3,.4,3)
        text('SPARK','ivory',face,0,-48,105.4,16,84,.4,2,.22,.008)
        text('RESERVE  80 AH','ivory',face,0,-67,105.75,6,84)
    for face in ('top','topBack'):
        text('SPARK','ivory',face,-33.5,-55.5,21.1,6,28,.35,2,.22)
        text('80 AH','ivory',face,33.5,-55.5,21.1,6,28,.35,2,.22)

def boxes():
    """Fixed neighbors from battery120, battery130 and trunk160."""
    yield 'hold-down strap',(-14,-80.5,21.5),(14,80.5,47)
    yield 'hold-down hook',(-11,-81,-12.5),(11,-73,30.5)
    for s in (-1,1):
        def both(a,b): return min(s*a,s*b),max(s*a,s*b)
        y0,y1 = both(74.5,85.5)
        yield 'front tray upright',(-7,y0,-154),(7,y1,-6)
        y0,y1 = both(79.5,88.5)
        yield 'trunk tray upright',(-11.5,y0,-143.5),(11.5,y1,23.5)
        y0,y1 = both(81.5,88.5)
        yield 'trunk side rail',(-115.5,y0,-163),(115.5,y1,-121)
        x = s*77
        yield 'clamp ring',(x-15.3,-15.3,28.5),(x+15.3,15.3,43.5)
        yield 'clamp bolt',(x-13.5,14,28.5),(x+18.3,30.1,43.5)
        yield 'clamp barrel',(x-10.4,-57,24.6),(x+10.4,-10,47)

def samples(tris, step=2):
    """Points across every face. Corners alone would miss a wide lid."""
    size = np.linalg.norm(tris-np.roll(tris,1,axis=1),axis=2).max(1)
    count = np.maximum(1,np.ceil(size/step)).astype(int)
    points = []
    for n in np.unique(count):
        i,j = np.array([(i,j) for i in range(n+1) for j in range(n+1-i)]).T
        w = np.stack((i,j,n-i-j),axis=1)/n
        points.append(np.einsum('pc,tcx->ptx',w,tris[count==n]).reshape(-1,3))
    return np.concatenate(points)

def build(number):
    soup.clear()
    (standard,reserve)[number-1]()
    points = samples(np.concatenate([p for _,p,_ in soup]))
    for name,low,high in boxes():
        hit = points[((points>np.array(low)+.03)&(points<np.array(high)-.03)).all(1)]
        assert not len(hit),(number,name,'hit at',hit[0].round(2).tolist())
    # Anything deeper than the lid stays where the old raised lettering was.
    deep = points[abs(points[:,1])>80]
    assert (abs(deep[:,0])<62.1).all() and (deep[:,2]>-115.1).all() and (deep[:,2]<-40.4).all(),number
    # Same positions and size as battery120.py. The positive post is larger.
    for s in (-1,1): post((s*77,0,36),8.6 if s>0 else 8.0)
    p = np.concatenate([p for _,p,_ in soup]).reshape(-1,3)
    assert np.allclose(p.min(0),(-110,-88,-152.5),atol=.002) and np.allclose(p.max(0),(110,88,46.6),atol=.002),(number,p.min(0),p.max(0))
    assert len(p)//3 < 20000,(number,len(p)//3,'triangles')
    parts = [(k,p*.001,n.copy()) for k,p,n in soup]
    soup.clear()
    return parts

def dae(name):
    doc = ET.parse(out/f'stg_{name}.dae')
    v,n = [np.array(a.text.split(),float).reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    parts = []
    for g in doc.findall('.//{*}triangles'):
        t = np.array(g.find('{*}p').text.split(),int).reshape(-1,3,2)
        parts.append((g.attrib['material'][4:],v[t[:,:,0]],n[t[:,:,1]]))
    return parts

def installed(parts, number, at):
    """Driving mesh with its strap and bolt, in the frame native400.py uses."""
    whole = [(k,p+at,n) for k,p,n in parts]
    whole += [(k,p+at,n) for k,p,n in dae('tie130')]
    whole += [(k,p+at+[0,.066,.036],n) for k,p,n in dae('hex105')]
    whole = [(k,p*[-1,-1,1]+[0,-1.20,.750],n*[-1,-1,1]) for k,p,n in whole]
    if number == 2:
        # Batteries sharing a vertex position can't be shown one at a time.
        low = min(p[:,:,2].min() for _,p,_ in whole)
        for _,p,_ in whole:
            p[:,:,0] += .00015
            p[:,:,2] += np.clip((p[:,:,2]-low)/.14,0,1)*.003
    # Molded plastic colors from lighting291.py, when that pass has been run.
    return [('cell_'+k if k in ('red','blue') and 'sg4_cell_'+k in carMaterials else k,p,n) for k,p,n in whole]

def pack(parts, prefix):
    """Weld matching corners. Both normals survive along a hard edge."""
    groups = {}
    for k,p,n in parts:
        a,b = groups.setdefault(prefix+k,([],[]))
        a.append(p.reshape(-1,3))
        b.append(n.reshape(-1,3))
    v,nrm,f = [],[],{}
    for k,(a,b) in groups.items():
        a,b = np.concatenate(a),np.concatenate(b)
        _,first,ids = np.unique(np.column_stack((a,b)).round(6),axis=0,return_index=True,return_inverse=True)
        t = ids.reshape(-1,3)
        t = t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]
        f[k] = (t.ravel()+len(v)).tolist()
        v.extend(a[first].tolist())
        nrm.extend(b[first].tolist())
    return v,nrm,f

def write(folder, prefix, label, mesh, mats):
    code = Path('models.py').read_text(encoding='utf8')
    env = dict(np=np,out=folder,materials=mats,verts=mesh[0],normals=mesh[1],faces=mesh[2],print=lambda *a:None)
    exec(code[code.index('def save(label)'):code.index('def ring(')].replace('stg_',prefix),env)
    print(prefix+label,sum(map(len,mesh[2].values()))//3,'triangles',len(mesh[0]),'vertices')
    env['save'](label)

def render(folder):
    folder.mkdir(parents=True,exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    def material(k):
        mat = bpy.data.materials.get(k)
        if not mat:
            mat = bpy.data.materials.new(k)
            mat.use_nodes = True
            s = materials[k]['Stages'][0]
            shader = mat.node_tree.nodes['Principled BSDF']
            shader.inputs['Base Color'].default_value = s['baseColorFactor']
            shader.inputs['Metallic'].default_value = s['metallicFactor']
            shader.inputs['Roughness'].default_value = s['roughnessFactor']
        return mat
    def show(name, at):
        # Read back the exported file, so the picture shows what ships.
        made = []
        for k,p,n in dae(name):
            mesh = bpy.data.meshes.new(name)
            mesh.from_pydata((p.reshape(-1,3)+at).tolist(),[],np.arange(p.size//3).reshape(-1,3).tolist())
            mesh.polygons.foreach_set('use_smooth',[True]*len(mesh.polygons))
            mesh.normals_split_custom_set(n.reshape(-1,3).tolist())
            mesh.materials.append(material('stg_'+k))
            ob = bpy.data.objects.new(name,mesh)
            scene.collection.objects.link(ob)
            made.append(ob)
        return made
    hardware = []
    for i,x in ((1,-.14),(2,.14)):
        show('m4battery'+str(i),(x,0,0))
        for name,at in [('tie130',(x,0,0)),('hex105',(x,.066,.036)),('rearOn160ground',(x,0,0)),('rearOn160positive',(x,0,0))]:
            hardware += show(name,at)
    mesh = bpy.data.meshes.new('floor')
    mesh.from_pydata([(-3,-3,-.1528),(3,-3,-.1528),(3,3,-.1528),(-3,3,-.1528)],[],[(0,1,2,3)])
    mesh.materials.append(material('stg_concrete'))
    scene.collection.objects.link(bpy.data.objects.new('floor',mesh))
    scene.world = bpy.data.worlds.new('w')
    scene.world.use_nodes = True
    sky = scene.world.node_tree.nodes['Background']
    sky.inputs[0].default_value = (.55,.6,.66,1)
    sky.inputs[1].default_value = .7
    camera = bpy.data.objects.new('camera',bpy.data.cameras.new('camera'))
    camera.data.lens = 55
    scene.collection.objects.link(camera)
    scene.camera = camera
    sun = bpy.data.objects.new('sun',bpy.data.lights.new('sun','SUN'))
    sun.data.energy,sun.data.angle = 2.8,.15
    scene.collection.objects.link(sun)
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 48
    scene.render.resolution_x,scene.render.resolution_y = 1600,1000
    scene.view_settings.view_transform = 'AgX'
    for name,at,fitted in [('pair',(.24,-.92,.42),False),('label',(0,-1.02,.02),False),('top',(0,-.24,.95),False),
                           ('ends',(.86,-.42,.32),False),('fitted',(.22,-.80,.60),True),('hood',(-.22,.80,.60),True)]:
        for ob in hardware: ob.hide_render = not fitted
        camera.location = at
        camera.rotation_euler = (V((0,0,-.055))-camera.location).to_track_quat('-Z','Y').to_euler()
        # Light over the camera's shoulder on both long sides.
        sun.rotation_euler = (V((0,0,0))-V((at[0]-.5,at[1],at[2]+.7))).to_track_quat('-Z','Y').to_euler()
        scene.render.filepath = str((folder/f'battery142_{name}.png').resolve())
        bpy.ops.render.render(write_still=True)
        print('Rendered',scene.render.filepath)

if __name__ == '__main__':
    jobs,spots = [],{}
    for i in (1,2):
        parts = build(i)
        label = 'm4battery'+str(i)
        jobs.append((out,'stg_',label,pack(parts,'stg_'),materials))
        for key,at in (('',(.510,.618,.009)),('rear160',(.335,-3.49,-.101))):
            jobs.append((car,'sg4_',key+label,pack(installed(parts,i,at),'sg4_'),carMaterials))
            bare = installed(parts,i,at)[:len(parts)]
            spots[key,i] = {tuple(x) for _,p,_ in bare for x in p.reshape(-1,3).round(6)}
    for key in ('','rear160'):
        assert not spots[key,1] & spots[key,2],('Shared vertex positions',key,sorted(spots[key,1]&spots[key,2])[:3])
    for folder,prefix,label,mesh,mats in jobs:
        assert mesh[2].keys() <= mats.keys(),(label,mesh[2].keys()-mats.keys())
        assert np.isfinite(mesh[0]).all() and np.isfinite(mesh[1]).all(),label
    for job in jobs: write(*job)
    if args.render: render(args.render)
