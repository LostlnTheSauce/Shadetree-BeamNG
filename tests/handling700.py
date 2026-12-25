"""Physical trays for removed heads, cam, timing set, crank, pistons and pan through the real top and bottom rules."""
from pathlib import Path
from xml.etree import ElementTree as ET
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('top','bottom','handling700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local T,B,H=shadetree_top,shadetree_bottom,shadetree_handling700
gameplay_walk={isWalking=function() return true end}
local d={top=T.new(),bottom=B.new(),service={stage="stand",index=0,lifters={},rods={},rockers={},covers={false,false},links={}},loc={iron=1,dual=1}}
local S={data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={}}
local function spawn(k,m) assert(not S.objects[k],k);S.objects[k]=true;models[m]=true end
local function move(k,p,r) assert(S.objects[k] and p.x and r,k) end
local function refresh() assert(H.valid(d),"cargo save");H.position(S,spawn,move) end
-- Same order as the workshop: snapshot, successful act, hook, save check.
local function work(fn,carry)
 local s=H.before(S)
 local ok,msg=fn()
 assert(ok,msg)
 if carry then S.carry=carry end
 assert(H.after(S,s))
 assert(T.valid(d.top) and B.valid(d.bottom) and H.valid(d),"invalid after act")
 refresh()
end
local function top(k,delta,carry) work(function() return T.act(d,k,delta or 0) end,carry) end
local function bottom(k,delta,carry) work(function() return B.act(d,k,delta or 0) end,carry) end
local checks=0
local function hit(k,delta,expect)
 refresh()
 local p=assert(S.cargo700Targets[k],"No target "..tostring(k))
 local e,f=look(p)
 assert(H.target(S,e,f)==k,"masked "..tostring(k))
 assert(H.draw(S))
 local handled,ok,msg=H.act(S,e,f,delta or 0)
 assert(handled,"unhandled "..tostring(k))
 assert(ok==(expect~=false),tostring(k).." "..tostring(msg))
 assert(H.valid(d))
 checks=checks+1
 refresh()
 return msg
end
local function count(k)
 local n=0
 for _,v in ipairs(d.cargo700.items) do if not k or v.k==k then n=n+1 end end
 return n
end
local function slot(k,i)
 local n=0
 for j,s in ipairs(H.slots) do if s.k==k then n=n+1;if n==(i or 1) then return j end end end
end
local function find(k) for _,v in ipairs(d.cargo700.items) do if v.k==k then return v end end end

-- Legacy save and an unused feature stay untouched.
assert(H.valid(d) and H.valid({}) and not H.valid({cargo700=1}))
assert(#H.rows(d,1)==3 and d.cargo700==nil and #H.rows(d,2)==0)
assert(H.before(S)==nil and H.after(S,nil))
refresh();assert(S.cargo700Targets==nil and not next(S.objects))
local e,f=look(vec3(-6.35,-6.2,.97));assert(H.act(S,e,f,0)==false)
for _,k in ipairs({"belt","pump","balancer","cover","seal"}) do top(k) end
assert(d.cargo700==nil)

-- Opt in. Removals auto shelve.
assert(H.buy(d,1,1));assert(d.cargo700.on and d.cargo700.auto)
top("chain");top("camgear");top("crankgear")
assert(count()==3 and H.slots[find("chain").slot].k=="chain")
top("cam")
assert(count("cam")==1 and d.top.stock[1]==1)
-- The parts table removal puts the head in hand. Auto shelve takes it, once.
d.top.exhaust[1]=false;for i=1,8 do d.top.bolt[i]=0 end
top("head1",0,{kind=2,id=6,refit=true})
assert(S.carry==nil and count("head")==1 and find("head").n==1 and d.top.stock[6]==1)

-- Carry by hand. The carried unit is not duplicated on a tray.
assert(H.buy(d,2,1));assert(d.cargo700.auto==false)
d.top.exhaust[2]=false;for i=9,16 do d.top.bolt[i]=0 end
top("head2",0,{kind=2,id=6,refit=true})
assert(S.carry and count("head")==1 and d.top.stock[6]==2 and S.cargo700Shown==5)
hit(slot("head",2))
assert(not S.carry and count("head")==2)
-- Pick up, wash, set down, inspect in the freight shed.
S.loft130=true
refresh()
local basin=S.cargo700Targets.washer
assert(math.abs(basin.x+6.22)<.001 and math.abs(basin.y-7.48)<.001)
assert(H.target(S,basin+vec3(1,0,0),vec3(-1,0,0))=="washer")
local head=S.cargo700Targets[slot("head",1)]
assert(math.abs(head.x+6.31)<.001 and math.abs(head.y-6.63)<.001)
assert(H.target(S,vec3(-5.05,5.73,1.6),vec3(-1,0,-.68):normalized())=="bench")
hit(slot("head",1))
assert(S.carry and S.carry.kind==2 and d.top.selected==6 and count("head")==1)
hit("washer");assert(S.carry.clean)
hit("washer",0,false)
S.loft130=nil;refresh()
hit(slot("head",1));assert(not S.carry)
local msg=hit(slot("head",1),1)
assert(msg:find("Washed") and msg:find("bank 1"),msg)
-- An empty tray with U / O is left to the normal controls.
refresh();assert(S.cargo700Targets[slot("cam",2)]==nil)

-- Pan stays in hand, gets washed, quick stored from the laptop and the bench top.
for i=1,8 do d.bottom.panBolt[i]=0 end
bottom("pan")
local pan=find("pan");assert(pan.slot==0 and S.objects["c7_hsump"])
hit("washer");assert(pan.clean)
assert(H.buy(d,3,1) and pan.slot==slot("pan"))
assert(not H.buy(d,3,1))
hit(slot("pan"));assert(pan.slot==0)
hit(slot("head",1),0,false)
e,f=look(vec3(-6.0,-5.6,.92))
local handled,ok=H.act(S,e,f,0)
assert(handled and ok and pan.slot==slot("pan"))

-- Bottom end with auto shelve.
assert(H.buy(d,2,1))
bottom("panSeal");bottom("pickup");bottom("pump")
for i=1,8 do
 for j=2*i-1,2*i do for _=1,3 do bottom("rodBolt"..j,-1) end end
 bottom("rodCap"..i)
 bottom("piston"..i,0,i==1 and {kind=4,id=7,refit=true,rod=5} or nil)
end
assert(count("piston")==8 and S.carry==nil and d.bottom.stock[7]==8 and d.bottom.stock[5]==8)
for j=1,10 do for _=1,3 do bottom("mainBolt"..j,-1) end end
for i=1,5 do bottom("main"..i) end
bottom("flywheel");bottom("rearSeal");bottom("frontSeal")
bottom("crank")
assert(count("crank")==1 and d.bottom.stock[3]==1)
assert(count()==16 and S.cargo700Shown==16)
msg=hit(slot("piston",3),-1);assert(msg:find("cylinder 3"),msg)
-- A parts table pick reserves one unit, so one tray piston leaves the view.
S.carry={kind=4,id=7,refit=true,rod=5};refresh();assert(S.cargo700Shown==15);S.carry=nil

-- Normal refit controls consume the tray views.
bottom("crank");assert(count("crank")==0)
for i=1,5 do bottom("main"..i) end
for j=1,10 do for _=1,3 do bottom("mainBolt"..j,1) end end
S.carry={kind=4,id=7,refit=true,rod=5}
local s=H.before(S);assert(B.act(d,"piston1",0));S.carry=nil;assert(H.after(S,s))
assert(count("piston")==7)
refresh();assert(S.cargo700Shown==14)
-- Picking a tray piston selects its parts for the normal fit.
hit(slot("piston",2))
assert(S.carry.kind==4 and d.bottom.wantPiston==7 and d.bottom.wantRod==5 and count("piston")==6)
s=H.before(S);assert(B.act(d,"piston2",0));S.carry=nil;assert(H.after(S,s))
assert(count("piston")==6 and d.bottom.stock[7]==6)
d.top.selected=1;top("cam");assert(count("cam")==0)
bottom("panSeal");bottom("pan");assert(count("pan")==0)

-- A part left in hand goes back on its tray next session.
hit(slot("chain"));assert(find("chain").slot==0)
S={data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={}}
refresh();assert(find("chain").slot==slot("chain"))
-- Normal timing refit clears the views.
top("camgear");top("crankgear");top("chain")
assert(not find("chain") and not find("camgear") and not find("crankgear"))

-- Turning off hides the bench and leaves the controls alone.
assert(H.buy(d,1,1));refresh();assert(S.cargo700Targets==nil)
e,f=look(vec3(-6.35,-6.2,.97));assert(H.act(S,e,f,0)==false)

-- Save validation.
local v=d.cargo700.items[1]
local old,kind=v.slot,v.k
assert(kind=="head")
v.slot=99;assert(not H.valid(d));v.slot=old
v.rod=5;assert(not H.valid(d));v.rod=nil
v.extra=1;assert(not H.valid(d));v.extra=nil
v.k="bogus";assert(not H.valid(d));v.k=kind
d.cargo700.items[#d.cargo700.items+1]={k="head",sku=6,slot=old}
assert(not H.valid(d));d.cargo700.items[#d.cargo700.items]=nil
d.cargo700.items[#d.cargo700.items+1]={k="cam",sku=1,slot=0}
assert(not H.valid(d));d.cargo700.items[#d.cargo700.items]=nil
assert(H.valid(d))
print("Passed",checks,"bench actions with",#H.slots,"padded tray slots")
""")
for m in vm.globals().models:
    tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+m+'.dae')
    assert tree.find('.//{*}triangles') is not None,m
print("Validated",len(list(vm.globals().models)),"referenced DAEs")
