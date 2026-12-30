"""The cause picks the damage you see, on the engine, on the bench and in the hand. Meshes read from disk."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json
import numpy as np
from lupa.lua51 import LuaRuntime
root=Path('mod/art/shapes/shadetree_grant');materials=json.loads((root/'main.materials.json').read_text())
def mesh(name):
    d=ET.parse(root/f'stg_{name}.dae')
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in d.findall('.//{*}float_array')][:2];v=v*1000
    out={}
    for g in d.findall('.//{*}triangles'):
        k=g.attrib['material'];assert k in materials,(name,k)
        t=np.fromstring(g.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2);q=v[t[:,:,0]]
        c=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])
        assert np.all(np.sum(c*n[t[:,0,1]],1)>0),(name,k,'flipped face')
        out[k]=q
    return v,out
names=[]
for clean,name in (('bearingPair','bearingPairStarved097'),('rodCapLoose1100','rodCapLoose1100Starved097'),('rodCapWork1100','rodCapWork1100Starved097'),
        ('mainCapLoose1100','mainCapLooseStarved097'),('mainCapWork1100','mainCapWorkStarved097'),('mainSaddle513','mainSaddleStarved097'),('mainsSet513','mainsSetStarved097')):
    a,_=mesh(clean);b,g=mesh(name);names.append(name)
    assert np.allclose(a.min(0),b.min(0),atol=.4) and np.allclose(a.max(0),b.max(0),atol=.4),name
    c=g['stg_copper097'];assert sum(map(len,g.values()))<12000
    if 'Set' not in name:
        y=c.reshape(-1,3)[:,1];assert abs(y.mean())<1.5,(name,'copper is not centred')
for side in ('','B'):
    low=[]
    for tag in ('Lean','Melted'):
        name=f'piston{tag}{side}097';v,g=mesh(name);names.append(name)
        assert sum(map(len,g.values()))<34000 and v[:,2].max()<40.3
        s=-1 if side else 1
        def reach(sign):
            q=np.concatenate([p for k,p in g.items() if k!='stg_steel807']).reshape(-1,3)
            q=q[(abs(q[:,1])<6)&(q[:,2]>36)&(q[:,2]<39.6)&(q[:,0]*sign>0)];return abs(q[:,0]).max()
        assert reach(-s)>48.5 and reach(s)<reach(-s)-1.5,(name,reach(s),reach(-s));low.append(reach(s))
        ring=g['stg_steel807'].reshape(-1,3);assert (ring[:,0]*s).max()>50.4,'rings should still span the hollow'
    assert low[1]<low[0]-2,'melted looks no worse than lean'
bounds=Path('mod/lua/ge/extensions/shadetree/bounds1000.lua').read_text()
for n in names:assert f'["{n}"]' in bounds,n

vm=LuaRuntime()
vm.execute("package.path='mod/lua/common/?.lua;'..package.path;vec3=function(x,y,z) return {x=x,y=y,z=z} end;extensions={}")
vm.execute(r"""
local W,B=require("stgWear510"),require("stgBottom513")
local function car(w,v,i) local d={health={damage={},shelf={},how097=v and {["s"..i]=v} or nil},bottom={stock={}},top={stock={}}}
 for k=1,79 do d.health.damage[k]=0 end;d.health.damage[i]=w;return d end
local function eq(a,b) assert(a==b,tostring(a).." wanted "..tostring(b)) end
-- Rod shell, then crown, on both banks and at both stages.
eq(W.cap(car(60,50,25),1),"rodCapWork1100Starved097");eq(W.cap(car(60,nil,25),1),"rodCapWork1100_c2");eq(W.cap(car(80,nil,25),1),"rodCapWork1100_c3")
eq(W.cap(car(60,10,25),1),"rodCapWork1100_c2");eq(W.cap(car(40,40,25),1):find("Starved"),nil)
eq(W.piston(car(60,50,9),1),"pistonLeanB097");eq(W.piston(car(90,70,13),5),"pistonMelted097")
eq(W.piston(car(90,nil,13),5),"pistonWorn510");eq(W.piston(car(30,30,13),5):find("097"),nil)
assert(W.clean097(car(60,50,9),1) and not W.clean097(car(60,nil,9),1))
eq(B.saddle(car(60,50,75)),"mainSaddleStarved097");eq(B.saddle(car(60,nil,75)),"mainSaddle513Used080")
eq(B.cap(car(60,50,75)),"mainCapWorkStarved097");eq(B.cap(car(60,50,75),true),"mainCapLooseStarved097")
-- In hand and on the shelf.
local d=car(0,nil,1)
local item={k="piston",sku=7,rod=5,wear={{key="piston7",v={0,90},how097={s2=80}},{key="rod5",v={60,0},how097={s1=50}}}}
local p,b=W.pair(d,item);eq(p,"pistonMelted097");eq(b,"bearingPairStarved097")
item.wear[1].how097,item.wear[2].how097=nil,nil
p,b=W.pair(d,item);eq(p,"pistonWorn510");eq(b,"bearingPair_c2")
eq(B.loose(d,{model="mainsSet",repair510={w=60,how097=50}},W),"mainsSetStarved097")
eq(B.loose(d,{model="mainsSet",repair510={w=60}},W),"mainsSet513Used080")
for _,m in ipairs({"rodCapLoose1100Starved097","pistonLeanB097","mainsSetStarved097"}) do assert(W.visual(m),m) end
""")
src=Path('mod/lua/common/stgRepair510.lua').read_text(encoding='utf8')
assert 'r.how097>r.w' in src and 'health.how097["s"..n]=r.how097' in src
print('PASS dry shells, lean crowns by bank and stage, plain wear unchanged, bench and hand, 11 meshes')
