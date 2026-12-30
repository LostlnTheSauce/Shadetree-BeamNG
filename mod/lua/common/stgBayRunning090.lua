-- Physical service corners. No order, price or scripted repair cursor here.
-- Absent keys are the original installation, false is an empty seat, and
-- refitting moves the actual garage item (including its wear) into the seat.
local M={}
local function load(name)
 if extensions then return require(name) end
 return dofile("mod/lua/common/"..name..".lua")
end
local friction=load("stgFriction090")
local diag=load("shadetreeChassis370")
local profile=load("shadetreeBarstow240")
local wear=load("stgServiceWear513")
local showroom=extensions and require("shadetreeShowroom440")
local stock
local function freight() stock=stock or load("stgFreight090");return stock end
local sides={"FL","FR","RL","RR"}
local corner={FL=1,FR=2,RL=3,RR=4}
local kinds={brake=true,shock=true,play=true,roll=true,damp=true}
local front={disc=true,pad=true,hub=true,shock=true,caliper=true,hose=true,tie=true}
local rear={drum=true,shoe=true,rearShock=true}
local names={disc="Rotor",pad="Pads",hub="Hub and bearing",shock="Damper",rearShock="Damper",drum="Drum",shoe="Shoes",caliper="Caliper",hose="Flex line",tie="Tie rod",wheel="Wheel",cap="Hubcap"}
local bolts={union=1,lug=5,caliper=2,hub=1,shock=2,rearShock=2,tie=2}
local full={union="3",lug="33333",caliper="33",shock="33",rearShock="33",hub="3",tie="33"}
local empty={union="0",lug="00000",caliper="00",shock="00",rearShock="00",hub="0",tie="00"}
local function sideOf(k) return k and k:sub(-2) end
function M.handles(k) return type(k)=="string" and corner[sideOf(k)]~=nil and kinds[k:sub(1,-3)]==true end
local function at(j,s) return j and j.running090 and j.running090[s] end
local function fitted(c,k) return not c or c.parts[k]~=false end
local function digits(c,k) return c and c.turn[k] or full[k] end
local function bad(j,id)
 for _,r in ipairs(j.faults or {}) do if r.id==id then return not r.done end end
 return false
end
local function origin(i,k,fault)
 local s=sides[i]
 local id=({shoe="brake",drum="brake",pad="brake",disc="brake",hub="play",caliper="roll",shock="shock",rearShock="shock"})[k]
 return (id and fault(id..s) or k=="shock" and fault("damp"..s)) and 90 or 14
end
local function init(j,i,faulty)
 local c={parts={},turn={},wear={},adjust=2,retained=true}
 for k in pairs(i<=2 and front or rear) do
  c.wear[k]=origin(i,k,function(id)
    return faulty(id) and not (j.state and j.state[id] and j.state[id].step==3)
  end)
 end
 return c
end
local function current(c,k)
 local v=c.parts[k]
 if v==false then return 100 end
 return v and freight().wear(v) or c.wear[k]
end
function M.values(j,id)
 if not M.handles(id) then return end
 local s=sideOf(id)
 local c=at(j,s)
 if not c then return end
 local f=corner[s]<=2
 local kind=id:sub(1,-3)
 if kind=="brake" then return current(c,f and "pad" or "shoe"),current(c,f and "disc" or "drum") end
 if f and kind=="play" then return current(c,"hub") end
 if f and kind=="roll" then return current(c,"caliper"),current(c,"pad") end
 return current(c,f and "shock" or "rearShock")
end
function M.fixed(j,id)
 local w,other=M.values(j,id)
 if w==nil then return end
 return w<65 and (not id:match("^brake") or other<65)
end
-- What each corner still does under braking. -1 for a corner with no wheel.
function M.road120(j,faulty)
 local out,leak={},false
 for i,s in ipairs(sides) do
  local c=at(j,s)
  local n=1
  local list=i<=2 and {"disc","pad","caliper","hose"} or {"drum","shoe"}
  local gone=c and (c.hang or c.lineOff or c.open or digits(c,"union")~="3")
  for _,k in ipairs(list) do if c and not fitted(c,k) then gone=true end end
  local function worn(id)
   local a,b=M.values(j,id..s)
   if a==nil then return faulty(id..s) end
   return a>=65 or id=="brake" and (b or 0)>=65
  end
  if gone then
   n=0
   if c.open or c.lineOff or i<=2 and (not fitted(c,"hose") or not fitted(c,"caliper")) or digits(c,"union")~="3" then leak=true end
  elseif i<=2 and worn("roll") then n=.38
  elseif worn("brake") then n=.55 end
  if c and c.bleed then n=n*.4 end
  if c and (c.wheelOff or digits(c,"lug")==empty.lug) then n=-1 end
  out[i]=n
 end
 -- An open line drops the pedal for every corner.
 if leak then for i=1,4 do if out[i]>0 then out[i]=out[i]*.35 end end end
 return out
end
function M.allowance(j,id,bookPrice)
 local side=sideOf(id)
 local c=at(j,side)
 if not c then return 1 end
 local function credit(k)
  local v=c.parts[k]
  local receipt=v and v.part090.invoice090
  if not receipt then return 0 end
  if v.part090.owner and not (k=="hub" and v.part090.pressed) then return 0 end
  return receipt*(100-current(c,k))/100
 end
 local total
 if id:match("^brake") then
  total=corner[side]<=2 and credit("disc")+credit("pad") or credit("drum")+credit("shoe")
 elseif id:match("^play") then total=credit("hub")
 elseif id:match("^roll") then total=credit("caliper")
 else total=credit(corner[side]<=2 and "shock" or "rearShock") end
 return math.min(1,total/math.max(1,bookPrice or 1))
end
local function inside(c,i)
 for k in pairs(i<=2 and front or rear) do
  if not fitted(c,k) then return names[k].." missing" end
  if full[k] and digits(c,k)~=full[k] then return names[k].." hardware loose" end
  if c.wear[k]<65 and current(c,k)>=65 then return names[k].." failed inspection" end
 end
 if c.hang then return "Caliper still hanging" end
 if c.lineOff or digits(c,"union")~="3" then return "Hose disconnected" end
 if c.bleed or c.open then return "Check pedal pressure" end
 return friction.problem(c,i>2)
end
local function reason(c,i)
 if c.wheelOff then return "Wheel off" end
 if digits(c,"lug")~=full.lug then return "Loose wheel nuts" end
 if c.capOff then return "Hubcap off" end
 return inside(c,i)
end
function M.closed(j)
 for i,s in ipairs(sides) do
  local c=at(j,s)
  local why=c and reason(c,i)
  if why then return false,s.."   /   "..why end
 end
 return true
end
local function validPart(v,k,i)
 if v==false then return true end
 local p=type(v)=="table" and v.part090
 return p and p.kind==k and p.corner==i and type(p.wear)=="number" and p.wear>=0 and p.wear<=100 and type(p.serial)=="string"
end
function M.valid(j)
 if j.running090==nil then return true end
 if type(j.running090)~="table" then return false end
 local seen={}
 for s,c in pairs(j.running090) do
  local i=corner[s]
  if not i or type(c)~="table" or type(c.parts)~="table" or type(c.turn)~="table" or type(c.wear)~="table" then return false end
  local allowed=i<=2 and front or rear
  for k,v in pairs(c.parts) do
   if not allowed[k] or not validPart(v,k,i) then return false end
   if v then
    local p=v.part090
    if not freight().validPart(v,seen) or p.owner and p.owner~=j.n then return false end
   end
  end
  for k in pairs(allowed) do
   local w=c.wear[k]
   if type(w)~="number" or w<0 or w>100 then return false end
  end
  for k,d in pairs(c.turn) do
   if not bolts[k] or k~="lug" and not (allowed[k] or i<=2 and k=="union") or type(d)~="string" or #d~=bolts[k] or d:find("[^0-3]") then return false end
  end
  if c.wheelOff and (not c.capOff or digits(c,"lug")~=empty.lug) then return false end
  if not friction.valid(c,i>2,fitted(c,i<=2 and "pad" or "shoe")) or c.friction and not c.wheelOff then return false end
  if c.bubbles and (not c.open or c.bubbles~=1 and c.bubbles~=2) then return false end
  if c.lineOff and digits(c,"union")~="0" then return false end
  for _,k in ipairs({"wheelOff","capOff","hang","lineOff","open","bleed"}) do
   if c[k]~=nil and type(c[k])~="boolean" then return false end
  end
 end
 return true
end
function M.finish(d,j)
 -- Ticket-owned loose parts are returned with the car by shared freight.
 for id,v in pairs(d.bay1000 and d.bay1000.items or {}) do
  if v.trim090 and v.trim090.owner==j.n then d.bay1000.items[id]=nil end
 end
end

local function wheel(i)
 local tire=profile.rim500(i,1).options[1]
 return i%2==1 and tire.service or tire.rightService or tire.service
end
local function carried(S) return S.grip10 and S.data.bay1000.items[S.grip10] end
local function consume(S)
 S.data.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true;S.wake10=true
end
local function trim(S,i,kind,ticket)
 if S.grip10 then return false,"Set the held item down" end
 local B=shadetree_bay1000
 local v=B.item120(kind=="cap" and "hubcap090" or wheel(i),(ticket and "Bay 2" or "Project").."   /   "..sides[i].." "..names[kind])
 v.trim090={owner=ticket,corner=i,kind=kind}
 if kind=="wheel" then v.material="rubber" end
 local ok,msg=B.carry340(S,nil,v,i)
 if not ok then return false,msg end
 if ticket and shadetree_coach600 and shadetree_coach600.parkingPoint then
  local p=shadetree_coach600.parkingPoint(S.loft130,"bayCar")
  v.x,v.y,v.z=p.x+(i%2==1 and -1.42 or 1.42),p.y+(i<=2 and 1.45 or -1.45)+(kind=="cap" and .63 or 0),0
  v.rx,v.ry,v.rz=v.x,v.y,0
 end
 return true,v.label.."   /   E   Set down"
end
local function supported(S,i)
 local jack=shadetree_chassis and shadetree_chassis.jack350
 return jack and jack.customerSupported and jack.customerSupported(S,i)
end
local function threaded(h)
 return h and h.bolt and (h.bolt=="lug" and "lug"..h.i.."_"..h.n or h.bolt..h.i)
end
local function turn(S,j,c,h,delta,tool)
 local id=threaded(h)
 if delta==0 or not tool or S.bare10 then return false,"Tab   Wrench   /   Scroll to turn" end
 local row=digits(c,h.bolt)
 local level=tonumber(row:sub(h.n,h.n))
 local ok,msg,n=shadetree_tools1000.check(S.data,"under",id,delta,level,S.inspect105,"bay090_"..j.n.."_"..id.."_"..h.n)
 if not ok then return false,msg end
 if n~=0 then
  c.turn[h.bolt]=row:sub(1,h.n-1)..(level+n)..row:sub(h.n+1)
 end
 S.stroke106={age=0,delta=delta>0 and 1 or -1,kind="under",id=id}
 return true,msg
end
local function remaining(c,k)
 local turns=digits(c,k)
 if not turns then return end
 local _,count=turns:gsub("[123]","")
 if count==0 then return end
 local noun=k=="caliper" and "guide" or k=="hub" and "spindle nut" or k=="tie" and "nut" or "bolt"
 return count.." "..noun..(count>1 and "s" or "").." still threaded"
end
local function hint(c,h,inspect)
 if h.bolt then
  local n=tonumber(digits(c,h.bolt):sub(h.n,h.n))
  local spec=shadetree_tools1000.spec("under",threaded(h))
  if inspect then return spec.label.."   /   "..spec.size.."   /   "..n.."/3" end
  return spec.label.."   "..n.."/3   /   "..(n==3 and "Scroll down" or n==0 and "Scroll up" or "Scroll to turn")
 end
 local k=h.kind
 if k=="wheel" then
  if not c or not c.capOff then return "K   Pop off hubcap   /   Test at tire" end
  if digits(c,"lug")==empty.lug then return "K   Take wheel off" end
  return "Aim at each lug   /   K at tire to test"
 end
 if k=="springs" or k=="cup" or k=="adjust" or (k=="pad" or k=="shoe") and fitted(c,k) then return friction.hint(c,k,h.n) end
 if k=="bleed" then
  if inspect then return "Bleeder   /   3/8   /   "..(c.open and "Open" or "Closed") end
  if c.open then return c.bleed and "K   Pump pedal   /   Scroll up to close" or "Clear fluid   /   Scroll up to close" end
  return "Bleeder   /   Scroll down to open"
 end
 if bolts[k] and fitted(c,k) then
  local left=remaining(c,k)
  if left then return names[k].."   /   "..left.."   /   Scroll on hardware" end
 end
 if k=="caliper" and fitted(c,k) then
  if not c.hang then return "K   Hang caliper on hook" end
  if not c.lineOff and (not fitted(c,"pad") or c.friction) then return "Seat both pads before refitting" end
  return c.lineOff and "K   Lift off hook" or "K   Fit caliper   /   Hose attached"
 end
 if names[k] then return fitted(c,k) and "K   Take "..names[k] or "Bring "..names[k] end
end
function M.bolt119(job,k,S)
 local h=S and S.hitRunning090
 if not h or h.key~=k then return end
 if h.kind=="bleed" then
  local c=at(job,sideOf(k))
  if c.open then return "under","bleed"..h.i,0,nil,c.bleed and "K   Pump pedal   /   Scroll up to close" end
  return "under","bleed"..h.i,3,nil,"Scroll down to open"
 end
 if not h.bolt then return end
 local id=threaded(h)
 local n=tonumber(digits(at(job,sideOf(k)),h.bolt):sub(h.n,h.n))
 return "under",id,n,"bay090_"..tostring(job.ticket).."_"..id.."_"..h.n
end
local labels142={bleed="Bleeder",union="Hose union",springs="Return springs",cup="Hold-down cup",adjust="Adjuster"}
function M.caption142(h)
 if not h then return end
 return profile.suspension142(h.kind,h.i,h.n)
end
function M.prompt(job,k,S)
 local h=S and S.hitRunning090
 if not h or h.key~=k then return end
 local c=at(job,sideOf(k))
 local label=M.caption142(h)
 if not label and c and c.wheelOff then
  local part=names[h.kind] or labels142[h.kind]
  if part then label=sides[h.i].."   /   "..part end
 end
 return hint(c,h,S.inspect105),label
end
local function replace(S,c,i,k,v)
 if v then
  if fitted(c,k) then return false,names[k].." already fitted" end
  local ok,item=freight().install(S,k,i)
  if not ok then return false,item end
  c.parts[k]=item
  return true,names[k].." seated"
 end
 if not fitted(c,k) then return false,"Bring "..names[k] end
 if bolts[k] and digits(c,k)~=empty[k] then return false,names[k].."   /   "..remaining(c,k) end
 local ok,item=freight().take(S,k,i,current(c,k),c.parts[k])
 if not ok then return false,item end
 c.parts[k]=false
 return true,names[k].."   /   E   Set down"
end
local function work(S,j,c,h,delta,tool)
 local i,k=h.i,h.kind
 local v=carried(S)
 local held=v and v.trim090
 if v and held and (held.owner~=j.n or held.corner~=i) then return false,"Return this part to its own wheel" end
 if h.bolt then
  if h.bolt=="lug" and (not c.capOff or c.wheelOff) then return false,"Expose wheel nuts first" end
  if h.bolt~="lug" and (not c.wheelOff or not fitted(c,h.bolt)) then return false,"Expose mount first" end
  if h.bolt=="union" then
   if not fitted(c,"hose") or not fitted(c,"caliper") then return false,"Fit the hose and caliper" end
   if c.open then return false,"Close bleeder" end
   local ok,msg=turn(S,j,c,h,delta,tool)
   if not ok then return false,msg end
   local stage=digits(c,"union")
   if stage~="3" then c.bleed=true end
   if stage=="0" then c.lineOff=true;return true,"Line open   /   Air in circuit" end
   c.lineOff=nil
   return true,msg
  end
  return turn(S,j,c,h,delta,tool)
 end
 if k=="wheel" then
  if delta~=0 then return false,hint(c,h) end
  if v then
   if not held then return false,"Bring the matching customer wheel or cap" end
   if held.kind=="cap" then
    if c.wheelOff or not c.capOff or digits(c,"lug")~=full.lug then return false,"Seat the wheel and tighten the nuts first" end
    c.capOff=nil;consume(S)
    return true,"Hubcap clipped in"
   end
   if not c.wheelOff then return false,"Wheel still fitted" end
   if i<=2 and (not fitted(c,"hub") or not fitted(c,"disc")) or i>2 and not fitted(c,"drum") then return false,"Wheel mounting face missing" end
   local problem=inside(c,i)
   if problem then return false,problem end
   c.wheelOff=nil;consume(S)
   return true,"Wheel seated   /   Tighten in a star pattern"
  end
  if not c.capOff then
   local ok,msg=trim(S,i,"cap",j.n)
   if ok then c.capOff=true end
   return ok,msg
  end
  if c.wheelOff then return false,"Bring the customer's wheel" end
  if digits(c,"lug")~=empty.lug then return false,"Finish loosening all five nuts" end
  if not supported(S,i) then return false,"Lift this corner until the tire clears" end
  local ok,msg=trim(S,i,"wheel",j.n)
  if ok then c.wheelOff=true end
  return ok,msg
 end
 if not c.wheelOff then return false,"Wheel still fitted" end
 if v and not (i<=2 and front[k] or i>2 and rear[k]) then return false,"Check the axle" end
 if k=="springs" or k=="cup" or k=="adjust" then
  if fitted(c,"drum") or not fitted(c,"shoe") then return false,"Expose shoes first" end
  return friction.act(c,k,h.n,delta)
 end
 if k=="bleed" then
  if c.lineOff or digits(c,"union")~="3" then return false,"Tighten hose union" end
  if delta~=0 then
   local fit,why=shadetree_tools1000.feedback111(S,"under","bleed"..i)
   if fit~="fit" then return false,why end
   if delta<0 then
    if c.open then return false,"Bleeder already open" end
    c.open=true;c.bleed=true;return true,"Bleeder open"
   end
   if not c.open then return false,"Bleeder closed" end
   c.open=nil;c.bubbles=nil
   return true,c.bleed and "Still air in circuit" or "Bleeder closed   /   Pedal firm"
  end
  if not (c.open and c.bleed) then return false,hint(c,h) end
  if c.bubbles==2 then c.bleed=nil;c.bubbles=nil;return true,"Clear fluid" end
  c.bubbles=(c.bubbles or 0)+1
  return true,c.bubbles==1 and "Air surges through the tube" or "One bubble left in the hose"
 end
 if delta~=0 then return false,hint(c,h) end
 if k=="shoe" and fitted(c,"drum") then return false,"Remove drum first" end
 if k=="drum" and v then
  if not fitted(c,"shoe") then return false,"Seat shoes first" end
  local why=friction.problem(c,true)
  if why then return false,why end
 end
 if k=="caliper" then
  if v then
   if not c.lineOff then return false,"Hose still connected" end
   local ok,msg=replace(S,c,i,k,v)
   if ok then c.hang=true end
   return ok,msg
  end
  if not fitted(c,k) then return false,"Bring caliper" end
  if digits(c,k)~=empty[k] then return false,"Caliper   /   "..remaining(c,k) end
  if c.hang and c.lineOff then return replace(S,c,i,k) end
  if c.hang and not fitted(c,"disc") then return false,"Rotor off" end
  if c.hang and (not fitted(c,"pad") or c.friction) then return false,"Seat pads first" end
  c.hang=not c.hang
  return true,c.hang and "Caliper on hook   /   Hose attached" or "Caliper seated"
 end
 if k=="hose" and not c.lineOff then return false,"Release hose union" end
 if k=="pad" or k=="disc" then
  if not c.hang and fitted(c,"caliper") then return false,"Caliper over disc" end
  if k=="disc" and fitted(c,"pad") then return false,"Pads straddle the rotor" end
  if k=="pad" and v and not fitted(c,"disc") then return false,"Seat rotor first" end
 end
 if k=="hub" and fitted(c,"disc") then return false,"Rotor over hub" end
 if k=="disc" and v and not fitted(c,"hub") then return false,"Hub missing" end
 if k=="disc" and v and digits(c,"hub")~=full.hub then return false,"Tighten the spindle nut first" end
 -- Friction is sold and carried as a matched pair. Keep the loose member
 -- beside its seat until its mate is released, so one click never does both.
 local pair=k=="pad" or k=="shoe"
 if pair and not v and fitted(c,k) then
  local ok,msg=friction.act(c,k,h.n,delta)
  if ok~=nil then return ok,msg end
 end
 local ok,msg=replace(S,c,i,k,v)
 if ok and pair then
  friction.transfer(c,k,v and (h.n or 1) or nil)
  if v then return true,"One seated   /   Fit the other" end
 end
 return ok,msg
end
-- A tire check never reveals dimensions. With the wheel off, follow
-- the friction edge and feel for a step on the swept face instead.
-- What a brake check says when the linings are out of sight or not there.
local blind={["Drum covers the linings"]=true,["Empty pad seats"]=true,["Empty shoe seats"]=true,["Wheel loose on the studs"]=true}
function M.blind152(text) return blind[text]==true end
function M.check141(j,id,w,m)
 local i=corner[sideOf(id)]
 local c=at(j,sideOf(id))
 if c and c.wheelOff then
  local front=i<=2
  local friction=front and "pad" or "shoe"
  if not front and fitted(c,"drum") then return "Drum covers the linings" end
  if not fitted(c,friction) then return front and "Empty pad seats" or "Empty shoe seats" end
  local edge=w>=65 and "Only a sliver left" or w>=35 and "Worn partway down" or "Plenty of lining"
  if not front or not fitted(c,"disc") then return edge end
  return edge.."   /   "..(m>=65 and "A nail catches the rotor lip" or m>=35 and "Fine grooves" or "Smooth rotor face")
 end
 if c and digits(c,"lug")~=full.lug then return "Wheel loose on the studs" end
 if w>=65 or m>=65 then return w>=65 and "Harsh scrape as the brake bites" or "A rasp once per turn" end
 return "Even bite   /   No scraping"
end
function M.testHint141(job,id)
 local c=at(job,sideOf(id))
 if c and c.wheelOff then
  if corner[sideOf(id)]<=2 then return "K   Feel rotor lip   /   Gauge at pad edge" end
  return fitted(c,"drum") and "Lift drum to expose shoes" or "K   Check lining   /   Gauge at shoe edge"
 end
 return job.recheck==id and "K   Verify brake bite" or "K   Check brake bite"
end
function M.action(d,S,j,k,delta,tool,faulty)
 local h=S and S.hitRunning090
 if not h or h.key~=k or not M.handles(k) then return end
 S.hitRunning090=nil
 local s=sideOf(k)
 if corner[s]~=h.i then return false,"Aim at this corner" end
 local c=at(j,s) or init(j,h.i,faulty)
 local ok,msg=work(S,j,c,h,delta,tool)
 if ok then
  j.running090=j.running090 or {}
  j.running090[s]=c
 end
 return ok,msg
end
-- Live hub anchors are shared by render and selection. Mask only native
-- corners under service and restore their prior alpha when closed.
local function restore(S,car)
 local m=S.maskRunning090
 if m and car and car:getID()==m.id then
  for k,a in pairs(m.alpha) do car:setMeshAlpha(a,k,false) end
 end
 S.maskRunning090=nil
end
local function mask(S,car,job)
 if not (job and job.physical090 and car and core_vehicle_manager) then return restore(S,car) end
 local open,signature={},0
 for i,s in ipairs(sides) do
  local c=at(job,s)
  if c and c.capOff then open[i]=c;signature=signature+(c.wheelOff and 2 or 1)*3^i
  elseif diag.comparison1500(S,i,c) then open[i]={};signature=signature+3^i end
 end
 local old=S.maskRunning090
 if signature==0 then return restore(S,car) end
 local cfg=core_vehicle_manager.getVehicleData(car:getID())
 local data=cfg and cfg.vdata
 if old and old.id==car:getID() and old.signature==signature and old.source==data then return end
 restore(S,car)
 if not data or not data.flexbodies then return end
 local m={id=car:getID(),signature=signature,source=data,alpha={}}
 for _,fb in pairs(data.flexbodies) do
  local name=fb.mesh
  local mesh=fb.originalMesh or name and name:gsub("D+$","")
  local i=mesh and profile.corner(fb,data.nodes)
  local wheelMesh=mesh and (profile.mesh500[mesh] or mesh:match("^wheel_") or mesh:match("^steelwheel_") or mesh:match("^tire_") or mesh:match("hubcap"))
  local running=mesh and (mesh:match("brake") or mesh:match("drum") or mesh:match("caliper") or mesh:match("rotor"))
  local paired=mesh and ((mesh=="barstow_shock_F" or mesh=="barstow_tierod_F") and 1 or mesh=="barstow_shock_R" and 3)
  if name and (open[i] and (wheelMesh or running)
   or paired and (open[paired] and open[paired].wheelOff or open[paired+1] and open[paired+1].wheelOff)) then
   local a=car:getMeshAlpha(name)
   if type(a)=="number" and a>0 then m.alpha[name]=a;car:setMeshAlpha(0,name,false) end
  end
 end
 S.maskRunning090=m
end
-- Import only the stock meshes we can split by side in the game's VFS.
-- The native spindle includes the knuckle, which must stay when a wheel
-- is removed. Each damper and steering end keeps its real mounting eyes.
local function suspension(i,k)
 if showroom then return shadetree_running600.frontShape090(k,i) end
end
local function attach(S,spawn,move,car,hubs,q,t,now,i,c)
 local h=hubs[i]
 local motion=S.maskRunning090 and diag.comparison1500(S,i,c)
 if motion then h=h+q*vec3(0,0,diag.travel1500(motion)) end
 local j=S.job
 local left=i%2==1
 local axis=q*vec3(left and -1 or 1,0,0)
 local rot=left and q*quatFromEuler(0,0,math.pi) or q
 local s=sides[i]
 local key=(j.axle370 and i<=2 and "roll" or "brake")..s
 local function point(x,y,z) return h+axis*x+q*vec3(0,y,z) end
 local function place(id,m,p,r)
  local k="bay090_"..s.."_"..id.."_"..m
  if not S.objects[k] then spawn(k,m) end
  move(k,p,r or rot)
  now[k]=true
 end
 local function target(kind,p,r,b,n)
  local hit={key=key,kind=kind,p=p,r=r,i=i,bolt=b,n=n}
  local targets=S.targetsRunning090
  targets[#targets+1]=hit
  return hit
 end
 local function condition(k)
  if c then return current(c,k) end
  return origin(i,k,function(id) return bad(j,id) end)
 end
 local function part(k,p,mesh,r)
  if not fitted(c,k) then return end
  local m,detail=wear.variant(mesh or left and k=="caliper" and "r80caliperL1" or "r6"..k.."1",condition(k))
  place(k,m,p,r)
  local bench=shadetree_running600 and shadetree_running600.bench080
  local trim=bench and bench.detail(m)
  if trim then place("trim"..k,trim,p,r) end
  if detail then place("wear"..k,detail,p,r) end
 end
 local function stud(kind,n,x,y,z,model,dir)
  local stage=tonumber(digits(c,kind):sub(n,n))
  local d=dir=="down" and vec3(0,0,-1) or dir=="up" and vec3(0,0,1)
  local offset=d or (dir=="-x" and axis*(-1) or axis)
  local tilt=d and quatFromEuler(0,-d.z*math.pi*.5,0)*q or dir=="-x" and quatFromEuler(0,0,math.pi)*rot or rot
  local p=point(x,y,z)+offset*(.006*(3-stage))
  if kind=="caliper" then
   model="gear1500Guide"
   tilt=quatFromEuler((3-stage)*math.pi/3,0,0)*tilt
  end
  place(kind..n,model or "r6160Stud",p,tilt)
  local pick=target(kind,p+offset*.008,.022,kind,n)
  return pick.p
 end
 local frontWheel=i<=2
 local web=frontWheel and .061 or .044
 local axle=frontWheel and 1 or 3
 local a,b=at(j,sides[axle]),at(j,sides[axle+1])
 if a and a.wheelOff or b and b.wheelOff then
  local function mount(k)
   local mesh,offset,hardware=suspension(i,k)
   local base=profile.at[k]
   if mesh then part(k,h+q*offset,mesh,q)
   else part(k,point(unpack(base))) end
   if not c or not c.wheelOff then return end
   local ends={}
   if fitted(c,k) then
    for n,seat in ipairs(mesh and hardware or profile.seats[k]) do
     local x,y,z=unpack(seat)
     if not mesh then x,y,z=x+base[1],y+base[2],z+base[3] end
     ends[n]=stud(k,n,x,y,z,nil,seat[4])
    end
   end
   local grip=mesh and hardware.grip or profile.handles[k]
   local body=target(k,point(unpack(grip)),k=="tie" and .035 or .044)
   body.a,body.b=ends[1],ends[2]
   body.empty=not ends[1]
  end
  mount(frontWheel and "shock" or "rearShock")
  if frontWheel then
   part("hub",point(web-.037,0,0))
   mount("tie")
  end
 end
 local face=point(.091,0,0)
 S.facesRunning090[i]=face
 if not j.axle370 and (not c or not c.wheelOff) then S.tires141[i]=axis end
 if c and c.wheelOff and fitted(c,frontWheel and "pad" or "shoe") and (frontWheel or not fitted(c,"drum")) then
  -- Touch the pad beside the bridge, clear of the upper slide bolt.
  local x,y,z=friction.edge1500(i,c)
  S.edges141[i]={axis=axis,point=point(web+x,y,z)}
 end
 local open=c and c.wheelOff
 t[key]=open and point(.028,0,-.11) or point(.091,-.244,0)
 S.corners142[i]={axis=axis,face=point(.025,0,0),key=key,open=open,
   cover=open and fitted(c,frontWheel and "disc" or "drum")}
 if not c or not c.wheelOff then
  target("wheel",face,.116)
  local capped=not c or not c.capOff
  if capped and not motion then return end
  local m=wheel(i)
  if showroom then m=showroom.customerWheel(m,j.paint141) end
  local rim=quatFromEuler(0,(left and 1 or -1)*math.pi*.5,0)*q
  local tilt
  if motion then
   local spin,rock=diag.rotation(motion)
   tilt=quatFromEuler(0,0,rock)*q
   rim=quatFromEuler(0,0,spin)*quatFromEuler(0,(left and 1 or -1)*math.pi*.5,0)*tilt
  end
  place("wheel",m,h,rim)
  if capped then
   place("hubcap",wear.level1("hubcap090"),h+tilt*vec3(left and -.088 or .088,0,0),rim)
   return
  end
  local seats=showroom and showroom.seats(m)
  for n=1,5 do
   local radians=(n-1)*math.pi*.4
   local v=tonumber(digits(c,"lug"):sub(n,n))
   local seat=seats and seats[n]
   local p=seat and h+rim*vec3(seat.x,seat.y,seat.z) or point(profile.wheelFace,.057*math.sin(radians),.057*math.cos(radians))
   if v>0 then p=p+axis*((3-v)*.004) end
   place("nut"..n,v>0 and "u5lug" or "u5stud160",p,rim)
   target("lug",p+axis*(v>0 and .011 or -.003),.024,"lug",n)
  end
  return
 end
 if frontWheel then
  part("disc",point(web-.036,0,0))
  local y,z=c.hang and -.188 or -.115,c.hang and .121 or .019
  local body=point(web-.031,y,z)
  part("caliper",body)
  if c.hang and fitted(c,"caliper") then place("hook",left and "gear1500HookL" or "gear1500HookR",body) end
  if fitted(c,"pad") then
   friction.pads(c,point,place,(c.hang or not fitted(c,"caliper")) and target,web-.031,condition("pad"))
  end
  local hose=point(web-.058,c.lineOff and -.184 or y-.012,c.lineOff and .18 or z+.039)
  part("hose",hose,left and "r6hose1L" or "r6hose1")
  target("hose",hose+axis*(-.074),.031)
  target("caliper",point(web+.002,y,z),.046)
  if fitted(c,"caliper") then
   local pull=(3-tonumber(digits(c,"union")))*.006
   local union=point(web-.038+pull,y-.012,z+.041)
   place("union","r6160Small",union)
   target("union",union,.016,"union",1)
   local nipple=point(web-.016,y,z+.073+(c.open and .006 or 0))
   place("bleed","r6bleed",nipple)
   if c.open then place("bleedKit","r80bleed"..(c.bleed and (c.bubbles or 0) or 3),nipple) end
   target("bleed",nipple+q*vec3(0,0,.015),.017)
   if not c.hang then
    stud("caliper",1,web+.022,left and -.106 or -.124,.064)
    stud("caliper",2,web+.022,left and -.106 or -.124,-.026)
   end
  end
  target("disc",point(web-.026,.08,.046),.062).empty=not fitted(c,"disc")
  if not fitted(c,"disc") then
   if fitted(c,"hub") then stud("hub",1,web-.007,0,0,"r6160Castle") end
   target("hub",point(web-.013,.041,0),.038)
  end
 else
  place("rearHub","r6rearHub1",point(web-.046,0,0))
  place("cylinder","r6cylinder1",point(web-.048,0,.079))
  if fitted(c,"drum") then
   part("drum",point(web-.024,0,0))
   target("drum",point(web-.011,0,0),.142)
  else
   friction.rear(c,point,place,target,web-.048,left and -1 or 1,rot,fitted(c,"shoe") and condition("shoe"))
  end
 end
end
function M.project(S,spawn,move,car,hubs,q,t)
 local now={}
 S.targetsRunning090=nil
 S.facesRunning090,S.tires141,S.edges141,S.corners142={},{},{},{}
 mask(S,car,hubs and #hubs==4 and S.job or nil)
 if S.job and S.job.physical090 and hubs and #hubs==4 and car then
  S.targetsRunning090={}
  for i,s in ipairs(sides) do attach(S,spawn,move,car,hubs,q,t,now,i,at(S.job,s)) end
 end
 for key in pairs(S.hardwareRunning090 or {}) do
  if not now[key] and S.objects[key] then move(key,S.centre-vec3(0,0,36),S.rot) end
 end
 S.hardwareRunning090=next(now) and now or nil
end
local function visible142(c,h,e,f,d)
 if not c then return true end
 if (e-c.face):dot(c.axis)<-1.22 then return false end
 if c.cover and (h.kind=="shock" or h.kind=="tie" or h.kind=="rearShock") then
  return not profile.blocked142(c.face,c.axis,.142,e,f,d)
 end
 return true
end
-- Inspection only. Mark the individual exposed mounting bolts in the
-- current wheel well, including the opposite end of a long tie rod.
function M.inspect142(S,e,f)
 if not S.inspect105 or not S.corners142 then return end
 for _,h in ipairs(S.targetsRunning090 or {}) do
  if h.bolt and M.caption142(h) and h~=S.hitRunning090 then
   local v=h.p-e
   local d=v:length()
   if d>.05 and d<1.75 and v:dot(f)>d*.79 then
    local ray=v*(1/d)
    if visible142(S.corners142[h.i],h,e,ray,d) and d<castRayStatic(e,ray,2)+.065 then
     debugDrawer:drawSphere(e+ray*.49,.002,ColorF(.43,.94,.86,.9))
    end
   end
  end
 end
end
local function pick(S,eye,f,held)
 local candidates=S.targetsRunning090
 if not candidates or not S.job or not S.job.physical090 then return end
 local best,score,contact,depth
 local limit=math.min(2.6,castRayStatic(eye,f,3)+.065)
 local trim=held and held.trim090
 local kind=held and (held.part090 and held.part090.kind or held.run500 and held.run500:match("^([%a]+)%d$"))
 for _,h in ipairs(candidates) do
  local point=h.p
  if h.a and h.b then
   local near=profile.span142(h.a,h.b,eye,f)
   local u,v=point-eye,near-eye
   if (v-f*v:dot(f)):length()<(u-f*u:dot(f)):length() then point=near end
  end
  local v=point-eye
  local d=v:dot(f)
  if d>.05 and d<limit and (held or not h.empty) and visible142(S.corners142 and S.corners142[h.i],h,eye,f,d) then
   local r=(v-f*d):length()
   local radius=h.bolt and M.caption142(h) and .029 or h.r
   if held then radius=not h.bolt and h.kind==kind and math.max(.096,radius) or 0 end
   if r<radius then
    local w=r+(h.bolt and 0 or h.a and .019 or h.kind=="wheel" and .018 or .006)
    -- At a crossing, prefer the shaft in front rather than a slightly
    -- better centered shaft behind it. End hardware keeps its priority.
    local overlap=h.a and best and best.a and math.abs(w-score)<.018
    if not score or overlap and d<depth or not overlap and w<score then score,best,contact,depth=w,h,point,d end
   end
  end
 end
 if held and best then return best end
 if held then
  for i,s in ipairs(sides) do
   local key=(S.job.axle370 and i<=2 and "roll" or "brake")..s
   local p=S.facesRunning090[i]
   if p then
    local v=p-eye
    local d=v:dot(f)
    if d>.05 and d<limit and (v-f*d):length()<.172 and (trim or kind and (front[kind] or rear[kind])) then
     return {i=i,key=key,kind=trim and "wheel" or kind,p=p}
    end
   end
  end
 end
 if best and best.a then
  return {i=best.i,kind=best.kind,key=best.key,p=contact}
 end
 return best
end
function M.target(S,e,f)
 S.tireHit141=nil
 local h=pick(S,e,f)
 S.hitRunning090=h
 if h then return h.key end
 -- Test at the exposed metal, never beside a removed tire.
 for i,c in pairs(S.corners142 or {}) do
  local dot=f:dot(c.axis)
  if c.open and c.cover and dot<-.06 and c.key:match("^brake") then
   local d=(c.face-e):dot(c.axis)/dot
   if d>.05 and d<2.6 and (e+f*d-c.face):length()<.143 and d<castRayStatic(e,f,3)+.065 then
    S.tireHit141={key=c.key,p=e+f*d}
    return c.key
   end
  end
 end
 -- The whole visible sidewall, not a single invisible spot below the tread.
 -- Leave the hub, cap and individual nuts to the hardware picker above.
 for i,axis in pairs(S.tires141 or {}) do
  local dot=f:dot(axis)
  if dot<-.14 then
   local v=S.facesRunning090[i]-e
   local d=v:dot(axis)/dot
   if d>.05 and d<2.6 then
    local r=(v-f*d):length()
    if r>=.164 and r<=.325 and d<castRayStatic(e,f,3)+.065 then
     local key="brake"..sides[i]
     S.tireHit141={key=key,p=e+f*d}
     return key
    end
   end
  end
 end
end
function M.bay(S,e,f,v,cmd,delta)
 if not v or S.inspect105 then return end
 if v.trim090 and not v.trim090.owner then return M.returnProjectCap(S,e,f,v,cmd,delta) end
 local h=pick(S,e,f,v)
 if not h then return end
 if not cmd then return v.label,"E   Fit at "..sides[h.i] end
 if cmd~="use" or delta~=0 then return end
 S.hitRunning090=h
 local ok,msg=shadetree_service600.touch30(S.data,h.key,0,nil,S)
 S.job=shadetree_service600.current(S.data)
 return ok,msg
end
-- Project and Bay 2 both use the Gavril clip-on cap extracted from the
-- installed game's DAE by the showroom. No game meshes are redistributed.
function M.loose(S,id,o,p,q,show)
 if o.trim090 then
  if o.trim090.kind~="wheel" then return end
  local job=S.job
  local ticket=S.data.business and S.data.business.service600 and S.data.business.service600.job
  local paint=job and job.ticket==o.trim090.owner and job.paint141 or ticket and ticket.n==o.trim090.owner and ticket.cust
  local m=showroom and showroom.customerWheel(o.model,paint) or o.model
  show("part"..id.."_"..m,m,p,q)
  return true
 end
 local k=o.part090.kind
 if not (front[k] or rear[k]) then return end
 local bench=shadetree_running600 and shadetree_running600.bench080
 if bench then
  p,q=bench.pose(S,id,o,p,q,show)
  local trim=k~="pad" and k~="shoe" and bench.detail((wear.variant(o.model,o.part090.wear)))
  if trim then show("trim090_"..id.."_"..trim,trim,p,q) end
 end
 if k=="pad" or k=="shoe" then
  return friction.loose(k,id,p,q,show,o.part090.wear)
 end
 local m,detail=wear.variant(o.model,o.part090.wear)
 show("part"..id.."_"..m,m,p,q)
 if detail then show("wear090_"..id.."_"..detail,detail,p,q) end
 return true
end
function M.nativeCaps(S,car,entering)
 local c=S.data and S.data.business and S.data.business.car500
 local old=S.hiddenCaps090
 if not (old or c and c.capOff090) or not (car and core_vehicle_manager) then return end
 local id=car:getID()
 local signature=0
 if not entering then
  for i,s in ipairs(sides) do
   if c and c.wheels[i]==1 and c.capOff090 and c.capOff090[s] then signature=signature+2^i end
  end
 end
 local data=signature~=0 and core_vehicle_manager.getVehicleData(id)
 local body=data and data.vdata
 if old and old.id==id then
  if old.signature==signature and old.source==body then return end
  for mesh,a in pairs(old.alpha) do car:setMeshAlpha(a,mesh,false) end
 end
 S.hiddenCaps090=nil
 if signature==0 then return end
 if not body or not body.flexbodies then return end
 local mask={signature=signature,id=id,source=body,alpha={}}
 for _,fb in pairs(body.flexbodies) do
  local mesh=fb.originalMesh or fb.mesh
  if mesh and mesh:match("hubcap") then
   local i=profile.corner(fb,body.nodes)
   if i and c.capOff090[sides[i]] then
    local a=car:getMeshAlpha(fb.mesh)
    if type(a)=="number" and a>0 then mask.alpha[fb.mesh]=a;car:setMeshAlpha(0,fb.mesh,false) end
   end
  end
 end
 S.hiddenCaps090=mask
end
function M.hasCap(c,i)
 return c.wheels[i]==1 and c.lugs[i]==5 and not (c.capOff090 and c.capOff090[sides[i]])
end
function M.takeProjectCap(S,c,i,delta)
 if delta~=0 or S.under and S.under.hand then return false,"E   Pull hubcap" end
 if not M.hasCap(c,i) then return false,"No cap fitted" end
 local ok,msg=trim(S,i,"cap")
 if ok then
  c.capOff090=c.capOff090 or {}
  c.capOff090[sides[i]]=true
  S.visualChange=true
 end
 return ok,msg
end
function M.returnProjectCap(S,e,f,v,cmd,delta)
 local c=S.data.business and S.data.business.car500
 if not (c and S.underTargets and S.under) then return end
 local hits={}
 for i=1,4 do hits["wheel"..i]=S.underTargets["wheel"..i] end
 local hit=shadetree_service.aim(S,e,f,hits,.14)
 local i=hit and tonumber(hit:sub(-1))
 if not i then return end
 local why=c.wheels[i]~=1 and "Fits a stock steel wheel" or c.lugs[i]~=5 and "Tighten the wheel first"
   or M.hasCap(c,i) and "Cap already fitted"
 if not cmd then return v.label,why or "E   Press onto wheel" end
 if cmd~="use" or delta~=0 then return end
 if why then return false,why end
 c.capOff090[sides[i]]=nil
 if not next(c.capOff090) then c.capOff090=nil end
 consume(S);S.visualChange=true
 return true,"Hubcap clipped in"
end
return M
