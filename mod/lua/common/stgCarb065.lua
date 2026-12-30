-- Rebuildable metering circuits. A removed bowl carries its float, pump and
-- sediment. Size is tuned for a matched pair. Each threaded jet can
-- be removed, clogged and cleaned independently, including the secondary pair.
local C={}
local names={bowl="Fuel bowl",jets="Main jet pair",seal="Bowl gasket",pump="Accelerator pump diaphragm",valve="Power valve",float="Brass float"}
local function model(kind,w,colour,single)
 local dirty=(w or 0)>28
 if kind=="jets" and single then return dirty and "cb065Clog" or "cb065Jet" end
 return "cb065"..({bowl=colour=="carb" and "Bowl" or "Bright",jets=dirty and "Blocked" or "Jets",pump=dirty and "Crack" or "Pump",
  valve=dirty and "Split" or "Valve",seal=dirty and "Torn" or "Seal",float="Float"})[kind]
end
local function body(d)
 if not d.loc or shadetree_efi120 and shadetree_efi120.installed(d) then return end
 return shadetree_assembly.installed(d)
end
local function new()
 return {bowl1=0,bowl2=0,turn1="3333",turn2="3333",float1=0,float2=0,seal1=0,seal2=0,jets1=0,jets2=0,valve1=0,pump1=0}
end
-- In 0.70 one worn jet was drawn beside its healthy mate in a shared mesh.
-- Preserve that exact distribution for an intact pair and both empty holes
-- for a pair already on a bench. Old loose pairs stay paired until fitted.
local function mate(h,i)
 local w=h["mate"..i]
 if w==nil then
  if h["jets"..i]==false then return false end
  return 0
 end
 return w
end
local function jetkey(i,j) return (j==2 and "mate" or "jets")..i end
local function level(h,i,j)
 local v=h["thread"..i..j]
 return v==nil and 2 or v
end
local function get(d,k,write)
 if not k then return end
 if write then
  d.carb065=d.carb065 or {}
  d.carb065[k]=d.carb065[k] or new()
  local h=d.carb065[k]
  for i=1,2 do h["mate"..i]=mate(h,i) end
 end
 return d.carb065 and d.carb065[k]
end
local function wear(w) return type(w)=="number" and w>=0 and w<=100 end
-- Loose pieces retain the same tag across extraction, cleaning, assembly
-- and later removal. Old assemblies acquire tags on first extraction.
-- Preserve what was paid for each installed part, never the price of
-- a second kit. A receipt moves with a piece until its customer leaves.
local receiptCap={jets=4,mate=4,float=11,pump=12,valve=16,seal=4}
local function validReceipt(k,v)
 local cap=receiptCap[k]
 return cap and type(v)=="number" and v%1==0 and v>0 and v<=cap
end
function C.receipts093(h)
 local total=0
 for key,price in pairs(h or {}) do
  local slot=type(key)=="string" and key:match("^paid093_(.+)$")
  if slot and h[slot] and h["shop090_"..slot] and validReceipt(slot:gsub("%d$",""),price) then
   total=total+price
  end
 end
 return total
end
local function validTags(x)
 for k,v in pairs(x) do
  local receipt=type(k)=="string" and k:match("^paid093_(.+)$")
  if receipt and (not x[receipt] or not validReceipt(receipt:gsub("%d$",""),v)) then return false end
  if type(k)=="string" and k:match("^shop090_") and v~=true then return false end
  if type(k)=="string" and k:match("^tag090_") and (type(v)~="string" or #v==0 or #v>=70) then return false end
 end
 return true
end
function C.valid(d)
 if d.cbSeq065~=nil and (type(d.cbSeq065)~="number" or d.cbSeq065<0 or d.cbSeq065%1~=0) then return false end
 if d.carb065==nil then return true end
 if type(d.carb065)~="table" then return false end
 for k,h in pairs(d.carb065) do
  if (k~="carb" and k~="sport" and k~="quad") or type(h)~="table" then return false end
  if not validTags(h) then return false end
  if h.bodyWear080~=nil and not wear(h.bodyWear080) then return false end
  if h.valveThread~=nil and (not wear(h.valveThread) or h.valveThread>3 or h.valveThread%1~=0) then return false end
  for i=1,2 do
   local w=mate(h,i)
   if w~=false and not wear(w) then return false end
   for j=1,2 do
    local depth=level(h,i,j)
    if depth~=0 and depth~=1 and depth~=2 then return false end
   end
  end
  for key,x in pairs(new()) do
   local val=h[key]
   if type(x)=="string" then
    if type(val)~="string" or not val:match("^[0123][0123][0123][0123]$") then return false end
   elseif val~=false and not wear(val) then return false end
  end
 end
 return true
end
-- The speed shop offers one of each 4V main body. Only the fitted body
-- uses d.carb065.quad. A shelf entry is its own metering assembly, with
-- wear, missing parts and thread engagement retained until the next swap.
function C.validRack(p)
 if p.carbRack080==nil then return true end
 if type(p.carbRack080)~="table" then return false end
 for key,h in pairs(p.carbRack080) do
  if type(key)~="string" or not key:match("^carb[1-4]$") or key=="carb"..p.fitted.carb
   or key~="carb1" and p.owned[key]~=true or not C.valid({carb065={quad=h}}) then return false end
 end
 return true
end
function C.shelveBody(p,key,w)
 local h=new()
 -- The Pick-n-Pull probe and symptoms use the same condition bands.
 -- Dirt is reversible. Existing wear in the casting survives cleaning.
 h.bodyWear080=w
 h.bowl1,h.bowl2=w>40 and w or w>20 and w*.55 or w*.35,w*.34
 h.pump1=w>60 and w or w*.37
 h.mate1,h.jets1=0,0
 if w>40 then
  h[w%2==0 and "jets1" or "mate1"]=w
 end
 p.carbRack080=p.carbRack080 or {}
 p.carbRack080[key]=h
end
local function copyBody(h)
 if not h then return end
 local v={}
 for k,w in pairs(h) do v[k]=w end
 return v
end
function C.swapBody(d,p)
 local old,incoming="carb"..p.fitted.carb,"carb"..p.stage.carb
 local shelf=p.carbRack080 or {}
 local before=d.carb065 and d.carb065.quad
 local after=shelf[incoming]
 if not before and not after then return end
 shelf[old],shelf[incoming]=before,nil
 p.carbRack080=next(shelf) and shelf or nil
 d.carb065=d.carb065 or {}
 d.carb065.quad=after
 -- If the player put the carb down first, fit() will restore its loose
 -- snapshot. Only update the active carrier. Other loose carbs are spares.
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do
  if o.source=="quad" and o.info then o.info.cb065=copyBody(after) end
 end
end
local function bodyWear(d,k,h)
 return h.bodyWear080 or (100-(d.owned and d.owned[k] and d.owned[k].condition or 100))
end
function C.validItem(o)
 local r=o.cb065
 if not r then return true end
 return type(r)=="table" and validTags(r)
  and (r.owner090==nil or type(r.owner090)=="number" and r.owner090>=1 and r.owner090%1==0)
  and (r.paid093==nil or not r.owner090 and validReceipt(r.kind,r.paid093))
  and names[r.kind] and wear(r.w) and type(r.tag)=="string" and #r.tag<70
  and (r.single==nil or r.single==true and r.kind=="jets")
  and (r.rinsed==nil or r.rinsed==true and (r.kind=="jets" or r.kind=="bowl"))
  and o.model==model(r.kind,r.w,r.colour,r.single) and (r.kind~="bowl" or
  (r.side==1 or r.side==2) and (r.float==false or wear(r.float)) and (r.pump==false or wear(r.pump)))
end
local faultIds={"jets1","pump1","valve1","seal1"}
-- Uninitialized fitted circuits have factory defaults. Inspecting them must not create save state.
function C.inspect151(d,write)
 local k=body(d)
 if k then return k,get(d,k,write) or new() end
end
function C.read(d,s)
 local h=get(d,body(d))
 if h and s==117 then return math.max(h.jets1 or 0,mate(h,1) or 0) end
 return h and h[faultIds[s-116]] or 0
end
function C.seed(d,s,w)
 local k=body(d)
 if not k then return end
 local h=get(d,k,true)
 h[faultIds[s-116]]=w
 if s==117 then
  h.bowl1=w
  -- Vary the failing bore while leaving the other a useful reference.
  if (d.serial or 0)%2==0 then h.jets1,h.mate1=0,w else h.mate1=0 end
 end
end
-- Mileage only advances with the fitted carb. A tired casting and long
-- service intervals age the flexible parts first. Distances are game balance:
-- a pump lasts about 50 km of driving, a power valve about twice that.
function C.age(d,step)
 local k=body(d)
 if not k then return end
 local h=get(d,k,true)
 local rate=step*(1+bodyWear(d,k,h)*.013)
 if h.pump1 then h.pump1=math.min(100,h.pump1+rate/1700) end
 if h.seal1 then h.seal1=math.min(100,h.seal1+rate/2750) end
 if h.valve1 then h.valve1=math.min(100,h.valve1+rate/3400) end
 for i=1,k=="quad" and 2 or 1 do
  local dirt="bowl"..i
  if h[dirt] then
   local dose=i==1 and rate or rate*.55
   h[dirt]=math.min(100,h[dirt]+dose/2450)
   for j=1,2 do
    local key=jetkey(i,j)
    local exposed=(d.serial or 0)%2==j%2
    if h[key] then h[key]=math.min(100,h[key]+dose*(exposed and 1 or .56)/(h[dirt]>28 and 1200 or 2500)) end
   end
  end
 end
end
local function flow(h,i)
 if not h then return 1 end
 local obstruction=0
 for j=1,2 do
  if (h[jetkey(i,j)] or 0)>28 then obstruction=obstruction+1 end
 end
 return 1-.25*obstruction
end
function C.flow(d,i) return flow(get(d,body(d)),i) end
-- A lean main circuit can coexist with a rich idle or a flat pump shot.
-- Keep the old dominant symptom only for callers that need one label.
function C.symptoms(d)
 local k=body(d)
 local h=get(d,k) or {}
 local p,s=flow(h,1),k=="quad" and flow(h,2) or 1
 return {starved=p<1 or s<1,primary=p,secondary=s,pump=(h.pump1 or 0)>28,
  valve=(h.valve1 or 0)>28,seep=(h.seal1 or 0)>28}
end
function C.symptom(d)
 local x=C.symptoms(d)
 if x.starved then return "starved" end
 if x.pump then return "pump" end
 if x.valve then return "valve" end
 if x.seep then return "seep" end
end
function C.fault(d)
 local k=body(d)
 local h=get(d,k)
 if not h then return end
 for i=1,k=="quad" and 2 or 1 do
  local prefix=i==1 and "Primary" or "Secondary"
  if not h["bowl"..i] then return prefix.." fuel bowl removed" end
  if not h["seal"..i] then return prefix.." bowl gasket missing" end
  if not h["float"..i] then return prefix.." float missing" end
  if h["turn"..i]~="3333" then return prefix.." fuel bowl bolts loose" end
  if not h["jets"..i] or not mate(h,i) then return prefix.." jet missing" end
  if level(h,i,1)<2 or level(h,i,2)<2 then return prefix.." jet loose" end
 end
 if not h.valve1 then return "Power valve missing" end
 if (h.valveThread or 3)<3 then return "Power valve loose" end
 if not h.pump1 then return "Pump diaphragm missing" end
end
local catalogue={
 {"Carburetor rebuild kit",38,"Float, power valve, pump diaphragm and two bowl gaskets.",{"float","valve","pump","seal","seal"}},
 {"Bowl gasket",4,"Check for a break in the blue perimeter seal.",{"seal"}},
 {"Accelerator pump diaphragm",12,"Set the front bowl down. Inspect the pump at the bottom edge.",{"pump"}},
 {"Power valve",16,"Behind the front bowl, above the two jets.",{"valve"}},
 {"Brass float",11,"Clip into the removed bowl.",{"float"}},
 {"Main jets (pair)",8,"Two loose brass jets. Clean or replace one at a time. Tune carb selects size.",{"jets","jets"}},
}
function C.rows()
 local a={}
 for i,x in ipairs(catalogue) do a[i]={name=x[1],price=x[2],tip=x[3],action="Order",spec="Carburetor service   /   2V and 4V",mesh=model(x[4][1])} end
 return a
end
local function item(d,kind,w)
 local single=kind=="jets" and true or nil
 local v=shadetree_bay1000.item120(model(kind,w,nil,single),single and "Main jet" or names[kind])
 d.cbSeq065=(d.cbSeq065 or 0)+1
 v.cb065={kind=kind,w=w,single=single,tag="CB"..(d.serial or 0).."-"..d.cbSeq065}
 return v
end
function C.buy(d,i)
 local a=catalogue[i]
 if not a or not d.business or not shadetree_delivery170 then return false,"Select carb parts" end
 local b=d.business
 if b.economy and b.cash<a[2] then return false,"Not enough cash" end
 local box
 for n,k in ipairs(a[4]) do
  local v=item(d,k,0)
  if b.economy then
   -- Kit discount distributed over float, valve, pump and two seals.
   v.cb065.paid093=i==1 and ({9,13,10,3,3})[n] or a[2]/#a[4]
  end
  if not box then box=shadetree_delivery170.ship(d,v);box.title=a[1]
  else box.pieces[#box.pieces+1]={item=v,label=v.label,model=v.model} end
 end
 if b.economy then shadetree_business.post700(d,b,a[1],-a[2]) end
 return true,"ST-"..box.id.."   /   See Coming to you on the laptop"
end
local function release(S,o)
 local B=shadetree_bay1000
 local b=B.bag120(S.data)
 if not B.recover120(b,o) then return false,"Clear some shelf space first" end
 local id=B.key170(b)
 b.items[id]=o
 S.grip10=id
 return true,o.label.."   /   In hand"
end
local function changed(S)
 S.visualChange,S.dirtyBench1000,S.wake10=true,true,true
 if shadetree_sound500 then shadetree_sound500.play("socket") end
end
local function consume(S)
 S.data.bay1000.items[S.grip10]=nil;S.grip10=nil
end
-- Work in the washer itself. The left spout softens gum. A short air
-- pass over the right grate clears it. The part stays in the player's hand.
local function station(S)
 local p=S.loft130 and vec3(-6.22,7.48,.915) or vec3(-7.8,-6,.915)
 local q=S.loft130 and quatFromEuler(0,0,math.pi*.5)*S.rot or S.rot
 -- Use the same baked 90-degree rotation as wash170 so the nozzle lands
 -- at the grate, independent of torque quaternion convention.
 local base=S.centre+S.rot*p
 local flow=base+S.rot*(S.loft130 and vec3(0,.1,.102) or vec3(-.1,0,.102))
 local grate=base+S.rot*(S.loft130 and vec3(.036,-.199,0) or vec3(.199,.036,0))
 return flow,grate,q
end
local function tip(S,eye,f)
 local flow,grate=station(S)
 local air=grate+vec3(0,0,.091)
 local function miss(p)
  local v=p-eye;local along=v:dot(f)
  if along<.04 or along>2.15 then return 9 end
  return (v-f*along):length()
 end
 local a,b=miss(flow),miss(air)
 if math.min(a,b)>.145 then return end
 if b<a then return "air",air end
 return "wash",flow
end
function C.wash(S,v,apply,eye,f)
 local r=v.cb065
 if r.kind~="bowl" and r.kind~="jets" then
  if apply then return false,"Keep seals and diaphragms out of solvent" end
  return "Parts washer","Wash loose bowls and jets here"
 end
 local mode=eye and tip(S,eye,f)
 local bowl=r.kind=="bowl"
 local warning
 if not mode then
  warning=r.rinsed and "Use the red air nozzle" or "Use the curved silver spout"
 elseif mode=="wash" and bowl and (r.pump or r.float) then
  warning=r.pump and "Lift the diaphragm off the loose bowl first" or "Lift the float off the loose bowl first"
 elseif mode=="wash" and r.rinsed then
  warning="Use the red air nozzle"
 elseif mode=="air" and not r.rinsed then
  warning="Rinse under the curved spout first"
 end
 if not apply then return v.label,warning or (mode=="wash" and "E   Rinse in cleaner" or "E   Blow out the passages") end
 if warning then return false,warning end
 S.cbMist080={mode=mode,t=os.clock()}
 if shadetree_audio700 then shadetree_audio700.play("wash",mode=="air" and .22 or .4) end
 if mode=="wash" then
  r.rinsed=true;S.visualChange=true
  return true,"Use the red air nozzle"
 end
 r.rinsed=nil;r.w=0;v.model=model(r.kind,0,r.colour,r.single)
 S.visualChange=true
 return true,bowl and "Check the corners for grit" or "Hold the bore up to light"
end
local function count(s,n)
 local _,v=s:gsub(n,"")
 return 4-v
end
function C.use(S,t,delta,o)
 local d,k=S.data,body(S.data)
 local i,kind=t.i,t.kind
 local r=o and o.cb065
 if o and (not r or r.kind~=kind or not C.validItem(o)) then return false,"Aim at the matching seat" end
 local owner=d.bayTicket090
 local repair=shadetree_parts and shadetree_parts.repair510
 if not owner and not S.cbVehicle and repair and repair.ticket090 and repair.ticket090(d,d.serial) then owner=2147483648+d.serial end
 if t.loose then owner=t.loose.cb065.owner090 end
 if r and r.owner090 and r.owner090~=owner then return false,"This part belongs to the customer car" end
 if t.loose then
  if delta~=0 then return false,"E   Lift from bowl" end
  local x=t.loose.cb065
  if r then
   if x[kind] then return false,names[kind].." already installed" end
   x.rinsed=nil
   x["tag090_"..kind],x["shop090_"..kind]=r.tag,owner and not r.owner090 or nil
   x["paid093_"..kind]=r.paid093
   x[kind]=r.w;consume(S)
  else
   if not x[kind] then return false,"Fit "..names[kind] end
   local v=item(d,kind,x[kind])
   v.cb065.tag=x["tag090_"..kind] or v.cb065.tag
   if not x["shop090_"..kind] then v.cb065.owner090=owner end
   local ok,msg=release(S,v)
   if not ok then return false,msg end
   v.cb065.paid093,x["paid093_"..kind]=x["paid093_"..kind],nil
   x["tag090_"..kind],x["shop090_"..kind]=nil,nil
   x[kind]=false
  end
  changed(S)
  return true,names[kind]..(r and " seated" or " removed")
 end
 if not k then return false,"Fit the carburetor first" end
 local h=get(d,k,true)
 local key=kind..i
 if kind=="calibrate" then
  if h["bowl"..i] or not h["jets"..i] or not mate(h,i) then return false,"Seat the pair first" end
  if delta==0 then return false,"Screwdriver and wheel   /   Jet size" end
  if S.bare10 or shadetree_tools1000.current(d).tool~="flat" then return false,"Use the screwdriver" end
  local ok,msg=shadetree_metering900.act(d,"jets"..i,delta)
  if ok then changed(S) end
  return ok,msg
 end
 local bowl,turn="bowl"..i,"turn"..i
 if kind=="bolt" then
  if delta==0 then return false,"Scroll on the bolt" end
  if S.bare10 then return false,"Tab   Choose a wrench" end
  local level=tonumber(h[turn]:sub(t.j,t.j))
  local id="bowl"..i.."_"..t.j
  local ok,msg,step=shadetree_tools1000.check(d,"carb065",id,delta,level,S.inspect105)
  if ok then
   h[turn]=h[turn]:sub(1,t.j-1)..(level+step)..h[turn]:sub(t.j+1)
   S.stroke106={age=0,delta=delta,kind="carb065",id=id}
   changed(S)
  end
  return ok,msg
 end
 if kind=="valve" and not h[bowl] then
  if h.valve1 then
   if delta==0 then
    if (h.valveThread or 3)>0 then return false,"Loosen the power valve   /   1 in combination wrench" end
   else
    if S.bare10 then return false,"Tab   Choose a wrench" end
    local n=h.valveThread or 3
    local ok,msg,step=shadetree_tools1000.check(d,"carb065","valve",delta,n,S.inspect105)
    if ok then
     h.valveThread=n+step
     S.stroke106={age=0,delta=delta,kind="carb065",id="valve"}
     changed(S)
    end
    return ok,msg
   end
  elseif r and delta==0 then h.valveThread=0 end
 end
 if kind=="jets" then
  if h[bowl] then return false,"Remove the bowl first" end
  local j=t.j or 1
  key=jetkey(i,j)
  local threads="thread"..i..j
  if delta~=0 then
   if not h[key] then return false,"Empty jet well" end
   if S.bare10 or shadetree_tools1000.current(d).tool~="flat" then return false,"Tab   Choose screwdriver" end
   local step=level(h,i,j)+delta
   if step<0 then return false,"Lift the loose jet with E" end
   if step>2 then return false,"Jet seated" end
   h[threads]=step;changed(S)
   return true,step==2 and "Jet seated" or step==1 and "Threads engaged" or "E   Lift main jet"
  end
  if r then
   if not r.single then
    if h["jets"..i] or h["mate"..i] then return false,"This old pair needs both seats free" end
    h["shop090_jets"..i],h["shop090_mate"..i]=owner and not r.owner090 or nil,owner and not r.owner090 or nil
    h["tag090_jets"..i]=r.tag
    h["jets"..i],h["mate"..i]=r.w,0
    h["thread"..i.."1"],h["thread"..i.."2"]=0,0
   else
    if h[key] then return false,"Aim at the empty well" end
    h["tag090_"..key],h["shop090_"..key]=r.tag,owner and not r.owner090 or nil
    h["paid093_"..key]=r.paid093
    h[key]=r.w;h[threads]=0
   end
   consume(S);changed(S)
   return true,"Screwdriver   /   Scroll up to seat"
  end
  if not h[key] then return false,"Bring a main jet" end
  if level(h,i,j)~=0 then return false,"Screwdriver   /   Scroll down to loosen" end
 end
 if delta~=0 then return false,"Press E on the part" end
 if kind~="bowl" and h[bowl] then return false,"Remove the fuel bowl" end
 if r then
  if h[key] then return false,names[kind].." already installed" end
  if kind=="bowl" then
   if r.side~=i then return false,"Bring the "..(i==1 and "front" or "rear").." bowl" end
   if not r.float then return false,"Refit the float in the loose bowl" end
   if i==1 and not r.pump then return false,"Refit the pump diaphragm on the loose bowl" end
   if not h["seal"..i] then return false,"Seat the bowl gasket first" end
   h["shop090_float"..i]=owner and (not r.owner090 or r.shop090_float) or nil
   if i==1 then h.shop090_pump1=owner and (not r.owner090 or r.shop090_pump) or nil end
   h["paid093_float"..i]=r.paid093_float
   if i==1 then h.paid093_pump1=r.paid093_pump end
   h["float"..i],h["tag090_float"..i]=r.float,r.tag090_float
   if i==1 then h.pump1,h.tag090_pump1=r.pump,r.tag090_pump end
   h[turn]="0000"
   if r.w>28 then
    local bore=(d.serial or 0)%2==0 and "mate"..i or "jets"..i
    if h[bore] then h[bore]=math.max(h[bore],r.w) end
   end
  end
  h["tag090_"..key],h["shop090_"..key]=r.tag,owner and not r.owner090 or nil
  h["paid093_"..key]=r.paid093
  h[key]=r.w;consume(S);changed(S)
  return true,names[kind]..(kind=="bowl" and " seated   /   Secure four bolts" or " fitted")
 end
 if not h[key] then return false,"Empty seat   /   "..names[kind] end
 if kind=="bowl" and i==1 and d.links and d.links.fuel and not r then
  return false,"Release the fuel union   /   5/8 in"
 end
 if kind=="bowl" and h[turn]~="0000" then return false,"Loosen remaining bowl bolts   /   "..count(h[turn],"0") end
 local v=item(d,kind,h[key])
 v.cb065.tag=h["tag090_"..key] or v.cb065.tag
 if not h["shop090_"..key] then v.cb065.owner090=owner end
 if kind=="bowl" then
  local a=v.cb065
  a.paid093_float,a.paid093_pump=h["paid093_float"..i],i==1 and h.paid093_pump1 or nil
  a.shop090_float,a.shop090_pump=h["shop090_float"..i],i==1 and h.shop090_pump1 or nil
  a.tag090_float,a.tag090_pump=h["tag090_float"..i],i==1 and h.tag090_pump1 or nil
  a.side,a.colour,a.float,a.pump=i,k,h["float"..i],i==1 and h.pump1 or false
  v.label=i==1 and "Primary fuel bowl" or "Secondary fuel bowl"
  v.model=model(kind,a.w,k)
  a.used=bodyWear(d,k,h)>15 or (h.pump1 or 0)>8 or (h.seal1 or 0)>8 or nil
  v.h=.073
 end
 local ok,msg=release(S,v)
 if not ok then return false,msg end
 if kind=="bowl" then
  h["paid093_float"..i]=nil
  if i==1 then h.paid093_pump1=nil end
  h["shop090_float"..i]=nil
  if i==1 then h.shop090_pump1=nil end
  h["float"..i],h["tag090_float"..i]=false,nil
  if i==1 then h.pump1,h.tag090_pump1=false,nil end
  if not S.cbVehicle and shadetree_firstfire270 then shadetree_firstfire270.drain(d) end
 end
 v.cb065.paid093,h["paid093_"..key]=h["paid093_"..key],nil
 h[key],h["tag090_"..key],h["shop090_"..key]=false,nil,nil;changed(S)
 return true,msg
end
-- Installed and loose bowls use one set of centres. The rim rests face up
-- when placed on a bench. The pump cassette hangs below the primary bowl.
local function link(p,q,x,y,z) return p+q*vec3(x,y,z) end
local function internals(r,p,q,draw)
 if r.used then draw("used","cb065Used",p,q) end
 local float=link(p,q,0,0,.018)
 local pump=link(p,q,-.029,-.042,.024)
 if r.float then draw("float","cb065Float",float,q) end
 if r.pump then draw("pump",model("pump",r.pump),pump,q) end
 if r.w>8 then draw("dirt",r.w>28 and not r.rinsed and "cb065Dirt" or "cb065Film",link(p,q,0,0,.007),q) end
 return link(float,q,0,0,.016),link(pump,q,0,0,.009)
end
local function fastener(p,q,x,y,level)
 return link(p,q,x,y,-.003-(3-level)*.003)
end
local function boltFrame(q,level)
 return quatFromEuler(math.pi,0,level*1.57)*q
end
local function corners(j)
 return j%2==1 and -.054 or .054,j>2 and -.020 or .020
end
function C.loose(S,id,o,p,q,show,wear)
 local r=o.cb065
 if S.grip10==id and S.inspect105 and r.single then
  -- Inspection-only 4.2x optical view. Face the light straight through
  -- the actual bore. Looking off-axis otherwise hides a good orifice.
  local f=core_camera.getForward()
  local right=f:cross(vec3(0,0,1))
  right=right:length()<.001 and vec3(1,0,0) or right:normalized()
  local axis=f*(-1)
  local rot=quatFromEuler(0,0,o.yaw or 0)*quatFromDir(axis:cross(right),axis)
  local lens=core_camera.getFovDeg and core_camera.getFovDeg() or 55
  local dist=.20*math.max(1,math.tan(math.rad(21))/math.tan(math.rad(math.max(18,lens)*.5)))
  local m=r.w>28 and "cb065LoupeClog" or "cb065LoupeJet"
  show("carbLoupe"..id..m,m,core_camera.getPosition()+f*dist,rot)
  return true
 end
 if S.grip10==id and not S.inspect105 and (r.kind=="bowl" or r.kind=="jets") then
  local mode,pt=tip(S,core_camera.getPosition(),core_camera.getForward())
  if mode then p=pt-vec3(0,0,r.kind=="bowl" and .045 or .010) end
 end
 if S.grip10==id and S.inspect105 and wear then
  local pos,rot=wear.inspect(S,o,r.kind=="bowl" and "cbBowl" or r.kind=="seal" and "cbSeal" or "cbPart",o.yaw)
  if pos then p,q=pos,rot end
 end
 local function draw(k,m,x,y) show("carbLoose"..id..k..m,m,x,y) end
 draw("body",o.model,p,q)
 if r.rinsed and r.kind=="jets" and r.single then
  draw("film","cb065Wet",link(p,q,0,0,.0133),q)
 end
 if r.kind=="bowl" then
  internals(r,p,q,draw)
  for j=1,4 do
   local x,y=corners(j)
   draw("bolt"..j,"cb065Screw",fastener(p,q,x,y,0),boltFrame(q,0))
  end
 end
 return true
end
local function frame(S,k,i)
 local q=S.axis180 or S.engineFrame180 or S.rot
 local s=i==1 and 1 or -1
 local p=link(S.pos[k],q,0,S.twin900 and .139 or 0,.050*(S.stack800 or 1))
 if i==2 then q=quatFromEuler(0,0,math.pi)*q end
 local y=k=="quad" and .074 or .064
 return link(p,q,0,y,0),q
end
local function bowlFrame(p,q)
 return link(p,q,0,.051,0),quatFromEuler(-math.pi*.5,0,0)*q
end
function C.render(S,k,q,spawn,move,hidden)
 local old=S.cbDraw065 or {}
 local used={}
 local d=S.data
 if S.centre and S.rot then
  local flow,grate,rot=station(S)
  if not S.objects.cbAir080 then spawn("cbAir080","cb065Air",true) end
  if S.objects.cbAir080 then move("cbAir080",grate,rot) end
  local mist=S.cbMist080
  if mist and os.clock()-mist.t>.57 then S.cbMist080=nil;mist=nil end
  if mist and not S.objects.cbMist080 then spawn("cbMist080","cb065Mist",true) end
  if S.objects.cbMist080 then
   local pos=mist and (mist.mode=="air" and grate+vec3(0,0,.115) or flow+vec3(0,0,.031))
   move("cbMist080",pos or hidden,mist and quatFromEuler(0,0,os.clock()*36) or rot)
  end
 end
 local m=k and d.meter900 and d.meter900[k]
 local state=get(d,k)
 local leaking=state and ((state.seal1 or 0)>28 or (k=="quad" and (state.seal2 or 0)>28))
 if k and S.rear1000 and not (m and next(m)) and body(d)==k and
    (leaking or shadetree_assembly.top(d)<=1 or C.fault(d)) and S.pos[k] then
  local h=state or new()
  local i=0
  local function draw(a,model,p,r,scale)
   local id="cbService"..i..a..model
   if S.looseShow090 then S.looseShow090(id,model,p,r);return end
   if not S.objects[id] then spawn(id,model,true) end
   move(id,p,r,scale);used[id]=true
   -- On a stock Barstow the body is compressed in Z for hood clearance.
   -- Bowl meshes turn a quarter turn into position, so their local Y
   -- follows the body's Z. Keep bolt diameters and threads full size.
   if i>0 and not a:match("^bolt") and scenetree then
    local factor=S.stack800 or 1
    local scales=S.cbScale065 or {};S.cbScale065=scales
    if scales[id]~=factor then
     local obj=scenetree.findObjectById(S.objects[id])
     if obj and obj.setScale then obj:setScale(vec3(1,factor,1));scales[id]=factor end
    end
   end
  end
  move(k,hidden,q,S.stack800)
  if S.twin900 then draw("pair","quad",link(S.pos[k],q,0,-.139,0),q,S.stack800) end
  draw("body",k.."Meter900",link(S.pos[k],q,0,S.twin900 and .139 or 0,0),q,S.stack800)
  for side=1,k=="quad" and 2 or 1 do
   i=side
   local p,r=frame(S,k,i)
   local z=S.stack800 or 1
   local plate=quatFromEuler(math.pi*.5,0,0)*r
   local w=h["seal"..i]
   if w then draw("g",model("seal",w),link(p,r,0,.002,0),quatFromEuler(-math.pi*.5,0,0)*r) end
   if not h["bowl"..i] then
    draw("face",k=="carb" and "cb065Plate" or "cb065PlateBright",p,plate)
    for j=1,2 do
     local wear=j==1 and h["jets"..i] or j==2 and mate(h,i)
     if wear then
      local depth=level(h,i,j)
      local rot=quatFromEuler(0,0,(2-depth)*1.15)*plate
      draw("jet"..j,model("jets",wear,nil,true),link(p,r,j==1 and -.022 or .022,-.005+(2-depth)*.0035,-.013*z),rot)
     end
    end
    if i==1 and h.valve1 then
     local n=3-(h.valveThread or 3)
     draw("pv",model("valve",h.valve1),link(p,r,0,-.011+.0027*n,.006*z),quatFromEuler(0,0,n*.83)*plate)
    end
   end
   if h["bowl"..i] then
    local b,t=bowlFrame(p,r)
    draw("b",model("bowl",0,k),b,t)
    if bodyWear(d,k,h)>15 or (h.pump1 or 0)>8 or (h["seal"..i] or 0)>8 then
     draw("used","cb065Used",b,t)
    end
    if w and w>28 then draw("seep","cb065Seep",b,t) end
    if i==1 and h.pump1 then draw("pump",model("pump",h.pump1),link(b,t,-.029,-.042*z,.024),t) end
    for j=1,4 do
     local x,y=corners(j)
     local level=tonumber(h["turn"..i]:sub(j,j))
     draw("bolt"..j,"cb065Screw",fastener(b,t,x,y*z,level),boltFrame(t,level))
    end
   end
  end
 end
 for id in pairs(old) do if not used[id] and S.objects[id] then move(id,hidden,q) end end
 S.cbDraw065=used
end
-- Reuse the same open casting for a removed customer carburetor. A missing
-- bowl must stay missing in hand and on a bench, including after a reload.
function C.looseBody090(id,o,p,q,show)
 local h=o.info and o.info.cb065
 if not h or o.model~="carb" then return end
 local view={data={loc={carb=0},carb065={carb=h}},rear1000=true,pos={carb=p},rot=q}
 view.looseShow090=function(key,m,x,r) show("cbLooseBody090_"..id.."_"..key,m,x,r) end
 C.render(view,"carb",q,nil,function() end)
 return true
end
local function target(S,eye,f,r)
 local d=S.data
 local k=body(d)
 local best,hit=9
 local function add(p,radius,i,kind,j,o,bonus)
  if r and r.kind~=kind then return end
  local v=p-eye;local t=v:dot(f)
  if t<.025 or t>1.95 then return end
  local miss=(v-f*t):length()
  local score=miss+.008*t+(bonus or 0)
  if miss<radius and score<best and (not castRayStatic or castRayStatic(eye,f,t)+.035>=t) then
   best=score;hit={i=i,kind=kind,j=j,loose=o}
  end
 end
 if not S.cbVehicle and (not r or r.kind=="float" or r.kind=="pump") then
  for id,o in pairs(d.bay1000.items) do
   local a=o.cb065
   if id~=S.grip10 and a and a.kind=="bowl" and o.sleep and not o.haul390 then
    local q=quatFromEuler(0,0,o.yaw)*S.rot
    local g=shadetree_bounds1000[o.model]
    local p=link(S.centre,S.rot,o.x,o.y,o.z)-q*vec3(g.x,g.y,g.z)
    if eye.z>p.z+.04 then
     local float,pump=internals(a,p,q,function() end)
     if r and not a.float or not r and a.float then add(float,r and .045 or .020,a.side,"float",nil,o) end
     if a.side==1 and (r and not a.pump or not r and a.pump) then add(pump,r and .035 or .018,a.side,"pump",nil,o) end
    end
   end
  end
 end
 if k and S.pos and S.pos[k] and S.cbDraw065 and next(S.cbDraw065) and S.hood180~="closed" and shadetree_assembly.top(d)<=1 then
  local h=get(d,k) or new()
  for i=1,k=="quad" and 2 or 1 do
   local p,q=frame(S,k,i)
   local z=S.stack800 or 1
   if (eye-p):dot(q*vec3(0,1,0))>-.024 then
    if h["bowl"..i] then
     local b,t=bowlFrame(p,q)
     if not r then
      for j=1,4 do
       local x,y=corners(j)
       local level=tonumber(h["turn"..i]:sub(j,j))
       add(fastener(b,t,x,y*z,level),.014,i,"bolt",j)
      end
      add(b,.042,i,"bowl",nil,nil,.004)
      add(link(b,t,0,.038*z,.020),.025,i,"bowl",nil,nil,.005)
     end
    elseif r then
     add(p,.080,i,"bowl")
     add(p,.078,i,"seal")
     if r.kind=="jets" then
      for j=1,2 do
       if not h[jetkey(i,j)] then add(link(p,q,j==1 and -.022 or .022,.008,-.013*z),.025,i,"jets",j) end
      end
     end
     if i==1 then add(p,.054,i,"valve") end
    else
     for j,x in ipairs({-.022,.022}) do
      add(link(p,q,x,.008+(2-level(h,i,j))*.0035,-.013*z),.015,i,"jets",j)
     end
     if not S.cbVehicle then add(link(p,q,0,.002,-.018*z),.011,i,"calibrate") end
     if i==1 then add(link(p,q,0,.010+.0027*(3-(h.valveThread or 3)),.006*z),.015,i,"valve") end
     for _,x in ipairs({-.060,.060}) do add(link(p,q,x,.002,0),.024,i,"seal") end
     add(link(p,q,0,.002,.028*z),.021,i,"seal")
    end
   end
  end
 end
 return hit
end
-- Bay 2 shares the player's physical tools and loose-part inventory. Only
-- the work order owns the fuel system. Never switch the active powerplant.
function C.customer(ticket)
 local d={loc={carb=0},serial=ticket}
 C.seed(d,117,80)
 return d.carb065
end
function C.checkCustomer(state)
 local d={loc={carb=0},carb065=state}
 local fault=C.fault(d)
 if fault then return false,fault end
 local x=C.symptoms(d)
 if x.starved or state.carb.bowl1>28 then return false,"Flow fades under load. Compare both bores and bowl." end
 if x.pump or x.valve or x.seep then return false,"Fuel escapes during pressure check" end
 return true
end
local function customerView(S)
 local v=S.cbCustomer080
 if v and S.job and S.job.carb080==v.data.carb065 then return v end
end
function C.projectCustomer(S,spawn,move,q,origin)
 local state=q and origin and S.job and S.job.carb080
 local engine=state and S.job.engine090
 if engine and engine.off and engine.off.carb then state=nil end
 local v=S.cbCustomer080
 local hidden=S.centre-vec3(0,0,44)
 if not state then
  if v then
   for id in pairs(v.cbDraw065) do move("bay080_"..id,hidden,v.rot) end
   S.cbCustomer080=nil
  end
  return
 end
 if not v then
  v={objects={},rear1000=true,stack800=.62,pos={},cbVehicle=true,data={loc={carb=0}}}
  S.cbCustomer080=v
 end
 v.rot,v.pos.carb=q,origin+q*vec3(0,1.2,.750)
 local d=v.data
 d.carb065,d.business,d.bay1000,d.serial=state,S.data.business,S.data.bay1000,S.data.serial
 d.bayTicket090=S.job.ticket
 if engine and engine.replaced and engine.replaced.carb then d.bayTicket090=nil end
 d.links=engine and {fuel=not (engine.turns and engine.turns.bayUnion==0)} or nil
 C.render(v,"carb",q,function(key,model,lit)
  local id="bay080_"..key
  if not S.objects[id] then spawn(id,model,lit) end
  v.objects[key]=S.objects[id]
 end,function(key,p,r,z)
  if key~="carb" then move("bay080_"..key,p,r,z) end
 end,hidden)
end
function C.target(S,eye,f,r)
 local v=customerView(S)
 if v then
  local hit=target(v,eye,f,r)
  if hit then hit.customer=v;return hit end
 end
 return target(S,eye,f,r)
end
local function customerUse(S,t,delta,o)
 local v=t.customer
 v.grip10,v.inspect105,v.bare10,v.stroke106=S.grip10,S.inspect105,S.bare10,nil
 v.data.cbSeq065=S.data.cbSeq065
 local ok,msg=C.use(v,t,delta,o)
 S.data.cbSeq065,S.grip10=v.data.cbSeq065,v.grip10
 if ok then
  S.visualChange,S.dirtyBench1000,S.wake10=true,true,true
  S.stroke106=v.stroke106
 end
 return ok,msg
end
function C.bay(S,eye,f,cmd,delta)
 if not S.rear1000 or S.hand or S.carry or S.truck700 or S.test806 or S.hold or S.driver105 or S.under and shadetree_direct1000.tied192(S) or S.coach or S.spray or S.diagnosis or S.maintenance or S.bench900 or S.hoist140 or S.orbit or S.measure then return end
 if cmd and cmd~="scroll" and cmd~="wheelFallback" and cmd~="use" then return end
 local v=S.data.bay1000.items[S.grip10]
 local r=v and v.cb065
 if v and not r then return end
 if r and S.inspect105 then
  local shop=shadetree_parts and shadetree_parts.repair510
  if shop and not r.owner090 and r.kind~="bowl" and shop.atPallet(S,v,eye,f) then
   if cmd=="use" then return shop.recycle(S,v) end
   if not cmd then return v.label,"E twice   Scrap" end
  end
  if cmd=="use" then return false,"Release inspect to place" end
  if not cmd then return v.label,r.single and "4x loupe   /   Scroll   Turn   /   Release Alt I to place" or "Scroll   Turn   /   Release Alt I to place" end
  return
 end
 if r and cmd and cmd~="use" then return end
 local t=C.target(S,eye,f,r)
 if not t then
  if r and not cmd and not (shadetree_surface280 and shadetree_surface280.wash(S,eye,f,false)) then
   return v.label,r.kind=="bowl" and "E   Set down   /   On bench, lift float or pump" or "E   Set down or fit   /   Alt I   Inspect"
  end
  return
 end
 local name=t.kind=="jets" and "Main jet" or names[t.kind]
 if cmd then
  if cmd=="wheelFallback" and t.kind~="bolt" and t.kind~="jets" and t.kind~="calibrate" and t.kind~="valve" then return end
  if t.customer then return customerUse(S,t,delta or 0,v) end
  return C.use(S,t,delta or 0,v)
 end
 if r then return name,"E   Fit to "..(t.loose and "bowl" or "carburetor") end
 if t.loose then return name,"E   Lift out   /   Grab rim for whole bowl" end
 local d=t.customer and t.customer.data or S.data
 local h=get(d,body(d)) or new()
 local held=h["turn"..t.i]
 if t.kind=="bolt" then
  return shadetree_tools1000.panel194(S,"carb065","bowl"..t.i.."_"..t.j,tonumber(held:sub(t.j,t.j)))
 end
 if t.kind=="bowl" then
  if t.i==1 and d.links and d.links.fuel then return "Primary fuel bowl","Release fuel union   /   5/8 in" end
  local n=count(held,"0")
  return t.i==1 and "Primary fuel bowl" or "Secondary fuel bowl",n>0 and "Scroll on four corner bolts   /   3/8 in" or "E   Lift bowl"
 end
 if t.kind=="valve" and h.valve1 then
  local stage=h.valveThread or 3
  local tools=shadetree_tools1000
  local why=stage==0 and tools.feedback111(S,"carb065","valve",0)~="fit" and "E   Lift" or nil
  return tools.panel194(S,"carb065","valve",stage,{why=why,tip=stage==0 and "E   Lift   /   Scroll up to tighten"})
 end
 if t.kind=="jets" or t.kind=="calibrate" then
  local tune=d.tune or shadetree_tune.new()
  local size="#"..(t.i==1 and tune.primary or tune.secondary)
  if t.kind=="calibrate" then return "Jet pair   /   "..size,"Screwdriver + wheel   Select pair size" end
  if t.j==1 and not h["jets"..t.i] or t.j==2 and not mate(h,t.i) then return "Jet well","Empty" end
  local depth=level(h,t.i,t.j)
  local tools=shadetree_tools1000
  local why=depth==0 and tools.feedback111(S,"carb065","jet",0)~="fit" and "E   Lift" or nil
  local title,tip=tools.panel194(S,"carb065","jet",depth==2 and 3 or depth,{name="Main jet "..size,why=why,
   tip=depth==0 and "E   Lift   /   Scroll up to tighten"})
  -- A jet has two turns, so one turn is half way along the three bars.
  return depth==1 and title.."   +" or title,tip
 end
 return name,h[t.kind..t.i] and "E   Lift out" or "Empty seat"
end
return C
