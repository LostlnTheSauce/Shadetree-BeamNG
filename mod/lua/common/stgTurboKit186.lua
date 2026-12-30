-- 1.8.6 single turbo kit, bolted up by hand: where every piece sits, its real
-- fasteners, what is physically in the way, and what a loose or missing piece
-- does to a running engine. Metres in the carb pad frame of turbo186.py.
-- See docs/RealParts186-turbo.md. State lives in catalog900.turbo.
local T={}
local aim=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local cond=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local min,max=math.min,math.max
-- key, name, price, seat, note, size
T.list={
 {"turboHot130","Crossover with 44 mm wastegate",480,{-.392,.3825,-.091},"Joins both exhaust manifolds under the engine and carries the gas up to the turbo. Two band clamps. Works with factory manifolds and both header styles. Four psi gate spring."},
 {"turbo62130","Apex 62 street turbo",890,{-.392,.4365,.002},"Early spool. Four-bolt foot, oil in on top, drain below. Goes in front of the left bank.",62},
 {"turbo76130","Apex 76 street/strip turbo",1250,{-.392,.4365,.002},"Midrange response and less hot-side restriction on a modified 353 or 383.",76},
 {"turbo88130","Apex 88 race turbo",1695,{-.392,.4365,.002},"Late spool. Needs engine speed, displacement and a suitable launch ratio to earn its keep.",88},
 {"turboDrain130","Oil drain hose",48,{-.330,.440,-.200},"Lets the oil run back into the pan by its own weight. Two flange bolts and a clamp at the pan fitting."},
 {"turboDump130","Stainless downpipe",215,{-.392,.330,.002},"Three inch pipe from the turbine to the exhaust of the car. Band clamp at each end. The other pipe is closed with a cap."},
 {"turboCool130","Throttle hat with water-to-air core",465,{0,0,.120},"Seals the air horn and cools the charge. Redline EFI on a single 4V. Needs the air cleaner and spacer off."},
 {"turboValve130","Blow-off valve",107,{-.200,.285,.090},"Two bolts on the charge pipe. Lets trapped pressure out when you lift."},
 {"turboDial130","Boost controller",185,{-.370,.007,.058},"Box with a gauge and a knob on the inner fender. Two screws. Turn the knob to set 4 to 14 psi."},
 {"turboGasket186","T4 turbine gasket",16,{-.392,.3825,-.090},"Steel gasket between the crossover and the foot of the turbo."},
 {"turboFeed186","Braided oil feed line",31,{-.300,.330,.050},"From the oil pressure tee on the block to the top of the turbo. A swivel nut at each end."},
 {"turboPipe186","Charge pipe with couplers",160,{-.185,.340,.090},"From the compressor to the throttle hat. Two rubber couplers with four screw clamps."},
 {"turboHose186","Blow-off valve vacuum hose",12,{-.200,.150,.070},"Pushes on by hand between the valve and the intake."}
}
T.index={}
for i,r in ipairs(T.list) do T.index[r[1]]=r;r.slot=i end
T.sizes={"turbo62130","turbo76130","turbo88130"}
T.kitParts={"turboHot130","turboGasket186","turboFeed186","turboDrain130","turboDump130","turboCool130","turboPipe186","turboValve130","turboHose186","turboDial130"}

-- FASTENERS, relative to the seat of their piece.
local function set(points,label,o)
 local out={}
 for i,p in ipairs(points) do
  out[i]={p[1],p[2],p[3],side=p[4] and true or nil,yaw=p[4],size=p[5] or o.size,torque=o.torque or 12,mesh=p[6] or o.mesh,fixed186=o.fixed,
   label=(p[7] or label)..(#points>1 and not p[7] and " "..i or "")}
 end
 return out
end
local across=math.atan2(-.526,-.850)
local front=math.atan2(-.972,-.235)
local fixed={
 turboDrain130=set({{-.085,-.010,.1755,nil,"7/16","r6Screw","Drain flange bolt 1"},{-.039,-.010,.1755,nil,"7/16","r6Screw","Drain flange bolt 2"},
  {.114,-.122,-.3079,nil,"flat","turboWorm186","Drain hose clamp"}},"",{}),
 turboDump130=set({{-.049,.0165,.011,nil,nil,nil,"Turbine band clamp"},{.1065,-.862,-.486,nil,nil,nil,"Exhaust band clamp"}},"",{size="1/2",mesh="turboNut186",torque=14}),
 turboCool130=set({{0,0,.079}},"Throttle hat nut",{size="1/2",mesh="turboNut186"}),
 turboPipe186=set({{-.1277,.1268,.0208,front},{-.0948,.1188,.0230,front},{.0572,-.2197,.0861,across},{.0743,-.2473,.0963,across}},"Coupler clamp",{size="flat",mesh="turboWorm186",torque=5}),
 turboValve130=set({{-.007,-.030,.001,math.pi},{-.007,.030,.001,math.pi}},"Blow-off valve bolt",{size="7/16",mesh="r6Screw"}),
 turboDial130=set({{-.046,0,-.022},{.046,0,-.022}},"Controller screw",{size="flat",mesh="turboPan186",torque=5}),
 turboFeed186=set({{-.092,.0995,.008},{.218,-.021,-.168}},"Oil feed nut",{size="3/4",mesh="turboUnion186",torque=25})
}
local foot=set({{-.052,-.085,-.0774},{.052,-.085,-.0774},{-.052,-.023,-.0774},{.052,-.023,-.0774}},"Turbine flange bolt",{size="9/16",torque=45})
-- The bands close on the end of whichever manifold or header is on each side.
local ends={{.266,-.379,-.396},{.309,-.312,-.406},{.337,-.509,-.491}}
local bands={}
for a=1,3 do for b=1,3 do
 local l,r=ends[a],ends[b]
 bands[a..b]=set({{.392-l[1],l[2]-.3825,l[3]+.091},{.392+r[1],r[2]-.3825,r[3]+.091}},"Manifold band clamp",{size="1/2",mesh="turboNut186",torque=14,fixed=true})
end end
local function style(d,i)
 local a=d.aux and d.aux.fitted
 local n=a and a[i==1 and "left" or "right"] or 1
 return ends[n] and n or 1
end
T.style=style
function T.bolts(d,k)
 if k=="turboHot130" then return bands[style(d,1)..style(d,2)] end
 return T.index[k][6] and foot or fixed[k]
end

-- STATE.
local function state(d) return d and d.catalog900 and d.catalog900.turbo end
T.state=state
-- Before 1.8.6 one oil part was both lines and one cooler was hat and pipe.
local from={turboFeed186="turboDrain130",turboPipe186="turboCool130",turboHose186="turboValve130"}
local function sized(s)
 for _,k in ipairs(T.sizes) do if s and s.on[k] then return k end end
end
T.sized=sized
local function fitted(s,k)
 if not s then return false end
 if not s.v186 then
  if k=="turboGasket186" then return sized(s)~=nil end
  k=from[k] or k
 end
 return s.on[k]==true
end
T.fitted=fitted
function T.on(d,k) return fitted(state(d),k) end
local function stop(d,k,i)
 local t=d.bay1000 and d.bay1000.stops120
 return t and t["fix"..k..i] or 3
end
local function loose(d,k,i,j)
 if not (d.bay1000 and d.bay1000.stops120) then return 0 end
 local n=0
 for x=i,j do n=n+3-stop(d,k,x) end
 return n/(3*(j-i+1))
end
T.loose=loose
local function num(n,hi) return type(n)=="number" and n==n and n>=0 and n<=hi end
function T.valid(s)
 if type(s)~="table" or type(s.owned)~="table" or type(s.on)~="table" or type(s.psi)~="number" or s.psi%1~=0 or s.psi<4 or s.psi>14 then return false end
 for k,x in pairs(s.owned) do if x~=true or not T.index[k] then return false end end
 local n=0
 for k,x in pairs(s.on) do
  if x~=true or not s.owned[k] then return false end
  if T.index[k][6] then n=n+1 end
 end
 if s.v186~=nil and s.v186~=1 or s.dry~=nil and s.dry~=true or s.off186~=nil and s.off186~=1 and s.off186~=2 then return false end
 for _,f in ipairs({"wear","spare"}) do
  if s[f]~=nil then
   if type(s[f])~="table" then return false end
   for k,x in pairs(s[f]) do if not T.index[k] or not num(x,100) then return false end end
  end
 end
 local t=s.on
 if n>1 or n>0 and not t.turboHot130 then return false end
 if not s.v186 then
  if n==0 and (t.turboDrain130 or t.turboDump130 or t.turboCool130 or t.turboDial130) then return false end
  for k in pairs(from) do if t[k] then return false end end
  return not t.turboGasket186 and (not t.turboValve130 or t.turboCool130==true)
 end
 if n==0 and (t.turboDrain130 or t.turboFeed186 or t.turboDump130 or t.turboPipe186) or not t.turboHot130 and (t.turboGasket186 or t.turboDial130) then return false end
 if s.off186 and not t.turboPipe186 or s.dry and n==0 then return false end
 return not (t.turboPipe186 and not t.turboCool130 or t.turboValve130 and not t.turboPipe186 or t.turboHose186 and not t.turboValve130)
end

-- WHAT IS IN THE WAY. Never about how tight something is.
local function inlet(d)
 local E=shadetree_efi120
 if not E or not E.installed(d) then return "This hat seals on the round throttle body of the Redline EFI" end
 if d.loc.base==0 then return "The air cleaner base is in the way" end
 if shadetree_street120 and shadetree_street120.rise(d)>0 then return "The carb spacer lifts it into the hood" end
end
T.inlet=inlet
function T.block(d,k,on)
 local s=state(d)
 if not s then return "Order a turbo kit first" end
 local size=sized(s)
 local function has(x) return fitted(s,x) end
 if k=="turboHot130" then
  if on then
   if d.performance and d.performance.roots and d.performance.roots.base then return "The blower takes the place of a turbo" end
   if not d.top.exhaust[1] or not d.top.exhaust[2] then return "It clamps to both exhaust manifolds   /   Fit those first" end
   return
  end
  if size then return "The turbo stands on it" end
  if has("turboGasket186") then return "The gasket is still on the flange" end
  if has("turboDial130") then return "The boost line still runs to the wastegate" end
 elseif k=="turboGasket186" then
  if on and not has("turboHot130") then return "It lies on the flange of the crossover   /   Fit that first" end
  if size then return on and "The turbo is already standing there" or "The turbo is standing on it" end
 elseif T.index[k][6] then
  if on then
   if not has("turboHot130") then return "Nothing to stand on yet   /   Fit the crossover first" end
   if size then return "Another turbo is standing there" end
   return
  end
  if has("turboPipe186") then return "The charge pipe is still on its outlet" end
  if has("turboFeed186") then return "The oil feed line is still on top" end
  if has("turboDrain130") then return "The oil drain hose still hangs below" end
  if has("turboDump130") then return "The downpipe is still on the turbine" end
 elseif k=="turboFeed186" or k=="turboDrain130" or k=="turboDump130" then
  if on and not size then return "It goes on the turbo   /   Fit that first" end
  if on and k=="turboDrain130" and d.bottom and not d.bottom.pan then return "It drains into the oil pan   /   Fit that first" end
 elseif k=="turboCool130" then
  if on then return inlet(d) end
  if has("turboPipe186") then return "The charge pipe is still on its inlet" end
 elseif k=="turboPipe186" then
  if on and not (size and has("turboCool130")) then return "It runs from the turbo to the throttle hat   /   Fit those first" end
  if not on and has("turboValve130") then return "The blow-off valve is still bolted to it" end
 elseif k=="turboValve130" then
  if on and not has("turboPipe186") then return "It bolts to the charge pipe   /   Fit that first" end
  if not on and has("turboHose186") then return "Its vacuum hose is still pushed on" end
 elseif k=="turboHose186" then
  if on and not has("turboValve130") then return "It pushes onto the blow-off valve   /   Fit that first" end
 elseif k=="turboDial130" then
  if on and not has("turboHot130") then return "Its hose runs to the wastegate   /   Fit the crossover first" end
 end
end

-- SHAPES for aiming, millimetres: runs of pipe with a radius, or boxes.
local cross={{r=30,{285,-420,-600},{271,-83,-611},{250,168,-612},{203,321,-550},{89,368,-517},{-49,367,-471},{-187,367,-385},{-362,379,-228},{-384,381,-136}},
 {r=30,{-200,-400,-602},{100,-375,-602},{279,-300,-602}},{r=38,{140,360,-505},{163,393,-446},{199,472,-345}},{r=20,{215,393,-446},{231,393,-524}},{box={-392,382,-104,136,94,16}}}
local legs={{{305,-379,-407},{305,-405,-520},{275,-402,-604},{200,-400,-602}},{{348,-312,-417},{348,-338,-520},{318,-402,-604},{200,-400,-602}},{{376,-509,-502},{374,-520,-596},{306,-402,-604},{200,-400,-602}}}
local legs2={{{305,-379,-407},{305,-435,-520},{292,-462,-603}},{{348,-312,-417},{342,-470,-592},{292,-462,-603}},{{376,-509,-502},{364,-531,-597},{288,-475,-602}}}
local shapes={
 turboGasket186={{box={-392,382,-89,134,92,14}}},
 turboFeed186={{r=12,{-392,430,58},{-372,426,91},{-338,413,97},{-168,335,30},{-100,315,-15},{-82,309,-140}}},
 turboDrain130={{r=17,{-392,430,-46},{-330,507,-284},{-283,385,-489},{-216,300,-515},{-190,300,-516}},{box={-392,430,-43,64,22,14}}},
 turboDump130={{r=34,{-392,347,2},{-396,281,-60},{-395,281,-147},{-318,304,-285},{-251,275,-515},{-213,156,-607},{-210,-189,-595},{-220,-305,-564},{-237,-445,-503},{-238,-552,-495}},{r=50,{-392,352,2},{-392,336,2}}},
 turboCool130={{box={0,0,158,196,163,88}},{r=33,{-56,37,157},{-107,100,143}}},
 turboPipe186={{r=36,{-318,475,70},{-255,460,74},{-185,372,84},{-150,235,97},{-95,81,150}},{r=24,{-163,285,91},{-201,285,91}}},
 turboValve130={{r=30,{-202,285,91},{-246,285,91}},{r=14,{-213,285,91},{-213,285,50}}},
 turboHose186={{r=11,{-255,285,91},{-278,262,88},{-230,170,52},{-120,80,66},{-62,48,70}}},
 turboDial130={{box={-370,7,48,70,76,46}},{r=15,{-358,-12,68},{-358,-12,86}}}
}
for i,mm in ipairs({62,76,88}) do
 shapes[T.sizes[i]]={{r=68+mm*.35,{-392,478,2},{-392,484,2}},{r=80,{-392,376,2},{-392,384,2}},{r=48,{-392,350,2},{-392,540,2}},{r=33,{-355,481,72},{-292,469,72}},{box={-392,382,-83,130,88,14}}}
end
local function hotShape(d)
 local out={unpack(cross)}
 for i=1,2 do
  local n=style(d,i)
  local t={r=30}
  for j,p in ipairs(i==1 and legs[n] or legs2[n]) do t[j]={i==1 and -p[1] or p[1],p[2],p[3]} end
  out[#out+1]=t
 end
 return out
end
function T.shape(d,k) return k=="turboHot130" and hotShape(d) or shapes[k] end
local function frame(S) return S.engineFrame180 or S.transfer and S.transfer.rot or S.rot end
-- Nearest touch of a ray and a run of pipe. The ends are round.
local function capsule(eye,f,a,b,r)
 local u,w=b-a,eye-a
 local uu,uf,uw,fw=u:dot(u),u:dot(f),u:dot(w),f:dot(w)
 local den=uu-uf*uf
 local t=den>1e-9 and (uw-uf*fw)/den or 0
 t=max(0,min(1,t))
 local s=(a+u*t-eye):dot(f)
 t=uu>1e-9 and max(0,min(1,(uw+uf*s)/uu)) or 0
 local p=a+u*t
 s=(p-eye):dot(f)
 local miss=(p-eye-f*s):length()
 if s<.02 or miss>r then return end
 return max(.02,s-math.sqrt(r*r-miss*miss)),miss
end
function T.touch(S,k,eye,f,pad,limit)
 local q,best=frame(S),nil
 local function at(p) return S.mount+q*vec3(p[1]*.001,p[2]*.001,p[3]*.001) end
 for _,s in ipairs(T.shape(S.data,k) or {}) do
  if s.box then
   local b=s.box
   local t=aim.ray(aim.box(at(b),q,b[4]*.001,b[5]*.001,b[6]*.001),eye,f,pad,limit)
   if t and (not best or t<best) then best=t end
  else
   for i=1,#s-1 do
    local t=capsule(eye,f,at(s[i]),at(s[i+1]),s.r*.001+pad)
    if t and (not limit or t<=limit) and (not best or t<best) then best=t end
   end
  end
 end
 return best
end
function T.box(S,r)
 local g=shadetree_bounds1000 and shadetree_bounds1000[r.model]
 local p=T.index[r.id][4]
 local q=frame(S)
 return g and S.mount and aim.mesh(S.mount+q*vec3(p[1],p[2],p[3]),q,g)
end
local function clear(S,eye,f,depth) return depth and depth<2.4 and not (castRayStatic and depth>castRayStatic(eye,f,3)+.065) end
function T.seat(S,r,eye,f)
 if not S.mount or S.data.service.stage=="hoist" or (S.mount-eye):length()>2.6 then return end
 local box=T.box(S,r)
 if not box then return end
 local why=T.block(S.data,r.id,true)
 local depth=T.touch(S,r.id,eye,f,.05)
 if clear(S,eye,f,depth) then return eye+f*depth,why,box end
 local q=frame(S)
 depth=T.touch(S,r.id,eye,f,.17) or aim.ray(aim.box(S.mount+q*vec3(0,.10,-.10),q,.86,1.08,.98),eye,f,0)
 if clear(S,eye,f,depth) then
  box.near=not why
  return eye+f*depth,why or "Aim at the outline",box
 end
end
function T.outline(S,r)
 local eye=core_camera and core_camera.getPosition()
 if not eye or not S.mount or (S.mount-eye):length()>3.2 then return end
 local box=T.box(S,r)
 if box then
  local why=T.block(S.data,r.id,true)
  box.near=not why
  aim.draw(box,why,true)
 end
end
-- Every face of a fitted piece counts as that piece. From below only what
-- hangs below the engine.
local under={turboHot130=true,turboDump130=true,turboDrain130=true}
function T.pick(S,eye,f,limit,low)
 local s=state(S.data)
 if not s or not S.mount or S.data.service.stage=="hoist" then return end
 local depth,id
 for _,r in ipairs(T.list) do
  local k=r[1]
  if fitted(s,k) and (not low or under[k]) then
   local t=T.touch(S,k,eye,f,.004,depth or limit)
   if t and (not depth or t<depth) then depth,id=t,k end
  end
 end
 if id then return {kind="service",id=id,pos=eye+f*depth,distance=depth,solid186=true} end
end

-- A hex, clamp screw or nut the player looks straight at, unless another piece
-- of the kit or the engine is in front of it. The open oil port counts too.
function T.hex(S,eye,f,limit)
 local s=state(S.data)
 local t=S.serviceTargets
 if not s or not t or not S.mount then return end
 local best,edge
 for id,p in pairs(t) do
  local own=id:match("^fix(turbo.+)%d$")
  if own or id=="turboInlet186" then
   local miss,depth=aim.off(p,eye,f)
   if depth>.05 and depth<=limit and miss<(own and .014 or .020) and (not edge or miss<edge) and not aim.blocked141(S,eye,f,depth) and not under180.through(S,eye,p) then
    local hidden=false
    for _,r in ipairs(T.list) do
     local k=r[1]
     -- The turbo is all scrolls and gaps. What bolts to it shows between them.
     local room=(k==own or r[6]) and .11 or .035
     if fitted(s,k) and depth>room then
      local at=T.touch(S,k,eye,f,-.006,depth-room)
      if at then hidden=true;break end
     end
    end
    if not hidden then best,edge={kind="service",id=id,pos=p,distance=(p-eye):length(),hex186=true},miss end
   end
  end
 end
 return best
end
function T.title(id) return T.index[id] and T.index[id][2] or "Oil inlet" end

-- DRAWING.
function T.elbow(d,i)
 if T.on(d,"turboHot130") and d.top.exhaust[i] then return "turboElbow"..i.."x"..style(d,i) end
end
-- Parts that come with a piece and show once it is on: car frame models.
function T.extras(d)
 local out={}
 for i=1,2 do local k=T.elbow(d,i);if k then out[k]=true end end
 if T.on(d,"turboDump130") then out.turboCap186=true end
 if T.on(d,"turboDial130") then out.turboLine186=true end
 return out
end
T.inletAt={-.392,.4295,.058}
local STEP=math.pi*1.5/10
function T.position(S,q,part,at,hidden)
 local d=S.data
 local s=state(d)
 local extra=T.extras(d)
 local all={"turboCap186","turboLine186"}
 for i=1,2 do for j=1,3 do all[#all+1]="turboElbow"..i.."x"..j end end
 for _,k in ipairs(all) do
  if extra[k] or S.objects["svc_"..k] then part(k,k,extra[k] and at(0,0,0) or hidden,q) end
 end
 for _,p in ipairs(T.list) do
  local id=p[1]
  local on=fitted(s,id)
  local target=at(p[4][1],p[4][2],p[4][3])
  local held=s and S.grip10 and (S.grip10=="unit_"..id or S.grip10=="unit_"..id.."S")
  if on or held then S.serviceTargets[id]=target end
  -- A spawned object keeps its model, so each stage of wear is its own object.
  local mesh=on and T.index[id][6] and cond.mesh(id,cond.level(s.wear and s.wear[id])) or id
  if T.index[id][6] then
   for _,x in ipairs({"_c2","_c3","_c4"}) do
    if mesh~=id..x and S.objects["svc_"..id..x] then part(id..x,id..x,hidden,q) end
   end
   if mesh~=id then part(mesh,mesh,target,q);on=false end
  end
  if on or S.objects["svc_"..id] then
   local seat,turn=target,q
   if id=="turboPipe186" and on and s.off186 then
    -- Blown off at one end, it sits askew with the coupler beside its bead.
    seat=target+q*(s.off186==1 and vec3(.016,.030,.030) or vec3(-.012,.024,.034))
    turn=quatFromEuler(0,0,s.off186==1 and .07 or -.07)*q
   end
   part(id,id,on and seat or hidden,turn)
  end
 end
 local knob=fitted(s,"turboDial130")
 if knob or S.objects.svc_turboKnob186 then
  part("turboKnob186","turboKnob186",knob and at(-.358,-.012,.0695) or hidden,quatFromEuler(0,0,knob and (s.psi-4)*STEP-math.pi*.75 or 0)*q)
 end
 -- With the feed line off, the oil port on top of the turbo stands open.
 if s and sized(s) and not fitted(s,"turboFeed186") and not S.grip10 then S.serviceTargets.turboInlet186=at(unpack(T.inletAt)) end
end
function T.shape186(d,v)
 local k,s=v.sku120,state(d)
 local base,spare=k:match("^(turbo%d+130)(S?)$")
 if not base or not s then return end
 local w=spare=="S" and s.spare or spare=="" and s.wear
 return cond.mesh(base,cond.level(w and w[base]))
end

-- HANDS.
local function vitals(S)
 local d=S.data
 if d.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
  local m=shadetree_workshop.lastVitals()
  if m and (not m.id or m.id==d.serial) and (m.rpm or 0)>1 then return true end
 end
 return S.run806 and (S.run806.rpm or 0)>1
end
-- Fresh oil into the open port, so the bearing is wet before the first start.
function T.prime(S,delta)
 local d=S.data
 local s=state(d)
 if not s or not sized(s) or fitted(s,"turboFeed186") then return end
 if delta~=0 then return false,"Use E at the port" end
 if vitals(S) then return false,"Switch off the engine first" end
 if not s.dry then return false,"The oil stands level with the port" end
 s.dry=nil
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("pour",.2,1.5) end
 return true,"Oil runs down into the turbo"
end
function T.label(d,r)
 local s=state(d)
 local k=r.id
 if k=="turboPipe186" and s.off186 then return r.label.."   /   E   Push the coupler back on" end
 if k=="turboDial130" then return r.label.."   /   "..s.psi.." psi   /   Scroll   Turn the knob"..(loose(d,k,1,2)==1 and "   /   E   Remove" or "") end
 if T.index[k][6] and not T.block(d,k,false) and loose(d,k,1,4)<1 then return r.label.."   /   Scroll   Turn the wheel" end
end
function T.scroll(S,k,delta)
 local d=S.data
 local s=state(d)
 if delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 if k=="turboDial130" then
  local n=s.psi+delta
  if n<4 or n>14 then return false,"The knob is against its stop" end
  s.psi=n;S.visualChange=true
  if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("relay",.10,1.5) end
  return true,"Boost controller   /   "..n.." psi"
 end
 if T.index[k][6] then
  if vitals(S) then return false,"Switch off the engine first" end
  local w=s.wear and s.wear[k] or 0
  return true,w>=100 and "The wheel is stuck fast" or w>=75 and "The wheel wobbles and scrapes the housing" or w>=40 and "The wheel turns, gritty" or s.dry and "The wheel turns, but it feels dry" or "The wheel turns freely"
 end
 return false,"Use E at the part"
end
function T.use(S,r)
 local s=state(S.data)
 if r.id=="turboPipe186" and s.off186 then
  if vitals(S) then return false,"Switch off the engine first" end
  s.off186=nil;S.visualChange=true
  if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("hose",.3,1) end
  return true,"The coupler is back over the bead"
 end
end

-- SYMPTOMS. The engine always starts. Leaks are 0 to 1.
function T.hot(d)
 local s=state(d)
 if not fitted(s,"turboHot130") then return 0 end
 local n=loose(d,"turboHot130",1,2)*.45
 local k=sized(s)
 if k then n=n+(fitted(s,"turboGasket186") and 0 or .35)+loose(d,k,1,4)*.6 else n=1 end
 return min(1,n)
end
function T.dead(d)
 local s=state(d)
 local k=sized(s)
 return k and s.wear and (s.wear[k] or 0)>=100 or false
end
function T.cold(d)
 local s=state(d)
 if not sized(s) then return 0 end
 if not fitted(s,"turboCool130") or not fitted(s,"turboPipe186") or s.off186 or T.dead(d) then return 1 end
 return min(.95,loose(d,"turboPipe186",1,4)*.5+loose(d,"turboCool130",1,1)*.4+(fitted(s,"turboValve130") and loose(d,"turboValve130",1,2)*.35 or .8))
end
-- Oil on the floor and on hot iron, and the tick of escaping exhaust.
function T.effects(d,running,load)
 local out={drip=0,blue=0,tick=0}
 local s=state(d)
 local k=sized(s)
 if not fitted(s,"turboHot130") then return out end
 local oil=d.bottom and (d.bottom.oil or 0)>0
 if k and oil then
  local feed=fitted(s,"turboFeed186") and loose(d,"turboFeed186",1,2) or 1
  local drain=fitted(s,"turboDrain130") and max(loose(d,"turboDrain130",1,2),loose(d,"turboDrain130",3,3)*.8) or 1
  if running then
   out.drip=min(1,max(feed>0 and .3+feed*.7 or 0,drain>0 and .25+drain*.75 or 0))
   out.blue=min(1,(feed+drain)*.45)
  else out.drip=drain*.3 end
 end
 if running then
  local w=k and s.wear and s.wear[k] or 0
  out.blue=max(out.blue,w>=100 and .85 or w>=40 and (w-40)*.008 or 0)
  local h=T.hot(d)
  if k and not fitted(s,"turboDump130") then h=1 elseif k then h=max(h,loose(d,"turboDump130",1,2)*.7) end
  out.tick=h>0 and min(1,.35+h*.6)*(.55+.45*(load or 0)) or 0
 end
 return out
end
local run=setmetatable({},{__mode="k"})
local function sound(k,v,p) if shadetree_sound500 and shadetree_sound500.play then shadetree_sound500.play(k,v,p) end end
-- One step for every live report, eight a second. Returns true when the save changed.
function T.step(d,rpm,psi)
 local s=state(d)
 local k=sized(s)
 if not k or rpm<350 then if s then run[s]=nil end;return end
 local r=run[s] or {n=0,push=0};run[s]=r
 r.n=r.n+1
 local changed,again
 local feed,oil=fitted(s,"turboFeed186"),d.bottom and d.bottom.oil or 0
 local l=feed and loose(d,"turboFeed186",1,2) or 1
 local wear=0
 -- An open or loose line starves the bearing. It lasts about a minute without oil.
 if not feed or oil<.5 then wear=.22+rpm/40000
 elseif l>.6 then wear=(l-.6)*.12
 elseif s.dry then
  -- Fitted dry: the bearing scrapes until the line has filled.
  wear=.75;r.wet=(r.wet or 0)+1
  if r.wet>=32 then s.dry=nil;changed=true end
 end
 if fitted(s,"turboPipe186") and not fitted(s,"turboHose186") and (r.last or 0)>4 and psi<1.5 then wear=wear+.4 end
 r.last=psi
 r.wear=(r.wear or 0)+wear
 -- Saved in half points, not with every report.
 if r.wear>=.5 then
  wear,r.wear=r.wear,0
  s.wear=s.wear or {}
  local old=s.wear[k] or 0
  if old<100 then
   s.wear[k]=min(100,old+wear);changed=true
   if s.wear[k]>=100 then sound("bang",.3,1.3);again=true end
  end
 end
 -- A clamp that is not tight lets the coupler creep off its bead as pressure pushes on it.
 if fitted(s,"turboPipe186") and not s.off186 then
  local worst,side=0,1
  for i=1,4 do local n=3-stop(d,"turboPipe186",i);if n>worst then worst,side=n,i<3 and 1 or 2 end end
  if worst>0 and psi>({7,4.5,2})[worst] then r.push=r.push+worst else r.push=max(0,r.push-1) end
  if r.push>=24 then
   r.push=0;s.off186=side;changed,again=true,true
   sound("bang",.5,.9)
  end
 end
 if r.n%5==0 then
  local h=max(T.hot(d),fitted(s,"turboDump130") and loose(d,"turboDump130",1,2)*.7 or 1)
  if h>0 then sound("exhaust",min(.2,.05+h*.12),1.35) end
 end
 return changed,again
end

-- SPARES. A second unit of any piece keeps its own wear. Fitting it swaps
-- places with the first, which stays on the shelf as it came off.
function T.gone(d,key) return d.bay1000 and d.bay1000.issued090 and d.bay1000.issued090[key] end
function T.swapBelt(d,k)
 local s=state(d)
 local sku=k.."S"
 local t=d.bay1000 and d.bay1000.items
 local old=t and t["unit_"..k]
 local gone=d.bay1000 and d.bay1000.issued090
 local mine=s.wear and s.wear[k] or 0
 s.wear=s.wear or {}
 s.wear[k]=s.spare[k]>0 and s.spare[k] or nil
 if old then t["unit_"..k]=nil;old.sku120=sku;old.label="Spare "..T.index[k][2];t["unit_"..sku]=old;s.spare[k]=mine
 elseif gone and gone[k] then gone[k]=nil;s.spare[k]=nil
 else
  for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if p.sku==k then p.sku=sku end end end
  s.spare[k]=mine
 end
 if not next(s.wear) then s.wear=nil end
 if not next(s.spare) then s.spare=nil end
end

-- SAVES. One old part becomes the pieces it stood for, in the same state.
function T.migrate(d,S)
 local s=state(d)
 if not s or s.v186 or not d.bay1000 or not shadetree_bay1000 then return end
 local size=sized(s)
 local function split(new,old,on)
  if not s.owned[old] then return end
  s.owned[new]=true
  if on then s.on[new]=true;return end
  local t=d.bay1000.items
  if T.gone(d,old) then d.bay1000.issued090[new]=true;return end
  for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
   for _,p in ipairs(o.pieces) do
    if p.sku==old then o.pieces[#o.pieces+1]={sku=new,label=T.index[new][2],model=new};return end
   end
  end
  local v=shadetree_bay1000.item120(new,T.index[new][2])
  v.sku120=new
  -- Without room on the shelf it ships in a box, like anything newly owned.
  if shadetree_bay1000.recover120(d.bay1000,v) then t["unit_"..new]=v end
 end
 split("turboFeed186","turboDrain130",s.on.turboDrain130)
 split("turboPipe186","turboCool130",s.on.turboCool130)
 split("turboHose186","turboValve130",s.on.turboValve130)
 split("turboGasket186","turboHot130",size~=nil)
 s.v186=1
end
-- A whole kit comes in one box with its own name on it.
function T.ship(d,batch) if T.order then batch.title=T.order end end
return T
