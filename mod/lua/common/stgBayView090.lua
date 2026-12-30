-- Customer engine view. Read only from the ticket. The customer's native car
-- supplies its own JBeam frame, never the project motor or its workstand.
local M={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local freight=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
-- Blue uses the original assembly. Only these other colors are issued in Bay 2.
local leads142={[1]="P1",[2]="P2",[4]="P4",[6]="P6"}
-- Height at the wing nut seat, below the decorative crown.
local nut142={bayAir090=.8771,bayAir142_2=.87586,bayAir142_3=.87276,bayAir142_4=.87586}
local anchors={
 pumpBelt={.071,1.60,.465},pumpFan={.115,1.661,.54},
 belt={-.124,1.630,.552}, bayAlt={-.152,1.590,.604}, bayAltLock={-.300,1.590,.604},
 battery={.510,1.818,.782}, bayMinus={.433,1.818,.810}, bayPlus={.587,1.818,.818},
 bayGround={.423,1.585,.725},bayEarth={.310,1.490,.520}, radiator={0,1.85,.641},
 bayHose={.250,1.798,.620},bayLower={-.238,1.798,.324},
 bayRadL={-.332,1.798,.763},bayRadR={.332,1.798,.763},
 bayDrain={.306,1.85,.197},bayFill={.202,1.79,.766},
 bayCleaner={-.096,1.2,.876},bayCleanerNut={0,1.2,.878},
 carb={0,1.2,.815},bayUnion={.132,1.334,.822},plugs={-.385,1.097,.585}
}
for i=1,8 do
 local n=(i-1)%4
 local s=i<=4 and -1 or 1
 local y=1.2+(n-1.5)*.137+(n<2 and .034 or -.034)
 anchors["bayPlug"..i]={s*.307,y,.538}
 anchors["bayBoot"..i]={s*.369,y,.548}
end
for i=1,4 do anchors["bayCarbNut"..i]={i<=2 and -.083 or .083,1.2+(i%2==1 and -.089 or .089),.75744} end
for i=1,4 do
 local a=(i-1)*math.pi*.5
 anchors["bayFan"..i]={.021*math.cos(a),1.685,.54+.021*math.sin(a)}
end
M.points=anchors
local function level(e,k)
 return e.turns and e.turns[k] or 3
end
local function opened(e,k)
 return e.off and e.off[k] or level(e,k)==0
end
local function state(job)
 return job.engine090 or {}
end
-- Only appearance changes need a flexbody pass. Stud travel uses props.
local switches={"pumpFan","pumpBelt","battery","belt","bayGround","bayMinus","bayPlus","bayLower","bayHose","bayUnion","bayCleaner","carb"}
function M.signature(job)
 local e=state(job)
 local bits=job.carb080 and 1 or 0
 for _,k in ipairs(switches) do bits=bits*2+(opened(e,k) and 1 or 0) end
 return tostring(job.ticket).."/"..bits
end
function M.mask(d,job)
 local e=state(job)
 local off=e.off or {}
 if off.battery then d.systems.fitted.battery=0 end
 if off.pumpBelt and d.top then d.top.belt=false end
 if off.belt then d.aux.belt230=false end
 d.systems.links.ground=not off.bayGround and not off.battery and not opened(e,"bayMinus")
 d.systems.links.positive=not off.battery and not opened(e,"bayPlus")
 -- Workshop radiator, hoses and leads render independently; the original
 -- radiator mesh has a baked cap, and all eight native leads share one mesh.
 d.systems.fitted.radiator=0
 d.systems.links.upperHose=not opened(e,"bayHose")
 d.systems.links.lowerHose=not opened(e,"bayLower")
 d.spark.wires={}
 d.loc.nut=-2
 if off.bayCleaner then d.loc.base,d.loc.lid,d.loc.filter=-2,-2,-2 end
 d.links.fuel=not off.carb and not opened(e,"bayUnion")
 if off.carb or job.carb080 then d.loc.carb=-2 end
end
-- Hide both native radiator and free hose variants. The service view uses the
-- project's hose geometry and actual clamp locations, including loose ends.
function M.selection(m)
 m.filter,m.base,m.lid,m.v1_1_1,m.v2_1_1=false,false,false,false,false
 m.filterOpen,m.lidChrome,m.lidOpen,m.lidBlack=false,false,false,false
 for _,key in ipairs({"m4upperHose","m4lowerHose","m4upperHoseFree150","m4lowerHoseFree150","necks150"}) do m[key]=false end
 -- The owner's covers are drawn as service tins below, in any style.
 for key in pairs(m) do if key:match("^v[12]_%d_%d$") then m[key]=false end end
end
-- Same names as installed.lua uses for the stand engine.
local function tin(job)
 local f=type(job.look142)=="table" and job.look142 or {}
 local s,c=f.style,f.cover
 if not (s==1 or s==2 or s==3 or s==4) or type(c)~="number" or c%1~=0 or c<1 or c>6 then return "coverS1P1" end
 if s==3 then return "coverChrome" end
 return "cover"..(s==2 and "" or "S"..s).."P"..c
end
local function project(S,spawn,move,q,origin,t,now)
 local e=state(S.job)
 local off=e.off or {}
 local targets={}
 S.bayEngineTargets090=targets
 local function at(x,y,z) return origin+q*vec3(x,y,z) end
 local function p(k) return at(unpack(anchors[k])) end
 local function target(k,v)
  local point=v or p(k)
  t[k],targets[k]=point,point
 end
 local looks=e.cond180 or {}
 local function place(k,m,pos,r)
  -- The unit on the car shows the same shape as it does in the hand.
  if looks[k] and (k=="radiator" or k=="pumpFan" or m=="plug") then m=cond180.mesh(m,looks[k]) end
  local id="bay090_"..k.."_"..m
  if not S.objects[id] then spawn(id,m,true) end
  move(id,pos,r or q)
  now[id]=true
 end
 local function bolt(k,model,base,tilt)
  local n=level(e,k)
  local axis=tilt and quatFromEuler(-math.pi*.5,0,0)*q or q
  local pos=(base or p(k))+axis*vec3(0,0,(3-n)*.003)
  target(k,pos)
  place(k,model or "hex105",pos,quatFromEuler(0,0,n*1.7)*axis)
 end
 local mount=at(0,1.2,.75)
 S.bayPins092={bayAlt=at(-.257,1.518,.668),bayMinus=at(.433,1.818,.810),
  bayPlus=at(.587,1.818,.818),bayEarth=at(.310,1.49,.520)}
 -- Fixed service engine. The tins carry the owner's cover style and paint.
 local shell=tin(S.job)
 for side=-1,1,2 do
  local bank=quatFromEuler(0,-side*math.pi/4,0)*q
  local cover=at(side*.1621,1.2,.5331)+bank*vec3(0,0,.097)
  place("tin"..side,shell,cover,side<0 and quatFromEuler(0,0,math.pi)*bank or bank)
 end
 target("battery");target("belt");target("pumpBelt");target("pumpFan")
 if not off.pumpFan then
  local center=at(0,1.661,.54)
  local a=S.bayAngle091 or 0
  local axis=quatFromEuler(0,a,0)*q
  place("pumpFan","auxFan",center,axis)
  for i=1,4 do
   local k="bayFan"..i
   local v=anchors[k]
   bolt(k,nil,center+axis*vec3(v[1],.024,v[3]-.54),true)
  end
 end
 bolt("bayAlt",nil,nil,true);bolt("bayAltLock",nil,nil,true)
 for _,k in ipairs({"bayMinus","bayPlus"}) do
  local ground=k=="bayMinus"
  local cable=ground and "ground" or "positive"
  if off.bayGround and ground then
   -- There is no clamp to turn until the strap is back on the car.
   t[k]=nil
  else
   -- battery120.py casts both pinch screws across the ears, 23.4 mm
   -- forward of the post. Keep meter probes on the posts above.
   local free=opened(e,k) or off.battery
   if free then place(k,"free130"..cable,mount) end
   local n=level(e,k)
   local clamp=at(ground and .433 or .587,free and 1.710 or 1.818,free and .776 or .795)
   local axis=quatFromEuler(0,-math.pi*.5,0)*q
   local seat=clamp+q*vec3(.0086+(3-n)*.003,.0234,0)
   target(k,seat+q*vec3(.006,0,0))
   place(k,"nut105",seat,quatFromEuler(0,0,n*1.7)*axis)
  end
 end
 target("bayGround")
 if not off.bayGround then bolt("bayEarth",nil,nil,true) end
 target("radiator")
 if not off.radiator then
  place("radiator","bayRad090",at(0,1.85,.437))
  place("necks","necks150",mount)
  place("stayL","bayStay090",at(-.332,1.85,.647))
  place("stayR","bayStay090",at(.332,1.85,.647))
  bolt("bayRadL");bolt("bayRadR")
  target("bayFill")
  if not opened(e,"bayFill") then
   place("cap","bayRadCap090",p("bayFill")+q*vec3(0,0,.008))
  end
  local drain=p("bayDrain")
  target("bayDrain",drain)
  place("petcock","drain070",drain,quatFromEuler(0,0,level(e,"bayDrain")*1.74)*q)
 end
 for _,k in ipairs({"bayHose","bayLower"}) do
  local upper=k=="bayHose"
  local loose=opened(e,k) or off.radiator
  local part=upper and "upperHose" or "lowerHose"
  place(k,"m4"..part..(loose and "Free150" or ""),mount)
  local n=level(e,k)
  local centre=loose and (upper and at(.294,1.737,.681) or at(-.280,1.737,.446)) or (upper and at(.250,1.798,.629) or at(-.238,1.798,.335))
  local head=centre+q*vec3(.013+(3-n)*.0016,0,0)
  target(k,head)
  place(k,"bayWorm090",head,quatFromEuler(0,0,n*1.65)*quatFromEuler(0,-math.pi*.5,0)*q)
 end
 target("bayCleaner")
 if not off.bayCleaner then
  local cleaner=freight.cleaner142(S.job)
  place("cleaner",cleaner,at(0,1.2,.824))
  bolt("bayCleanerNut","nut",at(0,1.2,nut142[cleaner]))
 else
  target("carb",off.carb and at(0,1.2,.751) or p("carb"))
  -- The studs belong to the intake. The disconnected line stays on the
  -- car when the body is lifted, and the empty mounting pad remains reachable.
  for i=1,4 do
   local k="bayCarbNut"..i
   place(k,"stud180",p(k))
   if not off.carb then bolt(k,"nut105") end
  end
  local n=level(e,"bayUnion")
  local nut=p("bayUnion")+q*vec3((3-n)*.004,0,0)
  if not off.carb then target("bayUnion",nut) end
  if n==0 then place("bayFuel","feed105",nut) end
  place("bayUnion","bayUnion090",nut,quatFromEuler(0,0,n*1.42)*quatFromEuler(0,-math.pi*.5,0)*q)
 end
 local look=S.job.look142
 local sleeve=type(look)=="table" and leads142[look.wire] or ""
 for i=1,8 do
  local k="bayPlug"..i
  local wire="bayBoot"..i
  local s=i<=4 and -1 or 1
  local axis=quatFromEuler(0,-s*math.rad(81),0)*q
  local seat=p(k)
  local parked=off[wire]
  local contact=seat+q*vec3(s*.062,0,.010)
  if parked then contact=contact+q*vec3(s*.051,-.052,.068) end
  target(wire,contact)
  place(wire,(parked and "bayPark090_" or "bayLead090_")..i..sleeve,mount)
  place(k,"plugBoss180",seat,axis)
  if off[k] then
   place(k,"plugHole",seat,axis)
   target(k,seat)
  else
   local n=level(e,k)
   local a=seat+axis*vec3(0,0,(3-n)*.004)
   place(k,"plug",a,quatFromEuler(0,0,n*1.77)*axis)
   if parked then target(k,a+q*vec3(s*.037,0,.006)) end
  end
 end
 -- The coarse comparison point stays on the lead comb, clear of the boots.
 target("plugs",at(-.399,.945,.693))
end
function M.project(S,spawn,move,q,origin,t)
 local old=S.bayEngineDraw090
 S.bayEngineTargets090,S.bayPins092=nil,nil
 local now={}
 if q and origin and S.job and S.job.physical090 then
  project(S,spawn,move,q,origin,t,now)
 end
 if old then
  for key in pairs(old) do
   if not now[key] and S.objects[key] then move(key,S.centre-vec3(0,0,35),S.rot) end
  end
 end
 S.bayEngineDraw090=next(now) and now or nil
end
local marks={
 pumpBelt={"wear513PumpBelt",0,0,0},belt={"wear513Belt",0,0,0},radiator={"wear513Tank",0,0,0},
 battery={"crud120_2b",.077,0,.036},ground={"crud120_3a",.433,.510,.026},positive={"crud120_3b",.587,.510,.026}
}
function M.loose(id,o,p,q,show)
 local a=o.part090
 if a.kind=="carb" then
  local carb=shadetree_metering900 and shadetree_metering900.rebuild065
  return carb and carb.looseBody090(id,o,p,q,show)
 end
 local mark=marks[a.kind]
 if not mark or a.wear<70 or cond180.dent(a.hurt180)>1 or cond180.mesh(o.model,2)~=o.model then return end
 show("part"..id.."_"..o.model,o.model,p,q)
 show("bayWear090_"..id.."_"..mark[1],mark[1],p+q*vec3(mark[2],mark[3],mark[4]),q)
 return true
end
-- Fine work must never fall through to the 216 mm pickup area of the
-- neighboring engine or fender. Only each part's own face is selectable.
local radius={bayMinus=.037,bayPlus=.037,pumpBelt=.041,pumpFan=.064,bayFan1=.014,bayFan2=.014,bayFan3=.014,bayFan4=.014,belt=.058,battery=.079,bayGround=.043,bayCleaner=.083,carb=.056,plugs=.046,
 radiator=.074,bayFill=.038,bayDrain=.049,bayLower=.040,bayHose=.040}
function M.target(S,eye,f,held)
 local t=S.bayEngineTargets090
 if not t then return end
 local best,hit
 local limit=math.min(2.55,castRayStatic and castRayStatic(eye,f,3)+.052 or 2.55)
 for k,p in pairs(t) do
  local v=p-eye
  local depth=v:dot(f)
  if depth>.035 and depth<=limit then
   local miss=(v-f*depth):length()
   local seat=held and (state(S.job).off or {})[k]
   local r=radius[k] or (k:match("^bayBoot") and .028 or .021)
   if seat then r=math.max(.057,r) end
   local score=miss+.003*depth-(seat and .025 or 0)
   if miss<r and (not best or score<best) then best,hit=score,k end
  end
 end
 return hit
end
local function active(S)
 return S.job and S.job.physical090 and S.bayCar and S.bayCar~=S.id
end
local function use(S,k)
 local B=shadetree_service600
 local job=B.current(S.data)
 if not job or S.job.ticket~=job.ticket or S.bayTest30 then return false,"Wait for the customer car" end
 local ok,msg=B.touch30(S.data,k,0,nil,S)
 S.job=B.current(S.data)
 S.bayScan=0
 S.notice,S.noticeTime=msg,ok and 3.5 or 2
 return ok,msg
end
function M.bay(S,eye,f,o,cmd,delta)
 if not (o and active(S)) or S.inspect105 or o.cb065 or (cmd and (cmd~="use" or delta~=0)) then return end
 local k=M.target(S,eye,f,true)
 if not k or not (state(S.job).off or {})[k] then return end
 if cmd then return use(S,k) end
 return shadetree_service600.prompt30(S.job,k,S)
end
function M.fill(S,m,eye,f,cmd)
 if m.bayPour090 and m.pouring then
  if cmd then
   m.pouring,m.bayPour090=nil,nil
   return true,"Pour stopped"
  end
  local e=S.job and state(S.job)
  return "Customer radiator",string.format("%.0f%%   /   E   Stop pouring",e and e.coolant or 0)
 end
 if not active(S) or not m.held or m.pouring or M.target(S,eye,f)~="bayFill" then return end
 if m.held~="coolant" then
  if cmd then return false,"Use the coolant jug" end
  return "Customer radiator","Use the coolant jug"
 end
 if cmd then return use(S,"bayFill") end
 return shadetree_service600.prompt30(S.job,"bayFill",S)
end
-- Project and customer coolant quantities are separate. Only the physical
-- catch pan and floor stains are shared.
function M.drain(S,percent)
 local point=S.coachTargets and S.coachTargets.bayDrain
 local api=shadetree_dipstick130
 if not point or not api or not percent or percent<=0 then return end
 return api.drain090(S,point,percent)
end
return M

