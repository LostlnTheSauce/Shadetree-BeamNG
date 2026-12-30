-- Induction catalog with original brands. Game-only figures. Career orders
-- create loose assemblies. Only fitting the specific unit changes induction.
-- Per-engine record
-- d.catalog900 is optional; nil means the shop 4V body and shop dual plane.
local M={}
local fmt,min,max=string.format,math.min,math.max
local function clip(x) return max(0,min(1,x)) end
local function int(n,b) return type(n)=="number" and n>0 and n<=b and n%1==0 end
-- name, brand, price, cfm, secondary, throttle bore, venturi, pump cc, note
-- Entry 1 is the supplied body; its flow follows the Speed shop body swap.
local carbs={
 {"Shop 4V body","Speed shop",0,nil,nil,1.5625,1.1875,30,"Supplied 4V. Jets and body swaps are listed with the carburetors."},
 {"Tri-County 570 vacuum","Tri-County",389,570,"vacuum",1.5625,1.125,30,"Strong signal for a stock 353 on a dual plane."},
 {"Tri-County 600 vacuum","Tri-County",419,600,"vacuum",1.5625,1.1875,30,"Street default. Secondaries open with demand."},
 {"Basin Flow 650 DP","Basin Flow",529,650,"mechanical",1.6875,1.3125,50,"Double pumper. Needs gearing to avoid a bog."},
 {"Basin Flow 750 DP","Basin Flow",579,750,"mechanical",1.6875,1.375,50,"Mid-range for a 383 on a high rise intake."},
 {"Basin Flow 850 DP","Basin Flow",649,850,"mechanical",1.6875,1.5,50,"For 400 ci and up turning past 6,000 rpm."},
 {"Basin Flow 950 HP","Basin Flow",749,950,"mechanical",1.75,1.5625,50,"Race body. Weak signal below 4,000 rpm."},
 {"Tri-County 500 vacuum","Tri-County",329,500,"vacuum",1.5,1.0625,30,"Small primaries for a mild 353. Limits airflow at high rpm."},
 {"Basin Flow 600 DP","Basin Flow",489,600,"mechanical",1.5625,1.1875,30,"Mechanical secondaries for a light, short-geared street car."},
 {"Tri-County 750 vacuum","Tri-County",539,750,"vacuum",1.6875,1.375,30,"Demand-controlled secondaries for a big street motor or a higher-revving 353."}
}
-- name, brand, price, plane, rise, air gap, runner in, runner cc, plenum cc,
-- pad height in, band low, band high, charge F vs stock, low trim, high trim, note
local intakes={
 {"Shop 4V dual plane","Speed shop",0,"dual","low",false,6.5,150,420,4.2,1200,5500,0,0,0,"Supplied 4V manifold."},
 {"Canyon Street Dual","Canyon Manifold",249,"dual","low",false,6.8,155,440,4.3,1000,5500,0,.012,-.006,"Long split runners. Idle to 5,500 rpm."},
 {"Canyon Air-Gap Dual","Canyon Manifold",339,"dual","high",true,7.4,170,480,4.9,1500,6500,-25,.004,.028,"High rise dual plane. Open floor keeps the charge cool."},
 {"Sierra Strip Single","Sierra Racing",289,"single","low",false,5.6,175,620,4.5,2500,6500,0,-.035,.04,"Open plenum. Soft below 2,500 rpm."},
 {"Sierra Air-Gap Single","Sierra Racing",389,"single","high",true,6.2,190,680,5.6,3000,7000,-20,-.055,.065,"Tall single plane. Needs rpm, gearing and hood room."},
 {"Sierra Twin 450 kit","Sierra Racing",1695,"tunnel ram","high",true,8.3,225,1300,9.6,3600,7000,-18,-.10,.092,"Matched twin 450 mechanical four-barrels. Fit the linked pair using the 4V body and shared linkage. Jet changes apply to both."}
}
-- Slot 11 is reserved for the independently delivered EFI unit. Keep the
-- original ten carb and six intake order indices stable for existing saves.
M.efi={"Redline 4150 EFI","Redline",1089,800,"electronic",1.6875,0,0,"Four injectors on a square 4V flange. Pair with the high-pressure feed, harness and wideband."}
-- Slot 7 comes with a blower kit and is never listed by itself.
M.blower186={"Blower manifold","Speed shop",245,"blower","low",false,0,0,0,4.2,1200,6500,0,0,0,"Flat studded deck for a blower case."}
local top=7
local function manifold(i) return intakes[i] or i==top and M.blower186 end
M.manifold186=manifold
local factory={"Factory iron 2V","Barstow",0,"dual","low",false,6,140,360,3.9,800,4500,15,0,0,"Cast iron 2V with a heat crossover."}
M.carbs,M.intakes=carbs,intakes
function M.new() return {owned={},carb=1,intake=1,stageCarb=1,stageIntake=1} end
function M.twin(d)
 local c=d.catalog900
 local b=d.performance and d.performance.roots
 return c and c.intake==6 and d.loc.dual==0 and not (b and b.base) or false
end
function M.model(d,k)
 local c=d.catalog900
 if not c then return end
 if k=="quad" and c.carb==11 then return "efiBody120" end
 if k=="dual" and c.intake>1 then return "inlet900"..c.intake end
 if M.twin(d) then
  if k=="quad" then return "twins900" end
  if k=="lid" or k=="base" or k=="nut" or k=="filter" then return "twins900"..k end
 elseif k=="quad" and carbs[c.carb] and carbs[c.carb][5]=="vacuum" then return "vac900" end
end
local function state(d) return d.catalog900 or M.new() end
local function type900(m) return m[4]..(m[5]=="high" and " high rise" or "")..(m[6] and " air gap" or "") end
local function one(e)
 local c=e.catalog900
 if c==nil then return true end
 if type(c)~="table" or type(c.owned)~="table" then return false end
 if c.turbo~=nil and not (shadetree_turbo130 and shadetree_turbo130.valid(c.turbo)) then return false end
 if c.street~=nil and not (shadetree_street120 and shadetree_street120.valid(c.street)) then return false end
 if c.efi~=nil and not (shadetree_efi120 and shadetree_efi120.valid(c.efi)) then return false end
 if c.owned.c11 and not c.efi then return false end
 if c.issued090~=nil then
  if type(c.issued090)~="table" then return false end
  for k,v in pairs(c.issued090) do if v~=true or not c.owned[k] then return false end end
 end
 for k,v in pairs(c.owned) do
  if v~=true or type(k)~="string" then return false end
  local kind,n=k:match("^([ci])(%d+)$")
  n=tonumber(n)
  if not kind or k~=kind..tostring(n) or n<2 or not int(n,kind=="c" and 11 or top) then return false end
 end
 for _,p in ipairs({{"carb","stageCarb","c",carbs},{"intake","stageIntake","i",intakes}}) do
  for j=1,2 do
   local n=c[p[j]]
   if not int(n,p[3]=="c" and 11 or top) or n>1 and not c.owned[p[3]..n] then return false end
  end
 end
 return true
end
-- Checks the active engine and every stored engine on the rack.
function M.valid(d)
 if type(d)~="table" or not one(d) then return false end
 if type(d.rack)=="table" then
  for _,e in pairs(d.rack) do if type(e)=="table" and not one(e) then return false end end
 end
 return true
end
-- Staging only exists on legacy workshop records without a physical bay.
function M.sync(d)
 if d.bay1000 then return false end
 local c=d.catalog900
 if type(c)~="table" or type(d.loc)~="table" then return false end
 local moved=false
 if d.loc.quad~=0 and c.carb~=11 and c.carb~=c.stageCarb then c.carb=c.stageCarb;moved=true;if d.meter900 then d.meter900.quad=nil end end
 if d.loc.dual~=0 and c.intake~=c.stageIntake then c.intake=c.stageIntake;moved=true end
 return moved
end
local function blower(d)
 local b=d.performance and d.performance.roots
 return b~=nil and b.base==true
end
-- Currently fitted carb + intake, or nil without both.
function M.spec(d)
 local A=shadetree_assembly
 local m,id=A and A.manifold(d),A and A.installed(d)
 if not m or not id then return end
 local c=state(d)
 local x={}
 if id=="quad" then
  local k=c.carb==11 and M.efi or carbs[c.carb]
  local cfm=k[4] or shadetree_performance and shadetree_performance.spec(d).cfm or 650
  x.cfm,x.secondary,x.barrels,x.carb,x.carbId=cfm,k[5] or (cfm>=750 and "mechanical" or "vacuum"),4,k[1],c.carb
  x.brand,x.bore,x.venturi,x.pump=k[2],k[6],k[7],k[8]
 else
  x.cfm,x.secondary,x.barrels,x.carb,x.carbId=id=="sport" and 500 or 350,"none",2,A.defs[id].title,0
  x.brand,x.bore,x.venturi,x.pump=id=="sport" and "Speed shop" or "Barstow",1.4375,1.0625,25
 end
 local n=m=="dual" and manifold(c.intake) or factory
 x.intake,x.intakeName,x.intakeId,x.intakeBrand=type900(n),n[1],m=="dual" and c.intake or 0,n[2]
 x.plane,x.rise,x.airgap,x.runner,x.runnerCC,x.plenum,x.height=n[4],n[5],n[6],n[7],n[8],n[9],n[10]
 x.rpmLow,x.rpmHigh,x.heat,x.lowTrim,x.highTrim=n[11],n[12],n[13],n[14],n[15]
 if shadetree_street120 then x.height=x.height+shadetree_street120.rise(d)/.0254 end
 x.blower=blower(d)
 if x.blower then x.intake,x.lowTrim,x.highTrim,x.heat="blower",0,0,0 end
 if id=="quad" and not x.blower and x.intakeId==6 then
  x.cfm,x.secondary,x.barrels,x.carb,x.brand,x.pump=900,"mechanical",8,"Twin 450s","Sierra Racing",30
 end
 x.fault=M.fault(d,x)
 return x
end
-- Fractional torque change against the shop dual plane at this rpm.
-- Mechanical secondaries open before the engine may have enough
-- airspeed to draw fuel. Vacuum-operated secondaries and EFI do not.
function M.signal(x,rpm)
 if not x or x.blower or x.secondary~="mechanical" then return 0 end
 return -.03*clip((x.cfm-500)/450)*(1-clip((rpm-1800)/2400))
end
function M.trim(x,rpm)
 if not x or x.blower then return 0 end
 local high=clip((rpm-2200)/3200)
 local t=x.lowTrim*(1-high)+x.highTrim*high
 return t+M.signal(x,rpm)
end
function M.fault(d,x)
 x=x or M.spec(d)
 if not x then return end
 if not x.blower and x.height>=5.5 and d.service and d.service.stage=="vehicle" and shadetree_performance and shadetree_performance.clearance then
  local why=shadetree_performance.clearance(d)
  if why then return why end
 end
end
local function inletEstimate(d)
 local T=shadetree_tune
 if T and T.report and T.airflow then
  local ok,p=pcall(T.report,d)
  if ok and p and p.cfm then
   if p.induction and p.induction.blower then return function() return "Blower drive sets inlet demand" end end
   return function(cfm)
    local a=T.airflow({cfm=p.cfm,capacity=cfm,quad=true},6000)
    return fmt("6,000 rpm   /   %.0f cfm demand   /   %.2f inHg drop",a.demand,a.drop)
   end
  end
 end
 local ok,s=pcall(function() return shadetree_bottom.spec(d.bottom) end)
 local ci=ok and s and s.ci or 353
 return function() return fmt("6,000 rpm   /   %.0f cfm estimated at 85%% VE",ci*6000/3456*.85) end
end
local function inch(x) return fmt("%.4f",x):gsub("0+$","") end
local function located(d,k,i)
 local c=state(d)
 local field=k=="quad" and "carb" or "intake"
 local function match(o) return o and o.key==k and ((o.info or {}).variant or 1)==i end
 if c[field]==i and d.loc[k]==0 then return "Installed" end
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,p in ipairs(order.pieces) do
   if match(p.item) then
    return (order.hold510 and "Alder pickup" or order.box and "In parcel" or "Ordered").."   /   ST-"..order.id
   end
  end
 end
 for _,o in pairs(d.bay1000.items) do
  if match(o) then return "Loose in workshop" end
  local bundle=o.bundle and o.bundle.catalog900
  if bundle and bundle[field]==i then return "On removed assembly" end
 end
 if c[field]==i then return "At parts bench" end
end
-- A physical body carries its own provenance to the next compatible engine.
-- Old saves can still have a paid non-stock item represented only by a flag.
local function token(k,i) return (k=="quad" and "c" or "i")..i end
function M.seat090(d,k,v,apply)
 if not v or (k~="quad" and k~="dual") or not v.variant or v.variant==1 then return true end
 local i=v.variant
 if not int(i,k=="quad" and 11 or top) then return false,"Check the part number" end
 local c=state(d)
 local id=token(k,i)
 if not c.owned[id] and (i==11 or v.paid090~=id) then return false,"Missing induction part record" end
 if apply then
  c.owned[id]=true
  c.issued090=c.issued090 or {}
  c.issued090[id]=true
  d.catalog900=c
 end
 return true
end
function M.rows(d)
 local c=state(d)
 local A=shadetree_assembly
 local carbOn,intakeOn=d.loc and d.loc.quad==0,d.loc and d.loc.dual==0
 local estimate=inletEstimate(d)
 local rows={}
 local function status(fit,stage,i,on,what,owned)
  if fit==i then return on and "Fitted" or "On bench "..what end
  if not d.bay1000 and stage==i then return "Staged   /   lift the "..what end
  return owned and "Shelf" or "In stock"
 end
 for i,k in ipairs(carbs) do
  local owned=i==1 or c.owned["c"..i]
  local cfm=k[4] or shadetree_performance and shadetree_performance.spec(d).cfm or 650
  local sec=k[5] or (cfm>=750 and "mechanical" or "vacuum")
  local price=not owned and k[3] or nil
  rows[#rows+1]={name=k[1],label=k[1],price=price,value=price and "$"..price or nil,mesh="quad",action=owned and "Stage" or "Buy + stage",
   spec=fmt("%d cfm   /   %s secondaries   /   %s",cfm,sec,status(c.carb,c.stageCarb,i,carbOn,"4V carb",owned)),
   tip=k[9].." Square flange 4V. Fits the 4V manifolds only.",
   lines={k[2].."   /   "..k[1],fmt("%d cfm at 1.5 in Hg   /   %s secondaries",cfm,sec),
    "Throttle bores "..inch(k[6]).." in   /   venturi "..inch(k[7]).." in",fmt("Accelerator pump %d cc",k[8]),
    estimate(cfm)}}
 end
 for i,n in ipairs(intakes) do
  local owned=i==1 or c.owned["i"..i]
  local price=not owned and n[3] or nil
  rows[#rows+1]={name=n[1],label=n[1],price=price,value=price and "$"..price or nil,mesh="dual",action=owned and "Stage" or "Buy + stage",
   spec=fmt("%s   /   %d–%d rpm   /   %s",type900(n),n[11],n[12],status(c.intake,c.stageIntake,i,intakeOn,"4V manifold",owned)),
   tip=n[16]..(n[10]>=5.5 and " Remove the hood or fit a cutout in the car." or "").." 4V square flange.",
   lines={n[2].."   /   "..n[1],"Type   "..type900(n),fmt("Runners %.1f in   /   %d cc   /   plenum %d cc",n[7],n[8],n[9]),
    fmt("Carb pad %.1f in above the rails",n[10]),fmt("Band %d–%d rpm   /   charge %+d °F",n[11],n[12],n[13])}}
 end
 if d.bay1000 then
  for j,r in ipairs(rows) do
   local k=j<=#carbs and "quad" or "dual"
   local i=j<=#carbs and j or j-#carbs
   local where=located(d,k,i)
   r.mesh=k=="dual" and i>1 and "inlet900"..i or k=="quad" and carbs[i][5]=="vacuum" and "vac900" or k
   if not where and not r.price and (i==1 or c.issued090 and c.issued090[token(k,i)]) then
    r.price=i==1 and (k=="quad" and 350 or 245) or (k=="quad" and carbs or intakes)[i][3]
    r.value="$"..r.price
   end
   r.location=where or (r.price and "In stock" or "Legacy paid stock")
   r.action=where and "Locate" or r.price and "Order" or "Send paid part"
   if where then
    -- Every body is its own part. Another one can always be ordered.
    r.price=i==1 and (k=="quad" and 350 or 245) or (k=="quad" and carbs or intakes)[i][3]
    r.value,r.action="$"..r.price,"Order"
   end
   r.spec=r.spec:gsub("   /   [^/]+$","   /   "..r.location)
  end
 end
 return rows
end
function M.buy(d,j)
 local r=M.rows(d)[j]
 if not r then return false,"Choose a part" end
 if not M.valid(d) then return false,"Check garage records" end
 local b=shadetree_business.ensure(d)
 if r.price and b.economy and b.cash<r.price then return false,"Insufficient cash" end
 local carb=j<=#carbs
 local i=carb and j or j-#carbs
 local c=state(d)
 if d.bay1000 then
  local k=carb and "quad" or "dual"
  if not (shadetree_delivery170 and shadetree_bay1000) then return false,"Open the workshop first" end
  local ok,msg=shadetree_bay1000.deliver120(d,k,r.mesh,r.name,i)
  if not ok then return false,msg end
  if i>1 then
   local id=token(k,i)
   c.owned[id]=true
   c.issued090=c.issued090 or {}
   c.issued090[id]=true
  end
  c.stageCarb,c.stageIntake=c.carb,c.intake
  d.catalog900=c
  if r.price then shadetree_business.post700(d,b,r.name,-r.price) end
  return true,msg
 end
 if carb and c.carb==11 then return false,"Pick up a separate carburetor from the shelf before changing its body" end
 if i>1 then c.owned[(carb and "c" or "i")..i]=true end
 c[carb and "stageCarb" or "stageIntake"]=i
 d.catalog900=c
 if r.price then shadetree_business.post700(d,b,r.name,-r.price) end
 M.sync(d)
 if c[carb and "carb" or "intake"]==i then return true,r.name.." on the bench "..(carb and "4V carb" or "4V manifold") end
 return true,r.name.." staged   /   lift the "..(carb and "4V carb" or "4V manifold").." to swap"
end
return M
