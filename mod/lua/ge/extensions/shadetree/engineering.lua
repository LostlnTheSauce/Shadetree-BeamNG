-- 353 special orders. Units: crank degrees, thousandths of an inch, cfm, cc.
-- Installed cards follow the physical top-end order, including head stripping.
local M={}
local fmt=string.format
local fields={
 {"intake","Intake duration",218,190,264,2,"%d°","Duration at .050 in. More shifts the useful band up."},
 {"exhaust","Exhaust duration",226,194,272,2,"%d°","A longer exhaust event adds overlap at the same lobe separation."},
 {"il","Intake lift",480,400,630,5,".%03d in","High lift demands more spring control and valve clearance."},
 {"el","Exhaust lift",490,400,630,5,".%03d in","Check the exhaust valve near overlap."},
 {"lsa","Lobe separation",110,102,118,1,"%d°","Wider lobe spacing reduces overlap."},
 {"icl","Intake centerline",106,98,120,1,"%d° ATDC","A smaller number advances the cam. Chain indexing adds to this."},
 {"cc","Chamber volume",64,54,80,1,"%d cc","Smaller chambers raise compression and octane demand."},
 {"flow","Intake port flow",240,170,330,5,"%d cfm","Large ports help at high RPM. Check carb capacity."},
 {"spring","Spring seat load",125,95,165,5,"%d lb","A higher load raises the estimated float threshold at the cost of friction."}
}
local cams={{194,202,410,410,114,110},{204,214,448,448,112,108},{218,224,480,480,110,106},{230,236,510,510,108,104},{244,252,560,560,106,102}}
local heads={{76,180,105},{64,240,115},{60,305,135}}
local function build(values,first)
 local b={}
 for i,x in ipairs(values) do b[fields[i+first-1][1]]=x end
 return b
end
local function copy(b,first,last)
 local t={}
 for i=first,last do local f=fields[i];t[f[1]]=b and b[f[1]] or f[3] end
 return t
end
local function check(b,first,last)
 if type(b)~="table" then return false end
 for i=first,last do
  local f=fields[i]
  local v=b[f[1]]
  if type(v)~="number" or not(v>=f[4] and v<=f[5]) or (v-f[4])%f[6]~=0 then return false end
 end
 return true
end
function M.valid(d)
 if shadetree_motor700 and not shadetree_motor700.valid(d) then return false end
 if d.special~=nil and not check(d.special,1,9) then return false end
 local t=d.top
 if type(t)~="table" or type(t.stock)~="table" or type(t.orders or {})~="table" then return false end
 local seen={}
 for _,u in pairs(t.orders or {}) do
  if type(u)~="table" or type(u.sku)~="number" then return false end
  if u.blueprint~=nil then
   local cam=u.sku<=5
   if not check(u.blueprint,cam and 1 or 7,cam and 6 or 9) then return false end
   if u.at=="rack" then
    if type(u.slot)~="number" or type(t.stock[u.sku])~="number" or u.slot%1~=0 or u.slot<1 or u.slot>t.stock[u.sku] then return false end
    local k=u.sku..":"..u.slot
    if seen[k] then return false end
    seen[k]=true
   elseif u.slot~=nil or u.at=="box" then return false end
  elseif u.slot~=nil then return false end
 end
 return true
end
local function label(b)
 local row=shadetree_motor700 and shadetree_motor700.info(b)
 if row then return row[1] end
 if b.intake then return fmt("Blackbird %d/%d  .%d/.%d  %d/%d",b.intake,b.exhaust,b.il,b.el,b.lsa,b.icl) end
 return fmt("Northline %d cc  %d cfm  %d lb",b.cc,b.flow,b.spring)
end
function M.nextLabel(t,sku,slot)
 for _,u in ipairs(t.orders or {}) do
  if u.sku==sku and u.slot==(slot or 1) and u.blueprint then return label(u.blueprint) end
 end
end
local function installed(d,where)
 for _,u in ipairs(d.top.orders or {}) do if u.at==where then return u.blueprint end end
end
M.cardLabel=label
function M.installedLabel(t,where)
 for _,u in ipairs(t.orders or {}) do
  if u.at==where and u.blueprint then return label(u.blueprint) end
 end
end
local function bank(d,i)
 local h=installed(d,"head"..i) or build(heads[d.top.head[i]] or heads[1],7)
 if d.performance and shadetree_performance then
  local x=shadetree_performance.spec(d)
  if x.spring>0 then return {cc=h.cc,flow=h.flow,spring=x.spring,motor700=h.motor700} end
 end
 return h
end
function M.seat(d,i) return bank(d,i<=4 and 1 or 2).spring end
function M.chamber(d,i) return i and bank(d,i).cc or (bank(d,1).cc+bank(d,2).cc)*.5 end
-- Slider-crank motion with an empirical cosine lobe constrained by .050 duration.
local lastKey,lastIn,lastEx
local function gap(b,c,phase)
 local key=table.concat({b.stroke,b.rod,b.deck,b.pin,c.intake,c.exhaust,c.il,c.el,c.icl,c.lsa,phase},":")
 if key==lastKey then return lastIn,lastEx end
 local r,l=b.stroke/2,b.rod
 local base=b.deck-r-l-b.pin+.039+.119
 local function lobe(lift,duration)
  local adv=duration+50
  local k=math.log(50/lift)/math.log(math.cos(math.pi*.5*duration/adv))
  return function(a)
   if math.abs(a)*2>=adv then return 0 end
   return lift*.001*math.cos(math.pi*a/adv)^k
  end
 end
 local inlet,outlet=lobe(c.il,c.intake),lobe(c.el,c.exhaust)
 local icl=c.icl-phase*18
 local i,e=1,1
 for a=-40,40 do
  local th=math.rad(a)
  local distance=base+r+l-r*math.cos(th)-math.sqrt(l*l-(r*math.sin(th))^2)
  i=math.min(i,distance-inlet(a-icl))
  e=math.min(e,distance-outlet(a+2*c.lsa-icl))
 end
 lastKey,lastIn,lastEx=key,i,e
 return i,e
end
local function calculate(d,c,l,r,offset)
 local b=d.bottom
 local x=d.performance and shadetree_performance and shadetree_performance.spec(d)
 if x then
  b={stroke=b.stroke,rod=b.rod,deck=b.deck+x.thickness-.039,pin=b.pin+x.pin}
  c=copy(c,1,6)
  c.il=c.il*x.ratio/1.5;c.el=c.el*x.ratio/1.5
 end
 -- The bank with the larger ratio sets minimum clearance. Do not apply
 -- the ratio twice to float or airflow, handled separately by the bench.
 local h=d.heads1000
 local check=c
 if h and (h.rocker1==3 or h.rocker2==3) and not (d.performance and d.performance.fitted and (d.performance.fitted.rocker or 1)>1) then
  check=copy(c,1,6)
  check.il=c.il*1.60/1.50;check.el=c.el*1.60/1.50
 end
 local i,e=gap(b,check,offset)
 local float=9000
 for n=1,8 do
  local wear=d.health and d.health.damage[48+n] or 0
  local load=(n<=4 and l or r).spring-.47*wear
  float=math.min(float,5800*math.sqrt(load/105*410/math.max(c.il,c.el))*(c.intake+50)/244)
 end
 local issue
 if i<=0 or e<=0 then issue="Valve contact / check centerline, lift and deck" end
 return {clearanceIn=i,clearanceEx=e,floatRPM=math.floor(float),flow=(l.flow+r.flow)*.5,
  load=(l.spring+r.spring)*.5,cam=c,issue=issue}
end
function M.report(d)
 local t=d.top
 local custom=installed(d,"cam")
 local base=build(cams[t.cam] or cams[1],1)
 local l,r=bank(d,1),bank(d,2)
 local p=calculate(d,custom or base,l,r,t.offset)
 p.camName=t.cam==0 and "Cam removed" or custom and label(custom) or shadetree_shop and shadetree_shop.name(t.cam) or "Series "..t.cam
 p.headName=(installed(d,"head1") and label(l) or "Series "..t.head[1]).." / "..(installed(d,"head2") and label(r) or "Series "..t.head[2])
 local a=shadetree_motor700 and shadetree_motor700.info(l)
 local z=shadetree_motor700 and shadetree_motor700.info(r)
 if a or z then
  local function port(h,flow) return h and h[6] or 158+(flow-180)*.5 end
  p.runner=(port(a,l.flow)+port(z,r.flow))*.5
  p.aluminum=((a and a[9] and 1 or 0)+(z and z[9] and 1 or 0))*.5
  p.valve=((a and a[7] or 1940)+(z and z[7] or 1940))*.0005
  p.imbalance=math.abs(l.cc-r.cc)/22+math.abs(l.flow-r.flow)/150
 end
 p.catalogCam=custom and custom.motor700~=nil
 p.base=base
 p.baseFlow=((heads[t.head[1]] or heads[1])[2]+(heads[t.head[2]] or heads[1])[2])*.5
 p.custom=(d.performance and shadetree_performance and (d.performance.fitted.rocker>1 or d.performance.fitted.spring>1)) or custom~=nil or installed(d,"head1")~=nil or installed(d,"head2")~=nil
 p.ready=t.cam>0 and t.head[1]>0 and t.head[2]>0 and d.bottom.crank
 if not p.ready then p.issue=nil end
 return p
end
-- Fine adjustments about the nearest production family. Kept in the GE tune
-- map so the vehicle VM, projections and bench use identical RPM knots.
function M.trim(p,rpm)
 local high=math.max(0,math.min(1,(rpm-2400)/2900))
 local float=math.min(1,math.max(0,(rpm-p.floatRPM)/850))
 if not p.custom and p.floatRPM>=5800 then return 0 end
 local change=-.36*float*float
 if p.custom then
  local c,v=p.cam,p.base
  local duration=(.65*(c.intake-v.intake)+.35*(c.exhaust-v.exhaust))/30
  local lift=(.65*(c.il-v.il)+.35*(c.el-v.el))/100
  change=change+duration*(.15*high-.09)+lift*(.05*high-.012)
   +(p.flow-p.baseFlow)/100*(.13*high-.045)
   +(c.icl-v.icl)*(.007*high-.004)+(c.lsa-v.lsa)*(.004-.005*high)
   -math.max(0,p.load-125)*.00038
  if p.runner then
   -- Larger ports lose low-speed charge velocity. Area at the valve
   -- curtain only earns flow at useful lift and demand.
   local runner=(p.runner-158)/67
   local curtain=math.max(0,(p.valve-1.94)/.14)*math.min(1,c.il/540)
   change=change+runner*(.046*high-.031)+curtain*.013*high-.023*p.imbalance
  end
 end
 return change
end
local function camSku(b)
 local best,err=1,math.huge
 for i,v in ipairs(cams) do
  local delta=math.abs(b.intake-v[1])+math.abs(b.exhaust-v[2])+.22*(math.abs(b.il-v[3])+math.abs(b.el-v[4]))
  if delta<err then best,err=i,delta end
 end
 return best
end
local function headSku(b) return b.flow>=275 and 8 or b.flow>=210 and 7 or 6 end
function M.family(b) return b.intake and camSku(b) or headSku(b) end
local function camPrice(b) return 340+(b.il+b.el-800)+b.intake-190 end
local function headPrice(b) return 510+3*(b.flow-170)+2*(b.spring-95) end
local function spec(p)
 return fmt("P/V   %.3f in   /   %.3f ex   ·   Float ~%d rpm",p.clearanceIn,p.clearanceEx,p.floatRPM)
end
-- Starting cards only. Each order copies the current specifications, never
-- a reference to the active sketch, so later edits cannot retune fitted parts.
local cards={
 {"Hauler 202","Small primaries and strong low-speed response. Try the factory intake.",{202,210,440,450,114,110,74,190,110}},
 {"Boulevard 218","Street gearing, four barrels and moderate overlap. Check part-throttle response.",{218,226,480,490,110,106,64,240,125}},
 {"Long Mile 232","High speed breathing with a wider separation. Check octane margin.",{232,240,515,530,112,108,62,270,140}},
 {"Lights Out 244","Long duration, tighter spacing and more spring. Check piston clearance on your own block.",{244,252,560,570,108,104,60,300,155}}
}
function M.rows(d)
 local b=copy(d.special,1,9)
 local preview=calculate(d,b,b,b,0)
 local rows={}
 for i,f in ipairs(fields) do
  local cam=i<=6
  rows[i]={name=f[2],value=fmt(f[7],b[f[1]]),spec=spec(preview),tip=f[8].." Preview uses both custom heads and straight-up chain marks.",
   mesh=cam and "camshaft3" or "head2",action="Increase"}
 end
 local function order(cam)
  local sku=cam and camSku(b) or headSku(b)
  local description=label(cam and copy(b,1,6) or copy(b,7,9))
  local family=shadetree_shop.name(sku)
  rows[#rows+1]={name=cam and "Blackbird custom cam" or "Northline custom head",spec=description,
   mesh=cam and "camshaft"..(sku==1 and "" or sku) or "head"..(sku-5),
   tip=(preview.issue or spec(preview))..". "..(d.bay1000 and "Parcel" or "Rack").."   /   "..family..". "..(cam and "Fit after removing gears and lifters." or "Order twice for a matched pair."),
   price=cam and camPrice(b) or headPrice(b),action=d.bay1000 and "Order" or "Order to rack"}
 end
 order(true);order(false)
 local p=M.report(d)
 rows[12]={name="Installed hardware",mesh="longblock",spec=p.ready and spec(p) or "Finish the engine first",tip=p.issue or p.camName.."   /   "..p.headName,action="Refresh"}
 for j,c in ipairs(cards) do
  local draft=build(c[3],1)
  rows[j+12]={name=c[1],spec=label(draft).."   /   "..label(copy(draft,7,9)),
   mesh="camshaft"..camSku(draft),tip=c[2].." Loads a draft only. Order one cam and two heads separately.",action="Load draft"}
 end
 local b=d.performance and d.performance.roots
 if b and shadetree_performance then
  local perf=shadetree_performance
  local est=perf.rootEstimate(d,4500)
  local n=b.size==0 and b.staged or b.size
  rows[17]={name="Roots drive",mesh="r6Case"..n,action="Refresh",
   spec=est and fmt("4,500 rpm   /   %.1f psi   /   %.0f°F IAT",est.psi,est.iat*1.8+32) or "Complete blower drive for projection",
   tip=est and fmt("%.0f rotor rpm. %.1f hp drive loss. %.0f%% slip. %.0f%% belt left.",est.rpm,est.shaftHP,est.slip*100,100-b.wear)
    or "4V intake, blower manifold, case, drive pulleys, idler, belt, adapter, twin carbs and fuel block."}
  if est then
   rows[18]={name="Charge margin",mesh="r6Rail",action="Refresh",
    spec=fmt("%.3f lambda   /   %.0f%% knock risk",est.lambda,100*est.knock),
    tip="Bench fuel pressure. Watch the gauge under load. Check timing, octane and fuel flow if you hear pinging."}
  end
 end
 return rows
end
function M.change(d,i,delta)
 if type(i)~="number" then return false,"Choose an item" end
 local preset=cards[i-12]
 if preset and delta==1 then
  d.special=build(preset[3],1)
  return true,preset[1].." drafted / review the specifications before ordering"
 end
 local b=copy(d.special,1,9)
 local f=fields[i]
 if f and (delta==1 or delta==-1 or delta==0) then
  local k=f[1]
  local n=delta==0 and f[3] or b[k]+delta*f[6]
  if n<f[4] or n>f[5] then return false,"Adjustment limit" end
  b[k]=n;d.special=b
  return true,"Specification saved"
 end
 if i==12 or (i==17 or i==18) and d.performance and d.performance.roots then return true,"Readings refreshed" end
 if delta~=1 or i~=10 and i~=11 then return false,"Choose a part" end
 local cam=i==10
 local sku=cam and camSku(b) or headSku(b)
 if d.bay1000 then
  local carry=shadetree_carry1000
  if not (carry and carry.ship090) then return false,"Open the workshop first" end
  local u={at="rack",sku=sku,blueprint=cam and copy(b,1,6) or copy(b,7,9)}
  local account=shadetree_business.ensure(d)
  local price=cam and camPrice(b) or headPrice(b)
  if account.economy and account.cash<price then return false,"Insufficient cash" end
  local ok,msg=carry.ship090(d,label(u.blueprint),{{k=cam and "cam" or "head",sku=sku,order={i=1,u=u}}})
  if ok then shadetree_business.post700(d,account,label(u.blueprint),-price) end
  return ok,msg
 end
 local ok,msg=shadetree_shop.buy(d,sku,true)
 if not ok then return false,msg end
 local t=d.top
 local u=t.orders[#t.orders]
 u.blueprint=cam and copy(b,1,6) or copy(b,7,9)
 u.slot=t.stock[sku]
 return true,msg.." / "..label(u.blueprint).." / FIFO "..u.slot
end
return M
