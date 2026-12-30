"""Run with python tests/wearMeshes510.py. Read the shipped meshes independently, dimensions in mm."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json
import numpy as np

root=Path(__file__).resolve().parents[1]/'mod/art/shapes/shadetree_grant'
materials=json.loads((root/'main.materials.json').read_text())
tested=set()

def mesh(name):
    doc=ET.parse(root/f'stg_{name}.dae')
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    v*=1000
    assert np.isfinite(v).all() and np.allclose(np.linalg.norm(n,axis=1),1,atol=1e-5), name
    groups={}
    for group in doc.findall('.//{*}triangles'):
        key=group.attrib['material']
        assert key in materials, (name,key)
        t=np.fromstring(group.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2)
        assert t.min()>=0 and len(t)==int(group.attrib['count']), name
        groups[key]=v[t[:,:,0]]
        if name.endswith('510') or name in ('cool550CoverTorn','cool550CoverSeal','cool550CamBox'):
            a,b,c=groups[key].transpose(1,0,2)
            cross=np.cross(b-a,c-a)
            assert np.all(np.linalg.norm(cross,axis=1)>1e-6), name
            assert np.all(np.sum(cross*n[t[:,0,1]],axis=1)>0), (name,key)
    if name.endswith('510'): tested.add(name)
    return v,groups

def z_hit(groups,point):
    """Project the exported faces to XY, ignoring triangles seen edge on."""
    tri=np.concatenate(list(groups.values()))[:,:,:2]
    edges=np.roll(tri, -1,axis=1)-tri
    delta=point-tri
    cross=edges[:,:,0]*delta[:,:,1]-edges[:,:,1]*delta[:,:,0]
    return np.any(((cross>=0).all(1)|(cross<=0).all(1)) & (abs(cross.sum(1))>1e-8))

def verify_valve(model,x,y,radius):
    clean,g=mesh(model)
    damaged,h=mesh(model+'Worn510')
    for f in (np.min,np.max):
        assert np.allclose(f(clean,axis=0),f(damaged,axis=0),atol=.001), model
    def seat(group):
        # A jogged stem can otherwise occlude the burn from above.
        return {m:tris[tris[:,:,2].max(axis=1)<-80] for m,tris in group.items()}
    for angle in (-.76, .48):
        point=[x+(radius-1)*np.cos(angle),y+(radius-1)*np.sin(angle)]
        assert z_hit(seat(g),point) and z_hit(seat(h),point)==(angle>0), model

verify_valve('valve',0,0,21.5)
for j in range(8):
    verify_valve(f'valveInstalled250_{j+1}',-26,j//2+(24 if j%2==0 else -1),20.3 if j%2==0 else 17.7)

for name,height in [('lifter',53),('lifterPressed510',52.68),('lifterWorn510',50.35),('lifterWornPressed510',46.85)]:
    v,g=mesh(name)
    assert np.isclose(g['stg_zinc'][:,:,2].max(),height), name
    assert np.isclose(v[:,2].min(),0) and np.isclose(np.linalg.norm(v[:,:2],axis=1).max(),11),name

# A missing strip of fire ring between cylinders, not a painted line.
for name in ['headSeal','headSealWorn510']:
    _,g=mesh(name)
    for y in (8.25,13.2,18.5):
        assert z_hit(g,[.5,y])==(name=='headSeal') and z_hit(g,[12,y]), name

for name in ['rodCapLoose1100','rodCapWork1100','bearingPair']:
    _,g=mesh(name+'Worn510')
    x,y,z=g['stg_grain'].reshape(-1,3).T
    if name=='bearingPair':
        assert np.allclose(np.hypot(x,abs(z)-8),24.5),name
    else:
        assert np.allclose(np.hypot(x,z),25) and z.max()<=0,name

v,g=mesh('pistonWorn510')
x,y,z=g['stg_scuff'].reshape(-1,3).T
assert np.all((np.hypot(x,y)>49.9)&(np.hypot(x,y)<=50.6))
assert g['stg_rubber'][:,:,2].min()>max(mesh(k)[0][:,2].max() for k in ('piston','deposits1','deposits2'))

# Strip overlays must remain between the largest catalog piston and the nearest wall facet.
v,_=mesh('boreScore510')
r=np.linalg.norm(v[:,:2],axis=1)
assert r.min()>50.6*4.03/4 and r.max()<52*np.cos(np.pi/48)
assert v[:,2].min()>-153 and v[:,2].max()<0
# Both banks orient the same outside edge toward the plugs. Check there is
# an actual break at the origin of the leak, with the opposite rail intact.
for name in ('cool550CoverSeal','cool550CoverTorn'):
    _,g=mesh(name)
    for x in (54,59,65):
        assert z_hit(g,[x,0])==(name=='cool550CoverSeal') and z_hit(g,[-x,0]),name
        for y in (-35,35):
            assert z_hit(g,[x,y]),name
v,g=mesh('cool550CamBox')
assert v[:,1].min()>-85 and v[:,1].max()<85 and abs(v[v[:,2].argmin(),1])<8
# The wet edge must clear the roll at z=8 and the drips must reach down
# the head wall at x=73. A trace entirely inside the cover is invisible.
assert z_hit(g,[71,0]) and np.any((v[:,0]>71)&(v[:,2]>8))
assert np.any((v[:,0]>73)&(v[:,2]<-45))
print('PASS cover gasket tear, intact rail, wet lip and drip alignment')
assert len(tested)==18
print('PASS: 18 wear meshes, face winding, valve seats, plunger travel, fire ring gap, bearing surfaces, piston and bore clearance.')

