"""Standalone check of the 0.10.0 bench fixtures: layout on the worktop, targets, hand toggles
through heads1000/pistons1000, station scroll cycling and save records. Run from the project root."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,'items'):
        return t
    pairs=dict(t.items())
    if pairs and set(pairs)==set(range(1,len(pairs)+1)):
        return [plain(t[i]) for i in range(1,len(pairs)+1)]
    return {k:plain(x) for k,x in pairs.items()}
vm.globals().reload_save=lambda t: vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
for k in ('bottom','heads1000','pistons1000','fixtures1000'):
    vm.globals()['shadetree_'+k]=vm.execute(Path('mod/lua/ge/extensions/shadetree',k+'.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
-- Minimal vec3 / identity rotation stubs.
local V={}
V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,b)
 if type(a)=="number" then a,b=b,a end
 return vec3(a.x*b,a.y*b,a.z*b)
end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length() return math.sqrt(self:dot(self)) end
function V:normalized() return self*(1/self:length()) end
local Q=setmetatable({},{__mul=function(a,b) return b end})
function quatFromEuler() return Q end

local B,H,P,F=shadetree_bottom,shadetree_heads1000,shadetree_pistons1000,shadetree_fixtures1000
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local d={top={head={2,2},valve=fill(16,true),spring=fill(16,true),stock=fill(11,0),selected=1},bottom=B.new("353")}
local S={centre=vec3(0,0,0),rot=Q,objects={},data=d}
local spawned,at,model={},{},{}
local function spawn(k,m) S.objects[k]=k;spawned[#spawned+1]=k;model[k]=m end
local function move(k,p,r) at[k]=p end
local function shown(k) return at[k] and at[k].z>0 end
local function count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end

-- Old save: no record, heads fitted, pistons in block. Only fixtures and tags.
assert(F.valid(d) and F.valid({}) and not F.valid(5))
F.position(S,spawn,move)
assert(d.fixtures1000==nil)
assert(shown("fx_cradle1") and shown("fx_vise8") and shown("fx_tagHeads") and shown("fx_tagPistons"))
assert(not S.objects.fx_head1 and not S.objects.fx_valve1_1 and not S.objects.fx_rod1)
assert(count(S.fixtures1000Targets)==2)
assert(model.fx_cradle1=="fg10cradle" and model.fx_vise1=="fg10vise" and model.fx_tagHeads=="fg10tag")

-- Pull head 1 to the bench as a street alloy head with every valve and spring.
d.top.head[1]=0;d.top.stock[7]=1
H.off(d,1,7)
for i=1,8 do d.top.valve[i],d.top.spring[i]=false,false end
-- Bare block with a rebuild kit on the bench.
d.bottom=B.new("bare")
assert(B.buy(d,1) and P.buy(d,2))
F.position(S,spawn,move)
assert(model.fx_head1=="head2" and shown("fx_head1") and not S.objects.fx_head2)
for s=1,8 do assert(shown("fx_valve1_"..s) and shown("fx_spring1_"..s)) end
for i=1,8 do assert(shown("fx_rod"..i) and shown("fx_bearing"..i) and shown("fx_piston"..i)) end
-- Bank 1 valves and springs, cylinder 1 parts, two tags.
assert(count(S.fixtures1000Targets)==16+24+2)

-- Everything sits on the 2.6 x .78 worktop at (.89,6.71,.94), at distinct positions.
local function key(p) return string.format("%.4f %.4f %.4f",p.x,p.y,p.z) end
local function onTop(p) return math.abs(p.x-.89)<=1.3 and math.abs(p.y-6.71)<=.39 and p.z>=.94 end
local seen={}
for k,p in pairs(at) do if shown(k) then
 assert(onTop(p),k);assert(not seen[key(p)],k);seen[key(p)]=k
end end
seen={}
for k,t in pairs(S.fixtures1000Targets) do
 assert(onTop(t.pos) and type(t.label)=="string",k);assert(not seen[key(t.pos)],k);seen[key(t.pos)]=k
end

-- Aim picks the marker under the crosshair, nothing beyond reach.
local function aim(id)
 local p=S.fixtures1000Targets[id].pos
 local eye=p+vec3(.05,-.8,.45)
 return F.target(S,eye,(p-eye):normalized())
end
for _,id in ipairs({"valve1_3","spring1_3","rod1","bearing1","piston1","tagHeads","tagPistons"}) do
 local hit=aim(id)
 assert(hit and hit.id==id and hit.label and hit.pos,id)
end
assert(F.target(S,vec3(.89,3,1.1),vec3(0,-1,0))==nil)
local far=S.fixtures1000Targets.valve1_3.pos
assert(F.target(S,far+vec3(0,-3,0),vec3(0,1,0))==nil,"beyond reach")

-- Hand toggles follow heads1000 rules.
local ok,msg=F.act(S,aim("valve1_3"),0)
assert(not ok and msg:find("spring 3"),msg)
assert(not F.act(S,aim("spring1_3"),1),"wheel does nothing on parts")
assert(F.act(S,aim("spring1_3"),0) and not H.has(d,1,3,"spring"))
F.position(S,spawn,move)
assert(not shown("fx_spring1_3") and S.fixtures1000Targets.valve1_3.label:find("remove"))
assert(F.act(S,aim("valve1_3"),0) and not H.has(d,1,3,"valve"))
F.position(S,spawn,move)
assert(not shown("fx_valve1_3") and not S.fixtures1000Targets.spring1_3)
assert(not H.ready(d,1))
assert(F.act(S,aim("valve1_3"),0))
F.position(S,spawn,move)
assert(F.act(S,aim("spring1_3"),0) and H.ready(d,1))

-- Station scroll cycles the worked bank; bank 2 is fitted so it has no markers.
local tag=aim("tagHeads")
assert(not F.act(S,tag,0))
ok,msg=F.act(S,tag,1)
assert(ok and d.fixtures1000.bank==2 and msg:find("bank 2"),msg)
ok,msg=F.act(S,{id="valve1_3"},0)
assert(not ok and msg:find("spring 3") and d.fixtures1000.bank==1,msg)
F.position(S,spawn,move)
assert(S.fixtures1000Targets.valve1_1 and count(S.fixtures1000Targets)==16+24+2)
assert(F.act(S,tag,-1) and d.fixtures1000.bank==2)

-- Piston bench toggles follow pistons1000 rules.
F.position(S,spawn,move)
assert(F.act(S,aim("piston1"),0) and not P.has(d,1,"piston"))
ok,msg=F.act(S,aim("rod1"),0)
assert(not ok and msg:find("bearing"),msg)
assert(F.act(S,aim("bearing1"),0) and F.act(S,aim("rod1"),0) and not P.has(d,1,"rod"))
F.position(S,spawn,move)
assert(not shown("fx_rod1") and not shown("fx_bearing1") and not shown("fx_piston1"))
assert(S.fixtures1000Targets.rod1 and not S.fixtures1000Targets.piston1)
assert(F.act(S,aim("rod1"),0))
F.position(S,spawn,move)
assert(F.act(S,aim("bearing1"),0) and F.act(S,aim("piston1"),0) and P.ready(d,1))
local ptag=aim("tagPistons")
assert(F.act(S,ptag,-1) and d.fixtures1000.cyl==8)
ok,msg=F.act(S,{id="rod1"},0)
assert(not ok and d.fixtures1000.cyl==1,msg)
F.position(S,spawn,move)
assert(S.fixtures1000Targets.piston8 and S.fixtures1000Targets.piston1)
assert(F.act(S,ptag,1) and d.fixtures1000.cyl==2)
assert(not F.act(S,{id="nope1"},0) and not F.act(S,nil,0))

-- Records survive a JSON save and junk fails validation.
d.fixtures1000.cyl=5
local r=reload_save(d)
assert(F.valid(r) and H.valid(r) and P.valid(r) and r.fixtures1000.bank==2 and r.fixtures1000.cyl==5)
for _,bad in ipairs({5,{bank=3},{cyl=0},{cyl=1.5},{bank="1"}}) do assert(not F.valid({fixtures1000=bad})) end
d.fixtures1000={bank=7}
assert(not F.act(S,{id="valve1_1"},0))
F.position(S,spawn,move)
-- Bad records hide every model and offer no markers.
assert(count(S.fixtures1000Targets)==0 and S.fixtures1000Models==nil and not shown("fx_head1") and not shown("fx_tagHeads"))
d.fixtures1000=nil
F.position(S,spawn,move)
assert(shown("fx_head1") and count(S.fixtures1000Targets)==42)
-- Outside the workshop there are no markers.
S.centre=nil
F.position(S,spawn,move)
assert(count(S.fixtures1000Targets)==0)
""")
print("fixtures1000 ok")
