-- Physical intake and ignition upgrades. Elements use the existing cleaner
-- stack and captive fastener. A spacer is clamped by the four flange nuts.
local M={}
local items={
 {"streetSpacer","Canyon open spacer","spacer120",59,"spacer","3/4 in   /   Square-bore 4V","Lift the throttle body or carb. Fit directly on a single 4V intake. Trades some low-speed response for more plenum volume. Check hood clearance."},
 {"streetCoil","Summit Valley HE coil","coil120",85,"coil","High energy   /   Distributor","Remove the original coil first. Extra spark reserve helps at high cylinder pressure and high rpm. A stock 353 may show no change."},
 {"streetCotton","West Bay reusable element","element120",45,"element","Oiled cotton   /   Standard round","Lift the lid and replace the paper element. Slightly less restriction at high airflow."},
 {"streetRace","West Bay race element","elementRace120",69,"element","Pleated race   /   Standard round","Swap under the lid. Best for high-rpm builds with large heads. Little difference on a mild 353."}
}
local function state(d) return d.catalog900 and d.catalog900.street end
local function new() return {paid={},spacer=false,coil=false,variant=1} end
function M.valid(s)
 if type(s)~="table" or type(s.paid)~="table" or type(s.spacer)~="boolean" or type(s.coil)~="boolean" then return false end
 if s.variant~=1 and s.variant~=2 and s.variant~=3 then return false end
 for k,x in pairs(s.paid) do
  if x~=true or k~="streetSpacer" and k~="streetCoil" and k~="streetCotton" and k~="streetRace" then return false end
 end
 if s.spacer and not s.paid.streetSpacer or s.coil and not s.paid.streetCoil then return false end
 return s.variant==1 or s.paid[items[s.variant+1][1]]==true
end
function M.rise(d) return state(d) and state(d).spacer and d.loc.dual==0 and .019 or 0 end
function M.coil(d) return state(d) and state(d).coil or false end
function M.variant(d) return state(d) and state(d).variant or 1 end
function M.restore(d,n)
 local s=state(d)
 if s and (n==1 or (n==2 or n==3) and s.paid[items[n+1][1]]) then s.variant=n end
end
function M.element(d)
 local n=M.variant(d)
 if n>1 then return items[n+1][3] end
end
function M.parts120(d)
 local s=state(d) or new()
 local rows={}
 for i=1,2 do
  local r=items[i]
  rows[i]={key=r[1],id=r[1],label=r[2],model=r[3],kind="service",owned=s.paid[r[1]] or false,installed=s[r[5]]}
 end
 return rows
end
function M.position120(S,q,part,at,hidden)
 local d=S.data
 local s=state(d)
 for i=1,2 do
  local r=items[i]
  local id=r[1]
  local on=s and s[r[5]] and (i~=1 or d.loc.dual==0)
  local accessible=i==1 and d.loc.dual==0 and not shadetree_assembly.installed(d) or i==2 and not d.spark.coil
  if on or S.objects["svc_"..id] or s and s.paid[id] and S.grip10=="unit_"..id then
   local point=i==1 and at(0,0,0) or at(.235,-.32,-.097)
   if accessible then S.serviceTargets[id]=point end
   if on or S.objects["svc_"..id] then part(id,r[3],on and point or hidden,q) end
  end
 end
end
function M.fit120(d,row,on)
 local s=state(d)
 local key=row.id=="streetSpacer" and "spacer" or "coil"
 if not s or not s.paid[row.id] or s[key]==on then return false,"Check the mount" end
 if key=="spacer" then
  if shadetree_assembly.installed(d) then return false,"Lift the carb or throttle body first" end
  if on and (d.loc.dual~=0 or d.catalog900.intake==6 or d.performance and d.performance.roots and d.performance.roots.base) then
   return false,"Fit a single 4V intake first"
  end
  if d.performance and d.performance.plate then return false,"Lift the wet plate first" end
 elseif on then
  if d.spark.coil then return false,"Remove the original coil first" end
  if d.top.head[1]==0 and d.top.head[2]==0 then return false,"Fit a cylinder head first" end
 end
 local B=key=="coil" and shadetree_parts120 and shadetree_parts120.bay186
 if B then
  local why=not on and B.block(d,"coil")
  if why then return false,why end
  B.fitted(d,"coil",on)
 end
 s[key]=on
 return true,row.label..(on and " fitted" or " removed")
end
local function location(d,i)
 local r=items[i]
 if i<=2 then return shadetree_parts120 and shadetree_parts120.location(d,r[1]) or "In stock" end
 if M.variant(d)==i-1 and d.loc.filter==0 then return "Installed" end
 for _,order in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,piece in ipairs(order.pieces) do if piece.model==r[3] then return "Coming to you   /   ST-"..order.id end end
 end
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do
  if o.model==r[3] then return o.y>6.63 and o.z>.15 and "Back shelves" or o.z<.1 and "Shop floor" or "In bay" end
 end
 return state(d) and state(d).paid[r[1]] and "In bay" or "In stock"
end
function M.rows(d)
 local s=state(d) or new()
 local rows={}
 for i,r in ipairs(items) do
  local paid=s.paid[r[1]]
  local pos=location(d,i)
  local mounted=pos=="Installed" and r[2] or nil
  if not mounted and i==2 and d.spark.coil then mounted="Factory coil" end
  if not mounted and i>2 and d.loc.filter==0 then mounted=s.variant==1 and "Paper element" or items[s.variant+1][2] end
  rows[i]={name=r[2],label=r[2],family=r[5],mounted=mounted or "Empty",mesh=r[3],spec=r[6].."   /   "..pos,tip=r[7],action=paid and "Owned" or "Buy",
   price=not paid and r[4] or nil,owned=paid or false,installed=pos=="Installed",location=pos,part120=r[1],
   lines={r[2],r[6],r[7]}}
 end
 return rows
end
function M.buy(d,i)
 local r=items[i]
 if not r then return false,"Choose a part" end
 local c=d.catalog900 or shadetree_catalog900.new()
 local s=c.street or new()
 if s.paid[r[1]] then return false,r[2].."   /   "..location(d,i) end
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<r[4] then return false,"Insufficient cash" end
 if not shadetree_parts120 or not shadetree_bay1000 then return false,"Workshop unavailable" end
 if i>2 then
  local ok,msg=shadetree_bay1000.deliver120(d,"filter",r[3],r[2],i-1)
  if not ok then return false,msg end
 else
  local old,previous=d.catalog900,c.street
  d.catalog900,c.street=c,s
  s.paid[r[1]]=true
  if not shadetree_parts120.reconcile(d) then
   s.paid[r[1]]=nil
   d.catalog900,c.street=old,previous
   shadetree_parts120.reconcile(d)
   return false,"Clear space on the back shelves"
  end
 end
 s.paid[r[1]]=true
 d.catalog900,c.street=c,s
 shadetree_business.post700(d,b,r[2],-r[4])
 return true,r[2].."   /   "..location(d,i)
end
local function clip(x) return math.max(0,math.min(1,x)) end
function M.trim(d,p,rpm)
 local s=state(d)
 if not s then return 0 end
 local response=0
 local demand=p.cfm*rpm/5000
 local high=clip((rpm-2700)/2600)
 if s.spacer and p.quad and p.induction and not p.induction.blower and p.induction.barrels==4 then
  local open=p.induction.plane=="single"
  response=response-(open and .004 or .012)*(1-high)+(open and .008 or .017)*high*clip((demand-300)/200)
 end
 if s.coil then
  local load=clip((p.dcr-7.5)/1.6+(p.induction and p.induction.blower and .6 or 0))
  response=response+.012*load*clip((rpm-3900)/1700)
 end
 if d.loc.filter==0 and s.variant>1 and not shadetree_catalog900.twin(d) then
  response=response+(s.variant==2 and .007 or .012)*clip((demand-330)/330)^2
 end
 return response
end
return M
