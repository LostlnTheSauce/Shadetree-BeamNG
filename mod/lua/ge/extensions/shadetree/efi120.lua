-- Physical Redline EFI conversion. Hardware and trims travel with each engine.
-- The throttle body is a separate loose 4V. No part changes at checkout.
local M={}
local fmt=string.format
local products={
 {"efiPump","Redline HP electric pump",209,"High-pressure pump replaces the mechanical pump and booster. Release the feed and remove both old pumps first.",{.45,-.205,-.115},{{-.043,0,.002},{.043,0,.002}}},
 {"efiFilter","Redline EFI filter",48,"Release the feed and swap the paper filter on the inner fender.",{.413,.324,.024}},
 {"efiReg","Redline return regulator",109,"Adjustable 40–75 psi base. Rail pressure rises with boost until the pump runs out of flow. Swap the carb regulator on the inner fender.",{.462,-.068,-.135},{{-.036,0,.003},{.036,0,.003}}},
 {"efiHarness","Redline engine harness",79,"Snap the grouped power and sensor plug into the side of the throttle body.",{-.111,-.075,.046}},
 {"efiO2","Redline wideband O2",95,"Fit on the left exhaust. The controller learns once the engine warms up.",{-.335,.12,-.17}},
 {"efiScreen","Redline handheld controller",139,"Dock on the rear edge of the engine bay for first setup. Removable after calibration.",{.405,-.335,-.02}},
 {"efiRacePump","Redline race EFI pump",389,"Optional high-flow replacement for the HP pump. Disconnect the fuel inlet and the line at the throttle body. Swap the two 1/2 inch bolts.",nil,nil,"efiPump"},
 {"efiRacePack","Redline 4 x 150 injector kit",499,"Includes a matched harness. Unplug the standard harness, then snap this kit into the same socket on the throttle body. Check pump pressure under boost.",nil,nil,"efiHarness"}
}
local index={}
for _,p in ipairs(products) do index[p[1]]=p end
local upgrades={efiPump="efiRacePump",efiHarness="efiRacePack"}
local function fitted(e,id)
 if not e then return end
 if e.on[id] then return id end
 local alt=upgrades[id]
 if alt and e.on[alt] then return alt end
end
local cache=setmetatable({},{__mode="k"})
local function state(d) return d.catalog900 and d.catalog900.efi end
local function new()
 return {rev=1,owned={},on={},ready=false,learn=true,timing=false,ci=353,cam=1,idle=750,pressure=60,
  fuel={.96,1,.875},spark={10,44,34},trims={0,0,0}}
end
local function bound(x,a,b) return type(x)=="number" and x>=a and x<=b end
local function integer(x,a,b) return bound(x,a,b) and x%1==0 end
local limits={ci={250,550,1},cam={1,3,1},pressure={40,75,1},idle={650,1200,25}}
local range={{.8,1.12},{.82,1.16},{.72,1.12}}
local angle={{0,24},{15,55},{15,45}}
function M.valid(e)
 if type(e)~="table" or not integer(e.rev,1,1000000000) then return false end
 for _,k in ipairs({"owned","on","fuel","spark","trims"}) do if type(e[k])~="table" then return false end end
 for _,k in ipairs({"ready","timing","learn"}) do if type(e[k])~="boolean" then return false end end
 for k,n in pairs(limits) do if not integer(e[k],n[1],n[2]) then return false end end
 for k,v in pairs(e.owned) do if not index[k] or v~=true then return false end end
 for base,alt in pairs(upgrades) do if e.on[base] and e.on[alt] then return false end end
 for k,v in pairs(e.on) do if not e.owned[k] or v~=true then return false end end
 for i=1,3 do
  if not bound(e.fuel[i],unpack(range[i])) or not integer(e.spark[i],unpack(angle[i])) or not bound(e.trims[i],-20,20) then return false end
 end
 return true
end
function M.installed(d)
 return d.catalog900 and d.catalog900.carb==11 and d.loc and d.loc.quad==0 or false
end
function M.initial(d)
 local e=state(d)
 if e and M.installed(d) and e.timing then return e.spark[1] end
end
function M.canMount(d)
 local b=d.performance and d.performance.roots
 if b and b.base then
  if b.size~=3 or not b.adapter then return false,"EFI needs the single 177 adapter. Twin 4V blowers require carbs." end
 elseif not d.loc or d.loc.dual~=0 or d.catalog900 and d.catalog900.intake==6 then
  return false,"Fit a single square-flange 4V intake or 177 adapter first"
 end
 return true
end
local replace={pump="efiPump",electricPump="efiPump",regulator="efiReg",fuelFilter="efiFilter"}
function M.replaces(d,k)
 local e=state(d)
 return fitted(e,replace[k] or k)~=nil
end
function M.feed(d)
 return M.replaces(d,"regulator") and M.replaces(d,"fuelFilter") and M.replaces(d,"pump")
end
function M.parts120(d)
 local out={}
 local e=state(d)
 for _,p in ipairs(products) do
  local id=p[1]
  local seat=p[7] or id
  out[#out+1]={id=seat,key=id,label=p[2],model=id.."120",kind="service",owned=e and e.owned[id] or false,
   installed=e and e.on[id] or false,bolts=index[seat][6],size="1/2",torque=18}
 end
 return out
end
function M.position120(S,q,part,at,hidden)
 local e=state(S.data)
 for _,p in ipairs(products) do
  local key=p[1]
  local id=p[7] or key
  local on=e and e.on[key]
  local pos=index[id][5]
  local rise=id=="efiHarness" and shadetree_street120 and shadetree_street120.rise(S.data) or 0
  local b=S.data.performance and S.data.performance.roots
  if id=="efiHarness" and b and b.size==3 then rise=.185 end
  local target=at(pos[1],pos[2],pos[3]+rise)
  if on or e and e.owned[key] and S.grip10=="unit_"..key then S.serviceTargets[id]=target end
  if on or S.objects["svc_"..key] then part(key,key.."120",on and target or hidden,q) end
 end
end
local function changed(d,e)
 e.rev=e.rev%1000000000+1
 cache[d]=nil
end
function M.fit120(d,row,on)
 local id,key=row.id,row.key or row.id
 local e=state(d)
 if not e or not e.owned[key] then return false,"Order the part first" end
 if on and fitted(e,id) or not on and not e.on[key] then return false,"Check the mount" end
 local s=d.systems or shadetree_systems.new()
 local a=d.aux or {fitted={pump=1}}
 if id=="efiPump" or id=="efiReg" or id=="efiFilter" then
  if s.links.feed then return false,"Disconnect the fuel inlet first" end
  if id=="efiPump" and not on and d.links.fuel then return false,"Disconnect the fuel line at the throttle body first" end
  if on then
   if id=="efiPump" and (s.fitted.electricPump>0 or a.fitted.pump>0) then return false,"Remove the mechanical pump and any booster first" end
   if id=="efiReg" and s.fitted.regulator>0 then return false,"Remove the carb regulator first" end
   if id=="efiFilter" and s.fitted.fuelFilter>0 then return false,"Remove the old filter first" end
  end
 elseif id=="efiHarness" and on and not M.installed(d) then return false,"Fit the EFI throttle body first"
 elseif id=="efiO2" and on and not d.top.exhaust[1] then return false,"Fit the left exhaust first" end
 local B=shadetree_parts120 and shadetree_parts120.bay186
 if B then
  local why=not on and B.block(d,id)
  if why then return false,why end
  B.fitted(d,id,on)
 end
 e.on[key]=on or nil
 changed(d,e)
 if id=="efiPump" and shadetree_accessories then shadetree_accessories.line117(d) end
 return true,row.label..(on and " fitted" or " removed")
end
local function location(d)
 if M.installed(d) then return "Installed" end
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(order.pieces) do if piece.model=="efiBody120" then return "Coming to you   /   ST-"..order.id end end
 end
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do
  if o.model=="efiBody120" then
   return o.y>6.63 and o.z>.15 and "Back shelves" or o.z<.1 and "Shop floor" or "In bay"
  end
  if o.bundle and o.bundle.catalog900 and o.bundle.catalog900.carb==11 then return "On intake" end
 end
 return d.catalog900 and d.catalog900.owned.c11 and "In bay" or "In stock"
end
function M.rows(d)
 local e=state(d) or new()
 local C=shadetree_catalog900
 local rows={}
 local function add(k,label,price,tip,paid,where)
  if where==nil then where=paid and "In bay" or "In stock" end
  local current=where=="Installed" and label or nil
  if not current then
   local seat=index[k] and (index[k][7] or k)
   local other=fitted(e,seat)
   if other then current=index[other][2]
   elseif k=="efiBody" then current=(C.spec(d) or {}).carb
   elseif seat=="efiPump" then
    local n=d.aux and d.aux.fitted.pump or 1
    current=n==1 and "Mechanical pump" or n==2 and "Street fuel pump" or nil
   elseif k=="efiReg" then
    local n=d.systems and d.systems.fitted.regulator or 1
    current=n==1 and "Factory regulator" or n==2 and "Adjustable regulator" or nil
   elseif k=="efiFilter" then
    local n=d.systems and d.systems.fitted.fuelFilter or 1
    current=n==1 and "Factory fuel filter" or n==2 and "High flow filter" or nil
   end
  end
  rows[#rows+1]={name=label,label=label,mesh=k.."120",price=not paid and price or nil,value=not paid and "$"..price or nil,mounted=current or "Empty",
   action=paid and "Owned" or "Buy",location=where,owned=paid or false,installed=where=="Installed",part120=k,
   alternative=index[k] and index[k][7],covered=upgrades[k] and e.owned[upgrades[k]] or false,
   spec=(index[k] and index[k][7] and "Race EFI" or "EFI").."   /   "..where,tip=tip,lines={label,where,tip}}
 end
 add("efiBody",C.efi[1],C.efi[3],C.efi[9].." Fits the 177 adapter. Requires all six conversion parts. Run setup on the handheld.",d.catalog900 and d.catalog900.owned.c11,location(d))
 for _,p in ipairs(products) do
  local k=p[1]
  add(k,p[2],p[3],p[4],e.owned[k],shadetree_parts120 and shadetree_parts120.location(d,k))
 end
 return rows
end
function M.buy(d,i)
 local row=M.rows(d)[i]
 if not row then return false,"Choose an EFI part" end
 if row.owned then return false,row.name.."   /   "..row.location end
 if not shadetree_parts120 or not shadetree_bay1000 or not shadetree_bay1000.deliver120 then return false,"Workshop unavailable" end
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<row.price then return false,"Insufficient cash" end
 local c=d.catalog900 or shadetree_catalog900.new()
 local e=c.efi or new()
 if i==1 then
  local ok,msg=shadetree_bay1000.deliver120(d,"quad",row.mesh,row.name,11)
  if not ok then return false,msg end
  c.owned.c11=true
 else
  local old,original=d.catalog900,c.efi
  d.catalog900,c.efi=c,e
  e.owned[row.part120]=true
  if not shadetree_parts120.reconcile(d) then
   e.owned[row.part120]=nil
   d.catalog900,c.efi=old,original
   shadetree_parts120.reconcile(d)
   return false,"Clear space on the back shelves"
  end
 end
 d.catalog900,c.efi=c,e
 shadetree_business.post700(d,b,row.name,-row.price)
 return true,row.name.."   /   "..M.rows(d)[i].location
end
local function actual(d)
 local ci=shadetree_bottom.spec(d.bottom).ci
 local cam=d.top.cam or 1
 return math.floor(ci+.5),cam<2 and 1 or cam<4 and 2 or 3
end
local function checklist(d,e)
 local sys=d.systems or shadetree_systems.new()
 local vehicle=d.service.stage=="vehicle"
 local out={}
 local function check(label,ok) out[#out+1]={label=label,ok=not not ok} end
 check("Fit the EFI body on a single 4V or 177",M.installed(d) and M.canMount(d))
 check("Install the high-pressure pump",fitted(e,"efiPump"))
 check("Install the EFI filter",e.on.efiFilter)
 check("Install the return regulator",e.on.efiReg)
 check("Plug in the EFI harness",fitted(e,"efiHarness"))
 check("Fit the wideband on the left exhaust",e.on.efiO2 and d.top.exhaust[1])
 if vehicle then
  check("Reconnect the fuel inlet",sys.links.feed)
  check("Hook up the pump and throttle body",d.links.pump and d.links.fuel)
 end
 if not e.ready then check("Dock the controller",e.on.efiScreen) end
 check("Run setup",e.ready)
 return out
end
function M.fault(d)
 local e=state(d)
 if not e then return end
 if M.installed(d) then
  for _,r in ipairs(checklist(d,e)) do if not r.ok then return r.label end end
 elseif fitted(e,"efiHarness") then return "Unplug the EFI harness"
 elseif fitted(e,"efiPump") or e.on.efiReg or e.on.efiFilter then return "Fit the EFI throttle body or revert to a carb feed" end
end
-- Race logger uses the ECU's measured rail pressure, never the target
-- setting or the carburetor's low-pressure supply.
function M.reading130(d)
 local c=cache[d]
 return c and M.installed(d) and c.live or nil
end
function M.view(d)
 local e=state(d) or new()
 local c=cache[d] or {}
 local ci,cam=actual(d)
 local check=checklist(d,e)
 local issue
 for _,r in ipairs(check) do if not r.ok then issue=r.label;break end end
 return {racePump=e.on.efiRacePump or false,racePack=e.on.efiRacePack or false,owned=d.catalog900 and d.catalog900.owned.c11 or false,installed=M.installed(d),ready=e.ready,issue=issue,
  learn=e.learn,timing=e.timing,ci=e.ready and e.ci or ci,cam=e.ready and e.cam or cam,idle=e.idle,pressure=e.pressure,
  fuel=e.fuel,spark=e.spark,trims=e.trims,live=c.live,log=c.log or {},check=check,docked=e.on.efiScreen or false}
end
function M.adjust(d,action,n)
 local e=state(d)
 if not e or not M.installed(d) then return false,"Fit the EFI throttle body first" end
 if not e.on.efiScreen then return false,"Dock the controller first" end
 if not fitted(e,"efiHarness") then return false,"Connect the engine harness first" end
 if action=="setup" then
  for _,r in ipairs(checklist(d,e)) do
   if not r.ok and r.label~="Run setup" then return false,r.label end
  end
  e.ci,e.cam=actual(d)
  e.idle=({750,850,950})[e.cam]
  e.fuel={.96,1,.875}
  e.spark={10+2*(e.cam-1),44,34}
  e.trims={0,0,0}
  e.ready,e.learn,e.timing=true,true,false
  changed(d,e)
  return true,fmt("%d ci   /   %d rpm idle   /   Warm up to learn",e.ci,e.idle)
 elseif not e.ready then return false,"Run setup first"
 elseif action=="reset" then e.trims={0,0,0}
 elseif action=="learn" or action=="timing" then e[action]=not e[action]
 else
  if type(action)~="string" or n~=1 and n~=-1 then return false,"Choose an adjustment" end
  local t,k,lim=e,action,limits[action]
  if not lim then
   local key,i=action:match("^(%a+)([123])$")
   if key~="fuel" and key~="spark" then return false,"Choose a map cell" end
   if key=="spark" and not e.timing then return false,"Enable timing control first" end
   t,k=e[key],tonumber(i)
   lim=key=="spark" and angle[k] or range[k]
  end
  local x=t[k]+n*(lim[3] or (t==e.fuel and .005 or 1))
  x=math.floor(x*1000+.5)/1000
  if not bound(x,lim[1],lim[2]) then return false,"Adjustment limit" end
  t[k]=x
 end
 changed(d,e)
 return true,"EFI settings saved"
end
-- A slider names the value it wants. Walk there with the same checked steps.
function M.set184(d,key,value)
 local e=state(d)
 if not e or type(key)~="string" or type(value)~="number" or value~=value then return false,"Choose an adjustment" end
 local k,i=key:match("^(%a+)([123]?)$")
 if not k or k=="ci" or k=="cam" or k=="trims" then return false,"Choose an adjustment" end
 i=tonumber(i)
 local step=k=="fuel" and .005 or k=="idle" and 25 or 1
 local function now() if i then return e[k] and e[k][i] end;return e[k] end
 local ok,msg=true,"EFI settings saved"
 for _=1,120 do
  local x=now()
  if type(x)~="number" then return false,"Choose an adjustment" end
  if math.abs(x-value)<step*.51 then return ok,msg end
  ok,msg=M.adjust(d,key,value>x and 1 or -1)
  if not ok then return false,msg end
 end
 return ok,msg
end
-- Estimate and vehicle receive the same targets and initial learned corrections.
function M.config(d,ve,capacity)
 local e=state(d)
 local ci,cam=actual(d)
 local t=d.tune or shadetree_tune.new()
 local timing=d.spark.timing
 local spark=e.timing and e.spark or {timing,timing+t.mechanical+t.vacuum,timing+t.mechanical}
 local a={e.rev,e.pressure,e.ci,ci,e.cam,cam,e.learn and 1 or 0,ve,1}
 for _,r in ipairs({e.fuel,spark,e.trims}) do for i=1,3 do a[#a+1]=r[i] end end
 local B=shadetree_parts120 and shadetree_parts120.bay186
 if B then
  a[2]=a[2]*B.pressure(d)
  local roots=shadetree_performance and shadetree_performance.blower186
  if roots then a[2]=a[2]*(1-roots.starve(d)) end
  local rich=B.rich(d)
  if rich<1 then for i=10,12 do a[i]=a[i]*rich end end
 end
 -- Optional pressure coefficient for the shared injector model. The
 -- blower supplies its own pressure so never derate its inlet twice.
 local b=d.performance and d.performance.roots
 local rating=capacity or shadetree_catalog900.efi[4]
 a[19]=not (b and b.base) and rating>0 and 1.5/29.92/(rating*rating) or 0
 if e.on.efiRacePump or e.on.efiRacePack then
  a[20],a[21]=e.on.efiRacePump and 1 or 0,e.on.efiRacePack and 1 or 0
 end
 return {a=a,trims={unpack(e.trims)},timing=e.timing,idle=e.idle}
end
function M.packet(d)
 if not M.installed(d) or M.fault(d) or d.service.stage~="vehicle" then return "nil" end
 local p=shadetree_tune.report(d)
 return fmt("%q",table.concat(p.efi.a,","))
end
function M.receive(d,packet)
 local e=state(d)
 if not (e and e.ready and M.installed(d)) or type(packet)~="string" then return false end
 local a={}
 for x in packet:gmatch("[^,]+") do
  local n=tonumber(x)
  if not bound(n,-1e9,1e9) then return false end
  a[#a+1]=n
 end
 if #a~=12 or a[1]~=e.rev or not integer(a[7],1,3) or not integer(a[9],0,1)
  or not bound(a[2],0,30000) or not bound(a[3],0,100) or not bound(a[4],0,100)
  or not bound(a[5],.5,2) or not bound(a[6],.7,1.2) or not bound(a[8],-10,80) then return false end
 for i=10,12 do if not bound(a[i],-20,20) then return false end end
 local c=cache[d] or {log={},ticks=0}
 cache[d]=c
 c.live={rpm=a[2],psi=a[3],duty=a[4],lambda=a[5],target=a[6],zone=a[7],advance=a[8],learning=a[9]==1,trim=a[9+a[7]]}
 if a[2]>=450 then
  if c.ticks%4==0 then
   table.insert(c.log,1,c.live)
   c.log[33]=nil
  end
  c.ticks=c.ticks+1
 end
 local dirty=false
 if e.learn and a[9]==1 then
  for i=1,3 do
   if math.abs(a[9+i]-e.trims[i])>=.01 then e.trims[i]=a[9+i];dirty=true end
  end
 end
 return dirty
end
return M
