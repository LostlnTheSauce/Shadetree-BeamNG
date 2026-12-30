-- 1.8.6 wet nitrous kit, bolted up by hand. Seats, real fasteners, what holds
-- what, and what a loose piece does to the bottle and to a running engine.
-- Metres in the carb pad frame, the trunk floor frame and the frame of the dash
-- panel, as nitrous186.py models them. See docs/RealParts186-nitrous.md.
local W={}
local aim=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local GASKET,PLATE,LIFT,AXIS=.0015,.0127,.185,.111

-- PIECES in the order they come out of the box.
local list={
 {"cradle","p5cradle230","Bottle cradle","trunk"},{"bottle","p5bottle","Nitrous bottle","trunk"},
 {"studs","p5studs186","Long carb studs","bay"},{"low","p5gasketA186","Carb gasket","bay"},{"plate","p5plate","Wet plate","bay"},
 {"top","p5gasketB186","Carb gasket","bay"},{"blue","p5blue","Nitrous solenoid","bay"},{"red","p5red","Fuel solenoid","bay"},
 {"line","p5lineLoose120","Blue feed line","bay"},{"feedT","p5feedT","Fuel tee and hose","bay"},
 {"switch","p5switch","Switch panel","dash"},{"harness","p5loom186","Wiring harness","bay"}}
W.list=list
-- 1.9.6: 6-71 and 8-71 carry two carburetors. The first plate goes under the
-- front one with the solenoids, a second plate under the rear one is fed by a
-- tube from each solenoid. performance.twin196 says that kit was bought, its
-- pieces live in wet186 like the studs and gaskets do.
local second={
 {"studsR","p5studsB196","Long carb studs","bay"},{"lowR","p5gasketC196","Carb gasket","bay"},{"plateR","p5plateB196","Second wet plate","bay"},
 {"topR","p5gasketD196","Carb gasket","bay"},{"blueR","p5tubeBlue196","Nitrous tube to the second plate","bay"},{"redR","p5tubeRed196","Fuel tube to the second plate","bay"}}
local all={}
for _,t in ipairs({list,second}) do for _,r in ipairs(t) do all[#all+1]=r end end
W.second,W.all=second,all
local rear={}
for _,r in ipairs(second) do rear[r[1]]=true end
local base={bottle=true,plate=true,blue=true,red=true,line=true,feedT=true,switch=true}
local extra={cradle=true,studs=true,low=true,top=true,harness=true}
local plugs={wireP="switch",wireS="blue",wireT="plate"}
local info={}
for _,r in ipairs(all) do info[r[1]]=r end
local addons={n2prog={"Progressive controller","switch","p12prog"},n2safety={"Activation safety","switch","p12safety"},n2purge={"Purge kit","line","p12purge"},
 n2heater={"Bottle heater","bottle","p12heater"},n2blanket={"Bottle blanket","bottle","p12blanket"},n2gauge={"Bottle pressure gauge","bottle","p12gauge"}}
W.addons=addons

local function perf(d) return d and d.performance end
local function game() return shadetree_parts120 and shadetree_bay1000 end
-- The real garage, where every piece is an object. Bare rule tests have none.
function W.live(d)
 local p=perf(d)
 return p and p.kit and d.bay1000 and game() and true or false
end
-- SAVE. performance.wet186 only lists what is off, unplugged or turned the wrong
-- way. Nothing in it means fitted, plugged in, right way round.
local function off(p,k) return p.wet186 and p.wet186[k] or false end
function W.on(p,k)
 if base[k] then return p[k] and true or false end
 if extra[k] then return p.kit and not off(p,k) or false end
 if rear[k] then return p.twin196 and not off(p,k) or false end
 if addons[k] then return p.n120 and p.n120[k:sub(3)] or false end
 if plugs[k] then return W.on(p,"harness") and W.on(p,plugs[k]) and not off(p,k) end
 return false
end
local on=W.on
local function carb(d) local A=shadetree_assembly;return A and A.installed(d) end
-- What the carburetors stand on: 0 the intake, 1 the plate of the 177, 2 the plate for two.
local function mode(p)
 local b=p.roots
 if not b or not b.adapter or b.size==0 then return 0 end
 return b.size==3 and 1 or 2
end
W.mode=mode
local function note(p,k,v)
 p.wet186=p.wet186 or {}
 p.wet186[k]=v
end
function W.valid(p)
 local t=p.wet186
 if p.twin196~=nil and (p.twin196~=true or not p.kit) then return false end
 for _,k in ipairs({"jet2","fuel2"}) do
  local n=p[k]
  if n~=nil and (not p.twin196 or type(n)~="number" or n%1~=0 or n<1 or n>4) then return false end
 end
 if p.twin196 then
  if type(t)~="table" then return false end
  local up=on(p,"plateR")
  if up and mode(p)~=2 or not up and (on(p,"topR") or on(p,"blueR") or on(p,"redR")) then return false end
  if on(p,"blueR") and not p.blue or on(p,"redR") and not p.red then return false end
 end
 if t==nil then return true end
 if type(t)~="table" or not p.kit then return false end
 for k,v in pairs(t) do
  if k=="roll" then if v~=-2 and v~=-1 and v~=0 and v~=2 then return false end
  elseif not extra[k] and not plugs[k] and not (rear[k] and p.twin196) or v~=true then return false end
 end
 if t.cradle and p.bottle or t.roll and not p.bottle or not p.plate and not t.top then return false end
 if t.harness and (t.wireP or t.wireS or t.wireT) then return false end
 return true
end
function W.fresh(p) p.wet186={cradle=true,studs=true,low=true,top=true,harness=true} end
function W.buySecond(p)
 p.wet186=p.wet186 or {}
 p.twin196=true
 for k in pairs(rear) do p.wet186[k]=true end
end
-- Kits from before 1.8.6: what stood on the engine stays there. Pieces that did
-- not exist yet come loose with the plate or panel they belong to.
function W.migrate(d)
 local p=perf(d)
 if not p or not p.kit or p.wet186 then return end
 p.wet186={}
 if not p.plate then
  note(p,"top",true);note(p,"low",true);note(p,"studs",true)
 end
 if not p.switch then note(p,"harness",true) end
end
-- Notches of 45 degrees. One toward the front of the car is right: the pickup
-- tube inside then lies at the back, where the liquid runs to when the car goes.
function W.roll(p) return p.wet186 and p.wet186.roll or 1 end

-- FASTENERS
local function set(points,label,o)
 local out={}
 for i,p in ipairs(points) do
  out[i]={p[1],p[2],p[3],size=o.size,torque=o.torque or 12,mesh=o.mesh,side=o.side,forward=o.forward,left=o.left,back=o.back,trunk=o.trunk,
   label=label..(#points>1 and " "..i or "")}
 end
 return out
end
local function both(...) local out={};for _,a in ipairs({...}) do for _,o in ipairs(a) do out[#out+1]=o end end;return out end
local fixed={
 cradle=set({{-.15,-.1095,.004},{.15,-.1095,.004},{-.15,.1095,.004},{.15,.1095,.004}},"Cradle bolt",{size="1/2",torque=20}),
 bottle=set({{-.12,-.108,.115},{.12,-.108,.115}},"Bottle clamp bolt",{size="1/2",torque=15}),
 blue=both(set({{-.12,.062,.0171}},"Solenoid bracket bolt",{size="7/16"}),set({{-.108,.022,.0245}},"Nitrous tube nut",{size="1/2",mesh="r6Union"})),
 red=both(set({{.12,.062,.0171}},"Solenoid bracket bolt",{size="7/16"}),set({{.108,.022,.0245}},"Fuel tube nut",{size="1/2",mesh="r6Union"})),
 blueR=both(set({{-.163,.158,.213}},"Nitrous tube nut",{size="1/2",back=true,mesh="r6Union"}),set({{-.108,-.094,.2095}},"Nitrous tube nut at the plate",{size="1/2",mesh="r6Union"})),
 redR=both(set({{.163,.158,.213}},"Fuel tube nut",{size="1/2",back=true,mesh="r6Union"}),set({{.108,-.094,.2095}},"Fuel tube nut at the plate",{size="1/2",mesh="r6Union"})),
 switch=set({{-.069,-.0515,.165},{.069,-.0515,.165}},"Panel screw",{size="flat",torque=2,back=true,mesh="p5screw186"}),
 n2prog=set({{-.069,.0336,0},{.069,.0336,0}},"Controller screw",{size="flat",torque=2,back=true,mesh="p5screw186"}),
 n2safety=set({{.043,.027,-.002}},"Safety module screw",{size="flat",torque=2,back=true,mesh="p5screw186"}),
 n2purge=set({{.030,0,0}},"Purge tee nut",{size="9/16",side=true,mesh="r6Union"}),
 n2heater=set({{0,-.122,-.088}},"Heater strap screw",{size="flat",torque=2,back=true,mesh="p5screw186"}),
 n2blanket=set({{0,-.1256,-.072}},"Blanket buckle",{size="hand",torque=0,back=true,mesh="p5buckle186"}),
 n2gauge=set({{0,0,-.056}},"Gauge nut",{size="9/16",mesh="r6Union"})}
-- Where the first plate lies, by mode().
local OFF={[0]={0,0},{0,LIFT},{.120,LIFT}}
local BACK=-.116
local function lines(y,lift)
 local a=set({{-.174,.062+y,.027+lift}},"Feed line nut",{size="9/16",left=true,mesh="r6Union"})
 local b=set({{-.249,0,AXIS}},"Feed line nut at the bottle",{size="9/16",left=true,mesh="r6Union",trunk=true})
 return {a[1],b[1]},a
end
local function clamps(y,lift)
 local a=set({{.4214,.1489,-.0229}},"Fuel tee clamp",{size="flat",torque=2,side=true,mesh="p5clampScrew186"})
 local b=set({{.184,.069+y,.0386+lift}},"Solenoid hose clamp",{size="flat",torque=2,forward=true,mesh="p5clampScrew186"})
 return {a[1],b[1]}
end
local lineAt,openAt,teeAt={},{},{}
for i=0,2 do lineAt[i],openAt[i]=lines(OFF[i][1],OFF[i][2]);teeAt[i]=clamps(OFF[i][1],OFF[i][2]) end
local suffix={[0]="","177","Twin196"}
local function shift(p) local o=OFF[mode(p)];return vec3(0,o[1],o[2]) end
function W.bolts(p,k)
 if k=="line" then return ((p.free230 or not p.line) and openAt or lineAt)[mode(p)] end
 if k=="feedT" then return teeAt[mode(p)] end
 return fixed[k]
end
local function piece(id) return id and (id:match("^fix(n2%a+)%d$") or id:match("^fix(%a+)%d$")) end
function W.owns(id)
 local k=id and (id:match("^(n2%a+)%d?$") or id:match("^(%a+)%d?$"))
 return k and (info[k] or addons[k]) and true or false
end
local function stops(d) return d.bay1000 and d.bay1000.stops120 end
local function stop(d,k,i) local t=stops(d);return t and t["fix"..k..i] or 3 end
W.stop=stop
local function clear(d,id,n)
 local b=d.bay1000
 if not b then return end
 b.stops120=b.stops120 or {}
 b.stops120[id]=n
 if not next(b.stops120) then b.stops120=nil end
end
-- 0 tight, 1 hand loose.
local function slack(d,k,i) return (3-stop(d,k,i))/3 end
local function loose(d,k)
 local p,n=perf(d),0
 local b=W.bolts(p,k)
 if not b or not on(p,k) or not stops(d) then return 0 end
 for i=1,#b do n=n+slack(d,k,i) end
 return n/#b
end
W.loose=loose

-- ROWS for parts120: every piece bought, fitted or not.
function W.rows(d,add)
 local p=perf(d)
 for _,r in ipairs(list) do
  local k=r[1]
  if k~="bottle" or p.exchange090~="returned" then
   local row=add(k,r[3],r[2],on(p,k))
   row.wet186,row.bolts=k,W.bolts(p,k)
  end
 end
 if p.twin196 then for _,r in ipairs(second) do
  local row=add(r[1],r[3],r[2],on(p,r[1]))
  row.wet186,row.bolts=r[1],W.bolts(p,r[1])
 end end
end
function W.dress(p,row) row.wet186,row.bolts=row.id,W.bolts(p,row.id) end

-- WHAT IS IN THE WAY. Nil when a piece goes on, or comes off. Never about bolts.
local function manifold(d) local A=shadetree_assembly;return A and A.manifold and A.manifold(d) end
local function vehicle(d) return d.service and d.service.stage=="vehicle" end
local function flange(d,p)
 local b=p.roots
 if b and b.base then
  if b.size==0 or not b.adapter then return "There is no carb flange here yet" end
  return b.size~=3 and not p.twin196 and "Two carburetors sit on this blower   /   One plate only feeds half of it   /   The laptop has a second one" or nil
 end
 local m=manifold(d)
 if not m then return "There is no intake to put it on" end
 if m~="dual" then return "This intake has a two-barrel flange   /   The holes do not line up" end
end
local function frontCarb(d) return perf(d).roots.second end
-- The second plate and what belongs to it.
local function behind(d,p,k,up)
 if up and mode(p)~=2 then return "It goes under the second carburetor of a 6-71 or 8-71   /   There is one carburetor here" end
 if k=="blueR" or k=="redR" then
  if not up then return end
  if not on(p,"plateR") then return "It screws into the second plate   /   That goes on first" end
  if not p[k=="blueR" and "blue" or "red"] then return "It screws into the back of the "..(k=="blueR" and "nitrous" or "fuel").." solenoid   /   That goes on first" end
  return
 end
 if carb(d) then return "The carburetor is in the way" end
 if k=="lowR" then return on(p,"plateR") and "The plate is in the way" or nil end
 if k=="topR" then return up and not on(p,"plateR") and "It goes on top of the plate" or nil end
 if k=="plateR" then
  if on(p,"topR") then return "A gasket lies on top of it" end
  if not up and (on(p,"blueR") or on(p,"redR")) then return "A tube is still screwed into it" end
 end
end
function W.block(d,k,up)
 local p=perf(d)
 local n=p.n120
 if rear[k] then return behind(d,p,k,up) end
 if k=="studs" or k=="low" or k=="plate" or k=="top" then
  local above=carb(d)
  if mode(p)==2 then above=frontCarb(d) end
  if above then return "The carburetor is in the way" end
  if up then local why=flange(d,p);if why then return why end end
 end
 if not vehicle(d) and up and info[k] and info[k][4]~="bay" then return "It goes in the car   /   Put the V8 back in first" end
 if (k=="line" or k=="harness" or k=="feedT") and up and not vehicle(d) then return "It runs through the car   /   Put the V8 back in first" end
 if k=="cradle" then return not up and p.bottle and "The bottle is still in it" or nil
 elseif k=="bottle" then
  if up then return not on(p,"cradle") and "Nothing here to hold it   /   The cradle goes in first" or nil end
  if p.line and not p.free230 then return "The blue line is still screwed to its valve" end
  if p.open then return "The valve is open" end
  for _,a in ipairs({"blanket","heater","gauge"}) do if n and n[a] then return "The "..a.." is still on it" end end
 elseif k=="low" then
  if p.plate then return "The plate is in the way" end
 elseif k=="plate" then
  if on(p,"top") then return "A gasket lies on top of it" end
  if up then
   if shadetree_street120 and shadetree_street120.rise(d)>0 then return "The studs are too short for a spacer and a plate" end
   return
  end
  if p.blue or p.red then return "The solenoids are bolted to it" end
  if on(p,"wireT") then return "The throttle switch is still plugged in" end
 elseif k=="top" then
  if up and not p.plate then return "It goes on top of the plate" end
 elseif k=="blue" or k=="red" then
  if up then return not p.plate and "Its bracket bolts to the wet plate   /   The plate goes on first" or nil end
  if on(p,"wireS") then return "It is still plugged in" end
  if on(p,k.."R") then return "The tube to the second plate is still screwed to it" end
  if k=="blue" and p.line then return "The blue line is still screwed to it" end
  if k=="red" and p.feedT then return "The fuel hose is still on it" end
 elseif k=="line" then
  if up then return not p.blue and "It screws into the nitrous solenoid   /   That goes on first" or nil end
  if not p.free230 then return "The other end is still on the bottle" end
  if n and n.purge then return "The purge valve is still on it" end
 elseif k=="feedT" then
  if up and not p.red then return "Its hose pushes onto the fuel solenoid   /   That goes on first" end
 elseif k=="switch" then
  if up then return end
  if on(p,"wireP") then return "It is still plugged in" end
  if n and (n.prog or n.safety) then return "The "..(n.prog and "controller" or "safety module").." is still screwed to it" end
 elseif k=="harness" then
  if not up and (on(p,"wireP") or on(p,"wireS") or on(p,"wireT")) then return "It is still plugged in" end
 elseif addons[k] then
  local need=addons[k][2]
  if up and not p[need] then return ({switch="It screws to the switch panel   /   That goes in first",line="It goes in the blue line   /   That goes on first",bottle="It goes on the bottle   /   That goes in first"})[need] end
  if k=="n2heater" and n and n.blanket then return "The blanket is wrapped over it" end
  if p.open and (k=="n2purge" or k=="n2gauge") then return "There is bottle pressure behind it   /   Close the valve" end
 end
end
-- Put a piece on or take it off. The caller has checked block() and the bolts.
function W.set(d,k,up,exchange)
 local p=perf(d)
 local X=require("power120")
 if addons[k] then
  local a=k:sub(3)
  p.n120.loose[a]=nil
  p.n120[a]=up
  if a=="heater" and not up then p.n120.on=false end
 elseif extra[k] or rear[k] then
  note(p,k,not up or nil)
  if k=="harness" then local v=up or nil;note(p,"wireP",v);note(p,"wireS",v);note(p,"wireT",v) end
 else
  if k=="bottle" then
   if up and p.refill and (not p.exchange090 or exchange) then
    if p.exchange090 and p.exchange090~="returned" then return false,"Return the old bottle at the delivery pallet first" end
    p.lb,p.refill,p.exchange090,p.exchangePaid090=10,false,nil,nil
    if p.n120 then X.exchanged(p) end
   end
   -- It lands with the handle straight up. Turning it is up to the player.
   note(p,"roll",up and 0 or nil)
  elseif k=="line" then p.free230=up or nil
  elseif k=="switch" and not up then p.armed=false end
  -- A new piece brings an open connector: nothing plugs itself in.
  local wire=k=="switch" and "wireP" or k=="blue" and "wireS" or k=="plate" and "wireT"
  if wire and on(p,"harness") then note(p,wire,true) end
  p[k]=up
 end
 shadetree_performance.touch186(d,p)
 return true
end
function W.couple(d)
 local p=perf(d)
 if not p.line then return false,"There is no line here" end
 if p.free230 then
  if not p.bottle then return false,"There is no bottle to screw it to" end
  p.free230=nil
  clear(d,"fixline2",0)
 else
  if p.open then return false,"There is bottle pressure behind it   /   Close the valve" end
  if stop(d,"line",2)>0 then return false,"Its nut is still done up" end
  clear(d,"fixline2",nil)
  p.free230=true
 end
 shadetree_performance.touch186(d,p)
 return true,p.free230 and "Line off the bottle" or "Line on the valve   /   Loose"
end
function W.plug(d,k)
 local p=perf(d)
 if not on(p,"harness") or not on(p,plugs[k]) then return false,"Nothing to plug in here" end
 local out=not off(p,k)
 note(p,k,out or nil)
 shadetree_performance.touch186(d,p)
 return true,out and "Unplugged" or "Clicks in"
end
-- Jets sit in the flare under each tube nut. Undo the nut and swap the jet.
local jets={blue="jet",red="fuel",blueR="jet2",redR="fuel2"}
-- Horsepower the fitted jets are stamped for: nitrous, fuel. Each plate has its own pair.
function W.shots(p)
 local s=shadetree_performance.shot
 local two=mode(p)==2 and p.twin196
 return s[p.jet]+(two and on(p,"blueR") and s[p.jet2 or 1] or 0),s[p.fuel]+(two and on(p,"redR") and s[p.fuel2 or 1] or 0)
end
function W.jet(d,k)
 local p=perf(d)
 if p.open and p.line and k=="blue" then return false,"There is bottle pressure behind it   /   Close the valve" end
 local f=jets[k]
 p[f]=(p[f] or 1)%4+1
 shadetree_performance.touch186(d,p)
 return true,(k:match("^blue") and "Nitrous" or "Fuel").." jet   /   "..shadetree_performance.shot[p[f]].." hp"
end
-- E on a bolt head. Only the two tube nuts have something behind them.
local function jetUnder(d,id)
 local k=id=="fixblue2" and "blue" or id=="fixred2" and "red" or id=="fixblueR2" and "blueR" or id=="fixredR2" and "redR"
 return k and perf(d) and on(perf(d),k) and stop(d,k,2)==0 and k or nil
end
function W.nut(d,id)
 local k=jetUnder(d,id)
 if k then return W.jet(d,k) end
end
function W.hint(d,id)
 local k=jetUnder(d,id)
 if k then local p=perf(d);return "E   Swap the "..shadetree_performance.shot[p[jets[k]] or 1].." hp jet   /   Scroll up to tighten" end
end
function W.scroll(d,k,delta)
 local p=perf(d)
 if k=="bottle" and p.bottle then
  if stops(d)==nil or stop(d,"bottle",1)>0 or stop(d,"bottle",2)>0 then return false,"The clamps hold it" end
  if p.line and not p.free230 then return false,"The blue line keeps it from turning" end
  local n=W.roll(p)+(delta>0 and 1 or -1)
  if n>2 or n<-2 then return false,"The valve is against the floor" end
  note(p,"roll",n~=1 and n or nil)
  shadetree_performance.touch186(d,p)
  return true
 end
end

-- WHERE THINGS ARE
local function rot(x,y,z) return quatFromEuler(x,y,z) end
local function frame(S) return S.engineFrame180 or S.transfer and S.transfer.rot or S.rot end
function W.frames(S,q)
 local o={q=q or frame(S),S=S}
 local p=perf(S.data)
 o.lift,o.mode=shift(p),mode(p)
 o.rear=vec3(0,BACK,LIFT)
 if vehicle(S.data) and S.centre then
  local D=shadetree_diagnosis
  o.trunk=D and D.trunkFrame186 and D.trunkFrame186(S) or S.centre+S.rot*vec3(-.34,-1.93,.585)
  local X=require("power120")
  local hubs=shadetree_chassis and shadetree_chassis.hubs and shadetree_chassis.hubs(S) or {}
  local cabin=#hubs==4 and (hubs[1]+hubs[2])*.5-S.rot*vec3(0,1.38,.30) or S.centre
  o.dash=cabin+S.rot*vec3(X.dash(X.panel170))
 end
 return o
end
-- Origin and axes of a piece's mesh.
function W.pose(o,k)
 local S,q,p=o.S,o.q,perf(o.S.data)
 if k=="cradle" then return o.trunk,S.rot end
 if k=="bottle" or k=="n2gauge" then
  if not o.trunk then return end
  local r=rot(W.roll(p)*math.pi/4,0,0)*S.rot
  local at=o.trunk+S.rot*vec3(0,0,AXIS)-r*vec3(0,0,AXIS)
  if k=="bottle" then return at,r end
  return at+r*vec3(-.232,-.082,AXIS),rot(-math.pi/2,0,0)*r
 end
 if k=="n2heater" or k=="n2blanket" then return o.trunk and o.trunk+S.rot*vec3(0,0,k=="n2heater" and .202 or .22),S.rot end
 if k=="switch" then return o.dash,S.rot end
 if k=="n2prog" then return o.dash and o.dash+S.rot*vec3(0,-.088,.098),S.rot end
 if k=="n2safety" then return o.dash and o.dash+S.rot*vec3(-.112,-.0815,.140),S.rot end
 if not S.mount then return end
 -- Lines and wires stay with the car while the engine is out of it.
 if (k=="line" or k=="feedT" or k=="harness" or k=="n2purge") and not vehicle(S.data) then return end
 if k=="line" or k=="feedT" or k=="blueR" or k=="redR" or k=="harness" and o.mode==2 then return S.mount,q end
 if rear[k] then return S.mount+q*(o.rear+vec3(0,0,k=="topR" and GASKET+PLATE or 0)),q end
 if k=="n2purge" and o.mode==2 then return S.mount+q*vec3(-.232,.155,.209),rot(0,0,-.85)*q end
 if k=="n2purge" then return S.mount+q*(vec3(-.243,.027,.0262)+o.lift*.97),rot(0,0,-math.pi/4)*q end
 return S.mount+q*(o.lift+vec3(0,0,k=="top" and GASKET+PLATE or 0)),q
end
-- Bolts follow their piece. The bottle's clamps belong to the cradle and stay.
local function anchor(o,k,b)
 if b and b.trunk or k=="bottle" then return o.trunk,o.S.rot end
 return W.pose(o,k)
end
W.anchor=anchor
-- The end of the blue line at the bottle.
local function tail(o)
 return o.trunk and o.trunk+o.S.rot*vec3(-.262,perf(o.S.data).free230 and -.126 or 0,AXIS)
end
-- Connectors. Pulled ones hang a little behind their socket.
local wires={wireP={.040,-.060,-.056},wireS={-.1184,-.0205,.038},wireT={.1186,-.0755,.042}}
local function connector(o,k)
 local p=perf(o.S.data)
 if not on(p,"harness") then return end
 local a,out=wires[k],off(p,k)
 if k=="wireP" then
  if not o.dash then return end
  return o.dash+o.S.rot*(vec3(unpack(a))+(out and vec3(.012,.01,-.034) or vec3(0,0,0))),rot(-math.pi/2,0,0)*o.S.rot
 end
 if not o.S.mount then return end
 return o.S.mount+o.q*(o.lift+vec3(unpack(a))+(out and vec3(0,-.030,-.016) or vec3(0,0,0))),o.q
end
-- The carb and everything on it stand higher with a plate under them.
-- With two of them this is the rear one, the player's own. riseFront is the other.
function W.rise(d)
 local p=perf(d)
 if not p or not p.kit then return 0 end
 if mode(p)==2 then return on(p,"plateR") and PLATE+2*GASKET or 0 end
 if not p.plate or flange(d,p) then return 0 end
 return PLATE+2*GASKET
end
function W.riseFront(d)
 local p=perf(d)
 return p and p.kit and mode(p)==2 and p.plate and PLATE+2*GASKET or 0
end
-- What still lies on the blower's carb plate.
function W.onPlate(d)
 local p=perf(d)
 if not p or not p.kit then return end
 if p.plate or on(p,"plateR") then return "The wet plate is still on top" end
 if p.wet186 and mode(p)>0 and (on(p,"studs") or on(p,"studsR")) then return "The long carb studs are still in it" end
end

-- The intake cannot come off from under the plate and its studs.
function W.stacked(d)
 local p=perf(d)
 if not p or not p.kit or p.roots and p.roots.base then return end
 if p.plate then return "The wet plate is still on it" end
 if on(p,"studs") and p.wet186 then return "The long carb studs are still in it" end
end
local SHORT="The studs are too short to come through the plate"
function W.seatCarb(d)
 local p=perf(d)
 if not p or not p.kit then return end
 if mode(p)==2 then return on(p,"plateR") and not on(p,"studsR") and SHORT or nil end
 if p.plate and not on(p,"studs") then return SHORT end
end
function W.seatFront(d)
 local p=perf(d)
 if p and p.kit and p.plate and not on(p,"studs") then return SHORT end
end

-- PICKING. Boxes in the frame of each piece: centre then size, in mm.
local shapes
shapes=function(p,k)
 local m=mode(p)
 local l=OFF[m][2]*1000
 if m==2 then
  if k=="line" then return {{-205,176,212,40,34,16},{-240,136,207,70,80,18},{-318,-10,170,100,200,60}} end
  if k=="feedT" then return {{408,161,-44,34,40,64},{352,162,66,80,40,130},{282,178,176,80,40,90},{215,182,212,60,24,20}} end
  if k=="harness" then return {{-226,-400,246,28,70,34},{-206,-270,234,40,190,24},{-168,-90,222,34,190,18},{-134,20,212,44,70,30},{0,2,190,230,14,12},{136,70,223,16,120,20}} end
 end
 if k=="blueR" or k=="redR" then
  local s=k=="blueR" and -1 or 1
  return {{s*155,120,212,30,90,16},{s*142,10,211,16,150,14},{s*125,-86,226,48,34,32}}
 end
 if k=="studsR" or k=="lowR" or k=="topR" then return shapes(p,k:sub(1,-2)) end
 if k=="plateR" then return {{0,0,8,194,206,13}} end
 if k=="cradle" then
  if p.bottle then return {{-120,-104,52,36,18,104},{120,-104,52,36,18,104},{-120,104,52,36,18,104},{120,104,52,36,18,104}} end
  return {{-120,0,55,38,254,110},{120,0,55,38,254,110}}
 elseif k=="bottle" then return {{0,0,111,370,168,168},{-218,0,111,60,42,42}}
 elseif k=="studs" then return {{-83,-89,22,12,12,48},{83,-89,22,12,12,48},{-83,89,22,12,12,48},{83,89,22,12,12,48}}
 elseif k=="low" or k=="top" then return {{0,0,1,192,204,3}}
 elseif k=="plate" then return {{0,0,8,194,206,13},{114,-50,34,24,36,40}}
 elseif k=="blue" then return {{-153,62,50,42,44,74},{-126,62,18,28,26,8},{-128,24,38,48,12,34},{-122,8,40,16,60,20}}
 elseif k=="red" then return {{153,62,50,42,44,74},{126,62,18,28,26,8},{128,24,38,48,12,34}}
 elseif k=="line" then return {{-205,52,27+l,40,34,16},{-270,-10,24+l*.88,90,100,18},{-350,-120,12+l*.55,70,120,30+l*.3}}
 elseif k=="feedT" then return {{408,161,-44,34,40,64},{352,150,8+l*.35,80,40,40+l*.4},{282,112,32+l*.8,80,60,22+l*.2},{212,68,28+l,80,34,20}}
 elseif k=="switch" then return {{0,-42,0,160,98,96},{-69,-34,100,14,34,110},{69,-34,100,14,34,110}}
 elseif k=="n2purge" then return {{0,0,-7,78,14,14},{0,0,17,34,34,60},{1,38,2,12,40,14},{1,53,45,12,12,86}}
 elseif k=="n2safety" then return {{0,0,4,78,54,38},{44,29,-1,24,3,20}}
 elseif k=="harness" then return {{-226,-400,61,28,70,34},{-212,-290,51,30,170,18},{-160,-160,38,80,70,16},{0,-168,29,190,24,14}}
 end
end
W.shapes=shapes
local function bounds(m) return shadetree_bounds1000 and shadetree_bounds1000[m] end
local function boxes(o,k)
 local p=perf(o.S.data)
 local at,q=W.pose(o,k)
 if not at then return {} end
 local s=shapes(p,k)
 if s then
  local out={}
  for i,b in ipairs(s) do out[i]=aim.box(at+q*(vec3(b[1],b[2],b[3])*.001),q,b[4]*.001,b[5]*.001,b[6]*.001) end
  return out
 end
 local g=addons[k] and bounds(addons[k][3])
 return g and {aim.mesh(at,q,g)} or {}
end
local function near(S,o,eye)
 return S.mount and (S.mount-eye):length()<2.6,o.trunk and not S.lock230 and (o.trunk-eye):length()<2.4,o.dash and (o.dash-eye):length()<1.9
end
local function pieces(S,o,eye)
 local p=perf(S.data)
 local bay,trunk,dash=near(S,o,eye)
 local out={}
 local function add(k,where) if where and on(p,k) then out[#out+1]=k end end
 for _,r in ipairs(all) do add(r[1],r[4]=="bay" and bay or r[4]=="trunk" and trunk or r[4]=="dash" and dash) end
 for k,a in pairs(addons) do add(k,a[2]=="bottle" and trunk or a[2]=="line" and bay or a[2]=="switch" and dash) end
 return out
end
-- The carburetor hides what lies under it.
local function body(S,o)
 local out={}
 if not S.mount then return out end
 local function one(seat,rise)
  local at=S.mount+o.q*(seat+vec3(0,0,rise))
  out[#out+1]=aim.box(at+o.q*vec3(0,0,.052),o.q,.17,.19,.076)
  out[#out+1]=aim.box(at+o.q*vec3(0,0,.046),o.q,.12,.268,.05)
  out[#out+1]=aim.box(at+o.q*vec3(0,0,.108),o.q,.142,.142,.044)
 end
 if carb(S.data) then one(o.mode==2 and o.rear or o.lift,W.rise(S.data)) end
 if o.mode==2 and frontCarb(S.data) then one(o.lift,W.riseFront(S.data)) end
 return out
end
local function hits(list,eye,f,limit,pad)
 local best
 for _,b in ipairs(list) do local t=aim.ray(b,eye,f,pad or .002,limit);if t and (not best or t<best) then best=t end end
 return best
end
-- Small things worked by hand: valve, line end, connectors, switches.
local function controls(S,o)
 local p=perf(S.data)
 local n,out=p.n120,{}
 local function add(k,at,r) if at then out[#out+1]={k,at,r or .022} end end
 local trunk=o.trunk and not S.lock230
 if trunk and p.bottle then local at,q=W.pose(o,"bottle");add("valve",at+q*vec3(-.232,0,AXIS+(p.open and .072 or .056)),.030) end
 if trunk and p.line and (p.free230 or stop(S.data,"line",2)==0) then add("coupling230",tail(o)+S.rot*vec3(-.012,0,0),.026) end
 for k in pairs(plugs) do if on(p,plugs[k]) then add(k,(connector(o,k)),.020) end end
 if o.dash and p.switch then
  local function face(x,y,z) return o.dash+S.rot*vec3(x,y,z) end
  add("arm",face(.039,-.104,.004));add("retard",face(-.036,-.108,0));add("mode",face(.061,-.104,.031),.015)
  if n and n.heater then add("n2heat",face(-.052,-.092,-.030),.015) end
  if n and n.purge then add("n2button",face(.050,-.094,-.034),.015) end
  if n and n.prog then add("n2ramp",face(.030,-.100,.128),.015) end
 end
 return out
end
W.controls=controls
local function limitOf(limit) return min(limit or 2,2.0) end
function W.pick(S,eye,f,limit)
 local d=S.data
 local p=perf(d)
 if not W.live(d) or d.service.stage=="hoist" or not S.rot then return end
 local o=W.frames(S)
 limit=limitOf(limit)
 local depth,id
 for _,k in ipairs(pieces(S,o,eye)) do
  local t=hits(boxes(o,k),eye,f,limit)
  if t and (not depth or t<depth) then depth,id=t,k end
 end
 local cover=hits(body(S,o),eye,f,limit,-.014)
 local best,edge
 for _,c in ipairs(controls(S,o)) do
  local miss,t=aim.off(c[2],eye,f)
  if t>.05 and t<=limit and miss<c[3] and (not edge or miss/c[3]<edge) and not (cover and cover<t-.02) and not (depth and depth<t-.08) then
   best,edge={kind="performance",id=c[1],pos=c[2],distance=t,hex186=true,wet186=true},miss/c[3]
  end
 end
 if id and cover and cover<depth then id=nil end
 return id and {kind="performance",id=id,pos=eye+f*depth,distance=depth,solid186=true,wet186=true},best,edge and edge*.02
end
-- A bolt head looked straight at. Its own piece may be around it, another piece
-- in front of it hides it.
function W.hex(S,eye,f,limit)
 local d=S.data
 local t=S.serviceTargets
 if not t or not W.live(d) or not S.rot then return end
 limit=limitOf(limit)
 local o,best,edge
 for id,at in pairs(t) do
  local k=piece(id)
  if k and (info[k] or addons[k]) then
   local miss,depth=aim.off(at,eye,f)
   if depth>.05 and depth<=limit and miss<.014 and (not edge or miss<edge) then
    o=o or W.frames(S)
    local hidden=false
    for _,other in ipairs(pieces(S,o,eye)) do
     local room=(other==k or k=="bottle" and other=="cradle") and .10 or .040
     if depth>room and hits(boxes(o,other),eye,f,depth-room,(other==k or addons[other]) and -.014 or -.007) then hidden=true;break end
    end
    if not hidden and depth>.03 and hits(body(S,o),eye,f,depth-.03,-.014) then hidden=true end
    if not hidden then best,edge={kind="service",id=id,pos=at,distance=(at-eye):length(),hex186=true,wet186=true},miss end
   end
  end
 end
 return best,edge
end
local control={valve="Bottle valve",coupling230="Blue feed line",wireP="Panel connector",wireS="Solenoid connector",wireT="Throttle switch connector",
 arm="Arming switch",retard="Timing retard",mode="Spray mode",n2heat="Bottle heater switch",n2button="Purge button",n2ramp="Controller ramp"}
function W.title(id) return control[id] or info[id] and info[id][3] or addons[id] and addons[id][1] end
function W.label(d,id)
 local p=perf(d)
 local n=p.n120
 local shots=shadetree_performance.shot
 if id=="valve" then return p.open and "E   Close" or "E   Open" end
 if id=="coupling230" then return p.free230 and (p.bottle and "E   Screw onto the valve" or "Blue feed line") or "E   Take off the valve" end
 if plugs[id] then return off(p,id) and "E   Plug in" or "E   Unplug" end
 if id=="arm" then return p.armed and "E   Off" or "E   On" end
 if id=="mode" then return (p.auto and "Automatic at full throttle" or "Button").."   /   E   Change" end
 if id=="retard" then return "Retard "..p.retard.."°   /   Scroll   Change" end
 if n then
  if id=="n2button" then return "E   Purge" end
  if id=="n2heat" then return n.on and "E   Off" or "E   On" end
  if id=="n2ramp" then return string.format("Ramp %.1f s   /   Scroll   Change",n.ramp/10) end
 end
 if not on(p,id) then return end
 if id=="bottle" and stops(d) and stop(d,"bottle",1)==0 and stop(d,"bottle",2)==0 and not W.block(d,"bottle",false) then return "E   Lift out   /   Scroll   Turn it" end
 if id=="n2prog" and loose(d,id)==0 then return string.format("Start %d%%   /   Scroll   Change",n.start*10) end
 if id=="n2gauge" and loose(d,id)==0 then return string.format("%d psi",p.open and p.bottle and floor(require("power120").pressure(n.bottleF)/10+.5)*10 or 0) end
 return W.block(d,id,false)
end

-- SEATS. Both gaskets are the same part: the one in hand goes where it is needed.
-- With two plates the one looked at counts, else the first that still needs it.
local gasket,stud={low=true,top=true,lowR=true,topR=true},{studs=true,studsR=true}
function W.slot(d,k,S,eye,f)
 local p=perf(d)
 local g=gasket[k]
 if not g and not stud[k] then return k end
 local function want(back)
  if not g then return back and "studsR" or "studs" end
  return (on(p,back and "plateR" or "plate") and "top" or "low")..(back and "R" or "")
 end
 if mode(p)~=2 or not p.twin196 then return want(false) end
 if S and S.mount and eye and f then
  local q=frame(S)
  local a=aim.off(S.mount+q*vec3(0,OFF[2][1],LIFT),eye,f)
  local b=aim.off(S.mount+q*vec3(0,BACK,LIFT),eye,f)
  return want(b<a)
 end
 return want(on(p,want(false)))
end
local family={p5gasketA186=1,p5gasketB186=1,p5gasketC196=1,p5gasketD196=1,p5studs186=2,p5studsB196=2}
function W.regrip(S,want)
 local d=S.data
 local b=d.bay1000
 local held=b.items[S.grip10]
 local other=held and family[held.sku120]
 if not other or other~=family[want] or held.sku120==want then return end
 other=want
 local mine=held.sku120
 local a,c="unit_"..mine,"unit_"..other
 local twin=b.items[c]
 b.items[c],b.items[a]=held,twin
 held.sku120,held.model=other,other
 if twin then twin.sku120,twin.model=mine,mine
 else for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if p.sku==other then p.sku,p.model=mine,mine end end end end
 local gone=b.issued090
 if gone then gone[mine],gone[other]=gone[other],gone[mine] end
 S.grip10=c
end
local seatMesh={line="p5blue",cradle="p5cradleShut186",switch="p5dash186"}
local function seatBox(S,o,k)
 local p=perf(S.data)
 local at,q=W.pose(o,k)
 if not at then return end
 if k=="line" then return aim.box(at+q*(vec3(-.215,.045,.027)+o.lift),q,.09,.07,.05) end
 if k=="bottle" then at,q=o.trunk,S.rot end
 if k=="harness" and o.mode==2 then return aim.box(at+q*vec3(-.05,-.10,.215),q,.38,.42,.07) end
 if k=="harness" then return aim.box(at+q*vec3(-.05,-.19,.040),q,.38,.25,.06) end
 if k=="feedT" then return aim.box(at+q*(vec3(.300,.115,.0)+o.lift*.5),q,.25,.12,.12+o.lift.z) end
 local g=bounds(addons[k] and addons[k][3] or seatMesh[k] or info[k][2])
 return g and aim.mesh(at,q,g)
end
W.seatBox=seatBox
local function zone(S,o,k)
 local where=info[k] and info[k][4] or addons[k][2]=="bottle" and "trunk" or addons[k][2]=="switch" and "dash" or "bay"
 if where=="trunk" then return o.trunk and not S.lock230 and aim.box(o.trunk+S.rot*vec3(0,0,.10),S.rot,.90,.60,.34),2.4 end
 if where=="dash" then return o.dash and aim.box(o.dash+S.rot*vec3(0,-.03,.03),S.rot,.62,.40,.46),1.9 end
 return S.mount and aim.box(S.mount+o.q*(vec3(0,.02,-.03)+o.lift*.5),o.q,.86,.92,.40+o.lift.z),2.6
end
function W.seat(S,k,eye,f)
 if S.data.service.stage=="hoist" or not S.rot then return end
 local o=W.frames(S)
 local wide,far=zone(S,o,k)
 if not wide or (wide.origin-eye):length()>far then return end
 local box=seatBox(S,o,k)
 if not box then return end
 local why=W.block(S.data,k,true)
 local function free(t) return t and t<2.25 and not (castRayStatic and t>castRayStatic(eye,f,3)+.065) end
 local t=aim.ray(box,eye,f,.055)
 if free(t) then return eye+f*t,why,box end
 t=aim.ray(box,eye,f,.18) or aim.ray(wide,eye,f,0)
 if free(t) then box.near=not why;return eye+f*t,why or "Aim at the outline",box end
end
-- Holding a piece shows where it goes from anywhere around that spot.
function W.outline(S,k)
 local eye=core_camera and core_camera.getPosition()
 if not eye or not S.rot then return end
 local o=W.frames(S)
 local wide=zone(S,o,k)
 if not wide or (wide.origin-eye):length()>3.2 then return end
 local box=seatBox(S,o,k)
 if box then
  local why=W.block(S.data,k,true)
  box.near=not why
  aim.draw(box,why,true)
 end
end
function W.carryTip(S,k)
 local trunk=info[k] and info[k][4]=="trunk" or addons[k] and addons[k][2]=="bottle"
 if trunk and S.lock230 then return "Open the trunk" end
 local engine=info[k] and info[k][4]=="bay" and k~="line" and k~="feedT" and k~="harness"
 if not engine and not vehicle(S.data) then return "Put the V8 back in the car first" end
 if info[k] and info[k][4]=="dash" or addons[k] and addons[k][2]=="switch" then return "From the driver's door, below the dash" end
end

-- WHAT LOOSE AND MISSING DOES
-- Lines and nuts under bottle pressure. Pounds a second with the valve open.
local function leaks(d)
 local p=perf(d)
 local out={}
 if not stops(d) or not p.open then return out,0 end
 local n=0
 local function add(id,x,most) if x>0 then out[#out+1]=id;n=n+most*x*x end end
 if p.line then
  if not p.free230 then add("fixline2",slack(d,"line",2),.10) end
  add("fixline1",slack(d,"line",1),.10)
  if on(p,"n2purge") then add("fixn2purge1",slack(d,"n2purge",1),.05) end
 end
 if on(p,"n2gauge") then add("fixn2gauge1",slack(d,"n2gauge",1),.03) end
 return out,n
end
W.leaks=leaks
function W.wired(p) return p.switch and on(p,"wireP") and on(p,"wireS") and on(p,"wireT") and true or false end
-- Power reaches the panel through its own plug.
function W.lit(p) return on(p,"wireP") end
-- leak per 10000 lb/s, fuel %, nitrous %, bottle turned wrong 0 to 2
function W.effect(d)
 local p=perf(d)
 if not p or not p.kit then return 0,100,100,0 end
 local _,leak=leaks(d)
 local fuel,gas=1,1
 if stops(d) then
  if p.red then fuel=fuel*(1-.55*slack(d,"red",2)) end
  if p.feedT then fuel=fuel*(1-.30*slack(d,"feedT",1))*(1-.45*slack(d,"feedT",2)) end
  if p.blue then gas=1-.45*slack(d,"blue",2) end
  -- Each plate has its own jet and its own nuts, so a loose tube only costs its share.
  if p.twin196 and mode(p)==2 then
   local s=shadetree_performance.shot
   local n,f=W.shots(p)
   local function part(k) return on(p,k) and 1-.45*max(slack(d,k,1),slack(d,k,2)) or 0 end
   local feed=p.feedT and (1-.30*slack(d,"feedT",1))*(1-.45*slack(d,"feedT",2)) or 1
   gas=(s[p.jet]*gas+s[p.jet2 or 1]*part("blueR"))/n
   fuel=(s[p.fuel]*(1-.55*(p.red and slack(d,"red",2) or 0))+s[p.fuel2 or 1]*part("redR"))/f*feed
  end
 end
 local r=p.bottle and W.roll(p) or 1
 return floor(leak*10000+.5),floor(fuel*100+.5),floor(gas*100+.5),r==1 and 0 or (r==0 or r==2) and 1 or 2
end
-- Air past a plate that has no gasket on one side. Steps for assembly.fault.
function W.rough(d)
 local p=perf(d)
 if not p or not p.kit then return 0 end
 local n=0
 if p.plate and (mode(p)==2 and frontCarb(d) or mode(p)~=2 and carb(d)) then n=(on(p,"low") and 0 or 2)+(on(p,"top") and 0 or 2) end
 if on(p,"plateR") and carb(d) then n=n+(on(p,"lowR") and 0 or 2)+(on(p,"topR") and 0 or 2) end
 return n
end
-- How much of its job a strapped or screwed add-on still does.
function W.grip(d,k) return 1-.7*loose(d,"n2"..k) end
local function sound(k,v,pitch) if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound(k,v,pitch) end end
local tick=setmetatable({},{__mode="k"})
-- Runs every frame for the car in the garage or on the road. True when the car
-- should hear about a change.
function W.update(d,dt)
 local p=perf(d)
 if not p or not p.kit then return false end
 local t=tick[d]
 if not t then t={hiss=0,shake=0};tick[d]=t end
 local a,b,c,e=W.effect(d)
 if a>0 and p.lb>0 and vehicle(d) then
  p.lb=max(0,p.lb-a*.0001*dt)
  t.hiss=t.hiss-dt
  if t.hiss<=0 then t.hiss=.55;sound("hose",min(.30,.05+a*.00012),1.30) end
 end
 local key=a..","..b..","..c..","..e
 local sent=t.key or "0,100,100,0"
 t.key=key
 return key~=sent
end
-- Loose metal: brackets and boxes buzz with the engine, the bottle and its
-- cradle knock when the car changes speed.
function W.rattle(d,rpm,dt)
 local p=perf(d)
 local t=tick[d]
 if not p or not p.kit or not t or rpm<400 or not stops(d) then return end
 local n=(p.blue and slack(d,"blue",1) or 0)+(p.red and slack(d,"red",1) or 0)+loose(d,"switch")+loose(d,"n2prog")+loose(d,"n2safety")
 t.shake=t.shake-dt
 if n>0 and t.shake<=0 then t.shake=.6;sound("metal",min(.12,.03+.04*n),1.7) end
end
function W.knock(d,speed,dt)
 local p=perf(d)
 local t=tick[d]
 if not p or not p.kit or not t or dt<=0 then return end
 local last=t.speed or speed
 t.speed=last+(speed-last)*min(1,dt*6)
 t.pause=max(0,(t.pause or 0)-dt)
 local n=p.bottle and max(loose(d,"cradle"),loose(d,"bottle")) or on(p,"cradle") and loose(d,"cradle")*.6 or 0
 if n>0 and t.pause==0 and abs(speed-last)>.35 then
  t.pause=.7
  sound("metal",min(.34,.10+.24*n),.62)
  return true
 end
end

-- DRAWING. diagnosis.lua calls this in place of its old kit block.
function W.hardware(S,q,rows,draw,part,hidden)
 local p=perf(S.data)
 local seen={}
 if p and p.kit then
  local o
  for _,r in ipairs(rows) do
   if r.wet186 and r.installed and r.bolts then
    o=o or W.frames(S,q)
    -- Each head may hang on another body than its neighbour.
    draw(S,r,function(b) return anchor(o,r.wet186,b) end,q,part,hidden)
    for i,b in ipairs(r.bolts) do seen["fix"..r.id..i]=b.mesh or "hex105" end
   end
  end
 end
 for id,mesh in pairs(S.wetHard186 or {}) do if not seen[id] and S.objects["svc_"..id] then part(id,mesh,hidden,q) end end
 S.wetHard186=next(seen) and seen or nil
end
function W.trunkShut(S,id)
 local k=S.lock230 and piece(id)
 return k and (k=="cradle" or k=="bottle" or id=="fixline2" or k=="n2gauge" or k=="n2heater" or k=="n2blanket") or false
end
function W.position(S,q,place,t,tool)
 local d=S.data
 local p=perf(d)
 local car=vehicle(d)
 local o=W.frames(S,q)
 local function show(k,model) local at,r=W.pose(o,k);if at then place(model,at,r) end end
 local function mark(k)
  local b=boxes(o,k)[1]
  local at=b and b.origin
  if not on(p,k) then local s=seatBox(S,o,k);at=s and s.origin end
  if at and not tool then t[k]=at end
 end
 for _,r in ipairs(all) do
  local k=r[1]
  if rear[k] and p.twin196 or not rear[k] and (car or k=="studs" or k=="low" or k=="plate" or k=="top" or k=="blue" or k=="red") then
   mark(k)
   if on(p,k) then
    if k=="cradle" then show(k,p.bottle and "p5cradleShut186" or "p5cradle230")
    elseif k=="bottle" then show(k,p.open and "p5bottleOpen230" or "p5bottle")
    elseif k=="line" or k=="feedT" then show(k,"p5"..k..suffix[o.mode])
    elseif k=="harness" and o.mode==2 then show(k,"p5loomTwin196")
    elseif k=="switch" then show(k,"p5dash186")
    -- The studs show through the plate, the lower gasket only as an edge.
    else show(k,r[2]) end
   end
  end
 end
 if car then
  for k,a in pairs(addons) do
   if p.n120 and p.n120.owned[k:sub(3)] and on(p,a[2]) then mark(k) end
   if on(p,k) then show(k,a[3]) end
  end
  if on(p,"harness") then
   if o.dash then place("p5loomCabin186",o.dash,S.rot) end
   for k in pairs(plugs) do local at,r=connector(o,k);if at then place("p5plug186_"..k,at,r,nil,"p5plug186") end end
  end
  if o.dash and p.switch then
   if on(p,"n2purge") then place("p5button186",o.dash+S.rot*vec3(.050,-.086,-.034),S.rot) end
   if on(p,"n2heater") then place("p5heat186",o.dash+S.rot*vec3(-.052,-.086,-.030),S.rot) end
   if p.armed and W.lit(p) then place("p17lamp",o.dash+S.rot*vec3(0,-.098,.028),S.rot,nil,"coach160litH") end
  end
  if p.line then
   local e=tail(o)
   place("p5union230",e,S.rot)
   if quatFromDir then
    local a=e+S.rot*vec3(-.071,.10,-.045)
    local span=S.mount+q*vec3(-.5,-3.13,-.078)-a
    local n=span:length()
    if n>.001 then
     local dir=span:normalized()
     local normal=abs(dir.x)<.95 and vec3(1,0,0) or vec3(0,1,0)
     place("p5tail230",a,quatFromDir(dir:cross(normal):normalized(),dir),n)
    end
   end
  end
  if not tool then for _,c in ipairs(controls(S,o)) do t[c[1]]=c[2] end end
 end
 -- The stamped jet stands in an open port.
 for k,f in pairs({blue="jet",red="fuel",blueR="jet2",redR="fuel2"}) do
  if S.mount and jetUnder(d,"fix"..k.."2") then
   local b=W.bolts(p,k)[2]
   local n=p[f] or 1
   place("insert_"..(rear[k] and "R" or "")..f..n,S.mount+q*((rear[k] and vec3(0,0,0) or o.lift)+vec3(b[1]*1.28,b[2]-.026,b[3]+.002)),q,nil,"p5insert230_"..n)
  end
 end
 -- Escaping nitrous freezes the nut it leaks from. Fuel drips off a clamp.
 if car then
  for _,id in ipairs((leaks(d))) do
   local k=piece(id)
   local b=W.bolts(p,k)[tonumber(id:sub(-1))]
   local at,r=anchor(o,k,b)
   if at then place("p5frost186_"..id,at+r*vec3(b[1],b[2],b[3]),(b.left and rot(0,math.pi/2,0)*r or b.side and rot(0,-math.pi/2,0)*r or r),nil,"p5frost186") end
  end
  local v=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
  if p.feedT and stops(d) and v and (not v.id or v.id==d.serial) and (v.rpm or 0)>300 then
   for i,b in ipairs(W.bolts(p,"feedT")) do
    local n=slack(d,"feedT",i)
    if n>.3 then
     local fall=(os.clock()*(.7+n)+i*.37)%1
     place("p5drip186_"..i,S.mount+q*vec3(b[1]-(i==1 and .008 or 0),b[2]-(i==2 and .010 or 0),b[3]-.022)-vec3(0,0,.34*fall*fall),S.rot,nil,"p5drip186")
    end
   end
  end
 end
 if S.lock230 then
  for _,k in ipairs({"cradle","bottle","valve","coupling230","n2heater","n2blanket","n2gauge"}) do t[k]=nil end
 end
end
return W
