"""Restart a Lua VM at each saved wheel-swap checkpoint. No BeamNG or live saves."""
from pathlib import Path
import json

# Keep the same game math and clock as the other delivery tests, but discard
# the complete VM, all transient hand state and all vehicle/lift state each time.
fixture = Path("tests/delivery170.py").read_text().split("local A,B,P,D,C=")[0].rsplit("vm.execute", 1)[0]
source = Path("mod/lua/ge/extensions/shadetree")
extensions = {name: (source / (name + ".lua")).read_text(encoding="utf8")
              for name in ("service", "undercar", "running600", "chassis")}
sessions = 0
setup = """
A,B,D,C,U,R,L=shadetree_assembly,shadetree_bay1000,shadetree_delivery170,shadetree_clock600,
 shadetree_undercar,shadetree_running600,shadetree_chassis
if not d then
 d=A.new()
 d.business={cash=2000,economy=true,journal={},time600={minute=1000,pace=1}}
 d.service={stage='vehicle'}
 U.ensure(d);B.bag120(d);R.ensure(d)
end
c=d.business.car500
function valid() assert(B.valid(d) and D.valid(d) and U.valid(d) and R.valid(d)) end
valid()
local vector=vec3
function vec3(x,y,z)
 if type(x)=='table' then return vector(x.x,x.y,x.z) end
 return vector(x,y,z)
end
S={loft130=true,data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),
   rot=Q,pos={},underTargets={},rear1000=true,id=17}
-- Use the actual lift/tick code with a stationary fake car and no BeamNG API.
local vehicle={pos=vec3(0,0,0)}
function vehicle:getVelocity() return vec3(0,0,0) end
function vehicle:getPosition() return self.pos end
function vehicle:getDirectionVector() return vec3(0,1,0) end
function vehicle:getDirectionVectorUp() return vec3(0,0,1) end
function vehicle:setClusterPosRelRot(id,x,y,z) self.pos=vec3(x,y,z) end
function vehicle:queueLuaCommand(cmd) end
scenetree={findObjectById=function(i) assert(i==17);return vehicle end}
core_environment={getGravity=function() return -9.81 end}
function Q:inversed() return Q end
function quatFromDir() return Q end
function quatFromEuler() return Q end
function act(k,n)
 if k=='post' then look(vec3(3,3,1)) end
 local ok,why=U.use(S,k,n);assert(ok,tostring(k)..' '..tostring(why))
 if S.lifting then
  for i=1,100 do L.tick(S,.05);if not S.lifting then break end end
  assert(not S.lifting)
 end
end
function refuse(k,expected)
 local ok,why=U.use(S,k,0)
 assert(not ok and why:find(expected,1,true),tostring(k)..' '..tostring(why))
 assert(not S.lifting)
end
function lift()
 assert(not S.under and not S.grip10)
 assert(U.toggle(S))
 assert(not S.under.hand and not S.under.looseWheel and not S.under.stands and not S.under.lift)
 act('jack')
 assert(S.raise==.33)
 -- Loose nuts lower and drive badly. Only a wheel that would fall off holds the jack.
 assert(U.fault(d) or not U.blocked(d))
 local problem=U.blocked(d)
 if problem then refuse('jack',problem);assert(S.raise==.33) end
 act('stands')
 if problem then
  refuse('stands',problem);refuse('jack','Retract')
  assert(S.under.stands and S.raise==.33)
 end
end
function lower()
 assert(not U.fault(d))
 act('stands');act('jack')
 assert(not S.liftBase and not S.under.lift and S.raise==0)
 assert(U.toggle(S) and not S.under)
end
function loose()
 local n,best=0
 for _,v in pairs(d.bay1000.items) do
  if v.wheel2302=='rear5' then
   n=n+1
   if not best or v.z>best.z then best=v end
  end
 end
 return n,best
end
function sight()
 local n,v=loose()
 assert(v);look(vec3(v.x,v.y,v.z+v.h*.5))
 return v
end
function pickup()
 local v=sight()
 local k=U.target(S,eye,f);assert(k and k:find('pickup_')==1)
 act(k);assert(S.grip10 and not S.under.hand)
 assert(d.bay1000.items[S.grip10]==v)
end
function takeoff(i,sku)
 for id,v in pairs(d.bay1000.items) do
  if v.wheel2302==sku and v.from340==i then
   look(vec3(v.x,v.y,v.z+v.h*.5))
   assert(U.target(S,eye,f)=='pickup_'..id,'takeoff hidden on reload')
   act('pickup_'..id);assert(S.grip10==id);return
  end
 end
 error('missing takeoff')
end
function fit(i)
 local p=vec3(0,0,1)
 S.underTargets={['wheel'..i]=p};look(p)
 assert(B.act(S,'use',0,function()end) and not S.grip10)
 S.underTargets={}
end
function rack(n)
 if c.staged.rear~=n then act('rack_rear',1) end
 assert(c.staged.rear==n)
end
function turn(k,n)
 local t=shadetree_tools1000
 assert(t.select(d,"combo","3/4"))
 for tick=1,(n<0 and 6 or 4) do act(k,n) end
 if n>0 then
  assert(t.select(d,"torque","3/4",110))
  act(k,n)
 end
end
function lugs(i,delta)
 for _,j in ipairs({1,3,5,2,4}) do turn('lug'..i..'_'..j,delta) end
end
D.update(S);valid()
"""

def checkpoint(saved, actions):
    global sessions
    sessions += 1
    env = {}
    exec(fixture, env)
    vm = env["vm"]
    for name, script in extensions.items():
        vm.globals()["shadetree_" + name] = vm.execute(script)
    if saved:
        vm.globals().d = vm.table_from(json.loads(saved), recursive=True)
    try:
        vm.execute(setup)
        vm.execute(actions)
        vm.execute("valid()")
    except Exception:
        print("Checkpoint", sessions, actions)
        raise
    return json.dumps(env["plain"](vm.globals().d), allow_nan=False)

# Order, interrupt before ETA, and quit with the first loose wheel in hand.
save = checkpoint(None, """
assert(R.buy(d,11,2))
assert(shadetree_tools1000.select(d,'combo','3/4'))
assert(d.business.cash==1280 and #d.delivery170.orders==1)
c.wear[3],c.wear[4]=8,17
""")
save = checkpoint(save, """
assert(loose()==0 and #d.delivery170.orders==1)
assert(C.skip(d,40/60));assert(D.update(S));assert(loose()==2)
sight();assert(B.act(S,'use',0,function() end) and S.grip10)
""")
save = checkpoint(save, """
assert(not S.grip10 and loose()==2 and #d.delivery170.orders==0)
sight();assert(B.act(S,'use',0,function() end))
look(vec3(-2,-2,0));assert(B.act(S,'use',0,function() end))
assert(not S.grip10)
""")
for side in (3, 4):
    other = 1 if side == 3 else 5
    save = checkpoint(save, f"""
lift()
assert(c.wheels[{side}]==1 and c.lugs[{side}]==5 and c.wheels[3]=={other})
rack(5);refuse('rack_rear','Pick up')
assert(shadetree_tools1000.select(d,"combo","3/4"))
act('lug{side}_1',-1);assert(c.lugs[{side}]==5)
act('lug{side}_1',-1);assert(c.lug340.lug{side}_1==2)
""")
    save = checkpoint(save, f"""
lift();assert(c.mask[{side}]==30 and c.lugs[{side}]==4)
assert(c.lug340.lug{side}_1==2)
for i=1,4 do act('lug{side}_1',-1) end
assert(not c.lug340)
for i=2,5 do turn('lug{side}_'..i,-1) end
""")
    save = checkpoint(save, f"""
lift();assert(c.lugs[{side}]==0 and c.wheels[{side}]==1)
act('wheel{side}');assert(c.staged.rear==1 and c.wheels[{side}]==0)
""")
    save = checkpoint(save, f"""
lift();assert(c.wheels[{side}]==0 and loose()=={5-side})
refuse('rack_rear','Pick up');takeoff({side},'rear1')
""")
    # After quitting with a loose wheel, recover the same original. Branch the
    # first missing-wheel checkpoint to prove a full rollback remains possible.
    if side == 3:
        checkpoint(save, """
c.postLift=true;assert(U.toggle(S))
act('post');act('post');assert(S.raise==0 and c.wheels[3]==0,"lowers onto blocks")
S.under=nil;assert(U.blocked(d):find('wheel missing'),"cannot drive off the blocks")
assert(U.toggle(S));act('post')
takeoff(3,'rear1');fit(3)
lugs(3,1);act('post');assert(not S.liftBase and S.raise==0)
""")
        rollback = checkpoint(save, """
lift();takeoff(3,'rear1');fit(3);lugs(3,1);lower()
""")
        checkpoint(rollback, """
assert(not U.fault(d) and c.wheels[3]==1 and c.wheels[4]==1 and loose()==2)
assert(d.business.cash==1280)
""")
    save = checkpoint(save, """
lift();refuse('rack_rear','Pick up')
pickup()
""")
    save = checkpoint(save, f"""
lift();assert(loose()=={5-side});rack(5);refuse('rack_rear','Pick up')
pickup();fit({side})
assert(c.wheels[{side}]==5 and c.mask[{side}]==0 and loose()=={4-side})
""")
    save = checkpoint(save, f"""
lift();assert(c.lugs[{side}]==0 and c.wheels[{side}]==5)
turn('lug{side}_2',1);turn('lug{side}_5',1)
""")
    save = checkpoint(save, f"""
lift();assert(c.mask[{side}]==18 and c.lugs[{side}]==2)
for _,j in ipairs({{1,3,4}}) do turn('lug{side}_'..j,1) end
""")
    if side == 3:
        save = checkpoint(save, """
assert(U.fault(d):find('match'));lift()
""")

save = checkpoint(save, """
lift();assert(loose()==0 and c.lugs[3]==5 and c.lugs[4]==5)
rack(5);refuse('rack_rear','Already fitted');lower()
""")
# Both originals remain usable after the completed conversion.
for side in (4, 3):
    save = checkpoint(save, f"""
lift();lugs({side},-1);act('wheel{side}');assert(S.grip10)
look(vec3(-2.7,{side}-4.5,0))
assert(B.act(S,'use',0,function()end) and not S.grip10)
takeoff({side},'rear1');fit({side});lugs({side},1)
""")
checkpoint(save, """
lift();assert(c.wheels[3]==1 and c.wheels[4]==1 and not U.fault(d))
assert(d.business.cash==1280 and loose()==2 and #d.delivery170.orders==0)
assert(c.wear[3]==8 and c.wear[4]==17)
rack(1);refuse('rack_rear','Already fitted')
rack(5);refuse('rack_rear','Pick up')
lower()
""")
print(f"PASS {sessions} fresh Lua sessions. Delivery, both hand paths, lug masks, jack and post lowering guards, mixed axle, rollback and both originals refitted.")
