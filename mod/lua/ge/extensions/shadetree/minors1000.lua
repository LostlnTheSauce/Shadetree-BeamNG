-- Loose minor parts for bay1000. Pure lookups: M.part reads the live engine
-- record, so calling it just before and just after an act shows the change.
-- Cam, crank, heads, pistons, wires, fasteners and adjustments live elsewhere.
--   item.minor={kind="service"|"surgery"|"shortblock"|"spark",id="rocker3"}
-- hide lists scene keys whose tray or organizer copy is dropped while carried.
local M={}
-- Loose versions keep the visible captive hardware. Keep the saved model
-- and placement footprint stable when loading a previous garage.
local shelf={rocker="rockerLoose1100",mainCap="mainCapLoose1100",
 rodCap="rodCapLoose1100",sump="sumpLoose1100"}
function M.loose(model) return shelf[model] or model end
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
-- "rocker3" -> "rocker",3. Leading zeros are rejected so ids stay unique.
local function split(id)
 local k,n=id:match("^(%a+)([1-9]%d?)$")
 return k,tonumber(n)
end
local function row(model,label,on,hide)
 return {model=model,label=label,on=on==true,hide=hide}
end

local SERVICE={cover={"cover","Valve cover",2,"covers"},rocker={"rocker","Rocker",16,"rockers"},
 rod={"rod","Pushrod",16,"rods"},lifter={"lifter","Lifter",16,"lifters"}}
local function service(d,id)
 local v=d.service
 local k,i=split(id)
 local p=k and SERVICE[k]
 if type(v)~="table" or not p or not int(i,1,p[3]) or type(v[p[4]])~="table" then return nil end
 local hide={"svc_"..id}
 -- Cover bolts sit in their seats on the shell; pivot nuts travel with the arm.
 if k=="cover" then hide[#hide+1]="svc_tin080"..i;for j=(i-1)*4+1,i*4 do hide[#hide+1]="svc_bolt"..j end end
 if k=="rocker" then hide[2]="svc_pivot"..i end
 return row(p[1],p[2].." "..i,v[p[4]][i],hide)
end

local DRIVE={belt={"belt","Water pump V-belt"},pump={"waterPump","Water pump"},balancer={"balancer","Balancer"},
 cover={"timingCover","Timing cover"},seal={"timingSeal","Cover gasket"},chain={"chain","Chain"},
 camgear={"camgear","Cam gear"},crankgear={"crankgear","Crank gear"}}
local HEADERS={"auxIron","auxShort","auxLong"}
local function surgery(d,id)
 local t=d.top
 if type(t)~="table" then return nil end
 local p=DRIVE[id]
 if p then return row(p[1],p[2],t[id],{"top_"..id}) end
 local k,i=split(id)
 if k=="gasket" and int(i,1,2) and type(t.gasket)=="table" then
  return row("headSeal","Head gasket bank "..i,t.gasket[i],{"top_gasket"..i})
 end
 if k=="exhaust" and int(i,1,2) and type(t.exhaust)=="table" then
  local hide={"top_exhaust"..i}
  for _,m in ipairs(HEADERS) do hide[#hide+1]="top_"..m..i end
  local model,label="header","Header"
  local A=shadetree_accessories
  if A and A.header then
   local ok,mesh,name=pcall(A.header,d,i)
   if ok and type(mesh)=="string" then model=i==1 and mesh.."Left" or mesh;label=name or label end
  end
  return row(model,label.." bank "..i,t.exhaust[i],hide)
 end
 if k=="valve" and int(i,1,16) and type(t.valve)=="table" then
  return row("valve","Valve "..i,t.valve[i],{"top_valve"..i})
 end
 if k=="spring" and int(i,1,16) and type(t.spring)=="table" then
  return row("spring","Spring "..i,t.spring[i],{"svc_spring"..i})
 end
end

local BOTTOM={pan={"sump","Oil pan"},panSeal={"sumpSeal","Oil pan gasket"},filter={"oilFilter","Oil filter"},
 pump={"oilPump","Oil pump"},pickup={"pickup","Oil pickup"},flywheel={"flywheel","Flywheel"},
 frontSeal={"crankSeal","Front crank seal"},rearSeal={"crankSeal","Rear crank seal"}}
local function shortblock(d,id)
 local b=d.bottom
 if type(b)~="table" then return nil end
 local p=BOTTOM[id]
 if p then return row(p[1],p[2],b[id],{"bt_"..id}) end
 local k,i=split(id)
 -- Caps carry their bearing shells.
 if k=="main" and int(i,1,5) and type(b.main)=="table" then
  return row("mainCap","Main cap "..i.." and bearing",b.main[i],{"bt_main"..i})
 end
 if k=="rodCap" and int(i,1,8) and type(b.rodCap)=="table" then
  return row("rodCap","Rod cap "..i.." and bearing",b.rodCap[i],{"bt_rodCap"..i})
 end
end

local SPARK={dist="Distributor",cap="Cap",rotor="Rotor",coil="Coil"}
local function spark(d,id)
 local s=d.spark
 if type(s)~="table" then return nil end
 if SPARK[id] then return row(id,SPARK[id],s[id],{id}) end
 local k,i=split(id)
 if k=="plug" and int(i,1,8) and type(s.plugs)=="table" then
  return row("plug","Plug "..i,s.plugs[i],{id})
 end
end

local function maintenance(d,id)
 local cool=shadetree_systems and shadetree_systems.cool550
 local hose=cool and cool.rubber(id)
 if not hose then return end
 local label=hose=="upperHose" and "Upper radiator hose" or "Lower radiator hose"
 return row("m4"..hose.."Free150",label,not cool.bare(d,id),{})
end
local KINDS={maintenance=maintenance,service=service,surgery=surgery,shortblock=shortblock,spark=spark}
function M.part(d,kind,id)
 local f=type(d)=="table" and KINDS[kind]
 if not f or type(id)~="string" then return nil end
 return f(d,id)
end

-- Bare engines from a listing, a customer or an older garage never got loose
-- copies of their internals. With no copy anywhere, the seat supplies its own
-- part. A part that was taken off, pulled or issued always has a record.
function M.unsupplied152(d,kind,id)
 if kind~="shortblock" and kind~="surgery" or id=="filter" or id:match("^exhaust") then return false end
 local p=M.part(d,kind,id)
 if not p or p.on then return false end
 local b=d.bay1000
 if id=="belt" and b and b.issued090 and b.issued090.belt then return false end
 for _,v in pairs(b and b.items or {}) do
  local m=type(v)=="table" and v.minor
  if m and m.kind==kind and m.id==id then return false end
 end
 local R=shadetree_parts and shadetree_parts.repair510
 return not (R and R.missing(d,kind,id))
end

-- Every loose minor names a real part that is currently off the engine, once.
function M.valid(d)
 local b=type(d)=="table" and d.bay1000
 if type(b)~="table" or type(b.items)~="table" then return true end
 local seen={}
 for _,v in pairs(b.items) do
  local m=type(v)=="table" and v.minor
  if m~=nil then
   if type(m)~="table" or type(m.kind)~="string" or type(m.id)~="string" then return false end
   local p=M.part(d,m.kind,m.id)
   if not p or p.on then return false end
   local key=m.kind..":"..m.id
   if seen[key] then return false end
   seen[key]=true
  end
 end
 return true
end
return M
