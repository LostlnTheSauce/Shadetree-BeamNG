-- The engine takes its gaskets and pump to the stand. Hoses and radiator
-- variants stay with the car. Nothing here owns the existing 79 wear slots.
local C={}
local min,max=math.min,math.max
local engine={frontSeal=true,rearSeal=true,panSeal=true,seal=true,pump=true,
 cover1=true,cover2=true,oldL=true,newL=true,oldR=true,newR=true}
local car={upperHose=true,lowerHose=true,radiator1=true,radiator2=true,radiator4=true,thermostat1=true,thermostat2=true}
local ports={upperRubber="upperHose",lowerRubber="lowerHose"}
local seals={oldL=true,newL=true,newR=true,oldR=true}
local function valid(row,types)
 if row==nil then return true end
 if type(row)~="table" then return false end
 for k,w in pairs(row) do
  if not types[k] or type(w)~="number" or not (w>=0 and w<=100) then return false end
 end
 return true
end
function C.valid(d)
 if type(d.top)=="table" and not valid(d.top.cool550,engine) then return false end
 local s=d.systems
 if type(s)~="table" then return true end
 if not valid(s.cool550,car) then return false end
 if s.bare550~=nil then
  if type(s.bare550)~="table" then return false end
  for k,v in pairs(s.bare550) do
   if not (k=="upperHose" or k=="lowerHose") or v~=true or type(s.links)~="table" or s.links[k] then return false end
  end
 end
 if s.clamp550~=nil then
  if not valid(s.clamp550,{upperHose=true,lowerHose=true}) then return false end
  for k,v in pairs(s.clamp550) do if v~=1 and v~=2 then return false end end
 end
 return true
end
local function key(d,k,n)
 if k=="radiator" or k=="thermostat" then
  n=n or d.systems and d.systems.fitted[k] or 1
  return d.systems,k..n
 end
 if k=="intake1" then k=d.loc and d.loc.newL==0 and "newL" or "oldL"
 elseif k=="intake2" then k=d.loc and d.loc.newR==0 and "newR" or "oldR" end
 k=ports[k] or k
 if engine[k] then return d.top,k end
 if car[k] then return d.systems,k end
end
function C.wear(d,k,n)
 local a,name=key(d,k,n)
 return a and a.cool550 and a.cool550[name] or 0
end
function C.seed(d,k,w,n)
 if type(w)~="number" or not (w>=0 and w<=100) then return false end
 if not d.systems and (k=="radiator" or k=="thermostat" or car[k]) then d.systems=shadetree_systems.new() end
 local a,name=key(d,k,n)
 if not a or not (engine[name] or car[name]) then return false end
 a.cool550=a.cool550 or {}
 a.cool550[name]=w>0 and w or nil
 return true
end
local function fault(d,k,n) return C.wear(d,k,n)>43 end
C.fault=fault
local function intake(d,i)
 local loc=d.loc or {}
 return (i==1 and (loc.oldL==0 or loc.newL==0) or i==2 and (loc.oldR==0 or loc.newR==0)) and fault(d,"intake"..i)
end
C.intake=intake
local function slack(s,h) return s and s.links[h] and s.clamp550 and s.clamp550[h] end
function C.clamp(s,h)
 if not s or not s.links[h] then return 0 end
 return slack(s,h) or 3
end
function C.bare(d,k)
 local s=d.systems
 return s and s.bare550 and s.bare550[ports[k] or k] or false
end
function C.rubber(k) return ports[k] end
function C.change(d,k)
 local h=ports[k]
 local s=d.systems or shadetree_systems.new()
 if not h then return false,"Choose a radiator hose" end
 if s.links[h] then return false,"Release the radiator clamp first" end
 if not d.bay1000 then return false,"Use the workshop" end
 s.bare550=s.bare550 or {}
 s.bare550[h]=not s.bare550[h] or nil
 s.revision=s.revision%1000000000+1
 d.systems=s
 return true,s.bare550[h] and "Hose off" or "Hose seated   /   Tighten the radiator clamp"
end
local function leak(w)
 return w>43 and .28+.72*(w-43)/57 or 0
end
local function losses(d,s)
 local t,b=d.top or {},d.bottom or {}
 local supply,oil=0,0
 if s then
  for _,k in ipairs({"upperHose","lowerHose"}) do
   local v=slack(s,k)
   if s.links[k] then supply=supply+leak(C.wear(d,k))+(v==1 and .7 or v==2 and .25 or 0) end
  end
  if s.fitted.radiator>0 then supply=supply+leak(C.wear(d,"radiator")) end
 end
 if t.pump then supply=supply+leak(C.wear(d,"pump")) end
 for _,k in ipairs({"panSeal","frontSeal","rearSeal","seal","cover1","cover2"}) do
  local fitted=b[k] or k=="seal" and t.seal and t.cover or k:match("^cover") and d.service and d.service.covers and d.service.covers[tonumber(k:sub(6))]
  if fitted then oil=oil+leak(C.wear(d,k)) end
 end
 if shadetree_assembly and shadetree_assembly.holds118 then
  local _,_,rate=shadetree_assembly.holds118(d)
  supply=supply+rate
 end
 return supply,oil
end
C.losses=losses
function C.packet(d,s,p)
 local water,oil=losses(d,s)
 local stuck=s.fitted.thermostat>0 and fault(d,"thermostat")
 -- Milky oil rides along with the thermostat flag: tenths, doubled.
 local st=d.fluid057
 local milk=type(st)=="table" and type(st.w)=="number" and math.floor(min(1,max(0,st.w))*10) or 0
 if water>0 or oil>0 or stuck or milk>1 then
  p[22],p[23],p[24]=math.floor(water*100+.5),math.floor(oil*100+.5),(stuck and 1 or 0)+2*milk
 end
end
-- Vitals are sampled at 8 Hz. Heat cycles age the rubber, sustained high
-- temperature hardens it much more rapidly. An unloaded stand never ages.
local freight091
function C.age(d,rpm,temp,dt)
 local t,b,s=d.top,d.bottom,d.systems
 if not t or not b or not d.service or d.service.stage~="vehicle" or not temp or rpm<500 then return false end
 if not s then s=shadetree_systems.new();d.systems=s end
 local crossed=false
 local heat=min(1,max(0,(temp-224)/40))
 local load=min(1,max(0,(rpm-3200)/3500))
 local rubber=dt*(.00025+.0009*load+heat^2*.11)
 local bag=d.bay1000
 if t.belt and bag and bag.items and shadetree_bay1000 and shadetree_bay1000.key170 then
  local function ageBelt(slot,kind,stress)
   local m=bag.mounted090
   if not (m and m[slot]) then
    freight091=freight091 or (extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua"))
    freight091.mount(d,{},slot)
    m=bag.mounted090
   end
   local unit=m[slot]
   local was=unit.wear
   unit.wear=min(100,was+rubber+dt*(load^2*.0025+stress+(was>70 and .006 or 0)))
   if math.floor(was)~=math.floor(unit.wear) and unit.wear>=60 then crossed=true end
  end
  ageBelt("belt","pumpBelt",0)
  if d.aux and d.aux.belt230~=false and d.aux.fitted.alt~=0 and d.aux.fitted.pulley~=0 then
   local fb=t.front1100 or {}
   local loose=3-min(fb.frontAlt1 or 3,fb.frontAlt2 or 3)
   ageBelt("auxBelt","belt",loose*(.021+load*.18))
  end
 end
 local function add(k,amount)
  local old=C.wear(d,k)
  if old<100 then
   C.seed(d,k,min(100,old+amount))
   if old<=43 and old+amount>43 then crossed=true end
  end
 end
 if s then
  if s.fitted.radiator>0 then add("radiator",rubber*.72) end
  if s.fitted.thermostat>0 then add("thermostat",rubber*.59) end
  if s.links.upperHose then add("upperHose",rubber*1.17) end
  if s.links.lowerHose then add("lowerHose",rubber*.86) end
 end
 if t.pump and t.belt then add("pump",rubber+dt*(load^2*.003+(b.coolant<25 and .15 or 0))) end
 if t.seal and t.cover then add("seal",rubber*.61) end
 for _,k in ipairs({"frontSeal","rearSeal","panSeal"}) do if b[k] then add(k,rubber*(k=="panSeal" and .48 or .9)) end end
 for i=1,2 do
  if d.service.covers and d.service.covers[i] then add("cover"..i,rubber*.92) end
  local k=i==1 and "intake1" or "intake2"
  local a,name=key(d,k)
  if d.loc and d.loc[name]==0 then
   local loose=0
   for j=i*4-3,i*4 do if d.rail and (d.rail[j] or 3)<3 then loose=loose+1 end end
   add(k,rubber*.53+dt*loose*.012)
  end
 end
 return true,crossed
end
-- A gauge belongs to the held hand pump. Test pressure never follows the
-- user home and never changes engine temperature or manufacturing condition.
local function validTest(d,v)
 if not d.service or d.service.stage~="vehicle" then return "Use the radiator on a car" end
 if v and v.id and v.id~=d.serial then v=nil end
 if v and (v.rpm or 0)>100 then return "Shut off the engine before testing" end
 if v and (v.coolantTemp or 0)>115 then return "Wait for the cooling system to cool" end
 local s=d.systems or shadetree_systems.new()
 if s.fitted.radiator==0 then return "Fit a radiator first" end
 if not s.links.upperHose or not s.links.lowerHose then return "Reconnect both radiator hoses" end
 if not d.top or not d.top.pump then return "Fit the water pump first" end
 if shadetree_assembly and shadetree_assembly.jacket118 then
  local sealed,why=shadetree_assembly.jacket118(d)
  if not sealed then return why end
 end
 if not d.bottom or (d.bottom.coolant or 0)<25 then return "Fill the cold radiator before testing" end
end
function C.pump(S,v)
 local why=validTest(S.data,v)
 local m=S.diagnosis
 if why then m.psi550=nil;return false,why end
 m.psi550=min(12,(m.psi550 or 0)+4)
 m.peak550=m.psi550
 return true,string.format("Cooling   %.1f psi   /   %s",m.psi550,m.psi550>=11.99 and "Watch the gauge" or "E   Pump to 12 psi")
end
function C.gauge(S,dt,v)
 local d,m=S.data,S.diagnosis
 local why=validTest(d,v)
 if why or not m.contact or m.serial~=d.serial then
  m.psi550,m.contact=nil,nil
  return why or "E at the radiator cap"
 end
 local supply=losses(d,d.systems)
 local a=d.health and d.health.damage or {}
 if max(a[78] or 0,a[79] or 0)>43 then supply=supply+.48 end
 if shadetree_crash410 and shadetree_crash410.damaged(d,"cooling") then supply=supply+1.1 end
 m.psi550=max(0,m.psi550-min(.25,dt)*supply*(.36+.14*m.psi550))
 return string.format("%.1f psi   /   Started %.1f   /   %s",m.psi550,m.peak550,m.peak550<11.99 and "E   Pump" or "Watch seams and hose ends")
end
local tags={
 [13]="Lip",[14]="Lip",[15]="Rail",[16]="Timing",[17]="Vent",[18]="Upper",[19]="Lower"
}
local function tank(sku)
 return sku and tonumber(sku:match("^m4radiator([124])$"))
end
local function stat(sku)
 return sku and tonumber(sku:match("^m4thermostat([12])$"))
end
local function cover(o) return o.minor and o.minor.kind=="service" and o.minor.id:match("^cover[12]$") end
local function carrier(o,sku)
 if sku==20 then return cover(o) end
 if sku==21 then return seals[o.source] and o.source end
 if sku==22 and tank(o.sku120) then return "radiator",tank(o.sku120) end
 if sku==23 and stat(o.sku120) then return "thermostat",stat(o.sku120) end
end
local tips={
 [20]="Set the valve cover down   /   E on its lip",
 [21]="Set the old intake gasket down   /   E to exchange",
 [22]="Set the radiator down   /   E to replace its core",
 [23]="Set the thermostat housing down   /   E to fit insert"
}
C.tips=tips
function C.target(S,o,eye,f)
 local sku=o.repair510.sku
 if not tips[sku] or not shadetree_bay1000 or not shadetree_bay1000.looseAt240 then return end
 local id=shadetree_bay1000.looseAt240(S,eye,f,S.grip10)
 local body=S.data.bay1000.items[id]
 if not body or body==o then return end
 local k,n=carrier(body,sku)
 if not k then return end
 local pos=S.centre+S.rot*vec3(body.x,body.y,body.z+body.h)
 if (pos-eye):length()>2.4 then return end
 return {kind="bench",id=k,variant=n,unit=id,pos=pos,label=o.label.."   /   "..body.label}
end
function C.fit(S,o,h,eye,f)
 local hit=C.target(S,o,eye,f)
 if not hit or hit.unit~=h.unit or S.data.bay1000.items[S.grip10]~=o then return false,"Aim at the removed assembly" end
 local d=S.data
 if C.wear(d,hit.id,hit.variant)==0 and o.repair510.w==0 then return false,"This part already has a fresh seal or insert" end
 if not C.seed(d,hit.id,o.repair510.w,hit.variant) then return false,"Check the removed part" end
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true;S.visualChange=true
 return true,o.label.." fitted   /   Reinstall the assembly"
end

-- The actual seat and the carried unit use the same local witness mesh.
-- A loose thermostat, cover, radiator or intake strip retains its own identity.
function C.inspect(S,o,p,q,wear)
 local view=cover(o) and "cover550" or seals[o.source] and "seal"
          or tank(o.sku120) and "radiator550" or stat(o.sku120) and "thermostat550"
 if view then
  local x,r=wear.inspect(S,o,view,o.yaw)
  if x then return x,r end
 end
 return p,q
end
function C.loose(S,id,o,p,q,show)
 local d=S.data
 local function put(m) show("cool550_"..m..id,m,p,q) end
 local k=cover(o)
 if k then
  local m=fault(d,k) and "cool550CoverTorn" or "cool550CoverSeal"
  show("cool550_"..m..id,m,p-q*vec3(0,0,.007),q)
 elseif seals[o.source] and fault(d,o.source) then put("cool550Intake")
 elseif tank(o.sku120) and fault(d,"radiator",tank(o.sku120)) then put("wear513Tank")
 elseif stat(o.sku120) and fault(d,"thermostat",stat(o.sku120)) then put("cool550Scale") end
end
function C.detail(r)
 if r and r.w>43 and tags[r.sku] then return "cool550"..tags[r.sku] end
end
function C.position(S,vehicle,t,at,q,car,cq,place)
 local d=S.data
 local s,b,top=d.systems,d.bottom,d.top
 if not top or not b then return end
 local function deposit(k,p,r,m) place("trace550"..k,p,r,m or "cool550"..k) end
 local wet=S.diagnosis and S.diagnosis.tool=="coolGauge" and S.diagnosis.contact and (S.diagnosis.psi550 or 0)>1
 local function drop(k,p) if wet then deposit(k.."Test",p,cq,"cool550Drop") end end
 if vehicle then
  s=s or shadetree_systems.new()
  for _,k in ipairs({"upperHose","lowerHose"}) do
   local high=k=="upperHose"
   if high and s.fitted.thermostat>0 or not high and top.pump then
    local bend=high and car(.118,.46,.032) or car(-.188,.43,-.352)
    local bare=C.bare(d,k)
    local target=high and "upperRubber" or "lowerRubber"
    if not s.links[k] then
     t[target]=bare and (high and car(.06,.333,-.096) or car(-.157,.40,-.328)) or bend
    end
    if not bare and fault(d,k) then
     deposit(high and "Upper" or "Lower",car(0,0,0),cq)
     drop(k,bend-cq*vec3(0,0,.019))
    end
    if slack(s,k) then
     local cap=high and car(.25,.598,-.165) or car(-.238,.598,-.459)
     deposit(k.."Cuff",cap,cq,"cool550Drop")
     drop(k.."Clamp",cap-cq*vec3(0,0,.04))
    end
   end
  end
  if s.fitted.radiator>0 and fault(d,"radiator") then
   deposit("Rad",car(0,.65,-.313),cq,"wear513Tank")
   drop("Rad",car(.208,.625,-.227))
  end
  if s.fitted.thermostat>0 and fault(d,"thermostat") then deposit("Scale",at(.06,.29,-.112),q) end
 end
 if top.pump and fault(d,"pump") then
  deposit("Vent",at(0,.36,-.21),q)
  drop("Vent",at(.012,.404,-.29))
 end
 if b.panSeal and fault(d,"panSeal") then deposit(b.pan and "Sump" or "Rail",at(0,0,-.489),q) end
 if top.seal and fault(d,"seal") and not top.cover then deposit("Timing",at(0,.314,-.21),q) end
 for _,k in ipairs({"frontSeal","rearSeal"}) do
  if b[k] and fault(d,k) and (k=="frontSeal" and not top.cover or k=="rearSeal" and not b.flywheel) then
   deposit(k,at(0,k=="frontSeal" and .31 or -.309,-.379),q,"cool550Lip")
  end
 end
 for i=1,2 do
  if d.service.covers and d.service.covers[i] and fault(d,"cover"..i) then
   local sign=i==1 and -1 or 1
   local axis=quatFromEuler(0,-sign*math.pi/4,0)*q
   local pos=at(sign*.1621,0,-.2169)+axis*vec3(0,0,.097)
   if i==1 then axis=quatFromEuler(0,0,math.pi)*axis end
   deposit("Cover"..i,pos,axis,"cool550CamBox")
  end
 end
end
return C
