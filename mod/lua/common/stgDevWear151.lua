-- Read-only enumeration. Writers are built only on explicit edits and never sent to CEF.
local M={}
local R=require("stgRepair510")
local C=require("stgCool550")
local F=require("stgFreight090")
local function sort(t)
 local a={}
 for k in pairs(t or {}) do a[#a+1]=k end
 table.sort(a)
 return a
end
local banks={"Left","Right"}
local corners={"Front left","Front right","Rear left","Rear right"}
local labels={"Ring pack","Piston","Cylinder wall","Rod bearing","Intake valve","Exhaust valve","Valve spring","Spark plug","Lifter"}
local single={"Camshaft","Timing chain","Main bearings","Crankshaft","Oil pump","Left head gasket","Right head gasket"}
local function health(d) return d.health or shadetree_health.new(d) end
local function slot(d,i,w)
 local h=health(d)
 h.damage[i]=w
 if h.how097 then h.how097["s"..i]=nil end
end
local function paired(d,i,j,v)
 local k=i<57 and "s" or "l"
 local get=k=="s" and R.springWear or R.lifterWear
 local other=j%2==0 and j-1 or j+1
 local w=get(d,other)
 local a=d.parts
 if not a then d.parts={tags={},stock={},used={},next=1,selected={}};a=d.parts end
 a.lift510=a.lift510 or {}
 local function put(n,z)
  local prior=a.lift510[k..n]
  a.lift510[k..n]={tag=prior and prior.tag or ((a.tags or {})["p"..i] or d.serial.."-O"..i)..(n%2==1 and "A" or "B"),w=z,base=math.max(w,v)}
 end
 put(j,v);put(other,w);slot(d,i,math.max(w,v))
end
local function title(k)
 return tostring(k):gsub("(%l)(%u)","%1 %2"):gsub("^%l",string.upper)
end
local function state(w) return w>=100 and "Limit" or w>70 and "Severe" or w>43 and "Worn" or w>5 and "Used" or "Fresh" end
function M.list(d,write)
 local rows,keys={},{}
 local H=shadetree_health
 local a=d.health and d.health.damage or {}
 local function add(key,name,group,w,desc,set,tag,hint,off)
  if type(w)~="number" then return end
  local r={id=key,name=name,g=group,v=w,status=desc or state(w),tag=tag,info=hint,off=off or nil}
  rows[#rows+1]=r;keys[key]=r
  if write then r.set=set end
 end
 local function field(key,name,group,t,k,tag,desc,info)
  if t then add(key,name,group,t[k],desc,function(w) t[k]=w end,tag,info) end
 end
 local b,t,s=d.bottom,d.top,d.service
 for i=1,79 do
  local cyl=(i-1)%8+1
  local n=math.ceil(i/8)
  local tag=d.parts and d.parts.tags and d.parts.tags["p"..i]
  local g=i<=32 and "Bottom end" or n==8 and "Ignition" or i<=74 and "Valvetrain" or i<=77 and "Bottom end" or "Seals"
  local w=a[i] or 0
  if n==7 or n==9 then
   for j=cyl*2-1,cyl*2 do
    local p=(n==7 and "s" or "l")..j
    local prior=d.parts and d.parts.lift510 and d.parts.lift510[p]
    local active=n==7 and t.spring or s.lifters
    local current=(n==7 and R.springWear or R.lifterWear)(d,j)
    add(p,labels[n].." "..cyl..(j%2==1 and " · intake" or " · exhaust"),g,current,nil,function(v) paired(d,i,j,v) end,prior and prior.tag,"The simulation uses the more worn of this cylinder's pair.",not active[j])
   end
  else
   local name=single[i-72] or labels[n].." "..cyl
   local hint,desc
   if H.marked097(d,i) then hint=i<=16 and "Lean burn recorded" or i>=78 and "Overheating recorded" or "Oil starvation recorded" end
   if n==8 then desc=select(2,H.plug512(d,cyl,w)) end
   local off=false
   if n==2 then off=not b.piston[cyl] elseif n==4 then off=not b.rodCap[cyl]
   elseif n==5 or n==6 then off=not t.valve[2*cyl-(n==5 and 1 or 0)]
   elseif n==8 then off=not d.spark.plugs[cyl] elseif i==73 then off=t.cam==0
   elseif i==74 then off=not t.chain elseif i==76 then off=not b.crank
   elseif i==77 then off=not b.pump elseif i>=78 then off=not t.gasket[i-77] end
   add("h"..i,name,g,w,desc,function(v) slot(d,i,v) end,tag,hint,off)
  end
 end
 for j=1,16 do
  local p=s.push530 and s.push530["r"..j]
  add("p"..j,"Pushrod "..math.ceil(j/2)..(j%2==1 and " · intake" or " · exhaust"),"Valvetrain",R.pushWear(d,j),nil,function(w) R.setPush(d,j,w) end,p and p.tag,nil,not s.rods[j])
 end
 for j=1,8 do add("bend"..j,"Connecting rod "..j,"Bottom end",H.bend056(d,j),nil,function(v) H.setBend056(d,j,v) end,nil,"Rod bend",not b.piston[j]) end
 field("lower","Bottom end damage","Bottom end",b,"wear")
 local y=d.systems
 for _,p in ipairs({{"pump","Water pump",t.pump},{"radiator","Radiator",y and y.fitted.radiator>0},{"thermostat","Thermostat",y and y.fitted.thermostat>0},
 {"upperHose","Upper hose",y and y.links.upperHose},{"lowerHose","Lower hose",y and y.links.lowerHose},
 {"cover1","Left cover gasket",s.covers[1]},{"cover2","Right cover gasket",s.covers[2]},{"frontSeal","Front crank seal",b.frontSeal},{"rearSeal","Rear main seal",b.rearSeal},{"panSeal","Oil pan gasket",b.panSeal},{"seal","Timing cover gasket",t.seal},
 {"intake1","Left intake gasket",d.loc.oldL==0 or d.loc.newL==0},{"intake2","Right intake gasket",d.loc.oldR==0 or d.loc.newR==0}}) do
  local k=p[1]
  local cooling=k=="pump" or k=="radiator" or k=="thermostat" or k:find("Hose")
  if p[3] then add(k,p[2],cooling and "Cooling" or "Seals",C.wear(d,k),nil,function(w) assert(C.seed(d,k,w)) end) end
 end
 local bag=d.bay1000 or {}
 for _,k in ipairs({"belt","auxBelt"}) do
  local r=bag.mounted090 and bag.mounted090[k]
  if bag.items and (k=="belt" and t.belt or k=="auxBelt" and shadetree_accessories and shadetree_accessories.belted230(d)) then
   local v=r and r.wear or 0
   add(k,k=="belt" and "Pump & fan belt" or "Alternator belt","Drive belts",v,v>=100 and "No drive" or v>=60 and "Slip risk" or nil,function(w)
    if not r then F.mount(d,{},k) end
    bag.mounted090[k].wear=w
   end,r and r.tag)
  end
 end
 if y then
  add("battery","Battery discharge","Electrical",100-y.charge,nil,function(w) y.charge=100-w end,nil,"Charge depleted, separate from battery wear")
  field("clog","Fuel filter restriction","Fuel",y,"clog")
  for _,k in ipairs({"ground","positive"}) do
   add(k,title(k).." terminal","Electrical",y.crud120 and y.crud120[k] or 0,nil,function(w) y.crud120=y.crud120 or {};y.crud120[k]=w end,nil,"Corrosion")
  end
 end
 local carb=require("stgCarb065")
 local block,h=carb.inspect151(d)
 if h then
  local circuits={{"bowl","Bowl sediment"},{"jets","Left jet"},{"mate","Right jet"},{"seal","Bowl gasket"},{"float","Float"},{"valve","Power valve"},{"pump","Accelerator pump"}}
  for i=1,block=="quad" and 2 or 1 do
   for _,entry in ipairs(circuits) do
    local key=entry[1]..i
    local reading=h[key]
    if entry[1]=="mate" and reading==nil and h["jets"..i]~=false then reading=0 end
    add("carb"..block..key,entry[2]..(i==2 and " · secondary" or " · primary"),"Fuel",reading,nil,function(w)
     local current,body=carb.inspect151(d,true)
     assert(current==block)
     body[key]=w
    end,h["tag090_"..key])
   end
  end
 end
 local c=d.business and d.business.car500
 if c then
  for i=1,4 do field("tire"..i,corners[i].." tire","Tires",c.wear,i) end
  for _,q in ipairs({{"clutchWear","Clutch disc","clutch"},{"pressure068","Pressure plate","pressure"},{"release068","Release bearing","bearing"},{"shaftWear160","Driveshaft","shaft"},{"autoWear160","Automatic transmission","gearbox"}}) do
   local k=q[1]
   if (c[q[3]] or 0)>=(k=="autoWear160" and 4 or 1) then add(k,q[2],"Driveline",c[k] or 0,nil,function(w) c[k]=w end) end
  end
 end
 local r=d.vehicle600 and d.vehicle600.running
 if r then
  for _,p in ipairs(shadetree_running600.parts) do
   local k=p.slot
   local ix=r.parts[k] or 0
   local f=k..":"..ix
   if p.g.wear and ix>0 then
    local side=corners[tonumber(k:match("(%d)$"))]
    add("run"..f,(side and side.." " or "")..((p.g.name or title(k):gsub("%d","")):gsub("^[Ff]ront ",""):gsub("^[Rr]ear ","")),"Chassis",r.wear[f] or 0,nil,function(w) r.wear[f]=w end,nil,f)
   end
  end
 end
 for _,id in ipairs(sort(bag.items)) do
  local o=bag.items[id]
  local p=o.repair510 or o.part090
  if p then
   local k=o.repair510 and "w" or "wear"
   add("unit"..id,o.label or o.model,"Loose parts",p[k],nil,function(w) p[k]=w;if p.how097 then p.how097=nil end end,p.tag or p.serial,"Bay item "..id)
  end
 end
 for _,k in ipairs(sort(d.parts and d.parts.tray142)) do local x=d.parts.tray142[k];field("tray"..k,title(k),"Tray",x,"w",x.tag) end
 local job=d.business and d.business.service600 and d.business.service600.job
 if job then
  local e=job.engine090
  for _,k in ipairs(sort(e and e.installed)) do
   local p=e.installed[k].part090
   if p then field("bay"..k,title(k),"Bay 2",p,"wear",p.tag) end
  end
 end
 return rows,keys
end
function M.bump(d)
 local h=health(d);h.rev=h.rev%2147483646+1
 if d.systems then d.systems.revision=d.systems.revision%1000000000+1 end
 local r=d.vehicle600 and d.vehicle600.running
 if r then r.revision=(r.revision+1)%1000000 end
 local c=d.business and d.business.car500
 if c then c.driveRev160=(c.driveRev160 or 0)%1000000+1 end
end
return M
