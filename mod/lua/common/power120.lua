-- 0.12.0 Horsepower Wars: 177 street Roots kit and wet-kit upgrades.
-- Game calibration, not tuning advice. See docs/PowerHooks120.md.
-- GE functions take the save table d. The vehicle functions (configure,
-- nitrous) use no GE globals so stgCarb can require this file directly.
local M={}
local fmt,min,max=string.format,math.min,math.max
local function clip(x) return max(0,min(1,x)) end
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end

-- Wet-kit hardware. Each is a physical part, see stgNitrous186.
-- needs: wet-kit item that must be fitted first. mesh: workshop model name.
local parts={
 {"prog","Progressive controller",389,"switch","p12prog","Pulses both solenoids from a soft start to full shot. Mounts beside the arming panel."},
 {"purge","Purge kit",149,"line","p12purge","Tee and solenoid in the blue feed, button on the panel. Clears vapor so the first hit is liquid."},
 {"heater","Bottle heater",179,"bottle","p12heater","Strap-on pad with a pressure switch, rocker on the panel. Holds the bottle near 88°F."},
 {"blanket","Bottle blanket",59,"bottle","p12blanket","Insulated wrap. Slows heat loss and sun soak."},
 {"gauge","Bottle pressure gauge",49,"bottle","p12gauge","Reads at the bottle valve. Target 900–950 psi."},
 {"safety","Activation safety",219,"switch","p12safety","Cuts the solenoids on low bottle pressure, lean, knock or overheat. Lift and reapply to reset."}
}
M.parts=parts
local function wet() return shadetree_performance and shadetree_performance.wet186 end
local index={}
for i,r in ipairs(parts) do index[r[1]]=i end
-- Loose carryable descriptors for a bay or carry hook. Metres and kilograms.
M.loose={
 prog={model="p12prog",label="Progressive controller",w=.14,l=.1,h=.04,mass=.6},
 purge={model="p12purge",label="Purge kit",w=.12,l=.09,h=.06,mass=.5},
 heater={model="p12heater",label="Bottle heater",w=.2,l=.16,h=.03,mass=.7},
 blanket={model="p12blanket",label="Bottle blanket",w=.3,l=.2,h=.05,mass=.5},
 gauge={model="p12gauge",label="Bottle gauge",w=.07,l=.07,h=.09,mass=.3},
 safety={model="p12safety",label="Activation safety",w=.12,l=.08,h=.04,mass=.3}
}
-- Set art[mesh]=true once a model exists. Diagnosis only spawns listed art.
M.art={p12prog=true,p12safety=true,p12purge=true,p12gauge=true,p12heater=true,p12blanket=true}
M.ambient=75

-- Saturated N2O vapor pressure, °F to psi.
local vapor={{20,388},{30,435},{40,500},{50,570},{60,650},{70,745},{80,850},{85,905},{90,965},{97,1050},{120,1050}}
function M.pressure(f)
 if f<=vapor[1][1] then return vapor[1][2] end
 for i=2,#vapor do
  local a,b=vapor[i-1],vapor[i]
  if f<=b[1] then return a[2]+(b[2]-a[2])*(f-a[1])/(b[1]-a[1]) end
 end
 return vapor[#vapor][2]
end

function M.new()
 local n={owned={},on=false,start=4,ramp=15,bottleF=M.ambient,line=.4,purges=0,loose={}}
 for _,r in ipairs(parts) do n[r[1]]=false end
 return n
end
local function needs(p,r) return p[r[4]] end
function M.valid(p)
 local n=p.n120
 if n==nil then return true end
 if type(n)~="table" or type(n.owned)~="table" or type(n.loose)~="table" or type(n.on)~="boolean"
 or not int(n.start,2,10) or not int(n.ramp,5,40) or not int(n.purges,0,1e9)
 or type(n.bottleF)~="number" or not (n.bottleF>=20 and n.bottleF<=120)
 or type(n.line)~="number" or not (n.line>=0 and n.line<=1) then return false end
 for k,v in pairs(n.owned) do if v~=true or not index[k] or not p.kit then return false end end
 for k,v in pairs(n.loose) do if v~=true or not n.owned[k] or n[k] then return false end end
 for _,r in ipairs(parts) do
  local on=n[r[1]]
  if type(on)~="boolean" or on and not (n.owned[r[1]] and needs(p,r)) then return false end
 end
 return not n.on or n.heater
end
local function state(p)
 p.n120=p.n120 or M.new()
 return p.n120
end
-- Removing a wet-kit item that carries one of these parts.
function M.blocks(p,k)
 local n=p.n120
 if not n or not p[k] then return end
 for _,r in ipairs(parts) do
  if r[4]==k and n[r[1]] then return "Remove "..r[2]:lower().." first" end
 end
end
function M.exchanged(p)
 local n=p.n120
 if n then n.bottleF=M.ambient;n.line=.4 end
end

-- Laptop rows. Families match desk500 ("roots" -> boost, "nitrous").
M.modeRow="Activation mode"
M.second196="Second wet plate"
local kit177={
 {"Cascade 177 street kit",1890,"r6Case3","177 ci per turn on its own intake manifold. One 4V on top, 75% overdrive snout. Less boost, heat and drive loss than the 6-71. Rated 10,800 rotor rpm. Runs clean on a stock 353 at 34° total timing."},
 {"177 street snout",0,"r6Snout3","75% overdrive. Included with the 177 kit. Inside the rotor rating to 6,100 rpm on the 32T crank."},
 {"177 hot snout",119,"r6Snout4","90% overdrive. More boost everywhere. Passes the rotor rating above 5,600 rpm, or 4,500 with the 40T crank, and eats belts."}
}
M.kit177=kit177
function M.rows(d)
 local P=shadetree_performance
 local p=d.performance or P.new()
 local b,n=p.roots,p.n120
 local rows={}
 local function add(family,name,price,spec,tip,mesh,action)
  rows[#rows+1]={family=family,name=name,label=name,price=price,spec=spec,tip=tip,detail=tip,mesh=mesh,action=action,value=price and "$"..price or spec,lines={spec,tip}}
 end
 for i,r in ipairs(kit177) do
  local paid=b and (i==1 and b.owned.s3 or i==2 and b.owned.s3 or i==3 and b.owned.small)
  local active=b and (i==1 and b.size==3 or i>1 and b.upper==i+1)
  local staged=b and (i==1 and b.staged==3 or i>1 and (b.top3 or 3)==i+1)
  local status=active and "Fitted" or staged and "Staged" or paid and "On rack" or i>1 and not (b and b.owned.s3) and "Kit required" or "Available"
  local price=not paid and r[2]>0 and r[2] or nil
  add("roots",r[1],price,"Roots   /   "..status,r[4],r[3],price and "Buy + stage" or "Stage")
 end
 for _,r in ipairs(parts) do
  local k=r[1]
  local owned=n and n.owned[k]
  local status=n and n[k] and "Fitted" or n and n.loose[k] and "Loose" or owned and "On rack" or not p.kit and "Wet kit required" or "In stock"
  add("nitrous",r[2],not owned and r[3] or nil,"Wet kit   /   "..status,r[6],r[5],owned and "Inspect" or "Buy + stage")
 end
 add("nitrous",M.second196,not p.twin196 and 389 or nil,"Wet kit   /   "..(p.twin196 and (wet() and wet().on(p,"plateR") and "Fitted" or "On rack") or not p.kit and "Wet kit required" or "In stock"),
  "For the 6-71 and 8-71. A plate for under the second carburetor, longer studs, two gaskets and a tube from each solenoid. Its own pair of 50 hp jets adds to the first. The biggest jets on a blower want the street fuel pump and the electric booster.",p.twin196 and "p5plateB196" or "p5plate",p.twin196 and "Inspect" or "Buy + stage")
 rows[#rows].image140="wet140"
 -- 0.17.0 saved activation mode. Last row, so earlier slots keep their index.
 if p.kit then
  add("nitrous",M.modeRow,nil,"Wet kit   /   "..(p.auto and "Automatic WOT" or "Manual button"),
   "Manual sprays while Alt B is held. Automatic sprays at wide-open throttle once armed. Both keep the bottle, rpm, throttle, fuel and safety limits.",nil,p.auto and "Use manual button" or "Use automatic WOT")
 end
 return rows
end
function M.buy(d,i)
 local P=shadetree_performance
 local p,biz=d.performance or P.new(),d.business
 if not P.valid(d) then return false,"Invalid selection" end
 local r=M.rows(d)[i]
 if not r then return false,"Invalid selection" end
 if r.name==M.modeRow then
  p.auto=not p.auto
  P.clearReadings(d)
  p.rev=p.rev%1000000000+1
  d.performance=p
  return true,"Activation   /   "..(p.auto and "automatic at wide-open throttle" or "manual button")
 end
 local b=p.roots
 if i==2 and not (b and b.owned.s3) or i==3 and not (b and b.owned.s3) then return false,"Order the 177 kit first" end
 if i>3 and not p.kit then return false,"Order wet plate kit first" end
 if r.name==M.second196 and p.twin196 then return true,r.name.."   /   "..r.spec end
 if r.price and biz and biz.economy then
  if biz.cash<r.price then return false,"Insufficient cash" end
  biz.cash=biz.cash-r.price
  table.insert(biz.journal,1,{name=r.name,spec="Speed shop / -$"..r.price,tip="Balance $"..biz.cash})
  if #biz.journal>40 then table.remove(biz.journal) end
 end
 if i==1 then
  b=b or P.newRoots();b.owned.s3=true;b.staged=3;require("stgBlower186").again(d);b.top3=b.top3 or 3
 elseif i==2 then b.top3=3
 elseif i==3 then b.owned.small=true;b.top3=4
 elseif r.name==M.second196 then wet().buySecond(p)
 else
  local n=state(p)
  n.owned[parts[i-3][1]]=true
 end
 if b then p.roots=b end
 d.performance=p
 return true,r.name.." staged"
end

-- Workshop interaction. Returns ok,msg,quiet. quiet keeps the vehicle run state.
local names={n2prog="prog",n2purge="purge",n2heater="heater",n2blanket="blanket",n2gauge="gauge",n2safety="safety"}
function M.use(d,p,key,delta)
 local n=p.n120
 if not n or not p.kit then return false,"Stage hardware at laptop" end
 if key=="n2button" then
  if delta~=0 then return false,"Use E" end
  return M.purge(d)
 elseif key=="n2heat" then
  if delta~=0 then return false,"Use E" end
  if not n.heater then return false,"Fit bottle heater first" end
  n.on=not n.on
  return true,n.on and "Bottle heater on" or "Bottle heater off",true
 elseif key=="n2ramp" or key=="n2prog" and delta~=0 then
  if not n.prog then return false,"Fit progressive controller first" end
  if delta==0 then return false,"Scroll to adjust" end
  local s=delta>0 and 1 or -1
  if key=="n2ramp" then n.ramp=max(5,min(40,n.ramp+s*5)) else n.start=max(2,min(10,n.start+s)) end
  return true,fmt("Start %d%%   /   ramp %.1f s",n.start*10,n.ramp/10),true
 end
 local k=names[key]
 if not k then return false,"Aim at hardware" end
 if delta~=0 then return false,"Use E to fit or remove" end
 local r=parts[index[k]]
 if not n.owned[k] then return false,"Stage "..r[2]:lower().." at laptop" end
 if n.loose[k] then return false,"Bring the "..r[2]:lower().." to the car" end
 if p.armed then return false,"Disarm at switch first" end
 if p.open and (k=="purge" or k=="gauge") then return false,"Close bottle valve first" end
 if not n[k] and not p[r[4]] then return false,"Fit "..(r[4]=="line" and "blue feed" or r[4]).." first" end
 n[k]=not n[k]
 if k=="heater" and not n[k] then n.on=false end
 return true,(n[k] and "Fitted " or "Removed ")..r[2]:lower()
end
-- Carry provision: take a rack part as a loose object, or return it.
function M.take(d,k)
 local n=d.performance and d.performance.n120
 if not n or not n.owned[k] or n[k] or n.loose[k] then return false end
 n.loose[k]=true
 return true,M.loose[k]
end
function M.give(d,k)
 local n=d.performance and d.performance.n120
 if not n or not n.loose[k] then return false end
 n.loose[k]=nil
 return true
end
-- Fit a part the player is carrying. On failure it stays loose.
function M.fitHeld(d,k)
 local p=d.performance
 if not M.give(d,k) then return false,"Not carrying that part" end
 local ok,msg=shadetree_performance.use(d,"n2"..k,0)
 if not ok then p.n120.loose[k]=true end
 return ok,msg
end
function M.purge(d)
 local p=d.performance
 local n=p and p.n120
 if not n or not n.purge then return false,"Fit purge kit first" end
 if not p.open or not p.line then return false,"Click   /   Nothing comes out" end
 if p.lb<=.05 then return false,"Bottle empty" end
 p.lb=max(0,p.lb-.04);n.line=1;n.purges=n.purges%1e9+1
 n.bottleF=max(20,n.bottleF-.4)
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("hose",.3,.82) end
 return true,"Purged   /   liquid at the solenoid",true
end

-- GE update. Call with game dt while the save is active. Returns true when the
-- vehicle should receive a fresh M.packet(d).
local sent=setmetatable({},{__mode="k"})
function M.update(d,dt,ambient)
 local p=d.performance
 local n=p and p.n120
 if not p or not p.kit or type(dt)~="number" or dt<=0 then return false end
 local W=wet()
 local changed=W and W.update(d,dt) or false
 if not n then return changed end
 ambient=ambient or M.ambient
 local live=shadetree_performance.status(d)
 local spray=(live.hp or 0)>0
 local dT=(ambient-n.bottleF)*(.0045-(n.blanket and .0027*(W and W.grip(d,"blanket") or 1) or 0))
 -- Pressure switch on the pad opens near 950 psi.
 if n.on and n.heater and p.bottle and n.bottleF<88 then dT=dT+.085*(W and W.grip(d,"heater") or 1) end
 if spray then dT=dT-.006*live.hp end
 n.bottleF=max(20,min(120,n.bottleF+dT*dt))
 n.line=spray and 1 or max(.35,n.line-dt*.006)
 local psi=math.floor(M.pressure(n.bottleF)/10+.5)*10
 local s=sent[d]
 if s~=psi then sent[d]=psi;return true end
 return changed
end
-- Vehicle config: psi,prog,start,ramp,purges,safety,line%. "nil" without 0.12 parts,
-- so legacy kits keep the 900 psi calibration. A kit with something loose adds
-- leak per 10000 lb/s, fuel %, nitrous %, bottle turned wrong 0-2, plain kit 0/1.
function M.packet(d)
 local p=d.performance
 local n=p and p.n120
 if not p or not p.kit or not d.service or d.service.stage~="vehicle" then return "nil" end
 local W=wet()
 local leak,fuel,gas,roll=0,100,100,0
 if W then leak,fuel,gas,roll=W.effect(d) end
 local extra=(leak>0 or fuel<100 or gas<100 or roll>0) and fmt(",%d,%d,%d,%d,%d",leak,fuel,gas,roll,n and 0 or 1) or ""
 if not n then return extra~="" and fmt("%q","900,0,10,5,0,0,100"..extra) or "nil" end
 return fmt("%q",fmt("%d,%d,%d,%d,%d,%d,%d",math.floor(M.pressure(n.bottleF)+.5),n.prog and 1 or 0,n.start,n.ramp,n.purges,n.safety and 1 or 0,math.floor(n.line*100+.5))..extra)
end

-- What the driver notices, worst first, never the cause or the fix.
-- Each {level 1 info / 2 caution / 3 stop, text, key, only above this rpm}.
function M.warnings(d)
 local P=shadetree_performance
 local p=d.performance
 local out={}
 if not p then return out end
 local v=P.status(d)
 local function add(l,k,t,rpm) out[#out+1]={l,t,k,rpm} end
 local n=p.n120
 if p.kit then
  if v.reason and v.reason:match("^Safety") then add(3,"cut","The nitrous cuts out") end
  if v.hp>0 and (v.lambda or 0)>.95 then add(3,"lean","The engine pops and surges on the spray") end
  if v.hp>0 and v.knock>.2 then add(3,"knockN","A sharp rattle from the engine on the spray") end
  if p.open and p.lb<2 then add(2,"lb",fmt("Nitrous bottle   /   %.1f lb left",p.lb)) end
  if n then
   local psi=M.pressure(n.bottleF)
   if p.open and psi<800 then add(2,"psi",fmt("Nitrous bottle   /   %.0f°F   /   %d psi",n.bottleF,psi)) end
   if n.purge and p.armed and n.line<.7 then add(1,"vapor","The spray comes in soft at first") end
   if n.prog and n.start>=8 then add(1,"hit","The spray comes in all at once") end
  end
 end
 local b=p.roots
 if b and b.size>0 then
  if v.iat>160 then add(2,"iat",fmt("Intake air   /   %.0f°F",v.iat)) end
  if v.boost>0 and v.knock>.2 then add(3,"knockB","A sharp rattle from the engine under boost") end
  if b.belt and b.wear>75 then add(2,"chirp","The blower belt chirps under load") end
  if v.slip>.18 then add(2,"slip","The blower belt squeals and the boost drops") end
  local a=b.size==3 and P.rootPacket(d)
  if a then
   local rpm=require("stgRoots600").limit(3)/a[15]
   if rpm<6000 then add(2,"rotor","The blower screams this high up",rpm) end
  end
 end
 table.sort(out,function(a,c) return a[1]>c[1] end)
 return out
end
-- One line at a time for the message box. The same one stays away for a minute,
-- another waits until the last has been read. seen belongs to one car.
function M.notice193(list,seen,now,rpm)
 if seen.last and now-seen.last<5 then return end
 for _,w in ipairs(list) do
  local key=w[3]
  if w[1]>=2 and (not w[4] or (rpm or 0)>=w[4]) and (not seen[key] or now-seen[key]>=60) then
   seen[key],seen.last=now,now
   return w[2]
  end
 end
end

-- 177 placement for the workshop. Mount-relative, matching the r6 offsets in
-- diagnosis. Provisional until r6Case3 art is measured.
M.offsets177={r6upper={0,.57,.056},r6idler={.115,.57,-.085},r6belt={-.06,.533,-.129},r6adapter={.112,-.076,.166},r6scoop={0,0,.36}}
-- Rear carb shift on the 177 adapter, mount-relative. The 6-71 uses {0,-.116,.185}.
M.carb177={0,0,.185}
-- 0.17.0 under-dash arming panel. The p5switch model keeps its bay origin,
-- so everything mounted on it is moved by the same offset. panel170 is the
-- model centre in that origin, cabin170 the panel centre in the car frame
-- (coach600 slot frame: x right, y forward, z up from the floor reference).
M.panel170={-.43,-.29,-.052}
M.cabin170={-.163,.129,.625}
M.dash170={switch=true,arm=true,retard=true,mode=true,n2prog=true,n2ramp=true,n2safety=true,n2heat=true,n2button=true}
function M.dash(o)
 local c,m=M.cabin170,M.panel170
 return c[1]+o[1]-m[1],c[2]-(o[3]-m[3]),c[3]+o[2]-m[2]
end
-- Wet-kit target offsets. mount: engine mount frame. trunk: bottle frame.
M.targets={n2prog={"mount",-.44,-.192,.036},n2ramp={"mount",-.404,-.19,.058},n2safety={"mount",-.541,-.282,.032},
 n2heat={"mount",-.482,-.32,.044},n2button={"mount",-.38,-.324,.044},n2purge={"mount",-.3,-.16,-.06},
 n2heater={"trunk",.11,0,.202},n2blanket={"trunk",0,0,.22},n2gauge={"trunk",-.245,.05,.17}}

function M.label(d,k)
 local p=d.performance
 local n=p and p.n120
 if not n then return "Stage hardware at laptop" end
 if k=="n2button" then return "E   Purge   /   "..fmt("%.1f lb",p.lb) end
 if k=="n2heat" then return fmt("E   Heater %s   /   bottle %.0f°F",n.on and "off" or "on",n.bottleF) end
 if k=="n2ramp" then return fmt("Scroll   ramp %.1f s",n.ramp/10) end
 if k=="n2prog" and n.prog then return fmt("Scroll   start %d%%   /   E remove",n.start*10) end
 if k=="n2gauge" and n.gauge then return fmt("Bottle %d psi   /   E remove",math.floor(M.pressure(n.bottleF)/10+.5)*10) end
 local r=parts[index[names[k] or ""] or 0]
 if not r then return "E" end
 return "E   "..(n[r[1]] and "Remove " or "Fit ")..r[2]:lower()
end

-- Vehicle side. configure keeps run state across resends. purges increments
-- refill the line and draw the purge from the vehicle's bottle mass.
function M.configure(n,cfg)
 if type(cfg)~="string" then return nil end
 local v={}
 for x in cfg:gmatch("[^,]+") do v[#v+1]=tonumber(x) end
 if #v~=7 and #v~=12 then return nil end
 for i=1,#v do if not v[i] then return nil end end
 if not n then n={t=0,trip=0,due=0,line=clip(v[7]/100),purges=v[5]} end
 if v[5]~=n.purges then n.due=n.due+1;n.line=1;n.purges=v[5] end
 n.psi=max(0,min(1100,v[1]));n.prog=v[2]==1;n.start=clip(v[3]/10);n.ramp=max(.5,v[4]/10);n.safety=v[6]==1
 n.leak=max(0,v[8] or 0)*.0001;n.fuel=clip((v[9] or 100)/100);n.gas=clip((v[10] or 100)/100);n.roll=v[11] or 0;n.plain=v[12]==1
 return n
end
-- Call after stgCarb computes s.reason and before flow. s.lambda and s.knock
-- are the previous step's values. Returns N2O gate, fuel gate and reason.
function M.nitrous(n,s,dt,rpm,throttle,heat)
 if n.due>0 then s.lb=max(0,s.lb-.04*n.due);n.due=0 end
 if (n.leak or 0)>0 and s.a and s.a[4]==1 then s.lb=max(0,s.lb-n.leak*dt) end
 local reason=s.reason
 if n.trip>0 then
  -- Automatic mode (a[3]==2) has no button, so only a lift resets the trip.
  if throttle<.5 or not (s.held or s.a and s.a[3]==2) then n.trip=0 elseif reason==8 then reason=n.trip end
 end
 if reason==8 and n.safety then
  local iat=s.blower and s.blower.iat or s.turbo and s.turbo.b and s.turbo.b.iat or 0
  local trip=s.psi<600 and 14 or ((heat or 0)>14 or iat>71) and 12 or (s.lambda or .875)>.98 and 11 or (s.knock or 0)>.35 and 13 or 0
  if trip>0 then n.trip=trip;reason=trip end
 end
 if reason==8 then
  n.t=n.t+dt;n.line=min(1,n.line+dt*1.6)
 else
  n.t=0;n.line=max(.35,n.line-dt*.006)
 end
 local gate=n.prog and n.start+(1-n.start)*clip(n.t/n.ramp) or 1
 if n.plain then n.line=1 end
 -- With the pickup tube on the wrong side the liquid runs away from it as soon
 -- as the car goes. A full bottle hides that, a half empty one does not.
 local gas=n.gas or 1
 if (n.roll or 0)>0 and s.lb<(n.roll==1 and 4.5 or 7.5) then
  n.gulp=(n.gulp or 0)+dt*9
  gas=gas*(.30+.25*math.sin(n.gulp))
 end
 -- Vapor in the feed thins the first hit. Fuel still flows, so it runs rich.
 return gate*(.45+.55*n.line)*gas,gate*(n.fuel or 1),reason
end
return M
