-- Engine build records. d.history806 is not a fleet global, so each record
-- travels with its engine through the rack, swaps and vehicle snapshots.
-- capture() only reads what other modules already saved: part fit, health
-- damage (never told to the player as a failure), b.runs dyno pulls (tagged by serial), racing500 slips (always run
-- by the active engine), machine700 logs and journal charges tagged
-- "Project #serial". Nothing is estimated. Every list is bounded.
local M={}
local fmt,floor,min,max=string.format,math.floor,math.min,math.max
local LOG,DYNO,SLIPS,KEYS=16,8,10,8
local FAILS={{"Piston rings",1,8},{"Pistons",9,16},{"Bore walls",17,24},{"Rod bearings",25,32},
 {"Intake seats",33,40},{"Exhaust seats",41,48},{"Valve springs",49,56},{"Spark plugs",57,64},
 {"Lifters",65,72},{"Camshaft",73,73},{"Timing chain",74,74},{"Main bearings",75,75},
 {"Crankshaft",76,76},{"Oil pump",77,77},{"Left head gasket",78,78},{"Right head gasket",79,79}}
local PARTS={"Cam","Left head","Right head","Crank","Pistons","Rods","Induction","Bore","Blower"}
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function str(s,n) return type(s)=="string" and #s<=n end
local function stamp(d)
 if shadetree_clock600 and shadetree_clock600.label then
  local ok,s=pcall(shadetree_clock600.label,d)
  if ok and type(s)=="string" then return s end
 end
 return os.date("%b %d %H:%M")
end
local function push(t,v,n)
 table.insert(t,1,v)
 while #t>n do table.remove(t) end
end
local function note(r,d,msg) push(r.log,(stamp(d).."   /   "..msg):sub(1,120),LOG) end
local function listName(list,i) return list and list[i] and list[i][1] end

-- Part identity read from the fitted state only.
local function parts(e)
 local t,b,S,B=e.top,e.bottom,shadetree_shop,shadetree_bottom
 local fitted=0
 for _,v in ipairs(b.piston or {}) do if v then fitted=fitted+1 end end
 local function head(h) return h==0 and "None" or listName(S and S.list,h+5) or ("Type "..h) end
 local id=shadetree_assembly and shadetree_assembly.installed(e)
 local def=id and shadetree_assembly.defs[id]
 local m=type(e.machine700)=="table" and type(e.machine700.block)=="table" and e.machine700.block.over or 0
 local roots=type(e.performance)=="table" and type(e.performance.roots)=="table" and e.performance.roots
 return {
  Cam=t.cam==0 and "None" or listName(S and S.list,t.cam) or ("Cam "..t.cam),
  ["Left head"]=head(t.head[1]),["Right head"]=head(t.head[2]),
  Crank=b.crank and (listName(B and B.products,b.crankId) or "Fitted") or "Out",
  Pistons=fitted==0 and "Out" or fmt("%s x%d",listName(B and B.products,b.pistonId) or "Pistons",fitted),
  Rods=fitted==0 and "Out" or (listName(B and B.products,b.rodId) or "Fitted"),
  Induction=def and def.title or "None",
  Bore=fmt("%.3f in",(b.bore or 0)+(type(m)=="number" and m or 0)/1000),
  Blower=roots and type(roots.size)=="number" and roots.size>0 and "Roots" or "None"}
end
local function condition(e)
 if not shadetree_health or type(e.bottom)~="table" then return end
 local ok,c=pcall(shadetree_health.condition,e)
 return ok and type(c)=="number" and max(0,min(100,floor(c))) or nil
end
local function fresh(e,d)
 local r={v=1,serial=e.serial,origin=tostring(e.projectName or ""):sub(1,48),since=stamp(d),
  parts={},down={},log={},dyno={},keys={},slips={},mach=0,orders=0,buy=0,bestHP=0,bestNm=0,rpm=0}
 local miles=r.origin:match("/%s*(%d+)%s*mi$")
 if miles then r.miles=tonumber(miles) end
 -- Only a paid purchase is an investment. Sandbox engines leave buy at 0.
 if e.paid==true then
  if int(e.yardPrice,1,99999) then r.buy=e.yardPrice
  elseif shadetree_fleet then
   for _,p in ipairs(shadetree_fleet.products) do if p.name==e.projectName then r.buy=p.price end end
  end
 end
 r.cond=condition(e);r.cond0,r.low=r.cond,r.cond
 return r
end
local function fit(e,d,r,new)
 local now,changed=parts(e),{}
 for _,k in ipairs(PARTS) do
  local v=now[k]:sub(1,48)
  if not new and r.parts[k] and r.parts[k]~=v then changed[#changed+1]=k..": "..r.parts[k].." > "..v end
  r.parts[k]=v
 end
 if new then note(r,d,"Record opened   /   "..(r.origin~="" and r.origin or "Unnamed")) end
 for _,c in ipairs(changed) do note(r,d,c) end
end
local function health(e,d,r)
 local a=type(e.health)=="table" and type(e.health.damage)=="table" and e.health.damage
 for i,g in ipairs(FAILS) do
  local worst=0
  for j=g[2],g[3] do worst=max(worst,a and tonumber(a[j]) or 0) end
  local key="f"..i
  if worst>=100 and not r.down[key] then r.down[key]=true
  elseif worst<100 and r.down[key] then r.down[key]=nil;note(r,d,"Renewed   /   "..g[1]) end
 end
 local seized=(tonumber(e.bottom.wear) or 0)>=100
 if seized and not r.down.seized then r.down.seized=true;note(r,d,"Engine locked up")
 elseif not seized and r.down.seized then r.down.seized=nil;note(r,d,"Engine turns freely again") end
 local c=condition(e)
 if c then r.cond=c;r.cond0=r.cond0 or c;r.low=min(r.low or c,c) end
end
local function dyno(e,r,b)
 local runs=b and type(b.runs)=="table" and b.runs or {}
 for i=#runs,1,-1 do
  local v=runs[i]
  local p=type(v)=="table" and v.serial==e.serial and type(v.plot)=="table" and v.plot
  if p and type(p.peakHP)=="number" and type(p.peakNm)=="number" then
   local k=(tostring(v.name).."|"..tostring(v.spec)):sub(1,120)
   local seen=false
   for _,x in ipairs(r.keys) do if x==k then seen=true end end
   if not seen then
    push(r.keys,k,KEYS)
    local rpm=0
    for _,pt in ipairs(type(p.points)=="table" and p.points or {}) do if type(pt)=="table" and pt.hp==p.peakHP then rpm=floor(tonumber(pt.rpm) or 0) end end
    local hp,nm=floor(p.peakHP+.5),floor(p.peakNm+.5)
    push(r.dyno,fmt("%d hp @ %d   /   %d lb-ft   /   %s",hp,rpm,floor(nm/1.35581795+.5),tostring(v.spec):match("(%d+:%d+)%s*$") or "pull"),DYNO)
    if hp>r.bestHP then r.bestHP,r.rpm=hp,rpm end
    r.bestNm=max(r.bestNm,nm)
   end
  end
 end
end
local function jkey(v) return type(v)=="table" and (tostring(v.name).."|"..tostring(v.spec).."|"..tostring(v.tip)):sub(1,200) or "" end
local function skey(v) return type(v)=="table" and (tostring(v.date).."|"..tostring(v.course).."|"..tostring(v.elapsed).."|"..tostring(v.kind)):sub(1,120) or "" end
-- Machine shop and parcel charges are booked against the engine on the stand.
-- Yard and crate purchases are booked against the stand too, so they are
-- taken from the engine itself in fresh() instead.
local function journal(e,r,b)
 local list=b and type(b.journal)=="table" and b.journal or {}
 for i=1,#list do
  local v=list[i]
  if jkey(v)==r.j then break end
  if type(v)=="table" and type(v.tip)=="string" and type(v.name)=="string" and type(v.spec)=="string"
    and tonumber(v.tip:match("^Project #(%d+)%s"))==e.serial then
   local amount=tonumber(v.spec:match("([%+%-]%d+) USD"))
   if amount then
    if v.name:find("^Machine shop") then r.mach=max(0,r.mach-amount)
    elseif v.name:find("part order$") then r.orders=max(0,r.orders-amount) end
   end
  end
 end
end
local function slips(e,d,r,b)
 local s=b and type(b.racing500)=="table" and type(b.racing500.runs)=="table" and b.racing500.runs or {}
 local new={}
 for i=1,#s do
  if skey(s[i])==r.s then break end
  new[#new+1]=s[i]
 end
 for i=#new,1,-1 do
  local v=new[i]
  if type(v)=="table" and type(v.elapsed)=="number" then
   local et=v.kind=="drag" and type(v.quarter)=="number" and v.quarter or v.elapsed
   push(r.slips,fmt("%s %.3f s%s   /   %s   /   %s",v.kind=="drag" and "Drag" or "Lap",et,
    type(v.mph)=="number" and v.mph>0 and fmt(" @ %.1f mph",v.mph) or "",tostring(v.result or ""):sub(1,32),
    tostring(v.date or v.course or ""):sub(1,16)):sub(1,120),SLIPS)
  end
 end
end
local function record(r)
 if r==nil then return true end
 if type(r)~="table" or r.v~=1 or not int(r.serial,1,2147483647) or not str(r.origin,48) or not str(r.since,40) then return false end
 for _,k in ipairs({"mach","orders","buy","bestHP","bestNm","rpm"}) do if not int(r[k],0,2147483647) then return false end end
 for _,k in ipairs({"cond","cond0","low","miles"}) do if r[k]~=nil and not int(r[k],0,9999999) then return false end end
 if (r.j~=nil and not str(r.j,200)) or (r.s~=nil and not str(r.s,120)) then return false end
 if type(r.parts)~="table" or type(r.down)~="table" then return false end
 for k,v in pairs(r.parts) do if type(k)~="string" or not str(v,48) then return false end end
 for k,v in pairs(r.down) do if type(k)~="string" or v~=true then return false end end
 for k,n in pairs({log=LOG,dyno=DYNO,keys=KEYS,slips=SLIPS}) do
  local t=r[k]
  if type(t)~="table" or #t>n then return false end
  for i,v in pairs(t) do if not int(i,1,#t) or not str(v,200) then return false end end
 end
 return true
end
function M.valid(d)
 if type(d)~="table" or not record(d.history806) then return false end
 if type(d.rack)=="table" then
  for _,e in pairs(d.rack) do if type(e)=="table" and not record(e.history806) then return false end end
 end
 return true
end
local function engine(e) return type(e)=="table" and int(e.serial,1,2147483647) and type(e.top)=="table" and type(e.bottom)=="table" and type(e.top.head)=="table" end
function M.capture(d)
 if not engine(d) then return end
 local b=type(d.business)=="table" and d.business or nil
 local jtop=b and type(b.journal)=="table" and b.journal[1] and jkey(b.journal[1]) or nil
 local runs=b and type(b.racing500)=="table" and type(b.racing500.runs)=="table" and b.racing500.runs
 local stop=runs and runs[1] and skey(runs[1]) or nil
 local function one(e,active)
  if not engine(e) then return end
  local r=e.history806
  local new=r==nil or not record(r) or r.serial~=e.serial
  if new then r=fresh(e,d) end
  local ok=pcall(function()
   fit(e,d,r,new)
   health(e,d,r)
   dyno(e,r,b)
   journal(e,r,b)
   -- Slips before this record existed belong to an unknown engine.
   if active and not new then slips(e,d,r,b) end
  end)
  if not ok then return end
  r.j,r.s=jtop,stop
  e.history806=r
 end
 one(d,true)
 if type(d.rack)=="table" then for _,e in ipairs(d.rack) do one(e,false) end end
end
local function label(e) return fmt("#%04d  %s",e.serial,tostring(e.projectName or "")) end
local function size(e)
 if not e.bottom.crank then return fmt("%.3f in bore   /   crank out",e.bottom.bore or 0) end
 if e.top.head[1]==0 or e.top.head[2]==0 or not shadetree_dyno then return "Heads incomplete" end
 local ok,s=pcall(shadetree_dyno.spec,e)
 return ok and type(s)=="table" and fmt("%.1f ci   /   %.2f:1",s.ci,s.cr) or "Spec unavailable"
end
local function row(e,active)
 local r=record(e.history806) and e.history806 or nil
 local now=parts(e)
 local spent=r and r.buy+r.mach+r.orders or 0
 local lines={
  r and fmt("First logged   /   %s as %s",r.since,r.origin~="" and r.origin or "unnamed") or "Not logged yet   /   saves start the record",
  fmt("Top   /   %s cam   /   heads %s + %s   /   %s",now.Cam,now["Left head"],now["Right head"],now.Induction),
  fmt("Bottom   /   crank %s   /   pistons %s   /   rods %s   /   bore %s",now.Crank,now.Pistons,now.Rods,now.Bore)}
 local function add(s) if #lines<52 then lines[#lines+1]=s:sub(1,160) end end
 if now.Blower~="None" then add("Induction   /   "..now.Blower.." blower fitted") end
 if shadetree_distance806 then add(fmt("Driven since logging   /   %.2f mi",shadetree_distance806.meters(e)/1609.344)) end
 if r and r.miles then add(fmt("Seller listed %d mi at purchase",r.miles)) end
 if r then
  if r.down.seized then add("Locked up   /   the crank will not turn") end
  add(r.bestHP>0 and fmt("Dyno best   /   %d hp @ %d rpm   /   %d lb-ft",r.bestHP,r.rpm,floor(r.bestNm/1.35581795+.5)) or "Dyno   /   no recorded pulls")
  for _,s in ipairs(r.dyno) do add("Pull   /   "..s) end
  for _,s in ipairs(r.slips) do add("Slip   /   "..s) end
  if spent>0 then add(fmt("Invested   /   $%d   /   purchase $%d   /   machine $%d   /   parts $%d",spent,r.buy,r.mach,r.orders))
  else add("Invested   /   none recorded (sandbox or before logging)") end
 end
 local m=type(e.machine700)=="table" and type(e.machine700.log)=="table" and e.machine700.log or {}
 for i=1,min(6,#m) do if type(m[i])=="string" then add("Machine   /   "..m[i]) end end
 if r then for _,s in ipairs(r.log) do add(s) end end
 local tip=r and fmt("%s   /   Slips %d   /   Changes %d",r.bestHP>0 and r.bestHP.." hp best" or "No dyno pull",#r.slips,#r.log)
  or "Saved builds start their record on the next save"
 return {name=label(e),spec=(active and (e.service and e.service.stage=="vehicle" and "In car" or "Selected") or "Rack").."   /   "..size(e),tip=tip,lines=lines}
end
function M.rows(d)
 local rows={}
 if not engine(d) then return rows end
 rows[1]=row(d,true)
 if type(d.rack)=="table" then for _,e in ipairs(d.rack) do if engine(e) then rows[#rows+1]=row(e,false) end end end
 return rows
end
return M
