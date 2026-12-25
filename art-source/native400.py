"""Bake original workshop components into vehicle coordinates, with independent visibility groups."""
from pathlib import Path
import numpy as np, json
from xml.etree import ElementTree as ET
base=Path('mod/art/shapes/shadetree_grant')
out=Path('mod/vehicles/barstow')
out.mkdir(exist_ok=True,parents=True)
materials=json.loads((base/'main.materials.json').read_text())
for v in materials.values():
    for k in ['name','mapTo']:v[k]=v[k].replace('stg_','sg4_')
(out/'sg4.main.materials.json').write_text(json.dumps({v['name']:v for v in materials.values()},indent=1))
meshes=[]
parts={}
def add(key,model,x=0,y=0,z=0,side=1,bank=0,paint=None):
    path=base/('stg_'+model+'.dae')
    tree=ET.parse(path)
    pos,nrm=[np.fromstring(a.text,sep=" ").reshape(-1,3) for a in tree.findall('.//{*}float_array')]
    scale=np.array([side,side,1])
    pos=pos*scale+[x,y,z];nrm=nrm*scale
    if bank:
        import casting035
        casting035.tilt(pos,nrm,0,bank)
    if model in ('carb','quad','sport','base','filter','filterOpen','lid','lidOpen','lidChrome','lidBlack','nut'):
        pos[:,2]*=.62
        nrm[:,2]/=.62
        nrm/=np.maximum(1e-6,np.linalg.norm(nrm,axis=1)[:,None])
    pos=pos*[-1,-1,1]+[0,-1.20,.750];nrm=nrm*[-1,-1,1]
    # Matching pieces in multiple finishes must have separate vehicle vertex positions.
    import re
    match=re.search(r'(?:P|loomP)([1-6])$',model)
    if match:
        pos[:,2]+=(int(match[1])-3)*.0016
    elif model.endswith(('Chrome','Open','Bright','Ceramic')):
        pos[:,2]+=.002
    elif model.endswith('Black'):
        pos[:,2]-=.002
    v,n,faces=parts.setdefault(key,([],[],{}))
    off=len(v)
    for group in tree.findall('.//{*}triangles'):
        k=group.get('material')[4:]
        if paint:k=paint.get(k,k)
        ids=np.fromstring(group.find('{*}p').text,dtype=int,sep=" ")[::2]
        faces.setdefault('sg4_'+k,[]).extend((ids+off).tolist())
    v.extend(pos);n.extend(nrm)
def build():
    import roots600
    roots600.native(add)
    for i in range(1,7):
        add("casting" if i==1 else "casting"+str(i),"longblockP"+str(i))
        add("loom"+str(i),"loomP"+str(i))
        add("cap"+str(i),"capP"+str(i),0,-.315,-.013)
    for i,s in enumerate((-1,1),1):
        for n in range(1,4):
            add(f"head{i}_{n}",'head'+str(n),0,0,.004,s,s)
            for f in (1,2):
                m=['auxIron','auxShort','auxLong'][n-1]+('Left' if s<0 else '')+('Ceramic' if f==2 else '')
                add(f"x{i}_{n}_{f}",m,s*.238,0,-.237,s)
        for style in range(1,5):
            for c in range(1,2 if style==3 else 7):
                m='coverChrome' if style==3 else 'cover'+('' if style==2 else 'S'+str(style))+'P'+str(c)
                add(f"v{i}_{style}_{c}",m,0,0,.097,s,s)
    for part,z,y in [('sump',-.49,0),('timingCover',-.21,.314),('belt',-.21,.36),('waterPump',-.21,.36),('dist',-.118,-.315)]:
        add(part,part,0,y,z)
    add('alt','auxAlternator',-.226,.429,-.146)
    add('feed','pcv400')
    add('line807','fuel',.132,.134,.072)
    add('line807','ports')
    for key,part,hardline in [('pump807','auxPump','pump'),('pumpSport807','auxFuel','pumpSport807')]:
        add(key,part,.18,.274,-.29)
        add(key,hardline,.20,.362,.03)
    for model in ['iron','dual','ironBright','dualBright']:
        for i in range(8):add(model,'rail807',-.15 if i<4 else .15,((i%4)-1.5)*.137,-.084)
    for k,xyz in dict(radiator=(0,.65,-.313),thermostat=(.06,.29,-.112),electricFan=(0,.704,-.30),
        battery=(.53,.31,-.06),fuelFilter=(.413,.324,.024),regulator=(.462,-.068,-.135),electricPump=(.45,-.18,-.115)).items():
        for n in (1,2):
            if k=='radiator' and n==1:continue
            m='m4'+k+str(n)
            add(m,m,*xyz)
    for k in ('upperHose','lowerHose','positive','ground','starterCable','chargeCable','feed'):
        add('m4'+k,'m4'+k)
    add('m4feed','m4filterMount130',.413,.324,.024)
    for model in ['iron','dual','ironBright','dualBright']: add(model,model,0,0,-.108)
    for model,z in [('carb',0),('quad',0),('sport',0),('base',.12),('filter',.129),('filterOpen',.129),('lid',.186),('lidOpen',.186),('lidChrome',.186),('lidBlack',.186),('nut',.206)]:add(model,model,0,0,z)
def emit():
    # Use the same Collada writer as the stand, with a separate vehicle material namespace.
    code=Path("models.py").read_text(encoding="utf8")
    ns=dict(np=np,materials={v['name']:v for v in materials.values()},out=out)
    exec(code[code.index("def save(label)"):code.index("def ring(")].replace("stg_","sg4_"),ns)
    for name,(v,n,faces) in parts.items():
        # Collapse sub-centimetre detail inside each vehicle material separately.
        v,n=np.asarray(v),np.asarray(n)
        vs=[];nsurf=[];fs={}
        for mat,idx in faces.items():
            ix=np.array(idx)
            step=.0001 if name.startswith(("loom","m4","pump","line807")) or name in ("carb","sport","quad") or len(idx)<1600 else .00165 if name.startswith("r6") else .008 if len(idx)>5000 else .004
            # Preserve the two normals at each paper fold, rolled lip and
            # rib. A 4 mm weld can collapse the entire upper gasket.
            if name.lower().endswith(('filter','filteropen','element120','elementrace120')) or name.startswith('m4fuelFilter'):
                cells=np.column_stack((v[ix],n[ix])).round(6)
            else:
                cells=np.rint(v[ix]/step).astype(int)
            _,first,remap=np.unique(cells,axis=0,return_index=True,return_inverse=True)
            tri=remap.reshape(-1,3)
            tri=tri[(tri[:,0]!=tri[:,1])&(tri[:,0]!=tri[:,2])&(tri[:,1]!=tri[:,2])]
            if not len(tri): continue
            fs[mat]=(tri.ravel()+len(vs)).tolist()
            vs.extend(v[ix[first]]);nsurf.extend(n[ix[first]])
        ns.update(verts=vs,normals=nsurf,faces=fs)
        ns['save'](name)
        meshes.append(['sg4_'+name,['barstow_engine']])
    j={'stg400_installed':{'information':{'authors':'Shadetree','name':'Shadetree 353 | Installed engine','value':0},'slotType':'barstow_mod','vehicleController':{'shiftLogicName':'stgDrive190'},'flexbodies':[['mesh','[group]:','nonFlexMaterials'],*meshes]}}
    (out/'stg400_installed.jbeam').write_text(json.dumps(j,indent=1))
    if Path('instruments600.py').exists():
        from instruments600 import attach
        attach()
if __name__=='__main__':build();emit()
