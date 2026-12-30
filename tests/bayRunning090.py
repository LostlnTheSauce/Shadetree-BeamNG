"""0.90 live customer corners via the walk-up target and service APIs.
Mock only the GE car, cabinet, game clock and support contact. Use real
ticket logic, tools, part identities, fitment, condition and reload path.
"""
from pathlib import Path
import json
from lupa.lua51 import lua_type
fixture=Path("tests/bayservice290.py").read_text(encoding="utf8")
exec(fixture.split('vm.execute("""')[0])
def plain(v):
    if lua_type(v)!="table":
        return v
    return [plain(v[i]) for i in range(1,len(v)+1)] if len(v) else {k:plain(t) for k,t in v.items()}
vm.globals().reload_save=lambda v:vm.table_from(json.loads(json.dumps(plain(v))),recursive=True)
for name in 'loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000 parts120 delivery170 speedshop340'.split():
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
for tpl in [1,5,7,-7,8,9,15,19,20,21,22,23,24,25,26]:
    vm.globals().template=abs(tpl)
    vm.globals().skipHidden=tpl<0
    vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local T=shadetree_tools1000
local W=shadetree_bay1000
local F=dofile('mod/lua/common/stgFreight090.lua')
local R=B.running090
local gear=shadetree_running600
local auto=shadetree_undercar.automatic060
S.bench=vec3(1,-2,.9)
S.pos={}
W.bag120(d)
gear.ensure(d)
gear.bench080.register(shadetree_bounds1000)
local raised=false
shadetree_chassis.jack350={customerBusy=function() return raised end,valid=function() return true end,customerSupported=function(_,i) return raised==i end}
local hubs={vec3(-.74,20.6,.36),vec3(.74,20.6,.36),vec3(-.74,17.7,.36),vec3(.74,17.7,.36)}
shadetree_chassis.hubs=function(z)
 if z.id==1 then return {} end
 return hubs
end
b.cash=2000
B.rows(d,1)
local c=b.service600
c.offers[1]={n=c.offers[1].n,t=os.time(),cust=skipHidden and 2 or 1,tpl=template}
assert(B.buy(d,2,1))
tick()
assert(S.job and S.job.physical090 and S.job.ticket==c.job.n)
local sides={"FL","FR","RL","RR"}
local money=b.cash
local function restore()
 assert(B.valid(d) and W.valid(d))
 d.bay1000=reload_save(d.bay1000)
 b.service600=reload_save(b.service600);c=b.service600
 assert(B.valid(d) and W.valid(d))
 tick()
end
local function visit(i,kind,n,expect)
 tick()
 local hit
 for _,h in ipairs(S.targetsRunning090) do
  if h.i==i and h.kind==kind and h.n==n then hit=h;break end
 end
 assert(hit,kind.." not projected "..(n or ""))
 local e,f=look(hit.p)
 assert(C.walkup240(S,e,f)==hit.key,"unreachable "..kind)
 local pick=S.hitRunning090
 assert(pick and pick.kind==kind and pick.n==n,"bad pick "..kind.." "..tostring(n).." got "..tostring(pick and pick.kind))
 C.draw(S,0)
 assert(hint and #hint>0)
 return e,f
end
local function touch(i,kind,n,delta,expected)
 local e,f=visit(i,kind,n)
 S.coach={physical=true}
 local ok,msg=C.act(S,e,f,delta or 0)
 S.coach=nil
 assert(ok==(expected~=false),kind.." "..tostring(msg).." tpl "..template)
 return msg
end
local function down()
 local id=assert(S.grip10,"nothing held")
 S.grip10=nil
 return id
end
local function fit(i,id,expected)
 tick()
 local v=assert(d.bay1000.items[id],id)
 S.grip10=id
 local e,f=look(hubs[i])
 local ok,msg=auto.bay(S,e,f,"use",0)
 assert(ok==(expected~=false),tostring(v.label).." "..tostring(msg))
 assert((S.grip10==nil)==ok)
 if not ok then S.grip10=nil end
 if ok and v.part090 and (v.part090.kind=="pad" or v.part090.kind=="shoe") then
  local seat=assert(c.job.running090[sides[i]].friction)
  restore()
  if i<=2 then touch(i,"caliper",nil,0,false) else touch(i,"cup",1,0,false) end
  touch(i,v.part090.kind,3-seat)
 end
 return msg
end
local function bolt(i,k,n,up)
 local spec=T.spec("under",k=="lug" and "lug"..i.."_"..n or k..i)
 if up then
  assert(T.select(d,"torque",spec.size,spec.torque))
  for z=1,3 do touch(i,k,n,1) end
 else
  assert(T.select(d,"combo",spec.size))
  for z=1,6 do touch(i,k,n,-1) end
 end
end
local function spare(i,k,w)
 local v=gear.item090(k,i,1)
 F.record(d,v,k,i,w)
 local id=W.key170(d.bay1000)
 d.bay1000.items[id]=v
 return id
end
local function remove(i,k)
 if k=="shoe" or k=="pad" then
  touch(i,k,1)
  assert(not S.grip10)
  restore()
  touch(i,k,2)
 else touch(i,k) end
end
local function swap(i,k)
 remove(i,k)
 local id=down()
 local v=d.bay1000.items[id]
 assert(v.part090 and v.part090.owner==c.job.n)
 local serial=v.part090.serial
 restore()
 fit(i,id)
 remove(i,k)
 local keep=down()
 assert(d.bay1000.items[keep].part090.serial==serial)
 local wrong=spare(i,i>2 and (k=="drum" and "shoe" or "drum") or (k=="pad" and "disc" or "pad"),0)
 fit(i,wrong,false)
 assert(d.bay1000.items[wrong])
 fit(i,spare(i,k,38))
 restore()
end
if skipHidden then
 for _,row in ipairs(B.rows(d,1)) do assert(row.action~="Request approval") end
 local ok,msg=B.touch30(d,"shockFL",0,nil,S)
 assert(ok and msg:find("Work > Call",1,true),msg)
 for i,row in ipairs(B.rows(d,1)) do
  if row.action=="Request approval" then assert(B.buy(d,i,1));break end
 end
 assert(c.job.approved093==false)
 restore()
end
local used={}
for _,r in ipairs(S.job.faults) do
 local i=({FL=1,FR=2,RL=3,RR=4})[r.id:sub(-2)]
 if i and not used[i] then
  used[i]=true
  local s=sides[i]
  touch(i,"wheel")
  local cap=down()
  fit(i%2==1 and i+1 or i-1,cap,false)
  assert(not R.closed(c.job))
  assert(not B.touch30(d,"bayStart",0,nil,S))
  restore()
  assert(T.select(d,"combo","3/8"))
  touch(i,"lug",1,-1,false)
  for _,n in ipairs({4,1,3,2,5}) do
   bolt(i,"lug",n,false)
   restore()
  end
  raised=false
  touch(i,"wheel",nil,0,false)
  raised=i
  touch(i,"wheel");local wheel=down()
  restore()
  for _,fault in ipairs(S.job.faults) do
   if fault.id:sub(-2)==s and not (fault.hidden and skipHidden) then
    local key=fault.id:sub(1,-3)
    if key=="brake" and i>2 then
     touch(i,"drum");local old=down()
     touch(i,"shoe",1,0,false)
     for n=1,3 do touch(i,"springs",n) end
     touch(i,"cup",2)
     touch(i,"shoe",1,0,false)
     restore()
     touch(i,"cup",1)
     swap(i,"shoe")
     for n=1,2 do touch(i,"cup",n) end
     for n=1,3 do touch(i,"springs",n) end
     touch(i,"adjust",nil,1)
     restore()
     fit(i,old,false)
     touch(i,"adjust",nil,1)
     fit(i,old)
     assert(not R.fixed(c.job,fault.id))
     touch(i,"drum");down()
     fit(i,spare(i,"drum",12))
    elseif key=="damp" or key=="shock" then
     local k=i<=2 and "shock" or "rearShock"
     bolt(i,k,2,false)
     touch(i,k,nil,0,false)
     bolt(i,k,1,false)
     swap(i,k)
     bolt(i,k,1,true);bolt(i,k,2,true)
    else
     bolt(i,"caliper",2,false)
     bolt(i,"caliper",1,false)
     touch(i,"caliper")
     restore()
     fit(i,wheel,false)
     if key=="roll" then
      bolt(i,"union",1,false)
      swap(i,"caliper")
      bolt(i,"union",1,true)
      touch(i,"bleed",nil,-1,false)
      assert(T.select(d,"combo","3/8"))
      touch(i,"bleed",nil,-1)
      touch(i,"bleed")
      touch(i,"bleed",nil,1)
      assert(c.job.running090[s].bleed)
      touch(i,"bleed",nil,-1)
      touch(i,"bleed")
      restore()
      touch(i,"bleed")
      touch(i,"bleed")
      touch(i,"bleed",nil,1)
     else
      remove(i,"pad");local pads=down()
      touch(i,"disc");local disc=down()
      if key=="play" then
       bolt(i,"hub",1,false)
       if template==20 or template==26 then
        touch(i,"hub")
        local id=assert(S.grip10)
        local r=d.vehicle600.running
        local pressed,wear=r.pressed[i],r.wear["hub"..i..":1"]
        local e,f=look(S.centre+S.rot*vec3(6.67,-1.95,.954))
        local function press(delta)
         return auto.bay(S,e,f,delta==0 and "use" or "scroll",delta)
        end
        -- A previously serviced hub can wear out and be pressed again.
        assert(d.bay1000.items[id].part090.wear>=65)
        d.bay1000.items[id].part090.pressed=true
        assert(press(0));assert(not press(1))
        local kit=W.item120("r80bearing","Kit")
        kit.corner080=1;kit.invoice090=24
        S.grip10=W.key170(d.bay1000);d.bay1000.items[S.grip10]=kit
        assert(press(0));assert(press(1));restore()
        assert(gear.bench080.valid(d))
        assert(not press(0));assert(press(1));assert(press(0))
        assert(S.grip10==id and d.bay1000.items[id].part090.wear==0)
        assert(not press(0),"fresh hub took a second kit")
        assert(r.pressed[i]==pressed and r.wear["hub"..i..":1"]==wear)
        fit(i,id)
        assert(R.allowance(c.job,fault.id,77)==24/77)
       else swap(i,"hub") end
       fit(i,disc,false)
       bolt(i,"hub",1,true)
      elseif key=="brake" then
       local used=template==7 and 60 or 0
       disc=spare(i,"disc",used)
       pads=spare(i,"pad",used)
      end
      fit(i,disc);fit(i,pads)
     end
     touch(i,"caliper")
     bolt(i,"caliper",1,true);bolt(i,"caliper",2,true)
    end
    assert(R.fixed(c.job,fault.id),"unfixed "..fault.id)
    if key=="brake" and i<=2 then
     local w=template==7 and 60 or 0
     local a,h=R.values(c.job,fault.id)
     assert(a==w and h==w and R.allowance(c.job,fault.id,72)==0)
     local slot=c.job.running090[sides[i]]
     slot.parts.pad.part090.invoice090=21
     assert(R.allowance(c.job,fault.id,72)==(21*(100-w)/100)/72)
     slot.parts.disc.part090.invoice090=51
     assert(math.abs(R.allowance(c.job,fault.id,72)-(1-w/100))<.00001)
    end
   end
  end
  fit(i,wheel)
  for _,n in ipairs({1,3,5,2,4}) do bolt(i,"lug",n,true) end
  fit(i,cap)
  assert(R.closed(c.job))
  restore()
 end
end
assert(money==b.cash,"wheel charged directly")
if template~=8 then
 assert(S.job.test and S.job.recheck,"cannot recheck "..template)
 for i=1,3 do
  local target=S.job.recheck
  if not target then break end
  local _,e,f=prompt(target)
  assert(not S.hitRunning090)
  if target:match("^shock") or target:match("^damp") then
   raised=1
   assert(not B.touch30(d,target,0,nil,S) and not c.job.proof)
   raised=false
  end
  assert(B.touch30(d,target,0,nil,S))
  restore()
  if template==1 and i==1 then assert(not S.job.ready and not B.buy(d,2,1)) end
 end
 assert(S.job.ready,"recheck "..tostring(S.job.recheck).." proof "..tostring(c.job.proof).." last "..tostring(c.job.last).." ready "..tostring(S.job.ready))
end
if skipHidden then
 raised=false
 tick()
 assert(B.buy(d,2,1))
 assert(c.cars093.c2.deferred==16 and B.valid(d))
 assert(c.cars093.c2.running090.FL.wear.shock>=65)
 print("PASS T7 deferred damper returns with verified brake and persistent wear")
end
if template==22 then
 -- Keep the actual worn hub, then rebuild it independently of the project car.
 raised=false
 tick()
 local bin=dofile("mod/lua/common/stgBin100.lua")
 local id,tag
 for key,v in pairs(d.bay1000.items) do
  if v.part090 and v.part090.owner and v.part090.kind=="hub" then
   assert(not bin.value(d,v))
   id,tag=key,v.part090.serial
  end
 end
 assert(id and B.buy(d,2,1))
 restore()
 local v=d.bay1000.items[id]
 assert(v.part090.serial==tag and v.part090.wear>=65 and bin.value(d,v)==5)
 assert(v.run500=="hub2" and v.drive240=="run_hub1")
 local r=d.vehicle600.running
 local prior=r.pressed[2]
 local e,f=look(S.centre+S.rot*vec3(6.67,-1.95,.954))
 local function press(delta) return auto.bay(S,e,f,delta==0 and "use" or "scroll",delta) end
 S.grip10=id
 assert(press(0));assert(not press(1))
 local kit=W.item120("r80bearing","Kit")
 kit.corner080=1;kit.invoice090=24
 S.grip10=W.key170(d.bay1000);d.bay1000.items[S.grip10]=kit
 assert(press(0));assert(press(1));restore()
 assert(gear.bench080.valid(d))
 assert(press(1));assert(press(0))
 v=d.bay1000.items[id]
 assert(v.part090.pressed and v.part090.serial==tag and v.part090.wear==0)
 assert(r.pressed[2]==prior and not press(0))
 print("PASS retained hub, kit, press, partial save and independent wear")
end
if template==1 then
 local U=shadetree_undercar
 d.vehicle600.bare=nil
 d.vehicle600.running=gear.new(false)
 d.business.car500=U.new()
 local car=U.ensure(d)
 S.under={lift="post"}
 local function update()
  U.position(S,function(k) S.objects[k]=true end,function() end,S.rot)
 end
 for i,s in ipairs(sides) do
  update()
  local k="cap090"..i
  local e,f=look(assert(S.underTargets[k],k.." "..tostring(car.wheels[i]).."/"..tostring(car.lugs[i]).." "..tostring(S.id)))
  assert(U.target(S,e,f)==k)
  assert(not S.underTargets["lug"..i.."_1"])
  assert(U.act(S,e,f,0))
  local cap=assert(S.grip10)
  assert(car.capOff090[s] and d.bay1000.items[cap].trim090.kind=="cap")
  restore();update()
  assert(not S.underTargets[k] and S.underTargets["lug"..i.."_1"])
  e,f=look(S.underTargets["wheel"..i])
  assert(auto.bay(S,e,f,"use",0))
  assert(not S.grip10 and not car.capOff090)
 end
 for i,s in ipairs(sides) do
  local front=i<=2
  local r=gear.ensure(d)
  car.wheels[i]=0;car.mask[i]=0;car.lugs[i]=0
  update()
  local slot="run_"..(front and "shock" or "rearShock")..i
  local a,b=S.underTargets[slot.."_1"],S.underTargets[slot.."_2"]
  assert(a and b and S.spans142,slot.." missing mounts")
  local mid=a*.32+b*.68+vec3(0,.01,0)
  local eye=mid+vec3(0,.7,.13)
  local pick=U.target(S,eye,(mid-eye):normalized())
  assert(pick==slot,slot.." side aim hit "..tostring(pick))
  assert(gear.caption142(slot.."_2"):find("upper bolt"))
  local function project(k,delta,expected)
   update()
   local id="run_"..k
   local e,f=look(assert(S.underTargets[id],"missing target "..id))
   assert(U.target(S,e,f)==id,id.." aim got "..tostring(U.target(S,e,f)))
   assert(gear.label(S,id),"no label "..id)
   local ok,msg=U.act(S,e,f,delta or 0)
   assert(ok==(expected~=false),id.." "..tostring(msg).." "..tostring(S.under.message))
   assert(gear.valid(d),"invalid after "..id)
  end
  local function refit(id,expected)
   S.grip10=id
   update()
   local v=assert(d.bay1000.items[id])
   local e,f=look(assert(S.underTargets["run_"..v.run500],v.run500))
   local ok,msg=gear.grip500(S,e,f,v,true)
   assert(ok==(expected~=false),v.run500.." "..tostring(msg))
   assert((S.grip10==nil)==ok)
   if not ok then S.grip10=nil end
   assert(gear.valid(d))
  end
  local function guide(n,up)
   local spec=T.spec("under","caliper"..i)
   assert(T.select(d,up and "torque" or "combo",spec.size,up and spec.torque or nil))
   for j=1,up and 3 or 6 do project("caliper"..i.."_"..n,up and 1 or -1) end
  end
  local drum
  if front then
   guide(1,false);guide(2,false)
  else
   project("drum"..i)
   drum=down()
   project("fshoe"..i.."1",0,false)
   for n=1,3 do project("fsprings"..i..n) end
   for n=1,2 do project("fcup"..i..n) end
  end
  local kind=front and "pad" or "shoe"
  project("f"..kind..i.."1")
  assert(gear.fault(d) and not S.grip10)
  r.friction090=reload_save(r.friction090);assert(gear.valid(d))
  project("f"..kind..i.."2")
  local pair=down()
  assert(d.bay1000.items[pair].part090.kind==kind)
  refit(pair)
  assert(gear.fault(d))
  if front then project("caliper"..i.."_1",1,false) else project("fcup"..i.."2",0,false) end
  project("f"..kind..i.."2")
  if front then
   guide(1,true);guide(2,true)
  else
   for n=1,2 do project("fcup"..i..n) end
   for n=1,3 do project("fsprings"..i..n) end
   project("fadjust"..i.."1",1)
   refit(drum,false)
   project("fadjust"..i.."1",1)
   refit(drum)
  end
  assert(not gear.fault(d),gear.fault(d))
  car.wheels[i]=1;car.mask[i]=31;car.lugs[i]=5
 end
 print("PASS four project corners, paired friction and saved hardware")
 S.under=nil
 print("PASS player caps and lug targets")
end
print("Template",template,"physical running gear OK")
""")

