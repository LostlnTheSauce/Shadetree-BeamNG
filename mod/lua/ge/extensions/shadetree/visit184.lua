-- 1.8.4 A customer's whole Barstow. The car is kept the way a parked car is
-- (engine, car500, vehicle600), so every own-car tool can read it.
-- While it is open, S.data is a projection: this car, with the shop's cash,
-- tools, rack and loose spares. The player's own record is never replaced. It
-- waits in session.main and takes the shop's side of each verified save.
--  M.make(d,spec)    build a car without touching d
--  M.arrive(d,spec)  the same, kept in d.business.visit184
--  M.project(d)      editable copy, nothing written
--  M.open(d)         project() that may be committed
--  M.commit(x)       both sides of x back into the player's record
--  M.changes(car)    what differs from the intake sheet
local M={}
local LIMIT=2147483647
-- Must match shadetree_fleet globals. Everything else travels with the car.
local shop={stand1000=true,sheets900=true,bins=true,business=true,parcel=true,garage=true,eta=true,rack=true,nextSerial=true,tool=true,ship=true,scrap=true}
-- Kept under business in the save, but these belong to one car.
local own={"car500","fuel210","trunk170"}
local fields={v=true,id=true,name=true,owner=true,complaint=true,place=true,sheet=true,engine=true,vehicle600=true,job=true}
for _,k in ipairs(own) do fields[k]=true end
local projections=setmetatable({},{__mode="k"})
local session
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function text(s,n) return type(s)=="string" and #s>0 and #s<=n and not s:find("%c") end
local function clone(t)
 if type(t)~="table" then return t end
 local c={}
 for k,v in pairs(t) do c[k]=clone(v) end
 return c
end
local function common(name) return extensions and require(name) or dofile("mod/lua/common/"..name..".lua") end
local function repair() return shadetree_parts and shadetree_parts.repair510 end
local function record(d)
 local r=type(d)=="table" and type(d.business)=="table" and d.business.visit184
 return type(r)=="table" and not r.open and r or nil
end
M.record=record
-- One car as the own-car modules expect to find it. Shares its tables.
local function whole(car)
 local d={}
 for k,v in pairs(car.engine) do d[k]=v end
 d.vehicle600,d.business=car.vehicle600,{}
 for _,k in ipairs(own) do d.business[k]=car[k] end
 return d
end

-- Intake sheet ---------------------------------------------------------------
-- What was bolted to the car, and how used each piece was, when it arrived.
local function sheet(car)
 local d,fit,wear,tags=whole(car),{},{},{}
 local function put(name,t,list)
  for _,k in ipairs(list) do local v=t and t[k];if v~=nil and type(v)~="table" then fit[name.."."..k]=v end end
 end
 local function all(name,t)
  for k,v in pairs(t or {}) do if type(v)~="table" then fit[name.."."..k]=v end end
 end
 fit.serial=d.serial
 all("body",d.vehicle600.panels)
 all("run",d.vehicle600.running and d.vehicle600.running.parts)
 all("sys",d.systems and d.systems.fitted)
 all("aux",d.aux and d.aux.fitted)
 all("wheel",car.car500 and car.car500.wheels)
 put("drive",car.car500,{"gearbox","clutch","pressure","bearing","flywheel","bell","converter","shaft","diff","ratio","pipes"})
 all("head",d.top.head)
 put("cam",d.top,{"cam"})
 put("low",d.bottom,{"crankId","rodId","pistonId"})
 fit.carb=shadetree_assembly.installed(d) or false
 local W=common("stgDevWear151")
 for _,r in ipairs(W.list(d)) do
  if r.g~="Loose parts" and r.g~="Tray" and r.g~="Bay 2" and not r.off then
   wear[r.id]=math.floor(r.v*10+.5)/10
   if type(r.tag)=="string" and r.tag~=r.id then tags[r.id]=r.tag end
  end
 end
 return {fit=fit,wear=wear,tags=tags}
end
-- Part tags are only handed out once a piece first comes off. A tag made from
-- this engine's own serial is the original piece.
local function original(tag,serial) return tag:match("^(%d+)%-O")==tostring(serial) end
function M.changes(car)
 local was,now,out=car.sheet,sheet(car),{}
 local keys={}
 for k in pairs(was.fit) do keys[k]=true end
 for k in pairs(now.fit) do keys[k]=true end
 for k in pairs(keys) do
  if was.fit[k]~=now.fit[k] then out[#out+1]={id=k,kind="fit",was=was.fit[k],now=now.fit[k]} end
 end
 for k,w in pairs(was.wear) do
  local n,a,b=now.wear[k],was.tags[k],now.tags[k]
  if n==nil then out[#out+1]={id=k,kind="missing",was=w}
  elseif b and b~=a and not original(b,was.fit.serial) or n<w-.5 then out[#out+1]={id=k,kind="other",was=w,now=n}
  elseif n>w+15 then out[#out+1]={id=k,kind="worse",was=w,now=n} end
 end
 table.sort(out,function(a,b) return a.id<b.id end)
 return out
end
local function soundSheet(s)
 if type(s)~="table" or type(s.fit)~="table" or type(s.wear)~="table" or type(s.tags)~="table" then return false end
 for k in pairs(s) do if k~="fit" and k~="wear" and k~="tags" then return false end end
 for k,v in pairs(s.fit) do if type(k)~="string" or type(v)=="table" then return false end end
 for k,v in pairs(s.wear) do if type(k)~="string" or type(v)~="number" or not (v>=0 and v<=100) then return false end end
 for k,v in pairs(s.tags) do if type(k)~="string" or not text(v,64) then return false end end
 return true
end

-- Validation -----------------------------------------------------------------
function M.valid(d)
 local b=type(d)=="table" and d.business
 local r=type(b)=="table" and b.visit184
 if r==nil or b==nil then return true end
 if type(r)~="table" or r.v~=1 or not int(r.id,1,LIMIT) then return false end
 if r.open~=nil then
  -- A projection is only good while its session lives. If one ever reached
  -- the disk it would load as the player's own car, so it never validates there.
  for k in pairs(r) do if k~="v" and k~="id" and k~="open" then return false end end
  return r.open==true and session~=nil and session.id==r.id
 end
 for k in pairs(r) do if not fields[k] then return false end end
 local e=r.engine
 if not text(r.name,48) or not text(r.owner,48) or not text(r.complaint,240) or r.place~=nil and r.place~="bay" and r.place~="yard"
  or not (shadetree_service600 and shadetree_service600.visits190 or common("stgVisitJobs190")).validJob(r.job) or not soundSheet(r.sheet) or type(r.car500)~="table" or type(r.vehicle600)~="table" or type(e)~="table"
  or not int(d.nextSerial,2,LIMIT) or not int(e.serial,1,d.nextSerial-1) or not text(e.projectName,48) then return false end
 for k in pairs(shop) do if e[k]~=nil then return false end end
 if e.vehicle600~=nil or r.car500.postLift or r.vehicle600.engine~=nil or r.vehicle600.business~=nil then return false end
 -- One serial, one engine, wherever it is kept.
 local seen={[e.serial]=true}
 local function once(n) if seen[n] then return false end;seen[n]=true;return true end
 if not once(d.serial) then return false end
 for _,x in ipairs(type(d.rack)=="table" and d.rack or {}) do if type(x)=="table" and not once(x.serial) then return false end end
 for _,x in ipairs(type(b.motor600)=="table" and type(b.motor600.cars)=="table" and b.motor600.cars or {}) do
  if type(x)=="table" and type(x.engine)=="table" and not once(x.engine.serial) then return false end
 end
 local ok,good=pcall(shadetree_assembly.valid,e,true)
 if not ok or not good then return false end
 local car={vehicle600=r.vehicle600,business={}}
 for _,k in ipairs(own) do car.business[k]=r[k] end
 for _,m in ipairs({shadetree_undercar or false,shadetree_coach600 or false,shadetree_running600 or false,shadetree_fuel210 or false}) do
  if m and not m.valid(car) then return false end
 end
 return true
end

-- A new customer -------------------------------------------------------------
local people={"Marlene Ortiz","Curtis Webb","Joanne Pruitt","Terry Vance","Lena Hodge","Ray Kowalski","Dottie Marsh","Neil Abbott"}
-- Wear keys are the rows of stgDevWear151, which writes the fields the shop's
-- own tools read. The customer only ever describes what they noticed.
local troubles={
 {{"auxBelt",96,100},"Battery light came on last week, and this morning it was dead."},
 {{"h57",72,90,8},"It shakes at a stop light and smells of gas."},
 {{"pump",70,88},"There's a puddle under the front every morning."},
 {{"upperHose",72,90},"I keep adding water and I can't see where it goes."},
 {{"runpad1:1",82,96},"It squeals when I brake, and now it has started to grind."},
 {{"clutchWear",88,97},"The engine revs up but the car doesn't pull away."},
 {{"positive",70,88},"Some mornings I turn the key and it only clicks."},
 {{"clog",74,90},"It runs fine in town and falls flat on the highway."}
}
local paint={{.31,.10,.09},{.12,.24,.36},{.70,.66,.55},{.16,.28,.19},{.43,.44,.46},{.55,.36,.14},{.85,.84,.80},{.09,.09,.11}}
local function random(seed)
 local s=seed%LIMIT*48271%LIMIT
 if s==0 then s=1 end
 local function r(a,b) s=s*16807%LIMIT;return a+math.floor(s/LIMIT*(b-a+1)) end
 for _=1,4 do r(1,9) end
 return r
end
-- spec: seed, name, owner, complaint, wear={[key]=0..100}. All optional.
function M.make(d,spec)
 spec=spec or {}
 local seed=int(spec.seed,1,LIMIT-1) and spec.seed or 353
 local r=random(seed)
 local miles=r(48,165)*1000+r(0,999)
 local a={n=1,bare=false,fault="healthy",sev=0,cyl=1,cond=r(68,88),tire=r(18,48),clutch=r(12,42),runs=true,miles=miles,
  title=string.format("'%02d Barstow",r(68,79)),finish={block=r(1,6),cover=r(1,6),cap=r(1,6),wire=r(1,6)}}
 local car=shadetree_ownership600.build184(d,a,seed%9999999)
 if not car then return nil,"Could not build the car" end
 car={v=1,id=1,name=text(spec.name,48) and spec.name or a.title,owner=text(spec.owner,48) and spec.owner or people[r(1,#people)],
  engine=car.engine,car500=car.car500,vehicle600=car.vehicle600,place="yard"}
 car.engine.paid=nil
 car.fuel210={liters=r(14,52),capacity=80,grade=1}
 car.trunk170={}
 local color=paint[r(1,#paint)]
 local x=whole(car)
 shadetree_coach600.ensure(x)
 shadetree_undercar.ensure(x).managed=true
 if shadetree_running600 then shadetree_running600.ensure(x) end
 local function coat() return {baseColor={color[1],color[2],color[3],1},metallic=.05,roughness=.42,clearcoat=.6,clearcoatRoughness=.2} end
 car.vehicle600.factory={coat(),coat()}
 shadetree_bay1000.bag120(x)
 for k,v in pairs(x) do if k~="vehicle600" and not shop[k] then car.engine[k]=v end end
 -- Ordinary age everywhere first, then what the customer came in for.
 local W=common("stgDevWear151")
 local rows,keys=W.list(x,true)
 local soft={Tires=true,Chassis=true,Cooling=true,["Drive belts"]=true,Driveline=true,Electrical=true,Fuel=true}
 for _,row in ipairs(rows) do
  if soft[row.g] and row.v<8 and row.id~="battery" then row.set(r(6,38)) end
 end
 local want,said=spec.wear,spec.complaint
 if not want then
  local t=troubles[r(1,#troubles)]
  local k,lo,hi,many=t[1][1],t[1][2],t[1][3],t[1][4]
  if many then k=k:match("^%a+")..(tonumber(k:match("%d+$"))+r(0,many-1)) end
  want={[k]=r(lo,hi)}
  said=said or t[2]
 end
 for k,w in pairs(want) do
  if not keys[k] or type(w)~="number" or not (w>=0 and w<=100) then return nil,"Unknown part "..tostring(k) end
  keys[k].set(w)
 end
 W.bump(x)
 for k,v in pairs(x) do if k~="vehicle600" and not shop[k] then car.engine[k]=v end end
 car.complaint=text(said,240) and said or "Something isn't right. Have a look at it."
 -- Every table of its own, as it will come back from the disk.
 car=clone(car)
 car.sheet=sheet(car)
 return car
end
function M.arrive(d,spec)
 if type(d)~="table" or projections[d] then return false,"Open your own car first" end
 local b=shadetree_business.ensure(d)
 if b.visit184 then return false,"A customer's car is already here" end
 if not int(d.nextSerial,2,LIMIT-1) then return false,"Serial limit reached" end
 local car,why=M.make(d,spec)
 if not car then return false,why end
 local serial=d.nextSerial
 b.visit184,d.nextSerial=car,serial+1
 local ok,good=pcall(shadetree_assembly.valid,d)
 if not ok or not good then b.visit184,d.nextSerial=nil,serial;return false,"Could not check the car in" end
 return true,car.owner.."   /   "..car.name.."\n"..car.complaint
end
-- The car goes home. Its record leaves with it.
function M.depart(d)
 if type(d)~="table" or projections[d] then return false,"Open your own car first" end
 local car=record(d)
 if not car then return false,"No customer car here" end
 d.business.visit184=nil
 return true,car
end

-- Projection -----------------------------------------------------------------
function M.isProjection(d) return projections[d]~=nil end
function M.live(d) return session~=nil and session.x==d end
function M.main() return session and session.main end
-- Spares in the player's own trunk or left on a road stay with that car.
local function reachable(d)
 local tags,R={},repair()
 local function add(o) local p=R.shared140(o);if p then tags[p.tag]=true end end
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do if not (o.trunk170 or o.road170) then add(o) end end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if p.item then add(p.item) end end end
 return tags
end
function M.project(d)
 local car=record(d)
 if not car or projections[d] then return nil,"No customer car here" end
 local x=clone(car.engine)
 for k in pairs(shop) do x[k]=clone(d[k]) end
 x.vehicle600=clone(car.vehicle600)
 local b=x.business
 for _,k in ipairs(own) do b[k]=clone(car[k]) end
 -- The lift belongs to the building.
 if d.business.car500 and d.business.car500.postLift then b.car500.postLift=true end
 b.visit184={v=1,id=car.id,open=true}
 local R=repair()
 if R then
  if d.bay1000 then R.transfer(d,x,true,reachable(d)) end
  R.snapshot(x)
 end
 projections[x]={main=d,id=car.id}
 return x
end
function M.open(d)
 local x,why=M.project(d)
 if not x then return nil,why end
 local before=session
 session={x=x,main=d,id=projections[x].id}
 local ok,good=pcall(shadetree_assembly.valid,x)
 if not ok or not good then session=before;return nil,"Check the customer's car record" end
 return x
end
function M.close() session=nil end
-- The player's own record was just written. An older copy must never follow it.
function M.wrote(d) if session and session.main~=d then session=nil end end
-- Returns the player's record, ready to write, and an undo for a failed write.
function M.commit(x)
 local s=session
 if not s or s.x~=x then return nil,"Reopen the customer's car" end
 local d=s.main
 local prior=record(d)
 if not prior or prior.id~=s.id then return nil,"The customer's car has left" end
 local engine={}
 for k,v in pairs(x) do if not shop[k] and k~="vehicle600" then engine[k]=clone(v) end end
 local car={}
 for k,v in pairs(prior) do car[k]=v end
 car.engine,car.vehicle600=engine,clone(x.vehicle600)
 for _,k in ipairs(own) do car[k]=clone(x.business[k]) end
 car.place=s.place or prior.place
 local c={}
 for k,v in pairs(d) do c[k]=v end
 for k in pairs(shop) do c[k]=clone(x[k]) end
 for _,k in ipairs(own) do c.business[k]=d.business[k] end
 -- A lift bought while this car was open stays in the building.
 local lift=car.car500 and car.car500.postLift
 if car.car500 then car.car500.postLift=nil end
 if lift and c.business.car500 and not c.business.car500.postLift then
  c.business.car500=clone(c.business.car500);c.business.car500.postLift=true
 end
 c.business.visit184=car
 local R=repair()
 if R then R.commit(c,engine,x) end
 local ok,good=pcall(shadetree_assembly.valid,c)
 if not ok or not good then return nil,"Settle the car first" end
 local old,tags={},R and R.restoreSnapshot140(x)
 for k,v in pairs(d) do old[k]=v end
 local function set(t)
  for k in pairs(d) do if t[k]==nil then d[k]=nil end end
  for k,v in pairs(t) do d[k]=v end
 end
 set(c)
 if R then R.snapshot(x) end
 return d,function() set(old);if tags then tags() end end
end
-- Where the car stands, for the next time the garage is opened.
function M.stands(place) if session then session.place=place end end

-- The vehicle ----------------------------------------------------------------
-- M.id is this session's vehicle. It is never written to a save.
local wait,stage=0,nil
-- Not in a shared garage yet. The old bay 2 jobs stay there.
function M.on()
 if shadetree_crew100 and shadetree_crew100.on() then return false end
 return shadetree_dev151 and shadetree_dev151.setting and shadetree_dev151.setting("visit")==true or false
end
function M.is(id) return id~=nil and M.id==id end
function M.ready() return M.id~=nil and stage==nil end
function M.pair(a,b) return M.id~=nil and a~=nil and b~=nil and a~=b and (a==M.id or b==M.id) end
-- The project car on the player's mind: whichever of the two is bound.
function M.current(id)
 if not M.id or not shadetree_workshop then return id end
 local _,_,bound=shadetree_workshop.state800()
 return bound==M.id and M.id or id
end
function M.forget() M.id,stage,session,wait=nil,nil,nil,0 end
local function free(p)
 if not activeVehiclesIterator then return true end
 for _,v in activeVehiclesIterator() do
  local q=v:getPosition()-p
  if math.abs(q.z)<2.5 and q.x*q.x+q.y*q.y<3.4^2 then return false end
 end
 return true
end
-- Outside the roll-up doors, clear of both bay exits, the pallet and the pickup.
local yard={{-2.88,-27.2},{3.3,-26.2},{-8.9,-26.2},{-2.88,-33.5}}
function M.spot(c,q,place)
 if place=="bay" and free(c) then return c,true end
 for _,a in ipairs(yard) do
  local p=c+q*vec3(a[1],a[2],0)
  local h=castRayStatic(p+vec3(0,0,2.2),vec3(0,0,-1),5)
  if h>.8 and h<4 then
   p=p+vec3(0,0,2.2-h)
   if free(p) then return p,false end
  end
 end
end
function M.spawn(d,c,q)
 local car=record(d)
 if M.id or not car then return false end
 local p,inside=M.spot(c,q,car.place)
 if not p then return false,"Make room outside for a customer's car" end
 local v=shadetree_coach600.visit184(car,p+vec3(0,0,.2),q)
 if not v then return false,"Could not bring the customer's car" end
 M.id,stage,wait=v:getID(),"fit",.8
 return true,inside
end
-- Bring the car in once, then build it to its record. d is the player's record.
function M.tick(dt,d,c,q)
 if wait>0 then wait=wait-dt;return end
 if not M.id then
  if not c or not M.on() or not record(d) then return end
  local ok,why=M.spawn(d,c,q)
  if not ok then wait=6;return why end
  return
 end
 local v=scenetree.findObjectById(M.id)
 if not v then M.id,stage=nil,nil;wait=2;return end
 if not stage or not record(d) then return end
 if not shadetree_installed.ready(v) or v:getVelocity():length()>.25 then wait=.3;return end
 local x=M.project(d)
 if not x then return end
 if stage=="fit" then
  stage="apply";wait=.8
  shadetree_chassis.fit(v,x)
  return
 end
 stage=nil
 shadetree_installed.apply(v,x,false)
 if shadetree_crash410 and x.vehicle600.damage420 then shadetree_crash410.restore420(v,x) end
 v:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
end
function M.onVehicleDestroyed(id) if id==M.id then M.id,stage=nil,nil end end
function M.onClientEndMission() M.forget() end
return M
