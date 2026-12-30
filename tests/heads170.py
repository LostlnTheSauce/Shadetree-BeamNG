"""0.17.0 heads (C2) and engine detail fit. Offline only.
1. Bare Shell and From Scratch start with assembled heads, Basket Case keeps bare castings.
2. Spring and rocker upgrades stay deliberate bench jobs. Older partially built benches survive.
3. stg_camgear.dae is closed and wound outward, with the 0.11 outer size.
4. Inclined gasket, machined head and installed runner lands meet on both banks.
No renderer, lighting or human discovery here.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
from collections import Counter
import numpy as np
from lupa.lua51 import LuaRuntime

vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','running600','coach600','ownership600','scenarios','service600','clock600','heads1000','heads160'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local S,H,X=shadetree_scenarios,shadetree_heads1000,shadetree_heads160
local function stock(d) local t=d.top.stock return t[6],t[9] end
for _,i in ipairs({7,10}) do
 local d=assert(S.build(i),"build "..i)
 local a,b=stock(d)
 assert(a==2 and b==0,i.." heads "..a.." "..b)
 assert(d.top.head[1]==0 and d.top.head[2]==0)
 assert(shadetree_assembly.valid(d))
 for bank=1,2 do
  assert(H.ready(d,bank),i.." bench "..bank.." not ready")
  assert(H.sku(d,bank)==6)
 end
 -- Both cradles hold one head each, then the rack is empty.
 assert(H.pick(d,1)==6);d.top.head[1]=1;d.top.stock[6]=d.top.stock[6]-1
 assert(H.ready(d,2) and H.sku(d,2)==6)
end
local k=assert(S.build(4),"basket case")
local a,b=stock(k)
assert(a==0 and b==2,"basket heads "..a.." "..b)
assert(not H.ready(k,1))

-- Deliberate upgrade on an assembled head: springs come off, the pack goes on, springs back.
local d=assert(S.build(10))
d.business.cash=5000
local rows=H.rows(d)
local function row(name,bank)
 for i,r in ipairs(rows) do if r.name==name.."  /  bench "..bank then return i end end
 error(name)
end
local ok,msg=H.buy(d,row("Economy spring pack",1))
assert(not ok and msg:find("Remove the springs"),msg)
assert(H.ready(d,1),"refused upgrade changed the head")
for s=1,8 do assert(H.turn(d,1,s,"spring")) end
assert(H.buy(d,row("Economy spring pack",1)))
assert(d.heads1000.bench1.pack==2 and not H.ready(d,1))
ok,msg=H.turn(d,1,nil,"load")
assert(not ok and msg:find("upgraded"),msg)
for s=1,8 do assert(H.turn(d,1,s,"spring")) end
assert(H.ready(d,1))
assert(H.buy(d,row("Roller tip rocker studs",2)))
assert(H.ready(d,2),"rocker studs keep the head assembled")
assert(H.pick(d,1)==6 and d.heads1000.pack1==2)
assert(shadetree_assembly.valid(d))

-- Older saves: a half built bare head stays exactly as it was.
local o=assert(S.build(4))
o.heads1000={bench1={sku=9,valve={true,true,true,false,false,false,false,false},spring={true,false,false,false,false,false,false,false}}}
assert(H.valid(o))
assert(o.heads1000.bench1.valve[3] and not o.heads1000.bench1.valve[4] and o.heads1000.bench1.spring[1])
assert(o.top.stock[9]==2 and o.top.stock[6]==0)
local ok2,why=H.ready(o,1)
assert(not ok2 and why:find("Fit spring 2"),why)
""")
print("PASS assembled heads in Bare Shell and From Scratch, bare Basket Case, deliberate pack and rocker jobs, legacy half-built bench")

art=Path('mod/art/shapes/shadetree_grant')
def mesh(name):
    root=ET.parse(art/f'stg_{name}.dae')
    pos=np.fromstring(root.find('.//{*}float_array').text,sep=' ').reshape(-1,3)
    tris={}
    for g in root.findall('.//{*}triangles'):
        ids=np.fromstring(g.find('{*}p').text,dtype=int,sep=' ')[::2].reshape(-1,3)
        tris[g.get('material')]=pos[ids]
    return pos,tris

# Cam gear: every edge shared by exactly one opposite edge, positive volume per material.
pos,tris=mesh('camgear')
for k,T in tris.items():
    key=lambda p:tuple(np.round(p,6))
    edges=Counter()
    for t in T:
        for a,b in ((0,1),(1,2),(2,0)): edges[(key(t[a]),key(t[b]))]+=1
    open_=[e for e,n in edges.items() if edges.get((e[1],e[0]),0)!=n]
    assert not open_,(k,len(open_))
    vol=sum(np.dot(t[0],np.cross(t[1],t[2])) for t in T)/6
    assert vol>0,(k,vol)
r=np.hypot(pos[:,0],pos[:,2])
assert abs(r.max()-.0755)<.001 and abs(pos[:,1].min()+.0125)<.0006 and abs(pos[:,1].max()-.0086)<.0006,(r.max(),pos[:,1].min(),pos[:,1].max())
# Both faces of the web show from outside along the cam axis.
for s in (-1,1):
    hits=[t for t in tris['stg_chrome'] if abs(np.mean(t[:,1])-(.0038 if s>0 else -.004))<1e-6]
    n=np.cross(hits[0][1]-hits[0][0],hits[0][2]-hits[0][0])
    assert hits and n[1]*s>0,s
print(f"PASS camgear closed on {len(tris)} materials, outer radius {r.max():.4f} m")

# Gasket and intake rail fit, in bank-local coordinates.
_,seal=mesh('seal')
S=np.concatenate(list(seal.values()))
top=S[:,:,2].max()
assert np.allclose(np.ptp(S,axis=(0,1)),[.059,.596,.00153])
def covered(x,y):
    for t in S:
        a,b,c=t[:,:2]
        d=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
        if abs(d)<1e-12: continue
        u=((b[0]-x)*(c[1]-y)-(b[1]-y)*(c[0]-x))/d
        v=((c[0]-x)*(a[1]-y)-(c[1]-y)*(a[0]-x))/d
        if u>=0 and v>=0 and u+v<=1: return True
    return False
# At the 45-degree gasket, abs(X)-Z is constant. The machined face is
# 106 mm inboard of the origin. The bead compresses against the intake.
root2=np.sqrt(2.)
plane=.1621+.2169-root2*.10606
paper=plane-root2*.00130
bead=plane-root2*top
for family in ('iron','dual'):
    skirt,_=mesh('seat150'+family)
    for sx in (-1,1):
        p=skirt[skirt[:,0]*sx>.10]
        diag=sx*p[:,0]-p[:,2]
        assert diag.max()<=paper+1.e-6 and diag.max()>=bead,(family,sx)
        # Each paired port has a real sealing surface above AND below it.
        for a,b in ((.080,.189),(-.189,-.080)):
            for y in (a,b):
                land=p[(abs(p[:,1]-y)<1e-6)&(abs(diag-paper)<.0003)]
                assert len(land) and np.ptp(land[:,0])>.035,(family,sx,y)
for y in (-.164,-.104,.104,.164):
    for dx in (-.017,.017):
        for dy in (-.02,.02):
            assert not covered(-.0015+dx,y+dy),('port',y,dx,dy)
    assert covered(.0235,y) and covered(-.0275,y)
# World vertical bolt axis projected onto the sloping gasket at both faces.
for i in range(4):
    y=(i-1.5)*.137
    for h in (0,top):
        u=(.136-.1621)*root2+.10606+h-.0505
        assert not covered(u,y) and covered(u-.010,y),('bolt',y,u)
assert not covered(0,0) and covered(0,-.134)
print('PASS inclined gasket, port cutouts, seated intake lands and 8 bolt paths')
