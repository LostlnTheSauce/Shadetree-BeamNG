-- 1.8.6: the gearbox and what sits in front of it. It leaves the car on the
-- transmission jack, once everything that ties it down is undone. An
-- automatic takes its converter and bellhousing along. The clutch disc hangs
-- low until a tool lines it up, and its rod sets the free play.
local up=vec3(0,0,1)
return function(M,x)
local X={}
local B,lookup,freight,state,sound,automatic,drive186=x.bolts,x.lookup,x.freight,x.state,x.sound,x.automatic,x.drive186
local profile=x.profile
local basin
local function floor()
 if not basin and extensions then basin=require("stgBasin070") end
 return basin
end
local function auto(c) return c.gearbox>3 end
local function int(v,a,b) return type(v)=="number" and v%1==0 and v>=a and v<=b end
-- Hand connections. A name in loose186 means it hangs free.
local hand={speedo186="speedo",rod186="rod",kick186="kick"}
local title={speedo="Speedometer cable",rod="Selector rod",kick="Downshift rod"}
local held={speedo="The speedometer cable is still screwed in",rod="The selector rod is still hooked on",kick="The downshift rod is still hooked on"}
local function wanted(c,k) return c.gearbox>0 and (k=="speedo" or auto(c)) end
function X.off(c,k) return c.loose186 and c.loose186[k] or false end
local function set(c,k,off)
 local t=c.loose186 or {}
 t[k]=off or nil
 c.loose186=next(t) and t or nil
end
-- Validity ---------------------------------------------------------------
local function boxed(v)
 local sku=v.coreSku090 or v.drive240
 return type(sku)=="string" and tonumber(sku:match("^gearbox([4-6])$"))
end
local function sku(v) return v.coreSku090 or v.drive240 end
function X.validItem(v)
 -- A second housing or converter, with one like it elsewhere.
 if v.bellCore186~=nil and (v.bellCore186~=true or not v.bell186) then return false end
 if v.convCore186~=nil and (v.convCore186~=true or not v.conv186) then return false end
 if v.bell186~=nil and (v.bell186~=1 or not boxed(v)) then return false end
 if v.conv186~=nil and (not v.bell186 or not lookup["converter"..tostring(v.conv186)]) then return false end
 if v.proud186~=nil and (v.proud186~=true or not v.conv186) then return false end
 if v.case160~=nil and (not v.bell186 or not int(v.case160,0,B.full("case"))) then return false end
 return true
end
function X.valid(c)
 if c.loose186~=nil then
  if type(c.loose186)~="table" or c.gearbox==0 then return false end
  for k,v in pairs(c.loose186) do if v~=true or not title[k] or not wanted(c,k) then return false end end
 end
 if c.proud186~=nil and (c.proud186~=true or c.converter==0) then return false end
 if c.tool186~=nil and (c.tool186~=true or c.clutch==0 or c.bearing>0) then return false end
 if c.disc186~=nil and (c.disc186~="low" or c.clutch==0) then return false end
 if c.play186~=nil and not int(c.play186,-2,2) then return false end
 local v=c.jack186
 if v~=nil then
  if type(v)~="table" or type(v.model)~="string" or type(v.label)~="string" or not lookup[v.coreSku090 or v.drive240]
   or lookup[v.coreSku090 or v.drive240].k~="gearbox" or not drive186.validItem(v) then return false end
 end
 return true
end
function X.carried(v,sku)
 return v.conv186 and not v.convCore186 and "converter"..v.conv186==sku or v.bell186 and not v.bellCore186 and sku=="bell1" or false
end
-- The housing or converter on a loose automatic becomes a part of its own.
function X.aside(d,c,p)
 if p.k~="bell" and p.k~="converter" then return end
 local kept
 local function mark(v)
  if v and X.carried(v,p.sku) then v[p.k=="bell" and "bellCore186" or "convCore186"],kept=true,true end
 end
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do mark(v) end
 mark(c.jack186)
 return kept
end
function X.split(p,d)
 if p.k~="gearbox" and p.k~="converter" and p.k~="bell" then return end
 local c=state(d)
 local function check(v)
  if v and v.bell186 and (v.drive240==p.sku or X.carried(v,p.sku)) then return "Take the automatic and its bellhousing apart first" end
 end
 for _,v in pairs(d.bay1000 and d.bay1000.items or {}) do local why=check(v);if why then return why end end
 return check(c.jack186) or c.jack186 and c.jack186.drive240==p.sku and "It's still on the transmission jack" or nil
end
-- Fluid ------------------------------------------------------------------
local gear={w=0,m=.35,s=.2,a=.5}
local red={w=0,m=.1,s=.1,a=.35}
local function spill(S,p,sample,much)
 local f=floor()
 if not f or not p or not freight(S.data) or not f.shown095(S) or f.catches(S,nil,p-up*.05) then return end
 f.spill170(S,p,sample,much)
end
-- The slip yoke is the plug of the tail housing.
function X.tail(S,c)
 if c.gearbox==0 then return end
 spill(S,S.underTargets and S.underTargets.shaft,auto(c) and red or gear,auto(c) and .16 or .09)
 S.notice170="The tail of the gearbox drips"
end
-- Taking it out ----------------------------------------------------------
local function threads(n,name,id) if n>0 then return name.."   /   "..B.left(id,n) end end
function X.tied(d,c)
 if not c.crossOff then return "Remove the crossmember first" end
 for _,k in ipairs({"speedo","rod","kick"}) do if wanted(c,k) and not X.off(c,k) then return held[k] end end
 if auto(c) then
  return threads(B.threaded(c,"cooler"),"Cooler lines") or threads(B.threaded(c,"flex"),"Converter to flexplate","flex") or
   threads(B.bellThreaded(d.service),"Bellhousing")
 end
 return threads(B.threaded(c,"shift"),"Shifter") or threads(B.threaded(c,"case"),"Gearbox flange")
end
-- Puts a removed box on the jack. An exchange unit goes back without the
-- converter and bellhousing, which stay with the car's owner.
function X.land(S,c,v,n)
 local converter,bell=c.converter,c.bell
 if n>3 then
  c.converter,c.bell=0,0
  B.setBell(S.data.service,nil,0)
  v.bell186,v.conv186,v.proud186=bell,converter,c.proud186
  for j=1,4 do B.set(v,"case",j,B.level(c,"case",j)) end
  if c.spare["converter"..converter] then v.convCore186,c.spare["converter"..converter]=true,nil end
  if c.spare.bell1 then v.bellCore186,c.spare.bell1=true,nil end
  c.staged.converter,c.staged.bell=converter,bell
  c.proud186=nil
  B.clear(c,"flex")
 end
 for _,id in ipairs({"case","cooler","shift"}) do B.clear(c,id) end
 c.loose186,c.crossOff=nil,nil
 c.jack186=v
 return true,"It slides back onto the jack   /   Roll it out"
end
-- Putting it back --------------------------------------------------------
function X.fits(c,id,v)
 if id>3 then
  if not v or not v.bell186 then return "Its bellhousing goes on first, on the bench" end
  if not v.conv186 then return "The converter goes on first, on the bench" end
  if c.bell>0 or c.converter>0 then return "The old bellhousing is still on the engine" end
  if c.plate==0 then return "The converter bolts to a flexplate" end
  if B.threaded(c,"crank")<6 then return "Run all six flexplate bolts in first" end
  return
 end
 if c.bell==0 then return "Fit the bellhousing" end
 if c.bearing==0 then return "Manual requires the clutch stack" end
 if c.disc186=="low" then return "It stops an inch short   /   The input shaft won't enter the disc" end
end
function X.seat(S,c,n,v)
 if n>3 then
  for _,k in ipairs({v.convCore186 and "converter"..v.conv186,v.bellCore186 and "bell1"}) do
   if k then M.setAside186(S.data,c,lookup[k]);c.owned[k]=true end
  end
  c.converter,c.bell=v.conv186,1
  c.staged.converter,c.staged.bell=c.converter,1
  c.proud186=v.proud186
  B.setBell(S.data.service,nil,0)
  B.open(c,"flex")
  for j=1,4 do B.set(c,"case",j,B.level(v,"case",j)) end
  B.open(c,"cooler")
  c.loose186={speedo=true,rod=true,kick=true}
 else
  B.open(c,"case");B.open(c,"shift")
  c.loose186={speedo=true}
 end
end
-- Something keeps the housing off the block until the converter is home.
function X.gap(d)
 local c=d.business and d.business.car500
 return c and c.proud186 and true or false
end
-- The jack ---------------------------------------------------------------
function X.loaded(c) return c.jack186~=nil end
function X.roll(S,c,u)
 if not c.jack186 then return end
 if u.transJack then u.transJack=nil;return true,"Rolled out   /   E   Lift the gearbox off" end
 if c.gearbox>0 then return false,"There is already a gearbox up there" end
 u.transJack=true
 return true,"Under the car   /   E   Slide the gearbox home"
end
function X.lift(S,c,u)
 if u.transJack then return false,"Roll the jack out first" end
 local v=c.jack186
 if not v then return false,"Nothing on the jack" end
 c.jack186=nil
 sound("metal")
 return shadetree_bay1000.carry340(S,nil,v)
end
-- Leaving the car, the load goes on the floor beside it.
function X.clear(S)
 local c=S.data and freight(S.data) and state(S.data)
 if not c or not c.jack186 or S.grip10 then return end
 local v=c.jack186
 c.jack186=nil
 shadetree_bay1000.carry340(S,nil,v)
 S.grip10=nil
end
-- With a gearbox in the hands: onto the jack, never straight up.
function X.offer(S,c,u,v,eye,f,apply)
 local t=S.underTargets or {}
 local k=shadetree_service.aim(S,eye,f,{transJack=t.transJack,gearbox=t.gearbox},.12)
 if not k and not (S.underSeats and S.underSeats.gearbox and shadetree_service.aim(S,eye,f,{gearbox=S.underSeats.gearbox},.10)) then return end
 local why
 if k~="transJack" then why="Too heavy to hold up there   /   Set it on the transmission jack"
 elseif c.jack186 then why="There is a gearbox on it already"
 elseif u.transJack then why="Roll the jack out first" end
 if why or not apply then return not why or not apply,why or "E   Set it on the jack" end
 c.jack186=v
 S.data.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true
 sound("metal")
 return true,"On the jack   /   Roll it under the car"
end
-- Slides the load home. The ordinary fitting path does the bookkeeping.
function X.slide(S,c,u)
 local v,key=c.jack186,"jack186"
 local p=lookup[v.coreSku090 or v.drive240]
 local why=X.fits(c,p.id,v)
 if why then return false,why end
 c.jack186=nil
 S.data.bay1000.items[key]=v
 S.grip10,u.fromJack186=key,true
 local ok,msg=M.grip240(S,nil,nil,v,true)
 u.fromJack186=nil
 S.grip10=nil
 S.data.bay1000.items[key]=nil
 if not ok then c.jack186=v end
 return ok or false,msg
end
-- Hands and small work under the car ------------------------------------
local function clutched(c) return c.gearbox>0 and not auto(c) and c.bell>0 end
function X.wants(k) return hand[k] or k=="tool186" or k=="fork186" or k=="rodNut186" or k=="load186" end
function X.spec(k) if k=="rodNut186" then return {size="1/2",label="Clutch rod nut",torque=12} end end
function X.use(S,c,u,k,delta)
 if not X.wants(k) then return end
 if u.hand then return false,"Set down the part first" end
 if k=="load186" then return X.lift(S,c,u) end
 if not profile.supported440(u) then return false,"Raise and support the car first" end
 if hand[k] then
  local id=hand[k]
  if not wanted(c,id) then return false,"Fit the transmission first" end
  if delta~=0 then return false,"E   By hand" end
  local off=not X.off(c,id)
  set(c,id,off);drive186.bump(c)
  sound(id=="speedo" and "socket" or "metal")
  return true,title[id]..(off and "   /   Hangs free" or id=="speedo" and "   /   Screwed in" or "   /   Hooked on")
 end
 if k=="tool186" then
  if delta~=0 or c.clutch==0 or c.bearing>0 then return false,"E   By hand" end
  local pinched=c.pressure>0 and B.threaded(c,"clamp")>0
  sound("metal")
  if c.tool186 then
   c.tool186=nil
   if c.pressure==0 or B.threaded(c,"clamp")<3 then c.disc186="low";return true,"Tool out   /   The disc drops" end
   return true,"Tool out"
  end
  if c.disc186=="low" and pinched then return false,"The tool stops short   /   The disc is pinched off center" end
  c.disc186,c.tool186=nil,true
  return true,"Tool through the disc into the crankshaft"
 end
 if not clutched(c) then return false,"Fit the transmission first" end
 if k=="fork186" then
  local n=c.play186 or 0
  sound("hose")
  return true,n<0 and "Fork   /   No free movement at all" or n>0 and "Fork   /   Swings a long way before it meets anything" or "Fork   /   About an inch at the pedal, then firm"
 end
 if delta==0 then return false,"Scroll to turn the nut" end
 local tools=shadetree_tools1000
 if not tools or S.bare10 then return false,"Tab   Choose a wrench" end
 local ok,msg,step=tools.check(S.data,"under",k,delta,1,S.inspect105)
 if ok and step~=0 then
  local n=(c.play186 or 0)+(step>0 and -1 or 1)
  if n<-2 or n>2 then return false,"End of the thread" end
  c.play186=n~=0 and n or nil
  drive186.bump(c)
  S.stroke106={age=0,delta=delta,kind="under",id=k}
  sound("socket")
  return true,step>0 and "Rod longer" or "Rod shorter"
 end
 return ok,msg
end
function X.title(c,k)
 if hand[k] then return title[hand[k]] end
 if k=="gearbox" or k=="load186" then
  local v=c.jack186 and lookup[c.jack186.coreSku090 or c.jack186.drive240]
  local n=c.gearbox>0 and c.gearbox or v and v.id or 0
  return n>3 and "Automatic gearbox" or "Gearbox"
 end
 return ({tool186=c.tool186 and "Alignment tool" or "Clutch disc",fork186="Clutch fork",rodNut186="Clutch rod nut",transJack="Transmission jack"})[k]
end
function X.label(S,c,k)
 local u=S.under
 if k=="load186" then return u.transJack and "Gearbox   /   Roll the jack out first" or "E   Lift the gearbox off the jack" end
 if hand[k] then
  local id=hand[k]
  return title[id].."   /   E   "..(X.off(c,id) and (id=="speedo" and "Screw in" or "Hook on") or id=="speedo" and "Unscrew" or "Unhook")
 end
 if k=="tool186" then return c.tool186 and "Alignment tool   /   E   Pull out" or "Clutch disc   /   E   Push the alignment tool in" end
 if k=="fork186" then return "Clutch fork   /   E   Feel its free movement" end
 if k=="rodNut186" then
  local tools=shadetree_tools1000
  if not tools then return "Tab   Choose a wrench" end
  local fit,advice=tools.feedback111(S,"under",k,1)
  S.contact111=fit
  if S.inspect105 then return tools.inspect("under",k) end
  return "Clutch rod nut   /   "..(fit=="fit" and "Scroll up   Longer   /   Down   Shorter" or advice)
 end
 if k=="transJack" and c.jack186 then return u.transJack and "E   Roll the jack out" or "E   Roll the gearbox under the car" end
 if k=="gearbox" and c.gearbox==0 and c.jack186 and u.transJack==true then
  local p=lookup[c.jack186.coreSku090 or c.jack186.drive240]
  return X.fits(c,p.id,c.jack186) or "E   Slide the gearbox home"
 end
 if k=="gearbox" and c.gearbox>0 and freight(S.data) then
  if c.shaft>0 then return "Gearbox   /   Remove the driveshaft" end
  if u.transJack~=true then return "Gearbox   /   Set the yellow transmission jack" end
  local why=X.tied(S.data,c)
  return why and "Gearbox   /   "..why or "E   Slide the gearbox back onto the jack"
 end
end
-- After a pressure plate bolt has been turned.
function X.clamped(c)
 if B.threaded(c,"clamp")==0 and not c.tool186 and c.clutch>0 then c.disc186="low" end
end
function X.disc(S,c,worn)
 if not freight(S.data) then return end
 c.disc186,c.tool186="low",nil
 -- A thick new lining moves the fork away from where the rod was set.
 if worn<40 then c.play186=1 end
end
-- What the parts ahead of the tail housing do on the road.
local give={[0]=1,.65,.25,0}
local function loose(c,id)
 if not B.fitted(c,id) then return 0 end
 local n,sum=B.groups[id].n,0
 for j=1,n do sum=sum+give[B.level(c,id,j)] end
 return sum/n
end
function X.slack(c,out)
 local play=c.gearbox>0 and not auto(c) and c.play186 or 0
 out.tight,out.play=math.max(0,-play)*.5,math.max(0,play)*.5
 out.noGear=(X.off(c,"rod") or B.fitted(c,"shift") and B.threaded(c,"shift")==0) and 1 or 0
 out.kick=X.off(c,"kick") and 1 or 0
 out.case=math.max(out.case or 0,loose(c,"shift")*.5)
 if out.low<100 then out.leak=out.leak+loose(c,"cooler") end
end
function X.fault(c)
 for _,k in ipairs({"speedo","rod","kick"}) do if wanted(c,k) and X.off(c,k) then return title[k].." hangs free" end end
end
-- The unit on the bench --------------------------------------------------
-- p,q is the box in the rear-facing frame: right, up, rearward.
local seats={{-.118,.084},{.118,.084},{-.118,-.084},{.118,-.084}}
-- Case bolts 1,2 are the lower pair, 3,4 the upper pair.
local function caseSeat(j) local a=seats[j<=2 and j+2 or j-2];return vec3(a[1],a[2],-.287) end
local function converterAt(v) return vec3(0,0,-.527-(v.proud186 and .022 or 0)) end
function X.unit(id,v,p,q,show)
 if not v.bell186 then return end
 show("bell186_"..id,"u5bell1",p+q*vec3(0,0,-.535),q)
 for j=1,4 do
  local out=(3-B.level(v,"case",j))*.005
  show("caseBolt186_"..id..j,"u5driveBolt160",p+q*(caseSeat(j)+vec3(0,0,out)),q)
 end
 if v.conv186 then
  local m="u5pack160"..math.min(3,v.conv186)
  show("conv186_"..id..m,m,p+q*converterAt(v),q)
 end
end
function X.loose(S,id,o,p,q,show)
 if not boxed(o) then return end
 local pose=S.atPose186 and S.atPose186[id]
 if pose then p,q=pose[1],quatFromDir(pose[2]*vec3(0,0,1),pose[2]*vec3(0,-1,0)) end
 X.unit(id,o,p,q,show)
 if pose and id~=S.grip10 then
  S.unit186=S.unit186 or {}
  S.unit186[id]={p,q}
 end
end
local function targets(S,o)
 local t={}
 local want=o and sku(o) and (sku(o)=="bell1" and "bell" or sku(o):match("^converter%d$") and "conv")
 for id,pose in pairs(S.unit186 or {}) do
  local v=S.data.bay1000.items[id]
  if v and id~=S.grip10 and not v.haul390 and boxed(v) then
   local function at(a) return pose[1]+pose[2]*a end
   if o then
    if want=="bell" and not v.bell186 or want=="conv" and v.bell186 and not v.conv186 then t[want.."@"..id]=at(vec3(0,0,-.40)) end
   elseif v.bell186 then
    for j=1,4 do t["caseBolt"..j.."@"..id]=at(caseSeat(j)+vec3(0,0,.014+(3-B.level(v,"case",j))*.005)) end
    if v.conv186 then t["conv@"..id]=at(converterAt(v)-vec3(0,0,.01))
    elseif B.threaded(v,"case")==0 then t["bell@"..id]=at(vec3(0,.13,-.50)) end
   end
  end
 end
 return t
end
function X.bench(S,eye,f,o,cmd,delta)
 if S.lifting or not S.data.bay1000 or not S.unit186 then return end
 local t=targets(S,o)
 if not next(t) then return end
 local key=shadetree_service.aim(S,eye,f,t,o and .15 or .034) or not o and shadetree_service.aim(S,eye,f,(function()
  local big={}
  for k,p in pairs(t) do if not k:match("^case") then big[k]=p end end
  return big end)(),.09)
 if not key then return end
 local what,id=key:match("^([^@]+)@(.+)$")
 local v=S.data.bay1000.items[id]
 local n=boxed(v)
 local function done(msg)
  S.dirtyBench1000,S.wake10=true,true
  sound("metal")
  return true,msg
 end
 if o then
  local p=lookup[sku(o)]
  local why
  if what=="conv" then
   if (n==4 or n==6) and p.id>=3 then why="Drag converter fits the drag automatic only"
   elseif B.threaded(v,"case")<2 then why="The bellhousing is only hanging there" end
  end
  if not cmd then return o.label,why or (what=="bell" and "E   Set the bellhousing on the case" or "E   Slide the converter onto the pump") end
  if cmd~="use" or delta~=0 then return end
  if why then return false,why end
  S.data.bay1000.items[S.grip10]=nil;S.grip10=nil
  if what=="bell" then v.bell186,v.bellCore186=1,o.coreSku090 and true or nil;B.open(v,"case");return done("Bellhousing on   /   Run its bolts in") end
  v.conv186,v.proud186,v.convCore186=p.id,true,o.coreSku090 and true or nil
  return done("It's on the shaft, not all the way in")
 end
 if what=="conv" then
  if not cmd then return "Torque converter",v.proud186 and "E   Turn it and push it in" or "E   Pull it off the pump" end
  if cmd~="use" or delta~=0 then return end
  if v.proud186 then v.proud186=nil;return done("It clunks twice and drops back onto the pump") end
  local part=shadetree_delivery170.driveItem240(lookup["converter"..v.conv186])
  if v.convCore186 then x.core(part,lookup["converter"..v.conv186],0) end
  v.conv186,v.convCore186=nil,nil
  spill(S,S.unit186[id][1],red,.12)
  done()
  return shadetree_bay1000.carry340(S,nil,part)
 end
 if what=="bell" then
  if not cmd then return "Bellhousing","E   Lift off the case" end
  if cmd~="use" or delta~=0 then return end
  local part=shadetree_delivery170.driveItem240(lookup.bell1)
  if v.bellCore186 then x.core(part,lookup.bell1,0) end
  v.bell186,v.bellCore186=nil,nil;B.clear(v,"case")
  done()
  return shadetree_bay1000.carry340(S,nil,part)
 end
 return drive186.turnLoose(S,v,what,"case","Bellhousing to case",cmd,delta)
end
-- Drawing ----------------------------------------------------------------
-- Under the car, before the clutch parts are drawn.
function X.under(S,c,g)
 local place,bolt,t,onCar,aft,forward,right=g.place,g.bolt,g.t,g.onCar,g.aft,g.forward,g.right
 local free=not S.under.hand
 local origin=onCar(0,.38,.064)
 local function part(k,m,down) place(k,m,origin-up*(down and .035 or 0),aft) end
 if c.gearbox>0 then
  part("speedoCable186","speedoCable186",X.off(c,"speedo"))
  if free then t.speedo186=onCar(.075,.250,.050-(X.off(c,"speedo") and .035 or 0)) end
  if auto(c) then
   part("shifter186","shifterAuto186",X.off(c,"rod"));part("kickdown186","kickdown186",X.off(c,"kick"))
   part("coolerLines186","coolerLines186",B.threaded(c,"cooler")==0);part("autoDip186","autoDip186")
   if free then
    t.rod186=onCar(-.125,.40,.02-(X.off(c,"rod") and .035 or 0))
    t.kick186=onCar(-.155,.46,.068-(X.off(c,"kick") and .035 or 0))
   end
   for j,y in ipairs({.560,.420}) do bolt("cooler",j,onCar(.112,y,.020),right,quatFromDir(up,right)) end
   if c.converter>0 and c.bell>0 and freight(S.data) then
    -- The opening under the bell shows one nut at a time. The crank is
    -- turned to the next one that still needs the wrench.
    local n,at=B.groups.flex.n,S.flex186 or 1
    local axis,p=forward,vec3(0,0,0)
    for j=1,n do
     local a=-math.pi*.5+(j-at)*2*math.pi/n
     p=onCar(.126*math.cos(a),.8855,.064+.126*math.sin(a))
     if j==at then bolt("flex",j,p,axis,quatFromDir(up,axis))
     else place("flexBolt"..j,"u5driveBolt160",p,quatFromDir(up,axis)) end
    end
   end
  else
   part("shifter186","shifter186",B.threaded(c,"shift")==0)
   for j,y in ipairs({.275,.215}) do bolt("shift",j,onCar(-.060,y,.064),right*(-1),quatFromDir(up,right*(-1))) end
  end
 end
 if clutched(c) then
  local tip=onCar(-.236,.752,.058)
  place("clutchFork186","clutchFork186",onCar(0,.915,.064),aft)
  place("clutchRod186","clutchRod186",tip,aft)
  if free then t.fork186=tip;t.rodNut186=tip+forward*.10 end
 end
 if c.clutch>0 and c.bearing==0 and c.bell==0 and c.gearbox==0 and freight(S.data) then
  local seat=onCar(0,.877,.064)
  if c.tool186 then place("clutchTool186","clutchTool186",seat,aft) end
  if free then t.tool186=seat-forward*(c.tool186 and .13 or .05) end
 end
end
-- Moves the opening on once a nut is all the way in or out.
function X.advance(S,c,j)
 local level=B.level(c,"flex",j)
 if level~=0 and level~=3 then return end
 local n=B.groups.flex.n
 for step=1,n-1 do
  local other=(j+step-1)%n+1
  if B.level(c,"flex",other)~=level then S.flex186=other;return end
 end
end
-- How a gearbox rests on the jack: its lowest point below its own origin, and
-- how far behind the origin its weight sits. An automatic stands on its pan,
-- with the converter and housing pulling the weight forward.
local plate=-.011
local function rest(n,unit)
 if n<4 then return .162,-.110 end
 return .205,unit and -.140 or -.085
end
-- Where the gearbox stands in the car, and pulled back clear of the clutch.
local home,back={.38,.064},{.14,.034}
-- The jack's saddle under it.
function X.saddle(c,onCar)
 local v=c.gearbox==0 and c.jack186
 local n=v and lookup[v.coreSku090 or v.drive240].id or c.gearbox
 local under,weight=rest(n,not v or v.bell186)
 local at=v and back or home
 return onCar(0,at[1]-weight,at[2]-under-plate)
end
-- The load on the saddle, level and front forward, under the car or parked.
function X.jackLoad(S,c,g,saddle)
 local v=c.jack186
 if not v then return end
 local place,t,aft=g.place,g.t,g.aft
 local spec=lookup[v.coreSku090 or v.drive240]
 local under,weight=rest(spec.id,v.bell186)
 local p=saddle+up*(plate+under)+g.forward*weight
 place("load186",spec.mesh,p,aft)
 X.unit("load",v,p,aft,place)
 if not S.under.hand and not g.inPlace then t.load186=p-aft*vec3(0,.05,0) end
 S.underSeats.gearbox=S.underSeats.gearbox or g.onCar(0,.38,.064)
end
return X
end
