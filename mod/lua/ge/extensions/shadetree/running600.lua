local tires090=extensions and require("stgTire090") or dofile("mod/lua/common/stgTire090.lua")
-- Barstow running gear. A kit supplies one matched axle pair, but every
-- side is installed, secured, worn, bled and serviced independently.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local friction=extensions and require("stgFriction090") or dofile("mod/lua/common/stgFriction090.lua")
local spare090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
-- Standalone Lua fixtures run outside the BeamNG module search path.
local profile=extensions and require("shadetreeBarstow240") or dofile("mod/lua/common/shadetreeBarstow240.lua")
local hang192=extensions and require("stgHang192") or dofile("mod/lua/common/stgHang192.lua")
local native500=extensions and require("shadetreeRunning500") or dofile("mod/lua/common/shadetreeRunning500.lua")
local track186=extensions and require("stgTrack186") or dofile("mod/lua/common/stgTrack186.lua")
local condition513=extensions and require("stgServiceWear513") or dofile("mod/lua/common/stgServiceWear513.lua")
native500.register(shadetree_bounds1000)
local bench080=extensions and require("stgCorner080") or dofile("mod/lua/common/stgCorner080.lua")
M.bench080=bench080
bench080.register(shadetree_bounds1000)
local corners=profile.corners
local groups,defs,parts,bySlot,catalog,tuning={},{},{},{},{},{}
local function kit(k,name,area,cost,variants,requires,bolts,wear)
 local g={k=k,name=name,area=area,variants=variants,requires=requires or {},bolts=bolts,wear=wear}
 groups[#groups+1]=g;defs[k]=g
 for n,title in ipairs(variants) do
  catalog[#catalog+1]={sku=k..n,k=k,id=n,name=title.." "..name,price=cost[n],
   tip=area==0 and "One assembly. Work on the lift or on four stands." or "Left and right supplied together. Remove the wheel and fit each side separately."}
 end
end
local stock={"OE"}
local heavy={"OE","HD"}
local tune={"OE","HD","Race","Rally"}
local pad={"OE","Sport","Semi-race","Race"}
kit("lower","lower arms",1,{140},stock,nil,2,true)
kit("upper","upper arms",1,{122},stock,nil,2,true)
kit("knuckle","spindles",1,{155},stock,{"lower","upper"},2)
kit("spring","front springs",1,{110,169,319,310},tune,{"lower"},nil,true)
kit("shock","front dampers",1,{89,140,355,348},tune,{"spring"},2,true)
kit("box","steering box",0,{113,230,390},{"OE","Quick","Drift"},nil,3)
kit("tie","tie rods",1,{78},stock,{"knuckle","box"},2,true)
kit("sway","front sway bar",0,{87,141,258},{"OE","HD","Race"},{"lower1","lower2"},4)
kit("leaf","leaf springs",2,{148,218},heavy,nil,2,true)
kit("axle","rear axle housing",0,{239},stock,{"leaf3","leaf4"},4)
kit("rearShock","rear dampers",2,{90,138},heavy,{"axle"},2,true)
kit("hub","front hubs",1,{99},stock,{"knuckle"},1,true)
kit("rearHub","axle shafts",2,{147},stock,{"axle"},4,true)
-- Rotors and drums wear with braking work and heat, like the friction material.
kit("disc","rotors",1,{106,310},{"Solid","Drilled race"},{"hub"},nil,true)
kit("caliper","front calipers",1,{124,285},{"Single pot","Four pot"},{"disc"},2,true)
kit("pad","front pads",1,{45,82,119,167},pad,{"caliper"},nil,true)
-- The backing plate and its brakes hang on the housing. A shaft slides out
-- past them once the drum is off its flange.
kit("cylinder","wheel cylinders",2,{52},stock,{"axle"},2,true)
kit("shoe","rear shoes",2,{51,87,117,167},pad,{"cylinder"},nil,true)
kit("drum","rear drums",2,{105,240,289},{"OE","Race","Drag"},{"shoe","rearHub"},nil,true)
kit("master","master cylinder",0,{86},stock,nil,2)
kit("hose","front flex lines",1,{36},stock,{"master","caliper"},nil,true)
kit("rearHose","rear brake lines",2,{39},stock,{"master","cylinder"},nil,true)
-- Append conversion options without moving the existing shop rows.
local function conversion(k,name,price)
 local g=defs[k]
 local n=#g.variants+1
 g.variants[n]=name
 catalog[#catalog+1]={sku=k..n,k=k,id=n,name=name,price=price,
  tip="Remove the shaft, carrier, gears and axle housing to change rear layout. Four-link arms replace leaves and require matching coilovers."}
end
-- The stock front and rear lists share their two labels, not their upgrades.
defs.leaf.variants={"OE","HD"}
defs.rearShock.variants={"OE","HD"}
conversion("leaf","Four-link arms",669)
conversion("rearShock","Street coilovers",320)
conversion("rearShock","Race coilovers",529)
conversion("rearShock","Rally coilovers",580)
conversion("rearShock","Drag coilovers",438)
conversion("rearShock","Lake adjustable leaf dampers",369)
catalog[#catalog].tip="Fits a leaf rear. Pull the wheels and replace both dampers. Set rear compression and rebound in Pit setup."
conversion("rearShock","Lake ladder bars + dampers",739)
catalog[#catalog].tip="Linked damper and anti-wrap brace per side. Leaf rear only. Replaces the preload effect of traction bars. Tune rear compression and rebound in Pit setup."
for _,g in ipairs(groups) do
 local first=g.area==0 and 0 or g.area==1 and 1 or 3
 for i=first,first==0 and 0 or first+1 do
  local slot=g.k..(i==0 and "" or tostring(i))
  local p={slot=slot,g=g,i=i,needs={}}
  for _,key in ipairs(g.requires) do
   p.needs[#p.needs+1]=(defs[key] and defs[key].area~=0) and key..i or key
  end
  parts[#parts+1]=p;bySlot[slot]=p
 end
end
-- The four-link bar is optional. Older builds supplied one with the
-- coilovers. Keep that setup until the first independent bar change.
for _,t in ipairs({{"OE power steering box",246},{"Quick power steering box",368},{"Drift power steering box",530}}) do
 conversion("box",t[1],t[2])
 catalog[#catalog].tip="Steering box with power assist. Remove both tie rods to exchange the box."
end
kit("rearBar","rear sway bar",0,{135,268},{"Street","Adjustable race"},{"axle"},4)
local bar={slot="rearBar",g=defs.rearBar,i=0,needs={"axle"}}
bySlot.rearBar=bar
local allParts={bar}
for _,p in ipairs(parts) do allParts[#allParts+1]=p end
local function rearValue(r)
 if r.parts.rearBar~=nil then return r.parts.rearBar end
 if r.parts.leaf3~=3 or r.parts.axle==0 then return 0 end
 return r.parts.rearShock3==4 and 2 or 1
end
local function adoptBar(r)
 local n=rearValue(r)
 r.parts.rearBar=n
 if n>0 then r.owned["rearBar"..n]=true end
 r.selected.rearBar=r.selected.rearBar or (n>0 and n or 0)
end
local function installed(r,p)
 if p==bar then return rearValue(r) end
 return r.parts[p.slot]
end
local function workMesh(k,id,i)
 if k=="box" and id>3 then id=id-3 end
 if k=="rearBar" then return "r50_rearBar" end
 if k=="leaf" and id==3 and i==3 then return "r6leafLH" end
 return "r6"..k..id
end
M.parts=parts
M.catalog=catalog
local choices=profile.choices
local function axle(i) return i<=2 and "F" or "R" end
local wheel=profile.wheel
local rubberRows={}
local rimNames=profile.rimNames
for _,i in ipairs({1,3}) do
 for n=1,6 do
  for j,opt in ipairs(choices(i,n)) do
   if opt.id~=j then break end
   local k=axle(i)..n
   rubberRows[#rubberRows+1]={sku=k..j,k=k,id=j,n=n,name=axle(i).." / "..opt[3],price=({79,122,175,206,258,229})[opt[2]],spec=rimNames[n].." rims",
    tip="Comes mounted and balanced on "..rimNames[n].." wheels."}
  end
 end
end
M.tires=rubberRows
local adjust={
 {"camber","Camber link","$camber_FR",995,950,1050,1,.001,"ratio"},
 {"caster","Caster link","$caster_FR",1000,975,1025,1,.001,"ratio"},
 {"toe","Toe link","$toe_FR",10001,9800,10200,2,.0001,"ratio"},
 {"offsetF","Front spacers","$trackoffset_F",0,-20,50,1,.001,"mm"},
 {"offsetR","Rear spacers","$trackoffset_R",0,-20,50,1,.001,"mm"},
 {"height","Front ride height","$springheight_F",0,-40,40,5,.001,"mm","spring"},
 {"rate","Spring rate","$spring_F",151,50,200,5,1000,"kN/m","spring"},
 {"bump","Compression","$damp_bump_F",120,5,200,5,100,"x100 Ns/m","shock"},
 {"rebound","Rebound","$damp_rebound_F",360,5,400,5,100,"x100 Ns/m","shock"},
 {"bar","Anti-roll rate","$arb_spring_F",50,5,100,5,1000,"kN/m","sway"},
 {"bias","Front brake bias","$brakebias",76,50,90,1,.01,"%","disc"},
 {"riseL","Rear left height","$springheight_RL",0,-60,40,5,.001,"mm","rearShock"},
 {"riseR","Rear right height","$springheight_RR",0,-60,40,5,.001,"mm","rearShock"},
 {"rearRate","Rear spring rate","$spring_R",40,25,125,5,1000,"kN/m","rearShock"},
 {"rearBump","Rear compression","$damp_bump_R",30,5,75,5,100,"x100 Ns/m","rearShock"},
 {"rearReturn","Rear rebound","$damp_rebound_R",70,5,150,5,100,"x100 Ns/m","rearShock"}
}
for _,a in ipairs(adjust) do tuning[a[1]]=a end
local function enabled(r,a)
 local g=a[10]
 if not g then return true end
 if g=="rearShock" then
  local n=r.parts.rearShock3
  return n==r.parts.rearShock4 and (n==4 or n>=7 and (a[1]=="rearBump" or a[1]=="rearReturn"))
 end
 if g=="sway" then return r.parts.sway==3 end
 local n=r.parts[g.."1"]
 return n==r.parts[g.."2"] and (g=="disc" and n==2 or n>=3)
end
local function value(r,a)
 local x=r.align[a[1]]
 return a[9]=="ratio" and string.format("%.4f",x*a[8]) or x.." "..a[9]
end
-- Track pit laptop. The bolt-ons come in a box and are fitted and set by hand
-- (common/stgTrack186.lua). Every other setting drives a native jbeam variable,
-- the tire air or a live stgChassis controller (line lock, two-step, rear
-- valve, traction bar preload). r.track is nil until the first pit change.
local trackKit={
 {k="lineLock",name="Line lock solenoid",price=189,tip="Burnouts. Holds the front brakes while the rears spin. Installation opens both front lines. Remove both front wheels and bleed each caliper."},
 {k="twoStep",name="Two-step launch controller",price=249,tip="Launch RPM limiter. Select Launch in the car. Hold the clutch on a manual or the brake on an automatic. No brake work required."},
 {k="traction",name="Traction bars",price=279,tip="Leaf spring rear only. Preload plants the rears at launch and binds the axle in corners."},
 {k="valve",name="Adjustable proportioning valve",price=72,tip="Trims rear line pressure in 2% clicks on any brake package."}}
local trackSlot={}
for i,x in ipairs(trackKit) do trackSlot[x.k]=i end
local trackDefault={shift=0,lock=false,barOff=false,launch=4500,preload=0,valve=0,rearBar=5}
-- Stored in hundredths so repeated laptop clicks never drift.
local six={266,178,130,100,74,55}
for i,n in ipairs(six) do trackDefault["gear"..i]=n end
local function tv(r,k)
 local t=r.track
 if t and t[k]~=nil then return t[k] end
 return trackDefault[k]
end
local function owns(r,k) return r.track~=nil and r.track.own[k]==true and track186.fitted(r,k) end
local function trackState(r)
 if not r.track then
  r.track={own={}}
  for k,x in pairs(trackDefault) do r.track[k]=x end
 end
 return r.track
end
local function leafRear(r) return r.parts.leaf3>0 and r.parts.leaf3<3 end
local function ladder(r) return r.parts.rearShock3==8 or r.parts.rearShock4==8 end
local function kitFault(r,k)
 if k=="traction" and ladder(r) then return "Ladder bars already fitted" end
 if k=="lineLock" and (r.parts.master==0 or r.loose.master) then return "Fit the master cylinder" end
 if k=="traction" and not leafRear(r) then return "Leaf spring rear only" end
end
local function lockIssue(r)
 if not owns(r,"lineLock") then return "Order the line lock" end
 if r.parts.master==0 or r.loose.master then return "Fit the master cylinder" end
 if not r.fluid then return "Fill the master cylinder" end
 if r.air[1] or r.air[2] then
  return "Bleed "..(r.air[1] and r.air[2] and "both front brakes" or r.air[1] and "front left" or "front right")
 end
end
-- {key,name,low,high,step,unit,gate(r,c),get(r,c),put(r,c,x)}
local function alignRow(k,name)
 local a=tuning[k]
 return {k,name or a[2],a[5],a[6],a[7],a[9],
  function(r) if not enabled(r,a) then return "Fit matching adjustable parts" end end,
  function(r) return r.align[k] end,
  function(r,c,x) r.align[k]=x end}
end
local function airRow(i,name)
 return {"psi"..i,name,12,45,1,"psi",
  function(r,c) if not c or c.wheels[i]==0 or c.wheels[i+1]==0 then return "Mount both wheels" end end,
  function(r,c) return c.psi[i] end,
  function(r,c,x)
   local U=shadetree_undercar
   for j=i,i+1 do c.psi[j]=U and U.leaking180 and U.leaking180(c,j) and 12 or x end
  end}
end
local function trackRow(k,name,lo,hi,step,unit,gate)
 return {k,name,lo,hi,step,unit,gate,function(r) return tv(r,k) end,function(r,c,x) trackState(r)[k]=x end}
end
local function need(k,why) return function(r) if not owns(r,k) then return why end end end
local pit={
 airRow(1,"Front tire pressure"),
 airRow(3,"Rear tire pressure"),
 {"barOff","Front sway bar",0,1,1,"",function(r) if r.parts.sway==0 then return "Fit a front sway bar" end end,
  function(r) return tv(r,"barOff") and 0 or 1 end,function(r,c,x) trackState(r).barOff=x==0 end},
 alignRow("bar","Front bar rate"),
 trackRow("rearBar","Rear bar rate",1,20,1,"kN/m",function(r) if rearValue(r)~=2 then return "Fit a race rear bar on four-link" end end),
 alignRow("bump"),alignRow("rebound"),alignRow("rearBump"),alignRow("rearReturn"),
 alignRow("bias"),
 trackRow("valve","Rear brake valve",-10,10,1,"%",need("valve","Order the proportioning valve")),
 trackRow("preload","Traction bar preload",0,6,1,"clicks",function(r)
  if ladder(r) then return "Ladder bars fitted" end
  if not owns(r,"traction") then return "Order traction bars" end
  if not leafRear(r) then return "Leaf spring rear only" end
 end),
 {"lock","Line lock",0,1,1,"",lockIssue,
  function(r) return tv(r,"lock") and 1 or 0 end,function(r,c,x) trackState(r).lock=x==1 end},
 trackRow("launch","Two-step limit",2500,6500,250,"rpm",need("twoStep","Order the two-step")),
}
for i=1,#six do
 pit[#pit+1]=trackRow("gear"..i,"Race 6-speed   /   Gear "..i,50,400,1,":1",function(r,c)
  if not c or c.gearbox~=3 then return "Fit the race 6-speed" end
 end)
end
-- Zero follows the fitted engine. Leave old row indices intact.
pit[#pit+1]=trackRow("shift","Full-throttle upshift",0,3300,100,"rpm",function(r,c)
 if not c or (c.gearbox~=5 and c.gearbox~=6) then return "Fit the drag automatic or shift kit" end
end)
-- Append controls so saved rows and the legacy global upshift stay put.
for i=1,3 do
 local key="up"..i
 trackDefault[key]=0
 pit[#pit+1]=trackRow(key,string.format("Shift %d → %d",i,i+1),0,3300,100,"rpm",function(r,c)
  if not c or c.gearbox~=5 and c.gearbox~=6 then return "Fit a drag automatic or shift kit" end
  if key=="up3" and c.gearbox==6 then return "No fourth gear on this transmission" end
 end)
end
local function dial(d)
 return shadetree_turbo130 and shadetree_turbo130.has(d,"turboDial130") and shadetree_turbo130.target(d)>0
end
for i=1,4 do
 local key="cap"..i
 trackDefault[key]=0
 -- Stored as offsets. 0 inherits, 1..11 represent 4..14 psi.
 pit[#pit+1]=trackRow(key,"Boost limit · gear "..i..(i==4 and "+" or ""),0,11,1,"psi",function(r,c,d)
  if not dial(d) then return "Fit the turbo and its boost controller" end
 end)
end
local function progressive(d)
 local n=d.performance and d.performance.n120
 return n and n.prog and n
end
for _,x in ipairs({{"n2prog","Nitrous · initial hit"},{"n2ramp","Nitrous · time to full shot"}}) do
 pit[#pit+1]={x[1],x[2],0,0,1,"",function(r,c,d)
  if not progressive(d) then return "Fit the progressive controller at the dash" end
  if d.performance.armed then return "Disarm nitrous before adjusting" end
 end}
end
local function raceDiff(r,c) if not c or c.diff~=5 then return "Fit a race limited slip" end end
for _,s in ipairs({{"lsdPre","LSD preload",0,500,10,"Nm",100},{"lsdPower","LSD power lock",0,50,1,"%",20},{"lsdCoast","LSD coast lock",0,50,1,"%",10}}) do
 trackDefault[s[1]]=s[7]
 pit[#pit+1]=trackRow(s[1],s[2],s[3],s[4],s[5],s[6],raceDiff)
end
M.pit=pit
local function pitValue(r,c,s,d)
 if s[1]:match("^n2") then
  local n=progressive(d)
  if not n then return "Unavailable" end
  return s[1]=="n2prog" and (n.start*10).."%" or string.format("%.1f s",n.ramp/10)
 end
 local x=s[8](r,c)
 if s[1]:match("^up") then return x==0 and "Follow main shift" or (3500+x).." rpm" end
 if s[1]:match("^cap") then
  local limit=shadetree_turbo130.target(d)
  return x==0 and "Follow gate · "..limit.." psi" or (3+x).." psi"..(3+x>limit and " · capped at "..limit or "")
 end
 if s[1]:match("^gear") then return string.format("%.2f : 1",x/100) end
 if s[1]=="shift" then return x==0 and "Auto" or (3500+x).." rpm" end
 if s[1]=="rearBar" then x=math.min(20,x) end
 if s[1]=="barOff" then return x==1 and "Connected" or "Disconnected" end
 if s[6]=="Nm" then return string.format("%.0f lb-ft",x/1.35581795) end
 if s[1]=="lock" then return x==1 and "Armed" or "Off" end
 if s[1]=="valve" then return string.format("%+d %%",x) end
 if s[1]=="bias" then return x.." % front" end
 return x.." "..s[6]
end
local function new(bare)
 local r={parts={},loose={},owned={},selected={},wear={},fresh={},pressed={},air={},fluid=not bare,
  fit={},stock={},rubber={},align={},revision=0}
 for _,g in ipairs(groups) do if g~=bar.g then r.owned[g.k..1]=true;r.selected[g.k]=1 end end
 for _,p in ipairs(parts) do
  r.parts[p.slot]=bare and 0 or 1
  if p.g.wear then r.wear[p.slot..":1"]=bare and 19 or 0 end
 end
 for i=1,4 do r.air[i]=bare==true;r.pressed[i]=not bare end
 for _,a in ipairs(adjust) do r.align[a[1]]=a[4] end
 return r
end
M.new=new
local function state(d)
 local v=d.vehicle600
 return v and v.running or new(v and v.bare==true)
end
function M.ensure(d)
 native500.register(shadetree_bounds1000)
 d.vehicle600=d.vehicle600 or {}
 local v=d.vehicle600
 if not v.running then v.running=new(v.bare==true) end
 return v.running
end
local function number(n,h) return type(n)=="number" and n>=0 and n<=h end
local function integer(n,h) return number(n,h) and n%1==0 end
local function validKey(k)
 if type(k)~="string" then return end
 local side,n,id=k:match("^([FR])([1-6])(%d+)$")
 if not side then side,n,id=k:match("^([FR])(%d+)_(%d+)$") end
 if not side then return end
 local i=side=="F" and 1 or 3
 n,id=tonumber(n),tonumber(id)
 local a=profile.rim500(i,n)
 return a and a.byId[id] and k==profile.rubber500(i,n)..id
end
-- A caliper on the service hook clears the disc without disturbing
-- the flex hose. Accept an interrupted rotor job only with both guide
-- pins entirely clear and the pad pair out of the way.
local function clearsDisc1500(r,i)
 local k="caliper"..i
 return r.parts["pad"..i]==0 and r.loose[k] and
  (not r.fast160 or type(r.fast160)=="table" and not r.fast160[k]) and
  (not r.turn068 or type(r.turn068)=="table" and not r.turn068[k.."_1"] and not r.turn068[k.."_2"])
end
local function tidy(r)
 for _,k in ipairs({"fast160","damper130","turn068"}) do if r[k]~=nil and type(r[k])~="table" then return false end end
 return true
end
function M.valid(d)
 native500.register(shadetree_bounds1000)
 bench080.register(shadetree_bounds1000)
 if not bench080.valid(d) then return false end
 if not d.vehicle600 then return true end
 if type(d.vehicle600)~="table" then return false end
 local r=d.vehicle600.running
 if r==nil then return true end
 if type(r)~="table" or type(r.fluid)~="boolean" or not integer(r.revision,1e9) then return false end
 if r.setting~=nil and (not integer(r.setting,#adjust) or r.setting==0) then return false end
 for _,k in ipairs({"parts","loose","owned","selected","wear","fresh","pressed","air","fit","stock","rubber","align"}) do if type(r[k])~="table" then return false end end
 if not friction.validProject(r) then return false end
 if r.issued090~=nil and type(r.issued090)~="table" or r.mounted090~=nil and type(r.mounted090)~="table" then return false end
 for key,v in pairs(r.issued090 or {}) do
  if type(key)~="string" or v~=true then return false end
  local slot,n=key:match("^([%w]+):([1-8])$")
  if not bySlot[slot] or not bySlot[slot].g.variants[tonumber(n)] then return false end
 end
 local seen={}
 for slot,p in pairs(r.mounted090 or {}) do
  if not bySlot[slot] or not r.parts[slot] or r.parts[slot]==0 or not spare090.validPart({part090=p,run500=slot},seen)
   or p.owner or p.refund or p.kind~=bySlot[slot].g.k or p.corner~=bySlot[slot].i then return false end
 end
 for _,t in ipairs({r.air,r.pressed}) do
  for i=1,4 do if type(t[i])~="boolean" then return false end end
  for i in pairs(t) do if not integer(i,4) or i==0 then return false end end
 end
 for _,a in ipairs(adjust) do
  local v=r.align[a[1]]
  if type(v)~="number" or v%1~=0 or not (v>=a[5] and v<=a[6]) then return false end
 end
 for k in pairs(r.align) do if not tuning[k] then return false end end
 for k in pairs(r.parts) do if not bySlot[k] then return false end end
 for k in pairs(r.selected) do if not defs[k] then return false end end
 for k,b in pairs(r.owned) do
  if type(k)~="string" then return false end
  local g,n=k:match("^(%a+)([1-8])$")
  if not defs[g] or not defs[g].variants[tonumber(n)] or b~=true then return false end
 end
 for _,g in ipairs(groups) do
  local n=r.selected[g.k]
  if g~=bar.g or n~=nil and n~=0 then
   if not integer(n,#g.variants) or not r.owned[g.k..n] then return false end
  end
 end
 for _,p in ipairs(parts) do
  local n=r.parts[p.slot]
  if not integer(n,#p.g.variants) or n~=0 and not r.owned[p.g.k..n] then return false end
  if n>0 then
   for _,required in ipairs(p.needs) do
    if r.parts[required]==0 and not (p.g.k=="caliper" and clearsDisc1500(r,p.i)) and not (p.slot=="axle" and tidy(r) and M.springFree186(r,tonumber(required:sub(-1)))==nil) then return false end
   end
  end
 end
 if r.parts.rearBar~=nil then
  local n=r.parts.rearBar
  if not integer(n,2) or n>0 and (not r.owned["rearBar"..n] or r.parts.leaf3~=3 or r.parts.axle==0) then return false end
 end
 for k,v in pairs(r.loose) do if not bySlot[k] or not r.parts[k] or r.parts[k]==0 or not bySlot[k].g.bolts or v~=true then return false end end
 if r.fast160~=nil then
  if type(r.fast160)~="table" then return false end
  for k,m in pairs(r.fast160) do
   local p=bySlot[k]
   if not p or not p.g.bolts or p.g.k=="rearShock" or not r.loose[k] or not integer(m,2^p.g.bolts-2) or m<1 then return false end
  end
 end
 if r.turn068~=nil then
  if type(r.turn068)~="table" then return false end
  for key,n in pairs(r.turn068) do
   local slot,j=tostring(key):match("^(%a+%d?)_([1-4])$")
   local p=bySlot[slot]
   if not p or not r.loose[slot] or not p.g.bolts or tonumber(j)>p.g.bolts or (n~=1 and n~=2) then return false end
   local mask=p.g.k=="rearShock" and r.damper130 or r.fast160
   if mask and type(mask)~="table" then return false end
   if mask and mask[slot] and (type(mask[slot])~="number" or math.floor(mask[slot]/2^(j-1))%2~=0) then return false end
  end
 end
 if r.crossToe080~=nil and (type(r.crossToe080)~="number" or math.abs(r.crossToe080)>200 or r.crossToe080%1~=0) then return false end
 if r.bubbles080 then
  if type(r.bubbles080)~="table" then return false end
  for k,n in pairs(r.bubbles080) do
   if type(r.bleed068)~="table" or r.bleed068[k]~=1 or n~=1 and n~=2 then return false end
  end
 end
 if r.bleed068 then
  if type(r.bleed068)~="table" then return false end
  for k,n in pairs(r.bleed068) do
   local i=tonumber(tostring(k):match("^bleed([1-4])$"))
   if not i or not r.air[i] or (n~=1 and n~=2) then return false end
  end
 end
 if r.edge068 then
  if type(r.edge068)~="table" then return false end
  for k,n in pairs(r.edge068) do
   if not tostring(k):match("^t[12]%d+$") or not number(math.abs(type(n)=="number" and n or 101),100) then return false end
  end
 end
 if r.damper130~=nil then
  if type(r.damper130)~="table" then return false end
  for k,v in pairs(r.damper130) do
   if (k~="rearShock3" and k~="rearShock4") or not r.loose[k] or (v~=1 and v~=2) then return false end
  end
 end
 for _,t in ipairs({r.wear,r.fresh}) do
  for k,v in pairs(t) do
   local slot,id=tostring(k):match("^(%w+):([1-8])$")
   local p=bySlot[slot]
   if not p or not p.g.wear or not r.owned[p.g.k..id] or t==r.wear and not number(v,100) or t==r.fresh and v~=true then return false end
  end
 end
 if r.rubber090~=nil then
  if type(r.rubber090)~="table" then return false end
  local seen={}
  for slot,v in pairs(r.rubber090) do
   local i,n=tostring(slot):match("^t([1-4])(%d+)$")
   if not i or not tires090.valid(v,seen) or v.key~=profile.rubber500(tonumber(i),tonumber(n)) then return false end
  end
 end
 for k,v in pairs(r.stock) do if not validKey(k) or not integer(v,100) then return false end end
 for k,v in pairs(r.rubber) do if type(k)~="string" or not integer(v,99999999) or not validKey(k..v) then return false end end
 for k,v in pairs(r.fit) do
  local i,n=tostring(k):match("^t([1-4])(%d+)$")
  local a=i and profile.rim500(tonumber(i),tonumber(n))
  if not a or k~="t"..i..a.id or not integer(v,99999999) or not a.byId[v] then return false end
 end
 local t=r.track
 if t~=nil then
  if type(t)~="table" or type(t.own)~="table" or type(t.lock)~="boolean" or type(t.barOff)~="boolean" then return false end
  for k,b in pairs(t.own) do if not trackSlot[k] or b~=true then return false end end
  for k in pairs(t) do if k~="own" and k~="fit186" and trackDefault[k]==nil then return false end end
  if not track186.valid(t) then return false end
  for i=1,5 do
   local a,b=tv(r,"gear"..i),tv(r,"gear"..(i+1))
   if type(a)~="number" or type(b)~="number" or a<=b then return false end
  end
  for _,s in ipairs(pit) do
   local x=t[s[1]]
   if (s[1]:match("^gear") or s[1]=="shift" or s[1]:match("^up") or s[1]:match("^cap") or s[1]:match("^lsd")) and x==nil then x=trackDefault[s[1]] end
   -- Legacy 25..60 kN/m settings were clamped to 20 by BeamNG.
   if s[1]=="rearBar" and integer(x,60) and x>20 and x%5==0 then x=20 end
   if type(trackDefault[s[1]])=="number" and (type(x)~="number" or x<s[3] or x>s[4] or (x-s[3])%s[5]~=0) then return false end
  end
 end
 return true
end
local function wear(r,s,n)
 return r.wear[s..":"..(n or r.parts[s])] or 0
end
-- Inner splined end of an axle shaft, measured from its flange.
local spline186=vec3(-.580,0,0)
function M.loose513(S,id,o,p,q,show)
 local r=S.data.vehicle600 and S.data.vehicle600.running
 local part=bySlot[o.run500]
 if not r or not part or not part.g.wear or not o.drive240 then return end
 local n=tonumber(o.drive240:match("^run_"..part.g.k.."([1-8])$"))
 -- While both a core and an exchange exist, wear still belongs to the
 -- fitted core. The fresh loose one must be clean before the exchange.
 if not n then return end
 local fresh=not o.part090 and r.fresh[part.slot..":"..n]
 local w=fresh and 0 or o.part090 and o.part090.wear or wear(r,part.slot,n)
 if part.g.k=="pad" or part.g.k=="shoe" then
  return friction.loose(part.g.k,id,p,q,show,w,n)
 end
 p,q=bench080.pose(S,id,o,p,q,show)
 if part.g.k=="rearHub" then show("spline186_"..id,"axleSpline186",p+q*spline186,q) end
 local mesh,detail=condition513.variant(o.model,w)
 -- A shaped mesh comes with its own bushings and dirt.
 local trim=bench080.detail(mesh,n)
 if trim then show("trim080_"..id.."_"..trim,trim,p,q) end
 if not detail and mesh==o.model and not o.press080 then return end
 show("part"..id.."_"..mesh,mesh,p,q)
 if detail then show("wear513_"..id.."_"..detail,detail,p,q) end
 return true
end
local function itemStatus(r,row)
 if not r.owned[row.sku] then return row.price,"Order" end
 for _,p in ipairs(parts) do
  if p.g.k==row.k and p.g.wear and wear(r,p.slot,row.id)>=1 and not r.fresh[p.slot..":"..row.id] then return row.price,"Replace" end
 end
 return 0,"Stage"
end
-- Loose running gear shares the yellow-rack delivery and carry controls.
-- The side belongs to the piece. The old selected-kit shortcut is only
-- available to inventory that has no physical copy or pending shipment.
local charge
local function freight(d)
 return d.bay1000 and shadetree_bay1000 and shadetree_bay1000.carry340 and shadetree_delivery170 and shadetree_delivery170.ship
end
local function loosePart(p,n)
 local key=p.g.k..n
 -- Keep the same serviced geometry on the ground and in hand. Native
 -- front arms/springs remain in use and receive joint hardware overlays.
 local native=({upper=true,lower=true,shock=true,spring=true,tie=true,sway=true,rearBar=true,leaf=true,axle=true,rearShock=true,knuckle=true})
 -- Aftermarket rear coilovers retain their springs and reservoirs when carried.
 local coilover=p.g.k=="rearShock" and n>=3
 local model=extensions and not coilover and native[p.g.k] and native500.key(p.g.k,n,p.i) or workMesh(p.g.k,n,p.i)
 local title
 for _,row in ipairs(catalog) do if row.sku==key then title=row.name;break end end
 local v=shadetree_bay1000.item120(model,(corners[p.i] and corners[p.i].." " or "")..title)
 v.drive240,v.run500="run_"..key,p.slot
 return v
end
function M.item090(k,i,n)
 local p=bySlot[k..i]
 if not p then return end
 for _,row in ipairs(catalog) do
  if row.k==k and row.id==n then return loosePart(p,n),row.price end
 end
end
local function inventory(d)
 local map={}
 local function record(v,id)
  if not (v and v.run500 and bySlot[v.run500] and type(v.drive240)=="string") then return end
  local k=v.drive240
  map[k]=map[k] or {}
  map[k][v.run500]=id or true
 end
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do record(v,id) end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  for _,p in ipairs(o.pieces) do record(p.item) end
 end
 return map
end
-- A project started as a bare chassis, or a pre-freight save, can
-- own a hub with no loose object yet. Materialise that exact hub on
-- demand, never a copy of one on the floor, truck or delivery pallet.
function bench080.unboxed(d,r)
 local map
 for i=1,4 do
  local k=i<=2 and "hub" or "rearHub"
  local slot=k..i
  if r.parts[slot]==0 and not r.pressed[i] and r.owned[k..1] then
   map=map or inventory(d)
   if not (map["run_"..k.."1"] or {})[slot] and not (r.issued090 and r.issued090[slot..":1"]) then return i,slot,corners[i] end
  end
 end
end
function bench080.stage(S,r)
 local i,key=bench080.unboxed(S.data,r)
 if not key then return end
 local v=loosePart(bySlot[key],1)
 if shadetree_bay1000.carry340(S,nil,v,i) then return v end
end
local function location(d,id)
 if id==true then return "In transit" end
 local v=d.bay1000.items[id]
 if v and shadetree_delivery170.inside(v.x,v.y) then return "On pallet" end
 return "In shop"
end
local function canRelease(d,ids)
 local s=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
 for _,id in pairs(ids or {}) do
  if id==true or d.bay1000.items[id].press080 or d.bay1000.items[id].service080 or d.bay1000.items[id].haul390 or s and s.data==d and s.grip10==id then return false end
 end
 return true
end
local function tradeIn(d,ids)
 for _,id in pairs(ids or {}) do d.bay1000.items[id]=nil end
end
local function order(d,r,item,used)
 if d.delivery170 and #d.delivery170.orders>=99 then return false,"Collect existing orders first" end
 local b=shadetree_business.ensure(d)
 local price=used and math.floor(item.price*.58) or item.price
 if b.economy and b.cash<price then return false,"Not enough cash" end
 local units,unallocated=0,price
 for _,p in ipairs(allParts) do if p.g.k==item.k then units=units+1 end end
 -- A loose piece without its own record would take over the new set's. Give it one.
 for _,v in pairs(d.bay1000.items) do
  if v.drive240=="run_"..item.sku and v.run500 and not v.part090 and bySlot[v.run500] then
   spare090.record(d,v,item.k,bySlot[v.run500].i,r.wear[v.run500..":"..item.id] or 0)
  end
 end
 local queue,serial=d.delivery170,d.bay1000.next
 local count,seq=queue and #queue.orders or 0,queue and queue.seq
 local ok=pcall(function()
  for _,p in ipairs(allParts) do
   if p.g.k==item.k then
    local v=spare090.record(d,loosePart(p,item.id),p.g.k,p.i,used and 35 or 0)
    if b.economy and not used then
     local paid=math.floor(unallocated/units)
     v.part090.refund=paid
     units,unallocated=units-1,unallocated-paid
    end
    assert(shadetree_delivery170.ship(d,v))
   end
  end
 end)
 if not ok then
  d.bay1000.next=serial
  d.delivery170=queue
  if queue then
   queue.seq=seq
   while #queue.orders>count do table.remove(queue.orders) end
  end
  return false,"Shipment unavailable   /   No charge"
 end
 charge(b,(used and "Used " or "")..item.name,price)
 if item.k=="rearBar" then adoptBar(r) end
 r.owned[item.sku],r.selected[item.k]=true,item.id
 for _,p in ipairs(allParts) do
  if p.g.k==item.k then
   local key=p.slot..":"..item.id
   if p.g.wear and installed(r,p)~=item.id then r.wear[key]=used and 35 or 0 end
   r.issued090=r.issued090 or {}
   r.issued090[key]=true
  end
 end
 return true,item.name.." ordered   /   Pallet between the garage doors"
end
local function wheelRows(d)
 local a={}
 for i,p in ipairs(shadetree_undercar.items) do if p.k=="front" or p.k=="rear" then a[#a+1]=i end end
 return a
end
function M.rows(d,app)
 local r=state(d)
 local rows={}
 if app==2 or app==3 then
  local mounted=app==2 and shadetree_undercar.rows(d) or {}
  for _,idx in ipairs(app==2 and wheelRows(d) or {}) do
   local item=shadetree_undercar.items[idx]
   local row=mounted[idx]
   row.mesh=choices(item.k=="front" and 1 or 3,item.id)[1].service
   rows[#rows+1]=row
  end
  local function addSetting(a)
   rows[#rows+1]={name=a[2],spec=value(r,a),tip="Set at the part on the car, wheel off.",price=0,action="Locked",mesh="r6align"}
  end
  for i=1,11 do addSetting(adjust[i]) end
  for _,p in ipairs(app==2 and rubberRows or {}) do
   local held=r.stock[p.sku] or 0
   rows[#rows+1]={name=p.name,spec=p.spec.."   /   "..held.." loose",price=held>0 and 0 or p.price,tip=p.tip,action=held>0 and "Stage" or "Order",mesh="r6tire"}
  end
  for i=12,#adjust do addSetting(adjust[i]) end
  return rows
 end
 local loose=inventory(d)
 for i,p in ipairs(catalog) do
  local price,action=itemStatus(r,p)
  local spec=r.selected[p.k]==p.id and "Staged" or price==0 and "On shelf" or "New"
  local g=defs[p.k]
  -- Parts are judged by looking at them, never from the laptop.
  if g.wear and r.owned[p.sku] then
   local first=g.area==1 and 1 or 3
   if r.parts[g.k..first]==p.id or r.parts[g.k..(first+1)]==p.id then spec="On the car"
   end
  end
  local tip=p.tip
  if p.k=="caliper" or p.k=="disc" then tip="Match solid rotors to single pot calipers, drilled to four pot. Fit both sides." end
  if p.k=="lower" or p.k=="upper" then tip="Both arms with new bushings and ball joints. Check top-to-bottom movement before removing the wheel." end
  if p.k=="tie" then tip="Both tie rods with new ends. Compare side play, then set toe at the sleeve." end
  if p.k=="hub" or p.k=="rearHub" then tip="Use the shop press by the wall, past the parts desk." end
  if p.k=="hose" or p.k=="rearHose" or p.k=="master" then tip="Opening a circuit lets air in. Fill the master and bleed affected corners before fitting wheels." end
  local row={slot501=p.k,name=p.name,spec=spec,tip=tip,action=action,price=price,mesh=workMesh(p.k,p.id),preview440=native500.key(p.k,p.id)}
  rows[i]=row
  if freight(d) then
   local ids=loose["run_"..p.sku]
   local fitted,total,worst,missing,pending=0,0,0,false,false
   for _,x in ipairs(allParts) do
    if x.g==g then
     if installed(r,x)==p.id then fitted=fitted+1
     elseif r.issued090 and r.issued090[x.slot..":"..p.id] and not (ids and ids[x.slot]) then missing=true end
     if ids and ids[x.slot]==true then pending=true end
     total=total+1
     worst=math.max(worst,wear(r,x.slot,p.id))
    end
   end
   if g==bar.g then row.tip="Four-link only. Unbolt both links and clamps. Race rate adjusts in Pit setup." end
   row.running500,row.offer500=true,i
   if pending then row.price,row.action,row.spec,row.tip=0,"Locate","In transit","It's on the way."
   elseif missing and r.owned[p.sku] then row.price,row.action,row.spec=p.price,"Order","Incomplete   /   Order full set"
   elseif fitted>0 and action=="Order" then row.price,row.action,row.spec=0,"Locate","Installed"
   elseif action=="Order" then
    row.tip=row.tip.." Collect outside between the garage doors."
    if g.wear then row.used500=math.floor(p.price*.58);row.tip=row.tip.." Used parts have 35% wear." end
   else
    if action=="Replace" then
     row.tip="Order a fresh set. Keep your old parts until you choose to sell them."
    elseif fitted==total and not ids then row.spec,row.action="Installed","Locate" end
    if ids then
     local lines={}
     for slot,id in pairs(ids) do
      local i=bySlot[slot].i
      lines[#lines+1]=(corners[i] and corners[i].." " or "")..location(d,id)
     end
     table.sort(lines)
     row.spec=table.concat(lines," / ")
     if action~="Replace" then row.tip,row.action="Pick up each piece and fit it at the matching mount.","Locate" end
    end
    if fitted==0 and ids and canRelease(d,ids) and spare090.completeSet(d,p.sku,total) then
     for n=1,#g.variants do
      if n~=p.id and r.owned[g.k..n] or g==bar.g then
       row.sell500=math.max(1,math.floor(p.price*.37*(1-worst/100)))
       break
      end
     end
    end
   end
   -- Having a set is no reason not to sell another.
   if row.action=="Locate" and p.price>0 then row.price,row.action=p.price,"Order" end
  end
 end
 if freight(d) then
  for _,kit in ipairs(bench080.kits) do
   rows[#rows+1]={name=kit.name,slot501=kit.slot501,spec=kit.spec,tip=kit.tip,mesh=kit.mesh,action="Order",price=kit.price}
  end
 end
 return rows
end
charge=function(b,name,price)
 if price<=0 then return end
 if b.economy then b.cash=b.cash-price end
 table.insert(b.journal,1,{name=name,spec=os.date("%b %d   %H:%M").."   /   "..(b.economy and "-"..price.." USD" or "Sandbox"),tip="Running gear   /   $"..b.cash.." remaining"})
 if #b.journal>40 then table.remove(b.journal) end
end
function M.buy(d,i,app)
 if type(i)~="number" or i%1~=0 or i<1 then return false,"Choose an item" end
 local r=state(d)
 local item,price,action
 if app==3 then
  local a=adjust[i]
  if not a or not enabled(r,a) then return false,"Fit matching adjustable parts first" end
  return false,"Set at the part on the car, wheel off"
 end
 if app==2 then
  local wheels=wheelRows(d)
  if wheels[i] then return shadetree_undercar.buy(d,wheels[i]) end
  i=i-#wheels
  local j=i<=11 and i or i>11+#rubberRows and i-#rubberRows or 0
  local a=adjust[j]
  if a then
   if not enabled(r,a) then return false,"Fit matching adjustable parts first" end
   return false,"Set at the part on the car, wheel off"
  end
  return false,"Wheels come mounted and balanced as a set"
 else
  item=catalog[i]
  if not item and freight(d) and bench080.kits[i-#catalog] then
   return bench080.order(d,i-#catalog,charge)
  end
  if not item then return false,"Select parts" end
  price,action=itemStatus(r,item)
  if freight(d) then
   local row=M.rows(d,1)[i]
   if row.action=="Locate" then return true,item.name.."   /   "..row.spec end
   if row.price>0 then return order(d,M.ensure(d),item,false) end
  end
 end
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<price then return false,"Not enough cash" end
 r=M.ensure(d)
 if app==2 and freight(d) and price>0 then
  return false,"Wheels come mounted and balanced as a set"
 end
 charge(b,item.name,price)
 if action=="Replace" then
  for _,p in ipairs(parts) do
   if p.g.k==item.k then
    local id=p.slot..":"..item.id
    if r.parts[p.slot]==item.id then r.fresh[id]=true else r.wear[id]=0 end
   end
  end
 end
 r.owned[item.sku]=true;r.selected[item.k]=item.id
 return true,item.name.." staged for both sides"
end
-- The books for a set of running gear that leaves for good.
local function release(d,r,item)
 tradeIn(d,inventory(d)["run_"..item.sku])
 r.owned[item.sku]=nil
 for _,p in ipairs(allParts) do
  if p.g.k==item.k then
   local key=p.slot..":"..item.id
   r.wear[key],r.fresh[key]=nil,nil
  end
 end
 if r.selected[item.k]==item.id then
  r.selected[item.k]=0
  for n=1,#defs[item.k].variants do if r.owned[item.k..n] then r.selected[item.k]=n;break end end
 end
end
local metal184={hub=6,rearHub=6,upper=3,lower=5,spring=4,shock=3,knuckle=5,tie=2,sway=5,rearBar=5,leaf=9,axle=8,rearShock=3,disc=4,drum=5}
-- Old running gear as scrap. A set only goes when all of it is loose and
-- another set is there to take its place. on(id) says what is on the pile.
function M.scrap184(d,o,take,on)
 local sku=type(o.drive240)=="string" and o.drive240:match("^run_(.+)$")
 local item
 for _,x in ipairs(catalog) do if x.sku==sku then item=x end end
 if not item or not freight(d) then return nil,"The car needs this one back" end
 if o.joints080 then return nil,"Finish with this part first" end
 local r=state(d)
 local total=0
 for _,p in ipairs(allParts) do
  if p.g.k==item.k then
   total=total+1
   if r.parts[p.slot]==item.id then return nil,"The rest of this set is still on the car" end
  end
 end
 local other=item.k==bar.g.k
 for n=1,#defs[item.k].variants do if n~=item.id and r.owned[item.k..n] then other=true end end
 if not other then return nil,"Get its replacement first" end
 local ids=inventory(d)["run_"..sku]
 if not canRelease(d,take and ids or {}) or not spare090.completeSet(d,sku,total) then return nil,"Part of this set is missing" end
 if on then for _,id in pairs(ids) do if not on(id) then return nil,"Bring the rest of the set" end end end
 if take then release(d,M.ensure(d),item) end
 return metal184[item.k] or 3
end
function M.trade500(d,i,used)
 if type(i)~="number" or i%1~=0 or type(used)~="boolean" then return false,"Choose a part" end
 if i<0 then return shadetree_undercar.tradeDrive500(d,-i,used) end
 local item=catalog[i]
 if not item or not freight(d) then return false,"Select running gear" end
 local row=M.rows(d,1)[i]
 if used and not row.used500 or not used and not row.sell500 then return false,"Offer unavailable" end
 local r=M.ensure(d)
 if used then return order(d,r,item,true) end
 release(d,r,item)
 local b=d.business
 if b.economy then b.cash=b.cash+row.sell500 end
 table.insert(b.journal,1,{name="Sold "..item.name,spec=b.economy and "+"..row.sell500.." USD" or "Sandbox",tip="Running gear   /   $"..b.cash.." remaining"})
 if #b.journal>40 then table.remove(b.journal) end
 return true,item.name.." sold"
end
-- Pit laptop rows: #trackKit bolt-ons, then one row per entry in M.pit.
local function boxed() return shadetree_parts120~=nil and shadetree_bay1000~=nil and shadetree_delivery170~=nil end
function M.trackRows(d)
 local r,c=state(d),d.business and d.business.car500
 local rows={}
 for _,x in ipairs(trackKit) do
  local have=owns(r,x.k)
  -- Paid for, and in a box, on the shelf or in a hand.
  local loose=not have and r.track and r.track.own[x.k] and track186.key(x.k)
  local why=not have and not loose and kitFault(r,x.k)
  local spec,tip=have and "Fitted" or why or "Pit install",x.tip
  if have and x.k=="lineLock" then
   local issue=lockIssue(r)
   spec=issue or "Ready for burnouts"
   tip=issue and (issue..". Use stands or the lift. Remove the wheel. Use a 3/8 wrench on the bleeder and pump until the hose clears.")
    or "Stop in first or Drive. Select Mode > Burnout. Hold front brakes, apply throttle and release to roll."
  end
  if not have and not why then
   if x.k=="lineLock" then spec="Burnouts / front brakes"
   elseif x.k=="twoStep" then spec="Launch RPM limiter" end
  end
  if loose then spec=shadetree_parts120 and shadetree_parts120.location(d,loose) or "In the shop" end
  rows[#rows+1]={name=x.name,spec=spec,price=(have or loose) and 0 or x.price,tip=tip,part186=track186.key(x.k),
   action=have and "Fitted" or loose and "Owned" or why and "Locked" or "Order",mesh=track186.mesh(x.k)}
 end
 for _,s in ipairs(pit) do
  local why=s[7](r,c,d)
  local tip="Adjust with − or +. Applied on the next chassis sync."
  local gear=tonumber(s[1]:match("^gear(%d)$"))
  if s[1]=="shift" then tip="Auto follows peak power. Set a tach target with + or −. Shifts start at least 200 rpm below the limiter."
  elseif s[1]:match("^up") then tip="Override the main upshift for this gear. Go below 3,600 rpm to follow the main setting."
  elseif s[1]:match("^cap") then tip="Start with less boost in low gears for grip. The gate remains the maximum. Below 4 psi returns to the gate setting."
  elseif s[1]:match("^n2") then tip="Use the same progressive settings as the dash. A smaller initial hit or longer ramp softens the launch."
  elseif gear then
   tip=gear==6 and "Top gear. A smaller number lowers highway rpm." or
    string.format("Shift at 6,000 rpm and the next gear lands near %.0f rpm. Assumes no clutch slip.",6000*tv(r,"gear"..(gear+1))/tv(r,s[1]))
  end
  rows[#rows+1]={name=s[2],spec=why or pitValue(r,c,s,d),price=0,
   tip=why or tip,action=why and "Locked" or "Adjust",mesh="r6align",
   -- These have a knob, a dial or a bolt on the car.
   hide180=boxed() and (s[1]=="valve" or s[1]=="preload" or s[1]=="launch" or s[1]=="lock") or nil}
 end
 return rows
end
-- delta -1 / 1 clamps one step, nil or 0 steps up and wraps to the minimum.
function M.trackBuy(d,i,delta)
 if type(i)~="number" or i%1~=0 or i<1 then return false,"Choose an item" end
 local r,c=state(d),d.business and d.business.car500
 local x=trackKit[i]
 if x then
  if owns(r,x.k) then return false,x.k=="lineLock" and M.trackRows(d)[i].tip or x.name.." already fitted" end
  if r.track and r.track.own[x.k] then return false,x.name.."   /   "..(shadetree_parts120 and shadetree_parts120.location(d,track186.key(x.k)) or "In the shop") end
  local why=not (boxed() and x.k=="lineLock") and kitFault(r,x.k)
  if why then return false,why end
  local b=shadetree_business.ensure(d)
  if b.economy and b.cash<x.price then return false,"Not enough cash" end
  r=M.ensure(d)
  if boxed() and d.bay1000 then
   local had=r.track
   trackState(r).own[x.k]=true
   track186.boxed(r,x.k)
   if not shadetree_parts120.reconcile(d) then
    r.track.own[x.k]=nil
    for _,v in ipairs(track186.keys(x.k)) do track186.forget(r,v) end
    if not had then r.track=nil end
    shadetree_parts120.reconcile(d)
    return false,"Clear space on the back shelves"
   end
   charge(b,x.name,x.price)
   return true,x.name.."   /   "..shadetree_parts120.location(d,track186.key(x.k))
  end
  charge(b,x.name,x.price)
  trackState(r).own[x.k]=true
  if x.k=="lineLock" then
   r.air[1],r.air[2]=true,true
   return true,"Line lock fitted. Remove front wheels and bleed both calipers before driving."
  end
  return true,x.name.." fitted"
 end
 local s=pit[i-#trackKit]
 if not s then return false,"Choose a setting" end
 local why=s[7](r,c,d)
 if why then return false,why end
 if s[1]:match("^n2") then
  local ok,note=shadetree_performance.use(d,s[1],delta and delta<0 and -1 or 1)
  return ok,note
 end
 r=M.ensure(d)
 local now,n=s[8](r,c)
 if s[1]=="rearBar" then now=math.min(20,now) end
 if type(delta)=="number" and delta~=0 then
  n=math.max(s[3],math.min(s[4],now+(delta>0 and s[5] or -s[5])))
 else
  n=now+s[5]
  if n>s[4] then n=s[3] end
 end
 if (s[1]=="shift" or s[1]:match("^up")) and now==0 and n>0 then
  local dyno=shadetree_dyno and shadetree_dyno.pull(d)
  local peak=dyno and dyno.sweep and dyno.sweep.hpRPM or 5000
  n=s[1]~="shift" and tv(r,"shift")>0 and tv(r,"shift") or math.max(100,math.min(3300,math.floor((peak+500)/100)*100-3500))
 end
 local gear=tonumber(s[1]:match("^gear(%d)$"))
 if gear and (gear>1 and n>=tv(r,"gear"..(gear-1)) or gear<6 and n<=tv(r,"gear"..(gear+1))) then
  return false,"Keep ratios decreasing from first through sixth"
 end
 s[9](r,c,n)
 return true,s[2].."   "..pitValue(r,c,s,d)
end
-- A bit per fastener. Only intermediate states add a field to an old
-- save. Read the earlier two-bolt rear shock representation in place.
local function full(p) return 2^p.g.bolts-1 end
local function storeKey(p) return p.g.k=="rearShock" and "damper130" or "fast160" end
local function maskOf(r,p)
 local t=r[storeKey(p)]
 return t and t[p.slot] or (r.loose[p.slot] and 0 or full(p))
end
local function secured(mask,j) return math.floor(mask/2^(j-1))%2==1 end
local function count(mask)
 local n=0
 while mask>0 do n=n+mask%2;mask=math.floor(mask/2) end
 return n
end
local function nameOf(p)
 return (p.i~=0 and corners[p.i].." " or "")..p.g.name
end
local function progress(r,p)
 return nameOf(p).."   /   "..count(maskOf(r,p)).." of "..p.g.bolts.." secured"
end
local function hardware(id)
 local slot,num=id:match("^(%a+%d?)_([1-4])$")
 local p=bySlot[slot]
 if p and p.g.bolts and tonumber(num)<=p.g.bolts then return p,tonumber(num) end
end
local function levelOf(r,p,j)
 return secured(maskOf(r,p),j) and 3 or r.turn068 and r.turn068[p.slot.."_"..j] or 0
end
local function partial(r,p)
 if not r.turn068 or not p.g.bolts then return false end
 for j=1,p.g.bolts do if r.turn068[p.slot.."_"..j] then return true end end
 return false
end
local function advice(S,p,j,on)
 local tools=shadetree_tools1000
 if not tools then return "empty","Tab   Choose a wrench" end
 local fit,hint=tools.feedback111(S,"under",p.slot,on and 3 or 2)
 if fit=="fit" and on and tools.current(S.data).tool=="torque" then return "tight","Tab   Choose wrench to loosen" end
 if fit=="fit" then return fit,on and "Scroll down to loosen" or "Scroll up to secure" end
 return fit,hint or "Check wrench size"
end
local function turn(S,r,p,j,delta)
 local slot=p.slot
 if delta==0 then return false,progress(r,p).."   /   Scroll on bolt "..j end
 local m=maskOf(r,p)
 local on=secured(m,j)
 local stroke
 if S.rear1000 or partial(r,p) then
  local tools=shadetree_tools1000
  if S.bare10 or not tools then return false,"Tab   Choose a wrench" end
  local level=levelOf(r,p,j)
  local key=slot.."_"..j
  local ok,msg,step=tools.check(S.data,"under",slot,delta,level,S.inspect105,key)
  if not ok or step==0 then return ok,msg end
  local nextLevel=level+step
  r.turn068=r.turn068 or {}
  r.turn068[key]=(nextLevel==1 or nextLevel==2) and nextLevel or nil
  if not next(r.turn068) then r.turn068=nil end
  if on~=(nextLevel==3) then m=m+(on and -1 or 1)*2^(j-1) end
  stroke=msg
 else
  if on==(delta>0) then return false,progress(r,p)..(on and "   /   Already tight" or "   /   Already loose") end
  local fit,why=advice(S,p,j,on)
  if fit~="fit" then return false,why end
  m=m+(on and -1 or 1)*2^(j-1)
 end
 r.loose[slot]=m~=full(p) or nil
 local key=storeKey(p)
 r[key]=r[key] or {}
 r[key][slot]=m>0 and m<full(p) and m or nil
 if not next(r[key]) then r[key]=nil end
 S.stroke106={age=0,delta=delta>0 and 1 or -1}
 local nextAction=""
 if m==0 and not partial(r,p) then
  nextAction=p.g.k=="caliper" and S.rear1000 and freight(S.data) and "   /   Caliper hung   /   Pads exposed" or "   /   E lift off"
 end
 return true,(stroke or progress(r,p))..nextAction
end
-- Metal-to-metal contact lets a wheel carry weight before final torque.
-- Never treat absent hardware or finger-tight threads as a seated joint.
function M.seated092(c,i)
 if not c.lug340 or c.lugs[i]<3 or c.lugs[i]>=5 then return false end
 local seated=0
 for j=1,5 do
  if c.lug340["lug"..i.."_"..j]==2 and not secured(c.mask[i],j) then seated=seated+1 end
 end
 return seated+c.lugs[i]==5
end
local function slack092(r,slot)
 return (slot=="hub1" or slot=="hub2") and r.loose[slot] and r.turn068 and r.turn068[slot.."_1"]==2
end
-- Endplay at the wheel face includes joint motion. With the wheel off
-- only the hub and spindle stack move against the indicator.
function M.raised092(S,i)
 return S.under and profile.clear440(S.data,S.under,i)
end
function M.play092(d,i)
 local r=state(d)
 local c=d.business.car500
 local key=(i<=2 and "hub" or "rearHub")..i
 if r.parts[key]==0 then return end
 local wheel=c.wheels[i]>0
 local slack=wheel and (5-c.lugs[i]) or 0
 local mm=(i<=2 and .05 or .09)+.65*math.max(0,(wear(r,key)-30)/70)^1.6
 -- An unseated nut cannot be driven. It still moves more than a
 -- nut that missed only its final torque stop. Rear flanges use four
 -- retaining bolts instead of an adjustable spindle nut.
 local endplay=0
 if r.loose[key] then
  if i<=2 then
   local n=levelOf(r,bySlot[key],1)
   endplay=(3-n)*.48
  else
   for j=1,4 do endplay=endplay+(3-levelOf(r,bySlot[key],j))*.09 end
  end
 end
 return mm+endplay+.24*slack
end
local function assemblyFault(r,p)
 local n=r.parts[p.slot]
 local name=(corners[p.i] or "").." "..p.g.name
 if n==0 then return name.." missing" end
 if r.friction090 and r.friction090[p.slot] then
  local why=friction.problem(r.friction090[p.slot],p.i>2)
  if why then return name.."   /   "..why end
 end
 if r.loose[p.slot] and not slack092(r,p.slot) then return progress(r,p).."   /   Scroll on the loose hardware" end
 if p.g.wear and wear(r,p.slot)>=100 then return "Look over the "..name.." first" end
 if p.g.k=="rearShock" and (n>=3 and n<=6)~=(r.parts["leaf"..p.i]==3) then return "Match rear dampers to rear layout" end
 if p.g.k=="caliper" and n~=r.parts["disc"..p.i] then return "Rotor and caliper incompatible" end
end
local function cornerFault(r,i,check)
 for _,p in ipairs(parts) do
  if p.i==i or p.i==0 and ((i<=2 and (p.slot=="sway" or p.slot=="box")) or (i>=3 and p.slot=="axle") or p.slot=="master") then
   local why=assemblyFault(r,p)
   if why then return why end
  end
 end
 if not r.fluid then return "Fill the master cylinder" end
 if r.air[i] and check~="ignition" then return "Bleed "..corners[i].." first" end
end
local give=shadetree_undercar and shadetree_undercar.give096 or {[0]=1,.65,.25,0}
function M.slack096(r,slot)
 local p=bySlot[slot]
 if not p or not r.loose[slot] or not p.g.bolts or (slot=="rearBar" and rearValue(r) or r.parts[slot])==0 then return 0,1 end
 local sum,on=0,0
 for j=1,p.g.bolts do
  local n=levelOf(r,p,j)
  sum=sum+give[n]
  if n>0 then on=on+1 end
 end
 return sum/p.g.bolts,on/p.g.bolts
end
local function assemblyOff(r,p)
 local n=r.parts[p.slot]
 local name=(corners[p.i] or "").." "..p.g.name
 if n==0 then return name.." missing" end
 if r.friction090 and r.friction090[p.slot] then
  local why=friction.problem(r.friction090[p.slot],p.i>2)
  if why then return name.."   /   "..why end
 end
 local _,on=M.slack096(r,p.slot)
 if on<.5 then return name.." isn't bolted up" end
 if p.g.k=="rearShock" and (n>=3 and n<=6)~=(r.parts["leaf"..p.i]==3) then return "Match rear dampers to rear layout" end
 if p.g.k=="caliper" and n~=r.parts["disc"..p.i] then return "Rotor and caliper incompatible" end
end
local function cornerOff(r,i)
 for _,p in ipairs(parts) do
  if p.i==i or p.i==0 and ((i<=2 and (p.slot=="sway" or p.slot=="box")) or (i>=3 and p.slot=="axle") or p.slot=="master") then
   local why=assemblyOff(r,p)
   if why then return why end
  end
 end
end
local function mismatch(d,r)
 for _,g in ipairs(groups) do
  if g.area~=0 and #g.variants>1 then
   local a=g.area==1 and 1 or 3
   if r.parts[g.k..a]~=r.parts[g.k..(a+1)] then return "Match both "..g.name end
  end
 end
 local c=d.business and d.business.car500
 if c then
  for i=1,3,2 do
   local n=c.wheels[i]
   if n>0 and n==c.wheels[i+1] and (r.fit[wheel(i,n)] or 1)~=(r.fit[wheel(i+1,n)] or 1) then return axle(i).." tires must match" end
  end
 end
end
-- Only absent or unattached parts keep the car in the bay.
function M.blocked(d)
 if not d.vehicle600 or not d.vehicle600.running and not d.vehicle600.bare then return end
 local r=state(d)
 local _,on=M.slack096(r,"rearBar")
 if on<.5 then return "Rear sway bar isn't bolted up" end
 for i=1,4 do
  local why=cornerOff(r,i)
  if why then return why end
 end
 return mismatch(d,r)
end
-- Whether a spring or its clamps could let the axle go.
function M.blocked186(r)
 for i=3,4 do
  local _,on=M.slack096(r,"leaf"..i)
  if r.parts["leaf"..i]==0 or on<.5 then return true end
  local first=i==3 and 1 or 3
  if levelOf(r,bySlot.axle,first)==0 and levelOf(r,bySlot.axle,first+1)==0 then return true end
 end
end
function M.fault(d,check)
 if not d.vehicle600 or not d.vehicle600.running and not d.vehicle600.bare then return end
 local r=state(d)
 if r.loose.rearBar then return progress(r,bar) end
 for i=1,4 do
  local why=cornerFault(r,i,check)
  if why then return why end
 end
 return mismatch(d,r)
end
function M.wheelModel(d,i,n,id)
 local _,t=profile.resolve(d,i,n,id)
 if t then return i%2==0 and t.rightService or t.service,t.halfWidth end
end
M.wheelLabel500=profile.label500
function M.tire(d,which,n)
 local _,t=profile.resolve(d,which=="F" and 1 or 3,n)
 return t and t[1]
end
-- Rolling diameter estimate in inches from mounted tire, not the rim label.
function M.diameter130(d,n)
 local _,mounted=profile.resolve(d,3,n)
 if mounted and mounted.id>3 then return mounted.radius/.0127 end
 local tire=M.tire(d,"R",n)
 if not tire then return end
 local a,b,c=tire:match("^(%d+)_(%d+)_(%d+)_")
 if not a then return end
 a,b,c=tonumber(a),tonumber(b),tonumber(c)
 if a<50 then return a end
 return c+2*a*b/2540
end
local function child(t,k)
 if not t then return end
 if t.id==k then return t end
 if t.children and t.children[k] then return t.children[k] end
 for _,v in pairs(t.children or {}) do local found=child(v,k);if found then return found end end
end
function M.configure(config,d)
 local r=d.vehicle600 and d.vehicle600.running
 if not r or M.blocked(d) then return false end
 -- A stripped engine-only project has no suspension to receive settings.
 if child(config.partsTree,"barstow_engine") and not child(config.partsTree,"barstow_suspension_F")
   and not child(config.partsTree,"barstow_suspension_R") then return false end
 local dirty=false
 local function choose(id,name,parent)
  local part=child(config.partsTree,id)
  if not part and parent then
   local p=child(config.partsTree,parent)
   if p then
    p.children=p.children or {}
    part={id=id,children={}};p.children[id]=part
   end
  end
  if part and part.chosenPartName~=name then
   part.chosenPartName=name;part.decisionMethod="user";dirty=true
  end
 end
 local function set(k,key,suffix,parent)
  local n=r.parts[k]
  if n>0 then choose(key,key..suffix[n],parent) end
 end
 local standard={"","_heavy","_race","_rally"}
 local pads={"","_sport","_semi_race","_race"}
 set("spring1","barstow_spring_F",standard,"barstow_suspension_F")
 set("shock1","barstow_shock_F",standard,"barstow_suspension_F")
 -- A disconnected front bar is an empty native slot: no roll stiffness at the launch.
 if tv(r,"barOff") and r.parts.sway>0 then choose("barstow_swaybar_F","","barstow_suspension_F")
 else set("sway","barstow_swaybar_F",standard,"barstow_suspension_F") end
 set("box","barstow_steeringbox",{"","_sport","_drift","","_sport","_drift"},"barstow_steering")
 choose("barstow_power_steering",r.parts.box>3 and "barstow_power_steering" or "","barstow_steeringbox")
 local linked=r.parts.leaf3==3
 local rear=child(config.partsTree,"barstow_suspension_R")
 if rear then
  choose("barstow_suspension_R",linked and "barstow_suspension_R" or "barstow_suspension_R_leaf")
  rear.children=rear.children or {}
  local obsolete=linked and {"barstow_leaf_R","barstow_shock_R"} or {"barstow_coilover_R","barstow_swaybar_R"}
  for _,id in ipairs(obsolete) do
   if rear.children[id] then rear.children[id]=nil;dirty=true end
  end
 end
 if linked then
  set("rearShock3","barstow_coilover_R",{[3]="",[4]="_race",[5]="_rally",[6]="_drag"},"barstow_suspension_R")
  choose("barstow_swaybar_R",({[0]="","barstow_swaybar_R","barstow_swaybar_R_race"})[rearValue(r)],"barstow_suspension_R")
 else
  set("leaf3","barstow_leaf_R",standard,"barstow_suspension_R")
  set("rearShock3","barstow_shock_R",{"","_heavy",[7]="_stg130",[8]="_ladder130"},"barstow_suspension_R")
 end
 set("disc1","barstow_brake_F",{"","_race"},"barstow_suspension_F")
 set("drum3","barstow_brake_R",{"","_race","_drag"},"barstow_suspension_R")
 set("pad1","brakepad_F",pads,"barstow_brake_F")
 set("shoe3","brakepad_R",pads,"barstow_brake_R")
 config.vars=config.vars or {}
 local function var(key,x)
  if x and (type(config.vars[key])~="number" or math.abs(config.vars[key]-x)>1e-7) or not x and config.vars[key]~=nil then
   config.vars[key]=x;dirty=true
  end
 end
 for _,a in ipairs(adjust) do var(a[3],enabled(r,a) and r.align[a[1]]*a[8] or nil) end
 var("$arb_spring_R",linked and rearValue(r)==2 and math.min(20,tv(r,"rearBar"))*1000 or nil)
 local c=d.business and d.business.car500
 local race=c and c.diff==5
 var("$lsdpreload_R",race and tv(r,"lsdPre") or nil)
 var("$lsdlockcoef_R",race and tv(r,"lsdPower")*.01 or nil)
 var("$lsdlockcoefrev_R",race and tv(r,"lsdCoast")*.01 or nil)
 if r.track then
  for i=1,6 do
   local key="gear"..i
   var("$gear_"..i,c and c.gearbox==3 and tv(r,key)/100 or nil)
  end
 end
 return dirty
end
function M.packet(d)
 local r=d.vehicle600 and d.vehicle600.running
 local c=d.business and d.business.car500
 if not c then return end
 r=r or state(d)
 local p={edge={},toe=(r.align.toe-10001)*.007,camber=(r.align.camber-995)*.012,tie={},upper={},lower={},spring={},hydraulic={},revision=r.revision,compound={},brake={},bearing={},damper={},line={},rotor={},air={},scrub=math.abs(r.align.toe-10001)*.007+math.abs(r.align.camber-995)*.012}
 p.clamp092,p.slack092={},{}
 p.arm096,p.tie096,p.shock096,p.brake096={},{},{},{}
 p.crossToe080=(r.crossToe080 or 0)*.007
 -- Always sent, so line lock and launch aids need their hardware. Only a car
 -- without running600 state keeps the legacy hardware-free line lock.
 p.track={shift=tv(r,"shift")>0 and 3500+tv(r,"shift") or 0,lock=not lockIssue(r) and tv(r,"lock"),launch=owns(r,"twoStep") and tv(r,"launch") or 0,
  preload=owns(r,"traction") and leafRear(r) and not ladder(r) and tv(r,"preload") or 0,valve=owns(r,"valve") and tv(r,"valve") or 0}
 for i=1,3 do
  local n=tv(r,"up"..i)
  if n>0 then p.track["up"..i]=3500+n end
 end
 if dial(d) then
  for i=1,4 do
   local n=tv(r,"cap"..i)
   if n>0 then p.track["cap"..i]=3+n end
  end
 end
 for i=1,4 do
  p.edge[i]=r.edge068 and r.edge068[wheel(i,c.wheels[i])] or 0
  p.hydraulic[i]=wear(r,(i<=2 and "caliper" or "cylinder")..i)
  p.spring[i]=wear(r,(i<=2 and "spring" or "leaf")..i)
  for _,k in ipairs({"upper","lower","tie"}) do p[k][i]=i<=2 and wear(r,k..i) or 0 end
  p.rotor[i]=wear(r,(i<=2 and "disc" or "drum")..i)
  local n=c.wheels[i]
  local _,opt=profile.resolve(d,i,n)
  p.compound[i]=opt and opt[2] or 0
  p.brake[i]=wear(r,(i<=2 and "pad" or "shoe")..i)
  -- A nut at the third stop is one unit of lost clamp, off the stud is two.
  local lost=0
  for j=1,5 do
   if not secured(c.mask[i],j) then
    local on=c.lug340 and c.lug340["lug"..i.."_"..j]
    lost=lost+(on==2 and 1 or on==1 and 1.6 or 2)
   end
  end
  p.clamp092[i]=c.wheels[i]>0 and lost or 0
  local h=bySlot[(i<=2 and "hub" or "rearHub")..i]
  local off=0
  if r.loose[h.slot] then for j=1,h.g.bolts do off=off+3-levelOf(r,h,j) end end
  p.slack092[i]=off/h.g.bolts
  local function s(k) return (M.slack096(r,k)) end
  if i<=2 then
   p.arm096[i]=math.max(s("lower"..i),s("upper"..i),s("knuckle"..i),.5*s("sway"))
   p.tie096[i]=math.max(s("tie"..i),s("box"))
  else
   p.arm096[i]=math.max(s("leaf"..i),s("axle"),.5*s("rearBar"));p.tie096[i]=0
  end
  p.shock096[i]=s((i<=2 and "shock" or "rearShock")..i)
  p.brake096[i]=math.max(s((i<=2 and "caliper" or "cylinder")..i),.6*s("master"))
  p.bearing[i]=wear(r,(i<=2 and "hub" or "rearHub")..i)
  p.damper[i]=wear(r,(i<=2 and "shock" or "rearShock")..i)
  p.line[i]=wear(r,(i<=2 and "hose" or "rearHose")..i)
  p.air[i]=r.air[i] or not r.fluid
 end
 track186.packet(d,p)
 return p
end
function M.receive(d,report)
 local r=d.vehicle600 and d.vehicle600.running
 local v=report.running
 if not v or v.revision~=(r and r.revision or 0) then return false end
 r=r or M.ensure(d)
 local dirty=false
 local car=d.business and d.business.car500
 if car and type(v.edge)=="table" then
  for i=1,2 do
   local n=v.edge[i]
   if car.wheels[i]>0 and type(n)=="number" and math.abs(n)<=100 then
    local key=wheel(i,car.wheels[i])
    if math.abs(n)>math.abs(r.edge068 and r.edge068[key] or 0) then
     r.edge068=r.edge068 or {};r.edge068[key]=n;dirty=true
    end
   end
  end
 end
 for key,k in pairs({tie={"tie"},upper={"upper"},lower={"lower"},spring={"spring","leaf"},hydraulic={"caliper","cylinder"},brake={"pad","shoe"},bearing={"hub","rearHub"},damper={"shock","rearShock"},line={"hose","rearHose"},rotor={"disc","drum"}}) do
  local values=v[key]
  if type(values)=="table" then
   for i=1,(k[2] and 4 or 2) do
    local slot=k[i<=2 and 1 or 2]..i
    if number(values[i],100) and r.parts[slot]>0 and values[i]>wear(r,slot) then
     r.wear[slot..":"..r.parts[slot]]=values[i];dirty=true
     if key=="line" and values[i]>=100 then r.air[i]=true end
    end
   end
  end
 end
 return dirty
end
local function locked(r,p,c)
 local k,i=p.g.k,p.i
 if i>0 and c.wheels[i]>0 then return "Remove the "..corners[i].." wheel first" end
 if k=="rearBar" and r.parts.leaf3~=3 then return "Four-link rear only" end
 if k=="axle" and rearValue(r)>0 then return "Remove rear sway bar first" end
 if k=="axle" and (c.shaft>0 or c.diff>0 or c.ratio>0 or (c.pinion186 or 0)>0) then return "Remove shaft, carrier and gears first" end
 if k=="master" and r.parts.master>0 then
  for j=1,4 do if c.wheels[j]>0 then return "Expose all four brakes first" end end
 end
 if k=="sway" or k=="box" then
  if c.wheels[1]>0 or c.wheels[2]>0 then return "Remove both front wheels" end
 end
end
-- The side gears let go only when both shafts have slid out.
function M.shafts186(d)
 local r=d.vehicle600 and d.vehicle600.running
 if not r then return not (d.vehicle600 and d.vehicle600.bare) end
 return r.parts.rearHub3>0 or r.parts.rearHub4>0
end
-- A leaf spring leaves while the axle stays. Its shock is off the plate, its
-- four U-bolt nuts and both eye bolts are out, and the other spring keeps the
-- axle from rolling away.
local function springFree(r,i)
 if r.parts.axle==0 or r.parts["leaf"..i]>2 or i<3 then return "Rear axle first" end
 local other=r.parts["leaf"..(7-i)]
 if other==0 or other>2 then return "One spring at a time   /   The other one locates the axle" end
 local first=i==3 and 1 or 3
 for j=first,first+1 do
  if levelOf(r,bySlot.axle,j)>0 then return "The U-bolts still clamp it to the axle" end
 end
 if r.parts["rearShock"..i]>0 and levelOf(r,bySlot["rearShock"..i],1)>0 then return "The shock still ties the spring plate down" end
end
M.springFree186=springFree
function M.level186(d,slot,j) return levelOf(d.vehicle600.running,bySlot[slot],j) end
local function childOf(r,p)
 local bar186=track186.holds(r,p.slot)
 if bar186 then return bar186 end
 if p.g.k=="leaf" and r.parts.axle>0 and r.parts[p.slot]<3 then return springFree(r,p.i) end
 for _,other in ipairs(parts) do
  if r.parts[other.slot]>0 then
   for _,need in ipairs(other.needs) do
    if need==p.slot then
     if p.g.k=="disc" and other.g.k=="caliper" and clearsDisc1500(r,p.i) then return end
     return "Remove "..other.g.name.." first"
    end
   end
  end
 end
end
local function ready(r,p)
 for _,key in ipairs(p.needs) do
  local _,on=M.slack096(r,key)
  if r.parts[key]==0 then return "Fit "..bySlot[key].g.name.." first" end
  if on<.5 then return bySlot[key].g.name.." isn't bolted up" end
 end
end
local function hydraulic(r,p)
 local k=p.g.k
 if r.bleed068 then
  if k=="master" then r.bubbles080=nil
  elseif r.bubbles080 and (k=="hose" or k=="rearHose" or k=="cylinder" or k=="caliper") then r.bubbles080["bleed"..p.i]=nil end
  if k=="master" then r.bleed068=nil
  elseif k=="hose" or k=="rearHose" or k=="cylinder" or k=="caliper" then r.bleed068["bleed"..p.i]=nil end
 end
 if k=="master" then
  r.fluid=false
  for i=1,4 do r.air[i]=true end
 elseif k=="hose" or k=="rearHose" or k=="cylinder" or k=="caliper" then r.air[p.i]=true end
end
local function hub(i) return (i<=2 and "hub" or "rearHub")..i end
local function brakes(S)
 return S.rear1000 and freight(S.data)
end
-- Leave the flex line attached when the guides are out. The caliper
-- itself can only leave the car once the line and pads are removed.
local function hung(r,i)
 local p=bySlot["caliper"..i]
 return r.parts[p.slot]>0 and maskOf(r,p)==0 and not partial(r,p)
end
local function partAction(r,c,p,delta,S,held,unpaired)
 local why=locked(r,p,c)
 if why then return false,why end
 local slot,g,i=p.slot,p.g,p.i
 if p==bar then adoptBar(r) end
 local n=r.parts[slot]
 local pair=brakes(S) and (g.k=="pad" or g.k=="shoe")
 if pair and g.k=="pad" and r.parts["disc"..i]==0 then return false,"Seat the rotor first" end
 if pair and g.k=="pad" and not hung(r,i) then return false,"Back out both caliper guides first" end
 if pair and n~=0 and not unpaired then return false,"Aim at each friction piece" end
 if brakes(S) and g.k=="drum" and n==0 and r.parts["shoe"..i]>0 then
  local trouble=friction.problem(friction.stage(r,i),true)
  if trouble then return false,trouble end
 end
 if n~=0 then
  why=childOf(r,p)
  if why then return false,why end
  if g.k=="leaf" and r.parts.axle>0 and S.under and S.under.lift=="post" and S.under.transJack~="axle" then
   return false,"The axle hangs on its springs   /   Hold it up with the transmission jack"
  end
  if g.bolts then
   if delta~=0 then return false,progress(r,p).."   /   Scroll on a fastener" end
   if partial(r,p) then return false,nameOf(p).."   /   Finish backing off the fasteners" end
   if maskOf(r,p)~=0 then return false,nameOf(p).."   /   "..count(maskOf(r,p)).." still tight" end
  elseif delta~=0 then return false,"K   Lift off" end
  local id=slot..":"..n
  -- Retire the pre-0.90 automatic exchange without swallowing the core.
  local exchange=r.fresh[id]
  if exchange and freight(S.data) then spare090.legacy(S.data,slot,g.k,n) end
  if exchange then
   r.fresh[id]=nil
   if not freight(S.data) then r.wear[id]=nil end
  end
  local oldWear=wear(r,slot,n)
  -- Bent in a crash, not just worn. New bushings will not cure that.
  local crash=S.data.vehicle600.impact410
  local bent180=crash and crash[slot]==n and g.wear
  r.parts[slot]=0;r.loose[slot]=nil
  if slot==hub(i) then r.pressed[i]=false end
  hydraulic(r,p)
  if freight(S.data) then
   local v=loosePart(p,n)
   local record=r.mounted090 and r.mounted090[slot]
   if record then
    record.wear=oldWear
    v.part090=record
    r.mounted090[slot]=nil
   else spare090.record(S.data,v,g.k,i,oldWear) end
   if bent180 and oldWear>0 then v.part090.hurt180=oldWear end
   -- Its bent beams leave with it, and come back if it is refitted.
   v.part090.bend180=S.data.vehicle600.damage420 and S.data.vehicle600.damage420[slot]
   spare090.withdraw(S.data,v)
   if pair then friction.transfer(friction.stage(r,i,true),g.k,nil) end
   return shadetree_bay1000.carry340(S,nil,v,i>0 and i or nil)
  end
  return true,g.name.." at parts bench"
 end
 if delta~=0 then
  local a,j={},0
  for id=1,#g.variants do if r.owned[g.k..id] then a[#a+1]=id;if id==r.selected[g.k] then j=#a end end end
  if #a==0 then return false,"Order "..g.name.." first" end
  r.selected[g.k]=a[(j-1+(delta>0 and 1 or -1))%#a+1]
  return true,"Staged "..g.variants[r.selected[g.k]].." "..g.name
 end
 why=ready(r,p)
 if why and not (pair and g.k=="pad") then return false,why end
 n=held or r.selected[g.k]
 if not n or not held and not r.owned[g.k..n] then return false,"Order "..g.name.." first" end
 if not held and freight(S.data) then
  local ids=inventory(S.data)["run_"..g.k..n]
  if ids and ids[slot] then return false,"Pick up "..nameOf(p).."   /   "..location(S.data,ids[slot]) end
  if r.issued090 and r.issued090[slot..":"..n] then return false,"Bring the matching part to the mount" end
 end
 local input=held and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 local recovered=slot==hub(i) and input and input.part090 and input.part090.takeoff142
 -- A hub bent in a crash still has its bearing in it.
 local bent180=slot==hub(i) and input and input.part090 and input.part090.hurt180
 if slot==hub(i) and not bent180 and not (recovered and input.part090.pressed or not recovered and r.pressed[i]) then
  return false,"Carry the hub to the shop press by the wall"
 end
 if g.k=="rearShock" and (n>=3 and n<=6)~=(r.parts["leaf"..i]==3) then return false,"Match shocks to leaves or coilovers to four-link" end
 if g.k=="axle" and r.parts.leaf3~=r.parts.leaf4 then return false,"Match left and right rear layout" end
 if g.k=="disc" and r.parts["caliper"..i]>0 and r.parts["caliper"..i]~=n then
  return false,"This rotor needs a matching caliper"
 end
 if g.k=="caliper" and r.parts["disc"..i]~=n then return false,"Select the matching calipers with the wheel" end
 local actual=input and input.part090 and input.part090.wear or wear(r,slot,n)
 if input and input.part090 then
  local key=slot..":"..n
  r.owned[g.k..n]=true
  if g.wear then r.wear[key]=actual end
  r.mounted090=r.mounted090 or {}
  r.mounted090[slot]=input.part090
  if input.part090.hurt180 then
   local a=S.data.vehicle600
   a.impact410=a.impact410 or {};a.impact410[slot]=n
  end
  if input.part090.bend180 then
   local a=S.data.vehicle600
   a.damage420=a.damage420 or {};a.damage420[slot]=input.part090.bend180
   input.part090.bend180=nil
   S.refinish410=true
  end
  if recovered or bent180 then r.pressed[i]=true end
  spare090.fitted(input)
 end
 if g.k=="leaf" and n==3 and r.parts.rearBar==nil then adoptBar(r) end
 r.parts[slot]=n;r.loose[slot]=g.bolts and true or nil
 r.selected[g.k]=n
 if g.k=="spring" and n==4 and r.align.rate==151 then r.align.rate=90 end
 if g.k=="shock" and n==4 and r.align.rebound==360 then r.align.rebound=180 end
 hydraulic(r,p)
 if pair then
  friction.transfer(friction.stage(r,i,true),g.k,1)
  return true,"One seated   /   Fit the other"
 end
 return true,nameOf(p)..(g.bolts and "   /   Scroll up on each of "..g.bolts.." fasteners" or " fitted")
end
local function pressIndex(r,u)
 if u.press and not r.pressed[u.press] then return u.press end
 for i=1,4 do if not r.pressed[i] then return i end end
end
-- Suspension and brake settings are made at the part itself, wheel off.
-- E changes between two settings on one part, scrolling turns it.
local knobs184={
 camber={{"camber","caster"},{"camber","caster"}},
 spacer={{"offsetF"},{"offsetF"},{"offsetR"},{"offsetR"}},
 collar={{"height","rate"},{"height","rate"},{"riseL","rearRate"},{"riseR","rearRate"}},
 knob={{"bump","rebound"},{"bump","rebound"},{"rearBump","rearReturn"},{"rearBump","rearReturn"}},
 swayArm={{"bar"}},bias={{"bias"}}}
local at184={camber={{-.350,.020,.197}},spacer={{.020,0,.100},{},{.020,0,.100}},
 collar={{-.235,.061,-.070},{},{-.330,.062,-.090}},knob={{-.250,.030,.060},{},{-.385,.112,.050}}}
local holder184={camber="upper",collar="spring",knob="shock"}
local name184={camber="Camber shims",caster="Caster shims",offsetF="Front wheel spacers",offsetR="Rear wheel spacers",
 height="Ride height",rate="Spring rate",riseL="Ride height",riseR="Ride height",rearRate="Rear spring rate",
 bump="Compression",rebound="Rebound",rearBump="Compression",rearReturn="Rebound",bar="Sway bar arms",bias="Front brake bias"}
local function amount184(r,a)
 local x=r.align[a[1]]
 if a[9]=="ratio" then local n=math.floor((x-a[4])/a[7]+.5);return n==0 and "Stock" or string.format("%+d from stock",n) end
 if a[9]=="mm" then return x==0 and "Stock" or string.format("%+.2f in",x/25.4) end
 if a[9]=="kN/m" then return string.format("%d lb/in",math.floor(x*5.710147/5+.5)*5) end
 if a[9]=="%" then return x.."%" end
 return "Click "..math.floor((x-a[5])/a[7]+.5).." of "..math.floor((a[6]-a[5])/a[7]+.5)
end
local function knob184(r,u,id)
 local kind,i=id:match("^(%a+)([1-4])$")
 kind=kind or id;i=tonumber(i) or 1
 local list=knobs184[kind] and knobs184[kind][i]
 if not list then return end
 local open={}
 for _,k in ipairs(list) do if enabled(r,tuning[k]) then open[#open+1]=tuning[k] end end
 if #open==0 then return end
 local n=((u.knob184 and u.knob184[kind] or 1)-1)%#open+1
 return open[n],kind,i,#open,n
end
-- Fitted, and nothing left loose.
local function solid184(r,slot) return (r.parts[slot] or 0)>0 and not r.loose[slot] end
local function ready184(r,c,kind,i)
 if kind=="swayArm" then return solid184(r,"sway") end
 if kind=="bias" then return solid184(r,"master") end
 if c.wheels[i]~=0 then return false end
 local part=holder184[kind]
 return not part or solid184(r,(i>2 and "rearShock" or part)..i)
end
local function turn184(S,r,u,c,id,delta)
 local a,kind,i,count,n=knob184(r,u,id)
 if not a then return end
 if u.hand or not ready184(r,c,kind,i) then return false,"Secure the part first" end
 if delta==0 then
  if count<2 then return false,"Scroll to adjust" end
  u.knob184=u.knob184 or {};u.knob184[kind]=n%count+1
  a=knob184(r,u,id)
  return true,name184[a[1]].."   /   "..amount184(r,a)
 end
 if kind=="camber" then
  local fit,why=shadetree_tools1000.feedback111(S,"under","upper"..i)
  if fit~="fit" and fit~="hand" then return false,why end
 end
 local x=r.align[a[1]]+(delta>0 and a[7] or -a[7])
 if x<a[5] or x>a[6] then return false,name184[a[1]].." at the end of its travel" end
 r.align[a[1]]=x
 S.stroke106={age=0,delta=delta>0 and 1 or -1}
 return true,name184[a[1]].."   /   "..amount184(r,a)
end
local diag=extensions and require("shadetreeChassis370") or dofile("mod/lua/common/shadetreeChassis370.lua")
local checks370={spin="roll",rock="play",bounce="damp",vertical="lift"}
local function supported(S,u,c,i)
 return not u.hand and profile.clear440(S.data,u,i) and c.wheels[i]>0 and ((c.lugs[i]==5 and c.mask[i]==31) or M.seated092(c,i))
end
function M.motion370(S,i,rot)
 local m=S.test370
 local spin=S.under and S.under.rest370 and S.under.rest370[i] or 0
 local rock,vertical=0,false
 if m and not m.customer and m.index==i then
  local angle,tilt=diag.rotation(m)
  spin=(m.start or 0)+angle
  rock=tilt;vertical=m.kind=="lift"
 end
 if spin==0 and rock==0 then return rot end
 return quatFromEuler(0,0,spin)*quatFromEuler(vertical and 0 or rock,vertical and rock or 0,0)*rot
end
function M.before(S,k,delta)
 local u,c,r=S.under,S.data.business.car500,M.ensure(S.data)
 if k:match("^rack_") then
  if u.hand and (k~="rack_"..u.hand or delta~=0) then return end
  u.tireSide=nil
  return
 end
 local check,ix=k:match("^run_(%a+)([1-4])$")
 if checks370[check] then
  local i=tonumber(ix)
  if not supported(S,u,c,i) then return false,"Support car and tighten wheel first" end
  local braked=(check=="vertical" or check=="rock") and delta~=0
  if braked and (r.air[i] or not r.fluid or i>2) then return false,"Front discs only   /   Need firm pedal" end
  if delta~=0 and not braked then return false,"E   Test with hands" end
  local play=wear(r,hub(i))
  if check~="spin" and M.play092(S.data,i)>.23 then play=math.max(play,89) end
  local m=diag.sample(checks370[check],{bearing=play,damper=wear(r,(i<=2 and "shock" or "rearShock")..i),
    -- A clamped disc can mask bearing play, never a loose rim.
    tie=i<=2 and wear(r,"tie"..i) or 0,braked=braked and not M.seated092(c,i),
    arm=i<=2 and math.max(wear(r,"upper"..i),wear(r,"lower"..i)) or 0,
    spring=wear(r,(i<=2 and "spring" or "leaf")..i),hydraulic=wear(r,(i<=2 and "caliper" or "cylinder")..i),
    drag=wear(r,(i<=2 and "disc" or "drum")..i),pad=wear(r,(i<=2 and "pad" or "shoe")..i)})
  if check=="spin" and i<=2 then
   local edge=r.edge068 and r.edge068[wheel(i,c.wheels[i])] or 0
   if math.abs(edge)>15 then m.text=m.text..(edge<0 and "   /   Inner edge" or "   /   Outer edge") end
  end
  if S.rear1000 and not S.inspect105 then
   if check=="rock" or check=="vertical" then
    m.text=(braked and "Brake held   /   " or "")..(m.sound=="metal" and "Double knock" or "Quiet")
   elseif check=="spin" then
    m.text=m.feel
   else m.text="Watch the rebound"..(m.low096 and "   /   Sits low before you push" or "") end
  end
  diag.start(S,i,m)
  return true,corners[i].."   /   "..m.text
 end
 local sleeve=tonumber(k:match("^run_sleeve([12])$"))
 if sleeve then
  if u.hand or c.wheels[sleeve]~=0 or r.parts["tie"..sleeve]==0 or r.loose["tie"..sleeve] then return false,"Secure the tie rod first" end
  if delta==0 then return false,"Scroll on sleeve to trim front toe" end
  local fit,why=shadetree_tools1000.feedback111(S,"under","tie"..sleeve)
  if fit~="fit" or shadetree_tools1000.current(S.data).tool=="torque" then return false,fit=="fit" and "Select a spanner" or why end
  local a=tuning.toe
  local nextValue=r.align.toe+(delta>0 and a[7] or -a[7])
  if nextValue<a[5] or nextValue>a[6] then return false,"Toe adjustment at limit" end
  -- The BeamNG link sets total toe. Keep the side-to-side difference
  -- for alignment diagnostics and shoulder wear even if the sum cancels.
  local bias=(r.crossToe080 or 0)+(sleeve==1 and 1 or -1)*(nextValue-r.align.toe)
  if math.abs(bias)>200 or math.abs(nextValue-10001)+math.abs(bias)>202 then return false,"Sleeve at stop" end
  r.crossToe080=bias~=0 and bias or nil
  r.align.toe=nextValue
  S.stroke106={age=0,delta=delta>0 and 1 or -1}
  return true,corners[sleeve].." tie rod   /   "..(delta>0 and "Lengthened" or "Shortened")
 end
 local i=tonumber(k:match("^wheel([1-4])$"))
 if i and c.wheels[i]>0 and not u.hand and delta==0 and c.lugs[i]==0 and profile.clear440(S.data,u,i) then
  if u.rest370 then u.rest370[i]=nil end
  if S.test370 and not S.test370.customer and S.test370.index==i then S.test370=nil end
  local key=wheel(i,c.wheels[i])
  if c.spare[key] then r.fit[key]=nil;if r.edge068 then r.edge068[key]=nil end end
 end
 if i and c.wheels[i]==0 and u.hand then
  if delta~=0 then return false,"K   Fit wheel first" end
  local why=cornerOff(r,i)
  if why then return false,why end
 end
 if k=="shaft" or k=="diff" or k=="ratio" then
  if c[k]==0 and (r.parts.axle==0 or r.loose.axle) then return false,"Secure the rear axle housing first" end
 end
 if k=="post" and u.lift=="post" or k=="stands" and u.stands then
  local why=M.blocked(S.data)
  if why then return false,why end
 end
 local id=k:match("^run_(.+)$")
 if not id then return end
 if u.hand then return false,"Set down the part first" end
 if knobs184[id:match("^%a+")] then return turn184(S,r,u,c,id,delta) end
 if brakes(S) then
  local kind,index,n=friction.read(id)
  if kind then
   local p=bySlot[(index<=2 and "pad" or "shoe")..index]
   local why=locked(r,p,c) or childOf(r,p)
   if why then return false,why end
   if r.parts[p.slot]==0 then return false,"Fit the pair first" end
   if index<=2 and not hung(r,index) then return false,"Back out both caliper guides" end
   local ok,msg=friction.act(friction.stage(r,index,true),kind,n,delta)
   if ok~=nil then return ok,msg end
   return partAction(r,c,p,0,S,nil,true)
  end
 end
 if id=="press" then
  if S.rear1000 and freight(S.data) then return bench080.use(S,r,delta) end
  local j=pressIndex(r,u)
  if not j then return false,"All bearings seated" end
  if delta~=0 then
   repeat j=(j-1+(delta>0 and 1 or -1))%4+1 until not r.pressed[j]
   u.press=j
   return true,corners[j].." on press"
  end
  r.pressed[j]=true
  return true,corners[j].." bearing pressed"
 end
 if id=="fill" then
  if r.parts.master==0 or r.loose.master then return false,"Fit the master cylinder" end
  if r.fluid then return false,"Reservoir full" end
  r.fluid=true
  return true,"Reservoir filled   /   Open each bleeder, pump, close"
 end
 if not profile.supported440(u) then return false,"Lift the car first" end
 i=tonumber(id:match("^bleed([1-4])$"))
 if i then
  if not r.fluid then return false,"Fill master by the firewall" end
  local line=(i<=2 and "hose" or "rearHose")..i
  if r.parts[line]==0 or wear(r,line)>=100 then return false,"Connect a good line" end
  if not r.air[i] then return false,"No air in circuit" end
  if S.rear1000 then
   local n=r.bleed068 and r.bleed068[id] or 0
   if n==1 and delta==0 then
    r.bubbles080=r.bubbles080 or {}
    local count=(r.bubbles080[id] or 0)+1
    if count<3 then
     r.bubbles080[id]=count
     return true,count==1 and "Air surges through the tube" or "One bubble left in the hose"
    end
    r.bubbles080[id]=nil
    r.bleed068[id]=2
    return true,"Clear stream   /   Scroll up to close"
   end
   if delta==0 then return false,n==0 and "Scroll down to crack the bleeder" or "Scroll up to close" end
   local fit,why=shadetree_tools1000.feedback111(S,"under",id)
   if fit~="fit" then return false,why end
   if delta<0 then
    if n~=0 then return false,"Bleeder already open" end
    r.bleed068=r.bleed068 or {};r.bleed068[id]=1
    return true,"Bleeder open   /   E   Pump fluid"
   end
   if n==0 then return false,"Bleeder closed" end
   if r.bubbles080 then
    r.bubbles080[id]=nil
    if not next(r.bubbles080) then r.bubbles080=nil end
   end
   r.bleed068[id]=nil
   if not next(r.bleed068) then r.bleed068=nil end
   if n==1 then return true,"Still air in circuit   /   Open, pump, close" end
  end
  r.air[i]=false
  return true,corners[i].." bled   /   Clear fluid"
 end
 local mount,j=hardware(id)
 if mount then
  local guides=brakes(S) and mount.g.k=="caliper"
  local leafy=mount.g.k=="leaf" and r.parts[mount.slot]<3 or mount.slot=="axle" and r.parts.leaf3<3
  local why=not (leafy and mount.slot=="axle") and locked(r,mount,c) or not guides and not leafy and childOf(r,mount) or mount.slot=="axle" and leafy and track186.holds(r,"axle",j)
  if guides and delta>0 then
   local i=mount.i
   if r.parts["pad"..i]==0 or friction.stage(r,i).friction then return false,"Seat both pads first" end
  end
  if why then return false,why end
  if mount==bar then adoptBar(r) end
  if r.parts[mount.slot]==0 then return false,"Seat the part first" end
  return turn(S,r,mount,j,delta)
 end
 local p=bySlot[id]
 if not p then return false,"Aim at running gear" end
 return partAction(r,c,p,delta,S)
end
function M.grip500(S,eye,f,v,apply)
 local p=bySlot[v.run500]
 if not p or not S.under or S.under.hand or not S.grip10 or S.data.bay1000.items[S.grip10]~=v then return end
 if v.press080 then return false,"Take it off the press first" end
 local id="run_"..p.slot
 local t=S.underTargets or {}
 if not shadetree_service.aim(S,eye,f,{[id]=t[id]},.085) then return end
 local r=M.ensure(S.data)
 if installed(r,p)>0 then return not apply,"Remove "..nameOf(p).." first" end
 if not profile.supported440(S.under) then return not apply,"Raise and support the car first" end
 if S.lifting then return not apply,"Wait for the lift to stop" end
 local n=tonumber(v.drive240:match("^run_"..p.g.k.."([1-8])$"))
 if not n or not r.owned[p.g.k..n] and not v.part090 then return not apply,"Part unavailable" end
 if v.part090 and v.part090.owner then return not apply,"Belongs to a customer" end
 if v.service080 then return not apply,"Finish pressing the new parts first" end
 if not apply then return true,"E   Fit "..v.label end
 local ok,msg=partAction(r,S.data.business.car500,p,0,S,n)
 if ok then
  S.data.bay1000.items[S.grip10]=nil
  S.grip10=nil;S.wake10=true;S.dirtyBench1000=true
  M.after(S,id)
 end
 return ok,msg
end
function M.after(S,k)
 if shadetree_crash410 then shadetree_crash410.fitted(S.data) end
 if not k or not (k:match("^run_") or k:match("^wheel[1-4]$")) or checks370[k:match("^run_(%a+)[1-4]$")] then return end
 local r=M.ensure(S.data)
 r.revision=(r.revision+1)%1000000000
 if shadetree_systems then shadetree_systems.sound(k=="run_fill" and "pour" or k:match("bleed") and "hose" or "socket") end
end
function M.label(S,k)
 local u,r=S.under,state(S.data)
 local id=k and k:match("^run_(.+)$")
 if not id then
  return
 end
 local kind,position,nth=friction.read(id)
 if kind then return friction.hint(friction.stage(r,position),kind,nth) end
 local action,index=id:match("^(%a+)([1-4])$")
 if checks370[action] then
  local m=S.test370
  if m and not m.customer and m.index==tonumber(index) and m.kind==checks370[action] then
   -- World labels are clipped by the fender. Keep the reading in the
   -- existing prompt and leave the moving dial on the rim.
   return corners[m.index].."   /   "..m.text
  end
  local extra=tonumber(index)<=2 and (action=="rock" or action=="vertical") and "   /   Scroll with brake held" or ""
  return corners[tonumber(index)].."   /   K   "..({spin="Spin wheel",rock="Rock side to side",vertical="Rock top to bottom",bounce="Check damping"})[action]..extra
 end
 if action=="sleeve" then
  local fit,hint=shadetree_tools1000.feedback111(S,"under","tie"..index)
  S.contact111=fit
  local side=(index=="1" and 1 or -1)
  local offset=r.align.toe-10001+side*(r.crossToe080 or 0)
  local text=S.inspect105 and string.format("   /   %+.2f deg",offset*.007) or ""
  return corners[tonumber(index)].." tie rod"..text.."   /   "..(fit=="fit" and "Scroll to trim toe" or hint)
 end
 if knobs184[id:match("^%a+")] then
  local a,kind,i,count=knob184(r,u,id)
  if not a then return end
  local tool,hint
  if kind=="camber" then
   tool,hint=shadetree_tools1000.feedback111(S,"under","upper"..i)
   S.contact111=tool
   if tool=="fit" or tool=="hand" then hint=nil end
  end
  return name184[a[1]].."   /   "..amount184(r,a).."   /   "..(hint or "Scroll to adjust"..(count>1 and "   /   E   Next setting" or ""))
 end
 if id=="fill" then return r.fluid and "Master cylinder   /   Full" or "K   Fill brake reservoir" end
 if id=="press" then
  if S.rear1000 and freight(S.data) then return bench080.label(S) end
  local j=pressIndex(r,u)
  return j and "K press "..corners[j].." bearing   /   Scroll to choose" or "Bearing press   /   All seated"
 end
 local i=tonumber(id:match("^bleed([1-4])$"))
 if i then
  if S.rear1000 and r.air[i] then
   local step=r.bleed068 and r.bleed068[id] or 0
   return shadetree_tools1000.line194(S,"under",id,step==0 and 3 or 0,{name=side186[i].." bleeder",
    why=step==1 and "E   Pump   /   Watch the hose" or nil,tip=step==2 and "Scroll up to close" or "Scroll down to open"})
  end
  return corners[i].."   /   "..(r.air[i] and "K bleed circuit" or "Clear fluid")
 end
 local mount,j=hardware(id)
 if mount then
  if not shadetree_tools1000 then return "Tab   Choose a wrench" end
  return shadetree_tools1000.line194(S,"under",mount.slot,levelOf(r,mount,j),{name=M.caption142(k) or M.title186(S,k),key=mount.slot.."_"..j})
 end
 local p=bySlot[id]
 if not p then return end
 local n=installed(r,p)
 local option=n>0 and n or r.selected[p.g.k]
 if not option or option==0 then return "Order a "..p.g.name.." at the laptop" end
 if n==0 and freight(S.data) then
  local ids=inventory(S.data)["run_"..p.g.k..option]
  if ids and ids[id] then
   local where=location(S.data,ids[id])
   local piece=S.data.bay1000.items[ids[id]]
   if piece and where=="In shop" and S.rot and S.centre and core_camera then
    local distance=(S.centre+S.rot*vec3(piece.x,piece.y,piece.z)-core_camera.getPosition()):length()
    where=string.format("%s   %.1f m",piece.press080 and "On press" or (piece.z<.12 and "On floor" or "In shop"),distance)
   end
   return nameOf(p).."   /   "..where.."   /   Pick up to fit"
  end
 end
 local title=(corners[p.i] or "").." "..p.g.variants[option]
 if not ((p.g.k=="leaf" or p.g.k=="rearShock") and option>=3 or p.g.k=="box" and option>3) then title=title.." "..p.g.name end
 if n==0 then return title.."   K fit   /   Scroll to choose" end
 if p.g.k=="caliper" and brakes(S) then
  if hung(r,p.i) then
   if r.parts["disc"..p.i]==0 then return title.."   /   Hung clear   /   Seat rotor first" end
   if r.parts["pad"..p.i]==0 then return title.."   /   Clear for rotor service" end
   return title.."   /   Pads exposed   /   Tighten guides to fit"
  end
  local guides=bySlot[id]
  local left=(levelOf(r,guides,1)>0 and 1 or 0)+(levelOf(r,guides,2)>0 and 1 or 0)
  return title.."   /   "..left..(left==1 and " guide threaded" or " guides threaded").."   /   Scroll on guides"
 end
 if partial(r,p) then return title.."   /   Partly threaded" end
 if p.g.bolts and maskOf(r,p)>0 then return title.."   /   "..count(maskOf(r,p)).." of "..p.g.bolts.." tight   /   Scroll on bolts" end
 return title.."   /   K remove"
end
-- Work meshes use the current wheel centers, including the real droop on the lift.
-- Service targets on the far side of a mounted disc are geometrically
-- reachable by the generic picker. Intersect the sightline with the disc,
-- so an inner tie rod cannot steal aim through the friction surface.
function M.exposed(S,eye,f,key,angle,point)
 local i=tonumber(key:match("^run_%a+([1-4])"))
 if not i or not S.rear1000 or not S.frontHubs080 then return true end
 local h=S.frontHubs080[i]
 local r=S.data.vehicle600 and S.data.vehicle600.running
 if not h or not r then return true end
 local kind=key:match("^run_(%a+)")
 if i>2 and kind~="rearShock" then return true end
 local shield=kind=="rearShock" or kind=="tie" or kind=="sleeve" or kind=="camber" or kind=="collar" or kind=="knob" or kind=="upper" or kind=="lower" or kind=="knuckle" or kind=="spring" or kind=="shock"
 if not shield and not key:match("_[1-4]$") then return true end
 local p=point or S.underTargets[key]
 local v=p-eye
 local depth=v:dot(f)
 if angle and angle>.034 and angle*depth>.018 then return false end
 local n=r.parts[(i>2 and "drum" or "disc")..i]
 if not shield or not n or n==0 then return true end
 local axis=S.rot*vec3(i%2==1 and -1 or 1,0,0)
 if i>2 then return not profile.blocked142(h-axis*.014,axis,.130,eye,f,depth) end
 local face=h-axis*.038
 return not profile.blocked142(face,axis,n==2 and .153 or .142,eye,f,depth)
end
local noun186={lower="lower arm",upper="upper arm",knuckle="spindle",spring="spring",shock="shock",box="steering box",tie="tie rod",
 sway="front sway bar",rearBar="rear sway bar",leaf="leaf spring",axle="rear axle",rearShock="shock",hub="hub",rearHub="axle shaft",disc="rotor",
 caliper="caliper",pad="brake pads",cylinder="wheel cylinder",shoe="brake shoes",drum="brake drum",master="master cylinder",hose="brake hose",
 rearHose="brake line"}
local side186={"Front left","Front right","Rear left","Rear right"}
-- Plain name of the part or fastener under the crosshair.
function M.title186(S,k)
 local id=k:match("^run_(.+)$")
 if not id then return end
 if id=="fill" then return "Master cylinder" end
 if id=="press" then return "Bearing press" end
 local action,i=id:match("^(%a+)([1-4])$")
 i=tonumber(i)
 if checks370[action] then return side186[i].." wheel" end
 if action=="sleeve" then return side186[i].." tie rod sleeve" end
 if action=="bleed" then return side186[i].." bleeder" end
 if knobs184[id:match("^%a+")] then
  local a=knob184(state(S.data),S.under,id)
  return a and name184[a[1]]
 end
 local p,j=hardware(id)
 p=p or bySlot[id]
 if not p then return end
 local g=p.g.k
 local link=g=="leaf" and state(S.data).parts[p.slot]==3
 local noun=link and "link arm" or noun186[g] or p.g.name
 if j then
  if g=="axle" then return (j<3 and "Left" or "Right").." U-bolt nut "..(j<3 and j or j-2) end
  noun=noun..(g=="leaf" and (link and (j==1 and " front bolt" or " rear bolt") or j==1 and " front eye bolt" or " shackle bolt")
   or g=="hub" and " nut" or p.g.bolts==1 and " bolt" or " bolt "..j)
 end
 if p.i>0 then return side186[p.i].." "..noun end
 return noun:sub(1,1):upper()..noun:sub(2)
end
function M.caption142(key)
 if not key then return end
 local kind,i,n=key:match("^run_(%a+)([1-4])_?([12]?)$")
 if kind then return profile.suspension142(kind,tonumber(i),tonumber(n)) end
end
-- Serviceable positions only. Keep a direct hit on a neighboring fastener.
function M.spanPick142(S,eye,f,key,angle)
 S.spanContact142=nil
 local t=S.underTargets
 if not t or not S.rear1000 then return key end
 -- The four hand checks occupy the sidewall sectors around the rim.
 -- Preserve direct valve, cap, lug and stand hits, and require a live
 -- target for the test (wheel seated and clear of the ground).
 if not key and S.frontHubs080 and S.rot then
  for i,h in ipairs(S.frontHubs080) do
   if t["run_spin"..i] then
    local axis=S.rot*vec3(i%2==1 and -1 or 1,0,0)
    local dot=f:dot(axis)
    if dot<-.14 then
     local car=S.data.business.car500
     local _,tire=profile.resolve(S.data,i,car.wheels[i])
     local d=(h+axis*(tire and tire.halfWidth or .095)-eye):dot(axis)/dot
     if d>.05 and d<2.6 then
      local p=eye+f*d
      local v=p-h
      local y,z=v:dot(S.rot*vec3(0,1,0)),v:dot(S.rot*vec3(0,0,1))
      local rr=y*y+z*z
      if rr>.215^2 and rr<(tire and tire.radius or .301)^2 and d<castRayStatic(eye,f,3)+.065 then
       local check=math.abs(y)>math.abs(z) and (y<0 and "spin" or "rock") or (z>0 and "bounce" or "vertical")
       local id="run_"..check..i
       if t[id] then S.spanContact142=p;return id end
      end
     end
    end
   end
  end
 end
 if not S.spans142 then return key end
 local best=angle or .055
 local reach
 for _,id in ipairs(S.spans142) do
  local a,b=t[id.."_1"],t[id.."_2"]
  if a and b and t[id] then
   local p=profile.span142(a,b,eye,f)
   local v=p-eye
   local d=v:dot(f)
   if d>.05 and d<2.6 then
    local r=(v-f*d):length()
    local score=(r+.013)/d
    if r<(id:find("tie") and .028 or .039) and (score<best or key==id and r/d<best)
       and M.exposed(S,eye,f,id,nil,p) then
     reach=reach or castRayStatic(eye,f,3)+.065
     if d<reach then key,best,S.spanContact142=id,score,p end
    end
   end
  end
 end
 return key
end
local at,handles,seats=profile.at,profile.handles,profile.seats
-- Position the rotor hat against the outer mounting face of the hub.
-- The stock arm boots sit behind the inboard friction surface.
local fit080={disc={-.036,0,0},pad={-.031,-.115,.019},caliper={-.031,-.115,.019},hose={-.058,-.127,.058}}
local cap080={{.030,0,0}}
local axes={x={1,0,0,0,0},["-x"]={-1,0,0,0,math.pi},y={0,1,0,0,math.pi*.5},
 ["-y"]={0,-1,0,0,-math.pi*.5},down={0,0,-1,math.pi*.5,0}}
-- The native suspension uses the same shape in hand and on the
-- car. These positions are measured at the eyes and ends of the actual
-- stock parts relative to the wheel axis. Mirror X only, never fore/aft.
local showroom=extensions and require("shadetreeShowroom440")
local frontNative={
 rearShock={grip={-.348,.084,-.038},{-.306,.039,-.14,"down"},{-.427,.146,.130,"up"}},
 lower={grip={-.201,.133,-.126},{-.507,-.076,-.071,"-y"},{-.405,.303,-.061,"y"}},
 upper={grip={-.215,.080,.194},{-.350,-.078,.197,"-y"},{-.350,.115,.197,"y"}},
 spring={grip={-.205,.061,-.016}},
 shock={grip={-.226,.030,.120},{-.228,.041,-.124,"down"},{-.273,.026,.203,"up"}},
 tie={grip={-.304,-.157,-.066},{-.092,-.150,-.065},{-.556,-.166,-.063,"-x"}},
 sway={grip={.300,.357,-.008},{-.605,.070,-.107,"down"},{-.402,.349,-.006,"down"},
  {.402,.349,-.006,"down"},{.605,.070,-.107,"down"}}
}
axes.up={0,0,1,-math.pi*.5,0}
local centered={}
local function frontShape(k,n,i)
 if not showroom or not frontNative[k] or k=="rearShock" and n>=3 then return end
 local key=native500.key(k,n,i)
 if centered[key]==nil then
  local path,size=showroom.bodyShape(key)
  -- Showroom rotates the source 180 degrees around Z and recentres
  -- each half separately. Undo only the centring, relative to the hub.
  local x=i==0 and 0 or i%2==1 and .75 or -.75
  centered[key]=path and vec3(x-size[4],(k=="rearShock" and 1.4 or -1.38)-size[5],size[6]-.29) or false
 end
 if centered[key] then return key,centered[key] end
end
-- Both customer axles use the same measured stock mounts.
function M.frontShape090(k,i)
 local key,offset=frontShape(k,1,i)
 return key,offset,frontNative[k]
end
local rearSeats={{-.518,.174,-.001,"down"},{-.30,-.123,.008,"down"},{.30,-.123,.008,"down"},{.518,.174,-.001,"down"}}
local function mounts(r,p,n,pos,side,place,possible,target,hubs,native,warp)
 local k=p.g.k
 local list=native or k=="hub" and cap080 or p==bar and rearSeats or seats[k=="leaf" and n==3 and "link" or k=="axle" and r.parts.leaf3==3 and "linkedAxle" or k]
 local m=maskOf(r,p)
 for j,s in ipairs(list) do
  local id=p.slot.."_"..j
  local axis=s[4] or "x"
  local left=native and p.i%2==1
  if left and (axis=="x" or axis=="-x") then axis=axis=="x" and "-x" or "x" end
  local a=axes[axis]
  local mirror=p.i==3 and (k=="leaf" and n==3 or k=="rearShock" and n==8)
  local d=.016*(3-levelOf(r,p,j))/3
  local x,z=left and -s[1] or s[1],s[3]
  if k=="axle" and n>0 and r.parts.leaf3<3 and shadetree_bounds1000 and shadetree_bounds1000.uBolt186 then
   x,z=(x<0 and -1 or 1)*.610,r.parts[j<=2 and "leaf3" or "leaf4"]==2 and -.1379 or -.1279
  end
  local point=pos+side*vec3((mirror and -1 or 1)*(x+d*a[1]),s[2]+d*a[2],z+d*a[3])
  -- Keep both pairs of clamp bolts on the springs when track width changes.
  if k=="axle" then
   local wheel=j<=2 and 3 or 4
   point=point+(hubs[wheel]-pos)-side*vec3(wheel==3 and -profile.halfTrack or profile.halfTrack,0,0)
  end
  local rot=quatFromEuler(0,-a[4],mirror and math.pi or -a[5])*side
  local mesh=k=="hub" and "Castle" or (k=="cylinder" or k=="master" or k=="rearHub") and "Small" or "Stud"
  if k=="caliper" then rot=quatFromEuler((3-levelOf(r,p,j))*math.pi/3,0,0)*rot end
  if warp then point,rot=warp(point,rot,j) end
  place("running_"..id,k=="caliper" and "gear1500Guide" or "r6160"..mesh,point,rot)
  if possible then target(id,point) end
 end
end
-- Frame and wheel ends of what hangs on the lift, by slot kind. h is the drop.
-- Returns warp(point,rot,bolt) and draw(key,mesh,anchor,rot), either may be nil.
local ends192={
 lower={{-.07,.015,-.12},{-.456,.113,-.066}},upper={{-.11,-.01,.18},{-.35,.018,.197}},
 tie={{-.092,-.150,-.065},{-.556,-.166,-.063}},spring={{-.228,0,-.10},{-.228,0,.09}},
 shock={{-.228,.041,-.124},{-.273,.026,.203}},rearShock={{-.306,.039,-.14},{-.427,.146,.130}}
}
local function hanging192(k,i,n,h,hub,pos,R,place)
 local up=R*vec3(0,0,1)
 local sx=i%2==0 and 1 or -1
 local function at(a) return hub+R*vec3(sx*a[1],a[2],a[3]) end
 if k=="leaf" and n<3 then
  local function warp(p,rot)
   local y=(p-pos):dot(R*vec3(0,1,0))
   return p+up*hang192.bow(h,y),rot
  end
  return warp,function(key,mesh,p,side)
   for name,y in pairs({F=1,R=-1}) do
    local step,left=hang192.bend(h,name)
    -- Both springs are alike fore and aft, so neither half needs turning round.
    local e=R*vec3(0,y*.635,0)
    local q=hang192.arc(e,e+up*left)
    place(key..name,(mesh:gsub("^(r6leaf[12])","%1"..name..step)),p,q and R*q or R)
   end
  end
 end
 if k=="leaf" then
  -- Four-link: both arms swing about their ends on the axle.
  local p=pos
  return hang192.link(p,p+R*vec3(0,.518,.008),up,h)
 end
 local e=ends192[k]
 if not e then return end
 if k=="rearShock" and n>=3 then e=nil end
 local lo,hi
 if e then lo,hi=at(e[1]),at(e[2]) else lo,hi=pos,pos+up*.338 end
 if k=="lower" or k=="upper" or k=="tie" then return hang192.link(lo,hi,up,h) end
 if k=="spring" or k=="shock" or k=="rearShock" and n<=6 and n>=3 then
  -- Stretched between the arm or axle and the frame.
  local a=k=="rearShock" and 0 or .41*h
  local s=1+(h-a)/(hi-lo):dot(up)
  local function warp(p,rot)
   local z=(p-lo):dot(up)
   return p+up*(a+z*(s-1)),rot
  end
  return warp,function(key,mesh,p,side) place(key,mesh,(warp(p)),side,s) end
 end
 -- Rear shock: the body stays on the axle, the rod slides out with the frame.
 local q=hang192.arc(hi-lo,hi+up*h-lo)
 local function low(p,rot) if not q then return p,rot end return lo+q*(p-lo),rot and rot*q end
 local function high(p,rot) if not q then return p+up*h,rot end return hi+up*h+q*(p-hi),rot and rot*q end
 return function(p,rot) if (p-lo):length()<(p-hi):length() then return low(p,rot) end return high(p,rot) end,
  function(key,mesh,p,side)
   local a,c=mesh:match("^(.-)(_c%d)$")
   a=a or mesh;c=c or ""
   if not (a:match("^r50_rearShock[LR]$") or a:match("^r6rearShock[78]$")) then return place(key,mesh,low(p,side)) end
   place(key,a.."lo"..c,low(p,side))
   place(key.."Rod",a.."up"..c,high(p,side))
  end
end
function M.equipment(S,place)
 local press,turn=bench080.place(S),bench080.turn(S)
 place("running_press","press184",press,turn)
 place("running_pressRam","pressRam184",press-vec3(0,0,bench080.travel(S)),turn)
 return press,turn
end
function M.position(S,spawn,move,q,ctx)
 if not ctx or not S.under and not ctx.preview then return end
 local u,c,r=S.under or {},S.data.business.car500,state(S.data)
 local R=S.rot
 local t,place,hubs=ctx.t,ctx.place,ctx.hubs
 if not ctx.preview then S.frontHubs080,S.spans142=hubs,nil end
 local function target(k,p) t["run_"..k]=p end
 local function put(k,m,p,rot) place("running_"..k,"r6"..m,p,rot) end
 local function relative(i,x,y,z) return hubs[i]+R*vec3(i%2==0 and x or -x,y,z) end
 local zero=R*quatFromEuler(0,0,math.pi)
 local shared={sway=ctx.front+R*vec3(0,.162,-.13),master=ctx.front+R*vec3(-.394,-.602,.375),box=ctx.front+R*vec3(-.391,-.268,.025),axle=ctx.rear}
 local sharedHit={sway=shared.sway+R*vec3(.39,0,0),master=shared.master+R*vec3(0,.141,.055),box=shared.box,axle=shared.axle+R*vec3(.35,0,0)}
 shared.rearBar=ctx.rear+R*vec3(0,.120,-.066)
 sharedHit.rearBar=shared.rearBar+R*vec3(.183,-.128,.021)
 local drop192,warps192={},{}
 for i=1,4 do drop192[i]=hang192.drop(S,hubs[i]) end
 local frontDrop192=(drop192[1]+drop192[2])*.5
 for _,p in ipairs(allParts) do
  local key,i=p.slot,p.i
  local n=installed(r,p)
  local k=p.g.k
  local pos=i==0 and shared[k] or relative(i,unpack(fit080[k] or at[k]))
  local linked=k=="rearShock" and r.parts["leaf"..i]==3
  if linked then pos=pos+R*vec3(0,-.131,0) end
  local side=i~=0 and i%2==1 and zero or R
  if (k=="leaf" and n==3 or k=="rearShock" and n==8) and i==3 then side=R end
  local open=not ctx.preview and not u.hand and not locked(r,p,c) and (n==0 and not ready(r,p) or n>0 and not childOf(r,p))
  local active=brakes(S)
  local pair=active and (k=="pad" or k=="shoe")
  local hands=not ctx.preview and not u.hand
  -- Eye bolts with the wheel off, U-bolt nuts from below at any time.
  local clamps=hands and n>0 and (k=="leaf" and n<3 and not locked(r,p,c) or k=="axle" and r.parts.leaf3<3)
  if active and k=="caliper" and not ctx.preview and not u.hand and not locked(r,p,c) and n>0 then
   open=true
   if hung(r,i) then pos=relative(i,-.031,-.188,.121) end
  end
  local hanging=active and i>0 and i<=2 and hung(r,i)
  if hanging and k=="hose" then pos=pos+R*vec3(0,-.073,.102) end
  if pair and k=="shoe" and n==0 and r.parts["cylinder"..i]>0 and r.parts["drum"..i]==0 then
   friction.project(r,k,i,nil,nil,false,side,relative,place,target)
  end
  if pair and k=="pad" then open=not ctx.preview and not u.hand and not locked(r,p,c) and hung(r,i) and r.parts["disc"..i]>0 end
  local shape,offset=frontShape(k,n,i)
  local native=shape and frontNative[k]
  if native then pos=i==0 and ctx.front or hubs[i];side=R end
  local h=i>0 and drop192[i] or i==0 and k~="axle" and k~="rearBar" and frontDrop192 or 0
  local warp,draw
  if i>0 then warp,draw=hanging192(k,i,n>0 and n or 1,h,hubs[i],pos,R,place)
  elseif h~=0 then
   if k=="sway" then
    local e=ctx.front+R*vec3(0,.070,-.107)
    warp=hang192.link(e,ctx.front+R*vec3(0,.349,-.006),R*vec3(0,0,1),h)
   elseif k=="box" or k=="master" then warp=function(p,rot) return p+R*vec3(0,0,h),rot end end
  end
  warps192[key]=warp
  if n>0 then
   local mesh,detail=shape or workMesh(k,n,i)
   if k=="hose" and i==1 then mesh="r6hose1L" end
   if k=="caliper" and i==1 then mesh="r80caliperL"..n end
   if p.g.wear then mesh,detail=condition513.variant(mesh,wear(r,key,n)) else mesh=condition513.level1(mesh) end
   local anchor=native and pos+R*offset or pos
   if pair then
    if k=="pad" or r.parts["drum"..i]==0 then
     friction.project(r,k,i,n,wear(r,key,n),open,side,relative,place,target)
    end
   elseif draw then draw("running_"..key,mesh,anchor,side)
   elseif warp then place("running_"..key,mesh,warp(anchor,side))
   else place("running_"..key,mesh,anchor,side) end
   if hanging and k=="caliper" then
    place("hook1500_"..i,i==1 and "gear1500HookL" or "gear1500HookR",anchor,side)
   end
   local trim=bench080.detail(mesh,n)
   if trim or detail then
    local p,q=anchor,side
    if warp then p,q=warp(anchor,side) end
    if trim then place("trim080_"..key,trim,p,q) end
    if detail then place("wear513_"..key,detail,p,q) end
   end
   if k=="rearHub" then place("spline186_"..i,"axleSpline186",anchor+side*spline186,side) end
   if p.g.bolts then mounts(r,p,n,pos,side,place,open or clamps,target,hubs,native,warp) end
  end
  if open and not (pair and n>0) then
   local body=i==0 and sharedHit[k] or relative(i,unpack(handles[k]))
   if native then
    local g=native.grip
    body=pos+R*vec3(i%2==1 and -g[1] or g[1],g[2],g[3])
   end
   if hanging and k=="caliper" then body=pos end
   if hanging and k=="hose" then body=body+R*vec3(0,-.073,.102) end
   if linked then body=body+R*vec3(0,-.131,0) end
   if k=="leaf" and n==3 then body=relative(i,-.17,.313,-.101) end
   if warp then body=warp(body) end
   target(key,body)
   if n>0 and (k=="shock" or k=="rearShock" or k=="tie") then
    S.spans142=S.spans142 or {}
    S.spans142[#S.spans142+1]="run_"..key
   end
  end
 end
 if ctx.springs then ctx.springs(r,levelOf,bySlot) end
 if ctx.preview then M.equipment(S,place);return end
 for i=1,4 do
  if supported(S,u,c,i) and not S.grip10 then
   -- Keep the lug circle, valve and bare hub unobstructed.
   target("spin"..i,relative(i,.095,-.239,.023))
   target("rock"..i,relative(i,.095,.239,.023))
   target("bounce"..i,relative(i,.095,0,.300))
   if i<=2 then target("vertical"..i,relative(i,.095,0,-.245)) end
   if (S.inspect105 or not S.rear1000) and S.test370 and not S.test370.customer and S.test370.index==i then diag.draw(S,hubs[i],R,t["valve"..i]) end
  end
  if i<=2 and c.wheels[i]==0 and r.parts["tie"..i]>0 and not r.loose["tie"..i] and not u.hand and not S.grip10 then
   target("sleeve"..i,relative(i,-.195,-.153,-.066))
  end
  if not u.hand and not S.grip10 then
   for kind,spots in pairs(at184) do
    local spot=spots[i>2 and 3 or 1]
    if spot and knob184(r,u,kind..i) and ready184(r,c,kind,i) then
     local p=relative(i,unpack(spot))
     if i>2 and kind~="spacer" and r.parts["leaf"..i]==3 then p=p+R*vec3(0,-.131,0) end
     local warp=warps192[(holder184[kind] or "")..i]
     if warp then p=warp(p) end
     target(kind..i,p)
    end
   end
  end
  local id=i<=2 and "hose" or "rearHose"
  if r.parts[id..i]>0 and not u.hand and c.wheels[i]==0 then
   local p=i<=2 and relative(i,-.016,-.115,.092) or relative(i,-.041,i%2==1 and -.041 or .041,.103)
   if i<=2 and brakes(S) and hung(r,i) then p=p+R*vec3(0,-.073,.102) end
   if r.air[i] then
    if r.bleed068 and r.bleed068["bleed"..i] then p=p+R*vec3(0,0,.009) end
    local step=r.bleed068 and r.bleed068["bleed"..i]
    target("bleed"..i,p)
    if step then
     local stage=step==2 and 3 or r.bubbles080 and r.bubbles080["bleed"..i] or 0
     place("bleedKit"..i,"r80bleed"..stage,p,i%2==1 and zero or R)
    end
   end
   if (r.parts[(i<=2 and "caliper" or "cylinder")..i] or 0)>0 then put("bleed"..i,"bleed",p) end
  end
  -- While holding a wheel, let the hub explain an unfinished brake job.
  if c.wheels[i]==0 and not u.hand and not S.grip10 and cornerFault(r,i) then t["wheel"..i]=nil end
 end
 if not u.hand and r.parts.master>0 and not r.fluid then target("fill",shared.master+R*vec3(0,.015,.109+frontDrop192)) end
 if not u.hand and not S.grip10 then
  if knob184(r,u,"swayArm") and ready184(r,c,"swayArm",1) then target("swayArm",ctx.front+R*vec3(-.300,.357,-.008+frontDrop192)) end
  if knob184(r,u,"bias") and ready184(r,c,"bias",1) then target("bias",shared.master+R*vec3(0,.060,-.070+frontDrop192)) end
 end
 local press,turn=M.equipment(S,place)
 if not u.hand then
  target("press",press+turn*vec3(-.108,-.122,.982))
  if not (S.rear1000 and freight(S.data)) and pressIndex(r,u) then put("pendingHub","hub1",press+vec3(0,0,.856),quatFromEuler(0,math.pi*.5,0)*turn) end
 end
 if not u.hand then u.tireSide=nil end
end
return M
