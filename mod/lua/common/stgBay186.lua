-- 1.8.6: what holds the engine bay's bolt-on parts. Battery hold-down and
-- trunk tray, coil, cable nuts, fuel union, electric fan, booster, regulator,
-- EFI filter clamp and oxygen sensor. Every fastener is an ordinary parts120
-- stop: 0 hand loose to 3 tight, no record is tight, so older saves and
-- customer cars are unchanged. Loose work shows on the road: clunks, a cable
-- that shakes off, a weak spark, a weeping union, a fan that never runs.
-- What each follows in real life: docs/RealParts186-bay.md.
local M={}
local track186=extensions and require("stgTrack186") or dofile("mod/lua/common/stgTrack186.lua")
local function clip(x) return math.max(0,math.min(1,x)) end
local function coil(d)
 return d.spark and d.spark.coil or shadetree_street120 and shadetree_street120.coil and shadetree_street120.coil(d) or false
end
local function street(d) return not (d.spark and d.spark.coil) and shadetree_street120 and shadetree_street120.coil and shadetree_street120.coil(d) or false end
local function efi(d,k)
 local e=d.catalog900 and d.catalog900.efi
 return type(e)=="table" and type(e.on)=="table" and e.on[k]==true
end
local function fit(d,k) return not d.systems and (k=="battery" or k=="regulator") or d.systems and (d.systems.fitted[k] or 0)>0 or false end
local function link(d,k) return not d.systems or d.systems.links[k]==true end
-- id, fasteners, size, Nm, name of one, installed(d)
local list={
 {"bayhold",2,"1/2",10,"Hold-down nut",function(d) return fit(d,"battery") end},
 {"baytray",4,"1/2",20,"Tray bolt",function(d) return d.vehicle600 and d.vehicle600.rear160 or false end},
 {"baycoil",2,"1/2",18,"Coil bracket bolt",function(d) return coil(d) end},
 {"bayterm",2,"3/8",4,"Coil terminal nut",function(d) return coil(d) end},
 {"bayfan",4,"7/16",8,"Fan bolt",function(d) return fit(d,"electricFan") end},
 {"baypump",2,"7/16",12,"Booster bracket bolt",function(d) return fit(d,"electricPump") end},
 {"bayreg",2,"7/16",12,"Regulator bracket bolt",function(d) return fit(d,"regulator") end},
 {"bayfilter",1,"7/16",8,"Filter clamp bolt",function(d) return efi(d,"efiFilter") end},
 {"bayoxygen",1,"3/4",45,"Oxygen sensor",function(d) return efi(d,"efiO2") end},
 {"bayfeed",1,"5/8",20,"Fuel union",function(d) return link(d,"feed") end},
 {"baystart",1,"1/2",14,"Starter cable nut",function(d) return link(d,"starterCable") end},
 {"bayalt",1,"1/2",14,"Alternator lead nut",function(d) return link(d,"chargeCable") end}
}
local index={}
for _,r in ipairs(list) do
 index[r[1]]=r
 r.bolts={}
 for i=1,r[2] do r.bolts[i]={0,0,0} end
end
local function id(k,i) return "fix"..k..i end
function M.parts120(d)
 local out={}
 for i,r in ipairs(list) do
  out[i]={kind="bay186",id=r[1],key=r[1],label=r[5],each=r[5],installed=r[6](d) and true or false,owned=false,
   bolts=r.bolts,size=r[3],torque=r[4],soft=true}
 end
 return out
end
function M.spec(k)
 local name,i=tostring(k):match("^fix(bay%a+)(%d)$")
 local r=name and index[name]
 i=tonumber(i)
 if not r or i<1 or i>r[2] then return end
 return {size=r[3],torque=r[4],label=r[5]..(r[2]>1 and " "..i or "")}
end
local function stops(d) return d.bay1000 and d.bay1000.stops120 end
function M.level(d,k,i) local t=stops(d);return t and t[id(k,i or 1)] or 3 end
-- 0 tight to 1 hand loose. Nothing for a part that is not on the car.
function M.open(d,k)
 local r,t=index[k],stops(d)
 if not t or not r[6](d) then return 0 end
 local n=0
 for i=1,r[2] do n=n+3-(t[id(k,i)] or 3) end
 return n/(3*r[2])
end
local needs={battery={"bayhold"},tray={"baytray"},coil={"bayterm","baycoil"},electricFan={"bayfan"},electricPump={"baypump"},
 regulator={"bayreg"},efiFilter={"bayfilter"},efiO2={"bayoxygen"},feed={"bayfeed"},starterCable={"baystart"},chargeCable={"bayalt"}}
-- A ring, a line or the sensor itself is aimed at by its own fastener. Turned
-- all the way out, E takes it off: what the press acts on, and how it reads.
local grips={fixbayfeed1={"maintenance","feed","Pull the line off"},fixbaystart1={"maintenance","starterCable","Lift the cable off"},
 fixbayalt1={"maintenance","chargeCable","Lift the lead off"},fixbayoxygen1={"service","efiO2","Take the sensor out"}}
function M.grip(k,level) if level==0 then return grips[k] end end
local words={bayoxygen="The sensor is still screwed in",bayfeed="The union nut is still on",baystart="The nut is still on the stud",bayalt="The nut is still on the stud",
 bayfilter="The clamp still holds the filter"}
-- What still holds a part down, in plain words. Only for a bench that has
-- fasteners at all, a car without one keeps its old single press.
function M.block(d,what)
 if not d.bay1000 then return end
 for _,k in ipairs(needs[what] or {}) do
  local r,n=index[k],0
  for i=1,r[2] do if M.level(d,k,i)>0 then n=n+1 end end
  if n>0 and r[6](d) then return words[k] or r[5]..(n>1 and "s" or "").."   /   "..n.." still on" end
 end
 if what=="electricFan" and not M.unplugged(d) then return "The fan is still plugged in" end
end
-- A part goes on with its fasteners started by hand and nothing plugged in.
function M.fitted(d,what,on)
 local b=d.bay1000
 if not b then return end
 for _,k in ipairs(needs[what] or {}) do
  for i=1,index[k][2] do
   if on then b.stops120=b.stops120 or {} end
   if b.stops120 then b.stops120[id(k,i)]=on and 0 or nil end
  end
 end
 if b.stops120 and not next(b.stops120) then b.stops120=nil end
 if what=="electricFan" and d.systems then d.systems.unplugged186=on or nil end
end
-- Records of parts that left by another way, with an engine or a head.
function M.tidy(d)
 local t=stops(d)
 if not t then return end
 for _,r in ipairs(list) do
  if not r[6](d) then for i=1,r[2] do t[id(r[1],i)]=nil end end
 end
 if not next(t) then d.bay1000.stops120=nil end
end
function M.known(k) return M.spec(k)~=nil end
function M.unplugged(d) return d.systems and d.systems.unplugged186==true or false end
function M.plug(d)
 local s=d.systems
 if not s or (s.fitted.electricFan or 0)==0 then return false,"Fit the fan first" end
 s.unplugged186=not s.unplugged186 or nil
 return true,M.plugLabel(d)
end
function M.plugLabel(d) return "Fan plug   /   E   "..(M.unplugged(d) and "Push together" or "Pull apart") end

-- What the running car feels ---------------------------------------------------
-- The vehicle gets the same packet as before with these faults worked in.
function M.packet(d,p)
 if not stops(d) and not M.unplugged(d) then return end
 p[21]=p[21]*(1-.85*M.open(d,"baystart"))
 if M.open(d,"bayalt")>=1 then p[4]=0 end
 if M.unplugged(d) then p[7]=0 end
 -- A booster is grounded through its bracket.
 if M.open(d,"baypump")>=1 then p[11]=0 end
 p[14]=math.max(0,p[14]*(1-.5*M.open(d,"bayfeed"))-.4*M.open(d,"bayreg"))
end
function M.pressure(d) return 1-.5*M.open(d,"bayfeed") end
-- Air drawn in at a loose sensor reads lean, the controller answers with fuel.
function M.rich(d) return 1-.10*M.open(d,"bayoxygen") end
-- hold down, spark, cable, trim. Zero is quiet.
function M.road(d)
 local hold=math.max(M.open(d,"bayhold"),.8*M.open(d,"baytray"))
 local spark=clip(M.open(d,"bayterm")+.25*M.open(d,"baycoil"))
 local cable=math.max(M.open(d,"baystart"),M.open(d,"bayalt"),.6*M.open(d,"bayfeed"))
 local trim=0
 for _,k in ipairs({"baycoil","bayfan","baypump","bayreg","bayfilter"}) do trim=math.max(trim,M.open(d,k)) end
 return hold,spark,cable,math.max(trim,track186.rattle(d))
end
local sent={}
-- Called with the running engine's report. Sends only what changed, and now
-- and then again in case the car was reset in between.
function M.drive(car,d)
 if not car then return end
 local a={M.road(d)}
 local key=string.format("%.2f,%.2f,%.2f,%.2f",a[1],a[2],a[3],a[4])
 local quiet=key=="0.00,0.00,0.00,0.00"
 local n=car:getID()
 if sent.id~=n or sent.key~=key then sent.n=0 end
 sent.id,sent.n=n,(sent.n or 0)+1
 if sent.n>1 and (quiet or sent.n%40~=0) then return end
 if quiet and not sent.key then return end
 car:queueLuaCommand("if not stgBump186 then extensions.load('stgBump186') end;stgBump186.set("..key..")")
 sent.key=not quiet and key or nil
end
local shaken=setmetatable({},{__mode="k"})
local nuts={"bayterm","baystart","bayalt","bayfeed","bayhold","baytray","baycoil","baypump","bayreg","bayfan"}
-- One bump the car really felt, force 0 to 1. Returns true when something
-- moved. A nut that was left loose keeps backing off, and a battery that
-- hops about works its own clamps open.
function M.jolt(d,force)
 local hold,_,_,trim=M.road(d)
 local f=math.max(0,math.min(1,force or 0))
 local y=shadetree_systems
 if y and y.sound then
  if hold>0 then y.sound("metal",.05+.30*hold*f,.62)
  elseif trim>0 then y.sound("metal",.03+.12*trim*f,1.65) end
 end
 local s=shaken[d] or 0
 s=s+math.max(.2,f)
 local moved
 if s>=24 then
  s=0
  local t=stops(d)
  if hold>.3 and d.systems then
   local l,y=d.systems.links,d.systems.terminal142 or {}
   local k=l.ground and "ground" or l.positive and "positive"
   if k then
    l[k]=false;y[k]=2;d.systems.terminal142=y
    d.systems.revision=d.systems.revision%1000000000+1
    moved=true
   end
  end
  if t and not moved then
   for _,k in ipairs(nuts) do
    for i=1,index[k][2] do
     local n=t[id(k,i)]
     if n and n>0 and n<3 and not moved then t[id(k,i)]=n-1;moved=true end
    end
   end
  end
  if not moved then moved=track186.shake(d) end
 end
 shaken[d]=s
 return moved
end
-- Wrench on red while black is still on the battery: it grounds on the body
-- and the post spits. Loud, bright, over at once.
function M.spark(d,k,was,now)
 local s=d.systems
 if k~="positive" or not s or s.charge<2 or was==now or was<3 and now<3 then return false end
 if not (s.links.ground or s.terminal142 and s.terminal142.ground) then return false end
 s.charge=math.max(0,s.charge-.5)
 M.flash={over=os.clock()+.16}
 local y=shadetree_systems
 if y and y.sound then y.sound("spit",.55,1.7);y.sound("relay",.3,1.9) end
 return true
end

-- Drawing and aiming -----------------------------------------------------------
-- model, axis (up unless named), lift per stop
local look={bayhold={"holdNut186"},baytray={"hex105"},baycoil={"hex105"},bayterm={"coilNut186",nil,.0022},bayfan={"boltS186","front",.003},
 baypump={"boltS186",nil,.003},bayreg={"boltS186",nil,.003},bayfilter={"boltS186",nil,.003},bayfeed={"feedNut186","back",.0024},baystart={"cableNut186",nil,.003},bayalt={"cableNut186",nil,.003}}
function M.position(S,spawn,move,q,seat,rear,base,d)
 if not S.centre then return end
 track186.position(S,spawn,move,q,d)
 local seen={}
 local own=d==S.data
 local under=S.centre-vec3(0,0,30)
 local function part(name,p,r,model)
  local k="bay186_"..name
  if not S.objects[k] then spawn(k,model or name) end
  move(k,p,r);seen[k]=true
 end
 local live=own and S.service and S.serviceTargets and not S.primary1000 and d.service and d.service.stage~="hoist"
 local function bolts(k,p,r,places,shut)
  if not index[k][6](d) then return end
  local a=look[k]
  for i,o in ipairs(places) do
   local n=M.level(d,k,i)
   local axis=a[2]=="front" and vec3(0,1,0) or a[2]=="back" and vec3(0,-1,0) or vec3(0,0,1)
   local rot=a[2]=="front" and quatFromEuler(math.pi/2,0,0)*r or r
   local turn=a[2]=="back" and quatFromEuler(0,n*1.5,0)*rot or quatFromEuler(0,0,n*1.5)*rot
   local x=p+r*(vec3(o[1],o[2],o[3])+axis*((3-n)*(a[3] or .004)))
   part(id(k,i),x,turn,a[1])
   if live and not shut then S.serviceTargets[id(k,i)]=p+r*(vec3(o[1],o[2],o[3])+axis*.007) end
  end
 end
 local closed=S.hood180=="closed"
 -- Battery and its hold-down, in front or in the trunk.
 if seat then
  if index.bayhold[6](d) then
   part("holdBar186",seat+q*vec3(0,0,.0212),q)
   for i=1,2 do
    local s=i==1 and 1 or -1
    part("rod"..i,seat+q*vec3(0,s*.093,-.134),i==1 and q or quatFromEuler(0,0,math.pi)*q,"holdRod186")
   end
   bolts("bayhold",seat,q,{{0,.093,.0242},{0,-.093,.0242}},rear and rear=="closed" or not rear and closed)
  else
   -- Bar laid on the edge of the tray, the hooks lean outward.
   part("holdBar186",seat+q*vec3(.128,0,-.121),q)
   for i=1,2 do
    local s=i==1 and 1 or -1
    part("rod"..i,seat+q*vec3(0,s*.093,-.134),quatFromEuler(0,0,i==1 and 0 or math.pi)*quatFromEuler(s*.42,0,0)*q,"holdRod186")
   end
  end
 end
 if base then bolts("baytray",base,q,{{-.131,-.082,-.1534},{.131,-.082,-.1534},{-.131,.082,-.1534},{.131,.082,-.1534}},rear=="closed") end
 if own and S.mount and (not S.transfer or d.service.stage=="stand") then
  local m=S.mount
  local hp=street(d)
  if coil(d) then
   local c=m+q*vec3(.235,-.32,-.097)
   if hp then part("coilPlate186",m,q) end
   if hp then bolts("baycoil",c,q,{{-.037,0,.005},{.037,0,.005}},closed) else bolts("baycoil",m,q,{{.171,-.295,-.099},{.171,-.330,-.099}},closed) end
   local top=hp and .0905 or .1145
   if M.level(d,"bayterm",1)+M.level(d,"bayterm",2)>0 or index.bayterm[6](d) then part("coilWire186",c+q*vec3(0,0,top),q) end
   bolts("bayterm",c,q,{{-.022,0,top+.0012},{.022,0,top+.0012}},closed)
  end
  local o2=S.objects.svc_efiO2
  if o2 and efi(d,"efiO2") then
   local n=M.level(d,"bayoxygen")
   local p=m+q*vec3(-.335,.12,-.17+.002*(3-n))
   move("svc_efiO2",p,q)
   if live then
    S.serviceTargets.fixbayoxygen1=p+q*vec3(0,0,.005)
    S.serviceTargets.efiO2=nil
   end
  end
  if d.service.stage=="vehicle" and S.maintenanceTargets then
   for i=1,3 do
    local k=({"feed","starterCable","chargeCable"})[i]
    if live and link(d,k) and (k~="feed" or d.links and d.links.pump) then S.maintenanceTargets[k]=nil end
   end
   local cm,cq=m,q
   if shadetree_motion806 and shadetree_motion806.rest then cm,cq=shadetree_motion806.rest(S,q) end
   local function car(x,y,z) return cm+cq*vec3(x,y,z) end
   bolts("baystart",m,q,{{.228,-.17,-.301}})
   bolts("bayalt",m,q,{{-.257,.318,-.090}},closed)
   if d.links and d.links.pump then bolts("bayfeed",cm,cq,{{.413,.2095,.006}},closed) end
   local E=shadetree_efi120
   local reg,pump=E and E.replaces and E.replaces(d,"regulator"),E and E.replaces and E.replaces(d,"electricPump")
   part("shelfR186",car(.462,-.068,reg and -.138 or -.187),cq)
   part("shelfP186",car(.45,-.205,pump and -.119 or -.167),cq)
   if index.bayreg[6](d) then part("regFoot186",car(.462,-.068,-.135),cq) end
   bolts("bayreg",car(.462,-.068,-.135),cq,{{-.048,0,-.049},{.048,0,-.049}},closed)
   if index.baypump[6](d) then part("pumpFoot186",car(.45,-.205,-.115),cq) end
   bolts("baypump",car(.45,-.205,-.115),cq,{{-.048,0,-.049},{.048,0,-.049}},closed)
   if efi(d,"efiFilter") then part("filterClamp186",car(.413,.324,.024),cq) end
   bolts("bayfilter",car(.413,.324,.024),cq,{{-.033,0,-.015}},closed)
   local f=car(0,.704,-.30)
   bolts("bayfan",f,cq,{{-.1273,-.008,.1273},{.1273,-.008,.1273},{-.1273,-.008,-.1273},{.1273,-.008,-.1273}})
   if fit(d,"electricFan") then
    local off=M.unplugged(d)
    part(off and "fanPlugOff186" or "fanPlug186",f,cq)
    if live and S.maintenanceTargets.electricFan then S.maintenanceTargets.fanPlug186=f+cq*(off and vec3(.103,.034,-.145) or vec3(.092,.025,-.124)) end
   end
  end
 end
 -- The spark is a short light at the red post.
 local f=M.flash
 if f and own then
  local o=f.light and scenetree and scenetree.findObjectById(f.light)
  if not f.light and seat and createObject and scenetree then
   o=createObject("PointLight")
   if o then
    o:registerObject("STG353_spark186");scenetree.MissionGroup:addObject(o);f.light=o:getID()
    o:setField("radius",0,"1.4");o:setField("brightness",0,"3.2");o:setField("color",0,".75 .86 1 1");o:setField("castShadows",0,"0")
    o:setPosition(seat+q*vec3(.077,.02,.075))
   end
  end
  if os.clock()>f.over then if o then o:delete() end;M.flash=nil end
 end
 for k in pairs(S.bayModels186 or {}) do if not seen[k] and S.objects[k] then move(k,under,S.rot) end end
 S.bayModels186=seen
end
return M
