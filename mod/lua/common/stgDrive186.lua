-- 1.8.6: the rear end, taken apart the way it comes apart. The cover holds
-- the oil in, the axle shafts hold the carrier, two caps hold its bearings,
-- the ring gear rides out on it and the pinion leaves last, through the back.
local up=vec3(0,0,1)
return function(M,x)
local D={}
local B,lookup,names,freight,reserved,sound,state=x.bolts,x.lookup,x.names,x.freight,x.reserved,x.sound,x.state
local profile=x.profile
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local basin
local function floor()
 if not basin and extensions then basin=require("stgBasin070") end
 return basin
end
function D.models() lookup.plate1.mesh="flexplate186" end
local C,Sn=.99657,.08280
-- Back face of the housing, gasket included, behind the axle line.
D.face=.073
-- Fill plug: front right, below the axle line, so the level stays under the tubes.
D.plugSeat,D.plugAxis=vec3(.0843,.0877,-.0421),vec3(.6896,.6396,-.3398)
-- Items ------------------------------------------------------------------
local function sku(v) return v.coreSku090 or v.drive240 end
local function item(S,p,v) return v or S.data.bay1000 and S.data.bay1000.items[S.under and S.under.looseWheel] end
local ratios={}
function D.ratio(n) return lookup["ratio"..tostring(n)] end
function D.validItem(v)
 if v.ring186~=nil then
  if type(sku(v))~="string" or not sku(v):match("^diff%d$") or not D.ratio(v.ring186) then return false end
 end
 -- The ring gear of a second set, with the wear it brought along.
 local w=v.ringWear186
 if w~=nil and (not v.ring186 or type(w)~="number" or not (w>=0 and w<=100)) then return false end
 if v.half186~=nil and ((v.half186~="ring" and v.half186~="pinion") or type(sku(v))~="string" or not sku(v):match("^ratio%d+$")) then return false end
 local full=B.full("ring")
 if v.ring160~=nil and (not v.ring186 or type(v.ring160)~="number" or v.ring160%1~=0 or v.ring160<0 or v.ring160>full) then return false end
 if v.turn068~=nil then
  if type(v.turn068)~="table" or not v.ring186 and not v.bell186 then return false end
  for k,n in pairs(v.turn068) do
   local id,j=B.key(k)
   if id~=(v.ring186 and "ring" or "case") or n~=1 and n~=2 or math.floor(B.mask(v,id)/2^(j-1))%2==1 then return false end
  end
 end
 return true
end
function D.valid(c)
 local function gear(n) return n==0 or D.ratio(n) and c.owned["ratio"..n] end
 if c.pinion186~=nil and (type(c.pinion186)~="number" or not gear(c.pinion186) or c.diff>0 and c.ratio>0) then return false end
 if c.oil186~=nil and not (type(c.oil186)=="number" and c.oil186>=0 and c.oil186<=1) then return false end
 if c.gasket186~=nil and c.gasket186~="old" then return false end
 if c.axleWear186~=nil and not (type(c.axleWear186)=="number" and c.axleWear186>=0 and c.axleWear186<=100) then return false end
 return true
end
-- Ring gears that are bolted to a loose carrier are still somebody's.
function D.carried(v,sku) return v.ring186 and not v.ringWear186 and "ratio"..v.ring186==sku end
-- The ring gears of this set that lie around become parts of their own.
-- True while any of the set is on a carrier or in the axle.
function D.aside(d,c,p,wear)
 if p.k~="ratio" then return end
 local kept=B.pinion(c)==p.id
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if D.carried(v,p.sku) then v.ringWear186,kept=wear,true end
 end
 return kept
end
function D.driveItem(d,p)
 local v=shadetree_delivery170.driveItem240(p)
 if p.k=="ratio" and B.pinion(state(d))==p.id then D.half(v,p,"ring") end
 return v
end
function D.half(v,p,which)
 v.half186=which
 v.label=p.name:gsub("%s+$","").."   /   "..(which=="ring" and "Ring gear" or "Pinion")
 local m=which=="ring" and p.mesh or "pinion"..p.id
 if m~=v.model then
  local fresh=shadetree_bay1000.item120(m,v.label)
  v.model,v.w,v.l,v.h=fresh.model,fresh.w,fresh.l,fresh.h
 end
end
-- Neither half sells or goes to scrap while its mate is in use.
function D.split(d,c,p)
 if p.k~="ratio" and p.k~="diff" then return end
 if p.k=="ratio" and B.pinion(c)==p.id then return "Its pinion is still in the axle" end
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if p.k=="ratio" and D.carried(v,p.sku) or p.k=="diff" and v.drive240==p.sku and v.ring186 then return "Unbolt the ring gear from the carrier first" end
 end
end
-- Oil --------------------------------------------------------------------
function D.dry(c) return c.oil186 and 1-c.oil186 or 0 end
local sample={w=0,m=.35,s=.2,a=.5}
local function pour(S,c)
 if not freight(S.data) or c.oil186==0 then return end
 local much=.55*(c.oil186 or 1)
 c.oil186=0
 local t=S.underTargets and (S.underTargets.cover or S.underTargets.coverLoose501)
 local f=floor()
 if f and t and f.shown095(S) then
  if f.catches(S,nil,t-up*.12) then return "Gear oil runs into the basin" end
  f.spill170(S,t,sample,much)
 end
 return "Gear oil runs out onto the floor"
end
-- Once most of the bolts are backed off the lip opens and it all comes out.
function D.cracked(S,c)
 local open=0
 for j=1,x.coverBolts do if x.coverLevel(c,j)<=1 then open=open+1 end end
 if open>=6 then return pour(S,c) end
end
function D.lifted(S,c)
 local msg=pour(S,c)
 if freight(S.data) then c.gasket186="old" end
 return msg
end
local give={[0]=1,.65,.25,0}
function D.slack(c,add)
 if c.diff==0 then return end
 local function loose(id)
  if not B.fitted(c,id) then return 0 end
  local n,sum=B.groups[id].n,0
  for j=1,n do sum=sum+give[B.level(c,id,j)] end
  return sum/n
 end
 local ring=c.ring160 and (function()
  local n,sum=B.groups.ring.n,0
  for j=1,n do sum=sum+give[B.level(c,"ring",j)] end
  return sum/n end)() or 0
 add.gears=math.max(loose("cap"),ring,loose("nut"))
 add.gearLeak=math.max(add.cover or 0,loose("plug"),c.gasket186 and .06 or 0)
 add.gearLow=D.dry(c)*100
end
-- Work -------------------------------------------------------------------
local function left(c,id,name)
 local n=B.threaded(c,id)
 if n>0 then return name.."   /   "..n..(n==1 and " bolt left" or " bolts left") end
end
local function shafts(d) return shadetree_running600 and shadetree_running600.shafts186 and shadetree_running600.shafts186(d) end
local function out(S,c)
 if not c.coverOff then return "Remove the differential cover first" end
 if shafts(S.data) then return "The axle shafts still run through the side gears" end
 return left(c,"cap","Bearing caps")
end
local function pinionOut(S,c)
 if c.diff>0 then return "The carrier is in the way" end
 if c.shaft>0 then return "The driveshaft is bolted to its yoke" end
 if B.threaded(c,"nut")>0 then return "Pinion   /   The big nut holds the yoke on" end
end
function D.why(S,c,k,id,v)
 local loose=freight(S.data) and v
 if k=="diff" then
  if B.pinion(c)==0 then return "The pinion goes in from the back first" end
  if shafts(S.data) then return "Slide both axle shafts out first" end
  if not loose then return end
  if not v.ring186 then return "Bolt a ring gear to the carrier first" end
  if B.threaded(v,"ring")<5 then return "The ring gear is only hanging on the carrier" end
  if v.ring186~=B.pinion(c) then return "The teeth don't line up with that pinion" end
 elseif k=="ratio" then
  if c.diff>0 then return "The carrier is in the way" end
  if loose and v.half186=="ring" then return "The ring gear bolts to the carrier" end
  if B.pinion(c)>0 then return "A pinion is still in the axle" end
 end
end
local function take(S,c,k,id,change)
 local p=lookup[k..id]
 c.staged[k]=id
 sound("metal")
 if not (S.rear1000 and freight(S.data)) then change();return true,names[k].." returned to rack" end
 local v=shadetree_delivery170.driveItem240(p)
 change(v,p)
 -- There is another one of these. Each keeps its own wear.
 if c.spare[p.sku] then
  local w=c.used[p.sku] or 0
  if k=="ratio" then
   D.aside(S.data,c,p,w)
   for _,o in pairs(S.data.bay1000.items) do if o.drive240==p.sku and o.half186=="ring" and v.half186 then x.core(o,p,w);break end end
  end
  x.core(v,p,w)
  c.spare[p.sku],c.used[p.sku]=nil,nil
 end
 return shadetree_bay1000.carry340(S,nil,v)
end
local function bump(c) c.driveRev160=((c.driveRev160 or 0)+1)%2147483648 end
D.bump=bump
-- Whether the ring gear of this set is anywhere the player can pick it up.
local function ringOut(d,n)
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if v.ring186==n or sku(v)=="ratio"..n and v.half186~="pinion" then return true end
 end
end
function D.work(S,c,u,k,delta)
 if k~="diff" and k~="ratio" then return end
 if delta~=0 then return false,"Scroll on a bolt" end
 local v=u.hand and S.data.bay1000 and S.data.bay1000.items[u.looseWheel]
 if not u.hand then
  if k=="diff" then
   if c.diff==0 then return false,freight(S.data) and "Bring the carrier to the housing" or "Take Differential from yellow rack" end
   local why=out(S,c)
   if why then return false,why end
   return take(S,c,"diff",c.diff,function(o)
    local n=c.ratio
    B.clear(c,"cap");B.clear(c,"plug")
    if n>0 then
     c.staged.ratio,c.pinion186=n,n
     if c.axleWear186 then c.used["ratio"..n]=c.axleWear186 end
     if o then
      o.ring186=n
      o.label=o.label.."   /   with ring gear"
      for j=1,B.groups.ring.n do B.set(o,"ring",j,B.level(c,"ring",j)) end
     end
    end
    B.clear(c,"ring")
    c.diff,c.ratio,c.axleWear186=0,0,nil
    bump(c)
   end)
  end
  local n=B.pinion(c)
  if n==0 then return false,freight(S.data) and "Bring a pinion to the housing" or "Take Ring & pinion from yellow rack" end
  local why=pinionOut(S,c)
  if why then return false,why end
  return take(S,c,"ratio",n,function(o,p)
   -- An older save has the ring gear on the shelf. It joins its pinion here.
   if o and ringOut(S.data,n) then D.half(o,p,"pinion") end
   B.clear(c,"nut")
   c.pinion186=0
   bump(c)
  end)
 end
 if u.hand~=k then return false,"Holding "..names[u.hand].."   /   Fit or return to rack" end
 local why=D.why(S,c,k,u.part,v)
 if why then return false,why end
 if k=="diff" then
  local n=v and v.ring186 or B.pinion(c)
  c.diff,c.ratio,c.pinion186=u.part,n,nil
  c.axleWear186,c.used["ratio"..n]=c.used["ratio"..n],nil
  if v then for j=1,B.groups.ring.n do B.set(c,"ring",j,B.level(v,"ring",j)) end end
  B.open(c,"cap")
  u.hand,u.part=nil,nil
  bump(c);sound("metal")
  return true,"Carrier in its saddles   /   Two bolts in each bearing cap"
 end
 local p=lookup["ratio"..u.part]
 c.pinion186=u.part
 B.open(c,"nut")
 u.hand,u.part=nil,nil
 bump(c);sound("metal")
 if v and not v.half186 then
  local id=u.looseWheel
  D.half(v,p,"ring")
  u.looseWheel=nil
  shadetree_bay1000.carry340(S,id)
  return true,"Pinion in   /   The ring gear is still in your hands"
 end
 return true,"Pinion in from the back   /   Yoke and nut go on at the front"
end
-- The hole doubles as the dipstick: oil should stand level with its lip.
function D.plug(S,c,delta)
 if delta~=0 or c.diff==0 or B.level(c,"plug",1)>0 then return end
 local dry=D.dry(c)
 return true,dry<.05 and "Oil at the lip of the hole" or dry<.5 and "A finger just reaches oil" or "Nothing within reach of a finger"
end
function D.title(c,k)
 if k=="plugBolt1" then return B.level(c,"plug",1)==0 and "Fill hole" or "Fill plug" end
 if k=="diff" then return c.diff>0 and "Carrier and ring gear" or "Bearing saddles" end
 if k=="ratio" then return B.pinion(c)>0 and "Pinion" or "Pinion bore" end
end
function D.label(S,c,k)
 if k=="plugBolt1" and c.diff>0 and B.level(c,"plug",1)==0 then return "Fill hole   /   E   Feel for oil   /   Scroll up   Fit the plug" end
 if k=="diff" and c.diff>0 then
  local why=out(S,c)
  return why and "Carrier   /   "..why or "E   Lift out carrier and ring gear"
 end
 if k=="diff" and c.diff==0 and not (S.under and S.under.hand) then return "Bearing saddles   /   Bring the carrier" end
 if k=="ratio" then
  if B.pinion(c)==0 then return "Pinion bore   /   Bring a pinion" end
  local why=pinionOut(S,c)
  return why and (why:match("^Pinion") and why or "Pinion   /   "..why) or "E   Push the pinion out through the back"
 end
end
-- Loose items: oil at the fill hole, gasket on the open housing. Both are
-- sold, stored and carried like the automatic's service parts.
D.seats={gear="plugBolt1",gasket="gasket186"}
function D.supply(S,eye,f,o,cmd)
 local key=D.seats[o.at060]
 if not key then return end
 local u=S.under
 local p=u and not u.hand and S.underTargets and S.underTargets[key]
 local hit=p and shadetree_service.aim(S,eye,f,{[key]=p},.09)
 if not hit then
  if cmd then return end
  return o.label,"E   Set down   /   "..(o.at060=="gear" and "Fill hole on the side of the rear axle" or "Open face of the rear axle")
 end
 local c=state(S.data)
 local why
 if not profile.supported440(u) then why="Raise and support the car first"
 elseif o.at060=="gear" then
  if c.coverOff then why="It would run straight out the back"
  elseif B.level(c,"plug",1)>0 then why="Take the fill plug out first"
  elseif D.dry(c)<.05 then why="Oil already stands at the lip of the hole" end
 elseif not c.coverOff then why="The cover is on"
 elseif not c.gasket186 then why="A fresh gasket is already on" end
 if not cmd then return o.label,why or (o.at060=="gear" and "E   Fill until it reaches the hole" or "E   Lay the gasket on the clean face") end
 if why then return false,why end
 if o.at060=="gear" then c.oil186=nil;sound("pour") else c.gasket186=nil;sound("metal") end
 bump(c)
 S.data.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000,S.wake10=true,true
 return true,o.at060=="gear" and "Filled   /   It just starts to run back out" or "Gasket on"
end
-- Bench ------------------------------------------------------------------
-- Ring gear bolts are reached with the carrier lying anywhere but in a hand.
local function ringSeat(j,n)
 local a=(j-1)*2*math.pi/n
 return vec3(-.046,.066*math.cos(a),-.066*math.sin(a))
end
function D.loose(S,id,o,p,q,show)
 if o.half186=="pinion" or not sku(o) or not sku(o):match("^diff%d$") or o.haul390 then return false end
 local held=id==S.grip10
 if not held then
  S.bench186=S.bench186 or {}
  S.bench186[id]={p,q}
 end
 if not o.ring186 then return false end
 local spec=D.ratio(o.ring186)
 show("part"..id.."_"..o.model,o.model,p,q)
 local c=state(S.data)
 local ringRot=quatFromDir(q*vec3(0,1,0),q*vec3(-1,0,0))
 local m=cond180.pick(spec.mesh,o.ringWear186 or c.used["ratio"..o.ring186] or 0,spec.mesh)
 show("ring186_"..id..m,m,p+q*vec3(-.038,0,0),ringRot)
 local n=B.groups.ring.n
 for j=1,n do
  local back=(3-B.level(o,"ring",j))*.005
  show("ringBolt186_"..id..j,"u5driveBolt160",p+q*(ringSeat(j,n)-vec3(back,0,0)),ringRot)
 end
 return true
end
local function benchTargets(S)
 local t={}
 for id,pose in pairs(S.bench186 or {}) do
  local o=S.data.bay1000.items[id]
  if o and id~=S.grip10 and not o.haul390 and sku(o) and sku(o):match("^diff%d$") then
   local p,q=pose[1],pose[2]
   if o.ring186 then
    local n=B.groups.ring.n
    for j=1,n do t["ringBolt"..j.."@"..id]=p+q*(ringSeat(j,n)-vec3(.012,0,0)) end
    if B.threaded(o,"ring")==0 then t["ring@"..id]=p+q*vec3(-.05,0,0) end
   else t["seat@"..id]=p+q*vec3(-.04,0,0) end
  end
 end
 return t
end
function D.bench(S,eye,f,o,cmd,delta)
 if S.lifting or not S.data.bay1000 then return end
 local ringed=o and sku(o) and sku(o):match("^ratio(%d+)$")
 if o and (not ringed or o.half186=="pinion") then return end
 local t=benchTargets(S)
 for k in pairs(t) do if (k:match("^seat@")~=nil)~=(o~=nil) then t[k]=nil end end
 if not next(t) then return end
 local key=shadetree_service.aim(S,eye,f,t,o and .12 or .034)
 if not key then return end
 local what,id=key:match("^([^@]+)@(.+)$")
 local v=S.data.bay1000.items[id]
 if o then
  if not cmd then return o.label,"E   Set the ring gear on the carrier" end
  if cmd~="use" or delta~=0 then return end
  local p=lookup[sku(o)]
  v.ring186,v.ringWear186=p.id,o.coreWear090
  v.label=lookup[sku(v)].name.."   /   with ring gear"
  B.open(v,"ring")
  if o.half186=="ring" then S.data.bay1000.items[S.grip10]=nil;S.grip10=nil
  else D.half(o,p,"pinion") end
  S.dirtyBench1000,S.wake10=true,true
  sound("metal")
  return true,S.grip10 and "Ring gear on the flange   /   Its pinion is still in your hands" or "Ring gear on the flange   /   Run its bolts in"
 end
 if what=="ring" then
  if not cmd then return "Ring gear","E   Lift off the carrier" end
  if cmd~="use" or delta~=0 then return end
  local p=D.ratio(v.ring186)
  local part=shadetree_delivery170.driveItem240(p)
  D.half(part,p,"ring")
  if v.ringWear186 then x.core(part,p,v.ringWear186) end
  v.ring186,v.ringWear186=nil,nil
  B.clear(v,"ring")
  v.label=lookup[sku(v)].name
  sound("metal")
  return shadetree_bay1000.carry340(S,nil,part)
 end
 return D.turnLoose(S,v,what,"ring","Ring gear bolt",cmd,delta)
end
-- A bolt on a piece that lies on the bench or the floor.
function D.turnLoose(S,v,what,group,title,cmd,delta)
 local tools=shadetree_tools1000
 if not tools then return end
 local _,j=B.key(what)
 local level=B.level(v,group,j)
 if not cmd then
  return tools.panel194(S,"under",what,level)
 end
 if cmd~="scroll" and cmd~="wheelFallback" or delta==0 then return end
 if S.bare10 then return false,"Tab   Choose a wrench" end
 local ok,msg,step=tools.check(S.data,"under",what,delta,level,S.inspect105)
 if ok then
  if step~=0 then B.set(v,group,j,level+step) end
  S.stroke106={age=0,delta=delta,kind="under",id=what}
  S.dirtyBench1000,S.wake10=true,true
  sound("socket")
 end
 return ok,msg
end
-- One entry for everything the bay asks about loose driveline pieces.
function D.bay(S,eye,f,o,cmd,delta)
 if o and D.seats[o.at060] then
  if S.inspect105 or cmd and (cmd~="use" or delta~=0) then return end
  return D.supply(S,eye,f,o,cmd)
 end
 local ok,msg=D.bench(S,eye,f,o,cmd,delta or 0)
 if ok==nil and M.trans186 then return M.trans186.bench(S,eye,f,o,cmd,delta or 0) end
 return ok,msg
end
-- Springs ----------------------------------------------------------------
-- With the car up by its frame the axle hangs on the springs, so something
-- has to carry it before one of them goes.
local function springs(S)
 local r=S.data.vehicle600 and S.data.vehicle600.running
 return r and r.parts.axle>0 and r.parts.leaf3<3 and r.parts.leaf4<3 and r
end
local function missing(r) return r.parts.leaf3==0 or r.parts.leaf4==0 end
function D.wantsAxle(S,u)
 local r=u.lift=="post" and not u.transJack and springs(S)
 return r and (r.loose.leaf3 or r.loose.leaf4 or r.loose.axle or missing(r)) and true or false
end
function D.axleJack(S,u)
 if u.transJack=="axle" then
  local r=springs(S)
  if r and (missing(r) or shadetree_running600.blocked186(r)) then return false,"The axle is resting on it" end
  u.transJack=nil
  return true,"Transmission jack clear"
 end
 if not D.wantsAxle(S,u) then return end
 u.transJack="axle"
 return true,"Jack under the axle   /   Weight off the springs"
end
local hang192=extensions and require("stgHang192") or dofile("mod/lua/common/stgHang192.lua")
-- Hangers and shackles stay on the frame, clamps come and go with the nuts.
function D.clamps(place,rear,R,S,hubs)
 return function(r,level,slot)
  for i=3,4 do
   local n,s=r.parts["leaf"..i],i==3 and -1 or 1
   if n<3 then
    local function at(x,y,z) return rear+R*vec3(s*x,y,z) end
    local h=S and hang192.drop(S,hubs[i]) or 0
    -- Eye heights: the spring sits .106 below the axle, its eyes .103 above that.
    local front,back=hang192.leaf(h,"F")-.003,hang192.leaf(h,"R")-.003
    place("shackle186_"..i,"shackle186",at(.574,-.635,back),R)
    place("hanger186_"..i,"leafHanger186",at(.574,.635,front),R)
    if n>0 then
     local out=(3-level(r,slot["leaf"..i],1))*.005
     place("shackleBolt186_"..i,"r6160Stud",at(.621+out,-.635,back+.107),i==3 and R*quatFromEuler(0,0,math.pi) or R)
    end
    if n>0 and r.parts.axle>0 then
     local z=n==2 and -.1379 or -.1279
     local first=i==3 and 1 or 3
     for q=-1,1,2 do place("uBolt186_"..i..q,"uBolt186",at(.574+q*.036,0,0),R) end
     place("plate186_"..i,"springPlate186",at(.574,0,z+.006),R)
     for j=0,1 do
      -- The inner nut of each pair turns with the outer one.
      local drop=(3-level(r,slot.axle,first+j))*.005
      place("uNut186_"..i..j,"r6160Stud",at(.538,j==0 and -.049 or .049,z-drop),quatFromEuler(0,math.pi*.5,0)*R)
     end
    end
   end
  end
 end
end
-- Drawing ----------------------------------------------------------------
function D.rear(S,c,g)
 local place,bolt,t,rear,right,forward=g.place,g.bolt,g.t,g.rear,g.right,g.forward
 local free=not S.under or not S.under.hand
 local aft=quatFromDir(up,forward*(-1))
 local axis=forward*C+up*Sn
 local high=up*C-forward*Sn
 local pin,nose=quatFromDir(high,axis),quatFromDir(high,axis*(-1))
 local J=g.J
 local n=B.pinion(c)
 local w=c.ratio>0 and c.axleWear186 or c.used["ratio"..n] or 0
 local out=c.diff==0 or c.coverOff
 if n>0 then
  if out then place("pinion","pinion"..n,rear-up*.032,pin) end
  place("yoke","u5pin160",J,nose)
  place("nut","yokeNut186",J-axis*(.040-.006*(3-B.level(c,"nut",1))),pin)
  if c.shaft==0 and free then bolt("nut",1,J-axis*.040,axis,pin,true) end
 else place("pinionSeal186","pinionSeal186",J-axis*.088,pin) end
 if c.diff>0 then
  place("diff",g.model("diff",c.diff),rear,aft)
  if c.ratio>0 and out then
   local spec=D.ratio(c.ratio)
   local m=cond180.pick(spec.mesh,w,spec.mesh)
   place("ratio",m,rear-right*.038,quatFromDir(up,right*(-1)))
   -- Heads of the ring gear bolts, turned only with the carrier out.
   for j=1,B.groups.ring.n do
    local a=(j-1)*2*math.pi/B.groups.ring.n
    place("ringHead"..j,"u5driveBolt160",rear-right*(.046+(3-B.level(c,"ring",j))*.005)+(up*math.cos(a)+forward*math.sin(a))*.066,quatFromDir(up,right*(-1)))
   end
  end
  if out then for i,s in ipairs({-1,1}) do place("cap186_"..i,"bearingCap186",rear+right*(.070*s),aft) end end
  if out and free then
   for i,s in ipairs({-1,1}) do
    for j,h in ipairs({1,-1}) do
     bolt("cap",i*2-2+j,rear+right*(.070*s)-forward*.030+up*(.043*h),forward*(-1),aft)
    end
   end
  end
  if not c.coverOff then
   local s,a=D.plugSeat,D.plugAxis
   local along=right*a.x+forward*a.y+up*a.z
   bolt("plug",1,rear+right*s.x+forward*s.y+up*s.z,along,quatFromDir((up-along*along:dot(up)):normalized(),along))
  end
 end
 S.underSeats.diff=rear
 S.underSeats.ratio=rear-forward*.02
 local reach=forward*.085
 if c.diff>0 or n>0 or not free or S.grip10 then t.diff=c.diff>0 and out and rear-reach or c.diff==0 and rear-reach+up*.05 or rear-forward*.121+right*.154 end
 if c.diff==0 then t.ratio=rear-forward*.03-up*.03 end
 if c.coverOff then t.gasket186=rear-forward*(D.face-.004)+up*.105 end
end
return D
end
