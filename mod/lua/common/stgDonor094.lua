-- A salvage title describes a particular car. All part selections are made
-- from the trusted roster at transfer, never from a saved mesh path or price.
local D={}
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local dents180=(extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")).yard
local faults={"bearing","rings","spring","beam","water","plug","pushrod","gasket"}
local miles={147370,69260,76200,101410,190000,52450,118090,83040}
local damage={"fender_L","bumper_R","glass_F",nil,"bumper_R",nil,"door_R","fender_R"}
local body={"hood","grille","bumper_F","spoiler","steer","seat_FL"}
local function variant(s,n) return type(s)=="string" and tonumber(s:match("(%d+)$")) or n end
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
function D.identity(y,pool)
 return "Y"..y.seed.."-"..y.week.."-"..pool
end
function D.lot(y,pool,e)
 return D.identity(y,pool).."-"..e.li
end
function D.describe(y,i,P,condition)
 local st,pool=y.donors[i],y.roster[i]
 local vin=D.identity(y,pool)
 local a={vin=vin,n=pool,week=y.week,row=i,title=string.format("'%02d Barstow / %s",P.year,P.tag),
  miles=miles[pool]+(y.week*319+pool*127)%880,parts=P.parts,paint=P.paint,
  fault=faults[pool],cyl=1+((y.week+pool*3)%8),impact=damage[pool],runs=false,
  cond=math.min(88,math.max(26,P.base+(P.bias.engine or 0))),short=P.short,
  finish={block=1+pool%6,cover=1+P.paint%6,wire=1+pool%3,cap=1},missing094={},wear={},refs={}}
 local value,removed=650+a.cond*8,0
 for _,key in ipairs(body) do if P.parts[key]==nil then a.missing094[key]=true end end
 for _,e in ipairs(P.lots) do
  local L=e.L
  for j,point in ipairs(L.pts) do
   local key=point[1]
   if st.pulled[key] then
    a.missing094[key]=true
    if not L.added180 then removed=removed+1 end
   else
    local c=condition(y,pool,e,j)
    a.wear[key]=100-c
    a.refs[key]=D.lot(y,pool,e).."-"..j
    value=value+(L.added180 and 0 or 1)*(e.sale and e.sale.new or 85)*(.09+.32*c/100)/#L.pts
   end
  end
 end
 a.removed=removed
 a.sev=math.min(89,math.max(45,106-a.cond))
 a.tire=a.wear.wheel_FL or 0
 a.clutch=a.wear.clutch or 0
 a.price=math.floor(value/5+.5)*5
 a.freight=195
 a.sold=st.titled094==true
 a.reserved=y.hold094 and y.hold094.row==i or false
 return a
end
function D.valid(meta)
 if meta==nil then return true end
 if type(meta)~="table" or type(meta.vin)~="string" or #meta.vin>32 or not meta.vin:match("^Y%d+%-%d+%-[1-8]$")
  or not int(meta.miles,1,999999) or type(meta.wear)~="table" or type(meta.refs)~="table" or type(meta.missing)~="table" then return false end
 local seen={}
 for k,v in pairs(meta.wear) do
  local ref=meta.refs[k]
  if type(k)~="string" or not int(v,0,100) or type(ref)~="string" or ref:sub(1,#meta.vin)~=meta.vin
    or not ref:sub(#meta.vin+1):match("^%-%d+%-%d+$") or seen[ref] or meta.missing[k] then return false end
  seen[ref]=true
 end
 for k in pairs(meta.refs) do if meta.wear[k]==nil then return false end end
 for k,v in pairs(meta.missing) do if type(k)~="string" or v~=true then return false end end
 return true
end
-- A receipt follows the project component. First and second sides keep
-- independent condition values. Repairable items also use their own
-- simulation's current wear, so a rebuild does not rewrite the invoice.
function D.stamp(dst,key,tag,w)
 if type(tag)~="string" or not tag:match("^Y%d+%-%d+%-%d+%-%d+") then return end
 dst.finds094=dst.finds094 or {}
 dst.finds094[key]={tag=tag,wear=w[1],other=w[2]}
end
function D.records(dst)
 if type(dst)~="table" or dst.finds094==nil then return true end
 if type(dst.finds094)~="table" then return false end
 for key,v in pairs(dst.finds094) do
  if type(key)~="string" or #key>48 or type(v)~="table" or type(v.tag)~="string" or #v.tag>48
    or not v.tag:match("^Y%d+%-%d+%-%d+%-%d+%-?%d*$") or not int(v.wear,0,100)
    or v.other~=nil and not int(v.other,0,100) then return false end
 end
 return true
end
function D.config(parts,a)
 -- Use the same native JBeam choices as the car will have at home.
 local C=shadetree_coach600
 for _,k in ipairs(body) do
  local slot="barstow_"..k
  if a.missing094[k] then parts[slot]=""
  elseif a.parts[k]~=0 then
   for _,it in ipairs(C and C.items or {}) do
    if it.sku==a.parts[k] then parts[slot]=it.mounted500 or it.part;break end
   end
  end
 end
 for _,i in ipairs({1,3}) do
  local n=variant(a.parts[i==1 and "wheelsF" or "wheelsR"],1)
  local f=profile.parts({},i,n)
  if f then
   parts[f.wheelSlot],parts[f.tireSlot]=f.wheel,f.tire
   if f.capSlot then parts[f.capSlot]=f.cap end
  end
 end
end
local function chassis(car,a,d)
 local c,r=car.car500,shadetree_running600.ensure(d)
 local gone,w,p=a.missing094,a.wear,a.parts
 local function fit(k,n)
  if c[k] and c[k]>0 and c[k]~=n then c.owned[k..c[k]]=nil end
  c[k],c.staged[k]=n,n
  if n>0 then c.owned[k..n]=true end
 end
 local auto=variant(p.gearbox,1)>3
 fit("gearbox",gone.gearbox and 0 or variant(p.gearbox,1))
 if c.gearbox==0 then c.crossOff=true end
 if auto or gone.clutch then
  for _,k in ipairs({"clutch","pressure","bearing","flywheel"}) do fit(k,0) end
  if gone.clutch then fit("bell",0) else fit("converter",variant(p.clutch,1)) end
 else fit("clutch",variant(p.clutch,1)) end
 fit("diff",gone.diff and 0 or variant(p.diff,1))
 fit("ratio",gone.ratio and 0 or variant(p.ratio,283))
 fit("shaft",gone.shaft and 0 or variant(p.shaft,1))
 for _,k in ipairs({"shaft","gearbox","diff","ratio","clutch","converter"}) do
  local key=k=="converter" and "clutch" or k
  if c[k]>0 then D.stamp(c,k..c[k],a.refs[key],{w[key]}) end
 end
 c.managed=true
 c.shaftWear160=w.shaft or 0
 if auto then c.autoWear160=w.gearbox or 0 end
 r.issued090={}
 for _,k in ipairs({"front","rear"}) do
  c.owned[k.."1"],c.staged[k]=nil,0
 end
 for i,corner in ipairs({"FL","FR","RL","RR"}) do
  local k=i<=2 and "front" or "rear"
  local n=variant(p[i<=2 and "wheelsF" or "wheelsR"],1)
  if gone["wheel_"..corner] then
   c.wheels[i],c.mask[i],c.lugs[i],c.wear[i]=0,0,0,0
   local mate=({"FR","FL","RR","RL"})[i]
   if not gone["wheel_"..mate] then
    c.single094=c.single094 or {}
    c.single094[k..n]=i
   end
  else
   c.wheels[i],c.wear[i]=n,w["wheel_"..corner]
   c.owned[k..n],c.staged[k]=true,n
  end
  for _,item in ipairs(i<3 and {{"shock","shocks","shock_"},{"spring","springs","spring_"}} or {{"rearShock","rearShocks","rshock_"}}) do
   local group,sku,key=item[1],p[item[2]],item[3]..corner
   local id=variant(sku,1)
   local slot=group..i
   if gone[key] or sku==nil then
    r.parts[slot]=0
    r.issued090[slot..":1"],r.issued090[slot..":"..id]=true,true
   else
    r.parts[slot],r.owned[group..id],r.selected[group]=id,true,id
    if id~=1 then r.issued090[slot..":1"]=true end
    r.wear[slot..":"..id]=w[key]
   end
  end
 end
end
local function engine(e,a)
 local gone,w,p=a.missing094,a.wear,a.parts
 local t,s,x,u,h=e.top,e.service,e.systems,e.aux,e.health.damage
 local b={items={},next=1,equipped={},turned={},issued090={},vacant094={}}
 e.bay1000=b
 local function missing(part)
  e.parts=e.parts or {next=1,stock={},used={},selected={},tags={}}
  e.parts.empty510=e.parts.empty510 or {}
  e.parts.empty510[part]=true
 end
 for _,k in ipairs({"battery","radiator"}) do
  if gone[k] then x.fitted[k]=0;b.issued090["m4"..k.."1"]=true
  elseif p[k]~=0 then x.paid[k]=true;x.fitted[k],x.staged[k]=2,2;b.issued090["m4"..k.."1"]=true end
 end
 if gone.battery then x.links.ground,x.links.positive=false,false end
 x.charge=0
 if gone.radiator then x.links.lowerHose,x.links.upperHose=false,false;e.bottom.coolant=0 end
 if shadetree_systems.cool550 then
  if w.radiator then shadetree_systems.cool550.seed(e,"radiator",w.radiator,x.fitted.radiator) end
  if w.pump550 then shadetree_systems.cool550.seed(e,"pump",w.pump550) end
 end
 u.out094={}
 if gone.fan or p.fan=="auxClutch" then u.out094.auxFan=true end
 if gone.fuelpump or not p.fuelpump or p.fuelpump=="auxFuel" then u.out094.auxPump=true end
 if gone.fan then u.fitted.fan=0
 elseif p.fan=="auxClutch" then u.paid.auxClutch=true;u.fitted.fan,u.nextFit.fan=2,2 end
 if gone.fuelpump or not p.fuelpump then
  u.fitted.pump,e.links.pump,e.links.fuel=0,false,false
 elseif p.fuelpump=="auxFuel" then u.paid.auxFuel=true;u.fitted.pump,u.nextFit.pump=2,2 end
 local function lift(k)
  e.loc[k]=-2;e.floor[k]={0,0,-.9};b.vacant094[k]=true
 end
 -- Every yard 353 is a four-barrel. The starter kit's spare two-barrel
 -- and iron intake do not belong to a buyer of this particular car.
 lift("carb");lift("sport");lift("iron")
 e.loc.dual,e.loc.quad=0,0
 if gone.carb then
  lift("quad")
  e.loc.base,e.loc.filter,e.loc.lid,e.loc.nut=3,4,5,6
  e.wing,e.bolts=0,{0,0,0,0}
  e.links.fuel,e.links.vacuum,e.links.throttle=false,false,false
  if gone.intake then lift("dual");e.rail={0,0,0,0,0,0,0,0} end
 elseif p.carb~=0 then
  local perf=shadetree_performance.new()
  local rack=shadetree_performance.carb080
  perf.noFactory094={carb=true}
  perf.owned[p.carb]=true
  perf.stage.carb=variant(p.carb,1)
  rack.shelveBody(perf,p.carb,w.carb)
  rack.swapBody(e,perf)
  perf.fitted.carb=perf.stage.carb
  e.performance=perf
 else e.owned.quad.condition=100-w.carb end
 if p.intake~=0 and not gone.intake then
  local perf=e.performance or shadetree_performance.new()
  perf.noFactory094=perf.noFactory094 or {}
  perf.noFactory094.runner=true
  perf.owned[p.intake]=true
  perf.fitted.runner,perf.stage.runner=variant(p.intake,1),variant(p.intake,1)
  e.performance=perf
 end
 if p.headers~=0 and not (gone.header_L and gone.header_R) then
  u.paid[p.headers]=true;u.nextFit.exhaust=p.headers=="auxLong" and 3 or 2
  u.fitted.left,u.fitted.right=u.nextFit.exhaust,u.nextFit.exhaust
 end
 for j,side in ipairs({"L","R"}) do
  local key="head_"..side
  if gone["header_"..side] or p.headers~=0 then u.out094["auxIron"..j]=true end
  if gone["header_"..side] then
   t.exhaust[j]=false
   if p.headers~=0 and u.paid[p.headers] then u.out094[p.headers..j]=true end
  end
  if gone[key] then t.head[j]=0;s.covers[j]=false
   if s.lay183 then s.lay183["c"..j]=nil end
   for i=j*4-3,j*4 do s.bolts[i]=0 end
   for i=j*8-7,j*8 do
    t.valve[i],t.spring[i],t.bolt[i]=false,false,0
    missing("surgery:valve"..i);missing("surgery:spring"..i)
   end
  else
   t.head[j]=p[key]=="head7" and 2 or 1
   for cyl=j*4-3,j*4 do
    for _,idx in ipairs({32,40,48}) do
     if a.fault~="spring" or idx~=48 or cyl~=a.cyl then h[idx+cyl]=w[key] end
    end
   end
  end
 end
 for i=1,16 do
  if gone.cam or t.head[i<=8 and 1 or 2]==0 or i==1 and gone.push530 then
   s.rods[i],s.rockers[i],s.torque[i]=false,false,0
  end
  if gone.cam then s.lifters[i]=false;missing("service:lifter"..i) end
 end
 if gone.push530 then missing("service:rod1")
 else shadetree_parts.repair510.setPush(e,1,w.push530,a.refs.push530) end
 if w.beam056 then shadetree_health.setBend056(e,1,w.beam056) end
 if gone.chain or gone.pump550 then t.belt,t.pump=false,false;u.belt230=false end
 if gone.pump550 then missing("surgery:pump") end
 if gone.chain then
  t.balancer,t.cover,t.seal,t.chain=false,false,false,false;missing("surgery:chain");missing("surgery:seal")
 else h[74]=w.chain end
 if gone.cam then t.cam,t.camgear,t.crankgear=0,false,false
 else t.cam=variant(p.cam,1);h[73]=w.cam end
 if gone.oilpump then
  e.bottom.pump,e.bottom.pickup,e.bottom.pan,e.bottom.oil=false,false,false,0
  e.bottom.panBolt={0,0,0,0,0,0,0,0};missing("shortblock:pump")
 else h[77]=w.oilpump end
 if gone.oilpan then
  e.bottom.pan,e.bottom.oil=false,0
  e.bottom.panBolt={0,0,0,0,0,0,0,0}
 else e.bottom.pan180=dents180(w.oilpan) end
 if p.oilpan=="oilPan2" then e.bottom.baffle180=true end
 if gone.beam056 then
  e.bottom.piston[1],e.bottom.rodCap[1],e.bottom.rodBolt[1],e.bottom.rodBolt[2]=false,false,0,0
  missing("kit:beam1");missing("shortblock:rodCap1")
 end
 if gone.gearbox then s.links.gearbox=false end
end
local function mounts180(v,e,a)
 for i,k in ipairs({"mountL","mountR"}) do
  if a.missing094[k] then
   v.mountOff180=v.mountOff180 or {};v.mountOff180[k]=true
   e.service.mounts[i]=0
  else
   local n=dents180(a.wear[k])
   if n then v.mount180=v.mount180 or {};v.mount180[k]=n end
  end
 end
end
function D.build(car,a)
 local v=car.vehicle600
 local d={vehicle600=v,business={car500=car.car500}}
 shadetree_coach600.ensure(d)
 v.paint,v.finish,v.weather=a.paint,2,1
 v.yard094={vin=a.vin,miles=a.miles,missing=a.missing094,wear=a.wear,refs=a.refs}
 for _,k in ipairs(body) do
  local n=a.missing094[k] and 0 or variant(a.parts[k],1)
  v.panels[k]=n
  if n~=1 then v.owned[k.."1"]=nil end
  if n>0 then
   v.owned[k..n],v.choice[k]=true,n
   if a.wear[k] then
    v.used500=v.used500 or {}
    v.used500[k..n]=100-a.wear[k]
   end
  end
 end
 if a.impact then v.impact410={[a.impact]=1} end
 if a.blocks then v.damage420=a.blocks end
 chassis(car,a,d)
 engine(car.engine,a)
 mounts180(v,car.engine,a)
 car.asFound=shadetree_health.condition(car.engine)
 return car
end
return D
