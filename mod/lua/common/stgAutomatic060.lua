-- Shared three and four speed service family. Each car has a single gearbox
-- of each SKU and at most one sealed exchange unit. Condition follows the
-- original case between mount, rack and bench, exactly like autoWear160.
local A={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local names={joint="U-joint pair",pan="Automatic pan",filter="ATF filter",pump="Front pump",clutch="Clutch drum",valve="Valve body",fluid="ATF refill",gear="Gear oil",gasket="Differential cover gasket"}
local sale={
 {"filter",26,"Automatic transmission filter","Pull the pickup filter off its seal under the pan. All Barstow automatics."},
 {"fluid",34,"ATF service refill","One complete pan refill. Aim at the red fill cap after closing the drain and securing the pan."},
 {"clutch",225,"Automatic clutch pack & drum","All 353 automatics. On a loose case, remove pan, filter and valve body. Pull the pump out of the converter end to reach the drum."},
 {"pan",54,"Automatic transmission pan","Includes the gasket, drain plug and captive hardware. Aim at the sump rail."},
 {"valve",155,"Automatic valve body","The hydraulic control assembly sits behind the ATF filter. Retains the transmission's original calibration."},
 {"pump",138,"Automatic front pump","On the bench. Remove the valve body first, then work from the round converter end."},
 {"joint",48,"Driveshaft U-joint pair","Remove the driveshaft. Set it on a clear surface and aim the kit at each yoke. Remove the retaining rings, wind the press in and release it, then seat the rings. A snapped tube needs a whole shaft."},
 {"gear",14,"Gear oil, 90 weight","One rear axle fill. Take the plug out of the side of the housing and pour until the oil stands at the hole."},
 {"gasket",9,"Differential cover gasket","One paper gasket for the rear cover. The old one tears when the cover comes off. Goes on the bare housing before the cover."}
}
local function mesh(k,w)
 if k=="joint" then return "u5jointKit068" end
 if k=="gear" or k=="gasket" then
  return k=="gear" and "gearOil186" or "coverGasket186"
 end
 local dirty=(w or 0)>=60
 return "at060"..({pan=dirty and "Sludge" or "Pan",valve="Valve",pump="Pump",filter=dirty and "Clog" or "Filter",
    clutch=dirty and "Burnt" or "Pack",fluid="ATF"})[k]
end
-- Only the look. The saved model name stays one of the above.
local function look180(k,w)
 local base=k=="clutch" and "at060Pack" or k=="filter" and "at060Filter"
 return base and cond180.pick(base,w,mesh(k,w)) or mesh(k,w)
end
function A.look180(o) return look180(o.at060,o.wear060) end
function A.catalog(items)
 for i,r in ipairs(sale) do
  items[#items+1]={k=(r[1]=="joint" or r[1]=="gear" or r[1]=="gasket") and "shaft" or "autoService",id=i,sku="autoService"..i,name=r[3],price=r[2],tip=r[4],mesh=mesh(r[1])}
 end
end
function A.row(p)
 return {name=p.name,slot501=p.k,spec=p.id>7 and "Rear axle service" or p.k=="shaft" and "Driveshaft service   /   All three shafts" or "Automatic service   /   3 or 4 speed",action="Order",price=p.price,tip=p.tip,mesh=p.mesh}
end
local function item(k,w)
 local v=shadetree_bay1000.item120(mesh(k,w),names[k])
 v.at060,v.wear060=k,w or 0
 if k=="fluid" or k=="gear" then v.material="plastic" end
 return v
end
local function percent(v) return type(v)=="number" and v>=0 and v<=100 end
function A.validItem(v)
 return v.at060==nil or names[v.at060]~=nil and percent(v.wear060) and (v.at060=="gear" or v.at060=="gasket" or v.model==mesh(v.at060,v.wear060))
end
function A.order(d,p)
 if not d.bay1000 or not shadetree_delivery170 or not shadetree_bay1000 then return false,"Open the workshop first" end
 local b=d.business
 if b.economy and b.cash<p.price then return false,"Not enough cash" end
 local o=shadetree_delivery170.ship(d,item(sale[p.id][1]))
 if b.economy then b.cash=b.cash-p.price end
 table.insert(b.journal,1,{name=p.name,spec=b.economy and "-"..p.price.." USD" or "Sandbox",tip="ST-"..o.id.."   /   "..(p.id>7 and "Rear axle" or p.k=="shaft" and "Driveshaft" or "Automatic").." service"})
 if #b.journal>40 then table.remove(b.journal) end
 return true,"ST-"..o.id.."   /   See Coming to you on the laptop"
end
local function code(n) return "gearbox"..n end
local function fitted(c,n) return c.gearbox==n end
local function wear(c,n) return (fitted(c,n) and (c.autoWear160 or 0) or c.used[code(n)]) or 0 end
local function setWear(c,n,w)
 if fitted(c,n) then c.autoWear160=w else c.used[code(n)]=w end
end
local counts={pan=8,drain=1,valve=4,pump=6}
local function full(k,v) return string.rep(tostring(v),counts[k]) end
local function loose(h,k) return h[k]==full(k,0) end
local function tight(h,k) return h[k]==full(k,3) end
local function new(w)
 return {pan=full("pan",3),valve=full("valve",3),drain="3",pump=full("pump",3),filter=w,clutch=true,fluid=w}
end
local function get(c,n)
 return c.auto060 and c.auto060[code(n)] or new(wear(c,n))
end
local function store(c,n,h)
 c.auto060=c.auto060 or {}
 c.auto060[code(n)]=h
end
function A.forget(c,sku)
 if c.auto060 then
  c.auto060[sku]=nil
  if not next(c.auto060) then c.auto060=nil end
 end
end
local function issue(h)
 if not h.clutch then return "Fit the automatic clutch drum" end
 if not tight(h,"pump") then return h.pump and "Secure all six front pump bolts" or "Install the front pump" end
 if not tight(h,"valve") then return h.valve and "Secure all four valve body bolts" or "Fit the valve body" end
 if not h.filter then return "Install the ATF filter" end
 if not tight(h,"pan") then return h.pan and "Tighten all eight transmission pan bolts" or "Fit the transmission pan" end
 if not tight(h,"drain") then return "Tighten the ATF drain plug" end
 if not h.fluid then return "ATF drained   /   Use an ATF refill on the red pan cap" end
end
-- Fluid lost past a loose pan or plug. The case still holds together.
function A.leak096(c)
 local h=c.gearbox>3 and c.auto060 and c.auto060[code(c.gearbox)]
 if not h then return 0,0 end
 local leak=0
 for _,k in ipairs({"pan","drain"}) do
  if h[k] then
   local sum=0
   for s in h[k]:gmatch("%d") do sum=sum+({[0]=1,.65,.25,0})[tonumber(s)] end
   leak=leak+sum/#h[k]
  end
 end
 return h.fluid and (h.lost096 or 0) or 100,h.fluid and leak or 0
end
function A.lose096(c,n)
 local h=c.auto060 and c.auto060[code(c.gearbox)]
 if h and h.fluid and n>(h.lost096 or 0) then h.lost096=n;return true end
end
function A.missing096(c,n)
 local h=c.auto060 and c.auto060[code(n)]
 if not h then return end
 for _,k in ipairs({"clutch","pump","valve","filter","pan"}) do if not h[k] then return names[k].." missing" end end
 local _,on=h.pan:gsub("[1-3]","")
 if on<4 then return "Transmission pan isn't bolted up" end
end
function A.fault(c,n)
 local h=c.auto060 and c.auto060[code(n)]
 return h and issue(h)
end
function A.valid(c)
 if c.auto060==nil then return true end
 if type(c.auto060)~="table" then return false end
 for sku,h in pairs(c.auto060) do
  if type(sku)~="string" or not sku:match("^gearbox[4-6]$") or not c.owned[sku] or type(h)~="table" then return false end
  if type(h.clutch)~="boolean" or (h.filter~=false and not percent(h.filter)) or (h.fluid~=false and not percent(h.fluid)) then return false end
  if h.lost096~=nil and not (h.fluid and percent(h.lost096)) then return false end
  for k,n in pairs(counts) do
   local v=h[k]
   if not (v==false and k~="drain" or type(v)=="string" and #v==n and not v:find("[^0-3]")) then return false end
  end
  if h.pan and not h.filter or h.filter and not tight(h,"valve") or h.valve and not tight(h,"pump")
   or h.pump and not h.clutch or h.fluid and (not h.pan or loose(h,"drain")) then return false end
 end
 return true
end
-- Filter loading and burnt fluid are evidence of friction wear. Fresh ATF
-- leaves the old filter, loaded plates and slipping behaviour intact.
function A.condition(c)
 if c.gearbox<4 then return 0,0 end
 local h=get(c,c.gearbox)
 return h.filter or 0,h.fluid or 0
end
function A.advance(c,delta)
 if c.gearbox<4 or delta<=0 then return end
 local h=c.auto060 and c.auto060[code(c.gearbox)]
 if h then
  if h.filter then h.filter=math.min(100,h.filter+delta) end
  if h.fluid then h.fluid=math.min(100,h.fluid+delta) end
 end
end
local sizes={pan="1/2",drain="9/16",pump="9/16",valve="7/16"}
local torque={pan=15,drain=25,pump=30,valve=10}
-- Reuse the automatic service routines against the displaced case's own
-- internals. A second case of the same type may still be on the car.
local function subject(c,v)
 local sku=v.coreSku090
 return {owned={[sku]=true},used={[sku]=v.coreWear090},auto060={[sku]=v.coreAuto090},core090=v}
end
local function box(S,c,key)
 local k,id=key:match("^([^@]+)@(.+)$")
 if not id then return c,key end
 local v=S.data.bay1000.items[id]
 if v and id~=S.grip10 and not v.haul390 and v.coreSku090=="gearbox"..(k:match("^at([456])_") or "") then
  return subject(c,v),k
 end
end
local function decode(key)
 if type(key)~="string" then return end
 local n,k,s=(key:match("^[^@]+") or ""):match("^at([456])_(%a+)(%d*)$")
 if not n then return end
 local j=tonumber(s)
 if j and (not counts[k] or j<1 or j>counts[k] or tostring(j)~=s) then return end
 if names[k] or k=="drain" and j then return tonumber(n),k,j end
end
function A.spec(key)
 local n,k,j=decode(key)
 if j then return {size=sizes[k],torque=torque[k],label=k=="drain" and "ATF drain plug" or names[k].." bolt "..j} end
end
function A.title(key)
 local _,k,j=decode(key)
 local name=k and (j and A.spec(key).label or names[k] or "ATF drain plug")
 return name and name:sub(1,1):upper()..name:sub(2)
end
local function progress(h,k,j) return tonumber(h[k]:sub(j,j)) end
local function count(h,k)
 local _,n=h[k]:gsub("3","")
 return n
end
local function readiness(h,k,install)
 if k=="fluid" then
  if not install then
   return not h.fluid and "ATF empty   /   E with a refill at this cap" or (h.lost096 or 0)>=40 and "ATF barely wets the stick" or (h.lost096 or 0)>=10 and "ATF below the full mark" or h.fluid>=60 and "ATF dark   /   Burnt smell" or "ATF full   /   Red and clear"
  end
  if h.fluid and (h.lost096 or 0)<10 then return "ATF already full" end
  if not tight(h,"pan") then return "Seat and tighten the pan first" end
  if not tight(h,"drain") then return "Tighten the drain plug first" end
 elseif k=="pan" then
  if not h.filter then return "Press the ATF filter into its seal first" end
  if h.fluid then return "Drain ATF at the silver hex plug first" end
 elseif k=="filter" then
  if h.pan then return "Remove the pan first" end
  if not tight(h,"valve") then return "Fit and secure the valve body first" end
 elseif k=="valve" then
  if h.filter then return "Pull the filter first" end
  if not tight(h,"pump") then return "Fit and secure the front pump first" end
 elseif k=="pump" then
  if h.valve then return "Remove the valve body under the filter first" end
  if not h.clutch then return "Seat the clutch drum first" end
 elseif k=="clutch" and h.pump then return "Remove the pump from the converter end first" end
end
local function fluid(h)
 if not h.fluid then return "ATF drained" end
 return h.fluid>=60 and "Dark ATF with friction debris" or "Red ATF"
end
local function attached(h,k)
 if not h[k] then return "Empty seat   /   Fit "..names[k] end
 if counts[k] and not loose(h,k) then
  local _,n=h[k]:gsub("[123]","")
  return "Loosen "..n.." remaining bolt"..(n==1 and "" or "s")
 end
end
local function advance(S,c,n,h)
 store(c,n,h)
 if c.core090 then
  c.core090.coreAuto090=h
  c.core090.coreWear090=wear(c,n)
  c.core090.label=c.core090.label:gsub(" / %d+%% wear$",function() return string.format(" / %.0f%% wear",wear(c,n)) end)
 end
 if fitted(c,n) then c.driveRev160=((c.driveRev160 or 0)+1)%2147483648 end
 S.dirtyBench1000,S.wake10,S.visualChange=true,true,true
end
local function atBench(S,n)
 for id,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
  if id~=S.grip10 and o.drive240==code(n) and not o.haul390 then return true end
 end
end
local function accessible(S,c,n,k)
 if not S.data.bay1000 or not shadetree_bay1000 then return "Open the workshop first" end
 if S.lifting then return "Wait for the lift" end
 if not fitted(c,n) then
  if not c.core090 and not atBench(S,n) then return "Lay the transmission down" end
  if (k=="pump" or k=="clutch") and c.core090 and c.core090.conv186 then return "The converter sits in front of the pump" end
  if (k=="pump" or k=="clutch") and not c.core090 then
   for _,o in pairs(S.data.bay1000.items) do
    if o.drive240==code(n) and o.conv186 then return "The converter sits in front of the pump" end
   end
  end
 elseif not S.under or not shadetree_undercar.supported060(S.under) then return "Raise the car to reach the automatic" 
 elseif S.under.transJack then return "Roll the transmission jack clear of the pan"
 elseif k=="pump" or k=="clutch" or k=="valve" then return "Set the transmission down to work on the internals" end
end
function A.use(S,c,key,delta,o)
 c,key=box(S,c,key)
 if not c then return false,"Aim at a loose transmission" end
 local n,k,j=decode(key)
 if not n or not c.owned[code(n)] then return false,"Aim at the transmission" end
 local why=accessible(S,c,n,k)
 if why then return false,why end
 local h=get(c,n)
 if o then
  if not A.validItem(o) or not o.at060 or o.at060~=k or j or o~=S.data.bay1000.items[S.grip10] then return false,"Aim at the matching seat" end
  if h[k] and not (k=="fluid" and (h.lost096 or 0)>=10) then return false,k=="fluid" and "ATF already full" or "Seat occupied" end
  why=readiness(h,k,true)
  if why then return false,why end
  local w=o.wear060
  if k=="filter" then h.filter=w
  elseif k=="clutch" then h.clutch=true;setWear(c,n,w)
  elseif k=="fluid" then
   -- Topping up thins used fluid. It does not renew it.
   h.fluid=h.fluid and h.fluid*(1-h.lost096*.01) or 0;h.lost096=nil
  else h[k]=full(k,0) end
  S.data.bay1000.items[S.grip10],S.grip10=nil,nil
  advance(S,c,n,h)
  return true,names[k]..(counts[k] and " seated   /   Scroll up to secure" or k=="fluid" and "   /   Filled" or " seated")
 end
 if S.grip10 or S.under and S.under.hand then return false,"Set down the part first" end
 if j then
  if not h[k] or k=="drain" and not h.pan then return false,"Fit the part first" end
  if k~="drain" then
   why=readiness(h,k,false)
   if why then return false,why end
  end
  if delta==0 then return false,"Scroll to turn the fastener" end
  local tools=shadetree_tools1000
  if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
  local level=progress(h,k,j)
  local ok,msg,step=tools.check(S.data,"under",key,delta,level,S.inspect105)
  if ok then
   if step~=0 then
    h[k]=h[k]:sub(1,j-1)..(level+step)..h[k]:sub(j+1)
    if k=="drain" and level+step==0 and h.fluid then
     msg=fluid(h).." drained   /   Loosen the pan bolts or refill after sealing"
     h.fluid,h.lost096=false,nil
    end
    advance(S,c,n,h)
   end
   S.stroke106={age=0,delta=delta,kind="under",id=key}
   if shadetree_sound500 then shadetree_sound500.play("socket") end
  end
  return ok,msg
 end
 if k=="fluid" then return false,readiness(h,k,false) end
 if delta~=0 then return false,"E   Lift the part" end
 why=readiness(h,k,false) or attached(h,k)
 if why then return false,why end
 local w=k=="clutch" and wear(c,n) or k=="filter" and h.filter or k=="pan" and math.max(h.filter or 0,wear(c,n)) or 0
 local v=item(k,w)
 local ok,msg=shadetree_bay1000.carry340(S,nil,v)
 if not ok then return ok,msg end
 h[k]=false
 if k=="clutch" then setWear(c,n,0) end
 advance(S,c,n,h)
 return true,names[k].."   /   E   Set down   /   Alt I   Inspect"
end


local panSeats={{-.126,-.11},{-.126,0},{-.126,.11},{0,.152},{.126,.11},{.126,0},{.126,-.11},{0,-.152}}
local valveSeats={{-.082,-.116},{-.082,.116},{.082,.116},{.082,-.116}}
-- Same socket and geometry calculations for the installed transmission and
-- for an upside-down case resting on a bench. Captive bolts back out 14 mm.
local function draw(c,n,h,origin,rot,put,t,bench)
 local base="at"..n.."_"
 local Y,Z=rot*vec3(0,1,0),rot*vec3(0,0,1)
 local down=quatFromDir(Y,Z*(-1))
 local nose=quatFromDir(Z,Y)
 local function at(x,y,z) return origin+rot*vec3(x,y,z) end
 local function place(k,m,p,q) put(base..k,m,p,q or rot) end
 local function aim(k,v) if t then t[base..k]=v end end
 local function bolt(k,j,seat)
  local a=k=="pump" and Y or Z*(-1)
  local pos=seat+a*((3-progress(h,k,j))*.0047)
  place(k..j,"at060Bolt",pos,k=="pump" and nose or down)
  aim(k..j,pos+a*.013)
 end
 place("case","at060Case"..n,origin)
 if h.clutch then place("clutch",look180("clutch",wear(c,n)),at(0,.157,0),nose) end
 if h.pump then
  place("pump",mesh("pump"),at(0,.302,0),nose)
  if bench then
   aim("pump",at(0,.324,0))
   for j=1,6 do
    local a=(j-1)*math.pi/3
    bolt("pump",j,at(.10*math.cos(a),.314,.10*math.sin(a)))
   end
  end
 elseif bench then
  aim("clutch",at(0,h.clutch and .24 or .180,0))
  if h.clutch then aim("pump",at(-.083,.302,.023)) end
 end
 if h.valve then
  place("valve",mesh("valve"),at(0,.077,-.125))
  if not h.filter then
   if bench then for j,xy in ipairs(valveSeats) do bolt("valve",j,at(xy[1],.077+xy[2],-.144)) end end
   aim("valve",at(0,.077,-.15))
   if tight(h,"valve") then aim("filter",at(.043,.041,-.149)) end
  end
 elseif tight(h,"pump") then aim("valve",at(0,.077,-.123)) end
 if h.filter then
  place("filter",look180("filter",h.filter),at(0,.077,-.15))
  if not h.pan then aim("filter",at(0,.077,-.167));aim("pan",at(-.106,.049,-.128)) end
 end
 if h.pan then
  place("pan",mesh("pan"),at(0,.077,-.129))
  aim("pan",at(0,.077,-.195))
  aim("fluid",at(-.062,.002,-.205))
  bolt("drain",1,at(.062,.159,-.199))
  for j,xy in ipairs(panSeats) do bolt("pan",j,at(xy[1],.077+xy[2],-.138)) end
 end
end
function A.under(S,c,origin,rot,put,t)
 local n=c.gearbox
 draw(c,n,get(c,n),origin,rot,put,t,false)
end
-- Indexed per bay redraw. A loose drivable box on the pallet or truck uses
-- the standard outer model. Work starts when it's put on a surface in the shop.
function A.loose(S,id,o,p,q,show)
 if o.at060 then
  if S.grip10~=id or not S.inspect105 then return false end
  local f=core_camera.getForward()
  local high=vec3(0,0,1)
  if math.abs(f.z)>.97 then high=vec3(0,1,0) end
  local right=f:cross(high):normalized()
  high=right:cross(f):normalized()
  local angle=o.yaw or 0
  local axis=high*math.cos(angle)+right*math.sin(angle)
  local front=(o.at060=="filter") and f or f*(-1)
  local dist=({joint=.32,pan=.54,fluid=.48,clutch=.36,pump=.36,filter=.32,valve=.44,gear=.48,gasket=.5})[o.at060]
  local at=core_camera.getPosition()+f*dist
  local rot=quatFromDir(axis,front)
  if o.at060=="fluid" or o.at060=="gear" then rot=quatFromDir(f,axis) end
  local g=shadetree_bounds1000[o.model]
  local m=A.look180(o)
  show("part"..id.."_"..m,m,at-rot*vec3(0,0,g.z+g.h*.5),rot)
  return true
 end
 local n=o.drive240 and tonumber((o.coreSku090 or o.drive240):match("^gearbox([4-6])$"))
 local c=n and S.data.business and S.data.business.car500
 if n and o.coreSku090 then c=subject(c,o) end
 if not c or c.gearbox==n or not c.owned[code(n)] or o.haul390 or not o.x or not S.centre then return false end
 if shadetree_delivery170 and shadetree_delivery170.inside(o.x,o.y) then return false end
 local held=id==S.grip10
 local h=get(c,n)
 if held and not issue(h) then return false end
 local forward=quatFromEuler(0,0,o.yaw or 0)*S.rot*vec3(0,1,0)
 if o.across240 then forward=quatFromEuler(0,0,o.yaw or 0)*S.rot*vec3(1,0,0) end
 local rot=quatFromDir(forward,vec3(0,0,-1))
 local centre=held and p or S.centre+S.rot*vec3(o.x,o.y,o.z+.119+(o.bell186 and .075 or 0))
 if not held then S.atPose186=S.atPose186 or {};S.atPose186[id]={centre,rot} end
 local function place(k,m,x,r) show("svc"..id..k..m,m,x,r) end
 if not held then
  if not S.atBench060 then S.atBench060,S.atNose060={},{} end
  S.atNose060[o.coreSku090 and id or n]=forward
 end
 local targets=not held and (o.coreSku090 and {} or S.atBench060)
 draw(c,n,h,centre,rot,place,targets,true)
 if targets and o.coreSku090 then
  for k,p in pairs(targets) do S.atBench060[k.."@"..id]=p end
 end
 return true
end
local function shortLabel(S,c,key)
 c,key=box(S,c,key)
 if not c then return end
 local n,k,j=decode(key)
 if not n then return end
 local block=accessible(S,c,n,k)
 if block then return block end
 local h=get(c,n)
 if j and h[k] then
  local level=progress(h,k,j)
  local tools=shadetree_tools1000
  if not tools then return "Tab   Choose a wrench" end
  if S.inspect105 then return tools.inspect("under",key) end
  return tools.line194(S,"under",key,level,{name=A.title(key),why=readiness(h,k,false)})
 end
 if k=="fluid" then return readiness(h,k,false) end
 if not h[k] then return "E with "..names[k].." to fit" end
 local why=readiness(h,k,false)
 if why then return names[k].."   /   "..why end
 if counts[k] and not loose(h,k) then
  local remaining=counts[k]-count(h,k)
  return names[k].."   /   "..(remaining==0 and "Scroll down on bolts" or remaining.." bolts unsecured")
 end
 return "E   Remove "..names[k]
end
A.label=shortLabel
-- Separate bench target set avoids requiring chassis mode to work on the
-- loose box. Only the exposed service faces, not the tail, capture input.
local function aim(S,eye,f,t,part)
 if not t then return end
 local best,score
 for key,p in pairs(t) do
  local n,k,j=decode(key)
  if n and (not part or k==part and not j) then
   local v=p-eye
   local d=f:dot(v)
   -- An intact case hides the far side. Grip the tail without selecting
   -- pump bolts through the casting. The sump faces up on the bench.
   local visible=true
   local nose=key:match("@(.+)$") or n
   if t==S.atBench060 and S.atNose060 and S.atNose060[nose] then
    if k=="pump" or k=="clutch" then visible=v:dot(S.atNose060[nose])<0
    else visible=v.z<0 end
   end
   if visible and d>.03 and d<2.4 then
    local err=(v-f*d):length()
    local radius=part and .135 or j and .028 or .044
    local s=err/radius+.034*d
    if err<radius and (not best or s<score) then best,score=key,s end
   end
  end
 end
 if best and castRayStatic and (t[best]-eye):length()>castRayStatic(eye,f,3)+.1 then return end
 return best,best and t[best]
end
function A.seat(S,eye,f,o)
 if o.at060=="joint" then
  local near={}
  for key,p in pairs(S.joint068 or {}) do
   if tostring(key):match("@[12]$") then near[key]=p end
  end
  local key=shadetree_service.aim(S,eye,f,near,.103)
  return key,key and near[key]
 end
 local rear=shadetree_undercar and shadetree_undercar.drive186
 if rear and rear.seats[o.at060] then
  local seat=rear.seats[o.at060]
  local p=S.under and S.underTargets and S.underTargets[seat]
  if p and shadetree_service.aim(S,eye,f,{[seat]=p},.09) then return seat,p end
  return
 end
 local key,pos=aim(S,eye,f,S.atBench060,o.at060)
 if key then return key,pos end
 if S.under then return aim(S,eye,f,S.underTargets,o.at060) end
end
function A.target(S,eye,f)
 return aim(S,eye,f,S.atBench060)
end
function A.bay(S,eye,f,cmd,delta)
 if S.hand or S.carry or S.hold or S.under and S.under.hand then return end
 local o=S.data.bay1000.items[S.grip10]
 local running=shadetree_service600 and shadetree_service600.running090
 if running and o and not S.inspect105 then
  local ok,msg=running.bay(S,eye,f,o,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 local oil=shadetree_maintenance and shadetree_maintenance.oil090
 if oil and o and (not cmd or cmd=="use" and delta==0) then
  local ok,msg=oil.bay(S,o,eye,f,cmd)
  if ok~=nil then return ok,msg end
 end
 local engine=shadetree_coach600 and shadetree_coach600.engine090
 if engine and engine.bay then
  local ok,msg=engine.bay(S,eye,f,o,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 if o and o.ticket080 and shadetree_service600 and shadetree_service600.brake080 then
  return shadetree_service600.brake080.bay(S,eye,f,o,cmd,delta)
 end
 local bench=shadetree_running600 and shadetree_running600.bench080
 if bench and not S.inspect105 then
  local ok,msg=bench.bay(S,eye,f,o,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 local rear=shadetree_undercar and shadetree_undercar.drive186
 if rear then
  local ok,msg=rear.bay(S,eye,f,o,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 if o and not o.at060 then return end
 local c=S.data.business and S.data.business.car500
 if not c then return end
 local hint=not cmd
 if o then
  if S.inspect105 then
   if hint then return o.label,"Scroll   Turn   /   Release Alt I to fit" end
   if cmd=="use" then return false,"Release Alt I to fit or place" end
   return
  end
  local key,pos=A.seat(S,eye,f,o)
  if o.at060=="joint" then
   local id,which
   if key then id,which=key:match("^(.-)@([12])$") end
   local shaft=id and S.data.bay1000.items[id]
   local sku=shaft and (shaft.coreSku090 or shaft.drive240)
   if shaft and shaft.coreSku090 then
    if shaft.broken090 then return false,"This tube cannot take new joints" end
    c=subject(c,shaft)
   end
   if not (sku and c.owned[sku] and sku:match("^shaft[123]$")) then
    if hint then return o.label,"E   Set down   /   Aim at either yoke on a loose shaft" end
    return
   end
   if not hint and cmd~="use" and cmd~="scroll" and cmd~="wheelFallback" then return end
   local ready=c.shaft~=tonumber(sku:sub(-1)) and not c.spare[sku]
   local work=shaft.joints080 or {}
   local endKey=which=="1" and "front" or "rear"
   local n=work[endKey] or 0
   local other=which=="1" and "rear" or "front"
   local steps={"E   Remove rings and line up clamp","Scroll up   Press old cups out","E   Center new cross and cups",
    "Scroll up   Seat caps in yoke","Scroll down   Release clamp","E   Fit retaining rings","Done   /   Move to the other yoke"}
   local text=ready and steps[n+1] or "These joints stay in"
   if hint then return (which=="1" and "Front yoke" or "Rear yoke"),text end
   if not ready or not A.validItem(o) or n==6 then return false,text end
   if n==0 and work[other] and work[other]<6 then return false,"Finish the clamped joint first" end
   local scroll=(cmd=="scroll" or cmd=="wheelFallback")
   if scroll and (n==1 or n==3) and delta>0 or scroll and n==4 and delta<0 or
      cmd=="use" and delta==0 and (n==0 or n==2 or n==5) then
    work[endKey]=n+1
   else return false,text end
   shaft.joints080=work
   S.dirtyBench1000=true;S.wake10=true
   if shadetree_systems then shadetree_systems.sound("metal") end
   if work.front~=6 or work.rear~=6 then return true,steps[n+2] end
   if shaft.coreSku090 then
    shaft.coreWear090=0
   else c.used[sku]=0 end
   shaft.joints080=nil
   S.data.bay1000.items[S.grip10]=nil
   S.grip10=nil
   return true,"U-joints replaced   /   Fit and check play"
  end
  if not hint and (cmd~="use" or delta~=0) then return end
  if key then
   if hint then
    local n,k=decode(key)
    c=box(S,c,key)
    if not c then return end
    local h=get(c,n)
    local why=accessible(S,c,n,k) or readiness(h,k,true) or (h[k] and "Seat occupied")
    if debugDrawer and debugDrawer.drawSphere and ColorF then
     debugDrawer:drawSphere(pos,.012,why and ColorF(1,.5,.1,.95) or ColorF(.12,1,.4,.95))
    end
    return o.label,why or (k=="fluid" and "E   Refill transmission" or "E   Fit on transmission")
   end
   return A.use(S,c,key,0,o)
  end
  if hint then
   local extra=o.at060=="fluid" and "Red cap on pan" or o.at060=="clutch" and "Drum behind pump" or "Alt I   Inspect"
   return o.label,"E   Set down   /   "..extra
  end
  return
 end
 if S.under and shadetree_direct1000.tied192(S) then return end
 local key=aim(S,eye,f,S.atBench060)
 if not key then return end
 if hint then return "Automatic",shortLabel(S,c,key) end
 if cmd=="use" and delta==0 or (cmd=="scroll" or cmd=="wheelFallback") and A.spec(key) then
  return A.use(S,c,key,delta)
 end
end
return A

