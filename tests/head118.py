"""A pulled head comes off in the hands wherever it is grabbed, and lifts off the bench cradle again."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
package.path="mod/lua/common/?.lua;"..package.path
package.preload.ffi=function()return false end
dofile("C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive/lua/common/mathlib.lua")
function castRayStatic()return 3 end
ColorF=function(...)return {...} end;ColorI=ColorF;color=function()return 0 end
debugDrawer=setmetatable({},{__index=function()return function()end end})
gameplay_walk={isWalking=function()return true end}
core_camera={getPosition=function()return eye end,getForward=function()return f end}
scenetree={findObjectById=function()return {setScale=function()end,delete=function()end} end}
shadetree_workshop={hint=function()end}
""")
for name in 'bounds1000 top bottom fleet accessories assembly service surgery shortblock spark systems maintenance direct1000 health motor700 heads1000 pistons1000 fixtures1000 handling carry1000 tools1000 loose1000 loft130 shop bundle1000 bay1000'.split():
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'),name=name)
vm.execute(r"""
local A,D,B,F,H,HD=shadetree_assembly,shadetree_direct1000,shadetree_shortblock,shadetree_fixtures1000,shadetree_heads1000,shadetree_handling
local C,Bay=shadetree_carry1000,shadetree_bay1000
local function new(stage)
 local d=A.new();d.service.stage=stage
 for i=1,8 do assert(A.sparkAction(d,"wire"..i,0)) end
 for i=1,16 do d.service.rockers[i]=false;d.service.rods[i]=false;d.service.torque[i]=0;d.top.bolt[i]=0 end
 d.service.covers={false,false};d.top.exhaust={false,false}
 d.loc.iron,d.loc.dual,d.loc.oldL,d.loc.oldR=-2,-2,-2,-2
 d.bay1000={items={},equipped={},stops120={}}
 local S={data=d,objects={},pos={},rot=quatFromEuler(0,0,0),centre=vec3(0,0,0),bench=vec3(20,1,.9),mount=vec3(0,1.22,.98),
  loft130=true,rear1000=true,equipment901=false,transfer=stage=="stand" and {stage="stand"} or nil}
 return d,S
end
local at
local function frame(S)
 at={}
 local function spawn(k)S.objects[k]=k end
 local function move(k,p) at[k]=p end
 local q=S.rot
 D.prepare(S);shadetree_service.position(S,spawn,move,q);shadetree_surgery.position(S,spawn,move,q);B.position(S,spawn,move,q);D.finish(S)
 F.position(S,spawn,move);HD.position(S,spawn,move)
end
local function shown(k) return at[k] and at[k].z>0 end
local function aimAt(e,p) eye=e;f=(p-e):normalized() end
local none=function()end

-- A crossed lead blocks the head carrying its destination, not its source.
for b=1,2 do
 local d,S=new("vehicle")
 local j=(b-1)*4
 local other=b==1 and 8 or 1
 d.spark.wires[other]=j+1
 local ok,msg=shadetree_top.act(d,"head"..b,0)
 assert(not ok and msg:find("lead "..other.." from plug "..(j+1)),msg)
 d.spark.wires[other]=0
 d.spark.seat={3,3,3,3,3,3,3,3}
 d.spark.seat[j+1],d.spark.seat[j+2],d.spark.seat[j+3]=0,2,0
 d.spark.plugs[j+3]=false
 assert(shadetree_top.act(d,"head"..b,0))
 local head=d.heads1000["bench"..b]
 assert(table.concat(head.seats140,",")=="0,2,-1,3")
 frame(S)
 for i=1,4 do
  assert(not d.spark.plugs[j+i])
  assert((not not shown("fx_head"..b.."Plug"..i))==(i~=3))
  assert((not not shown("fx_head"..b.."Tip"..i))==(i~=3))
 end
 assert(shadetree_top.act(d,"head"..b,0))
 assert(d.spark.plugs[j+1] and d.spark.seat[j+1]==0 and d.spark.seat[j+2]==2 and not d.spark.plugs[j+3])
 frame(S)
 assert(not shown("fx_head"..b.."Plug1"))
end

for _,stage in ipairs({"stand","vehicle"}) do
 for b=1,2 do
  local d,S=new(stage);frame(S)
  local dmg=shadetree_health.new(d).damage
  dmg[32+(b-1)*4+2]=71
  local s=b==1 and -1 or 1
  local tries,hands=0,0
  -- All along the casting, not only its centre mark.
  for y=-.24,.241,.06 do
   local p=S.surgeryTargets["head"..b]+vec3(0,y,0)
   aimAt(p+vec3(s*.35,0,.85),p)
   local h=D.pick(S,eye,f)
   if h and h.id=="head"..b then
    tries=tries+1
    local ok,msg=Bay.act(S,"use",0,none)
    assert(ok and S.carry and S.carry.kind==2 and S.carry.refit and S.carry.n==b,stage.." "..b.." "..y.." "..tostring(msg))
    hands=hands+1
    frame(S);assert(not shown("fx_head1") and not shown("fx_head2"),"a second head on the bench")
    -- Refit for the next grab.
    S.surgery=true;frame(S);aimAt(p+vec3(s*.35,0,.85),S.surgeryTargets["head"..b])
    ok,msg=HD.act(S,eye,f,0);S.surgery=false
    assert(ok and not S.carry and d.top.head[b]>0,tostring(msg))
    for i=b*8-7,b*8 do d.top.bolt[i]=0 end
    assert(d.health.damage[32+(b-1)*4+2]==71,"wear left behind")
    frame(S)
   end
  end
  assert(tries>=3 and hands==tries,stage.." bank "..b.." "..tries)
 end
end

-- Both heads on the bench. Lift each, set it back, lift again and put it on the floor.
local d,S=new("vehicle")
local dmg=shadetree_health.new(d).damage;dmg[34]=11;dmg[38]=88
for b=1,2 do assert(shadetree_health.beforePart(d,"head"..b));local t=shadetree_health.beforePart(d,"head"..b);assert(shadetree_top.act(d,"head"..b,0));shadetree_health.afterPart(d,t) end
frame(S);assert(shown("fx_head1") and shown("fx_head2"))
local sku=H.sku(d,1);assert(d.top.stock[sku]==2)
local function wear(slot) for _,r in ipairs(d.health.shelf["head"..sku]) do if r.at==slot then return r.v end end end
local first=wear(1)
for b=1,2 do
 local seen=wear(b)
 local box=S.cradles118[b]
 -- Low on the end of the casting, clear of valves and springs.
 local p=box.origin+vec3(-.29,b==1 and -.09 or .09,-.02)
 aimAt(p+vec3(-.7,b==1 and -.6 or .6,.35),p)
 local t=F.target(S,eye,f);assert(t and t.id=="head"..b and t.label:find("Pick up"),b.." "..tostring(t and t.id))
 for turn=1,3 do
  local ok,msg=F.act(S,F.target(S,eye,f),0);assert(ok and S.carry.n==b,msg)
  assert(wear(2)==seen,"picked up the other head")
  frame(S);assert(not shown("fx_head"..b) and shown("fx_head"..(3-b)),"cradles while carrying "..b)
  assert(F.cradle118(S,eye,f)==b)
  assert(Bay.act(S,"use",0,none) and not S.carry);frame(S)
  assert(shown("fx_head1") and shown("fx_head2") and wear(b)==seen and d.top.stock[sku]==2)
 end
end
assert(HD.liftHead118(S,1));frame(S)
local ok,why=HD.cradle118(S,2);assert(not ok and why:find("front"))
local rec=assert(C.stow(S));assert(rec.n==1 and rec.wear[1].v==first or rec.wear[1].v[2]==first[2])
frame(S);assert(not shown("fx_head1") and d.top.stock[sku]==1)
assert(C.take(S,rec) and S.carry.n==1)
S.carry=nil
-- A half stripped head stays put. Valves would fall out.
d,S=new("vehicle");d.heads1000={}
assert(shadetree_top.act(d,"head1",0));assert(H.turn(d,1,3,"spring"))
ok,why=HD.liftHead118(S,1);assert(not ok and why:find("loose valves"))
""")
print("PASS heads pulled into the hands from anywhere on the casting, cradle round trips, wear and stock follow the head")
