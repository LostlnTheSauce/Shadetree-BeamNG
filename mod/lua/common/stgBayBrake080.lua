-- Bay 2. The customer owns the wheel, the pending ticket owns the core.
-- Keep the native vehicle live and hide only the corner being serviced.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local showroom=extensions and require("shadetreeShowroom440")
local corners={FL=1,FR=2,RL=3,RR=4}
local procedure={}
for side,i in pairs(corners) do
 local k="brake"..side
 local t={}
 local function step(id,dir,label,size,_,x,y,z)
  t[#t+1]={k,dir,label,size,id=id,x=x or .07,y=y or 0,z=z or 0}
 end
 step("loosen",-1,"Release wheel nuts","3/4")
 step("wheelOff",0,"Take wheel off")
 if i<=2 then
  step("pinTop",-1,"Undo upper guide pin","11/16",nil,.022,-.114,.064)
  step("pinLow",-1,"Undo lower guide pin","11/16",nil,.022,-.114,-.026)
  step("hang",0,"Hang caliper with hose attached",nil,nil,0,-.12,.02)
  step("remove",0,"Lift scored rotor off studs",nil,nil,-.029,.096,.044)
  step("replace",0,"Seat new rotor",nil,nil,-.032,.056,.004)
  step("pads",0,"Set pads in carrier",nil,nil,-.026,-.112,.019)
  step("seat",0,"Slide caliper over pads",nil,nil,-.03,-.188,.121)
  step("upper",1,"Tighten upper guide pin","11/16",nil,.022,-.114,.064)
  step("lower",1,"Tighten lower guide pin","11/16",nil,.022,-.114,-.026)
 else
  step("remove",0,"Pull drum off studs",nil,nil,-.012,.086,.04)
  step("release",0,"Unhook return springs",nil,nil,-.039,.036,.078)
  step("shoes",0,"Exchange shoes and retainers",nil,nil,-.035,-.092,0)
  step("reconnect",0,"Refit return springs",nil,nil,-.039,.036,.078)
  step("adjust",1,"Set clearance at star wheel",nil,nil,-.04,0,-.082)
  step("replace",0,"Seat replacement drum",nil,nil,-.032,.056,.004)
 end
 step("wheelOn",0,"Bring the customer wheel to the hub")
 step("tighten",1,"Tighten wheel nuts","3/4")
 procedure[k]=t
end
function M.plan(k) return procedure[k] end
local function stock(S,v)
 return shadetree_bay1000 and S and S.rear1000 and S.loft130 and S.data and S.data.bay1000
end
function M.available(S,k) return stock(S) and procedure[k]~=nil end
local function wheel(d,n,role)
 for id,v in pairs(d.bay1000.items) do
  if v.ticket080==n and v.ticketPart080==role then return id,v end
 end
end
local function supported(S,i)
 local jack=shadetree_chassis and shadetree_chassis.jack350
 return not (jack and jack.customerSupported) or jack.customerSupported(S,i)
end
function M.block(S,k,op)
 if op.id=="wheelOff" and not supported(S,corners[k:sub(-2)]) then return "Raise this corner with the jack" end
end
-- A digit per seat, mirroring the player's three-stage nut travel. Store it
-- on this ticket so saves and other vehicles never share a lug history.
local function levels(job)
 return job.lugs080 or (job.op and job.op.id=="loosen" and "33333" or "00000")
end
function M.lugHint(S)
 local job=S.job
 if not (S.bayLugs080 and job and job.brake080 and job.op) then return end
 local n=S.bayLug080
 local up=job.op.id=="tighten"
 if not n then return up and "Aim at each stud   /   3/4" or "Aim at each wheel nut   /   3/4" end
 local num=tonumber(levels(job):sub(n,n))
 local i=corners[job.task:sub(-2)]
 -- Only one way to turn them here: all off, or all back on.
 return shadetree_tools1000.panel194(S,"under","lug"..i.."_"..n,num,
  {tip=num==(up and 3 or 0) and (up and "Tight" or "Loose") or up and "Scroll up to tighten" or "Scroll down to loosen"})
end
function M.action(S,j,op)
 if not stock(S) then return false,"Return to the customer car" end
 local why=M.block(S,j.task,op)
 if why then return false,why end
 local i=corners[j.task:sub(-2)]
 if op.id=="loosen" or op.id=="tighten" then
  local n=S.bayLugs080 and S.bayLug080
  if not n then return false,"Aim at one of the five wheel nuts" end
  local up=op.id=="tighten"
  local digits=j.lugs080 or (up and "00000" or "33333")
  local num=tonumber(digits:sub(n,n))
  if num==(up and 3 or 0) then return false,up and "Already tight" or "Already loose" end
  num=num+op[2]
  digits=digits:sub(1,n-1)..num..digits:sub(n+1)
  if digits~=(up and "33333" or "00000") then
   j.lugs080=digits
   return true,"Lug "..n.."   /   "..num.."/3",true
  end
  j.lugs080=nil
 elseif op.id=="wheelOff" then
  if S.grip10 then return false,"Free your hands first" end
  local tire=profile.rim500(i,1).options[1]
  local model=i%2==1 and tire.service or tire.rightService or tire.service
  local v=shadetree_bay1000.item120(model,"Bay 2   /   "..j.task:sub(-2).." wheel")
  v.ticket080=j.n
  v.material="rubber"
  if not shadetree_bay1000.carry340(S,nil,v,i) then return false,"Free your hands" end
  local p=shadetree_coach600.parkingPoint(S.loft130,"bayCar")
  v.x,v.y,v.z=p.x+(i%2==1 and -1.55 or 1.55),p.y+(i<=2 and 1.45 or -1.45),0
  v.rx,v.ry,v.rz=v.x,v.y,v.z
 elseif op.id=="remove" then
  if S.grip10 then return false,"Set down the wheel first" end
  local p=shadetree_coach600.parkingPoint(S.loft130,"bayCar")
  for _,role in ipairs({"replacement","core"}) do
   local core=role=="core"
   local v=shadetree_bay1000.item120(i<=2 and "r6disc1" or "r6drum1",(core and "Used " or "New ")..(i<=2 and "rotor" or "drum").."   /   Bay 2")
   v.ticket080,v.ticketPart080,v.across240=j.n,role,true
   v.w,v.h=v.h,v.w
   shadetree_bay1000.carry340(S,nil,v,i)
   local x=p.x+(i%2==1 and -1.76 or 1.76)
   local y=p.y+(i<=2 and 1 or -1)*(core and 2.2 or .96)
   v.x,v.y,v.z,v.rx,v.ry,v.rz=x,y,0,x,y,0
   v.sleep=true
   if not core then S.grip10=nil end
  end
 elseif op.id=="replace" then
  local id=wheel(S.data,j.n,"replacement")
  local old=wheel(S.data,j.n,"core")
  if S.grip10~=id then return false,"Pick up the replacement beside the car" end
  if old then S.data.bay1000.items[old]=nil end
  if id then S.data.bay1000.items[id]=nil;S.grip10=nil;S.dirtyBench1000=true;S.wake10=true end
 elseif op.id=="wheelOn" then
  local id=wheel(S.data,j.n)
  if id and S.grip10~=id then return false,"Pick up the wheel you took off" end
  -- A restored save can lack the original bag after switching engines.
  -- In that case the native wheel is returned by the owner.
  if id then S.data.bay1000.items[id]=nil;S.grip10=nil;S.dirtyBench1000=true;S.wake10=true end
 elseif S.grip10 then return false,"Set the part down first" end
 return true
end
function M.bay(S,eye,f,v,cmd,delta)
 if not v.ticket080 or not (S.job and S.job.ticket==v.ticket080 and S.job.brake080) then return end
 local k=S.job.task
 local target=S.coachTargets and S.coachTargets[k]
 if not target or not shadetree_service.aim(S,eye,f,{hub=target},.158) then return end
 if not (S.job.op.id=="wheelOn" and not v.ticketPart080 or S.job.op.id=="replace" and v.ticketPart080=="replacement") then
  if not cmd then return v.label,v.ticketPart080 and "E   Set down   /   New part by the car" or "E   Set the wheel down first" end
  return
 end
 if not cmd then return v.label,"E   Fit on hub" end
 if cmd~="use" or delta~=0 then return end
 local ok,msg=shadetree_service600.touch30(S.data,k,0,nil,S)
 S.job=shadetree_service600.current(S.data)
 return ok,msg
end
local function restore(S,car)
 local cache=S.cornerMask080
 if not cache then return end
 if car and cache.id==car:getID() then
  for name,a in pairs(cache.alpha) do car:setMeshAlpha(a,name,false) end
 end
 S.cornerMask080=nil
end
local function mask(S,car,i)
 local cache=S.cornerMask080
 if cache and cache.index==i and cache.id==car:getID() then return end
 restore(S,car)
 local data=core_vehicle_manager.getVehicleData(car:getID())
 local body=data and data.vdata
 if not body or not body.flexbodies then return end
 local mask={id=car:getID(),index=i,alpha={}}
 for _,fb in pairs(body.flexbodies) do
  local name=fb.mesh
  local mesh=fb.originalMesh or name and name:gsub("D+$","")
  if mesh and (profile.mesh500[mesh] or mesh:match("^wheel_") or mesh:match("^steelwheel_") or mesh:match("^tire_")
    or mesh:match("hubcap") or mesh:match("brake") or mesh:match("drum") or mesh:match("caliper") or mesh:match("rotor")) and
    profile.corner(fb,body.nodes)==i then
   local a=car:getMeshAlpha(name)
   if type(a)=="number" and a>0 then mask.alpha[name]=a;car:setMeshAlpha(0,name,false) end
  end
 end
 S.cornerMask080=mask
end
function M.project(S,spawn,move,car,hubs,q,t)
 local last=S.bayHardware080
 local job=S.job
 local opened=job and job.brake080 and job.task
 S.bayLugs080,S.bayLug080=nil,nil
 local i=opened and corners[job.task:sub(-2)]
 local h=i and hubs and hubs[i]
 local now
 if h and car then
  mask(S,car,i)
  local left=i%2==1
  local rot=left and q*quatFromEuler(0,0,math.pi) or q
  -- The stock wheel web and backing shield sit farther outboard than the
  -- project spindle. Clear the native web and keep the tool and stud planes
  -- registered while this customer's wheel is in the player's hands.
  local web=i<=2 and .061 or .044
  local function at(x,y,z) return h+q*vec3((left and -1 or 1)*(x+web),y,z) end
  local op=job.op
  t[job.task]=at(op.x,op.y,op.z)
  local function place(m,x,y,z,n)
   local key="bay080_"..m..(n or "")
   if not S.objects[key] then spawn(key,m) end
   move(key,at(x,y,z),rot)
   now=now or {}
   now[key]=true
  end
  local phase=job.phase
  if op.id=="loosen" or op.id=="tighten" or op.id=="wheelOff" then
   -- Use the same cap-free wheel and stud positions as project servicing.
   local tire=profile.rim500(i,1).options[1]
   local m=left and tire.service or tire.rightService or tire.service
   local rim=quatFromEuler(0,(left and 1 or -1)*math.pi*.5,0)*q
   local function put(key,model,p)
    key="bay080_"..key.."_"..model
    if not S.objects[key] then spawn(key,model) end
    move(key,p,rim)
    now=now or {}
    now[key]=true
   end
   put("wheel",m,h)
   local digits=levels(job)
   local seats=showroom and showroom.seats(m)
   local axis=q*vec3(left and -1 or 1,0,0)
   local face=h+axis*profile.wheelFace
   t[job.task]=face
   if op.id~="wheelOff" then S.bayLugs080={} end
   for n=1,5 do
    local a=(n-1)*math.pi*.4
    local num=tonumber(digits:sub(n,n))
    local seat=seats and seats[n]
    local p=seat and h+rim*vec3(seat.x,seat.y,seat.z) or face+q*vec3(0,.057*math.sin(a),.057*math.cos(a))
    if num>0 then p=p+axis*((3-num)*.004) end
    put("lug"..n,num>0 and "u5lug" or "u5stud160",p)
    if S.bayLugs080 then S.bayLugs080["nut"..n]=p+axis*(num>0 and .011 or -.003) end
   end
  elseif i<=2 then
   place("r6hub1",-.037,0,0)
   place("r6160Castle",-.007,0,0)
   local scored=phase<=6 and cond180.mesh("r6disc1",3) or "r6disc1"
   if phase~=7 then place(scored,-.036,0,0) end
   if phase<=6 and scored=="r6disc1" then place("r80Score1",-.036,0,0) end
   local hang=phase>=6 and phase<=9
   place(left and "r80caliperL1" or "r6caliper1",-.031,hang and -.188 or -.115,hang and .121 or .019)
   place(left and "r6hose1L" or "r6hose1",-.058,hang and -.200 or -.127,hang and .16 or .058)
   place("r6bleed",-.016,hang and -.188 or -.115,hang and .194 or .092)
   if phase<6 then place("wear513Pad1",-.031,-.115,.019)
   elseif phase>=9 then place("r6pad1",-.031,-.115,.019) end
   if phase<=3 or phase>=11 then place("r6160Stud",.022,left and -.106 or -.124,.064,1) end
   if phase<=4 or phase>=12 then place("r6160Stud",.022,left and -.106 or -.124,-.026,2) end
  else
   place("r6rearHub1",-.046,0,0)
   place("r6cylinder1",-.048,0,.079)
   place(phase==5 and "r80shoeLoose" or phase==6 and "r80shoeFresh" or phase<6 and "wear513Shoe1" or "r6shoe1",-.048,0,0)
   if phase<=3 or phase>=9 then place("r6drum1",-.024,0,0) end
  end
 elseif S.cornerMask080 then restore(S,car) end
 for key in pairs(last or {}) do
  if not (now and now[key]) and S.objects[key] then move(key,S.centre-vec3(0,0,36),S.rot) end
 end
 S.bayHardware080=now
end
return M
