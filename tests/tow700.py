"""Exercise the tow yard offline: legacy saves, stationary spawns, manual coupling, ownership-checked cleanup and the confirmed flatbed."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
source=Path('mod/lua/ge/extensions/shadetree/tow700.lua').read_text(encoding='utf-8-sig')
vm.globals()['tow_source']=source
for name in ('business','tow700'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local T,B=shadetree_tow700,shadetree_business
local world,spawned,teleports,trailers={},{},{},{}
local player,nextId=1,100
local Car={};Car.__index=Car
function Car:getID() return self.id end
function Car:getField(k,def) if k=="name" then return self.name or def end return def end
function Car:getJBeamFilename() return self.model end
function Car:getPosition() return self.pos end
function Car:getVelocity() return self.vel or vec3(0,0,0) end
function Car:queueLuaCommand(c) self.cmds[#self.cmds+1]=c end
function Car:delete() assert(world[self.id],"deleted twice");assert(self.id~=player,"deleted the player vehicle");world[self.id]=nil end
local function car(id,model,pos,name)
 local c=setmetatable({id=id,model=model,pos=pos,name=name,cmds={}},Car)
 world[id]=c
 return c
end
scenetree={findObjectById=function(id) return world[id] end,
 findObject=function(n) for _,c in pairs(world) do if c.name==n then return c end end end}
be={getPlayerVehicleID=function() return player end}
function activeVehiclesIterator()
 local k
 return function() local c;k,c=next(world,k);return k,c end
end
core_vehicles={spawnNewVehicle=function(model,o)
 nextId=nextId+1
 spawned[#spawned+1]={model=model,o=o}
 return car(nextId,model,o.pos,o.vehicleName)
end}
spawn={safeTeleport=function(v,pos,rot,statics,visible,traffic,centered,reset)
 teleports[#teleports+1]={id=v.id,traffic=traffic,reset=reset}
 v.pos=pos
end}
core_trailerRespawn={getTrailerData=function() return trailers end}
local function row(d,prefix)
 for i,r in ipairs(T.rows(d,1)) do if r.name:sub(1,#prefix)==prefix then return i,r end end
 error("No row "..prefix)
end
local function press(d,prefix,expect)
 local i=row(d,prefix)
 local ok,msg=T.buy(d,i,1)
 assert(ok==(expect~=false),prefix.." "..tostring(msg))
 assert(T.valid(d),"save validation "..prefix)
 return msg
end
local function action(d,prefix) return select(2,row(d,prefix)).action end
-- Legacy saves read cleanly and stay untouched by browsing.
local d={serial=7}
assert(T.valid(d) and T.valid({serial=7,business={cash=0,economy=false}}))
B.ensure(d)
assert(#T.rows(d,1)==6 and d.business.tow700==nil)
assert(#T.rows(d,2)==0 and not T.buy(d,1,2) and not T.buy(d,0,1))
assert(not T.truck(d),"spawned before setup")
assert(#spawned==0)
local project=car(1,"barstow",vec3(500,0,0))
local traffic=car(2,"pickup",vec3(40,0,0),"traffic")
local blocker=car(3,"etk800",vec3(21,-8,0))
local home,rot=vec3(0,0,0),quatFromDir()
local function setup() assert(T.setup(d,1,vec3(20,0,0),vec3(20,-8,0),rot,home)) end
setup()
do
 local outside=quatFromDir()
 local fresh={serial=18}
 assert(T.setup(fresh,1,vec3(20,0,0),vec3(20,-8,0),rot,home,outside))
 local b=B.ensure(fresh);b.cash=1200;b.economy=true;b.careerSlot=10
 for _,meta in ipairs({{story=9,serial=1},{story=10,serial=2},{story=10,serial=1,imported=true}}) do
  T.restore800(fresh,nil,meta)
  assert(not b.tow700 and #spawned==0,"changed another start")
 end
 local meta={story=10,serial=1}
 T.restore800(fresh,{},meta)
 assert(not b.tow700 and #spawned==0)
 assert(T.restore800(fresh,nil,meta))
 assert(b.cash==1200 and b.tow700.truck=="d15" and b.tow700.owned.d15 and not b.tow700.owned.tiltdeck)
 assert(spawned[1].o.rot==outside)
 local out={};T.snapshot800(out)
 assert(out.truck and not out.inTruck and not out.trailer)
 T.restore800(fresh,out,meta);T.restore800(fresh,nil,meta)
 assert(#spawned==1 and action(fresh,"D15")=="Park away")
 press(fresh,"D15")
 T.restore800(fresh,nil,meta)
 T.restore800(fresh,{walking=true},{story=10,serial=2})
 assert(#spawned==1 and action(fresh,"D15")=="Bring out")
 T.restore800(fresh,out,{story=10,serial=2})
 assert(#spawned==2 and b.cash==1200)
 press(fresh,"D15")
 local blocked={serial=19}
 B.ensure(blocked).careerSlot=10
 local obstacle=car(4,"pickup",vec3(20,0,0),"other")
 local ok,msg=T.restore800(blocked,nil,meta)
 assert(ok==false and msg:find("occupied") and #spawned==2 and world[4]==obstacle)
 assert(action(blocked,"D15")=="Bring out")
 world[4]=nil
 spawned={};setup()
 print("PASS From Scratch free D15, first entry, duplicate, imports, parked away, reload and occupied space")
end
-- Free starter, parked stationary at the supplied spot, spawned once.
local truck=assert(T.truck(d))
local o=spawned[1].o
assert(truck.model=="pickup" and truck.name=="STG700_Truck" and o.autoEnterVehicle==false and o.pos.x==20 and o.rot==rot)
assert(truck.cmds[1]:find("parkingbrake") and truck.cmds[1]:find("setIgnitionLevel%(0%)"))
assert(T.truck(d)==truck and #spawned==1)
local s=d.business.tow700
assert(s.owned.d15 and s.truck=="d15" and T.valid(d))
assert(action(d,"D15")=="Park away" and action(d,"D25"):find("Buy"))
-- Paid trailer with an occupied spot.
local b=d.business
b.economy,b.cash=true,100
press(d,"Tilt-deck",false)
assert(not s.owned.tiltdeck and b.cash==100)
b.cash=10000
press(d,"Tilt-deck")
assert(s.owned.tiltdeck and b.cash==6100 and b.journal[1].name=="Bought Tilt-deck trailer")
press(d,"Tilt-deck",false)
assert(world[3] and #spawned==1,"spawned onto an occupied spot")
blocker.pos=vec3(80,0,0)
press(d,"Tilt-deck")
local trailer=world[nextId]
assert(trailer.model=="tiltdeck" and trailer.name=="STG700_Trailer" and spawned[2].o.config=="vehicles/tiltdeck/22ft_standard.pc")
assert(action(d,"Tilt-deck")=="Park away")
-- Coupling is the player's native L. Nothing coupled or occupied is removed.
assert(not T.haulAt(truck.pos))
player=truck.id;trailers[truck.id]={trailerId=trailer.id}
assert(T.haulAt(truck.pos))
assert(not T.haulAt(vec3(90,0,0)))
assert(select(2,row(d,"Tow yard")).spec:find("truck driving   /   trailer coupled"))
assert(press(d,"Tilt-deck",false):find("Uncouple"))
assert(press(d,"D15",false):find("Step out"))
T.clear()
assert(world[truck.id] and world[trailer.id] and world[1] and world[2] and world[3])
-- Leftovers are adopted by name and jbeam after a reset.
player=1;trailers={}
setup()
assert(action(d,"D15")=="Park away")
press(d,"D25",false)
assert(not s.owned.d25 and b.cash==6100)
b.cash=30000
press(d,"D25")
assert(s.owned.d25 and b.cash==15200)
press(d,"D25")
assert(not world[truck.id],"old truck kept")
local heavy=world[nextId]
assert(heavy.model=="pickup" and spawned[#spawned].o.config=="vehicles/pickup/d25_longbed_4wd_A.pc" and s.truck=="d25")
assert(action(d,"D25")=="Park away" and action(d,"D15")=="Bring out")
-- A Lua reload loses the handles; a fresh module still cleans up its own.
local again=loadstring(tow_source)()
again.clear()
assert(not world[heavy.id] and not world[trailer.id],"leftovers not cleaned")
assert(world[1] and world[2] and world[3])
-- An unrelated vehicle that happens to carry the name is never touched.
local impostor=car(4,"barstow",vec3(200,0,0),"STG700_Truck")
setup()
assert(action(d,"D25")=="Bring out")
T.clear()
assert(world[4])
world[4]=nil
-- Paid flatbed: stopped, confirmed, damage kept, traffic left alone.
setup()
project.vel=vec3(3,0,0)
assert(press(d,"Flatbed",false):find("full stop"))
project.vel=nil
b.cash=10
press(d,"Flatbed",false)
b.cash=1000
assert(press(d,"Flatbed"):find("Press again"))
assert(#teleports==0 and b.cash==1000)
press(d,"Tow yard")
assert(press(d,"Flatbed"):find("Press again"),"confirmation outlived another action")
assert(#teleports==0)
press(d,"Flatbed")
assert(#teleports==1 and teleports[1].id==1 and teleports[1].traffic==false and teleports[1].reset==false)
assert(project.pos.x==0 and project.pos.y==0 and b.cash==875 and s.flatbeds==1)
assert(project.cmds[1]:find("parkingbrake") and project.cmds[1]:find("setIgnitionLevel%(0%)"))
assert(action(d,"Flatbed")=="Unavailable")
press(d,"Flatbed",false)
-- BeamNG can publish the position change a frame later.
local orig=spawn.safeTeleport
spawn.safeTeleport=function() end
project.pos=vec3(500,0,0)
press(d,"Flatbed")
press(d,"Flatbed")
assert(T.poll(.5)==nil and s.flatbeds==1 and b.cash==875)
assert(#project.cmds==1,"pending tow must not change the ignition")
project.pos=home
local oldCount=#b.journal
local success,feedback,owner,undo=T.poll(.1)
assert(success and owner==d and s.flatbeds==2 and b.cash==750)
assert(#project.cmds==2 and project.cmds[2]:find("setIgnitionLevel%(0%)"))
undo()
assert(s.flatbeds==1 and b.cash==875 and #b.journal==oldCount)
project.pos=vec3(500,0,0)
press(d,"Flatbed")
press(d,"Flatbed")
project.pos=home
assert(T.poll(.1) and s.flatbeds==2 and b.cash==750)
assert(T.poll(.1)==nil and b.cash==750)
project.pos=vec3(500,0,0)
press(d,"Flatbed")
press(d,"Flatbed")
assert(T.poll(2.1)==false and s.flatbeds==2 and b.cash==750)
-- Simulate a closed workshop switching slots during a delayed teleport.
local oldCount=#project.cmds
local other={serial=300}
B.ensure(other)
local function pending()
 project.pos=vec3(500,0,0)
 press(d,"Flatbed")
 press(d,"Flatbed")
 project.pos=home
end
pending()
assert(T.poll(.01,.01,other)==false)
assert(T.poll(.01,.01,d)==nil)
pending()
assert(T.poll(.01,.01,nil)==false)
pending()
T.clear()
setup()
assert(T.poll(.01)==nil)
pending()
local recycled=car(1,"barstow",home)
assert(T.poll(.01,.01,d)==false and #recycled.cmds==0)
world[1]=project
assert(#project.cmds==oldCount and s.flatbeds==2 and b.cash==750 and other.business.tow700==nil)
spawn.safeTeleport=orig
-- The project id must point at the project car.
T.setup(d,2,vec3(20,0,0),vec3(20,-8,0),rot,home)
project.pos=vec3(500,0,0)
assert(select(2,row(d,"Flatbed")).spec=="Project car not found")
-- Save validation.
local function bad(k,v)
 local old=s[k];s[k]=v
 assert(not T.valid(d),"accepted "..k)
 assert(#T.rows(d,1)==0 and not T.buy(d,1,1))
 s[k]=old;assert(T.valid(d))
end
bad("v",2);bad("flatbeds",-1);bad("truck","tiltdeck");bad("truck","d35");bad("extra",true);bad("owned",{bogus=true})
s.owned.d15=1;assert(not T.valid(d));s.owned.d15=true
d.business.tow700=nil;assert(T.valid(d))
T.clear()
assert(world[1] and world[2] and world[3])
-- A winch cannot jump from a busy project to a new collection target.
local busy,selected,request,clears=false,nil,nil,0
extensions={}
package.loaded.shadetreeRecovery390={
 clear=function() clears=clears+1;busy=false end,
 busy=function() return busy end,
 update=function(c) selected=c.projectId end
}
shadetree_world700={target069=function(data) if data==d then return request end end}
setup();assert(T.truck(d))
local lot=car(17,"barstow",vec3(90,0,0))
T.poll(.1,.1,d);assert(selected==1)
busy=true;request=17
T.poll(.1,.1,d);assert(selected==1 and clears==0)
busy=false
T.poll(.1,.1,d);assert(selected==17)
busy=true
T.poll(.1,.1,d);assert(selected==17 and clears==0)
request=nil
T.poll(.1,.1,d);assert(selected==1 and clears==1 and not busy)
request=17
T.poll(.1,.1,d);assert(selected==17)
busy=true
car(17,"barstow",home)
T.poll(.1,.1,d);assert(selected==1 and clears==2 and not busy)
T.poll(.1,.1,d);assert(selected==1 and clears==2)
T.clear()
print("PASS flatbed slot switch, missing career, teardown, recycled car and self-haul cable ownership")
print("PASS tow yard: legacy saves, stationary spawns, L coupling guards, ownership cleanup, reload adoption and confirmed flatbed")
""")
