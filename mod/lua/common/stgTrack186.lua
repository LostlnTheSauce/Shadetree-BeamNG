-- 1.8.6: track parts are parts. Line lock, two-step, proportioning valve and
-- a pair of traction bars come in a box, are bolted on by hand and are set at
-- the part itself. They belong to the car, so everything lives in the running
-- gear record: track.own says it was paid for, track.fit186 what is off,
-- loose, unplugged or uneven. No fit186 is fitted, tight and plugged in, so
-- cars from before keep what they had. Sources: docs/RealParts186-bay.md.
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
-- key, owned as, label, fasteners as size, Nm, name
local flare,screw,nut,strap={"3/8",15,"Brake line nut"},{"flat",3,"Mounting screw"},{"3/4",80,"Traction bar nut"},{"5/8",40,"Strap nut"}
local list={
 {"trackLock","lineLock","Line lock solenoid",{flare,flare}},
 {"trackStep","twoStep","Two-step box",{screw,screw}},
 {"trackValve","valve","Proportioning valve",{flare,flare}},
 {"trackBarL","traction","Left traction bar",{nut,nut,strap}},
 {"trackBarR","traction","Right traction bar",{nut,nut,strap}}
}
local index={}
for _,r in ipairs(list) do index[r[1]]=r end
local plugs={trackLock=true,trackStep=true}
local function running(d) local v=d.vehicle600;return type(v)=="table" and v.running or nil end
local function state(r) return r and type(r.track)=="table" and r.track.fit186 or nil end
local function own(r,k) return r and type(r.track)=="table" and r.track.own and r.track.own[index[k][2]]==true or false end
-- Bars need leaf springs under them. On links they stay in the shop, a car
-- that already had them keeps them on paper and nothing hangs there.
local function leaves(r) local n=r.parts and r.parts.leaf3;return n==nil or n>0 and n<3 end
local function on(r,k)
 local s=state(r)
 return own(r,k) and not (s and s.off and s.off[k]) and (k:sub(1,8)~="trackBar" or leaves(r))
end
local function edit(r) r.track.fit186=r.track.fit186 or {};return r.track.fit186 end
local function put(r,field,k,v)
 local s=edit(r)
 s[field]=s[field] or {};s[field][k]=v
 if not next(s[field]) then s[field]=nil end
 if not next(s) then r.track.fit186=nil end
end
-- What the store calls it. Bars count when at least one is on.
function M.fitted(r,what)
 for _,x in ipairs(list) do if x[2]==what and on(r,x[1]) then return true end end
 return false
end
function M.keys(what) local out={};for _,x in ipairs(list) do if x[2]==what then out[#out+1]=x[1] end end;return out end
function M.boxed(r,what) for _,k in ipairs(M.keys(what)) do put(r,"off",k,"new") end end
function M.forget(r,k) if state(r) then put(r,"off",k,nil) end end
local function mesh(k) return k:sub(1,8)=="trackBar" and "trackBar186" or k.."186" end
function M.mesh(what) return mesh(M.key(what)) end
function M.key(what) for _,x in ipairs(list) do if x[2]==what then return x[1] end end end
function M.parts120(d)
 local r=running(d)
 local out={}
 if not r or type(r.track)~="table" then return out end
 local s=state(r)
 for _,x in ipairs(list) do
  local k=x[1]
  if own(r,k) then
   out[#out+1]={kind="service",id=k,key=k,model=mesh(k),label=x[3],title=x[3],owned=true,
    -- A bar taken off for a four-link is off, not lost.
    installed=not (s and s.off and s.off[k]),stock230=s and s.off and s.off[k]==true or nil,soft=true}
  end
 end
 return out
end
local function split(id) local k,i=tostring(id):match("^fix(track%a+)(%d)$");return k,tonumber(i) end
function M.spec(id)
 local k,i=split(id)
 local a=k and index[k] and index[k][4][i]
 if a then return {size=a[1],torque=a[2],label=a[3]..(k:sub(1,8)=="trackBar" and i==3 and "" or " "..i)} end
end
function M.level(d,id)
 local k,i=split(id)
 local r=running(d)
 if not k or not index[k] or not index[k][4][i] or not on(r,k) then return end
 local s=state(r)
 return s and s.stops and s.stops[id] or 3
end
local function open(r,k)
 local s=state(r)
 if not s or not s.stops or not on(r,k) then return 0 end
 local n,c=0,#index[k][4]
 for i=1,c do n=n+3-(s.stops["fix"..k..i] or 3) end
 return n/(3*c)
end
local function wired(r,k) local s=state(r);return not (s and s.plug and s.plug[k]) end
-- A nut just off its seat draws air while it is loose (see packet). One more
-- turn opens the line, and then it has to be bled.
local lines={trackLock={1,2},trackValve={3,4}}
local function air(r,k)
 for _,i in ipairs(lines[k] or {}) do
  if type(r.air)=="table" then r.air[i]=true end
  if r.bubbles080 then r.bubbles080["bleed"..i]=nil end
 end
end
local function changed(r) if type(r.revision)=="number" then r.revision=(r.revision+1)%1000000000 end end
function M.turn(d,id,delta)
 local n=M.level(d,id)
 if not n or delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 if n+delta<0 or n+delta>3 then return false,n==0 and "Already loose" or "Already tight" end
 local r=running(d)
 local k=split(id)
 put(r,"stops",id,n+delta<3 and n+delta or nil)
 if lines[k] and delta<0 and n==2 then air(r,k) end
 changed(r)
 return true,M.spec(id).label.."   "..(n+delta).."/3"
end
function M.block(d,k)
 local r=running(d)
 if plugs[k] and wired(r,k) then return "It is still plugged in" end
 local left,name=0
 for i,a in ipairs(index[k][4]) do if (M.level(d,"fix"..k..i) or 0)>0 then left=left+1;name=name or a[3] end end
 if left>0 then return name..(left>1 and "s" or "").."   /   "..left.." still on" end
end
local function side(k) return k=="trackBarL" and 3 or k=="trackBarR" and 4 or nil end
function M.fit120(d,row,want)
 local k=row.id
 local r=running(d)
 if not own(r,k) or (not on(r,k))~=want and leaves(r) then return false,"Check the mount" end
 local i=side(k)
 if want then
  if k=="trackLock" and (r.parts.master==0 or r.loose.master) then return false,"The master cylinder it hangs on is not bolted up" end
  if k=="trackValve" and r.parts.master==0 then return false,"No master cylinder to run the line from" end
  if i then
   if not leaves(r) then return false,"Nothing here to bolt it to without a leaf spring" end
   if r.parts["leaf"..i]==0 or r.parts.axle==0 then return false,"The spring and axle have to be there first" end
   if r.parts.rearShock3==8 or r.parts.rearShock4==8 then return false,"The ladder bar is in the way" end
   for j=i==3 and 1 or 3,i==3 and 2 or 4 do
    if shadetree_running600 and shadetree_running600.level186 and shadetree_running600.level186(d,"axle",j)<3 then return false,"The U-bolt nuts under it have to be tight first" end
   end
  end
 else
  local why=M.block(d,k)
  if why then return false,why end
 end
 put(r,"off",k,not want or nil)
 for n=1,#index[k][4] do put(r,"stops","fix"..k..n,want and 0 or nil) end
 if plugs[k] then put(r,"plug",k,want or nil) end
 air(r,k);changed(r)
 return true,index[k][3]..(want and "   /   In place, loose" or "")
end
-- The bar's rear plate hangs on the same studs as the spring.
function M.holds(r,slot,j)
 if not r or not r.track then return end
 local i=slot=="leaf3" and 3 or slot=="leaf4" and 4 or nil
 if slot=="axle" then
  if j then i=j<=2 and 3 or 4
  else i=on(r,"trackBarL") and 3 or on(r,"trackBarR") and 4 or nil end
 end
 if i and on(r,i==3 and "trackBarL" or "trackBarR") then return "The traction bar is bolted on over it" end
 if slot=="master" and on(r,"trackLock") then return "The line lock hangs on its stud" end
end

-- Settings, made at the part ------------------------------------------------------
local function preload(r,k)
 local s=state(r)
 return s and s.pre and s.pre[k] or r.track.preload or 0
end
local function clicks(n) return n==0 and "Gap under the spring eye" or n==6 and "Hard against the spring eye" or n.." turn"..(n>1 and "s" or "").." up" end
local tools={
 trackStepDial={"trackStep",function(r) return "Launch limit   /   "..(r.track.launch or 4500).." rpm" end,
  function(r,delta)
   local n=(r.track.launch or 4500)+(delta>0 and 250 or -250)
   if n<2500 or n>6500 then return false end
   r.track.launch=n;return true
  end},
 trackValveKnob={"trackValve",function(r) local n=r.track.valve or 0;return "Rear brakes   /   "..(n==0 and "Middle" or string.format("%d click%s %s",math.abs(n),math.abs(n)>1 and "s" or "",n>0 and "more" or "less")) end,
  function(r,delta)
   local n=(r.track.valve or 0)+(delta>0 and 1 or -1)
   if n<-10 or n>10 then return false end
   r.track.valve=n;return true
  end}
}
for _,k in ipairs({"trackBarL","trackBarR"}) do
 tools[k.."Snub"]={k,function(r) return "Preload bolt   /   "..clicks(preload(r,k)) end,
  function(r,delta)
   local n=preload(r,k)+(delta>0 and 1 or -1)
   if n<0 or n>6 then return false end
   local a,b=preload(r,"trackBarL"),preload(r,"trackBarR")
   if k=="trackBarL" then a=n else b=n end
   r.track.preload=math.floor((a+b)/2)
   if a==b then put(r,"pre","trackBarL",nil);put(r,"pre","trackBarR",nil)
   else put(r,"pre","trackBarL",a);put(r,"pre","trackBarR",b) end
   return true
  end}
end
local function plugLabel(r,k) return (k=="trackLock" and "Button lead" or "Two-step plug").."   /   E   "..(wired(r,k) and "Pull apart" or "Push together") end
function M.label(d,id)
 local r=running(d)
 local a=tools[id]
 if a and on(r,a[1]) then return a[2](r).."   /   Scroll" end
 local k=id:match("^(track%a+)Plug$")
 if k and index[k] and on(r,k) then return plugLabel(r,k) end
 if index[id] and on(r,id) then return index[id][3].."   /   "..(M.block(d,id) or "E   Remove") end
end
-- nil leaves the press to the ordinary part handling.
function M.act(S,id,delta)
 local r=running(S.data)
 local a=tools[id]
 if a then
  if not on(r,a[1]) then return false,"Nothing to turn" end
  if delta==0 then return false,"Scroll to turn" end
  if not a[3](r,delta) then return false,"End of its travel" end
  changed(r);S.stroke106={age=0,delta=delta>0 and 1 or -1}
  local y=shadetree_systems
  if y and y.sound then y.sound("relay",.10,2.1) end
  return true,a[2](r)
 end
 local k=id:match("^(track%a+)Plug$")
 if k and plugs[k] then
  if not on(r,k) then return false,"Nothing to plug in" end
  if delta~=0 then return false,"Use E at the plug" end
  put(r,"plug",k,wired(r,k) or nil);changed(r)
  local y=shadetree_systems
  if y and y.sound then y.sound("click") end
  return true,plugLabel(r,k)
 end
 if index[id] and delta~=0 then return false,"Scroll on a fastener" end
end
local tips={trackLock="On the stud beside the master cylinder, left side of the firewall",trackValve="Beside the master cylinder, left side of the firewall",
 trackStep="Flat on the firewall, right side of the engine bay",trackBar="Under the leaf spring, plate against the U-bolt nuts   /   Raise the car"}
function M.hint(key) return tips[key] or tips[tostring(key):sub(1,8)] end

-- What the car feels --------------------------------------------------------------
-- A loose joint lets air in for as long as it is loose. An unplugged box does
-- nothing. A bar that moves on its studs plants nothing.
function M.packet(d,p)
 local r=running(d)
 if not r or not r.track then return end
 local t=p.track
 -- The button on the car works it, the old laptop switch is gone.
 if shadetree_race120 then t.lock=false end
 if not state(r) then return end
 for k,a in pairs(lines) do
  if open(r,k)>0 and p.air then for _,i in ipairs(a) do p.air[i]=true end end
 end
 if not M.works(d,"twoStep") then t.launch=0 end
 local sum=0
 for _,k in ipairs({"trackBarL","trackBarR"}) do if on(r,k) and open(r,k)<.34 then sum=sum+preload(r,k) end end
 if t.preload>0 or sum>0 then t.preload=math.floor(sum/2) end
end
-- Whether the button or the box really does something. The switch still turns.
function M.works(d,what)
 local r=running(d)
 local k=M.key(what)
 return k~=nil and on(r,k) and wired(r,k) and (k~="trackLock" or open(r,k)<.34)
end
-- 0 quiet to 1. Joins the rattles of the engine bay.
function M.rattle(d)
 local r=running(d)
 if not state(r) then return 0 end
 local n=0
 for _,x in ipairs(list) do n=math.max(n,open(r,x[1])*(side(x[1]) and 1 or .5)) end
 return n
end
-- One started nut backs off another stop. True when it did.
function M.shake(d)
 local r=running(d)
 local s=state(r)
 for _,x in ipairs(list) do
  for i=1,#x[4] do
   local k="fix"..x[1]..i
   local n=s and s.stops and s.stops[k]
   if n and n>0 and n<3 then s.stops[k]=n-1;if lines[x[1]] then air(r,x[1]) end;changed(r);return true end
  end
 end
end
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
function M.valid(t)
 local s=t.fit186
 if s==nil then return true end
 if type(s)~="table" then return false end
 for f,a in pairs(s) do
  if type(a)~="table" or f~="off" and f~="stops" and f~="plug" and f~="pre" then return false end
  for k,v in pairs(a) do
   if f=="stops" then
    local x,i=split(k)
    if not x or not index[x] or not index[x][4][i] or not int(v,0,2) then return false end
   elseif not index[k] then return false
   elseif f=="off" and v~=true and v~="new" or f=="plug" and (v~=true or not plugs[k]) or f=="pre" and (not side(k) or not int(v,0,6)) then return false end
  end
 end
 return true
end

-- Drawing and aiming ----------------------------------------------------------------
local v3=function(a) return vec3(a[1],a[2],a[3]) end
-- Offsets from the master cylinder and from the rear axle, as modelled.
local C,W={-.082,.050,-.070},{-.152,.047,-.025}
local hang192=extensions and require("stgHang192") or dofile("mod/lua/common/stgHang192.lua")
function M.position(S,spawn,move,q,d)
 local r=running(d)
 local seen={}
 local any=S.centre and r and r.track and next(r.track.own or {})~=nil
 if not any and not S.trackModels186 then return end
 local own1=d==S.data
 local under=S.centre and S.centre-vec3(0,0,31)
 local function part(name,model,p,rot)
  local k="track186_"..name
  if not S.objects[k] then spawn(k,model) end
  move(k,p,rot);seen[k]=true
 end
 local chassis=shadetree_chassis
 local hubs=any and chassis and chassis.hubs and chassis.hubs(S) or {}
 if #hubs==4 then
  local R=S.rot
  local live=own1 and S.service and S.serviceTargets and not S.primary1000 and d.service and d.service.stage~="hoist"
  local function held(k) return own1 and S.grip10=="unit_"..k end
  local function target(k,p) S.serviceTargets[k]=p end
  local side1,front,down=quatFromEuler(0,-math.pi/2,0),quatFromEuler(math.pi/2,0,0),quatFromEuler(math.pi,0,0)
  local function bolt(k,i,p,axis,tip,model,rot,step,show)
   local n=M.level(d,"fix"..k..i)
   if not n then return end
   local x=p+R*(v3(axis)*((3-n)*(step or .0016)))
   part("fix"..k..i,model,x,quatFromEuler(0,0,n*1.5)*rot*R)
   if show then target("fix"..k..i,x+R*(v3(axis)*tip)) end
  end
  local m=(hubs[1]+hubs[2])*.5+R*vec3(-.394,-.602,.375)
  local top=live and S.hood180~="closed"
  local function plug(k,p,rot,drop)
   local loose=not wired(r,k)
   local x=loose and p+rot*v3(drop) or p
   part(k.."Lead","trackLead186",x,rot)
   if top then target(k.."Plug",x+rot*vec3(0,0,loose and -.006 or 0)) end
  end
  do
   local k,o="trackLock",m+R*v3(C)
   if on(r,k) then
    part(k,"trackLock186",o,R);part(k.."Line","trackLockLine186",m,R)
    bolt(k,1,o+R*vec3(.023,0,-.013),{1,0,0},.008,"flareNut186",side1,nil,top)
    bolt(k,2,o+R*vec3(0,.023,-.013),{0,1,0},.008,"flareNut186",front,nil,top)
    plug(k,o+R*vec3(-.030,.010,.025),R,{-.016,.014,-.034})
    if top then target(k,o+R*vec3(0,0,.040)) end
   elseif top and held(k) then target(k,o) end
   k,o="trackValve",m+R*v3(W)
   if on(r,k) then
    part(k,"trackValve186",o,R);part(k.."Line","trackValveLine186",m,R)
    local n=r.track.valve or 0
    part(k.."Knob","trackKnob186",o+R*vec3(0,0,.031-n*.0003),quatFromEuler(0,0,n*.6)*R)
    bolt(k,1,o+R*vec3(.018,0,.010),{1,0,0},.008,"flareNut186",side1,nil,top)
    bolt(k,2,o+R*vec3(0,.022,-.012),{0,1,0},.008,"flareNut186",front,nil,top)
    if top then target(k,o+R*vec3(0,.017,.012));target(k.."Knob",o+R*vec3(0,0,.042)) end
   elseif top and held(k) then target(k,o) end
  end
  -- The box is screwed to the body, the wheels may hang lower.
  local bay=d.service and d.service.stage~="vehicle" and S.carBay181
  local bm,bq=S.mount,q
  if bay then bm,bq=bay.mount,bay.q elseif d.service and d.service.stage~="vehicle" then bm=nil end
  if bm then
   local k,o="trackStep",bm+bq*vec3(.44,-.397,.005)
   if on(r,k) then
    part(k,"trackStep186",o,bq)
    local n=r.track.launch or 4500
    for i=1,2 do
     local digit=i==1 and math.floor(n/1000) or n%1000/100
     part(k.."Dial"..i,"trackDial186",o+bq*vec3(i==1 and .008 or -.026,.0392,.004),quatFromEuler(0,0,math.pi+digit*math.pi/5)*front*bq)
    end
    for i=1,2 do
     local s=i==1 and .066 or -.066
     local n=M.level(d,"fix"..k..i)
     local x=o+bq*vec3(s,.0026+(3-n)*.0016,0)
     part("fix"..k..i,"screw186",x,quatFromEuler(0,0,n*1.5)*front*bq)
     if top then target("fix"..k..i,x+bq*vec3(0,.004,0)) end
    end
    plug(k,o+bq*vec3(.030,.021,-.062),bq,{.012,.016,-.030})
    if top then target(k.."Dial",o+bq*vec3(-.009,.046,.004));target(k,o+bq*vec3(-.020,.038,-.026)) end
   elseif top and held(k) then target(k,o+bq*vec3(0,.02,0)) end
  end
  local rear=(hubs[3]+hubs[4])*.5
  local low=live and under180.raised(S)
  for i=3,4 do
   local k=i==3 and "trackBarL" or "trackBarR"
   local s=i==3 and -1 or 1
   local dz=r.parts and r.parts["leaf"..i]==2 and -.010 or 0
   local o=rear+R*vec3(s*.574,0,dz)
   -- The nose of the bar stays under the front spring eye as the axle hangs.
   local bow=hang192.bow(hang192.drop(S,hubs[i]),.612)
   local tip=o+R*vec3(0,0,-.112)
   local swing=hang192.link(tip,tip+R*vec3(0,.612,0),R*vec3(0,0,1),bow)
   if on(r,k) then
    part(k,"trackBar186",swing(o,R));part(k.."Strap","trackStrap186",swing(o-R*vec3(0,0,dz),R))
    local n=preload(r,k)
    local z=-.0499+n*.0018
    part(k.."Snub","trackSnub186",swing(o+R*vec3(0,.612,z),quatFromEuler(0,0,n*1.1)*R))
    for j=1,2 do
     local y=j==1 and -.049 or .049
     bolt(k,j,o+R*vec3(s*.036,y,-.145),{0,0,-1},.008,"trackNut186",down,.0025,low)
     -- The inner nut of each pair turns with the outer one.
     local b=M.level(d,"fix"..k..j)
     part("fix"..k..j.."i","trackNut186",o+R*vec3(-s*.036,y,-.145-(3-b)*.0025),quatFromEuler(0,0,b*1.5)*down*R)
    end
    bolt(k,3,(swing(o+R*vec3(s*.037,.515,-.1119))),{0,0,-1},.008,"holdNut186",down,.0022,low)
    local b=M.level(d,"fix"..k..3)
    part("fix"..k.."3i","holdNut186",swing(o+R*vec3(-s*.037,.515,-.1119-(3-b)*.0022),quatFromEuler(0,0,b*1.5)*down*R))
    if low then target(k,(swing(o+R*vec3(0,.26,-.157))));target(k.."Snub",(swing(o+R*vec3(0,.612,z-.068)))) end
   elseif low and held(k) then target(k,o+R*vec3(0,.10,-.165)) end
  end
 end
 for k in pairs(S.trackModels186 or {}) do if not seen[k] and S.objects[k] then move(k,under or vec3(0,0,-31),S.rot or q) end end
 S.trackModels186=next(seen) and seen or nil
end
return M
