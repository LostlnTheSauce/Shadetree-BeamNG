-- Match Ana's existing work order, including the faint second symptom.
local A,C,K,B,D,H,T=shadetree_assembly,shadetree_career500,shadetree_stand1000,shadetree_bay1000,shadetree_direct1000,shadetree_health,shadetree_tools1000
local L,V,M=shadetree_desk500,shadetree_delivery170,shadetree_maintenance
local d=A.new()
C.rows(d,4)
local b=d.business
b.economy,b.rep500,b.cash=true,25,500
local c=b.career500
c.seed=6245616
c.offers[1].n,c.offers[1].cap=9,1
local function row(action)
 for i,r in ipairs(C.rows(d,4)) do
  if r.name:find("Ana Ruiz") and r.action==action then return i end
 end
end
assert(C.buy(d,row("Accept job"),4))
local x=assert(K.project(d))
local jr=C.bench290(x)
assert(jr.fix[1]==35 and jr.extra==67)
local cold=H.diagnostic(x,3)
assert(cold.percent>40 and cold.source=="Carburetor" and H.diagnostic(x,2).percent<5)
assert(not C.guide290(x).focus)
local S={data=x,primary1000=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,.7),loft130=true,
 rear1000=true,objects={},pos={},standStage="stand"}
S.mount=S.rot*vec3(3.74,4.62,1.18)
S.bench=S.rot*vec3(4.46,1.06,.90)
local eye,f=vec3(0,0,0),vec3(0,1,0)
core_camera={getPosition=function()return eye end,getForward=function()return f end}
scenetree={findObjectById=function() return {setScale=function()end} end}
gameplay_walk={isWalking=function()return true end}
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
B.prepare(x)
local function checkpoint(label)
 assert(not S.grip10 and A.valid(x),label)
 assert(K.commit(d,x))
 d=reload_save(d)
 assert(A.valid(d) and C.valid(d),label)
 x=assert(K.project(d))
 B.prepare(x)
 S.data,S.primary1000=x,d
end
local function spawn(k) S.objects[k]=k end
local function move(k,p,q) assert(S.objects[k] and p.x and q.w,k) end
local function aim(kind,id)
 assert(D.prepare(S))
 for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance,shadetree_diagnosis}) do
  mod.position(S,spawn,move,S.rot)
 end
 D.finish(S)
 local p=assert(S[kind.."Targets"][id],"Missing target "..kind.." "..id)
 local occluded
 for _,side in ipairs({-.75,-.4,.15,-.1,.5}) do
  for _,along in ipairs({0,.4,-.4,.18,-.18}) do
   eye=S.mount+S.rot*vec3(side,along,.54)
   f=(p-eye):normalized()
   if S.grip10 then return end
   local h=D.pick(S,eye,f)
   if h and h.kind==kind and h.id==id then return end
   occluded=h and h.id
  end
 end
 error("Cannot aim at "..kind.." "..id.." saw "..tostring(occluded))
end
local function use(delta)
 return B.act(S,delta and "scroll" or "use",delta or 0,function()end)
end
local function hit(kind,id,delta)
 aim(kind,id)
 local ok,msg=use(delta)
 assert(ok,id.." / "..tostring(msg))
end
local function turn(id,delta)
 local size=id:find("bolt") and "3/8" or "5/8"
 local n=delta<0 and 0 or 3
 for i=1,9 do
  local level=D.level1100(S,"service",id)
  if level==n then return end
  if delta>0 and level==2 then assert(T.select(x,"torque",size,size=="3/8" and 12 or 24))
  else assert(T.select(x,"combo",size)) end
  hit("service",id,delta)
 end
 error("Did not finish "..id)
end
local loose={}
local function remove(kind,id)
 hit(kind,id)
 local k=assert(S.grip10,id)
 loose[id]=k
 local slot=0
 for _ in pairs(loose) do slot=slot+1 end
 eye=S.rot*vec3(.5+(slot%4)*.5,.35+math.floor(slot/4)*.5,1.35)
 f=vec3(0,0,-1)
 assert(use())
 assert(not S.grip10,id)
 return x.bay1000.items[k]
end
local function refit(kind,id)
 local o=assert(x.bay1000.items[loose[id]],id)
 eye=S.rot*vec3(o.x,o.y,o.z+1.2)
 f=vec3(0,0,-1)
 assert(use())
 assert(S.grip10==loose[id],id)
 hit(kind,id)
 assert(not S.grip10,id)
end
-- The stand uses the actual diagnostic tray targets. Test equipment is
-- available in this fixture. The vehicle is off, so there are no live vitals.
shadetree_workshop={lastVitals=function()end}
local function checkCylinder(z)
 hit("spark","wire3")
 assert(T.select(x,"spark"))
 for i=1,3 do hit("spark","plug3",-1) end
 remove("spark","plug3")
 local N=shadetree_diagnosis
 for _,instrument in ipairs({"compression","leak"}) do
  assert(N.toggle(S))
  N.position(S,spawn,move,S.rot)
  local tool=assert(S.diagnosisTargets[instrument])
  assert(N.act(S,tool+vec3(0,0,.5),vec3(0,0,-1),0))
  assert(S.diagnosis.tool==instrument)
  N.position(S,spawn,move,S.rot)
  local hole=assert(S.diagnosisTargets.plug3)
  local camera=S.mount+S.rot*vec3(-.74,.15,.27)
  local ok,reading=N.act(S,camera,(hole-camera):normalized(),0)
  assert(ok and reading:find(instrument=="compression" and z.psi.." psi" or z.percent.."% loss",1,true),reading)
  if instrument=="leak" then assert(reading:find(z.source,1,true)) end
  assert(N.toggle(S))
 end
 refit("spark","plug3")
 for i=1,3 do hit("spark","plug3",1) end
 hit("spark","wire3")
end
checkCylinder(cold)
-- Use assembly actions for the intake stack, with free numbered bench slots.
S.maintenance={}
assert(M.use(S,"pan",0))
assert(M.use(S,"petcock",0) and x.bottom.petcockOpen)
assert(M.use(S,"petcock",0) and not x.bottom.petcockOpen)
assert(M.use(S,"pan",0))
S.maintenance=nil
local tray={}
local function lift(id)
 assert(A.lift(x,id))
 for i=1,15 do
  local free=true
  for _,v in pairs(x.loc) do if v==i then free=false end end
  if free then tray[id]=i;x.loc[id]=i;return end
 end
 error("No bench slot")
end
local function fit(id)
 assert(x.loc[id]==tray[id])
 x.loc[id]=-1
 assert(A.fit(x,id))
end
local function carbs(delta)
 for i=1,4 do for n=1,3 do assert(A.turn(x,i,delta,"1/2")) end end
end
local function rails(delta)
 for i=1,8 do for n=1,3 do assert(A.turnRail(x,i,delta,"9/16")) end end
end
for i=1,3 do assert(A.turn(x,0,-1)) end
for _,id in ipairs({"nut","lid","filter","base"}) do lift(id) end
for _,id in ipairs({"throttle","vacuum"}) do assert(A.connect(x,id)) end
carbs(-1)
lift("carb")
rails(-1)
lift("iron")
for i=1,4 do turn("bolt"..i,-1) end
remove("service","cover1")
for i=5,6 do
 turn("rocker"..i,-1)
 remove("service","rocker"..i)
 remove("service","rod"..i)
 local old=remove("service","lifter"..i)
 assert(old.repair510.w==65)
end
remove("surgery","spring5")
local valve=remove("surgery","valve5")
assert(valve.repair510.w==88)
checkpoint("Open engine")
for _,r in ipairs(L.market(x)) do
 if r.repair510 and (r.slot==3 or r.slot==7) then assert(L.order(x,r)) end
end
assert(x.business.cash==432 and #x.delivery170.orders==2)
checkpoint("Orders in transit")
assert(shadetree_clock600.skip(x,V.minutes/60))
assert(V.update(S))
local function fresh(sku,kind,id)
 local box
 for _,order in ipairs(x.delivery170.orders) do
  if order.pieces[1].item.repair510.sku==sku then
   box=order.box
   if not order.open then assert(V.act(S,box,"scroll",-1)) end
   break
  end
 end
 assert(box and V.act(S,box,"use",0))
 local piece=x.bay1000.items[S.grip10].repair510
 assert(piece.w==0 and piece.sku==sku)
 hit(kind,id)
 assert(not S.grip10,id)
end
fresh(3,"surgery","valve5")
assert(x.health.damage[35]==0 and C.guide290(x).objective:find("tick"))
refit("surgery","spring5")
fresh(7,"service","lifter5")
assert(x.health.damage[67]==65)
checkpoint("One lifter remaining")
fresh(7,"service","lifter6")
assert(x.health.damage[67]==0)
for i=5,6 do
 refit("service","rod"..i)
 refit("service","rocker"..i)
 turn("rocker"..i,1)
end
refit("service","cover1")
for i=1,4 do turn("bolt"..i,1) end
fit("iron")
rails(1)
fit("carb")
carbs(1)
for _,id in ipairs({"throttle","vacuum"}) do assert(A.connect(x,id)) end
for _,id in ipairs({"base","filter","lid"}) do fit(id) end
-- The lid carries its wing nut on reload, just like bay1000.fit.
assert(x.captive1000)
x.loc.nut=0;x.floor.nut=nil;x.captive1000=nil
for i=1,3 do assert(A.turn(x,0,1)) end
S.maintenance={}
assert(M.use(S,"coolantJug",0))
assert(M.use(S,"coolantFill",0))
for i=1,40 do M.advance(S,.1) end
S.maintenance=nil
checkpoint("Reassembled")
local hot=H.diagnostic(x,3)
assert(hot.percent<5 and hot.source=="Quiet" and hot.psi>cold.psi)
checkCylinder(hot)
checkpoint("Verified at spark plug hole")
assert(C.guide290(x).objective:find("Laptop%s*/%s*Work%s*/%s*Deliver"),C.guide290(x).objective)
assert(C.buy(d,row("Deliver"),4))
d=reload_save(d)
assert(A.valid(d) and #d.rack==0 and #d.business.runs==0 and #d.business.career500.jobs==0)
assert(d.business.cash==882 and d.business.rep500==36 and not row("Deliver"))
local takeoffs=0
for _,o in pairs(d.bay1000.items) do
 if o.repair510 and o.repair510.w>55 then takeoffs=takeoffs+1 end
end
assert(takeoffs==0,takeoffs)
print("PASS Ana physical repair",cold.percent,hot.percent,cold.psi,hot.psi,d.business.cash,d.business.rep500,takeoffs)
