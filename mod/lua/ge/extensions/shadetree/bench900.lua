-- Service casting swaps reuse the installed origin, rotation and hood-height scale.
local M={}
local loc={bowl1={0,.121,.067},bowl2={0,-.121,.067},float1={0,.107,.096},float2={0,-.107,.096},jets1={-.022,.076,.037},jets2={-.022,-.076,.037},valve={0,.077,.056}}
function M.place(S,k,p,r,scale,spawn,move,hidden)
 local d=S.data
 local m=d.meter900 and d.meter900[k]
 local id="bench900"..k
 local active=m and (m.bowl1 or m.bowl2 or m.jets1 or m.jets2 or m.valve)
 if not active and not S.objects[id] then return end
 local function part(key,mesh,on,a,b,full)
  if not S.objects[key] and on then spawn(key,mesh) end
  if S.objects[key] then move(key,on and a or hidden,b,full and 1 or scale) end
 end
 local twin=k=="quad" and S.twin900
 if active then move(k,hidden,r,scale) end
 if k=="quad" then part(id.."pair","quad",active and twin,p+r*vec3(0,-.139,0),r) end
 if twin then p=p+r*vec3(0,.139,0) end
 part(id,k.."Meter900",active,p,r)
 for i=1,k=="quad" and 2 or 1 do
  local s=i==1 and 1 or -1
  local a=p+r*vec3(0,s*(k=="quad" and .074 or .064),.037*scale)
  local q=i==1 and r or quatFromEuler(0,0,math.pi)*r
  local tray=S.bench+S.rot*vec3(-.699,({carb=.451,sport=.087,quad=-.277})[k],.01)
  part(id.."tray","tray900",active,tray,S.rot,true)
  part(id.."stack"..i,k.."Bowl900"..i,active and m["bowl"..i],tray+S.rot*vec3(-s*.114,-s*.074,-.008),S.rot,true)
  part(id.."loose"..i,"jets900",active and m["jets"..i],tray+S.rot*vec3(-s*.114,-.083,.014),S.rot,true)
  if i==1 then part(id.."valve","pv900",active and m.valve,tray+S.rot*vec3(-.073,-.082,.021),S.rot,true) end
  part(id.."B"..i,k.."Bowl900"..i,active and not m["bowl"..i],p,r)
  part(id.."J"..i,"jets900",active and not m["jets"..i],a,q)
  if i==1 then part(id.."P","pv900",active and not m.valve,a+r*vec3(0,0,.019*scale),q) end
 end
end

-- One set of centres drives the meshes, wheel, fallback and prompts.
local screws={mixL="needleL180",mixR="needleR180",idle="idle180"}
local labels={mixL="Left mixture",mixR="Right mixture",idle="Idle stop",clamp="Distributor hold-down",timing="Distributor"}
local function advance(d)
 return shadetree_efi120 and shadetree_efi120.initial(d)
end
local function turns(t,id) return t[id] or t.mix or 1.5 end
function M.mount180(S,q,spawn,move,hidden)
 local a=S.adjust180 or {}
 S.adjust180=a;S.axis180=q
 local d=S.data
 local t=d.tune or {}
 local k=shadetree_assembly.installed(d)
 local carb=k and not (shadetree_efi120 and shadetree_efi120.installed(d))
 local scale=S.stack800 or 1
 local function at(x,y,z)
  return S.pos[k]+q*vec3(x,y+(S.twin900 and .139 or 0),z*scale)
 end
 local function place(key,model,p,r,scaleZ)
  if p and not S.objects[key] then spawn(key,model) end
  if S.objects[key] then move(key,p or hidden,r or q,scaleZ) end
 end
 -- Keep the needle heads above the fuel crossover and clear of the
 -- breather tube. The stop sits inboard of the secondary linkage.
 local h=k=="quad" and .061 or .060
 for id,mesh in pairs(screws) do
  local r,p
  if carb then
   if id=="idle" then
    local ticks=(t.idle or 0)/25
    p=at(.096,-.027,.068-.00035*ticks)
    r=quatFromEuler(0,0,ticks*.785398)*q
   else
    local side=id=="mixL" and -1 or 1
    local n=turns(t,id)-1.5
    p=at(side*(.085+.002*n),h,.071)
    r=quatFromEuler(-side*n*2*math.pi,0,0)*q
   end
  end
  a[id]=p
  place("adjust180"..id,mesh,p,r,scale)
 end
 place("adjust180stop","stop180",carb and at(-.010,0,0),q,scale)
 local has=d.spark.dist
 local loose=d.spark.loose180
 local free=loose and d.spark.free186
 a.clamp=has and S.mount+q*vec3(-.078,-.299,free and -.062 or loose and -.072 or -.078) or nil
 a.timing=has and S.mount+q*vec3(0,-.315,d.spark.cap and .012 or -.055) or nil
 place("adjust180clamp","lock180",a.clamp,loose and quatFromEuler(0,0,free and 3.04 or 1.52)*q or q)
end
local function tool180(S)
 if S.bare10 or S.timingLight then return "hands" end
 local c=shadetree_tools1000.current(S.data)
 if c.tool=="flat" then return "flat" end
 if c.size=="9/16" and (c.tool=="combo" or c.tool=="ratchet") then return "spanner" end
end
local function fits180(tool,id)
 return tool==(id=="clamp" and "spanner" or id=="timing" and "hands" or "flat")
end
local function behindHood180(S,eye)
 if S.transfer and S.transfer.stage=="stand" then return false end
 -- The static scene ray ignores the vehicle. Reject views through the cowl
 -- or from the windshield side of the raised hood before testing a screw.
 return S.hood180=="closed" or S.hood180=="open" and (eye-S.mount):dot(S.axis180*vec3(0,1,0))<-.26
end
function M.pick180(S,eye,f)
 if not S.adjust180 or not S.rear1000 or S.grip10 or S.hand or S.carry or S.truck700 or S.hold or S.driver105
  or S.under and shadetree_direct1000.tied192(S) or S.coach or S.spray or S.diagnosis or S.maintenance or S.bench900 or S.inspect806 or S.hoist140 or S.orbit or S.measure
  or S.transfer and S.transfer.stage~="stand" or S.fluids1000 and S.fluids1000.held then return end
 local best,key=math.huge
 local q=S.axis180
 local rel=eye-S.mount
 local x,h=rel:dot(q*vec3(1,0,0)),rel:dot(q*vec3(0,0,1))
 if not S.transfer and h<-.025 or behindHood180(S,eye) then return end
 local tool=tool180(S)
 for id,p in pairs(S.adjust180) do
  local v=p-eye
  local depth=v:dot(f)
  if depth>.025 and depth<2.1 then
   local miss=(v-f*depth):length()
   local fit=fits180(tool,id)
   local radius=id=="timing" and .035 or fit and math.min(.021,.012+.009*depth) or .010
   local visible=(id~="mixL" or x<-.045) and (id~="mixR" and id~="idle" or x>.045)
   if id=="clamp" and x>.16 or screws[id] and shadetree_assembly.top(S.data)>1 then visible=false end
   if id=="timing" and not (S.timingLight or S.data.spark.loose180) then
    -- During assembly the same spot is the rotor or cap seat. Preserve
    -- the normal E prompt until a connected lead retains the cap.
    local wired=false
    for _,plug in ipairs(S.data.spark.wires or {}) do if plug>0 then wired=true;break end end
    if not S.data.spark.cap or not wired then visible=false end
   end
   if S.timingLight and id~="timing" then visible=false end
   if visible and miss<radius and miss<best then
    local service=shadetree_service
    local open=not service or
      (not service.clearFender180 or service.clearFender180(S,eye,p)) and
      (not service.clearIntake180 or service.clearIntake180(S,eye,f,p))
    if open and (not castRayStatic or castRayStatic(eye,f,depth)+.035>=depth) then key,best=id,miss end
   end
  end
 end
 -- The front nuts are close to the screw faces. Keep the nearer,
 -- better-centred fastener when looking down at the flange.
 if key and screws[key] and S.pos and not S.test806 then
  local up=q*vec3(0,0,.01)
  for i=1,4 do
   local p=S.pos["bolt"..i]
   if p then
    local v=p+up-eye
    if (v-f*v:dot(f)):length()<best then return end
   end
  end
 end
 return key,tool
end
-- Open arcs frame the selected slot without covering its direction of turn.
-- Draw at the part, so the brace and bodywork still occlude the highlight.
function M.focus180(S,id,tool)
 local p=S.adjust180[id]
 if not p or not debugDrawer or not debugDrawer.drawLine then return end
 local toEye=core_camera.getPosition()-p
 local distance=toEye:length()
 if distance<.055 then return end
 local v=toEye:normalized()
 local x=v:cross(vec3(0,0,1))
 if x:length()<.01 then x=vec3(1,0,0) else x=x:normalized() end
 local y=v:cross(x)
 local c=fits180(tool,id) and ColorF(.22,1,.73,1) or ColorF(1,.69,.21,1)
 local center=p+v*(id=="timing" and .064 or .012)
 local r=id=="timing" and .058 or math.max(id=="clamp" and .015 or .010, .019*distance)
 for j=0,3 do
  local last
  for i=1,7 do
   local a=(j*8+i)*math.pi/16
   local nextP=center+x*(r*math.cos(a))+y*(r*math.sin(a))
   if last then debugDrawer:drawLine(last,nextP,c) end
   last=nextP
  end
 end
end
function M.prompt180(S,id,tool)
 local d=S.data
 local t=d.tune or {}
 local loose=d.spark.loose180
 local name=labels[id]
 if screws[id] and shadetree_assembly.top(d)>1 then return name,"Remove the air cleaner and base" end
 if id=="timing" then
  if advance(d) then return name,"EFI controls timing" end
  name=string.format("Distributor   %d deg BTDC",d.spark.timing)
  if not loose then return name,"Loosen the hold-down beside the shaft" end
  return name,tool=="hands" and "Scroll up advance / down retard    Then secure clamp" or "Tab   Empty hands to rotate"
 elseif id=="clamp" then
  local tip=d.spark.free186 and "Scroll up to clamp" or loose and "Scroll down to loosen   /   Up to lock timing" or "Scroll down to loosen"
  return shadetree_tools1000.panel194(S,"stand194","clamp",d.spark.free186 and 0 or loose and 1 or 3,{tip=tip})
 elseif id=="idle" then
  name=name..string.format("   %+d rpm",t.idle or 0)
  return name,tool=="flat" and "Scroll up faster / down slower" or "Tab   Screwdriver"
 end
 return name..string.format("   %.4g turns",turns(t,id)),tool=="flat" and "Scroll up leaner / down richer" or "Tab   Screwdriver"
end
function M.turn180(S,id,delta)
 if delta~=1 and delta~=-1 or not labels[id] or not S.adjust180[id] then return false,"Aim at the adjustment" end
 local d=S.data
 local tool=tool180(S)
 if screws[id] and shadetree_assembly.top(d)>1 then return false,"Remove the air cleaner and base" end
 if not fits180(tool,id) then local _,why=M.prompt180(S,id,tool);return false,why end
 if id=="clamp" then
  -- Three stops: tight, slack enough to turn the housing for timing, and
  -- backed off so the distributor lifts out.
  local s=d.spark
  if delta<0 and s.loose180 then
   if s.free186 then return false,"Already off" end
   s.free186=true
   return true,"Clamp swung clear of the base"
  end
  if delta>0 and s.free186 then s.free186=nil;return true,"Clamp on the base   /   Still slack enough to set timing" end
  if delta>0 and not s.loose180 then return false,"Already tight" end
  s.loose180=delta<0 or nil
  return true,delta<0 and "Empty hands   /   Scroll on distributor to rotate" or "Distributor locked"
 elseif id=="timing" then
  if advance(d) then return false,"EFI controls timing" end
  if not d.spark.loose180 then return false,"Loosen the distributor hold-down first" end
  return shadetree_assembly.sparkAction(d,"timing",delta)
 end
 return shadetree_metering900.act(d,id,id=="idle" and delta or -delta)
end
function M.wheel180(S,cmd,delta)
 if cmd~="scroll" and cmd~="wheelFallback" and (cmd~="use" or delta==0) then return end
 if S.timingLight and cmd=="use" and S.rear1000 then
  if behindHood180(S,core_camera.getPosition()) then return false,"Stand beside the open hood" end
  return M.turn180(S,"timing",delta)
 end
 local id=M.pick180(S,core_camera.getPosition(),core_camera.getForward())
 if not id then
  if S.timingLight and S.rear1000 then return false,"Aim at the distributor" end
  return
 end
 local ok,msg=M.turn180(S,id,delta)
 if ok then
  S.stroke106={age=0,delta=delta,kind="adjust",id=id}
  if shadetree_spark then shadetree_spark.sound(id=="timing" and "click" or "turn") end
 end
 return ok,(not ok or id=="clamp") and msg or nil
end
function M.target(S,eye,f,draw)
 local d=S.data
 local k=shadetree_assembly.installed(d)
 if not k or not S.pos[k] then return end
 local min,t=2,nil
 for _,a in ipairs(shadetree_metering900.targets(d)) do
  local l=loc[a.id]
  local x,y,z=a.x,a.y,a.z
  if l then x,y,z=unpack(l);if k~="quad" then y=y-.01 end end
  if a.off and a.id:sub(1,4)=="bowl" then x=.053 end
  local p=S.pos[k]+S.rot*vec3(x,y+(S.twin900 and a.id~="timing" and a.id~="limit" and .139 or 0),z*(S.stack800 or 1))
  if a.id=="timing" or a.id=="advance" or a.id=="curve" or a.id=="vac" or a.id=="limit" then p=S.mount+S.rot*vec3(x,y,z) end
  p=S.adjust180 and S.adjust180[a.id] or p
  local v=p-eye
  local along=v:dot(f)
  if along>.025 and along<2.1 and (a.id~="timing" or d.spark.dist) then
   local dist=(v-f*along):length()
   local score=dist+.006*along
   if dist<.014+.02*along and score<min then min,t=score,a end
   if draw and dist<.28 then debugDrawer:drawSphere(p,.004,a.off and ColorF(1,.55,.14,.9) or ColorF(.18,.84,.86,.9)) end
  end
 end
 return t
end
function M.office(S,centre,spawn,move)
 if S.loft130 then return end
 local d=S.data
 if not centre or not d or not shadetree_clock600 then return end
 local q=S.rot
 local b=d.business or {}
 local c=b.club900
 local t=shadetree_clock600.minutes(d)
 local n=0
 if c then for _ in pairs(c.trophies or {}) do n=n+1 end end
 local stamp=t*100+n*4+(c and #c.pinned or 0)+(S.rear1000 and .5 or 0)
 if S.office900==stamp then return end
 S.office900=stamp
 local function put(m,x,y,z,a)
  if not S.objects[m] then spawn(m) end
  local origin=S.loft130 and centre+q*shadetree_loft130.offset(centre,m=="benchCard111" and "chest" or "office") or centre
  if S.loft130 and m~="benchCard111" and m~="clubRoom900" then x=shadetree_loft130.roomX(x) end
  move(m,origin+q*vec3(x,y,z),a and quatFromEuler(0,a,0)*q or q)
 end
 put("clubRoom900",0,0,0)
 if S.rear1000 and not S.loft130 then put("benchCard111",4.57,-1.04,1.141) end
 put("clubMinute900",-9.23,3.302,2.18,t%60*math.pi/30)
 put("clubHour900",-9.23,3.32,2.18,t%720*math.pi/360)
 put("clubPin900",-10.018,3.321,2.135-(shadetree_clock600.day(d)-1)*.109)
 for i=1,3 do
  local name="clubCup900"..i
  if n>=i or S.objects[name] then put(name,-11.96+(i-2)*.42,3.236,n>=i and 1.354 or -30) end
 end
end
return M
