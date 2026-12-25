-- 353 hardware and wet kit. Simulation calibration only. See docs/Performance500.md.
local M={}
local carb080=extensions and require("stgCarb065") or dofile("mod/lua/common/stgCarb065.lua")
M.carb080=carb080
local fmt,min,max=string.format,math.min,math.max
local exchangePrice=49
local function clip(x) return max(0,min(1,x)) end
local slots={
 {"rocker","Rocker rails","Both valve covers off","camshaft",{"1.50 stamped",0,1.5},{"1.60 roller",242,1.6},{"1.70 roller",285,1.7}},
 {"spring","Spring set","Both valve covers off","head1",{"As supplied",0,0},{"135 lb dual",185,135},{"165 lb race",259,165}},
 {"rod","Rod upgrade","Remove all pistons","piston",{"Original beams",0,0},{"Forged I-beam",525,1},{"Light H-beam",810,2}},
 {"piston","Crown & pin set","Remove all pistons","piston",{"Original pins",0,0,0},{"Forged flat / +.005 pin",574,3,.005},{"Forged dish / -.010 pin",621,14,-.01}},
 {"gasket","Gasket pair","Remove both gaskets","head1",{".039 composite",0,.039},{".027 steel",94,.027},{".055 steel",121,.055}},
 {"runner","Runner insert","Lift carburetor first","longblock",{"Standard",0,0},{"Long runner",178,-1},{"Short runner",225,1}},
 {"carb","4V main body","Lift carburetor first","quad",{"650 vacuum",0,650},{"550 vacuum",175,550},{"750 mechanical",235,750},{"850 mechanical",274,850}},
 {"collector","Collector pair","At right exhaust bank","head2",{"As supplied",0,0},{"2.5 in merge",110,-1},{"3.5 in race",145,1}}
}
M.slots=slots
local catalog={}
for _,s in ipairs(slots) do
 for i=5,#s do catalog[#catalog+1]={slot=s,id=i-4,opt=s[i]} end
end
local items={"bottle","plate","blue","red","line","feedT","switch"}
M.items=items
-- Keep upgrade packages as one matched set. Individual rebuild spares
-- continue to occupy their own seats and keep their own wear histories.
local packageMesh={rocker="rocker",spring="spring",rod="conrod",piston="piston",gasket="headSeal",
 runner="inlet9002",carb="quad",collector="header"}
local function physical(d)
 return d.bay1000 and shadetree_parts120 and shadetree_delivery170 and shadetree_bay1000
end
-- Factory take-offs normally came with the original engine. An upgraded
-- donor did not also bring the parts discarded by its previous owner.
local stock094={carb=160,runner=98}
local function owns(p,k,n)
 return n==1 and not (p.noFactory094 and p.noFactory094[k]) or p.owned[k..n]==true
end
function M.packages090(p,out)
 for _,row in ipairs(catalog) do
  local k,n=row.slot[1],row.id
  if owns(p,k,n) then
   out[#out+1]={kind="performance",id=k,key="p9"..k..n,model=packageMesh[k],label=row.slot[2].."   /   "..row.opt[1],
    installed=p.fitted[k]==n,owned=true,variant=n,package090=true}
  end
 end
end
local function state(d) return d.performance or M.new() end
function M.new()
 local p={rev=1,fitted={},stage={},owned={},kit=false,refill=false,lb=0,open=false,armed=false,jet=1,fuel=1,retard=2}
 for _,k in ipairs(items) do p[k]=false end
 for _,s in ipairs(slots) do p.fitted[s[1]]=1;p.stage[s[1]]=1 end
 return p
end
local function int(n,b) return type(n)=="number" and n>0 and n<=b and n%1==0 end
-- Matched drive kits. Installation stays physical after parts are staged.
local rootsStock={
 {"Cascade 6-71",2690,"r6Case1","411 ci per turn. Swap to the dual 4V intake, then lift the carb. Includes the full drive, twin carb kit and scoop."},
 {"Cascade 8-71",3280,"r6Case2","436 ci per turn. Higher flow and heat. Requires the dual 4V intake and an open or cut hood."},
 {"32T crank drive",0,"r6Crank1","Factory kit pulley. Remove the belt before swapping."},
 {"40T crank drive",214,"r6Crank2","Faster rotor speed. Recheck charge temperature and fuel pressure."},
 {"44T rotor pulley",0,"r6Snout1","Street drive. Larger pulley turns the compressor slower."},
 {"38T rotor pulley",134,"r6Snout2","Shorter ratio. Greater boost costs drive power and raises octane demand."},
 {"Gilmer belt",58,"r6Belt","Spare belt. Release idler tension and remove old belt before fitting."}
}
local bits={"base","adapter","idler","belt","second","rail","scoop","spare"}
-- 0.12.0 parts live in power120 and are required only when used.
local function P12() return require("power120") end
local function roots()
 local b={size=0,crank=0,upper=0,wear=0,tension=1,enrich=0,staged=1,lower=1,top=1,owned={}}
 for _,k in ipairs(bits) do b[k]=false end
 return b
end
M.newRoots=roots
-- Size 3 is the 177 street case. It runs one 4V on top and its own snout
-- pulleys, upper 3 (street) and 4 (hot). top3 is its staged snout, nil in old saves.
local function rootsValid(b)
 if not b then return b==nil end
 if type(b)~="table" or type(b.owned)~="table" or type(b.wear)~="number" or not (b.wear>=0 and b.wear<=100)
 or not int(b.tension,5) or type(b.enrich)~="number" or not int(b.enrich+1,9) then return false end
 for _,v in pairs(b.owned) do if type(v)~="boolean" then return false end end
 for _,k in ipairs(bits) do if type(b[k])~="boolean" then return false end end
 for _,k in ipairs({"size","crank","upper","lower","top","staged"}) do
  local n=b[k]
  local top=(k=="size" or k=="staged") and 3 or k=="upper" and 4 or 2
  if not int(n,top) and not (n==0 and (k=="size" or k=="upper" or k=="crank")) then return false end
 end
 if b.top3~=nil and b.top3~=3 and b.top3~=4 or b.top3==4 and not b.owned.small then return false end
 for _,k in ipairs({"size","staged"}) do if b[k]>0 and not b.owned["s"..b[k]] then return false end end
 if (b.crank==2 or b.lower==2) and not b.owned.drive then return false end
 if (b.upper==2 or b.top==2) and not b.owned.quick or b.upper==4 and not b.owned.small then return false end
 if b.upper>0 and (b.upper>2)~=(b.size==3) then return false end
 if b.size>0 and not b.base or b.size==0 and (b.upper>0 or b.adapter or b.idler) then return false end
 if b.belt and (not b.idler or b.upper==0 or b.crank==0) then return false end
 if b.size==3 and (b.second or b.rail) or b.scoop and b.size==3 and not b.adapter then return false end
 if b.second and not b.adapter or b.rail and not b.second or b.scoop and b.size~=3 and not b.second then return false end
 return true
end
function M.raised(d)
 local b=d.performance and d.performance.roots
 return b~=nil and b.size>0
end
function M.clearance(d)
 local hood=shadetree_coach600 and shadetree_coach600.hood(d) or 1
 if hood~=0 and hood~=3 then return "Body & cabin   /   Remove hood or fit a cutout" end
end
local function rootsFault(d)
 local b=d.performance and d.performance.roots
 if not b or not b.base then return end
 if b.size==0 or not b.adapter then return "Seal blower manifold and fit carb adapter" end
 if d.service.stage=="vehicle" then
  local why=M.clearance(d)
  if why then return why end
 end
 if b.size==3 then
  if not shadetree_assembly.installed(d) then return "Fit the 4V on the 177 adapter" end
 elseif not b.second or not b.rail then return "Fit front 4V carb and fuel distribution block" end
 if not b.belt then return "Fit blower drive and belt" end
end
local function rootRows(p,add)
 local b=p.roots
 for i,r in ipairs(rootsStock) do
  local paid=b and (i==1 and b.owned.s1 or i==2 and b.owned.s2 or i==3 or i==4 and b.owned.drive or i==5 or i==6 and b.owned.quick or i==7 and b.spare)
  local active=b and (i<=2 and b.size==i or (i==3 or i==4) and b.crank==i-2 or (i==5 or i==6) and b.upper==i-4)
  local staged=b and (i<=2 and b.staged==i or (i==3 or i==4) and b.lower==i-2 or (i==5 or i==6) and b.top==i-4 or i==7 and b.spare)
  local status=active and "Fitted" or staged and "Staged" or paid and "On rack" or i>2 and not b and "Kit required" or "Available"
  local price=not paid and r[2]>0 and r[2] or nil
  add(r[1],price,"Roots   /   "..status,r[4],r[3],price and "Buy + stage" or "Stage")
 end
end
local function rootBuy(p,index)
 local b=p.roots or roots()
 if index<=2 then b.staged=index;b.owned["s"..index]=true
 elseif index<=4 then b.lower=index-2;if index==4 then b.owned.drive=true end
 elseif index<=6 then b.top=index-4;if index==6 then b.owned.quick=true end
 else b.spare=true end
 p.roots=b
end
local change
local function rootUse(d,p,key,delta)
 local b=p.roots
 if not b then return false,"Order a Roots kit first" end
 local k=key:sub(3)
 local A=shadetree_assembly
 local carb=A.installed(d)
 if k=="idler" and b.idler and delta~=0 then
  b.tension=min(5,max(1,b.tension+(delta>0 and 1 or -1)))
 elseif k=="rail" and b.rail and delta~=0 then
  b.enrich=min(8,max(0,b.enrich+(delta>0 and 1 or -1)))
 elseif delta~=0 then return false,"K to fit or remove"
 elseif k=="base" then
  if not b.base and shadetree_turbo130 and shadetree_turbo130.has(d,"turboHot130") then return false,"Remove collector bridge first" end
  if shadetree_street120 and shadetree_street120.rise(d)>0 then return false,"Remove the spacer first" end
  if carb or p.plate or b.size>0 then return false,"Lift the carb, wet plate and blower first" end
  if d.loc.dual~=0 then return false,"Swap to the dual 4V intake first" end
  for _,n in ipairs(d.rail) do if n~=3 then return false,"Tighten all eight intake bolts" end end
  b.base=not b.base
 elseif k=="size" then
  if not b.base then return false,"Fit blower manifold first" end
  if b.adapter or b.upper>0 or b.idler or carb then return false,"Strip the top and front drive first" end
  if b.size==0 and d.service.stage=="vehicle" and M.clearance(d) then return false,M.clearance(d) end
  b.size=b.size>0 and 0 or b.staged
 elseif k=="crank" then
  if b.belt then return false,"Remove the drive belt" end
  if not d.top.balancer and b.crank==0 then return false,"Install harmonic damper" end
  b.crank=b.crank>0 and 0 or b.lower
 elseif b.size==0 then return false,"Mount the blower case first"
 elseif k=="upper" then
  if b.belt then return false,"Remove the drive belt" end
  b.upper=b.upper>0 and 0 or b.size==3 and (b.top3 or 3) or b.top
 elseif k=="idler" then
  if b.belt then return false,"Back off idler with U and remove the belt" end
  b.idler=not b.idler;b.tension=1
 elseif k=="belt" then
  if b.upper==0 or b.crank==0 or not b.idler then return false,"Fit both pulleys and idler first" end
  if b.tension>1 then return false,"Back off the idler with U" end
  if not b.belt and b.spare then b.spare=false;b.wear=0 end
  if not b.belt and b.wear>=100 then return false,"Order a replacement Gilmer belt" end
  b.belt=not b.belt
 elseif k=="adapter" then
  if carb or b.second then return false,"Lift both carbs" end
  if b.scoop then return false,"Remove the scoop first" end
  if p.plate then return false,"Lift the wet plate before its adapter" end
  b.adapter=not b.adapter
 elseif b.size==3 and (k=="second" or k=="rail") then return false,"The 177 runs a single 4V"
 elseif k=="scoop" and b.size==3 then
  if not b.scoop and not (b.adapter and carb) then return false,"Fit the 4V on the adapter first" end
  b.scoop=not b.scoop
 elseif k=="second" then
  if not b.adapter or not carb then return false,"Fit adapter, then fit the rear 4V normally" end
  if b.rail or b.scoop then return false,"Remove scoop and fuel distribution block" end
  b.second=not b.second
 elseif k=="rail" then
  if not b.second then return false,"Fit both carbs first" end
  b.rail=not b.rail
 elseif k=="scoop" then
  if not b.second then return false,"Fit both carbs first" end
  b.scoop=not b.scoop
 else return false,"Unknown drive fitting" end
 change(d,p)
 return true
end
function M.rootPacket(d,t)
 local b=d.performance and d.performance.roots
 if not b or b.size==0 or not b.belt then return end
 t=t or shadetree_tune.report(d)
 local ratio=(b.crank==2 and 40 or 32)/(b.upper==2 and 38 or 44)
 -- The 177 snout is overdriven: 75% street or 90% hot, times the crank step.
 if b.size==3 then ratio=(b.crank==2 and 40 or 32)/32*(b.upper==4 and 1.9 or 1.75) end
 local cfm=(shadetree_catalog900 and shadetree_catalog900.spec(d) or {}).cfm or M.spec(d).cfm
 return {[14]=b.size,[15]=ratio,[16]=t.ci,[17]=t.ve,[18]=b.size==3 and cfm or cfm*2,[19]=t.octane,
  [20]=t.dcr,[21]=t.advance,[22]=b.tension,[23]=b.wear,[24]=b.enrich,[25]=d.bottom.forged and 1 or 0}
end
function M.rootEstimate(d,rpm,t)
 t=t or shadetree_tune.report(d)
 local a=M.rootPacket(d,t)
 if not a then return end
 local sys=d.systems
 local feed=sys and sys.fitted.regulator==2 and sys.pressure or 5.5
 local solver=require("stgRoots600")
 local b=solver.solve(a,rpm,1,feed,t.lambda,a[23],0)
 if t.efi then
  local mixture=require("stgEfi120").step(t.efi,rpm,1,false,true,0,0,b.psi)
  return solver.solve(a,rpm,1,5.5*math.min(1,t.efi.psi/50),mixture,a[23],0)
 end
 return b
end
function M.valid(d)
 local p=d.performance
 if p==nil then return true end
 if type(p)~="table" or type(p.fitted)~="table" or type(p.stage)~="table" or type(p.owned)~="table"
 or not rootsValid(p.roots) or not int(p.rev,1000000000) or type(p.lb)~="number" or not (p.lb>=0 and p.lb<=10) or not int(p.jet,4) or not int(p.fuel,4)
 or type(p.retard)~="number" or not int(p.retard+1,13) then return false end
 for _,k in ipairs({"kit","open","refill","armed"}) do if type(p[k])~="boolean" then return false end end
 -- 0.17.0 activation mode. nil in older saves means the manual button.
 if p.free230~=nil and (p.free230~=true or not p.line or p.open) then return false end
 if p.auto~=nil and type(p.auto)~="boolean" then return false end
 for _,k in ipairs(items) do if type(p[k])~="boolean" or p[k] and not p.kit then return false end end
 if p.plate and p.roots and p.roots.base and (p.roots.size~=3 or not p.roots.adapter) then return false end
 if p.open and not p.bottle or p.armed and not p.switch or p.line and not ((p.bottle or p.free230) and p.blue) or p.feedT and not p.red or (p.blue or p.red) and not p.plate then return false end
 if p.n120~=nil and not P12().valid(p) then return false end
 if p.exchange090~=nil and (not p.kit or not p.refill or
    p.exchange090~="ordered" and p.exchange090~="returned" or p.exchange090=="returned" and p.bottle) then return false end
 -- Receipts reflect the sale date. Future catalog changes must not rewrite
 -- what an existing customer paid, or break a pending return on load.
 if p.exchangePaid090~=nil and (not p.exchange090 or not int(p.exchangePaid090,10000)) then return false end
 if p.noFactory094~=nil then
  if type(p.noFactory094)~="table" then return false end
  for k,v in pairs(p.noFactory094) do
   if not stock094[k] or v~=true then return false end
  end
 end
 if p.receipts090~=nil then
  if type(p.receipts090)~="table" then return false end
  for key,price in pairs(p.receipts090) do
   local valid=false
   for _,c in ipairs(catalog) do
    local k=c.slot[1]
    if (c.id>1 or p.noFactory094 and p.noFactory094[k]) and key=="p9"..k..c.id and p.owned[k..c.id] and p.fitted[k]~=c.id and int(price,10000) then valid=true;break end
   end
   if not valid then return false end
  end
 end
 for _,s in ipairs(slots) do
  local k=s[1]
  for _,a in ipairs({p.fitted,p.stage}) do
   if not int(a[k],#s-4) or not owns(p,k,a[k]) then return false end
  end
 end
 return carb080.validRack(p)
end
local live=setmetatable({},{__mode="k"})
function M.clearReadings(d) live[d]=nil end
change=function(d,p)
 p.rev=p.rev%1000000000+1
 d.performance=p
 live[d]=nil
end
local function option(p,n) return slots[n][4+p.fitted[slots[n][1]]] end
function M.spec(d)
 local p=state(d)
 local piston=option(p,4)
 return {ratio=option(p,1)[3],spring=option(p,2)[3],rod=option(p,3)[3],pin=piston[4],dish=piston[3],thickness=option(p,5)[3],
 runner=option(p,6)[3],cfm=option(p,7)[3],collector=option(p,8)[3]}
end
function M.geometry(d,out)
 local x,b=M.spec(d),d.bottom
 local gap=out.deckGap-x.pin
 local vol=out.ci*16.387064/8
 local delta=math.pi/4*16.387064*(4.1^2*(x.thickness-.039)-(out.bore or b.bore)^2*x.pin)+(x.dish>0 and x.dish-b.dish or 0)
 if delta~=0 then out.cr=1+vol/(vol/(out.cr-1)+delta) end
 out.deckGap=gap;out.clearance=gap+x.thickness
 return out
end
function M.fault(d)
 if d.performance and d.bottom and d.bottom.crank and shadetree_dyno.spec(d).clearance<=0 then return "Piston contact / check pin height and gasket" end
 return rootsFault(d)
end
-- The stock map already accounts for stock inlet and outlet restriction.
-- Evaluate changes relative to its 650 vacuum body at the same flow demand.
function M.trim(p,rpm)
 local a=p.performance
 if not a then return 0 end
 local high=clip((rpm-2200)/3200)
 local tune=(a.runner*.055+a.collector*.032)*(2*high-1)
 -- WOT restriction lives in tune.airflow. Only actual carburetors
 -- receive a secondary-opening penalty from the catalog.
 return tune+(p.induction and shadetree_catalog900.trim(p.induction,rpm) or 0)
end
local shot={50,75,100,150}
M.shot=shot
-- 11..14 come only from the 0.12.0 activation safety (power120.nitrous).
local reasons={"Switch off","Bottle closed","Check plumbing","Empty","Throttle","RPM window","Fuel pressure","Firing","Ready","Native kit active",
 "Safety: lean","Safety: engine hot","Safety: knock","Safety: bottle pressure","Launch hold"}
M.reasons=reasons
function M.status(d)
 local p=state(d)
 local v=live[d] or {}
 return {psi=v.psi or p.open and 900*clip(p.lb/1.25) or 0,lb=p.lb,hp=v.hp or 0,armed=p.armed,lambda=v.lambda,knock=v.knock or 0,
 boost=v.boost or 0,iat=v.iat or 68,belt=p.roots and 100-p.roots.wear or 0,roots=M.raised(d),
 driveRPM=v.driveRPM or 0,rootsHP=v.rootsHP or 0,slip=v.slip or 0,reason=reasons[v.reason] or (p.armed and "Armed" or "Switch off"),float=v.float or 0}
end
-- GE receives coolant/oil in Fahrenheit and clutch in Celsius. The
-- transmission dial uses the clutch temperature as a heat proxy.
-- The seam a leak leaves from, and the car the oil slosh model follows. Sent
-- on change and every two seconds, since a car refresh forgets it.
local seam096={}
local function signals096(id,d,r)
 if shadetree_trackheat900 and shadetree_trackheat900.bind096 then shadetree_trackheat900.bind096(id,d,r) end
 if not shadetree_health or not shadetree_health.leaks096 or not scenetree then return end
 local x=shadetree_health.leaks096(d)
 local key=fmt("%q,%.2f,%q",x.oilAt,x.water,x.waterAt)
 seam096.wait=(seam096.wait or 0)-1
 if seam096.id==id and seam096.key==key and seam096.wait>0 then return end
 local car=scenetree.findObjectById(id)
 if not car then return end
 seam096.id,seam096.key,seam096.wait=id,key,16
 car:queueLuaCommand("if stgSmoke and stgSmoke.weep then stgSmoke.weep("..key..") end")
end
function M.needles(id,d,r)
 if d and r then signals096(id,d,r) end
 local panels=d and d.vehicle600 and d.vehicle600.panels
 if not panels or panels.cluster~=1 or not r then return end
 local car=scenetree.findObjectById(id)
 if not car then return end
 local kit=r.kit or {}
 local roll=r.rolling or (shadetree_workshop and shadetree_workshop.liveChassis) or {}
 local afr=(r.rpm or 0)>400 and (kit.lambda or 0)*(d.tune and d.tune.fuel==4 and 9.8 or 14.7) or 0
 local trans=roll.clutchTemp and roll.clutchTemp*1.8+32 or 0
 car:queueLuaCommand(fmt("local v=electrics.values;v.stg6oil,v.stg6water,v.stg6temp,v.stg6boost,v.stg6afr,v.stg6volt,v.stg6fuel,v.stg6trans=%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f",
  clip((r.psi or 0)/100),clip((r.coolantTemp or 0)/300),clip((r.oilTemp or 0)/300),clip((kit.boost or 0)/20),
  clip(afr/20),clip((r.volts or 0)/20),clip((r.fuelPsi or 0)/(r.efi130 and 75 or 15)),clip(trans/300)))
end
local guide={
 rocker={"Original cam card lift.","More lift, less spring margin.","Highest lift. Check valve clearance."},
 spring={"Returns to the head's supplied pressure.","More control above 5,000 rpm.","Controls aggressive lobes with a friction cost."},
 rod={"Uses the fitted rod's rating.","Greater bearing margin at high rpm.","Lightest set. Faster revs and strongest beams."},
 piston={"Restores original dish and pin dimensions.","3 cc reliefs. Raises compression and knock risk.","14 cc dish. More clearance and lower compression."},
 gasket={"Original crush thickness.","Less clearance and more compression.","More clearance and less compression."},
 runner={"Broad factory power band.","Favors low-speed torque.","Favors high-rpm filling."},
 carb={"Balanced 4V vacuum secondaries.","Strong low-end response, less top-end flow.","Earlier secondaries. Check pump shot.","For high demand. Can bog on small combinations."},
 collector={"Restores original exhaust tuning.","Moves scavenging lower in the rev range.","Trades low-end response for high-rpm flow."}
}
function M.rows(d)
 local p=state(d)
 local s=M.status(d)
 local rows={}
 local family="nitrous"
 local function add(name,price,spec,tip,mesh,action,lines)
  rows[#rows+1]={family=family,name=name,label=name,price=price,spec=spec,tip=tip,detail=tip,mesh=mesh,action=action,value=price and "$"..price or spec,lines=lines or {spec,tip}}
 end
 add("Wet plate kit",not p.kit and 695 or nil,p.kit and s.reason or "10 lb / 50 hp jets included",p.kit and fmt("%.1f/10 lb, %d hp nitrous / %d hp fuel. E on red trunk valve, then arm under dash. %s above 3000 rpm.",s.lb,shot[p.jet],shot[p.fuel],p.auto and "Sprays automatically at full throttle" or "Hold Alt B at full throttle") or "Single 4V flange, turbo EFI or 177 adapter. Includes a full 10 lb bottle. Match both jets for a nominal 50, 75, 100 or 150 hp shot. Wheel power varies.","p5plate",p.kit and "Inspect" or "Buy + stage",
  {fmt("%.2f lb    %.0f psi    %s",s.lb,s.psi,s.reason),fmt("N2O %d    Fuel %d    Retard %d°",shot[p.jet],shot[p.fuel],p.retard),"E on red trunk valve, then arm under the dash",p.auto and "Automatic at full throttle" or "Hold Alt B at full throttle","Active between 3000 rpm and limiter margin"})
 add("Bottle exchange",not p.refill and exchangePrice or nil,p.refill and "Full bottle waiting" or fmt("%.2f lb left",s.lb),"Disarm. E on the red valve to close, then on the blue union to disconnect. Lift the bottle and seat it again to exchange.","p5bottle",p.refill and "Ready" or "Reserve exchange")
 if physical(d) and (not p.refill or p.exchange090) then
  local row=rows[2]
  row.tip="Disarm and close the valve. Disconnect the blue union and lift the bottle. At the delivery pallet hold Alt I and press E twice to return it. Fit the new bottle in the trunk."
  row.action=p.exchange090 and "Locate" or "Deliver"
  row.alder510=not p.refill and p.kit and getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil
  if p.exchange090 then row.spec="Full bottle   /   "..shadetree_parts120.location(d,"p9exchange") end
  row.lines={row.spec,row.tip}
 end
 for _,r in ipairs(catalog) do
  local k,i=r.slot[1],r.id
  local owned=owns(p,k,i)
  local status=p.fitted[k]==i and "Fitted" or p.stage[k]==i and "Staged" or owned and "Shelf" or "In stock"
  local spec=r.slot[2].." / "..status
  if k=="carb" then
   local h=p.fitted.carb==i and d.carb065 and d.carb065.quad or p.carbRack080 and p.carbRack080["carb"..i]
   if h and h.bodyWear080 then spec=spec.." / Yard body" end
  end
  family=k
  add(r.opt[1],not owned and (i==1 and stock094[k] or r.opt[2]) or nil,spec,guide[k][i].." "..r.slot[3]..". K to swap.",r.slot[4],owned and "Stage" or "Buy + stage")
  if physical(d) then
   local a=rows[#rows]
   a.part120="p9"..k..i
   a.location=shadetree_parts120.location(d,a.part120)
   a.spec=r.slot[2].." / "..a.location
   a.action=not owned and "Deliver" or p.fitted[k]==i and "Fitted" or "Locate"
   a.alder510=not owned and getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil
   a.tip=guide[k][i].." "..r.slot[3]..". Carry the set to the exposed mount. E swaps sets and leaves the old one in hand."
   a.lines={a.spec,a.tip}
  end
 end
 family="roots"
 rootRows(p,add)
 return rows
end
function M.buy(d,i)
 local p,b=state(d),d.business
 if not M.valid(d) then return false,"Invalid selection" end
 local r=M.rows(d)[i]
 if not r then return false,"Invalid selection" end
 if i>29 and not p.roots then return false,"Order a complete Roots kit first" end
 if i==2 and not p.kit then return false,"Order wet plate kit first" end
 if i==2 and physical(d) then
  if p.refill then return true,r.spec end
  if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
  if b and b.economy and b.cash<r.price then return false,"Insufficient cash" end
  p.refill,p.exchange090=true,"ordered"
  if not shadetree_parts120.reconcile(d) then
   p.refill,p.exchange090=false,nil
   shadetree_parts120.reconcile(d)
   return false,"Clear space on the back shelves"
  end
  if b and b.economy then p.exchangePaid090=r.price;shadetree_business.post700(d,b,r.name,-r.price) end
  return true,"Full bottle ordered   /   Return old bottle on the pallet"
 end
 if physical(d) and r.part120 then
  if not r.price then return true,r.name.."   /   "..r.location end
  if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
  if b and b.economy and b.cash<r.price then return false,"Insufficient cash" end
  local c=catalog[i-2]
  local sku=c.slot[1]..c.id
  d.performance=p
  p.owned[sku]=true
  if not shadetree_parts120.reconcile(d) then
   p.owned[sku]=nil
   shadetree_parts120.reconcile(d)
   return false,"Clear space on the back shelves"
  end
  if b and b.economy then
   p.receipts090=p.receipts090 or {}
   p.receipts090[r.part120]=r.price
   shadetree_business.post700(d,b,r.name,-r.price)
  end
  return true,r.name.."   /   Check Deliveries"
 end
 if r.price and b and b.economy then
  if b.cash<r.price then return false,"Insufficient cash" end
  b.cash=b.cash-r.price
  table.insert(b.journal,1,{name=r.name,spec="Speed shop / -$"..r.price,tip="Balance $"..b.cash})
  if #b.journal>40 then table.remove(b.journal) end
 end
 if i==1 then
  if p.kit then return true,fmt("%s   /   N2O %d   Fuel %d   Retard %d°",M.status(d).reason,shot[p.jet],shot[p.fuel],p.retard) end
  -- Reject pre-purchase reports from the car, which still show an empty bottle.
  p.kit=true;p.lb=10
  change(d,p)
 elseif i==2 then
  p.refill=true
  d.performance=p
  return true,"Exchange reserved. Close the red valve, release the blue union and lift the bottle. E at the cradle to exchange."
 elseif i>27 then rootBuy(p,i-27)
 else
  local c=catalog[i-2]
  local k=c.slot[1]
  p.owned[k..c.id]=true;p.stage[k]=c.id
 end
 d.performance=p
 return true,r.name.." staged"
end
local function any(t)
 for _,v in ipairs(t) do if v then return true end end
end
local function swap(d,p,k)
 for _,s in ipairs(slots) do if k==s[1] then
  if p.stage[k]==p.fitted[k] then return false,"Stage an alternate "..s[2]:lower().." at the laptop" end
  if ((k=="spring" or k=="rocker") and any(d.service.covers))
    or ((k=="piston" or k=="rod") and any(d.bottom.piston))
    or (k=="gasket" and any(d.top.gasket))
    or ((k=="runner" or k=="carb") and shadetree_assembly.installed(d)) then return false,s[3] end
  if k=="carb" then carb080.swapBody(d,p) end
  p.fitted[k]=p.stage[k]
  if p.receipts090 then p.receipts090["p9"..k..p.fitted[k]]=nil end
  if k=="rod" or k=="piston" then d.bottom.balanced=false end
  change(d,p)
  return true,s[4+p.fitted[k]][1].." fitted"
 end end
end
function M.install090(d,r)
 local p=d.performance
 local k=r.id
 if not p or not r.package090 or not owns(p,k,r.variant) then return false,"Bring the matching set" end
 local prior=p.stage[k]
 p.stage[k]=r.variant
 local ok,msg=swap(d,p,k)
 if not ok then p.stage[k]=prior;return false,msg end
 return true,msg
end
function M.use(d,k,delta,exchange)
 local p=state(d)
 if physical(d) and packageMesh[k] then return false,"Bring the matching set to the mount" end
 if k and k:sub(1,2)=="r6" then return rootUse(d,p,k,delta) end
 -- quiet changes (purge, heater switch, controller settings) keep the vehicle
 -- run state. Resend power120.packet after any accepted n2 action.
 if k and k:sub(1,2)=="n2" then
  local ok,msg,quiet=P12().use(d,p,k,delta)
  if ok then if quiet then d.performance=p else change(d,p) end end
  return ok,msg
 end
 if p.n120 and delta==0 and not p.armed and not p.open then
  local why=P12().blocks(p,k)
  if why then return false,why end
 end
 if k=="plate" and shadetree_street120 and shadetree_street120.rise(d)>0 then return false,"Remove the spacer first" end
 if k=="plate" and p.roots and p.roots.base then
  if p.roots.size~=3 then return false,"The wet plate needs a single 4V flange. Dual blower carbs use two." end
  if not p.roots.adapter then return false,"Fit the 177 single 4V adapter first" end
 end
 if delta==0 then
  local ok,msg=swap(d,p,k)
  if ok~=nil then return ok,msg end
 end
 if not p.kit then return false,"Stage hardware at laptop" end
 if k=="mode" then
  if not p.switch then return false,"Fit switch panel first" end
  if delta~=0 then return false,"Use K" end
  p.auto=not p.auto
  change(d,p)
  return true,M.indicator(d)
 end
 if p.armed and k~="arm" then return false,"Disarm at switch first" end
 if k=="arm" and p.switch and delta==0 then p.armed=not p.armed
 elseif k=="valve" and p.bottle and delta==0 then
  if not p.open and (not p.line or p.free230) then return false,"Connect blue line first" end
  p.open=not p.open
 elseif p.open then return false,"Close bottle valve first"
 elseif k=="coupling230" and p.line and delta==0 then
  if not p.bottle then return false,"Seat the bottle first" end
  p.free230=not p.free230 or nil
 elseif k=="retard" or k=="jet" or k=="fuel" then
  if k=="retard" and not p.switch or k=="jet" and not p.blue or k=="fuel" and not p.red then return false,"Fit hardware first" end
  if delta==0 then return false,"Scroll to change the setting" end
  p[k]=max(k=="retard" and 0 or 1,min(k=="retard" and 12 or 4,p[k]+(delta>0 and 1 or -1)))
 elseif delta~=0 then return false,"Use K to fit or remove"
 else
  local allowed=false
  for _,key in ipairs(items) do if key==k then allowed=true end end
  if not allowed then return false,"Aim at hardware" end
  if k=="plate" and (shadetree_assembly.installed(d) or p.blue or p.red) then return false,"Lift carb and solenoids first" end
  if (k=="blue" or k=="red") and not p.plate then return false,"Fit plate under carb first" end
  if k=="line" and not p.line and not (p.blue and p.bottle) then return false,"Fit blue solenoid and bottle" end
  if k=="feedT" and not p.red then return false,"Fit fuel solenoid" end
  if k=="bottle" and p.line and not p.free230 then return false,"E on the blue union beside the valve first" end
  if k=="blue" and p.line or k=="red" and p.feedT then return false,"Disconnect line first" end
  if k=="line" then p.free230=nil end
  if k=="bottle" and not p.bottle and p.refill and (not p.exchange090 or exchange) then
   if p.exchange090 and p.exchange090~="returned" then return false,"Return the old bottle at the delivery pallet first" end
   p.lb=10;p.refill=false
   p.exchange090,p.exchangePaid090=nil,nil
   if p.n120 then P12().exchanged(p) end
  end
  p[k]=not p[k]
 end
 change(d,p)
 if k=="valve" then return true,fmt("Valve %s   /   %.1f of 10 lb",p.open and "open" or "closed",p.lb) end
 if k=="coupling230" then return true,p.free230 and "Blue feed loose   /   E on the bottle to lift" or "Blue feed connected   /   E on red valve to open" end
 if k=="jet" or k=="fuel" then return true,fmt("Nitrous %d hp   /   Fuel %d hp   /   %s",shot[p.jet],shot[p.fuel],p.jet==p.fuel and "Matched" or "Check jet mismatch") end
 return true
end
-- 0.17.0 under-dash panel. Readable from the driver's seat and the HUD.
function M.indicator(d)
 local p=d.performance
 if not p or not p.kit or not p.switch then return "N2O   /   no panel" end
 local mode=p.auto and "Auto WOT" or "Button"
 local state=not p.bottle and "Fit bottle" or p.lb<=.001 and (p.refill and "Empty, exchange ready" or "Empty, exchange $"..exchangePrice) or (p.free230 or not p.line) and "Connect blue line" or p.jet~=p.fuel and "Jet mismatch" or p.armed and p.open and M.status(d).reason
 if p.bottle then state=(p.open and "Valve open" or "Valve closed")..(state and " / "..state or "") end
 return fmt("N2O %s  ·  %s  ·  %d shot  ·  %.1f/10 lb  ·  %.0f psi  ·  %s",p.armed and "ARMED" or "SAFE",mode,shot[p.jet],p.lb,p.open and M.status(d).psi or 0,state)
end
-- Arm or change mode from the driver's seat. Same switches as the panel K
-- actions, so the vehicle keeps every activation limit. id is the car.
function M.cabin(d,what,id)
 local p=d and d.performance
 if not p or not p.kit or not p.switch then return false,"Fit the wet-kit switch panel first" end
 if not d.service or d.service.stage~="vehicle" then return false,"Put the V8 back in the car first" end
 if what=="arm" then p.armed=not p.armed
 elseif what=="mode" then p.auto=not p.auto
 else return false,"Unknown switch" end
 local car=id and scenetree and scenetree.findObjectById(id)
 if car then car:queueLuaCommand(fmt("if stgCarb and stgCarb.cabin170 then stgCarb.cabin170(%d) end",p.armed and (p.auto and 2 or 1) or 0)) end
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("switch",.22) end
 return true,M.indicator(d)
end
function M.spray(on)
 local v=be:getPlayerVehicle(0)
 if v then v:queueLuaCommand("if stgCarb then stgCarb.spray("..(on and "true" or "false")..") end") end
end
-- Game durability thresholds in Nm of net combustion torque. A balanced
-- assembly still has a weakest member. Native cumulative overload stays live.
function M.strength(d)
 local b=d.bottom
 if not b.forged or not b.balanced then return 550 end
 local x=M.spec(d)
 local rods=x.rod==2 and 1240 or x.rod==1 and 980 or b.rodId==6 and 1120 or 770
 local pins=(x.dish>0 or (b.pistonId>=14 and b.pistonId<=16)) and 1200 or 790
 return math.min(1240,rods,pins)
end
function M.packet(d)
 if not d.service or d.service.stage~="vehicle" then return "nil" end
 local p,x=state(d),M.spec(d)
 local b=d.bottom
 local e=shadetree_engineering.report(d)
 local rod=x.rod==2 and 7400 or x.rod==1 and 6800 or b.rodId==6 and 6600 or 5650
 local forged=x.dish>0 or b.pistonId>=14
 local mass=1+(b.stroke/3.51-1)*.8-(x.rod==2 and .055 or x.rod==1 and .022 or 0)-(forged and .017 or 0)
 local inlet=shadetree_catalog900 and shadetree_catalog900.spec(d)
 local mech=inlet and inlet.secondary=="mechanical" or not inlet and x.cfm>=750
 local t={p.rev,math.floor(p.lb*10000+.5),p.armed and (p.auto and 2 or 1) or 0,p.open and 1 or 0,p.line and p.bottle and not p.free230 and p.feedT and p.switch and 1 or 0,
 shot[p.jet],shot[p.fuel],p.retard,e.floatRPM,math.floor(rod*3.51/b.stroke),forged and 1 or 0,mass,
 mech and d.loc.quad==0 and 1 or 0}
 local extra=M.rootPacket(d)
 if extra then for i=14,25 do t[i]=extra[i] end
 elseif shadetree_turbo130 then
  local turbo=shadetree_turbo130.config(d)
  if turbo then for i=1,#turbo do t[13+i]=turbo[i] end end
 end
 return fmt("%q",table.concat(t,","))
end
function M.receive(d,msg)
 if type(msg)~="string" or #msg>150 or msg=="" then return false end
 local p=state(d)
 local v={}
 for n in msg:gmatch("%d+") do v[#v+1]=tonumber(n) end
 if (#v~=9 and #v~=16 and #v~=15) or not msg:match("^[%d,]+$") or v[1]~=p.rev or v[2]>100000 or not reasons[v[8]] then return false end
 if #v==15 and not (shadetree_turbo130 and shadetree_turbo130.receive(d,v)) then return false end
 local old=live[d]
 live[d]={psi=v[3],hp=v[4],lambda=v[5]/1000,knock=v[6]/1000,float=v[7]/1000,reason=v[8]}
 if shadetree_sound500 then
  if v[9]==1 then shadetree_sound500.play("spray",.128+.00056*v[4],.97+.001*v[4]) end
  if old and old.hp>10 and v[4]==0 then shadetree_sound500.play("exhaust",.096+.00048*old.hp,1.02) end
 elseif v[9]==1 and shadetree_systems then shadetree_systems.sound("hose",.18,1.14) end
 local worn=false
 if #v==15 then
  local t=shadetree_turbo130.reading(d)
  live[d].boost,live[d].iat,live[d].driveRPM=t.psi,t.iat,t.rpm
 end
 if #v==16 and p.roots and v[12]<=100000 then
  local now=live[d]
  now.boost=v[10]/100;now.iat=v[11]/10;now.driveRPM=v[13];now.rootsHP=v[14]/10;now.slip=v[15]/1000
  if v[12]/1000>p.roots.wear then p.roots.wear=v[12]/1000;worn=true end
  if v[16]>0 and Engine and Engine.Audio then
   local sound=({"whine","slip","snap"})[v[16]]
   if sound then
    local volume=v[16]==3 and .43 or .045+.16*clip(now.boost/11)+.04*clip(now.driveRPM/4200)
    local pitch=v[16]==3 and 1 or .52+1.18*clip(now.driveRPM/4900)
    pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_r6"..sound..".wav",{volume=volume,pitch=pitch})
   end
  end
 end
 local amount=v[2]/10000
 if p.kit and amount<p.lb then p.lb=amount;d.performance=p;return true end
 return worn
end
return M
