-- Project-specific supporting equipment. The stock package costs nothing to
-- re-stage. Purchases never install a part or change a running calibration.
local M={}
local freight090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local C=extensions and require("stgCool550") or dofile("mod/lua/common/stgCool550.lua")
M.cool550=C
local cable120=extensions and require("stgCable120") or dofile("mod/lua/common/stgCable120.lua")
M.cable120=cable120
local own186
local function bay()
 own186=shadetree_parts120 and shadetree_parts120.bay186 or own186 or (extensions and require("stgBay186") or dofile("mod/lua/common/stgBay186.lua"))
 return own186
end
local names={radiator="Radiator",thermostat="Thermostat",electricFan="Auxiliary fan",battery="Battery",fuelFilter="Fuel filter",regulator="Fuel regulator",electricPump="Electric booster",
 upperHose="Upper radiator hose",lowerHose="Lower radiator hose",positive="Positive cable",ground="Ground strap",starterCable="Starter cable",chargeCable="Alternator lead",feed="Fuel inlet"}
local list={
 {"radiator",2,"Aluminum radiator",275,"Twin row","Increases heat rejection during repeated pulls."},
 {"thermostat",2,"Street thermostat",29,"180 F","Opens earlier. Does not fix inadequate airflow."},
 {"electricFan",2,"Electric pusher fan",138,"Thermal switch","Assists the mechanical fan in slow traffic. Adds electrical load."},
 {"battery",2,"High reserve battery",155,"80 Ah","More reserve for repeated starts and auxiliary loads."},
 {"fuelFilter",2,"High flow filter",34,"Large element","Reduces pressure drop at full throttle. Supplied clean."},
 {"regulator",2,"Adjustable regulator",74,"3 to 9 psi","Scroll at the regulator in half psi steps. Too much pressure can flood the carb."},
 {"electricPump",2,"Electric booster",169,"Low pressure","Assists the mechanical pump on long pulls. Requires battery power."},
 {"radiator",1,"Factory radiator",0,"Copper / brass","Disconnect both hoses and take out both bolts before removal."},
 {"thermostat",1,"Factory thermostat",0,"195 F","Disconnect the upper hose for access."},
 {"battery",1,"Factory battery",0,"55 Ah","Stock top-post battery with 1/2 in terminal clamps."},
 {"fuelFilter",1,"Factory fuel filter",0,"Paper element","Disconnect the fuel inlet, then unscrew the filter by hand."},
 {"regulator",1,"Factory regulator",0,"Fixed 5.5 psi","Disconnect fuel inlet before removal."},
 {"fuelFilter",3,"Replacement element",12,"One use","Disconnect the brass inlet. Unscrew the filter and set it down. Press E at the empty cup, then screw the filter back on and refit the line."},
 {"radiator",4,"Competition radiator",545,"High-density core","For sustained boost or spray. Release both hoses and both bolts, then lift out the old radiator. Bolt the new one in, reconnect both hoses and refill coolant."}
}
local factory={radiator=1,thermostat=1,electricFan=0,battery=1,fuelFilter=1,regulator=1,electricPump=0}
local cables={"upperHose","lowerHose","positive","ground","starterCable","chargeCable","feed"}
function M.new()
 local s={charge=100,pressure=5.5,clog=0,revision=1,fitted={},staged={},links={},paid={},element=false}
 for k,n in pairs(factory) do s.fitted[k]=n;s.staged[k]=n end
 for _,k in ipairs(cables) do s.links[k]=true end
 return s
end
-- Slot 3 is the legacy replacement filter element. Keep its save IDs.
local function paidKey(k,n) return k=="radiator" and n==4 and "raceRadiator" or k end
local function bound(n,lo,hi) return type(n)=="number" and n>=lo and n<=hi end
function M.valid(d)
 if not C.valid(d) then return false end
 local s=d.systems
 if s==nil then return true end
 if type(s)~="table" or not bound(s.charge,0,100) or not bound(s.clog,0,100) or not bound(s.pressure,3,9)
  or not bound(s.revision,1,1000000000) or s.revision%1~=0 or type(s.element)~="boolean" then return false end
 if s.values120~=nil then
  if type(s.values120)~="table" or s.last120~=nil and type(s.last120)~="table" then return false end
  for k,n in pairs(s.values120) do if type(k)~="string" or not bound(n,0,100) or not (k:match("^m4battery[12]$") or k:match("^m4fuelFilter[12]$")) then return false end end
  for k,v in pairs(s.last120 or {}) do if (k~="battery" and k~="fuelFilter") or type(v)~="string" or not v:match("^m4"..k.."[12]$") then return false end end
 end
 for _,k in ipairs({"paid","fitted","staged","links"}) do if type(s[k])~="table" then return false end end
 for k in pairs(factory) do
  for _,a in ipairs({s.staged,s.fitted}) do
   if a[k]~=0 and a[k]~=1 and ((a[k]~=2 and not (k=="radiator" and a[k]==4)) or s.paid[paidKey(k,a[k])]~=true) then return false end
  end
 end
 for _,k in ipairs(cables) do if type(s.links[k])~="boolean" then return false end end
 if s.terminal142~=nil then
  if type(s.terminal142)~="table" or s.fitted.battery==0 then return false end
  for k,n in pairs(s.terminal142) do
   if (k~="ground" and k~="positive") or (n~=1 and n~=2) or s.links[k] then return false end
  end
 end
 if s.unplugged186~=nil and (s.unplugged186~=true or (s.fitted.electricFan or 0)==0) then return false end
 if s.twist183~=nil and s.twist183~=0 and s.twist183~=1 and s.twist183~=2 then return false end
 return cable120.valid(s)
end
local function state(d) return d.systems or M.new() end
-- Hand turns on the fuel filter, 0 to 3. Three is snug, and what older saves have.
function M.twist183(d)
 local s=state(d)
 return (s.fitted.fuelFilter or 0)>0 and (s.twist183 or 3) or 0
end
local meter=setmetatable({},{__mode="k"})
local function change(d,s)
 meter[d]=nil
 d.systems=s;s.revision=s.revision%1000000000+1
end
-- The intake deck is 108 mm below the engine origin. Its water outlet
-- rises 51 mm from that deck. Both water necks use the same fasteners.
M.neck142={id="thermostat",bolts={{-.033,0,.011},{.033,0,.011}}}
-- 1.8.3: the housing stays on an intake that is lifted off. The loose intake
-- carries this record until it goes back on or the housing is unbolted from it.
function M.takeNeck184(d)
 local s=state(d)
 local n=s.fitted.thermostat
 if not d.bay1000 or (n or 0)==0 then return end
 local stops=d.bay1000.stops120
 local rec={n=n,stops={}}
 for i=1,2 do
  local id="fixthermostat"..i
  rec.stops[id]=stops and stops[id] or 3
  if stops then stops[id]=nil end
 end
 if stops and not next(stops) then d.bay1000.stops120=nil end
 s.fitted.thermostat,s.links.upperHose=0,false
 if s.clamp550 then s.clamp550.upperHose=nil end
 change(d,s)
 return rec
end
function M.seatNeck184(d,rec)
 local s=state(d)
 if not M.validNeck184(rec) or s.fitted.thermostat>0 then return end
 s.fitted.thermostat=rec.n
 if rec.n>1 then s.paid[paidKey("thermostat",rec.n)]=true end
 for id,n in pairs(rec.stops) do
  if n<3 then d.bay1000.stops120=d.bay1000.stops120 or {};d.bay1000.stops120[id]=n end
 end
 change(d,s)
end
function M.validNeck184(rec)
 if type(rec)~="table" or rec.n~=1 and rec.n~=2 or type(rec.stops)~="table" then return false end
 for i=1,2 do
  local n=rec.stops["fixthermostat"..i]
  if n~=0 and n~=1 and n~=2 and n~=3 then return false end
 end
 return true
end
-- 1.8.3: two 1/2 in bolts hold the radiator stays to the support, at the
-- same spots as on a customer car. A save without a record has them tight.
M.tank183={id="radiator",bolts={{-.332,-.052,.326},{.332,-.052,.326}}}
function M.parts120(d)
 local s=state(d)
 local parts={}
 for _,r in ipairs(list) do
  local k,n=r[1],r[2]
  if n~=3 then
   local key="m4"..k..n
   parts[#parts+1]={kind="maintenance",id=k,model=key,key=key,label=r[3],title=names[k],
     owned=r[4]==0 or s.paid[paidKey(k,n)]==true,variant=n,installed=s.fitted[k]==n,
     bolts=k=="thermostat" and M.neck142.bolts or k=="radiator" and M.tank183.bolts or nil}
  end
 end
 return parts
end
function M.rows(d)
 local rows={}
 local s=state(d)
 local mounted,nextPart={},{}
 for _,r in ipairs(list) do
  local k,n=r[1],r[2]
  if s.fitted[k]==n then mounted[k]=r[3] end
  if s.staged[k]==n then nextPart[k]=r[3] end
 end
 for i,r in ipairs(list) do
  local k,n=r[1],r[2]
  local owned=r[4]==0 or (n==3 and s.element) or ((n==2 or n==4) and s.paid[paidKey(k,n)])
  local status=n==3 and s.element and "Ready" or s.fitted[k]==n and "Fitted" or s.staged[k]==n and "Staged" or owned and "On shelf" or "In stock"
  local spec=r[5].."  /  "..status
  local tip=r[6].."  E at "..names[k]:lower().." in the bay."
  local action=owned and (n==3 and "Ready" or "Stage") or "Buy + stage"
  local price=not owned and r[4] or nil
  rows[i]={family=k,mounted=n~=3 and (mounted[k] or "Empty") or nil,nextPart=n~=3 and nextPart[k] or nil,mesh="m4"..k..(n==3 and 2 or n),name=r[3],spec=spec,tip=tip,action=action,price=price,label=r[3],value=price and "$"..price or spec,detail=tip}
  if shadetree_parts120 then
   local item=rows[i]
   if n~=3 then
    local where=shadetree_parts120.location(d,item.mesh)
    item.part120=item.mesh;item.location=where;item.nextPart=nil
    item.spec=r[5].."   /   "..where
    item.tip=r[6].." Carry the part to its mount."
    item.action=not owned and "Buy" or where=="Installed" and "Fitted" or "Locate"
   else
    item.tip="Remove the fuel filter. Carry the new element to the empty cup, then refit the filter."
    item.action=owned and "Ready" or "Deliver"
    if not owned and d.bay1000 and shadetree_delivery170 then
     item.element090=true
     item.alder510=getCurrentLevelIdentifier and getCurrentLevelIdentifier()=="west_coast_usa" or nil
    end
   end
   item.detail=item.tip;item.value=price and "$"..price or item.spec
  end
 end
 return rows
end
function M.buy(d,i)
 local r=list[i]
 if not r or not M.valid(d) then return false,"Unknown equipment" end
 local s,b=state(d),d.business
 local k,n=r[1],r[2]
 local item=M.rows(d)[i]
 local price=item.price
 if item.element090 then return freight090.orderUnit(d,"fuelElement") end
 if shadetree_parts120 and n~=3 then
  if not price then return true,r[3].."   /   "..item.location end
  if b and b.economy and b.cash<price then return false,"Insufficient cash" end
  local old=d.systems
  s.paid[paidKey(k,n)]=true;d.systems=s
  if not shadetree_parts120.reconcile(d) then
   s.paid[paidKey(k,n)]=nil;d.systems=old;shadetree_parts120.reconcile(d)
   return false,"Clear space on the back shelves"
  end
 end
 if price and b and b.economy then
  if b.cash<price then return false,"Insufficient cash" end
  b.cash=b.cash-price
  table.insert(b.journal,1,{name=r[3],spec="Equipment   /   -$"..price,tip="Balance   $"..b.cash})
  if #b.journal>40 then table.remove(b.journal) end
 end
 if n==3 then s.element=true else
  if n==2 or n==4 then s.paid[paidKey(k,n)]=true end
  s.staged[k]=n
 end
 d.systems=s
 if shadetree_parts120 then return true,r[3].."   /   "..(n==3 and "Ready" or shadetree_parts120.location(d,item.mesh)) end
 return true,r[3].." staged   /   E at "..names[k]:lower()
end
local sounds={impact=true,metal=true,pour=true,paint=true,socket=true,switch=true,lift=true,hose=true,charge=true,relay=true,spit=true,starve=true,blower=true,induction=true,squeal=true,beltSlip091=true,burble=true}
function M.sound(k,volume,pitch)
 if k=="socket" and shadetree_audio700 then return shadetree_audio700.play("ratchet",volume,pitch) end
 if sounds[k] and Engine and Engine.Audio then
  return pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..k..".wav",{volume=volume or .34,pitch=pitch or 1})
 end
end
function M.label(d,k)
 if C.rubber(k) then
  local h=C.rubber(k)
  return C.bare(d,k) and "Fit "..names[h]:lower() or names[h]..((state(d).links[h] and "   /   Release radiator clamp first") or "   /   E   Lift off")
 end
 if k=="upperHose" or k=="lowerHose" then
  if C.bare(d,k) then return "Fit "..names[k]:lower() end
  local n=C.clamp(state(d),k)
  if n==0 then return names[k].."   /   E here to connect or on bend to remove" end
  return names[k].."   /   Clamp "..n.."/3   /   Scroll or E "..(n==3 and "release" or "tighten")
 end
 if shadetree_battery130 then
  local hint=shadetree_battery130.hint(d,k)
  if hint then return hint end
 end
 local s=state(d)
 if k=="charger" then return string.format("Charger   %.0f%%   E charge",s.charge) end
 local key=shadetree_parts120 and "E" or "K"
 if k=="fanPlug186" then return bay().plugLabel(d) end
 if s.links[k]~=nil then
  local why=s.links[k] and bay().block(d,k)
  return names[k].."   "..(why and "/   "..why or key..(s.links[k] and " disconnect" or " connect"))
 end
 local n=s.fitted[k]
 if not n then return "" end
 if k=="fuelFilter" and n==0 and s.element then return key.." fit new element" end
 if shadetree_parts120 and n==0 then return shadetree_parts120.label(d,"maintenance",k) end
 if k=="fuelFilter" then
  local turns=M.twist183(d)
  if s.links.feed and turns==3 then return names[k].."   /   Release fuel inlet first" end
  return turns==0 and "E   Lift fuel filter   /   Scroll up to tighten" or "Scroll   "..names[k].."   /   "..turns.."/3 by hand"
 end
 local why=n>0 and bay().block(d,k)
 if why then return names[k].."   /   "..(k=="regulator" and n==2 and string.format("Scroll   %.1f psi   /   ",s.pressure) or "")..why end
 if n==0 then return names[k]..(s.staged[k]==0 and "   Order at laptop" or "   E fit") end
 local info=k=="regulator" and n==2 and string.format("   Scroll   %.1f psi",s.pressure) or ""
 return (k=="radiator" and n==4 and "Competition radiator" or names[k])..info.."   "..key.." remove"
end
function M.turnTerminal142(d,k,delta)
 local B=shadetree_battery130
 local s=state(d)
 if s.fitted.battery==0 then return false,"Fit a battery first" end
 local why=B.check(d,k,delta)
 if why then return false,why end
 if not delta or delta==0 then return false,B.hint(d,k) end
 local n=B.level142(s,k)+(delta>0 and 1 or -1)
 if n<0 or n>3 then return false,B.hint(d,k) end
 -- The clamp stays on the post while loose. Only the seated stop conducts.
 local was=B.level142(s,k)
 s.links[k]=n==3
 local turns=s.terminal142 or {}
 turns[k]=(n==1 or n==2) and n or nil
 s.terminal142=next(turns) and turns or nil
 change(d,s)
 if bay().spark(d,k,was,n) then return true,"The wrench touched the body   /   "..B.hint(d,k) end
 return true,B.hint(d,k)
end
function M.act(d,k,delta,variant)
 if shadetree_battery130 and (delta or 0)==0 and (k=="battery" or k=="positive" or k=="ground" or k=="charger") then
  local why=shadetree_battery130.check(d,k)
  if why then return false,why end
 end
 local s=state(d)
 local f,l=s.fitted,s.links
 delta=delta or 0
 local sound="metal"
 local hose=k=="upperHose" or k=="lowerHose"
 if shadetree_battery130 and (k=="ground" or k=="positive") and (delta==0 or shadetree_battery130.level142(s,k)>0) then
  return false,shadetree_battery130.hint(d,k)
 end
 if delta~=0 and (k=="ground" or k=="positive") then
  local ok,msg=cable120.scrub(s,k)
  if ok then change(d,s);M.sound("metal",.1,1.7) end
  return ok,msg
 end
 if k=="fanPlug186" then
  if delta~=0 then return false,M.label(d,k) end
  local ok,msg=bay().plug(d)
  if ok then change(d,s);M.sound("switch") end
  return ok,msg
 end
 if (l[k]==true or (f[k] or 0)>0) and delta==0 then
  local why=bay().block(d,k)
  if why then return false,why end
 end
 if C.rubber(k) then return C.change(d,k) end
 if hose then
  if C.bare(d,k) then return false,"Fit "..names[k]:lower().." first" end
  if k=="lowerHose" and not l[k] and d.top and not d.top.pump then return false,"Fit the water pump first" end
  local n=C.clamp(s,k)
  if delta~=0 then
   local target=n+(delta>0 and 1 or -1)
   if target>3 or target<0 then return false,M.label(d,k) end
   if target>0 and (f.radiator==0 or k=="upperHose" and f.thermostat==0) then return false,"Fit the radiator and thermostat" end
   s.clamp550=s.clamp550 or {}
   s.clamp550[k]=target>0 and target<3 and target or nil
   l[k]=target>0
   change(d,s);M.sound("hose")
   return true,M.label(d,k)
  end
  if s.clamp550 then s.clamp550[k]=nil end
  if n>0 and n<3 then change(d,s);M.sound("hose");return true,M.label(d,k) end
 end
 if k=="charger" then
  if f.battery==0 then return false,"Fit the battery" end
  if s.charge>=100 then return false,"Battery full" end
  s.charge=math.min(100,s.charge+10);sound="charge"
 elseif k=="regulator" and delta~=0 and f.regulator==2 then
  s.pressure=math.max(3,math.min(9,s.pressure+(delta>0 and .5 or -.5)));sound="socket"
 elseif k=="fuelFilter" and delta~=0 and f.fuelFilter>0 then
  local n=M.twist183(d)
  if delta<0 and l.feed then return false,"Release fuel inlet" end
  local to=n+(delta>0 and 1 or -1)
  if to<0 or to>3 then return false,M.label(d,k) end
  s.twist183=to<3 and to or nil
  change(d,s);M.sound("metal",.12,1.5)
  return true,M.label(d,k)
 elseif delta~=0 then return false,"E at the part"
 elseif l[k]~=nil then
  if not l[k] then
   if (k=="positive" or k=="ground") and f.battery==0 then return false,"Fit the battery first" end
   if (k=="upperHose" or k=="lowerHose") and f.radiator==0 then return false,"Fit a radiator first" end
   if k=="upperHose" and f.thermostat==0 then return false,"Fit the thermostat at the engine outlet first" end
   local fitted=d.aux and d.aux.fitted
   if fitted and k=="chargeCable" and fitted.alt==0 then return false,"Fit the alternator first" end
   if fitted and k=="starterCable" and fitted.starter==0 then return false,"Fit the starter motor first" end
   if k=="feed" and (f.fuelFilter==0 or f.regulator==0) and not (shadetree_efi120 and shadetree_efi120.feed(d)) then return false,"Fit filter and regulator first" end
  end
  l[k]=not l[k];bay().fitted(d,k,l[k]);sound=(k=="feed" or k:find("Hose")) and "hose" or "switch"
 elseif f[k]~=nil then
  if k=="battery" and f.battery>0 and (l.positive or l.ground) then return false,"Disconnect both battery terminals" end
  if k=="radiator" and (l.upperHose or l.lowerHose) then return false,"Release both hoses" end
  if k=="thermostat" then
   if f[k]==0 and not shadetree_assembly.manifold(d) then return false,"Fit the intake manifold first" end
   if l.upperHose and d.service.stage=="vehicle" then return false,"Release upper hose" end
  end
  if (k=="fuelFilter" or k=="regulator" or k=="electricPump") and l.feed then return false,"Release fuel inlet" end
  if k=="fuelFilter" and f[k]>0 and M.twist183(d)>0 then return false,"Unscrew the fuel filter first" end
  if shadetree_parts120 and d.bay1000 and not variant and not (k=="fuelFilter" and f[k]==0 and s.element) then return false,"Pick up a matching part first" end
  if f[k]==0 then
   if shadetree_efi120 and shadetree_efi120.replaces(d,k) then return false,"Remove EFI equipment first" end
   if not variant and s.staged[k]==0 then return false,"Order at laptop first" end
   if k=="fuelFilter" and s.element and not variant then
    if s.last120 and s.last120.fuelFilter and s.values120 then s.values120[s.last120.fuelFilter]=0 end
    s.element=false;s.clog=0;change(d,s);M.sound("socket");return true,shadetree_parts120 and "Element replaced   /   Fit the filter" or "Element replaced   E fit filter"
   end
   if shadetree_battery130 and k=="battery" then l.positive=false;l.ground=false end
   f[k]=variant or s.staged[k]
   d.systems=s;bay().fitted(d,k,true)
   if k=="fuelFilter" then s.twist183=0 end
   if k=="fuelFilter" and f[k]==2 and not s.cleanUsed then s.clog=0;s.cleanUsed=true end
   if k=="battery" and f[k]==2 and not s.reserveUsed then s.charge=100;s.reserveUsed=true end
  else
   -- The dent or split stays with the radiator, only the car's own bent
   -- beams are forgotten.
   if k=="radiator" and shadetree_crash410 then shadetree_crash410.done(d,"cooling") end
   if k=="thermostat" then
    -- A stand has no radiator. A takeoff must not reconnect to a
    -- remembered radiator hose when the engine returns to the vehicle.
    l.upperHose=false
    if s.clamp550 then s.clamp550.upperHose=nil end
   end
   f[k]=0;bay().fitted(d,k,false)
   if k=="fuelFilter" then s.twist183=nil end
  end
 else return false,"Unknown equipment" end
 change(d,s)
 if not (shadetree_foley805 and shadetree_foley805.join220(nil,"maintenance",k)) then M.sound(sound) end
 return true,M.label(d,k)
end
-- Rust and grit reach the paper with the fuel that passes through it. A tank
-- run near empty stirs up what has settled. Returns changed, crossed a step.
function M.age096(d,rpm,throttle,dt)
 local s=d.systems
 if not s or (s.fitted.fuelFilter or 0)==0 or s.clog>=95 or shadetree_efi120 and shadetree_efi120.installed and shadetree_efi120.installed(d) then return false end
 local tank=d.business and d.business.fuel210
 local dirt=(tank and tank.liters<7.6 and 4 or 1)*(s.fitted.fuelFilter==2 and .6 or 1)
 local flow=math.max(0,math.min(1,rpm/5600))*(.15+.85*math.max(0,math.min(1,throttle or 0)))
 local was=s.clog
 s.clog=math.min(95,was+dt*dirt*(.0012+.02*flow))
 return true,math.floor(was/4)~=math.floor(s.clog/4) or was<=85 and s.clog>85
end
-- Charge and filter restriction stay with each variant through swaps.
function M.fit120(d,row,on)
 local k=row.id
 local s=state(d)
 local field=k=="battery" and "charge" or k=="fuelFilter" and "clog"
 local previous=field and s[field]
 local ok,msg=M.act(d,k,0,row.variant)
 if not ok then return false,msg end
 s=d.systems
 if field then
  s.values120=s.values120 or {}
  if on then s[field]=s.values120[row.key] or (field=="charge" and 100 or 0)
  else s.values120[row.key]=previous;s.last120=s.last120 or {};s.last120[k]=row.key end
 end
 if not on and k=="radiator" then d.bottom.coolant=0 end
 return true,msg
end
-- A new cable from hand goes on in place of the one hanging loose.
function M.renew120(d,k,wear)
 local s=state(d)
 if s.fitted.battery==0 or s.links[k] or s.terminal142 and s.terminal142[k] then return end
 local eaten=s.eaten120 and s.eaten120[k]
 local old=cable120.renew(s,k,wear)
 change(d,s);M.sound("metal")
 return eaten and math.max(72,old) or old
end
function M.fault(d)
 local s=state(d);local l,f=s.links,s.fitted
 if f.battery==0 or not l.positive or not l.ground then return "No battery power" end
 if not l.starterCable then return "Starter cable disconnected" end
 if not l.feed or (f.regulator==0 or f.fuelFilter==0 or M.twist183(d)<3 or s.clog>85) and not (shadetree_efi120 and shadetree_efi120.feed(d)) then return "No fuel pressure" end
end
-- Only send configuration and charge revisions across the GE / vehicle boundary.
local drive091=extensions and require("stgDrives091") or dofile("mod/lua/common/stgDrives091.lua")
function M.packet(d)
 if not d.service or d.service.stage~="vehicle" then return "nil" end
 local s=state(d);local l,f=s.links,s.fitted
 local a=d.aux and d.aux.fitted or {pump=1,fan=1,alt=1,left=1,right=1,pulley=1}
 local top=d.top or {}
 -- Keep starter continuity separate from battery voltage at the posts.
 local starter=l.starterCable and a.starter~=0 and (not d.service.links or d.service.links.harness~=false)
 local fuel=not d.links or d.links.fuel~=false
 local p={s.revision,math.floor(s.charge*100+.5),f.battery>0 and l.ground and l.positive and f.battery or 0,
  l.chargeCable and a.alt>0 and a.pulley~=0 and (not d.aux or d.aux.belt230~=false) and top.belt and 1 or 0,l.upperHose and l.lowerHose and f.radiator or 0,f.thermostat,
  f.electricFan,a.fan,a.pulley,(l.feed and M.twist183(d)==3 and f.regulator>0) and a.pump or 0,
  f.electricPump,f.fuelFilter,s.clog>85 and math.ceil(s.clog) or math.floor(s.clog),f.regulator==2 and s.pressure or 5.5,d.loc and d.loc.quad==0 and 1 or 0,
  d.bottom and d.bottom.stroke or 3.51,math.max(a.left,a.right),top.pump and top.belt and 1 or 0,
  d.spark and d.spark.timing or 10,fuel and 1 or 0,starter and cable120.quality(s) or 0}
 -- A shifted tray interrupts the starter's high current path. Low-draw
 -- accessories and open-circuit voltage remain available for diagnosis.
 if C.cond180.broken(d,"battery") then p[21]=0 end
 if C.cond180.broken(d,"alt") then p[4]=0 end
 if C.cond180.broken(d,"fan") then p[8]=0 end
 C.packet(d,s,p)
 bay().packet(d,p)
 local blower=shadetree_performance and shadetree_performance.blower186
 if blower then
  p[14]=p[14]*(1-blower.starve(d))
  if blower.spill(d) then p[20]=0 end
 end
 local outer,inner=drive091.project(d)
 if outer>=60 or inner>=60 then
  p[22],p[23],p[24]=p[22] or 0,p[23] or 0,p[24] or 0
  p[25],p[26]=outer,inner
 end
 return string.format("%q",table.concat(p,","))
end
function M.readings(d)
 local s=state(d);local v=meter[d]
 if shadetree_battery130 and (s.fitted.battery==0 or not s.links.positive or not s.links.ground) then
  return s.fitted.battery==0 and 0 or s.charge,0,v and v.psi or 0
 end
 return s.charge,v and v.volts or (s.fitted.battery>0 and s.charge>0 and 11.6+s.charge*.011 or 0),v and v.psi or 0
end
-- Open circuit at B+ reads the generator's own terminal potential.
-- Keep the two-probe and single-point meters on the same vehicle sample.
function M.generator091(d,rpm)
 if C.cond180.broken(d,"alt") then return 0 end
 local a=d.aux and d.aux.fitted
 local p=a and a.pulley or 1
 if not (d.top and d.top.belt) or p==0 or a and (d.aux.belt230==false or a.alt==0) then return 0 end
 local minRPM=p==2 and 825 or 575
 if (rpm or 0)<=minRPM then return 0 end
 local v=meter[d]
 if v and v.generator~=nil and v.rev==state(d).revision then return v.generator end
 local o,i=drive091.project(d)
 local speed=drive091.ratios(o,i,rpm,0,0)
 return rpm*speed>minRPM and 14.2 or 0
end
local cues={"relay","starve","blower","induction","beltSlip091","spit","burble"}
function M.receive(d,msg,id,rpm)
 if type(msg)~="string" or msg=="" then return false end
 local generator
 if msg:sub(-2)==",0" or msg:sub(-2)==",1" then
  local six,bit=msg:match("^(%d+,%d+,%d+,%d+,%d+,%d+),([01])$")
  if six then msg=six;generator=bit=="1" and 14.2 or 0 end
 end
 local rev,charge,v,p,cue,pitch=msg:match("^(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
 local s=state(d)
 if tonumber(rev)~=s.revision or tonumber(charge)>10000 then return false end
 meter[d]={volts=tonumber(v)/100,psi=tonumber(p)/100,generator=generator,rev=s.revision}
 local name=cues[tonumber(cue)]
 if name=="starve" and shadetree_start155 and shadetree_start155.hear099 then shadetree_start155.hear099(d,"flat") end
 if name=="beltSlip091" and id and shadetree_audio700 and shadetree_audio700.belt then
  shadetree_audio700.belt(id,rpm,.68)
  shadetree_audio700.belt(id,rpm,0)
 elseif name then M.sound(name,.23,tonumber(pitch)/100) end
 if s.charge~=tonumber(charge)/100 then s.charge=tonumber(charge)/100;d.systems=s;return true end
 return false
end
return M

