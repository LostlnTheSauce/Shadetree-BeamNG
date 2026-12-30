-- Shadetree 0.11.0 toolbox. One owned tool in hand, a socket size and a
-- torque setting. Only head bolts, main caps and rod caps take the torque
-- wrench on their last stop. Everything else is run tight with the right size.
-- Figures are kept in Nm for saves and shown in ft-lb. The player
-- picks tool, size and setting by hand: nothing here equips on aim or turn,
-- and the size and torque figures are only named while inspecting.
local M={}
local fmt=string.format
local SAE={"3/8","7/16","1/2","9/16","5/8","11/16","3/4"}
local PLUG="5/8 spark"
local function with(t,x) local r={} for i,v in ipairs(t) do r[i]=v end r[#r+1]=x return r end
-- id, name, price, sizes, wheel ticks per stop (ticks) or stops per tick (rate), tip
M.items={
 {id="combo",name="SAE combination set",price=0,sizes=with(SAE,"1"),ticks=2,tip="3/8 to 3/4 in, plus 1 in for power valves."},
 {id="flat",name="Screwdriver",price=0,sizes={"flat"},rate=1,tip="Fits hose clamps, harness plugs and trim screws."},
 {id="spark",name="Spark plug socket",price=0,sizes={PLUG},rate=1,tip="Rubber-lined 5/8 in with T-handle."},
 {id="torque",name="Click torque wrench",price=0,sizes=with(SAE,PLUG),rate=1,tip="Tightens only. For head bolts, main caps and rod caps."},
 {id="ratchet",name="3/8 drive ratchet",price=89,sizes=with(SAE,PLUG),rate=1,tip="Three ticks per fastener."},
 {id="cordless",name="Cordless ratchet",price=179,sizes=SAE,rate=1,tip="Hold a mouse button to run. Too weak to break heavy bolts loose or finish them."},
 {id="impact",name="Cordless impact wrench",price=249,sizes=SAE,rate=3,tip="Full run per scroll. Leaves the last stop on heads, mains and rods to the torque wrench."},
}
local byId={}
for i,t in ipairs(M.items) do byId[t.id]=t;t.index=i end

-- Fastener catalog -----------------------------------------------------------
-- spec: size, torque Nm, title, count (nil for single). The figure on an
-- ordinary fastener only decides whether a cordless can break it loose.
local function f(size,torque,title,count)
 return {size=size,torque=torque,title=title,count=count}
end
local catalog={
 wing={nut=f("hand",5,"Air cleaner wing nut")},
 bolt={bolt=f("1/2",14,"Carb nut",4)},
 rail={rail=f("9/16",30,"Intake bolt",8)},
 service={frontPump=f("9/16",30,"Water pump bolt",4),frontTiming=f("7/16",12,"Timing cover bolt",8),frontAlt=f("1/2",30,"Alternator bolt",2),
  frontDamper1=f("3/4",110,"Balancer bolt"),frontCam=f("1/2",25,"Cam gear bolt",3),fixauxpulley=f("9/16",40,"Crank pulley bolt",3),
  bell=f("9/16",50,"Bellhousing bolt",6),mount=f("5/8",60,"Engine mount",2),bolt=f("3/8",12,"Valve cover bolt",8),rocker=f("5/8",24,"Rocker nut",16),
  harness=f("flat",2,"Harness plug"),
  fuel=f("5/8",20,"Fuel union"),gearbox=f("9/16",50,"Bellhousing bolt")},
 maintenance={upperHose=f("flat",3,"Upper radiator hose"),lowerHose=f("flat",3,"Lower radiator hose"),
  ground=f("1/2",14,"Negative clamp"),positive=f("1/2",14,"Positive clamp"),
  chargeCable=f("1/2",14,"Alternator lead"),starterCable=f("1/2",14,"Starter cable")},
 surgery={bolt=f("5/8",90,"Head bolt",16)},
 shortblock={mainBolt=f("5/8",90,"Main bolt",10),rodBolt=f("1/2",45,"Rod bolt",16),panBolt=f("3/8",12,"Pan bolt",8),
  pumpBolt=f("9/16",40,"Oil pump bolt",2),pickupBolt1=f("1/2",25,"Pickup bracket bolt")},
 spark={plug=f(PLUG,20,"Spark plug",8)},
 under={lug=f("3/4",110,"Lug nut"),
  lower=f("3/4",120,"Lower arm bolts"),upper=f("11/16",90,"Upper arm bolts"),knuckle=f("3/4",110,"Spindle bolts"),
  shock=f("9/16",30,"Front damper bolts"),box=f("11/16",90,"Steering box bolts"),tie=f("11/16",60,"Tie rod nuts"),
  sway=f("9/16",30,"Sway bar bolts"),leaf=f("3/4",100,"Leaf spring eye bolts"),axle=f("3/4",100,"Axle U-bolts"),
  rearShock=f("9/16",30,"Rear damper bolts"),hub=f("3/4",110,"Hub nut"),rearHub=f("9/16",50,"Axle shaft bolts"),
  caliper=f("11/16",45,"Caliper bolts"),cylinder=f("3/8",12,"Wheel cylinder bolts"),master=f("1/2",20,"Master cylinder nuts")},
}
catalog.top,catalog.bottom=catalog.surgery,catalog.shortblock
-- Running gear slots: area 0 single, 1 front pair, 2 rear pair.
local area={lower=1,upper=1,knuckle=1,shock=1,box=0,tie=1,sway=0,leaf=2,axle=0,rearShock=2,hub=1,rearHub=2,caliper=1,cylinder=2,master=0}
local corners={"FL","FR","RL","RR"}
local numeric={wing="nut",bolt="bolt",rail="rail",service="bolt",surgery="bolt",top="bolt",shortblock="mainBolt",bottom="mainBolt",spark="plug"}

local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function out(c,label) return {size=c.size,label=label,torque=c.torque} end
function M.spec(kind,id)
 if kind=="oil090" and id=="fuelFilter" then return {size="hand",label="Fuel filter",torque=0} end
 if kind=="oil090" and id=="drain" then return {size="5/8",label="Sump plug",torque=20} end
 if kind=="stand194" and id=="clamp" then return {size="9/16",label="Distributor clamp bolt",torque=25} end
 if kind=="oil090" and id=="filter" then return {size="hand",label="Spin-on oil filter",torque=0} end
 if kind=="bay090" and shadetree_service600 then return shadetree_service600.engine090.spec(id) end
 if kind=='carb065' and id=='valve' then return {size='1',torque=12,label='Power valve'} end
 if kind=='carb065' and id=='jet' then return {size='flat',torque=2,label='Main jet'} end
 if kind=='carb065' then return {size='3/8',torque=6,label='Bowl bolt '..id:sub(-1)} end
 if kind=="yard" and shadetree_salvage700 then return shadetree_salvage700.spec400(id) end
 if kind=="coach" and shadetree_coach600 then return shadetree_coach600.spec120(id) end
 if kind=="under" and type(id)=="string" then
  if shadetree_undercar and shadetree_undercar.spec160 then
   local bolt=shadetree_undercar.spec160(id)
   if bolt then return bolt end
  end
  local i=tonumber(id:match("^coverBolt(%d+)$"))
  if int(i,1,10) then return {size="1/2",torque=30,label="Diff cover bolt "..i} end
 end
 if kind=="service" and type(id)=="string" and id:match("^fix") and shadetree_parts120 then return shadetree_parts120.spec(id) end
 local list=type(kind)=="string" and catalog[kind]
 if not list then return nil end
 if kind=="under" then
  if int(id,1,20) then id=fmt("lug%d_%d",math.floor((id-1)/5)+1,(id-1)%5+1) end
  if type(id)~="string" then return nil end
  id=id:gsub("^loose","")
  local i,j=id:match("^lug([1-4])_([1-5])$")
  if i then return out(list.lug,corners[tonumber(i)].." lug nut "..j) end
  local k,n=id:match("^(%a+)(%d*)$")
  local a,c=k and area[k],k and list[k]
  if not c or not a then return nil end
  if a==0 then return n=="" and out(c,c.title) or nil end
  n=tonumber(n)
  if not n or n<a*2-1 or n>a*2 then return nil end
  return out(c,corners[n].." "..c.title:lower())
 end
 if int(id,0,99) then
  if kind=="wing" then return out(list.nut,list.nut.title) end
  id=numeric[kind]..id
 end
 if type(id)~="string" then return nil end
 if kind=="wing" and (id=="nut" or id=="wing" or id=="nut0") then return out(list.nut,list.nut.title) end
 if kind=="service" then id=id:gsub("^coverBolt","bolt") end
 local c=list[id]
 if c and not c.count then return out(c,c.title) end
 local k,n=id:match("^(%a+)(%d+)$")
 c=k and list[k]
 n=tonumber(n)
 if not c or not c.count or not int(n,1,c.count) then return nil end
 if c==catalog.surgery.bolt and shadetree_top and shadetree_top.number117 then n=shadetree_top.number117(n) end
 return out(c,c.title.." "..n)
end
local function crit(kind,id)
 local s=M.spec(kind,id)
 if not s then return nil end
 local critical=kind=="surgery" or kind=="top" or (kind=="bottom" or kind=="shortblock") and s.torque>=45
 return s,critical
end
-- Workshop manuals round to the nearest five.
local function lb(nm) return math.floor(nm/1.35581795/5+.5)*5 end
M.lb=lb

function M.critical105(kind,id) local _,v=crit(kind,id);return v end
local function sizeName(size)
 return size==PLUG and "5/8 spark socket" or size=="flat" and "screwdriver" or size.." in"
end
-- Inspection text: the size, plus a figure where the torque wrench is used.
function M.inspect(kind,id)
 local s,critical=crit(kind,id)
 if not s then return nil end
 if s.size=="hand" then return s.label.."   by hand" end
 return s.label.."   "..sizeName(s.size)..(critical and "   "..lb(s.torque).." ft-lb   /   torque wrench to finish" or "")
end
-- Rod caps, then main caps and heads. An older save can hold a figure from
-- when every fastener had one, so read it as the nearer of the two.
local settings={45,90}
M.settings=settings
local function setting(nm) return nm<67.5 and 45 or 90 end

-- State ------------------------------------------------------------------------
local DEFAULT={tool="combo",size="1/2",torque=90}
local function fits(t,size) for _,v in ipairs(t.sizes) do if v==size then return true end end return false end
local function record(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business
 return b and type(b.tools1000)=="table" and b.tools1000 or nil
end
local function owns(r,id)
 local t=byId[id]
 return t and (t.price==0 or (r and type(r.owned)=="table" and r.owned[id]==true)) or false
end
function M.valid(d)
 if type(d)~="table" then return false end
 local b=d.business
 if type(b)~="table" or b.tools1000==nil then return true end
 local r=b.tools1000
 if type(r)~="table" or r.v~=1 or type(r.owned)~="table" then return false end
 for k,v in pairs(r.owned) do
  if not byId[k] or byId[k].price==0 or v~=true then return false end
 end
 if r.sockets~=nil then
  if type(r.sockets)~="table" then return false end
  for k,v in pairs(r.sockets) do if not owns(r,k) or not fits(byId[k],v) then return false end end
 end
 -- Read the old Phillips selection without rewriting a save on inspection.
 if r.tool=="phillips" then return r.size=="#2" and int(r.torque,1,250) end
 local t=byId[r.tool]
 return t~=nil and owns(r,r.tool) and fits(t,r.size) and int(r.torque,1,250) and true or false
end
local function view(d)
 local r=record(d)
 if r then return r end
 return {v=1,owned={},tool=DEFAULT.tool,size=DEFAULT.size,torque=DEFAULT.torque}
end
local function ensure(d)
 if type(d)~="table" then return nil end
 if type(d.business)~="table" then
  if not shadetree_business then return nil end
  shadetree_business.ensure(d)
 end
 if not d.business.tools1000 then d.business.tools1000=view(d) end
 return d.business.tools1000
end
local function copy(r)
 local o={}
 for k,v in pairs(r.owned) do o[k]=v end
 return {v=r.v,owned=o,sockets=r.sockets,tool=r.tool,size=r.size,torque=r.torque}
end

function M.current(d)
 local r=view(d)
 local t=r.tool=="phillips" and byId.flat or byId[r.tool] or byId.combo
 local size=fits(t,r.size) and r.size or t.sizes[1]
 local label=t.name
 if size~="flat" then label=label.."   "..(size==PLUG and "5/8 in spark" or size.." in") end
 local torque=t.id=="torque" and setting(r.torque) or nil
 if torque then label=label.."   "..lb(torque).." ft-lb" end
 return {tool=t.id,size=size,label=label,torque=torque}
end

-- Pick the nearest size the new tool carries so a swap keeps the socket.
local function nearest(t,size)
 if fits(t,size) then return size end
 for i,v in ipairs(SAE) do
  if v==size then
   for j=0,#SAE do
    if SAE[i-j] and fits(t,SAE[i-j]) then return SAE[i-j] end
    if SAE[i+j] and fits(t,SAE[i+j]) then return SAE[i+j] end
   end
  end
 end
 if size==PLUG and fits(t,"5/8") then return "5/8" end
 return t.sizes[1]
end
-- Partial ticks with hand wrenches. Session only, never saved, and held per
-- save table so a reloaded or different save never inherits progress.
local work=setmetatable({},{__mode="k"})
function M.reset() work=setmetatable({},{__mode="k"}) end
-- Fixed-tip tools do not discard the last manually selected SAE socket.
local lastSAE=setmetatable({},{__mode="k"})
function M.select(d,tool,size,torque)
 local t=byId[tool]
 if not t then return false,"Unknown tool" end
 local r=record(d) or view(d)
 if not owns(r,tool) then return false,"Buy the "..t.name.." first" end
 if torque~=nil and (tool~="torque" or not int(torque,1,250)) then return false,"Invalid torque setting" end
 if type(size)=="number" then
  if t.id~="torque" or not int(size,1,250) then return false,"Torque setting needs the torque wrench" end
  torque,size=size,nil
 end
 if size~=nil and not fits(t,size) then return false,t.name.." has no "..tostring(size).." size" end
 local was=M.current(d)
 r=ensure(d)
 if not r then return false,"No shop account" end
 if fits(byId.combo,was.size) then lastSAE[d]=was.size end
 local wanted=r.size
 if (wanted=="flat" or wanted=="#2" or wanted==PLUG) and lastSAE[d] and t.id~="spark" then wanted=lastSAE[d] end
 r.sockets=r.sockets or {}
 if #byId[was.tool].sizes>1 then r.sockets[was.tool]=was.size end
 r.size=size or r.sockets[t.id] or nearest(t,wanted)
 if #t.sizes>1 then r.sockets[t.id]=r.size end
 r.tool=t.id
 if torque then r.torque=torque end
 -- A new tool or socket starts every fastener's stop over.
 if was.tool~=r.tool or was.size~=r.size then work[d]=nil end
 return true,M.current(d).label
end
function M.picker(d,bare)
 local current=M.current(d)
 local pick={items={},size=current.size,torque=setting(view(d).torque),settings=settings,ftlb={},active=0}
 for i,v in ipairs(settings) do pick.ftlb[i]=lb(v) end
 for i,t in ipairs(M.items) do
  if owns(record(d),t.id) then
   pick.items[#pick.items+1]={id=i,name=t.name,sizes=t.sizes,remember=(view(d).sockets or {})[t.id],torque=t.id=="torque",tip=t.tip}
   if not bare and current.tool==t.id then pick.active=i end
  end
 end
 return pick
end
function M.pick(d,choice)
 if type(choice)~="table" then return false,"Choose a tool" end
 local t=M.items[choice.tool]
 if not t or not t.sizes[choice.size] then return false,"Choose a tool and size" end
 local torque=t.id=="torque" and settings[choice.setting] or nil
 if t.id=="torque" and not torque then return false,"Choose a torque setting" end
 return M.select(d,t.id,t.sizes[choice.size],torque)
end
-- Scroll cycles the socket size on every tool, the torque wrench included.
function M.next(d,delta)
 if not int(delta,-9,9) or delta==0 then return false,"Scroll to change" end
 local c=M.current(d)
 local t=byId[c.tool]
 if #t.sizes<2 then return false,t.name.." has one size" end
 local at=1
 for i,v in ipairs(t.sizes) do if v==c.size then at=i end end
 return M.select(d,t.id,t.sizes[(at-1+delta)%#t.sizes+1])
end
-- Torque setting cycles separately through the catalogued figures.
function M.adjustTorque(d,delta)
 if not int(delta,-9,9) or delta==0 then return false,"Scroll to change" end
 local c=M.current(d)
 if c.tool~="torque" then return false,"Hold the torque wrench to set torque" end
 local at=0
 for i,v in ipairs(settings) do if v<=c.torque then at=i end end
 if settings[at]~=c.torque and delta<0 then at=at+1 end
 local n=(at-1+delta)%#settings+1
 return M.select(d,"torque",settings[n])
end

-- One read-only fit decision for the HUD, reticle and first stroke.
-- The fitted tool is checked identically for the reticle and the next turn.
function M.feedback111(s,kind,id,level)
 local spec,critical=crit(kind,id)
 if not spec or spec.size=="hand" then return "hand" end
 if s.bare10 then
  local tool=spec.size=="flat" and "screwdriver" or spec.size==PLUG and "plug socket" or sizeName(spec.size).." wrench"
  return "empty","Tab   Choose a "..tool
 end
 local c=M.current(s.data)
 if spec.size~=c.size then
  if spec.size==PLUG then return "mismatch","Tab   Choose plug socket" end
  if #byId[c.tool].sizes==1 or spec.size=="flat" then
   return "mismatch",spec.size=="flat" and "Tab   Choose screwdriver" or "Tab   Choose a "..sizeName(spec.size).." wrench"
  end
  local sizes=byId[c.tool].sizes
  local from,to
  for i,size in ipairs(sizes) do
   if size==c.size then from=i end
   if size==spec.size then to=i end
  end
  if from and to then return "mismatch",(to>from and "Alt + scroll up   " or "Alt + scroll down   ").."Needs "..sizeName(spec.size) end
  return "mismatch","Tab   Choose a "..sizeName(spec.size).." wrench"
 end
 if not level and c.tool=="torque" then return "mismatch","Tab   Choose a "..sizeName(spec.size).." wrench" end
 if critical and level==2 then
  if c.tool~="torque" then return "final","Finish with the torque wrench at "..lb(spec.torque).." ft-lb" end
  if c.torque~=spec.torque then return "setting","Set the torque wrench to "..lb(spec.torque).." ft-lb   /   Alt N / M" end
 end
 if level==2 and c.tool=="cordless" and spec.torque>60 then return "tight","Tab   Choose wrench to finish" end
 if level==3 and (c.tool=="torque" or c.tool=="cordless" and spec.torque>60) then
  if c.tool=="torque" and (kind=="under" or kind=="coach") then return "tight","Tab   Choose wrench to loosen" end
  if c.tool=="torque" then return "fit",critical and "Tightened   /   "..lb(spec.torque).." ft-lb" or "Tight" end
  return "tight","Tab   Choose wrench to loosen"
 end
 return "fit"
end

-- Turning ----------------------------------------------------------------------
-- Give the selected bolt its own title instead of a generic work area.
-- The small underbody fittings have one stroke, the engine and panels have three.
function M.caption240(S,kind,id,finalTorque)
 local spec=M.spec(kind,id)
 if not spec then return end
 local label=spec.label
 if shadetree_learning210 and shadetree_learning210.level(S.data)==1 then
  if finalTorque and M.critical105(kind,id) then return label.." - Target "..lb(spec.torque).." ft-lb" end
 end
 return label
end
function M.progress(d,kind,id)
 local w=type(d)=="table" and work[d]
 local p=w and w[kind..":"..tostring(id)]
 return p and p.n or 0,p and p.dir
end
local function clear(d,key) if type(d)=="table" and work[d] then work[d][key]=nil end end
function M.clearProgress(d,kind,id) clear(d,kind..":"..tostring(id)) end
-- Never changes the tool in hand. Pass inspect while the player is inspecting
-- to name the required size, and the figure on a torqued bolt.
local function check(d,kind,id,delta,level,inspect,fastenerKey)
 local s,critical=crit(kind,id)
 if not s then return false,"Unknown fastener",0 end
 if type(delta)~="number" or delta==0 then return false,s.label.."   Scroll to turn",0 end
 if not int(level,0,3) then return false,"Invalid fastener state",0 end
 local dir=delta>0 and 1 or -1
 if dir>0 and level==3 then return false,s.label..(inspect and critical and "   at "..lb(s.torque).." ft-lb" or "   fully tight"),0 end
 if dir<0 and level==0 then return false,s.label.."   already loose",0 end
 if shadetree_dev151 and shadetree_dev151.fast() then return true,s.label.."   Quick turn",dir>0 and 3-level or -level end
 if s.size=="hand" then return true,s.label..(dir>0 and "   snug by hand" or "   spun off by hand"),dir end
 local c=M.current(d)
 local t=byId[c.tool]
 if c.size~=s.size then
  return false,fmt("%s   /   %s does not fit",s.label,c.label)..(inspect and "   /   needs "..sizeName(s.size) or ""),0
 end
 if t.id=="torque" and dir<0 then return false,"Torque wrench only tightens   /   switch to a wrench",0 end
 if critical and dir>0 and level==2 then
  local spec=inspect and fmt("   /   spec %d ft-lb",lb(s.torque)) or "   /   Inspect for spec"
  if t.id~="torque" then return false,s.label.."   needs torque   /   final stop takes the torque wrench"..spec,0 end
  if c.torque~=s.torque then return false,fmt("%s   needs torque   /   wrench set %d ft-lb",s.label,lb(c.torque))..spec,0 end
  clear(d,kind..":"..tostring(fastenerKey or id))
  return true,fmt("%s   click at %d ft-lb",s.label,lb(s.torque)),1
 end
 if t.id=="cordless" and s.torque>60 then
  if dir<0 and level==3 then return false,s.label.."   too tight for cordless   /   break loose by hand",0 end
  if dir>0 and level==2 then return false,s.label.."   cordless stalls   /   finish with a wrench",0 end
 end
 local step=dir
 if t.ticks then
  -- Progress only continues with the same tool, size, direction and stop.
  local key=kind..":"..tostring(fastenerKey or id)
  local w=work[d] or {}
  local p=w[key]
  local n=p and p.tool==t.id and p.size==c.size and p.dir==dir and p.level==level and p.n+1 or 1
  if n<t.ticks then
   w[key]={tool=t.id,size=c.size,dir=dir,level=level,n=n}
   if type(d)=="table" then work[d]=w end
   return true,fmt("%s   tick %d / %d",s.label,n,t.ticks),0
  end
  w[key]=nil
 else
  clear(d,kind..":"..tostring(fastenerKey or id))
  step=dir*t.rate
 end
 local target=math.max(0,math.min(3,level+step))
 if critical and dir>0 then target=math.min(target,2) end
 local msg=inspect and critical and fmt("%s   %d / %d ft-lb",s.label,lb(s.torque*target/3),lb(s.torque)) or fmt("%s   stop %d / 3",s.label,target)
 if critical and dir>0 and target==2 then msg=msg.."   /   final needs torque" end
 if target==0 then msg=s.label.."   loose" end
 return true,msg,target-level
end

local turned194
function M.check(...)
 local ok,msg,step=check(...)
 turned194=msg
 return ok,msg,step
end
-- 1.9.4: every bolt, nut, plug and screw uses this one panel. The title is
-- "Name   n/3", which draws the three bars. The line below says which way to
-- scroll, or what is wrong with the tool. Options:
--  name, key   another name, or another key for a half finished stroke
--  tip         replaces the scroll line when the tool fits
--  why         something in the way, shown whatever the tool
local side194={FL="Front left",FR="Front right",RL="Rear left",RR="Rear right"}
function M.panel194(S,kind,id,level,o)
 o=o or {}
 local spec,critical=crit(kind,id)
 if not spec then return end
 local fit,advice=M.feedback111(S,kind,id,level)
 S.contact111=fit
 local name=(o.name or spec.label):gsub("^([FR][LR]) ",function(s) return side194[s] and side194[s].." " end)
 local n,dir=M.progress(S.data,kind,o.key or id)
 local title=name.."   "..level.."/3"..(n>0 and (dir>0 and "   +" or "   -") or "")
 if S.inspect105 then return title,spec.size=="hand" and "By hand" or sizeName(spec.size)..(critical and "   /   "..lb(spec.torque).." ft-lb" or "") end
 return title,o.why or advice or o.tip or level==3 and "Scroll down to loosen" or level==0 and "Scroll up to tighten"
  or "Scroll down to loosen   /   Up to tighten"
end
-- The same panel for callers that pass one line of text around.
function M.line194(...)
 local title,tip=M.panel194(...)
 return title and title.."   /   "..tip
end
function M.split194(text)
 if type(text)~="string" then return end
 return text:match("^([^/]-   [0-3]/3[ %+%-]*)   /   (.+)$")
end
-- Bolts on the fluid and battery side of the car, plus the two filters that
-- spin on by hand. With the last turn off, the part's own prompt takes over.
function M.fluid194(S,k)
 local d=S.data
 local oil=shadetree_maintenance and shadetree_maintenance.oil090
 if k=="drain" and oil and oil.live(d) and not d.bottom.drainOpen then
  return "oil090","drain",oil.plug(d),oil.below194 and oil.below194(S)
 elseif k=="filter" and oil and oil.live(d) and d.bottom.filter then
  local n=d.bottom.filterTurns090 or 3
  if n>0 then return "oil090","filter",n end
 elseif k=="ground" or k=="positive" or k=="clipGround130" or k=="clipPositive130" then
  local B=shadetree_battery130
  local s=d.systems
  local n=B and s and s.fitted.battery~=0 and B.level142(s,B.key(k)) or 0
  if n>0 then return "maintenance",B.key(k),n end
 elseif k=="upperHose" or k=="lowerHose" then
  local cool=shadetree_systems and shadetree_systems.cool550
  if cool and not cool.bare(d,k) then
   local n=cool.clamp(d.systems,k)
   if n>0 then return "maintenance",k,n end
  end
 elseif k=="fuelFilter" and shadetree_systems and shadetree_systems.twist183 then
  local n=shadetree_systems.twist183(d)
  if n>0 and not (n==3 and d.systems.links.feed) then return "oil090","fuelFilter",n end
 end
end
-- What the bottom panel or the hands already show needs no message on top:
-- a turn of a bolt, a change of tool, a part picked up. Returns what is left.
-- 1.9.5: a part that went on, came off or was put down is there to see. Only
-- what the eye does not catch stays: a refusal, a reading, money, a spill.
local done195={"seated","fitted","refitted","removed","stowed","stored","parked","released","returned","replaced","swapped",
 "connected","disconnected","in place","put away","set down","set down beside you","in hand","on rack","on the rack","on bench",
 "on the bench","clipped in","in the trash"}
local keep195={"on the floor","on floor"," not "," still "," first"," before "," until "," cannot "," can't "," needs "," no "," only "," without "," already ",
 " must "," isn't "," once "," if "," when "," unless "," while "," bad "," wrong "," leak"," drip"," spill"," touched"," worn"," crack"," broke"}
local ask195={}
for w in ("fit remove put check keep race nothing unknown that all aim use lift hang support lower raise close open stop finish bring take"):gmatch("%a+") do ask195[w]=true end
function M.seen195(msg)
 -- These open an answer to something that did not work.
 if ask195[(msg:match("^%a+") or ""):lower()] or msg=="Hose disconnected" then return false end
 if msg:find("[%$#%?%d]%d") or msg:find("%d%.%d") or msg:find("%%") or msg:find("%a%. %u") then return false end
 local low=" "..msg:lower().." "
 for _,w in ipairs(keep195) do if low:find(w,1,true) then return false end end
 for part in (msg:lower().."   /   "):gmatch("(.-) +/ +") do
  for _,w in ipairs(done195) do
   if part==w or part:sub(-#w-1)==" "..w or w~="in place" and part:sub(1,#w+4)==w.." to " then return true end
  end
 end
 return false
end
function M.quiet194(msg,d,turning)
 if type(msg)~="string" then return msg end
 -- With the crosshair on a bolt, how far along it is reads off the bars.
 -- A slipped wrench, a spill or a door that drops is news and stays.
 if turning and not msg:find("touched") and not msg:find("floor") and not msg:find("resting")
  and (msg:find("[0-3]/3") or msg:find("%d of %d+") or msg:find("E   Lift",1,true) or msg:find("E lift off",1,true) or msg:find("E on panel to lift",1,true)
   or msg=="Jet seated" or msg=="Threads engaged") then return end
 if M.seen195(msg) then return end
 if msg==turned194 and not msg:find("^Torque wrench only") then return end
 if msg:find("^[^/]+   [0-3]/3$") or msg=="Already tight" or msg=="Already loose" or M.split194(msg) then return end
 if msg:find("   /   E   Set down",1,true) or msg:find("   /   E   Lay flat",1,true) or msg:find("^E at the %a+ funnel to pour$") then return end
 if d and msg==M.current(d).label then return end
 -- Only keys and what they do: that is the bottom panel's job.
 local keys=true
 for part in (msg.."   /   "):gmatch("(.-) +/ +") do
  if not part:find("^%u   ") and not part:find("^Scroll   ") and not part:find("^Tab   ") and not part:find("^Alt %w+   ") then keys=false end
 end
 if keys then return end
 if msg:find("[Ii]n hand") and not msg:find("till in hand") and not msg:find("bought") and not msg:find("nothing") then
  local left={}
  for part in (msg.."   /   "):gmatch("(.-)   /   ") do
   if part=="In hand" then return end
   if part:find("^[EK]$") or part:find("^Scroll") then return end
   if not part:find("in hand$") then left[#left+1]=part end
  end
  return left[1] and table.concat(left,"   /   ") or nil
 end
 return msg
end

-- Advice only: names an owned tool for this turn and never equips it. The
-- size and torque figure are included only while inspecting.
function M.recommend(d,kind,id,delta,level,inspect)
 local s,critical=crit(kind,id)
 if not s then return false,"Unknown fastener" end
 if s.size=="hand" then return true,s.label.."   by hand",{tool="hand"} end
 local r=view(d)
 local dir=type(delta)=="number" and delta<0 and -1 or 1
 local k
 if s.size=="flat" then k="flat"
 elseif critical and dir>0 and level==2 then k="torque"
 elseif s.size==PLUG then k=owns(r,"ratchet") and "ratchet" or "spark"
 else
  for _,x in ipairs({"impact","cordless","ratchet","combo"}) do
   local heavy=x=="cordless" and s.torque>60 and level==(dir<0 and 3 or 2)
   if owns(r,x) and not heavy then k=x break end
  end
 end
 if not k then return false,"No tool" end
 local a={tool=k}
 local msg=s.label.."   /   try the "..byId[k].name
 if inspect then
  a.size=s.size
  msg=msg.."   "..sizeName(s.size)
  if k=="torque" then a.torque=s.torque;msg=msg.."   at "..lb(s.torque).." ft-lb" end
 elseif k~="flat" then
  msg=msg.."   /   Inspect for "..(k=="torque" and "size and spec" or "size")
 end
 return true,msg,a
end

-- Toolbox ----------------------------------------------------------------------
function M.rows(d)
 local r,c=view(d),M.current(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business
 local rows={}
 for i,t in ipairs(M.items) do
  local owned=owns(r,t.id)
  rows[i]={name=t.name,price=t.price,owned=owned,equipped=c.tool==t.id,tip=t.tip,
   spec=(owned and (c.tool==t.id and "In hand" or "Owned") or (b and b.economy and "$"..t.price or "Sandbox"))
    .."   /   "..(t.id=="flat" and "Universal" or t.sizes[2] and t.sizes[1].." to "..t.sizes[#t.sizes] or t.sizes[1]),
   action=owned and (c.tool==t.id and "Equipped" or "Equip") or "Buy"}
 end
 return rows
end
function M.buy(d,i)
 local t=int(i,1,#M.items) and M.items[i]
 if not t then return false,"Unknown tool" end
 if owns(record(d),t.id) then return M.select(d,t.id) end
 local G=shadetree_garage290
 if G and G.coming110 and G.coming110(d,"hand",t.id) then return false,"One is already on its way" end
 local had=record(d)
 local r=ensure(d)
 if not r then return false,"No shop account" end
 local b=d.business
 if b.economy and not (type(b.cash)=="number" and b.cash>=t.price) then return false,"Insufficient cash" end
 local before,cash=copy(r),b.cash
 local box=G and G.ship110 and G.ship110(d,"hand",t.id,t.name,{{model="park060"..t.id,label=t.name}})
 local ok,msg=true
 if not box then r.owned[t.id]=true;ok,msg=M.select(d,t.id) end
 if not ok or not M.valid(d) then
  b.tools1000,b.cash=had and before or nil,cash
  return false,msg or "Toolbox rejected"
 end
 if b.economy then b.cash=b.cash-t.price end
 if type(b.journal)=="table" then
  table.insert(b.journal,1,{name=t.name,spec=os.date("%b %d   %H:%M").."    /    "..(b.economy and fmt("%+d USD",-t.price) or "Sandbox"),
   tip="Toolbox   /   $"..tostring(b.cash).." on account"})
  if #b.journal>40 then table.remove(b.journal) end
 end
 if box then return true,shadetree_delivery170.title(box).."   /   Coming to the pallet between the garage doors" end
 return true,t.name.." bought and in hand"
end
function M.name110(id) return byId[id] and byId[id].price>0 and byId[id].name or nil end
function M.unpack110(d,id)
 local r=ensure(d);if not r or not byId[id] then return false end
 r.owned[id]=true
 return M.select(d,id)
end

return M
