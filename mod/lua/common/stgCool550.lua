-- The engine takes its gaskets and pump to the stand. Hoses and radiator
-- variants stay with the car. Nothing here owns the existing 79 wear slots.
local C={}
local K=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
C.cond180=K
local min,max=math.min,math.max
local engine={frontSeal=true,rearSeal=true,panSeal=true,seal=true,pump=true,
 cover1=true,cover2=true,oldL=true,newL=true,oldR=true,newR=true}
local car={upperHose=true,lowerHose=true,radiator1=true,radiator2=true,radiator4=true,thermostat1=true,thermostat2=true}
local ports={upperRubber="upperHose",lowerRubber="lowerHose"}
local seals={oldL=true,newL=true,newR=true,oldR=true}
-- Cleaning removes only the witness marks. Hoses stay with the car while
-- pump and oil traces follow the engine, including when it goes to a stand.
local carMarks={Upper=true,Lower=true,upperHoseCuff=true,lowerHoseCuff=true,Rad=true}
local motorMarks={Vent=true,Sump=true,Rail=true,Timing=true,frontSeal=true,rearSeal=true,Cover1=true,Cover2=true}
local function validWipe(a,marks)
 if a.wiped140==nil then return true end
 if type(a.wiped140)~="table" then return false end
 for k,v in pairs(a.wiped140) do if v~=true or not marks[k] then return false end end
 return true
end
local function wetAgain(t,s,coolant,oil)
 if coolant and s then s.wiped140=nil end
 local a=t.wiped140
 if a then
  for k in pairs(a) do
   if k=="Vent" and coolant or k~="Vent" and oil then a[k]=nil end
  end
  if not next(a) then t.wiped140=nil end
 end
end
local function valid(row,types)
 if row==nil then return true end
 if type(row)~="table" then return false end
 for k,w in pairs(row) do
  if not types[k] or type(w)~="number" or not (w>=0 and w<=100) then return false end
 end
 return true
end
function C.valid(d)
 if type(d.top)=="table" and (not valid(d.top.cool550,engine) or not validWipe(d.top,motorMarks)) then return false end
 local s=d.systems
 if type(s)~="table" then return true end
 if not valid(s.cool550,car) or not validWipe(s,carMarks) then return false end
 if s.bentCore170~=nil then
  if type(s.bentCore170)~="table" then return false end
  for k,v in pairs(s.bentCore170) do
   if (k~="radiator1" and k~="radiator2" and k~="radiator4") or v~=true and not (type(v)=="number" and v>0 and v<=100) then return false end
  end
 end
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
-- A pressure test works before fitting the pump belt. Leaks on the
-- gasket rail follow the actual loose ear, independent of shaft wear.
local function ear140(t,i)
 local n=t.front1100 and t.front1100["frontPump"..i]
 return n and (3-n)*.24 or 0
end
local function losses(d,s)
 local t,b=d.top or {},d.bottom or {}
 local supply,oil=0,0
 if s then
  for _,k in ipairs({"upperHose","lowerHose"}) do
   local v=slack(s,k)
   if s.links[k] then supply=supply+leak(C.wear(d,k))+(v==1 and .7 or v==2 and .25 or 0) end
  end
  -- A puncture has its own flow in the fluid bridge. Its wear still
  -- feeds the gauge, pressure test, visual deposits and take-off record.
  if s.fitted.radiator>0 and not (shadetree_crash410 and K.broken(d,"cooling")) then
   supply=supply+leak(C.wear(d,"radiator"))
  end
 end
 if t.pump then
  supply=supply+leak(C.wear(d,"pump"))
  for i=1,4 do supply=supply+ear140(t,i) end
 end
 for _,k in ipairs({"panSeal","frontSeal","rearSeal","seal","cover1","cover2"}) do
  local fitted=b[k] or k=="seal" and t.seal and t.cover or k:match("^cover") and d.service and d.service.covers and d.service.covers[tonumber(k:sub(6))]
  if fitted then
   oil=oil+(k:match("^cover") and not C.seated141(d,k) and 1 or leak(C.wear(d,k)))
  end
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
 wetAgain(t,s,(b.coolant or 0)>0,(b.oil or 0)>0)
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
  if d.service.covers and d.service.covers[i] and C.seated141(d,"cover"..i) then add("cover"..i,rubber*.92) end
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
 wetAgain(S.data.top,S.data.systems,true,false)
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
 if K.broken(d,"cooling") then supply=supply+1.1 end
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
-- Old saves have an integral gasket on each lid. Peeling makes it a
-- normal tagged takeoff, including the original wear and customer owner.
function C.seated141(d,k)
 return not (d.parts and d.parts.empty510 and d.parts.empty510["bench:"..k])
end
function C.peel141(S,o,act)
 local k=cover(o)
 if not k or not o.sleep then return end
 local d,bay=S.data,shadetree_bay1000
 local shop=shadetree_parts and shadetree_parts.repair510
 if not shop or not shop.enabled(d,20) or d.service.covers[tonumber(k:sub(6))] then return end
 if not C.seated141(d,k) then
  if act then return false,"Cover lip is bare" end
  return "E   Pick up   /   Bare gasket lip"
 end
 if not act then return "E   Pick up   /   Scroll down   Peel gasket" end
 if S.grip10 or S.hand or S.carry then return false,"Free your hands first" end
 local part=bay.item120("cool550CoverSeal","Valve cover gasket")
 if not shop.detach(d,part,"bench",k) then return false,"Set the cover down" end
 part.material="rubber"
 part.x,part.y,part.z,part.yaw=o.x,o.y,o.z+o.h,o.yaw
 local uid=bay.key170(d.bay1000)
 d.bay1000.items[uid]=part
 S.grip10=uid;S.wake10=true;S.dirtyBench1000=true;S.visualChange=true
 return true,"Gasket free   /   Check both edges"
end
local function carrier(o,sku)
 if sku==20 then return cover(o) end
 if sku==21 then return seals[o.source] and o.source end
 if sku==23 and stat(o.sku120) then return "thermostat",stat(o.sku120) end
end
local tips={
 [20]="E on a bare cover or on the open head   /   E elsewhere to place",
 [21]="Set the old intake gasket down   /   E to exchange",
 [22]="Loose core   /   A radiator is fitted complete",
 [23]="Set the thermostat housing down   /   E to fit insert"
}
C.tips=tips
-- 1.8.3: a cover gasket may also be laid on the head first. The record
-- waits with the engine until the cover comes down over it.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local function laid(d,i) return d.service and d.service.lay183 and d.service.lay183["c"..i] end
C.laid183=laid
local function lay(d,i,r)
 local t=d.service.lay183 or {}
 t["c"..i]=r
 d.service.lay183=next(t) and t or nil
end
function C.validLay183(s)
 if s.lay183==nil then return true end
 if type(s.lay183)~="table" then return false end
 for k,r in pairs(s.lay183) do
  if k~="c1" and k~="c2" or type(s.covers)=="table" and s.covers[tonumber(k:sub(2))] or type(r)~="table" or r.sku~=20
   or type(r.tag)~="string" or #r.tag<1 or #r.tag>40 or type(r.w)~="number" or not (r.w>=0 and r.w<=100) then return false end
 end
 return true
end
local function railBox(S,i)
 local r=S.rails183 and S.rails183[i]
 return r and aim130.box(r.p,r.q,.125,.57,.02),r
end
-- Only the strip itself, so the rockers inside the rail keep their own prompts.
function C.railAt183(S,eye,f)
 local best,depth
 for i=1,2 do
  local _,r=railBox(S,i)
  if r and laid(S.data,i) then
   local n=r.q*vec3(0,0,1)
   local a=f:dot(n)
   if a<-.05 then
    local t=(r.p-eye):dot(n)/a
    local v=eye+f*t-r.p
    local x,y=math.abs(v:dot(r.q*vec3(1,0,0))),math.abs(v:dot(r.q*vec3(0,1,0)))
    if t>.05 and t<2.25 and x<.085 and y<.31 and (x>.046 or y>.262) and (not depth or t<depth) then best,depth=i,t end
   end
  end
 end
 return best
end
function C.lift183(S,i)
 local d,bay=S.data,shadetree_bay1000
 local r=laid(d,i)
 if not r then return false,"No gasket here" end
 if S.grip10 or S.hand or S.carry then return false,"Free your hands first" end
 local o=bay.item120("cool550CoverSeal","Valve cover gasket")
 o.material="rubber";o.repair510=r
 o.x,o.y,o.z,o.yaw=0,0,1,0
 local uid=bay.key170(d.bay1000)
 d.bay1000.items[uid]=o
 lay(d,i)
 S.grip10=uid;S.wake10=true;S.dirtyBench1000=true;S.visualChange=true
 return true,"Valve cover gasket in hand"
end
-- The cover comes down. A bare lip takes the gasket waiting on the head.
function C.close183(d,i)
 local r=laid(d,i)
 if not r then return true end
 local k="cover"..i
 if C.seated141(d,k) then return false,"Two gaskets   /   Peel the one on the cover or lift the one off the head" end
 C.seed(d,k,r.w)
 d.parts.tags["p"..(140+i)]=r.tag
 d.parts.empty510["bench:"..k]=nil
 lay(d,i)
 return true
end
local function rail(S,o,eye,f)
 local best,near
 for i=1,2 do
  local box,r=railBox(S,i)
  local t=box and aim130.ray(box,eye,f,.03)
  if t and (not near or t<near) then
   near=t
   best={kind="bench",id="cover"..i,unit="head"..i,rail183=i,pos=r.p,box130=box,
    blocked141=laid(S.data,i) and "A gasket is already on this head" or nil,label=o.label.."   /   On the head"}
  end
 end
 return best
end
function C.target(S,o,eye,f)
 local sku=o.repair510.sku
 if sku==20 then
  local hit=rail(S,o,eye,f)
  if hit then return hit end
 end
 if not tips[sku] or not shadetree_bay1000 or not shadetree_bay1000.looseAt240 then return end
 local id=shadetree_bay1000.looseAt240(S,eye,f,S.grip10)
 local body=S.data.bay1000.items[id]
 if not body or body==o then return end
 local k,n=carrier(body,sku)
 if not k then return end
 local pos=S.centre+S.rot*vec3(body.x,body.y,body.z+body.h)
 if (pos-eye):length()>2.4 then return end
 local blocked=sku==20 and C.seated141(S.data,k) and "Set gasket aside   /   Scroll down on cover to peel" or nil
 return {kind="bench",id=k,variant=n,unit=id,pos=pos,blocked141=blocked,label=o.label.."   /   "..body.label}
end
function C.fit(S,o,h,eye,f)
 local hit=C.target(S,o,eye,f)
 if not hit or hit.unit~=h.unit or S.data.bay1000.items[S.grip10]~=o then return false,"Aim at the removed assembly" end
 local d=S.data
 if hit.blocked141 then return false,hit.blocked141 end
 if hit.rail183 then
  lay(d,hit.rail183,o.repair510)
  d.bay1000.items[S.grip10]=nil
  S.grip10=nil;S.dirtyBench1000=true;S.visualChange=true
  return true,"Gasket on the head   /   Set the bare cover over it"
 end
 if o.repair510.sku==20 then
  if d.service.covers[tonumber(hit.id:sub(6))] then return false,"Remove the valve cover first" end
 elseif C.wear(d,hit.id,hit.variant)==0 and o.repair510.w==0 then return false,"This part already has a fresh seal or insert" end
 if not C.seed(d,hit.id,o.repair510.w,hit.variant) then return false,"Check the removed part" end
 if o.repair510.sku==20 then
  d.parts.tags["p"..(140+tonumber(hit.id:sub(6)))]=o.repair510.tag
  d.parts.empty510["bench:"..hit.id]=nil
 end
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
 if k and C.seated141(d,k) then
  local m=fault(d,k) and "cool550CoverTorn" or "cool550CoverSeal"
  show("cool550_"..m..id,m,p-q*vec3(0,0,.0045),q)
 elseif seals[o.source] and fault(d,o.source) then put("cool550Intake")
 elseif tank(o.sku120) and fault(d,"radiator",tank(o.sku120)) then if K.mesh(o.sku120,2)==o.sku120 then put("wear513Tank") end
 elseif stat(o.sku120) and fault(d,"thermostat",stat(o.sku120)) and K.mesh(o.sku120,2)==o.sku120 then put("cool550Scale") end
end
function C.detail(r)
 if r and r.w>43 and tags[r.sku] then return "cool550"..tags[r.sku] end
end
function C.wipe140(S,eye,f,m,apply)
 local best,distance
 local service=shadetree_service
 for k,p in pairs(S.traces140 or {}) do
  local v=p-eye
  local t=v:dot(f)
  if t>.025 and t<1.9 and (not distance or t<distance) and (v-f*t):length()<.058
   and (not castRayStatic or t<=castRayStatic(eye,f,2)+.06)
   and (not service or not service.clearFender180 or service.clearFender180(S,eye,p)) then
   best,distance=k,t
  end
 end
 if not best then return end
 if S.hood180=="closed" and service and service.throughHood180 and service.throughHood180(S,eye,f) then return false,"Open the hood first" end
 local d=S.data
 local v=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
 if S.test806 or S.live062 or d.service.stage=="vehicle" and v and (not v.id or v.id==d.serial) and (v.rpm or 0)>100 then return false,"Shut off the engine first" end
 if S.diagnosis and (S.diagnosis.psi550 or 0)>0 then return false,"Release test pressure first" end
 if not apply then return true,"E   Wipe wet spot   /   G   Return pad" end
 if carMarks[best] and not d.systems then d.systems=shadetree_systems.new() end
 local a=carMarks[best] and d.systems or d.top
 a.wiped140=a.wiped140 or {}
 a.wiped140[best]=true
 S.traces140[best],m.scrub095,S.visualChange=nil,true,true
 return true,"Wiped clean   /   Check again after testing"
end
-- A powered stand primes the oil galleries but does not run the
-- vehicle wear loop. Revisit a wiped seam after oil pressure builds.
function C.prime141(S)
 local d=S.data
 if d.top and d.top.wiped140 and d.bottom and (d.bottom.oil or 0)>0 then
  for k in pairs(d.top.wiped140) do
   if k~="Vent" then
    wetAgain(d.top,nil,false,true)
    S.visualChange=true
    return
   end
  end
 end
end
function C.position(S,vehicle,t,at,q,car,cq,place)
 local d=S.data
 S.traces140,S.rails183=nil,nil
 local s,b,top=d.systems,d.bottom,d.top
 if not top or not b then return end
 local function deposit(k,p,r,m)
  m=m or "cool550"..k
  local a=carMarks[k] and s or motorMarks[k] and top
  if a and a.wiped140 and a.wiped140[k] then return end
  local g=a and shadetree_bounds1000 and shadetree_bounds1000[m]
  if g then
   S.traces140=S.traces140 or {}
   S.traces140[k]=p+r*vec3(g.x,g.y,g.z+g.h*.5)
  end
  place("trace550"..k,p,r,m)
 end
 local wet=S.diagnosis and S.diagnosis.tool=="coolGauge" and S.diagnosis.contact and (S.diagnosis.psi550 or 0)>1
 local function drop(k,p) if wet then deposit(k.."Test",p,cq,"cool550Drop") end end
 if vehicle then
  s=s or shadetree_systems.new()
  for _,k in ipairs({"upperHose","lowerHose"}) do
   local high=k=="upperHose"
   if high and t.thermostat and s.fitted.thermostat>0 or not high and top.pump then
    local bend=high and car(.118,.46,.032) or car(-.188,.43,-.352)
    local bare=C.bare(d,k)
    local target=high and "upperRubber" or "lowerRubber"
    if not s.links[k] then
     t[target]=bare and (high and at(0,.244,-.006) or car(-.157,.40,-.328)) or bend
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
 end
 if t.thermostat and s and s.fitted.thermostat>0 then
  if fault(d,"thermostat") and K.mesh("m4thermostat"..s.fitted.thermostat,2)=="m4thermostat"..s.fitted.thermostat then deposit("Scale",at(0,.182,-.057),q) end
  local stops=d.bay1000 and d.bay1000.stops120
  if wet and stops then
   for i=1,2 do
    if (stops["fixthermostat"..i] or 3)<3 then drop("Neck"..i,at(i==1 and -.033 or .033,.193,-.059)) end
   end
  end
 end
 if top.pump and fault(d,"pump") then
  deposit("Vent",at(0,.36,-.21),q)
  drop("Vent",at(-.099,.377,-.252))
 end
 if wet and top.pump then
  for i=1,4 do
   if ear140(top,i)>0 then
    drop("PumpEar"..i,at(i%2==1 and -.15 or .15,.32,i<=2 and -.207 or -.271))
   end
  end
 end
 if b.panSeal and fault(d,"panSeal") then deposit(b.pan and "Sump" or "Rail",at(0,0,-.489),q) end
 if top.seal and fault(d,"seal") and not top.cover then deposit("Timing",at(0,.314,-.21),q) end
 for _,k in ipairs({"frontSeal","rearSeal"}) do
  if b[k] and fault(d,k) and (k=="frontSeal" and not top.cover or k=="rearSeal" and not b.flywheel) then
   deposit(k,at(0,k=="frontSeal" and .31 or -.309,-.379),q,"cool550Lip")
  end
 end
 for i=1,2 do
  local shut=d.service.covers and d.service.covers[i]
  if shut or top.head and top.head[i]~=0 then
   local seated,bad=C.seated141(d,"cover"..i),fault(d,"cover"..i)
   local sign=i==1 and -1 or 1
   local axis=quatFromEuler(0,-sign*math.pi/4,0)*q
   local pos=at(sign*.1621,0,-.2169)+axis*vec3(0,0,.097)
   if i==1 then axis=quatFromEuler(0,0,math.pi)*axis end
   if not shut then
    S.rails183=S.rails183 or {}
    S.rails183[i]={p=pos,q=axis}
    local r=laid(d,i)
    if r then
     local torn=r.w>43
     place("lay183"..i..(torn and "b" or ""),pos-axis*vec3(0,0,.0045),axis,torn and "cool550CoverTorn" or "cool550CoverSeal")
    end
   end
   -- The covers are hollow since 1.8.2, so the strip under the lip is drawn on its own.
   if shut and seated then
    local m=bad and "cool550CoverTorn" or "cool550CoverSeal"
    place("strip182"..i..(bad and "b" or ""),pos-axis*vec3(0,0,.0045),axis,m)
   end
   if shut and (not seated or bad) then deposit("Cover"..i,pos,axis,"cool550CamBox") end
  end
 end
end
return C
