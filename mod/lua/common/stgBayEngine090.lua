-- Customer accessory service. Part records live in exactly one location.
-- A job describes symptoms and payment. Access follows the joints on the car.
local E={}
local F=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local fast,parts,names={},{},{}
local function bolt(k,name,size,nm,owner)
 names[k]=name
 fast[k]={label=name,size=size,torque=nm,owner=owner}
end
local function part(k,name,kind,id,i)
 parts[k]={kind=kind,id=id,i=i};names[k]=name
end
bolt("bayMinus","Negative clamp","1/2",14,"battery")
bolt("bayEarth","Ground lug at block","1/2",14,"bayGround")
bolt("bayPlus","Positive clamp","1/2",14,"battery")
bolt("bayAlt","Alternator pivot","1/2",30)
bolt("bayAltLock","Adjusting bolt","1/2",30)
for i=1,4 do bolt("bayFan"..i,"Fan hub bolt "..i,"7/16",14,"pumpFan") end
bolt("bayHose","Upper hose clamp","flat",3,"radiator")
bolt("bayLower","Lower hose clamp","flat",3,"radiator")
bolt("bayDrain","Radiator drain","3/8",6,"radiator")
bolt("bayRadL","Left radiator bolt","1/2",14,"radiator")
bolt("bayRadR","Right radiator bolt","1/2",14,"radiator")
bolt("bayFill","Radiator cap","hand",1,"radiator")
bolt("bayCleanerNut","Air cleaner wing nut","hand",5,"bayCleaner")
bolt("bayUnion","Fuel line fitting","5/8",20,"carb")
for i=1,4 do bolt("bayCarbNut"..i,"Carb nut "..i,"1/2",14,"carb") end
part("battery","Battery","battery","battery")
part("bayGround","Ground strap","ground","ground")
part("belt","Alternator V-belt","belt","belt")
part("pumpBelt","Water pump V-belt","pumpBelt","pumpBelt")
part("pumpFan","Mechanical fan","pumpFan","pumpBelt")
part("radiator","Radiator","radiator","radiator")
part("bayCleaner","Air cleaner","cleaner","carb")
part("carb","Carburetor","carb","carb")
for i=1,8 do
 local k="bayPlug"..i
 part(k,"Spark plug "..i,"plug","plugs",i)
 bolt(k,names[k],"5/8 spark",20,k)
 names["bayBoot"..i]="Plug boot "..i
end
function E.spec(k) return fast[k] end
function E.handles(k) return names[k]~=nil end
function E.label(k) return names[k] end
local function rebuild() return shadetree_metering900 and shadetree_metering900.rebuild065 end
local function empty()
 return {off={},turns={},installed={},replaced={},coolant=100}
end
local function loose(e,k) return e.turns[k]==0 end
local function ready(e,k) return not e.turns[k] or e.turns[k]==3 end
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local function worn(v)
 local p=v.part090
 return F.wear(v)>=70 or p and cond180.dent(p.hurt180)==4 or (p and p.charge~=nil and p.charge<25) or false
end
local function plug(k) return k:match("^bayPlug([1-8])$") end
local function boot(k) return k:match("^bayBoot([1-8])$") end
local function state(j,id,faulty)
 return faulty(id) and not (j.state[id] and j.state[id].step==3)
end
local function badPlug(j,e,i,faulty)
 local k="bayPlug"..i
 if e.installed[k] then return worn(e.installed[k]) end
 return i==1+(j.n*5+3)%8 and state(j,"plugs",faulty)
end
local D=extensions and require("stgDrives091") or dofile("mod/lua/common/stgDrives091.lua")
local function circuitOpen(e)
 return e.off.battery or e.off.bayGround or loose(e,"bayMinus") or loose(e,"bayPlus") or loose(e,"bayEarth")
end
function E.drive(j,rpm,load,t)
 local e=j.engine090 or empty()
 local w=e.worn090 or {}
 local wear=e.driveWear091 or {}
 local outer=e.off.belt and 100 or wear.belt or (w.belt and 91 or 0)
 local a,p,s=D.ratios(D.outer(outer,e.turns.bayAlt,e.turns.bayAltLock),
  e.off.pumpBelt and 100 or wear.pumpBelt or (w.pumpBelt and 92 or 0),rpm,load or 0,t or 0)
 if e.off.belt then a=0 end
 if e.off.pumpBelt then p=0 end
 local open=circuitOpen(e)
 local volts=e.off.battery and 0 or w.battery and 11.8 or 12.65
 local loss=w.bayGround or not ready(e,"bayMinus") or not ready(e,"bayEarth")
 if not open and rpm*a>575 then volts=loss and 13.1 or 14.2 end
 if rpm==0 then a,p=0,0 end
 return {volts=volts,alt=a,pump=p,fan=e.off.pumpFan and 0 or p,squeal=s}
end
function E.proof091(j,rpm)
 for t=0,2 do
  local v=E.drive(j,rpm,.85,t)
  if j.verifyPump and v.fan<.96 then return false,"Fan speed falls away at idle" end
  if j.verifyBelt and (v.volts<13 or v.alt<.96) then return false,"Charge drops with the lights on" end
 end
 return true
end
function E.view(j,faulty)
 local e=j.engine090 or empty()
 local r={turns=e.turns,off=e.off,replaced=e.replaced,coolant=e.coolant,worn090={},driveWear091={},cond180={}}
 r.cleaner142=e.installed.bayCleaner and e.installed.bayCleaner.model
 for _,k in ipairs({"battery","bayGround","radiator","belt","pumpBelt"}) do
  local v=e.installed[k]
  if v and (k=="belt" or k=="pumpBelt") then r.driveWear091[k]=F.wear(v) end
  if not e.off[k] and (v and worn(v) or not v and state(j,parts[k].id,faulty)) then r.worn090[k]=true end
 end
 for k in pairs(parts) do
  local v=e.installed[k]
  local n=v and cond180.item(nil,v) or r.worn090[k] and 3 or 1
  if not e.off[k] and n>1 then r.cond180[k]=n end
 end
 for i=1,8 do if not e.off["bayPlug"..i] and badPlug(j,e,i,faulty) then r.fouled=i;break end end
 return r
end
function E.fixed(j,id,faulty)
 local e=j.engine090
 if not e then return end
 if id=="plugs" then
  local changed=false
  for i=1,8 do
   local k="bayPlug"..i
   if e.off[k] or badPlug(j,e,i,faulty) then return false end
   changed=changed or e.installed[k]~=nil
  end
  if changed then return true end
  return
 end
 if id=="carb" then
  if e.off.carb then return false end
  if j.carb080 then return rebuild() and rebuild().checkCustomer(j.carb080)==true or false end
  if e.body then return rebuild() and rebuild().checkCustomer({carb=e.body})==true or false end
  if e.installed.carb then return not worn(e.installed.carb) end
  return
 end
 local k=id=="ground" and "bayGround" or id
 if e.off[k] then return false end
 if e.installed[k] then return not worn(e.installed[k]) end
end
function E.allowance(j,id,bookPrice)
 local e=j.engine090
 if not e then return 1 end
 local function value(k)
  local v=e.installed[k]
  local receipt=v and v.part090.invoice090
  if not receipt or v.part090.owner or worn(v) then return 0 end
  return receipt
 end
 local total=0
 if id=="plugs" then
  for i=1,8 do total=total+value("bayPlug"..i) end
 else
  local k=id=="ground" and "bayGround" or id
  total=value(k)
 end
 local carb=rebuild()
 if id=="carb" and carb and carb.receipts093 and e.body then total=total+carb.receipts093(e.body) end
 return math.min(1,total/math.max(1,bookPrice or 1))
end
-- What the car's own key does with the parts as they are right now.
-- dead: no power. click: power, but not enough to crank. crank: turns over
-- without firing. run: starts, with a share of cylinders missing.
function E.key119(j,faulty)
 local e=j.engine090 or empty()
 if circuitOpen(e) then return "dead",0,0 end
 local weak=false
 for _,k in ipairs({"battery","bayGround"}) do
  local v=e.installed[k]
  if v and worn(v) or not v and state(j,parts[k].id,faulty) then weak=true end
 end
 if weak then return "click",0,0 end
 if e.off.carb or j.carb080 or loose(e,"bayUnion") then return "crank",0,0 end
 local out=0
 for i=1,8 do
  local k="bayPlug"..i
  if e.off[k] or e.off["bayBoot"..i] or not ready(e,k) or badPlug(j,e,i,faulty) then out=out+1 end
 end
 -- Match the project engine's four-cylinder no-fire threshold. Count
 -- each cylinder once even if both its boot and its plug are off.
 if out>=4 then return "crank",0,0 end
 local carb=E.fixed(j,"carb",faulty)
 local lean=carb==false or carb==nil and state(j,"carb",faulty) or not ready(e,"bayUnion")
 for i=1,4 do if not ready(e,"bayCarbNut"..i) then lean=true end end
 return "run",out/8,lean and 1 or 0
end
-- 2: nothing is moving coolant. 1: it copes on the road and boils in traffic.
function E.heat120(j,faulty)
 local e=j.engine090 or empty()
 -- A belt with no grip leaves the fan and pump stopped, even at speed.
 if e.off.pumpBelt or e.off.radiator or (e.coolant or 100)<30 or F.wear(e.installed.pumpBelt)>=100 then return 2 end
 if e.off.pumpFan or (e.coolant or 100)<75 or not ready(e,"bayFill") or not ready(e,"bayDrain")
  or not ready(e,"bayHose") or not ready(e,"bayLower") then return 1 end
 for _,k in ipairs({"radiator","pumpBelt"}) do
  local v=e.installed[k]
  if v and worn(v) or not v and state(j,parts[k].id,faulty) then return 1 end
 end
 return 0
end
function E.closed(j)
 local e=j.engine090
 if not e then return true end
 if j.carb080 then return false,"Check the open carburetor and refit the fuel connection" end
 for k in pairs(e.off) do return false,names[k].." off" end
 for k in pairs(e.turns) do if not ready(e,k) then return false,names[k].." still loose" end end
 if e.coolant<95 then return false,"Check the coolant level at the radiator" end
 return true
end
function E.valid(j,seen)
 local e=j.engine090
 if not e then return e==nil end
 if type(e)~="table" or type(e.off)~="table" or type(e.turns)~="table" or type(e.installed)~="table"
    or type(e.replaced)~="table" or type(e.coolant)~="number" or not (e.coolant>=0 and e.coolant<=100) then return false end
 for k,n in pairs(e.turns) do
  if not fast[k] or type(n)~="number" or n%1~=0 or n<0 or n>3 then return false end
 end
 for k,v in pairs(e.off) do
  if v~=true or type(k)~="string" or not (parts[k] or boot(k)) or e.installed[k] or plug(k) and not loose(e,k) then return false end
 end
 for k,v in pairs(e.replaced) do if v~=true or not e.installed[k] then return false end end
 for k,v in pairs(e.installed) do
  if not parts[k] or not F.validPart(v,seen) or not v.part090 or v.part090.kind~=parts[k].kind or
    v.part090.owner and v.part090.owner~=j.n then return false end
 end
 if e.body and (j.carb080 or e.off.carb or not rebuild() or not rebuild().valid({carb065={carb=e.body}})) then return false end
 return not j.carb080 or loose(e,"bayUnion") and e.off.bayCleaner and not e.off.carb
end
local function clear(e,keys)
 for _,k in ipairs(keys) do if not loose(e,k) then return names[k].." still attached" end end
end
local function access(e,k)
 if k=="bayGround" then return clear(e,{"bayMinus","bayEarth"}) end
 if k=="battery" then return clear(e,{"bayMinus","bayPlus"}) end
 if k=="belt" then
  if e.off.belt and e.off.pumpBelt then return "Fit the inner belt first" end
  return clear(e,{"bayAltLock","bayAlt"})
 end
 if k=="pumpFan" then
  if e.off.pumpFan and e.off.pumpBelt then return "Fit the inner belt before the fan" end
  return clear(e,{"bayFan1","bayFan2","bayFan3","bayFan4"})
 end
 if k=="pumpBelt" then
  if not e.off.belt then return "Outer belt crosses the crank pulley" end
  if not e.off.pumpFan then return "Fan still on the hub" end
 end
 if k=="radiator" then
  if e.coolant>0 then return "Drain the radiator first" end
  if not ready(e,"bayDrain") or not ready(e,"bayFill") then return "Close the drain and cap before moving the radiator" end
  return clear(e,{"bayHose","bayLower","bayRadL","bayRadR"})
 end
 if k=="carb" then
  if not e.off.bayCleaner then return "Air cleaner still in place" end
  return clear(e,{"bayUnion","bayCarbNut1","bayCarbNut2","bayCarbNut3","bayCarbNut4"})
 end
 if k=="bayCleaner" then
  if e.off.carb then return "Carburetor missing" end
  if e.off[k] then
   if not ready(e,"bayUnion") then return "Reconnect the fuel line under the cleaner" end
   for i=1,4 do if not ready(e,"bayCarbNut"..i) then return "Secure the carburetor first" end end
  end
  return clear(e,{"bayCleanerNut"})
 end
 if plug(k) then
  if not e.off["bayBoot"..plug(k)] then return "Lift the plug boot" end
  return clear(e,{k})
 end
end
-- Visual inspections and closed-system readings have different prerequisites.
function E.canTest(j,id)
 local e=j.engine090 or empty()
 if id=="radiator" and (e.off.radiator or e.coolant<95 or not ready(e,"bayDrain") or not ready(e,"bayLower") or not ready(e,"bayHose")) then
  return false,"Pressure test needs a full radiator with both hoses clamped and drain closed"
 end
 if id=="battery" or id=="ground" then
  if e.off.battery or e.off.bayGround or not ready(e,"bayMinus") or not ready(e,"bayPlus") or not ready(e,"bayEarth") then
   return false,"Open circuit   /   No cranking load"
  end
 end
 if id=="carb" and (e.off.carb or not ready(e,"bayUnion")) then return false,"No fuel connection for a running check" end
 if id=="belt" or id=="pumpBelt" then
  if e.off[id] then return false,"Check the loose belt in hand" end
 end
 return true
end
local function test(k)
 return ({bayMinus="ground",bayEarth="ground",bayGround="ground",bayPlus="battery",bayCleaner="carb",bayCleanerNut="carb",
  bayUnion="carb",bayAlt="belt",bayAltLock="belt"})[k] or (plug(k) or boot(k)) and "plugs" or
   (k:match("^bayFan") or k=="pumpFan") and "pumpBelt" or (k:match("^bayCarbNut") and "carb") or (fast[k] and "radiator") or k
end
E.test=test
local function turnBlock(e,k,dir)
 local f=fast[k]
 if f.owner and e.off[f.owner] then return names[f.owner].." off" end
 if plug(k) and not e.off["bayBoot"..plug(k)] then return "Lift the boot to reach this plug" end
 if k=="bayMinus" and e.off.bayGround then return "Ground strap off" end
 if k=="bayPlus" and not loose(e,"bayMinus") then return "Disconnect the negative cable first" end
 if k:match("^bayCarbNut") and not e.off.bayCleaner then return "Air cleaner covers the carb studs" end
 if (k=="bayHose" or k=="bayLower") and dir<0 and e.coolant>0 then return "Coolant in the radiator. Open the drain." end
end
local function showSpecs(S)
 return S and (S.inspect105 or shadetree_learning210 and shadetree_learning210.level(S.data)==1)
end
-- Fastener under the aim, for the panel every other bolt uses.
function E.bolt119(job,k)
 local e=job.engine090 or empty()
 local f=fast[k]
 if not f or e.off[k] or f.owner and e.off[f.owner] then return end
 local n=e.turns[k] or 3
 local more
 if plug(k) and n==0 then more="K   Take plug   /   Scroll up to seat"
 elseif k=="bayFill" and n==0 then more=E.prompt(job,k)
 elseif k=="bayDrain" then more=n==0 and "Drain open   /   Scroll up to close" or "Scroll down to drain"
 elseif k=="bayMinus" then more=(n==0 and "Scroll up" or n==3 and "Scroll down" or "Scroll to turn").."   /   K   Test drop" end
 return "bay090",k,n,job.ticket and job.ticket.."/"..k or k,more
end
function E.prompt(job,k,S)
 local e=job.engine090 or empty()
 local f=fast[k]
 local i=boot(k)
 if i then return "K   "..(e.off[k] and "Connect boot" or "Lift boot") end
 if e.off[k] then
  local a=parts[k]
  if a and S and S.grip10 then
   local ok,msg=F.match(S,a.kind,a.i)
   if not ok then return msg end
  end
  return "K   Fit "..names[k]
 end
 if k=="bayFill" and loose(e,k) then
  return "K   Pour coolant   /   "..math.floor(e.coolant).."%   /   Scroll up to close"
 end
 if f then
  local n=e.turns[k] or 3
  if plug(k) and n==0 then return "K   Take plug   /   Scroll up to seat" end
  local spec=showSpecs(S) and ("   /   "..f.size) or ""
  if k=="bayDrain" then
   if n==0 then return "Drain open   /   Scroll up to close"..spec end
   return "Scroll down to drain   /   "..n.."/3"..spec
  end
  return "Scroll   "..n.."/3"..spec..(k=="bayMinus" and "   /   K   Test drop" or "")
 end
 if k=="carb" and job.carb080 then
  return not access(e,k) and "K   Lift carburetor" or "K   Check flow   /   Scroll up at fuel union to reconnect"
 end
 if not access(e,k) then return "K   Take "..names[k] end
 if k=="pumpFan" then return "Scroll at the four fan hub bolts" end
 if k=="bayCleaner" then return "K   Check vacuum   /   Scroll at the wing nut" end
 return "K   Test   /   "..access(e,k)
end
local function bodyState(j,e,faulty)
 if e.body then return {carb=e.body} end
 local c=rebuild().customer(j.n)
 local unit=e.installed.carb
 if (unit and not worn(unit)) or (not unit and not state(j,"carb",faulty)) then
  c.carb.bowl1,c.carb.jets1,c.carb.mate1=0,0,0
 end
 return c
end
local function checkOpen(j)
 if not j.carb080 then return end
 if not rebuild() then return "Fuel check unavailable" end
 return rebuild().fault({loc={carb=0},carb065=j.carb080})
end
local function opening(S,j,e,k,delta,tool,faulty)
 local f=fast[k]
 local why=turnBlock(e,k,delta)
 if why then return false,why end
 if f.size~="hand" and not tool then return false,"Tab   /   Select a tool" end
 if S.grip10 then return false,"Set down the part before turning hardware" end
 local n=e.turns[k] or 3
 if k=="bayUnion" and delta>0 and n==0 then
  local problem=checkOpen(j)
  if problem then return false,problem end
 end
 local tools=shadetree_tools1000
 if not tools then return false,"Check tools" end
 local ok,msg,step=tools.check(S.data,"bay090",k,delta,n,showSpecs(S),j.n.."/"..k)
 if not ok or step==0 then return ok,msg end
 n=n+step
 e.turns[k]=n
 if k=="bayDrain" and n==0 and e.coolant>0 then
  local visual=shadetree_coach600 and shadetree_coach600.engine090
  local missed=visual and visual.drain and visual.drain(S,e.coolant)
  e.coolant=0
  return true,missed and "Coolant on the floor   /   Use an absorbent pad" or "Radiator drained"
 end
 if k=="bayUnion" and n>0 and j.carb080 then
  e.body,j.carb080=j.carb080.carb,nil
 end
 if e.off.bayCleaner and loose(e,"bayUnion") and not e.off.carb and not j.carb080 and rebuild() then
  j.carb080=bodyState(j,e,faulty);e.body=nil
 end
 return true,msg
end
local function swap(S,j,e,k,faulty)
 local r=parts[k]
 if k=="carb" and not rebuild() then return false,"Fuel check unavailable" end
 if e.off[k] then
  local why=access(e,k)
  if why then return false,why end
  local ok,v=F.install(S,r.kind,r.i)
  if not ok then return false,v end
  e.installed[k],e.off[k],e.replaced[k]=v,nil,not v.part090.owner or nil
  if k=="carb" then
   e.body=v.info and v.info.cb065
   if v.info then v.info.cb065=nil end
   j.carb080=bodyState(j,e,faulty);e.body=nil
  end
  if k=="radiator" then e.coolant=0 end
  return true,names[k].." seated"
 end
 local why=access(e,k)
 if why then
  if k=="carb" and j.carb080 then
   local ok,msg=rebuild().checkCustomer(j.carb080)
   return true,ok and "Flow steady on both sides" or msg
  end
  if S.grip10 or plug(k) then return false,why end
  return nil
 end
 local old=e.installed[k]
 local bad=state(j,r.id,faulty)
 if k=="bayCleaner" or k=="pumpFan" then bad=false end
 if r.kind=="plug" then bad=badPlug(j,e,r.i,faulty) end
 local ok,v=F.take(S,r.kind,r.i,bad and 90 or (12+j.n%19),old)
 if not ok then return false,v end
 if k=="carb" then
  v.info=v.info or {}
  v.info.cb065=(j.carb080 or bodyState(j,e,faulty)).carb
  e.body,j.carb080=nil,nil
 end
 e.installed[k],e.off[k],e.replaced[k]=nil,true,nil
 if k=="bayCleaner" and loose(e,"bayUnion") and not e.off.carb and not j.carb080 and rebuild() then
  j.carb080=bodyState(j,e,faulty);e.body=nil
 end
 return true,names[k].." in hand"
end
function E.action(d,S,j,k,delta,tool,faulty)
 if not names[k] then return end
 if not S or S.data~=d or not d.bay1000 then return false,"Work at the customer car" end
 local e=j.engine090 or empty()
 local ok,msg
 local i=boot(k)
 if delta~=0 then
  if not fast[k] then return false,access(e,k) or "E   Handle the part" end
  ok,msg=opening(S,j,e,k,delta,tool,faulty)
 elseif i then
  if S.grip10 then return false,"Set down the part first" end
  if e.off[k] and (e.off["bayPlug"..i] or not ready(e,"bayPlug"..i)) then return false,"Plug missing or loose" end
  e.off[k]=not e.off[k] or nil
  ok,msg=true,e.off[k] and "Boot clear" or "Boot seated"
 elseif k=="bayFill" then
  local m=type(S.maintenance)=="table" and S.maintenance or S.fluids1000
  if m and m.held=="coolant" then
   if m.pouring and m.bayPour090 then m.pouring,m.bayPour090=nil,nil;return true,"Pour stopped" end
   if e.off.radiator or not loose(e,k) then return false,"Open the radiator cap" end
   if not ready(e,"bayDrain") or not ready(e,"bayHose") or not ready(e,"bayLower") then return false,"Check drain and hose clamps" end
   if e.coolant>=100 then return false,"Radiator full" end
   m.pouring,m.bayPour090=0,j.n
   ok,msg=true,"Pouring   /   E stop"
  else return false,math.floor(e.coolant).."%   /   Bring coolant" end
 elseif parts[k] then
  ok,msg=swap(S,j,e,k,faulty)
 end
 if ok then j.engine090=e;S.visualChange=true end
 return ok,msg
end
return E

