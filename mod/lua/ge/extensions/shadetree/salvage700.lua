-- Shadetree 0.7.0 Pick-n-Pull. Four Barstow donors stand on the rows each
-- week and turn over Monday at midnight on the shop clock. Every part is
-- inspected and pulled by hand in the yard, then paid for at the counter and
-- handed to the system that owns it. Rotation follows the clock and a fixed
-- seed, so no laptop page or classifieds refresh can reroll the rows.
-- State lives in business.yard700 and travels with the shop, not the car.
local M={}
local donor=extensions and require("stgDonor094") or dofile("mod/lua/common/stgDonor094.lua")
local LIMIT=2147483647
local SEED,WEEK,TRUCK,RIDE,HAUL,JUNK,MAXSHIP=7001,10080,35,120,.75,25,24
local fmt,floor,min,max=string.format,math.floor,math.min,math.max

local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function round5(x) return floor(x/5+.5)*5 end
local function clamp(x,a,b) return min(b,max(a,x)) end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end
local function restore(d,backup)
 for k in pairs(d) do d[k]=nil end
 for k,v in pairs(backup) do d[k]=v end
end
local function rng(seed,n)
 local s=(floor(seed)%LIMIT*48271%LIMIT+floor(n)%LIMIT*69621+12345)%LIMIT
 if s==0 then s=1 end
 local function r(a,b)
  s=s*16807%LIMIT
  if a then return a+floor(s/LIMIT*(b-a+1)) end
  return s/LIMIT
 end
 for _=1,3 do r() end
 return r
end

-- Catalog -------------------------------------------------------------------
-- What a salvaged part becomes at home. Names and new prices follow the
-- owning module so a yard part is always the same item the shop sells.
local REFS={}
local function ref(key,kind,id,label,new,slot) REFS[key]={kind=kind,id=id,label=label,new=new,slot=slot} end
ref("hood2","body","hood2","Raised cowl hood",325)
ref("hood4","body","hood4","Twin scoop hood",340)
ref("bumper_F2","body","bumper_F2","Sport front bumper",220)
ref("grille2","body","grille2","Hidden lamp grille",245)
ref("spoiler1","body","spoiler1","Deck spoiler",195)
ref("steer2","body","steer2","Sport steering wheel",150)
ref("steer3","body","steer3","Three-spoke wheel",190)
ref("seat_FL2","body","seat_FL2","Driver racing bucket",475)
ref("radiator","sys","radiator","Aluminum radiator",275)
ref("battery","sys","battery","High reserve battery",155)
ref("auxShort","aux","auxShort","Shorty headers",245)
ref("auxLong","aux","auxLong","Long tube headers",435)
ref("auxClutch","aux","auxClutch","Clutch fan",126)
ref("auxFuel","aux","auxFuel","Street fuel pump",105)
ref("carb2","perf","carb2","550 vacuum 4V",175)
ref("carb3","perf","carb3","750 mechanical 4V",235)
ref("carb4","perf","carb4","850 mechanical 4V",274)
ref("runner2","perf","runner2","Long runner insert",178)
ref("runner3","perf","runner3","Short runner insert",225)
ref("cam1","top",1,"Factory hydraulic cam",129)
ref("cam2","top",2,"Tow & RV cam",169)
ref("cam3","top",3,"Street 268 cam",229)
ref("cam4","top",4,"Street / Strip cam",289)
ref("head6","top",6,"Factory iron head",295)
ref("head7","top",7,"Street alloy head",545)
ref("chain","bin",8,"Timing chain",68,74)
ref("oilpump","bin",10,"Oil pump",105,77)
ref("front2","chassis","front2","Rally street wheels",300)
ref("front3","chassis","front3","Five-spoke sport wheels",470)
ref("front4","chassis","front4","Front runners",320)
ref("rear2","chassis","rear2","Rally street wheels",300)
ref("rear3","chassis","rear3","Five-spoke sport wheels",470)
ref("rear4","chassis","rear4","Drag radials",590)
ref("gearbox2","chassis","gearbox2","5-speed manual",1075)
ref("gearbox4","chassis","gearbox4","3-speed automatic",825)
ref("gearbox5","chassis","gearbox5","Drag 4-speed auto",1900)
ref("clutch2","chassis","clutch2","Heavy duty clutch disc",225)
ref("clutch3","chassis","clutch3","Ceramic puck clutch disc",399)
ref("converter2","chassis","converter2","High stall converter",449)
ref("shaft2","chassis","shaft2","Alloy driveshaft",349)
ref("diff2","chassis","diff2","Limited slip carrier",590)
ref("diff3","chassis","diff3","Locked carrier",325)
ref("ratio308","chassis","ratio308","3.08 ring and pinion",260)
ref("ratio337","chassis","ratio337","3.37 ring and pinion",285)
ref("ratio373","chassis","ratio373","3.73 ring and pinion",310)
ref("ratio410","chassis","ratio410","4.10 ring and pinion",335)
ref("shock2","running","shock2","HD front dampers",140)
ref("shock3","running","shock3","Race front dampers",355)
ref("spring2","running","spring2","HD front springs",169)
ref("spring3","running","spring3","Race front springs",319)
ref("rearShock2","running","rearShock2","HD rear dampers",138)

-- 1.8.0: hard parts that go home as themselves, dents included.
ref("oilPan","loose","oilPan","Oil pan",64)
ref("oilPan2","loose","oilPan2","Baffled oil pan",189)
ref("mountL","loose","mountL","Left engine mount",24)
ref("mountR","loose","mountR","Right engine mount",24)

-- Pullable lots. Points sit in the coachwork frame: the hub origin used by
-- coach600 fields, +Y front, +Z up, -X driver. Append only, the yard truck
-- stores lot indices. A side suffix (_L, _FL) only waits on the same side.
ref("push530","bin",12,"Pushrod",15,1)
ref("beam056","bin",24,"Factory connecting rod",39,1)
ref("pump550","bin",17,"Water pump",48,1)
local LOTS={
 {id="hood",area="body",stock="Steel hood",after={},pts={{"hood","Hood",0,1.91,.84}}},
 {id="radiator",area="bay",stock="Factory radiator",after={"hood"},fee=6,pts={{"radiator","Radiator",0,2.09,.77}}},
 {id="fan",area="bay",stock="Fixed fan",after={"radiator"},pts={{"fan","Engine fan",0,1.97,.74}}},
 {id="battery",area="bay",stock="Factory battery",after={"hood"},fee=8,pts={{"battery","Battery",.62,1.78,.74}}},
 {id="carb",area="engine",stock="Factory 650 4V",after={"hood"},pts={{"carb","Carburetor",0,1.27,.915}}},
 {id="intake",area="engine",stock="Factory intake",after={"carb"},pts={{"intake","Intake manifold",0,1.28,.84}}},
 {id="headers",area="engine",stock="Cast manifolds",after={},pts={{"header_L","Left exhaust",-.48,1.26,.44},{"header_R","Right exhaust",.48,1.26,.44}}},
 {id="head_L",area="engine",heavy=true,after={"intake","headers"},pts={{"head_L","Left cylinder head",-.33,1.3,.72}}},
 {id="head_R",area="engine",heavy=true,after={"intake","headers"},pts={{"head_R","Right cylinder head",.33,1.3,.72}}},
 {id="chain",area="engine",after={"fan"},pts={{"chain","Timing chain",0,1.74,.6}}},
 {id="cam",area="engine",after={"intake","chain"},pts={{"cam","Camshaft",0,1.45,.7}}},
 {id="oilpump",area="engine",after={},pts={{"oilpump","Oil pump",0,1.38,.2}}},
 {id="fuelpump",area="engine",stock="Factory fuel pump",after={},pts={{"fuelpump","Fuel pump",.3,1.68,.44}}},
 {id="wheelsF",area="chassis",stock="Steel wheels",heavy=true,after={},pts={{"wheel_FL","Left front wheel",-.86,1.51,.31},{"wheel_FR","Right front wheel",.86,1.51,.31}}},
 {id="wheelsR",area="chassis",stock="Steel wheels",heavy=true,after={},pts={{"wheel_RL","Left rear wheel",-.86,-1.49,.31},{"wheel_RR","Right rear wheel",.86,-1.49,.31}}},
 {id="shocks",area="chassis",stock="OE dampers",after={"wheelsF"},pts={{"shock_FL","Left front damper",-.7,1.48,.62},{"shock_FR","Right front damper",.7,1.48,.62}}},
 {id="springs",area="chassis",stock="OE springs",after={"shocks"},pts={{"spring_FL","Left front spring",-.62,1.56,.5},{"spring_FR","Right front spring",.62,1.56,.5}}},
 {id="rearShocks",area="chassis",stock="OE rear dampers",after={"wheelsR"},pts={{"rshock_RL","Left rear damper",-.7,-1.42,.58},{"rshock_RR","Right rear damper",.7,-1.42,.58}}},
 {id="shaft",area="chassis",stock="Steel driveshaft",after={},pts={{"shaft","Driveshaft",0,-.35,.22}}},
 {id="gearbox",area="chassis",stock="4-speed manual",heavy=true,fee=12,after={"shaft"},pts={{"gearbox","Gearbox",0,.45,.28}}},
 {id="clutch",area="chassis",stock="Organic clutch disc",after={"gearbox"},pts={{"clutch","Clutch or converter",0,.86,.3}}},
 {id="diff",area="chassis",stock="Open carrier",heavy=true,fee=12,after={"shaft"},pts={{"diff","Differential carrier",0,-1.49,.3}}},
 {id="ratio",area="chassis",stock="2.83 gears",after={"diff"},pts={{"ratio","Ring and pinion",.12,-1.4,.36}}},
 {id="bumper_F",area="body",stock="Front bumper",after={},pts={{"bumper_F","Front bumper",0,2.18,.44}}},
 {id="grille",area="body",stock="Grille and lamps",after={},pts={{"grille","Grille",.36,2.08,.69}}},
 {id="spoiler",area="body",stock="Deck spoiler",after={},pts={{"spoiler","Deck spoiler",0,-2.48,1.04}}},
 {id="steer",area="cabin",stock="Steering wheel",after={},pts={{"steer","Steering wheel",-.44,.06,.81}}},
 {id="seat_FL",area="cabin",stock="Driver seat",after={},pts={{"seat_FL","Driver seat",-.43,-.56,.85}}}
}

-- The donor pool. Four stand on the rows each week. 0 is a stock part that
-- comes off for access but has no resale; a missing lot is gone from the car.
local POOL={
 {name="Earl's '71 Custom",short="Earl's Custom",tag="EARL",year=71,paint=2,base=70,bias={body=-45,cabin=-20,engine=10},
  story="Slid off County Road 9 into a culvert. Earl clipped the left front. He changed the oil every 3,000 miles.",
  parts={hood=0,radiator=0,fan=0,battery="battery",carb=0,intake=0,headers=0,head_L="head6",head_R="head6",chain="chain",cam="cam1",oilpump="oilpump",fuelpump=0,
   wheelsF=0,wheelsR=0,shocks=0,springs=0,rearShocks=0,shaft=0,gearbox="gearbox2",clutch="clutch2",diff=0,ratio="ratio308",bumper_F=0,steer=0,seat_FL=0}},
 {name="The Hendricks bracket car",short="Hendricks",tag="HNDX",year=74,paint=1,base=58,bias={engine=-25,chassis=10},
  story="Ran 11.9s at Alder for six seasons. Started smoking at the top end and got parked after a scrape out back.",
  parts={hood="hood4",radiator="radiator",fan=0,battery=0,carb="carb3",intake="runner3",headers="auxLong",head_L="head7",head_R="head7",chain="chain",cam="cam4",oilpump="oilpump",fuelpump="auxFuel",
   wheelsF="front4",wheelsR="rear4",rearShocks="rearShock2",shaft="shaft2",gearbox="gearbox5",clutch="converter2",diff="diff3",ratio="ratio410",steer="steer3",seat_FL="seat_FL2"}},
 {name="Darlene's barn find",short="Darlene's",tag="DARL",year=68,paint=8,base=45,bias={cabin=-35,body=25,engine=-10,bay=-15},
  story="Parked in a Joplin barn in 1989 with a cracked windshield. Mice moved into the seats. The chrome is perfect.",
  parts={hood=0,radiator=0,fan=0,battery=0,carb=0,intake=0,headers=0,head_L="head6",head_R="head6",chain="chain",cam="cam1",oilpump="oilpump",fuelpump=0,
   wheelsF=0,wheelsR=0,shocks=0,springs=0,rearShocks=0,shaft=0,gearbox=0,clutch=0,diff=0,ratio=0,bumper_F="bumper_F2",grille="grille2",steer="steer2",seat_FL=0}},
 {name="Cedar River flood car",short="Flood car",tag="FLOOD",year=76,paint=3,base=55,bias={bay=-35,engine=-25,cabin=-40,body=15},
  story="Sat to the door handles in the spring flood. The sheet metal is fine. Anything with a wire or a bearing is suspect.",
  parts={hood="hood2",radiator="radiator",fan="auxClutch",battery="battery",carb="carb2",intake=0,headers="auxShort",head_L="head6",head_R="head6",chain="chain",cam="cam2",oilpump="oilpump",fuelpump=0,
   wheelsF="front3",wheelsR="rear3",shocks="shock2",springs=0,rearShocks=0,shaft=0,gearbox=0,clutch=0,diff="diff2",ratio="ratio337",bumper_F=0,spoiler="spoiler1",steer=0,seat_FL=0}},
 {name="Hank's tow rig",short="Hank's rig",tag="HANK",year=72,paint=4,base=50,bias={chassis=5,engine=-5},
  story="Pulled a camper to Yellowstone every summer. Heavy duty everything and 190,000 miles on the clock.",
  parts={hood=0,radiator="radiator",fan="auxClutch",battery="battery",carb=0,intake=0,headers=0,head_L="head6",head_R="head6",chain="chain",cam="cam2",oilpump="oilpump",fuelpump="auxFuel",
   wheelsF=0,wheelsR=0,shocks="shock2",springs="spring2",rearShocks="rearShock2",shaft=0,gearbox="gearbox4",diff="diff2",ratio="ratio373",bumper_F=0,steer=0,seat_FL=0}},
 {name="Fresno repo",short="Repo",tag="REPO",year=78,paint=6,base=80,bias={},
  story="Repossessed with the keys in the ignition, auctioned twice and never collected. The auction sheet says it cranked with a jump but missed on one cylinder.",
  parts={hood=0,radiator=0,fan=0,battery="battery",carb="carb2",intake="runner2",headers="auxShort",head_L="head6",head_R="head6",chain="chain",cam="cam3",oilpump="oilpump",fuelpump=0,
   wheelsF="front3",wheelsR="rear3",shocks="shock3",springs="spring3",rearShocks=0,shaft=0,gearbox="gearbox2",clutch="clutch3",diff="diff2",ratio="ratio373",bumper_F="bumper_F2",steer="steer2",seat_FL="seat_FL2"}},
 {name="Abandoned winter project",short="Winter project",tag="WNTR",year=70,paint=7,base=72,bias={body=-30},
  story="Somebody's winter project, given up with the heads torqued and the receipts in the glovebox. No hood, no hope.",
  parts={radiator=0,fan=0,battery=0,carb="carb4",intake="runner3",headers="auxLong",head_L="head7",head_R="head7",chain="chain",cam="cam3",oilpump="oilpump",fuelpump="auxFuel",
   wheelsF=0,wheelsR="rear2",shaft="shaft2",gearbox="gearbox2",clutch="clutch2",diff="diff3",ratio="ratio410",spoiler="spoiler1",seat_FL=0}},
 {name="Lufkin fire car",short="Fire car",tag="FIRE",year=73,paint=9,base=60,bias={bay=-50,engine=-40,body=-20,chassis=15},
  story="Carburetor fire in a Lufkin parking lot. The front half cooked. The back half never knew.",
  parts={hood=0,radiator=0,fan=0,battery=0,carb="carb3",intake=0,headers=0,head_L="head6",head_R="head6",chain="chain",cam="cam1",oilpump="oilpump",
   wheelsF=0,wheelsR="rear4",rearShocks="rearShock2",shaft=0,gearbox="gearbox2",clutch="clutch2",diff="diff2",ratio="ratio373",spoiler="spoiler1",seat_FL=0}}
}
-- Append so old freight and donor records retain their lot numbers.
LOTS[#LOTS+1]={id="push530",area="engine",after={"intake"},pts={{"push530","Pushrod",.195,1.45,.76}}}
LOTS[#LOTS+1]={id="beam056",area="engine",after={"head_L","oilpump"},pts={{"beam056","Factory connecting rod",-.21,1.36,.42}}}
LOTS[#LOTS+1]={id="pump550",area="bay",after={"fan"},pts={{"pump550","Water pump",.12,1.758,.693}}}
-- added180 keeps these out of the title price, which older saves have signed.
LOTS[#LOTS+1]={id="oilpan",area="engine",added180=true,after={},pts={{"oilpan","Oil pan",0,1.22,.13}}}
LOTS[#LOTS+1]={id="mountL",area="engine",added180=true,after={"headers"},pts={{"mountL","Left engine mount",-.355,1.26,.465}}}
LOTS[#LOTS+1]={id="mountR",area="engine",added180=true,after={"headers"},pts={{"mountR","Right engine mount",.355,1.26,.465}}}
for _,L in ipairs(LOTS) do if L.id=="oilpump" then L.after={"oilpan"} end end
for _,P in ipairs(POOL) do
 P.parts.oilpan=P.short=="Hendricks" and "oilPan2" or "oilPan"
 P.parts.mountL,P.parts.mountR="mountL","mountR"
 P.parts.push530="push530"
 P.parts.beam056="beam056"
 P.parts.pump550="pump550"
 P.lots,P.points,P.byLot={},{},{}
 for li,L in ipairs(LOTS) do
  local v=P.parts[L.id]
  if v~=nil then
   local e={L=L,li=li,sale=v~=0 and assert(REFS[v],v) or nil}
   P.lots[#P.lots+1]=e;P.byLot[L.id]=e
   for j,p in ipairs(L.pts) do P.points[p[1]]={e=e,j=j,p=p} end
  end
 end
end
M.pool=#POOL

local WORDS={"Junk","Rough","Worn","Good","Excellent"}
local CLUES={
 engine={"Cracked through a port","Scored and sludged","Worn but straight","Light varnish, clean threads","Like new under the grime"},
 bay={"Rotted through","Corroded and seeping","Tired but working","Clean and tight","Barely used"},
 chassis={"Bent or seized","Rusty and rough to turn","Worn but serviceable","Solid, light surface rust","Paint marks still on it"},
 body={"Crushed","Dented and rusted through","Straight with dings","Good panel, light scratches","Show quality"},
 cabin={"Ruined","Torn and mouse eaten","Worn but complete","Clean","Like the showroom"}}
local function band(c) return c<JUNK and 1 or c<40 and 2 or c<60 and 3 or c<80 and 4 or 5 end

-- Clock and rotation -----------------------------------------------------------
local function now(d) return shadetree_clock600 and shadetree_clock600.minutes(d) or 0 end
local function week(d) return floor(now(d)/WEEK) end
local function roster(seed,w)
 local r,a=rng(seed,w),{}
 for i=1,#POOL do a[i]=i end
 for i=#a,2,-1 do local j=r(1,i);a[i],a[j]=a[j],a[i] end
 return {a[1],a[2],a[3],a[4]}
end
local function blank(w,seed)
 local y={v=1,seed=seed or SEED,week=w,gate=false,ship={},donors={}}
 y.roster=roster(y.seed,w)
 for i=1,4 do y.donors[i]={seen={},pulled={},sold={}} end
 return y
end
-- Unpaid parts go back on the cars. The truck keeps driving.
local function rotate(y,w)
 local fresh=blank(w,y.seed)
 y.week,y.roster,y.donors,y.gate,y.focus=w,fresh.roster,fresh.donors,false,nil
end
local function view(d)
 local b=type(d.business)=="table" and d.business or {cash=0,economy=false}
 local y,w=b.yard700,week(d)
 if type(y)~="table" then y=blank(w)
 elseif y.week~=w and not y.hold094 then
  local v=blank(w,y.seed);v.ship=y.ship;v.haul400=y.haul400;y=v
 end
 return b,y
end
local function ensure(d,b)
 local y,w=b.yard700,week(d)
 if type(y)~="table" then y=blank(w);b.yard700=y
 elseif y.week~=w and not y.hold094 then rotate(y,w) end
 return y
end

-- Condition ----------------------------------------------------------------
-- Fixed by seed, week, donor and part. Inspecting reveals it, nothing rolls it.
local function cond(y,pool,e,j)
 local P=POOL[pool]
 local r=rng(y.seed+y.week*7919,pool*101+e.li*2+j)
 return clamp(P.base+(P.bias[e.L.area] or 0)+r(-18,18),3,98)
end
local function lotCond(y,pool,e)
 local sum=0
 for j=1,#e.L.pts do sum=sum+cond(y,pool,e,j) end
 return floor(sum/#e.L.pts+.5)
end
local function wears(y,pool,e)
 local w={}
 for j=1,#e.L.pts do w[j]=100-cond(y,pool,e,j) end
 return w
end
local function complete(st,e)
 for _,p in ipairs(e.L.pts) do if not st.pulled[p[1]] then return false end end
 return true
end
-- Label of the first part still in the way, same side first.
local function blocker(st,P,key)
 local side=key:match("_(%u+)$")
 for _,id in ipairs(P.points[key].e.L.after) do
  local dep=P.byLot[id]
  if dep then
   local need
   for _,p in ipairs(dep.L.pts) do if side and p[1]:match("_"..side.."$") then need=p end end
   for _,p in ipairs(dep.L.pts) do
    if (not need or p==need) and not st.pulled[p[1]] then return p[2] end
   end
  end
 end
end

-- Home inventory -------------------------------------------------------------
local function shipped(y,s)
 for _,e in ipairs(y and y.haul400 or {}) do
  if REFS[POOL[e.pool].parts[LOTS[e.lot].id]]==s then return true end
 end
 for _,e in ipairs(y and y.ship or {}) do
  if REFS[POOL[e.pool].parts[LOTS[e.lot].id]]==s then return true end
 end
end
-- Why this part cannot go on a shelf right now, if anything.
local function shelf(d,s,y)
 local k=s.kind
 if k=="top" then
  if type(d.top)~="table" or type(d.top.stock)~="table" then return "No engine project to shelve it on" end
  if (d.top.stock[s.id] or 0)>=999 then return "Shelf full" end
  return
 elseif k=="bin" then
  if d.bins and #d.bins.used>=999 then return "Garage bins full" end
  return
 end
 if k=="loose" then
  if not (d.bay1000 and shadetree_bay1000 and shadetree_delivery170) then return "Open your workshop first" end
  return
 end
 if shipped(y,s) then return "Already in transit" end
 if k=="body" then
  local a=d.vehicle600
  if type(a)=="table" and type(a.owned)=="table" then
   local f,n=s.id:match("^(.-)(%d+)$")
   if a.owned[s.id] or type(a.panels)=="table" and a.panels[f]==tonumber(n) then return "Already on the body shelf" end
   local items=shadetree_coach600 and shadetree_coach600.items or {}
   for _,o in ipairs(type(a.orders)=="table" and a.orders or {}) do
    if items[o.i] and items[o.i].sku==s.id then return "Already on order" end
   end
  end
 elseif k=="running" then
  local r=type(d.vehicle600)=="table" and d.vehicle600.running
  if r and r.owned[s.id] then return "Already on the chassis shelf" end
 elseif k=="chassis" then
  local c=type(d.business)=="table" and d.business.car500
  if c and c.owned[s.id] then return "Already in the chassis rack" end
 elseif k=="perf" then
  if d.performance and d.performance.owned[s.id] then return "Already on the speed shelf" end
 elseif k=="sys" then
  if d.systems and d.systems.paid[s.id] then return "Already on the shelf" end
 elseif k=="aux" then
  if d.aux and d.aux.paid[s.id] then return "Already on the shelf" end
 end
end
-- A yard cam or head goes to the front of its rack with its wear in
-- health.shelf, so the next fit takes it, as with a motor700 order. Existing
-- records move back one place. A removed part waiting on a tray keeps the
-- rear slot, so refitting it still pops its own record.
local function rack(d,s,w,tag)
 local t,j=d.top,s.id
 t.stock[j]=t.stock[j]+1
 t.selected=j
 for _,u in ipairs(t.orders or {}) do
  if u.sku==j and u.at=="rack" and u.slot then u.slot=u.slot+1 end
 end
 local h=d.health
 if not h and w[1]>0 and shadetree_health then h=shadetree_health.new(d) end
 if not h then return end
 local key=(j<=5 and "cam" or "head")..j
 local q=h.shelf[key]
 if q then for _,r in ipairs(q) do r.at=r.at+1 end end
 if w[1]>0 then
  local v={}
  for i=1,j<=5 and 1 or 12 do v[i]=w[1] end
  q=q or {}
  table.insert(q,1,{at=1,v=v,tag094=tag})
  h.shelf[key]=q
 end
end
-- Mirrors each module's own buy: owned or counted, never fitted.
local function freight180() return extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua") end
local function apply(d,s,w,tag)
 local k=s.kind
 if k=="loose" then
  freight180().shelve180(d,freight180().yard180(d,s.id,w[1]))
 elseif k=="top" then
  rack(d,s,w,tag)
 elseif k=="bin" then
  local p=d.bins or {next=1,stock={},used={},selected={},tags={}}
  d.bins=p
  p.used[#p.used+1]={tag=tag,w=w[1],sku=s.id,slot=s.slot}
  local r=shadetree_parts and shadetree_parts.repair510
  if r and r.enabled(d,s.id) then r.migrate(d) end
 elseif k=="body" then
  local a=shadetree_coach600.ensure(d)
  a.owned[s.id]=true
  donor.stamp(a,s.id,tag,w)
  a.used500=a.used500 or {};a.used500[s.id]=100-w[1] -- body listings use condition, not wear
  if shadetree_coach600.donor160 then shadetree_coach600.donor160(a,s.id) end
 elseif k=="running" then
  local r=shadetree_running600.ensure(d)
  r.owned[s.id]=true
  donor.stamp(r,s.id,tag,w)
  local g,n=s.id:match("^(%a+)(%d)$")
  for _,p in ipairs(shadetree_running600.parts) do
   if p.g.k==g and p.g.wear then r.wear[p.slot..":"..n]=w[(p.i-1)%2+1] or w[1] end
  end
 elseif k=="chassis" then
  local c=shadetree_undercar.ensure(d)
  c.owned[s.id]=true
  donor.stamp(c,s.id,tag,w)
  local g,n=s.id:match("^(%a+)(%d+)$")
  if g=="clutch" or g=="shaft" or g=="gearbox" and tonumber(n)>3 then c.used[s.id]=w[1]
  elseif g=="front" or g=="rear" then
   local i=g=="front" and 1 or 3
   c.used["t"..i..n]=w[1];c.used["t"..(i+1)..n]=w[2] or w[1]
  end
 elseif k=="perf" then
  local p=d.performance or shadetree_performance.new()
  if d.bay1000 then donor.stamp(d.bay1000,"p9"..s.id,tag,w) end
  if s.id:match("^carb[2-4]$") then shadetree_performance.carb080.shelveBody(p,s.id,w[1]) end
  p.owned[s.id]=true;d.performance=p
 elseif k=="sys" then
  local x=d.systems or shadetree_systems.new()
  x.paid[s.id]=true;d.systems=x
  if d.bay1000 then donor.stamp(d.bay1000,"m4"..s.id.."2",tag,w) end
  if s.id=="battery" then x.values120=x.values120 or {};x.values120.m4battery2=100-w[1] end
  if s.id=="radiator" and shadetree_systems.cool550 then
   shadetree_systems.cool550.seed(d,"radiator",w[1],2)
  end
 elseif k=="aux" then
  local a=d.aux or {fitted={fan=1,pulley=1,pump=1,starter=1,alt=1,left=1,right=1},
   nextFit={fan=1,pulley=1,pump=1,starter=1,alt=1,exhaust=1},paid={}}
  a.paid[s.id]=true;d.aux=a
  if d.bay1000 then donor.stamp(d.bay1000,s.id,tag,w) end
 end
end
local function tag(pool,e) return POOL[pool].tag.." "..e.L.id end

-- One saved lot per place in the pickup. Derive the model from the SKU so
-- a saved pathname cannot choose a mesh. Small sets ride in a closed box.
local model094={[8]="chain",[10]="oilPump",[12]="pushLoose530",[17]="waterPump",[24]="conrod"}
local looseBody094={bumper_F2="coach120blade2",seat_FL2="coach120bucket"}
local function cargoModel(s,w)
 local k=tostring(s.id)
 local rim=k:match("^front(%d)$") or k:match("^rear(%d)$")
 local name=s.kind=="bin" and model094[s.id] or s.kind=="top" and s.id>=6 and "head"..(s.id-5) or rim and "u5wheel"..rim or k:match("^carb%d$") and "quad"
  or k:match("^runner%d$") and "inlet900"..k:sub(-1)
  or k=="battery" and "m4battery2" or k=="radiator" and "m4radiator2"
  or s.kind=="top" and s.id<6 and "camshaft"..(s.id==1 and "" or k)
  or s.kind=="chassis" and "u5"..k or s.kind=="running" and "r6"..k
  or s.kind=="loose" and (k:match("^oilPan") and "sump" or k.."180") or s.kind=="aux" and k or s.kind=="body" and (looseBody094[k] or "coach120"..k)
 if name and w and shadetree_bounds1000 then
  if w>43 and name=="pushLoose530" then name="pushBentLoose530"
  elseif w>43 and name=="conrod" then name="conrodBent056"
  elseif w>43 and shadetree_bounds1000[name.."Worn513"] then name=name.."Worn513"
  elseif w>20 and shadetree_bounds1000[name.."Used080"] then name=name.."Used080" end
 end
 if name and shadetree_bounds1000 and shadetree_bounds1000[name] then return name end
 return "deliveryBox170"
end
local bolts400={
 oilpan={"7/16",4,12},mountL={"5/8",1,45},mountR={"5/8",1,45},
 beam056={"9/16",2,44},pump550={"1/2",4,25},
 hood={"9/16",2,42},wheelsF={"3/4",5,110},wheelsR={"3/4",5,110},carb={"1/2",4,18},
 gearbox={"9/16",2,50},headers={"9/16",2,38},intake={"9/16",4,34},
 head_L={"5/8",4,90},head_R={"5/8",4,90},shaft={"7/16",2,28},
 diff={"1/2",2,30},battery={"1/2",2,10},shocks={"9/16",2,42},rearShocks={"9/16",2,42},
 fuelpump={"1/2",2,22},bumper_F={"5/8",2,60},radiator={"1/2",2,18},
 seat_FL={"9/16",2,43},fan={"1/2",2,21},oilpump={"9/16",1,38},cam={"1/2",1,24},
 clutch={"9/16",2,32},chain={"1/2",1,22},spoiler={"7/16",2,16},steer={"3/4",1,44},
 ratio={"9/16",2,55},springs={"9/16",1,45},grille={"3/8",2,10}}
function M.spec400(id)
 local lot,n=id:match("^([%w_]+):(%d+)$")
 local t=bolts400[lot]
 if t and int(tonumber(n),1,t[2]) then
  return {size=t[1],torque=t[3],label=(t[2]==5 and "Lug " or "Bolt ")..n}
 end
end
-- What a pulled part looks like in the hand, on the ground and in the bed.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
function M.shape180(model,w)
 local n=(model=="sump" or model=="mountL180" or model=="mountR180") and cond180.dent(cond180.yard(w)) or cond180.worn(model,w)
 return cond180.mesh(model,n)
end
local function hardware(e)
 return bolts400[e.L.id]
end
-- Validation ---------------------------------------------------------------
local function shipOk(e)
 if type(e)~="table" or not int(e.pool,1,#POOL) or not int(e.lot,1,#LOTS) or not int(e.price,0,999999)
   or not int(e.at,0,1e10) or type(e.paid)~="boolean" or type(e.w)~="table" then return false end
 local L=LOTS[e.lot]
 local v=POOL[e.pool].parts[L.id]
 if not v or v==0 or #e.w~=#L.pts then return false end
 for k,n in pairs(e.w) do if not int(k,1,#L.pts) or not int(n,0,100) then return false end end
 return true
end
local function donorOk(st,P)
 if type(st)~="table" or st.titled094~=nil and st.titled094~=true then return false end
 if st.loose094~=nil then
  if type(st.loose094)~="table" then return false end
  for lot,v in pairs(st.loose094) do
   local e=P.byLot[lot]
   if not e or not e.sale or type(v)~="table" or not int(v.x,-3000,3000) or not int(v.y,-3000,3000)
    or not int(v.angle,0,23) or not int(v.j,1,#e.L.pts) or type(st.pulled)~="table" or type(st.sold)~="table"
    or st.sold[lot] or not complete(st,e) then return false end
  end
 end
 if type(st)~="table" then return false end
 for _,k in ipairs({"seen","pulled","sold"}) do if type(st[k])~="table" then return false end end
 for k,v in pairs(st.seen) do if v~=true or not P.points[k] then return false end end
 for k,v in pairs(st.pulled) do if v~=true or not st.seen[k] then return false end end
 if st.turns400~=nil then
  if type(st.turns400)~="table" then return false end
  for key,row in pairs(st.turns400) do
   local hit=P.points[key]
   local hw=hit and hardware(hit.e)
   if not hw or not st.seen[key] or st.pulled[key] or type(row)~="table" or #row~=hw[2] then return false end
   for n,v in pairs(row) do if not int(n,1,hw[2]) or not int(v,0,3) then return false end end
   for n=1,hw[2] do if row[n]==nil then return false end end
  end
 end
 for k,v in pairs(st.sold) do
  local e=P.byLot[k]
  if v~=true or not e or not e.sale or not complete(st,e) then return false end
 end
 return true
end
function M.valid(d)
 if type(d)~="table" then return false end
 local b=d.business
 local y=type(b)=="table" and b.yard700
 if y==nil or y==false then return true end
 if type(y)~="table" or y.v~=1 or not int(y.seed,1,9999999) or not int(y.week,0,1e9) or type(y.gate)~="boolean"
   or (y.focus~=nil and not int(y.focus,1,4)) then return false end
 if type(y.roster)~="table" or type(y.donors)~="table" or type(y.ship)~="table" or #y.ship>MAXSHIP then return false end
 if y.haul400~=nil then
  if type(y.haul400)~="table" or #y.haul400>4 then return false end
  for k,e in pairs(y.haul400) do
   if not int(k,1,#y.haul400) or not shipOk(e) then return false end
   local sale=REFS[POOL[e.pool].parts[LOTS[e.lot].id]]
   local legacy=not e.tag094 and (e.model=="deliveryBox170" or e.model=="carb" and type(sale.id)=="string" and sale.id:match("^carb%d$") or e.model==cargoModel(sale))
   if e.label~=sale.label or not legacy and e.model~=cargoModel(sale,e.w[1]) then return false end
  end
  for i=1,#y.haul400 do if not y.haul400[i] then return false end end
 end
 local used={}
 if y.hold094~=nil and (type(y.hold094)~="table" or not int(y.hold094.row,1,4)) then return false end
 for k in pairs(y.roster) do if not int(k,1,4) then return false end end
 for k in pairs(y.donors) do if not int(k,1,4) then return false end end
 for i=1,4 do
  local n=y.roster[i]
  if not int(n,1,#POOL) or used[n] or not donorOk(y.donors[i],POOL[n]) then return false end
  used[n]=i
  local t=y.hold094
  if t and t.row==i and (y.donors[i].titled094 or t.vin~=donor.identity(y,n) or t.price~=donor.describe(y,i,POOL[n],cond).price
    or t.secured~=nil and t.secured~=true or t.arrived~=nil and (t.arrived~=true or not t.secured)
    or t.blocks~=nil and (type(t.blocks)~="table" or shadetree_crash410 and not shadetree_crash410.valid({vehicle600={damage420=t.blocks}}))) then return false end
 end
 local tags={}
 for _,queue in ipairs({y.ship,y.haul400 or {}}) do
  for _,o in ipairs(queue) do
   if type(o)~="table" or not shipOk(o) then return false end
   if o.tag094~=nil then
    if not int(o.week094,0,y.week) or o.tag094~=donor.lot({seed=y.seed,week=o.week094},o.pool,POOL[o.pool].byLot[LOTS[o.lot].id])
     or tags[o.tag094] then return false end
    local lot=POOL[o.pool].byLot[LOTS[o.lot].id]
    if o.week094==y.week and (not used[o.pool] or not y.donors[used[o.pool]].sold[lot.L.id]) then return false end
    local atSale={seed=y.seed,week=o.week094}
    local c=lotCond(atSale,o.pool,lot)
    local price=max(5,round5(lot.sale.new*(.12+.38*c/100)))+(lot.L.fee or 0)
    if o.price~=price or c<JUNK then return false end
    local expected=wears(atSale,o.pool,lot)
    for j,v in ipairs(expected) do if v~=o.w[j] then return false end end
    tags[o.tag094]=true
   end
  end
 end
 for k,e in pairs(y.ship) do if not int(k,1,#y.ship) or not shipOk(e) then return false end end
 return true
end
local function sound(d)
 if not M.valid(d) then return false end
 if not shadetree_assembly then return true end
 local ok,v=pcall(shadetree_assembly.valid,d)
 return ok and v
end

-- Money --------------------------------------------------------------------
local function funds(b,n) return not b.economy or b.cash>=n end
local low="Insufficient cash. Sell a project or switch to sandbox."
local function post(b,name,amount)
 if b.economy then b.cash=b.cash+amount end
 if type(b.journal)~="table" then b.journal={} end
 table.insert(b.journal,1,{name=name:sub(1,120),spec=os.date("%b %d   %H:%M").."    /    "..(b.economy and fmt("%+d USD",amount) or "Sandbox"),
  tip="Pick-n-Pull   /   $"..b.cash.." on account"})
 if #b.journal>40 then table.remove(b.journal) end
end
-- Price, fees, lot condition and any reason it stays at the yard.
local function quote(d,y,i,e)
 local c=lotCond(y,y.roster[i],e)
 if c<JUNK then return nil,nil,c,"Junk   /   leave it on the car" end
 local why=shelf(d,e.sale,y)
 return max(5,round5(e.sale.new*(.12+.38*c/100))),e.L.fee or 0,c,why
end

-- Hands in the yard ----------------------------------------------------------
local function locate(d,donor,key)
 if type(d)~="table" or not int(donor,1,4) or type(key)~="string" then return nil,"Aim at a donor part" end
 if not M.valid(d) then return nil,"Check yard records" end
 local b=shadetree_business.ensure(d)
 local y=ensure(d,b)
 local P=POOL[y.roster[donor]]
 local hit=P.points[key]
 if (y.donors[donor].titled094 or y.hold094 and y.hold094.row==donor)
  and hit and not y.donors[donor].pulled[key] then return nil,"Already on the title" end
 if not hit then return nil,"Nothing to pull there" end
 return b,y,P,y.donors[donor],hit
end
local evidence={
 oilpan={"Split along the bottom","Dented against the pickup","A few scrapes and dents","Straight, light rust","Straight, paint still on it"},
 mountL={"Rubber torn through","Deep cracks in the rubber","Rubber starting to check","Rubber firm","Fresh rubber"},
 push530={"Kinked tube","Visible bow","Polished flank","Clean tips","Bright finish"},
 beam056={"Twisted beam","Uneven shoulders","Wrist pin polished","Light marks","Even finish"},
 pump550={"Loose impeller","Wet vent","Stain below snout","Dry casting","Clean weep hole"},
 wheelsF={"Split sidewall","Cracked at the bead","Feathered inside edge","Even shoulder wear","Mould lines still visible"},
 carb={"Throttle plate seized","Shaft knocks in the bore","A little shaft play","Snaps shut freely","Dry bowls, tight shafts"},
 battery={"Crack at the base","Case swollen","Crust at the vents","Clean posts, dry case","Fresh date stamp"},
 radiator={"Split lower tank","White tracks along seam","Flattened fins","Dry seams","Straight fins, bright core"},
 gearbox={"Input locked","Input shaft grinds","Whine when spun","Small lash, turns freely","Quiet in each gear"},
 diff={"Teeth missing","Rough spots on rotation","Noticeable backlash","Smooth with slight lash","Even tooth contact"},
 cam={"Lobe wiped flat","Scored journals","Polished ramps","Even witness marks","Machining lines intact"},
 head_L={"Crack between seats","Corroded fire ring","Carbon ring at guides","Even colour at seats","No marks on the deck"},
 shocks={"Rod bent","Rod stays down","Slow return","Smooth rebound","Firm through full stroke"},
 fuelpump={"Lever seized","Fuel at the vent","Soft lever return","Diaphragm holds","Firm return, dry vent"}}
evidence.mountR=evidence.mountL;evidence.wheelsR=evidence.wheelsF;evidence.head_R=evidence.head_L;evidence.rearShocks=evidence.shocks
local function cue(e,c)
 return (evidence[e.L.id] or CLUES[e.L.area])[band(c)]
end
-- The surface and the bench check give different clues. The player can
-- inspect by hand without committing to undoing the donor hardware.
local tests400={
 push530={"Roll on glass","Catches every turn","Wobbles badly","Watch the middle","Rolls true","Rolls true"},
 beam056={"Sight along beam","Twisted","Bowed web","Look across shoulders","Runs straight","Runs straight"},
 pump550={"Turn pulley","Seized","Rough and wet","Check the vent","Smooth","Smooth"},
 carb={"Check fuel path","Passages crusted shut","Grit under float. Weak pump shot","Grit at one main jet","Light film. Both bores clear","Bright bores. Clean bowl"},
 gearbox={"Turn input","Locked solid","Grinding through a turn","Notchy under load","Small lash, turns freely","Smooth through a full turn"},
 diff={"Turn pinion","Skips a tooth","Binds twice per turn","Slack before axle turns","Small lash, no binding","Smooth with even contact"},
 shocks={"Compress","Rod jams","Rod stays down","Slow return","Smooth rebound","Firm through full stroke"},
 fuelpump={"Press lever","Lever seized","Fuel weeps at the vent","Soft lever return","Pushes back, vent dry","Firm and dry"},
 wheelsF={"Spin","Bead separates","Rim wobbles","Slight runout","Runs true","Runs true, tread square"}}
tests400.wheelsR=tests400.wheelsF
tests400.rearShocks=tests400.shocks
local surfaces={
 carb={"White crust in bores","Old fuel stains","Varnish near bowl seam","Light staining","Bright bore edges"},
 gearbox={"Broken casing","Oil at seal","Dry housing","Dry housing","Clean casting"},
 diff={"Broken flange","Oil around yoke","Dry flange","Dry flange","Fresh paint"},
 shocks={"Bent piston rod","Oily sleeve","Damp at seal","Dry sleeve","Clean piston rod"},
 fuelpump={"Red rust","Heavy staining","Light staining","Dry casting","Clean casting"}}
surfaces.rearShocks=surfaces.shocks
local function visual(e,c)
 local clues=surfaces[e.L.id]
 return clues and clues[band(c)] or cue(e,c)
end
function M.turn400(d,i,key,n,delta)
 local b,y,P,st,hit=locate(d,i,key)
 if not b then return false,y end
 local e=hit.e
 local h=hardware(e)
 if not h or not int(n,1,h[2]) or st.pulled[key] or not st.seen[key] or blocker(st,P,key) then return false,"Check the mounting point" end
 local row=st.turns400 and st.turns400[key] or {}
 for j=1,h[2] do row[j]=row[j] or 3 end
 local ok,msg,step=shadetree_tools1000.check(d,"yard",e.L.id..":"..n,delta,row[n],false)
 if not ok then return false,msg end
 st.turns400=st.turns400 or {}
 row[n]=row[n]+step
 st.turns400[key]=row
 return true,msg
end
function M.inspect(d,donor,key)
 local b,y,P,st,hit=locate(d,donor,key)
 if not b then return false,y end
 local e,label=hit.e,hit.p[2]
 if st.pulled[key] then return false,label.." already pulled" end
 local why=blocker(st,P,key)
 if why then return false,"Remove "..why.." first" end
 -- Preserve the old visit flag without charging admission to diagnose.
 y.gate=true
 st.seen[key]=true
 local c=cond(y,y.roster[donor],e,hit.j)
 local msg=label.."   /   "..visual(e,c)
 if not e.sale then return true,msg.."   /   "..e.L.stock..", no resale" end
 if c<JUNK then return true,msg.."   /   junk" end
 return true,msg.."   /   "..e.sale.label
end
function M.pull(d,donor,key)
 local b,y,P,st,hit=locate(d,donor,key)
 if not b then return false,y end
 local e,label=hit.e,hit.p[2]
 if st.pulled[key] then return false,label.." already pulled" end
 if not st.seen[key] then return false,"Inspect the "..label:lower().." first" end
 local why=blocker(st,P,key)
 if why then return false,"Remove "..why.." first" end
 local h=hardware(e)
 if h then
  local bolts=st.turns400 and st.turns400[key]
  for j=1,h[2] do
   if not bolts or bolts[j]~=0 then return false,"Fasteners still holding" end
  end
 end
 if st.turns400 then st.turns400[key]=nil end
 st.pulled[key]=true
 if not complete(st,e) then return true,"Pulled "..label.."   /   pull the other side for the pair" end
 if not e.sale then return true,e.L.stock.." set aside" end
 local price,fee,_,reason=quote(d,y,donor,e)
 if reason then return true,"Pulled "..e.sale.label.."   /   "..reason end
 return true,fmt("Pulled %s   /   $%d at the counter",e.sale.label,price+fee)
end

-- Counter and truck ------------------------------------------------------------
local function checkout(d,b,y,i,e,truck,bed)
 local price,fee,c,why=quote(d,y,i,e)
 if why then return false,why end
 local total=price+fee+(truck and TRUCK or 0)
 if not funds(b,total) then return false,low end
 if bed and y.haul400 and #y.haul400>=4 then return false,"Pickup is full" end
 if truck and #y.ship>=MAXSHIP then return false,"The yard truck is full" end
 local pool=y.roster[i]
 local w=wears(y,pool,e)
 local receipt=donor.lot(y,pool,e)
 if y.donors[i].loose094 then y.donors[i].loose094[e.L.id]=nil end
 y.donors[i].sold[e.L.id]=true
 post(b,"Pick-n-Pull   /   "..e.sale.label,-total)
 if bed then
  y.haul400=y.haul400 or {}
  table.insert(y.haul400,{pool=pool,lot=e.li,w=w,week094=y.week,tag094=receipt,price=total,at=now(d),paid=b.economy==true,model=cargoModel(e.sale,w[1]),label=e.sale.label})
  return true,e.sale.label.." in pickup   /   Paid $"..(b.economy and total or 0)
 end
 if truck then
  y.ship[#y.ship+1]={pool=pool,lot=e.li,w=w,week094=y.week,tag094=receipt,price=price+fee,at=now(d)+RIDE,paid=b.economy==true}
  return true,e.sale.label.." on the yard truck   /   garage door in 2 h"
 end
 apply(d,e.sale,w,receipt)
 if e.L.heavy and shadetree_clock600 then
  shadetree_clock600.skip(d,HAUL)
  return true,fmt("%s loaded and home   /   %d%%   /   45 min of hauling",e.sale.label,c)
 end
 return true,fmt("%s on the shelf   /   %d%%",e.sale.label,c)
end
local function arrived(d,e) return not shadetree_clock600 or e.at<=now(d) end
-- Freight unloads onto the car being driven. Legacy saves have one car.
local function driving(b)
 local a=type(b.motor600)=="table" and b.motor600.active
 return type(a)=="table" and type(a.name)=="string" and a.name:sub(1,40) or "Original Barstow"
end
local function unload(d,b,y)
 local keep,n,refund={},0,0
 for _,e in ipairs(y.ship) do
  if arrived(d,e) then n=n+1;if e.paid and b.economy then refund=refund+e.price end end
 end
 if n==0 then return false,"Nothing has arrived yet" end
 if b.economy and b.cash+refund>LIMIT then return false,"Account limit reached" end
 refund=0
 for _,e in ipairs(y.ship) do
  if arrived(d,e) then
   local L=LOTS[e.lot]
   local s=REFS[POOL[e.pool].parts[L.id]]
   if shelf(d,s) then
    if e.paid and b.economy then refund=refund+e.price end
   else apply(d,s,e.w,e.tag094 or tag(e.pool,POOL[e.pool].byLot[L.id])) end
  else keep[#keep+1]=e end
 end
 y.ship=keep
 if refund>0 then
  post(b,"Pick-n-Pull refund   /   duplicate part",refund)
  return true,fmt("%d parts unloaded onto %s   /   $%d refunded for duplicates",n,driving(b),refund)
 end
 return true,n.." parts unloaded onto "..driving(b)
end
-- The same receipt is used at the counter and truck. Recheck the donor
-- week, part and inventory before any money or cargo changes hands.
function M.ticket400(d,i,key)
 local b,y,P,st,hit=locate(d,i,key)
 if not b then return end
 local e=hit.e
 if not e.sale or not complete(st,e) or st.sold[e.L.id] then return end
 local price,fee,_,why=quote(d,y,i,e)
 if why then return end
 local quality=lotCond(y,y.roster[i],e)
 return {row=i,key=key,week=y.week,label=e.sale.label,model=cargoModel(e.sale,100-quality),price=b.economy and price+fee or 0,
  tag=donor.lot(y,y.roster[i],e),lot=e.L.id,j=hit.j,angle=0,owner=P.short,clue=visual(e,quality),wear=100-quality}
end
function M.pay400(d,t,bed)
 if type(t)~="table" or not M.valid(d) or t.week~=select(2,view(d)).week then return false,"Rows changed this week" end
 local b,y,P,st,hit=locate(d,t.row,t.key)
 local check=b and M.ticket400(d,t.row,t.key)
 if not check or t.tag~=check.tag or t.price~=check.price then return false,"Lot no longer available" end
 return checkout(d,b,y,t.row,hit.e,false,bed)
end
-- A loose part is still the yard's property. Its saved spot doubles as the
-- hand-off location if the session ends with the player carrying the part.
function M.place094(d,t,x,y,angle)
 local current=t and M.ticket400(d,t.row,t.key)
 if not current or current.tag~=t.tag then return false,"Row has changed" end
 if not int(x,-3000,3000) or not int(y,-3000,3000) or not int(angle,0,23) then return false,"Set it inside the yard" end
 local st=d.business.yard700.donors[t.row]
 st.loose094=st.loose094 or {}
 st.loose094[current.lot]={x=x,y=y,angle=angle,j=current.j}
 return true,"Set down   /   "..current.owner.."   /   $"..current.price
end
function M.loose094(d)
 local out={}
 if not M.valid(d) then return out end
 local _,y=view(d)
 for i,st in ipairs(y.donors) do
  for lot,v in pairs(st.loose094 or {}) do
   local e=POOL[y.roster[i]].byLot[lot]
   local key=e.L.pts[v.j][1]
   local t=M.ticket400(d,i,key)
   if t then
    t.angle,t.x,t.y=v.angle,v.x/100,v.y/100
    out[#out+1]=t
   end
  end
 end
 return out
end
function M.hold094(d)
 local y=d and d.business and d.business.yard700
 return y and y.hold094
end
function M.title094(d,i)
 if not int(i,1,4) or not M.valid(d) then return end
 local _,y=view(d)
 return donor.describe(y,i,POOL[y.roster[i]],cond)
end
M.config094=donor.config
-- Cash and the project change hands together on delivery. A self-haul is
-- on approval until the actual car arrives and leaves the deck.
function M.settle094(d,t,mode,blocks)
 if type(t)~="table" then return false,"Check the windshield" end
 local a=M.title094(d,t.row)
 if not a or a.sold or a.vin~=t.vin or a.price~=t.price or a.freight~=t.freight then return false,"Title has changed. Read the new quote." end
 local b=shadetree_business.ensure(d)
 local y=ensure(d,b)
 if y.hold094 and not a.reserved then return false,"Finish the other tow first" end
 if mode=="cancel" then
  if not a.reserved then return false,"No collection to cancel" end
  y.hold094=nil
  return true,"Collection cancelled   /   No charge"
 end
 if not shadetree_ownership600.space080(d) then return false,"Make space in the garage lot first" end
 local total=a.price+(mode=="recover" and a.freight or 0)
 if not funds(b,total) then return false,low end
 if mode=="reserve" then
  if a.reserved then return false,"Already reserved" end
  y.hold094={row=a.row,vin=a.vin,price=a.price,blocks=blocks}
  if not M.valid(d) then y.hold094=nil;return false,"Inspect damage before signing" end
  return true,"On approval   /   Winch and strap both sides   /   Pay on arrival"
 end
 if mode~="recover" and (mode~="collect" or not a.reserved or not y.hold094.arrived) then return false,"Unload by the shop doors first" end
 local before=clone(d)
 a.blocks=blocks
 if y.hold094 and y.hold094.blocks and (not blocks or type(blocks)=="table" and not next(blocks)) then
  a.blocks=y.hold094.blocks
 end
 local ran,ok,msg=pcall(shadetree_ownership600.adopt094,d,a,total)
 if ran and ok then
  y.donors[a.row].titled094=true
  y.hold094=nil
  if sound(d) and shadetree_ownership600.valid(d) then return true,msg end
 end
 restore(d,before)
 return false,ran and not ok and msg or "Title transfer cancelled. Check the garage."
end
local function deliver094(d,index,S)
 if not M.valid(d) then return false,"Check yard records" end
 local b=d.business
 local y=b and b.yard700
 local o=y and y.haul400 and y.haul400[index]
 if not o then return false,"No yard lot here" end
 local lot=LOTS[o.lot].id
 local e=POOL[o.pool].byLot[lot]
 if shelf(d,e.sale) then
  if o.paid and b.economy then
   if b.cash+o.price>LIMIT then return false,"Account limit reached" end
   post(b,"Yard duplicate refund",o.price)
  end
  table.remove(y.haul400,index)
  return true,o.label.." already owned   /   Lot returned"
 end
 local sale=e.sale
 local stamp=o.tag094 or tag(o.pool,e)
 local V=shadetree_bay1000
 local hand=S and S.data==d and S.centre and not S.grip10 and not S.carry and not S.hand
   and not S.primary1000 and not S.truck700 and V and V.carry340
 if hand and o.tag094 and sale.kind=="bin" and model094[sale.id] then
  -- This unit has already travelled in the player's truck. Never send it
  -- back to Alder as a second order or give another unworn copy.
  local item=V.item120(model094[sale.id],o.label)
  item.repair510={sku=sale.id,w=o.w[1],tag=stamp,used=true}
  local ok,msg=V.carry340(S,nil,item,1)
  if not ok then return false,msg end
  table.remove(y.haul400,index)
  return true,msg
 end
 if hand and sale.kind=="loose" then
  local ok,msg=V.carry340(S,nil,freight180().yard180(d,sale.id,o.w[1]),1)
  if not ok then return false,msg end
  table.remove(y.haul400,index)
  return true,msg
 end
 apply(d,sale,o.w,stamp)
 if hand and shadetree_parts120 and (sale.kind=="perf" or sale.kind=="sys" or sale.kind=="aux") then
  local key=sale.kind=="perf" and "p9"..sale.id or sale.kind=="sys" and "m4"..sale.id.."2"
   or (sale.id=="auxShort" or sale.id=="auxLong") and sale.id.."1" or sale.id
  if not shadetree_parts120.reconcile(d,S,true) then return false,"Make room at the shop first" end
  local id="unit_"..key
  local unit=d.bay1000.items[id]
  if unit then
   unit.yard094={tag=stamp,wear=o.w[1]}
   V.carry340(S,id,unit)
   table.remove(y.haul400,index)
   return true,o.label.."   /   In hand"
  end
 end
 table.remove(y.haul400,index)
 return true,o.label.." unloaded for "..driving(b)
end
function M.unload400(d,index,S)
 if not d or not M.valid(d) then return false,"Check yard records" end
 local before=clone(d)
 local hand=S and S.grip10
 local ran,ok,msg=pcall(deliver094,d,index,S)
 if ran and ok and M.valid(d) then return true,msg end
 restore(d,before)
 if S then S.grip10=hand end
 return false,ran and msg or "Could not unload. Load unchanged"
end
local function counter(d,b,y,add)
 local left=max(0,(y.week+1)*WEEK-now(d))
 add({name="Barstow Pick-n-Pull",spec=y.hold094 and ("Row "..y.hold094.row.." on approval   /   Turnover paused") or fmt("Rows turn over in %dd %02dh   /   %s   /   %s",floor(left/1440),floor(left%1440/60),
   "Free admission",b.economy and "$"..b.cash.." on account" or "Sandbox"),
  tip="Read the donor history. E examines. Scroll over the part to test it where available, or over a bolt to turn it. Pay at the pickup or booth before Monday.",action="Yard rules"},
  function() return true,"Inspect, pull, then pay at the counter" end)
 for i=1,4 do
  local P,st=POOL[y.roster[i]],y.donors[i]
  local n,total,lines=0,0,{}
  for _,e in ipairs(P.lots) do
   for j,p in ipairs(e.L.pts) do
    total=total+1
    if st.pulled[p[1]] then n=n+1 end
    if st.seen[p[1]] and #lines<32 then
     local c=cond(y,y.roster[i],e,j)
     lines[#lines+1]=p[2].."   /   "..visual(e,c)
    end
   end
  end
  local a=donor.describe(y,i,P,cond)
  local info=a.sold and "Sold" or a.reserved and "On approval" or fmt("%d mi   /   $%d as it sits",a.miles,a.price)
  add({name=P.name,spec=fmt("Row %d   /   %s   /   %d pulled%s",i,info,n,y.focus==i and "   /   Marked" or ""),tip=P.story.." Check the windshield for the title.",lines=lines,mesh="donorV8",action="Mark on yard map"},
   function() y.focus=i;return true,"Row "..i.." marked   /   "..P.name end)
 end
 for i=1,4 do
  local P,st=POOL[y.roster[i]],y.donors[i]
  for _,e in ipairs(P.lots) do
   if e.sale and complete(st,e) and not st.sold[e.L.id] then
    local price,fee,c,why=quote(d,y,i,e)
    local name=e.sale.label.."   /   "..P.short
    if why then
     add({name=name,spec=fmt("%d%%   /   %s",c,why),tip="Pulled but not for sale. It goes back on the car at turnover.",action="Unavailable"},
      function() return false,why end)
    else
     local total=price+fee
     local spec=fmt("%d%%  %s   /   $%d%s",c,WORDS[band(c)],price,fee>0 and fmt(" + $%d fluids and core",fee) or "")
     add({name=name,spec=spec..(e.L.heavy and "   /   45 min to load" or ""),tip=CLUES[e.L.area][band(c)]..". Paid parts go straight to their shelf at the garage.",
       price=total,action=e.L.heavy and "Pay & load yourself" or "Pay & carry"},function() return checkout(d,b,y,i,e,false) end)
     if e.L.heavy then
      add({name=name,spec=spec.."   /   truck $"..TRUCK,tip="The yard truck drops it at the garage door in two hours. Unload it from the Yard truck page.",
        price=total+TRUCK,action="Pay + yard truck"},function() return checkout(d,b,y,i,e,true) end)
     end
    end
   end
  end
 end
end
local function truck(d,b,y,add)
 local due,road,soon=0,0
 for _,e in ipairs(y.ship) do
  if arrived(d,e) then due=due+1 else road=road+1;soon=min(soon or e.at,e.at) end
 end
 local car=driving(b)
 add({name="Yard truck",spec=fmt("%d at the garage door   /   %d on the road   /   For %s",due,road,car),
  tip="Heavy parts ride on the yard truck. Unloading puts every arrived part on the shelves of the car you are driving, "..car..". Duplicates are refunded.",action="Unload"},
  function() return unload(d,b,y) end)
 add({name="Wait for the truck",spec=soon and fmt("Advance %dh %02dm",floor((soon-now(d))/60),(soon-now(d))%60) or "Nothing on the road",
  tip="Shop clock. Waiting past Monday midnight turns the rows over.",action=soon and "Skip time" or nil},
  function()
   if not soon then return false,"Nothing on the road" end
   return shadetree_clock600.skip(d,(soon-now(d))/60)
  end)
 for _,e in ipairs(y.ship) do
  local L=LOTS[e.lot]
  local s=REFS[POOL[e.pool].parts[L.id]]
  local left=e.at-now(d)
  add({name=s.label.."   /   "..POOL[e.pool].short,spec=arrived(d,e) and "At the garage door" or fmt("%dh %02dm out",floor(left/60),left%60),
   tip="Paid at the yard. Unload from the first row.",action="Check"},function() return true,s.label..(arrived(d,e) and " is at the garage door" or " is on the road") end)
 end
end
local function build(d,b,y,app)
 local rows,ops={},{}
 local function add(r,op) rows[#rows+1]=r;ops[#ops+1]=op end
 if app==1 then counter(d,b,y,add) else truck(d,b,y,add) end
 return rows,ops
end
-- App 1 is the yard counter, app 2 the yard truck.
function M.rows(d,app)
 if type(d)~="table" or (app~=1 and app~=2) or not M.valid(d) then return {} end
 local ok,rows=pcall(function() local b,y=view(d);return (build(d,b,y,app)) end)
 return ok and rows or {}
end
-- Every change commits whole or not at all.
function M.buy(d,index,app)
 if type(d)~="table" or (app~=1 and app~=2) or not int(index,1,999) then return false,"Choose a row" end
 if not sound(d) then return false,"Check garage records" end
 local backup=clone(d)
 local ok,done,msg=pcall(function()
  local b=shadetree_business.ensure(d)
  local _,ops=build(d,b,ensure(d,b),app)
  if not ops[index] then return false,"Choose a row" end
  return ops[index]()
 end)
 if ok and done and sound(d) then return true,msg end
 if not ok or done then restore(d,backup) end
 return false,ok and not done and msg or "Change rolled back"
end
function M.list(d)
 local out={}
 if type(d)~="table" or not M.valid(d) then return out end
 local _,y=view(d)
 for i=1,4 do
  local P,st=POOL[y.roster[i]],y.donors[i]
  local n,total,missing=0,0,{}
  for _,e in ipairs(P.lots) do
   for _,p in ipairs(e.L.pts) do total=total+1;if st.pulled[p[1]] then n=n+1 end end
  end
  for _,L in ipairs(LOTS) do if P.parts[L.id]==nil then missing[#missing+1]=L.id end end
  out[i]={title094=donor.describe(y,i,P,cond),name=P.name,short=P.short,story=P.story,year=P.year,paint=P.paint,row=i,pulled=n,parts=total,missing=missing,focus=y.focus==i}
 end
 return out
end
function M.points(d,donor)
 local out={}
 if type(d)~="table" or not int(donor,1,4) or not M.valid(d) then return out end
 local _,y=view(d)
 local P,st=POOL[y.roster[donor]],y.donors[donor]
 if st.titled094 then return out end
 for _,e in ipairs(P.lots) do
  for j,p in ipairs(e.L.pts) do
   local detail,probe,reading
   if st.seen[p[1]] then
    local price,fee,_,why
    if e.sale then price,fee,_,why=quote(d,y,donor,e) end
    local c=cond(y,y.roster[donor],e,j)
    local test=tests400[e.L.id]
    if test then probe,reading=test[1],test[1+band(c)] end
    if c>=40 and c<60 and test then
     if e.L.id=="push530" then reading=c<57 and "Light wobbles under the middle" or "Rolls true"
     elseif e.L.id=="beam056" then reading=c<57 and "Shoulders out of line" or "Runs straight"
     elseif e.L.id=="pump550" then reading=c<57 and "Fresh seepage" or "Dry residue" end
    end
    detail=(e.sale and e.sale.label or e.L.stock).."   /   "..visual(e,c)
      .."   /   "..(why or price and ("$"..(price+fee)..(#e.L.pts>1 and " pair" or "")) or "No resale")
   end
   out[#out+1]={key=p[1],label=p[2],part=e.sale and e.sale.label or e.L.stock,x=p[3],y=p[4],z=p[5],
    lot=e.L.id,probe=probe,reading=reading,fasteners=hardware(e),turns=st.turns400 and st.turns400[p[1]],removed=st.pulled[p[1]]==true,inspected=st.seen[p[1]]==true,detail=detail,requires=blocker(st,P,p[1])}
  end
 end
 return out
end
-- The walk-up register offers today's actual basket, at the same price as
-- the laptop. Row identifiers are resolved again on E after a weekly reset.
function M.waiting(d)
 for i,r in ipairs(M.rows(d,1)) do
  if r.action=="Pay & carry" or r.action=="Pay & load yourself" then return i,r end
 end
end
function M.lab151(d)
 local y=ensure(d,d.business)
 if y.hold094 or y.gate or y.focus then return false,"Finish yard business first" end
 y.seed=y.seed%9999998+1;rotate(y,week(d))
 return true,"New donor rotation"
end
return M
