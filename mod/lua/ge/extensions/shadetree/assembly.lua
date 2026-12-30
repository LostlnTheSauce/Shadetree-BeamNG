-- Pure assembly rules. IDs double as stable scene keys and save keys.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local M={}
M.parts={"carb","sport","base","filter","lid","nut","ratchet","quad","iron","dual","oldL","oldR","newL","newR"}
M.stack={"carb","base","filter","lid","nut"}
M.defs={
 carb={title="Factory 2V",mount="353-2V",profile="stock",serial="F-0353"},
 quad={title="Performance 4V",mount="353-4V",profile="quad",serial="Q-0650"},
 sport={title="Street 2V",mount="353-2V",profile="street",serial="S-0500"}
}
M.jets={"Lean","Standard","Rich"}
M.fasteners={wing={count=1,turns=3},flange={count=4,turns=3,socket=2}}
M.seals={oldL=-1,oldR=1,newL=-1,newR=1}
M.intakes={iron="353-2V",dual="353-4V"}
function M.manifold(d)
 for k in pairs(M.intakes) do if d.loc[k]==0 then return k end end
end
function M.mount(d) return M.intakes[M.manifold(d)] end
local function seal(d,side)
 for k,b in pairs(M.seals) do if side==b and d.loc[k]==0 then return k end end
end
local function railCount(d,target)
 local n=0
 for i=1,8 do if d.rail[i]==target then n=n+1 end end
 return n
end
function M.new()
 local d={schema=2,loc={carb=0,base=0,filter=0,lid=0,nut=0,ratchet=2},
   wing=3,bolts={3,3,3,3},socket=1,distance=.62,floor={},yaw={carb=0,base=0,filter=0,lid=0,nut=0,ratchet=0}}
 return M.migrate(d)
end
-- 1.8.2: a new engine comes with one 2V set, one 4V set and one pair of intake
-- gaskets. The keys stay in the record, marked as parts nobody owns.
function M.trim182(d)
 local out={}
 if d.loc.sport~=0 then out[1]="sport" end
 for _,s in ipairs({"L","R"}) do out[#out+1]=(d.loc["old"..s]==0 and "new" or "old")..s end
 d.absent182=d.absent182 or {}
 for _,k in ipairs(out) do
  if d.loc[k]~=0 then d.loc[k]=-2;d.floor[k]={0,0,-.9};d.absent182[k]=true end
 end
 return d
end
local function integer(x,lo,hi)
 return type(x)=="number" and x%1==0 and x>=lo and x<=hi
end
local function bounded(x,limit)
 return type(x)=="number" and math.abs(x)<=limit
end
function M.installed(d)
 for id in pairs(M.defs) do if d.loc[id]==0 then return id end end
end
function M.top(d)
 for i=#M.stack,2,-1 do if d.loc[M.stack[i]]==0 then return i,M.stack[i] end end
 local id=M.installed(d)
 return id and 1 or 0,id
end
function M.all(d,target)
 for _,t in ipairs(d.bolts) do if t~=target then return false end end
 return true
end
local function newSpark()
 return {timing=10,coil=true,dist=true,cap=true,rotor=true,
         plugs={true,true,true,true,true,true,true,true},wires={1,2,3,4,5,6,7,8}}
end
local function sparkValid(s)
 if type(s)~="table" or not integer(s.timing,-10,30) then return false end
 for _,key in ipairs({"coil","dist","cap","rotor"}) do
   if type(s[key])~="boolean" then return false end
 end
 if s.loose180~=nil and (s.loose180~=true or not s.dist) then return false end
 -- 1.8.6: the hold-down backed right off, and the two clips on the cap.
 if s.free186~=nil and (s.free186~=true or not s.loose180) then return false end
 if s.clips186~=nil then
   if type(s.clips186)~="table" or not s.dist then return false end
   for i in pairs(s.clips186) do if not integer(i,1,2) then return false end end
   for i=1,2 do if not integer(s.clips186[i],0,1) then return false end end
 end
 if (s.rotor or s.cap) and not s.dist then return false end
 for _,list in ipairs({"plugs","wires"}) do
   if type(s[list])~="table" then return false end
   for i in pairs(s[list]) do if not integer(i,1,8) then return false end end
 end
 local taken={}
 for i=1,8 do
   local target=s.wires[i]
   if type(s.plugs[i])~="boolean" or not integer(target,0,8) then return false end
   if target>0 then
     if taken[target] or not s.plugs[target] or not s.cap then return false end
     taken[target]=true
   end
 end
 -- 0.17.0 plug seats: 0 hand-started to 3 torqued. Absent on older saves,
 -- where every fitted plug is tight.
 if s.seat~=nil then
   if type(s.seat)~="table" then return false end
   for i in pairs(s.seat) do if not integer(i,1,8) then return false end end
   for i=1,8 do if not integer(s.seat[i],0,3) then return false end end
 end
 return true
end
local function occupied(s,n)
 for i=1,8 do if s.wires[i]==n then return i end end
end
-- Seat stop of a fitted plug, nil when the hole is empty.
function M.plugSeat(d,i)
 local s=d.spark
 if not s.plugs[i] then return nil end
 return s.seat and s.seat[i] or 3
end
local function seats(s)
 if not s.seat then
   s.seat={}
   for i=1,8 do s.seat[i]=s.plugs[i] and 3 or 0 end
 end
 return s.seat
end
function M.sparkAction(d,k,delta)
 if type(k)~="string" or not integer(delta,-1,1) then return false,"Invalid ignition action" end
 local s=d.spark
 local wire=tonumber(k:match("^wire([1-8])$"))
 local plug=tonumber(k:match("^plug([1-8])$"))
 local clip=tonumber(k:match("^clip([12])$"))
 if clip then
   -- A spring clip flicks over by hand, one press each way.
   if not s.dist or not s.cap then return false,"Nothing under the clip to hold" end
   local c=s.clips186 or {1,1}
   local n=1-c[clip]
   if delta~=0 and (delta>0 and 1 or 0)==c[clip] then return false,delta>0 and "Clip is over the cap" or "Clip hangs open" end
   c[clip]=n
   s.clips186=(c[1]==0 or c[2]==0) and c or nil
   return true,n==1 and "Clip snaps over the cap" or "Clip flicked off the cap"
 elseif k=="timing" then
   if not s.dist then return false,"Fit the distributor first" end
   if not integer(s.timing+delta,-10,30) then return false,"Distributor at travel limit" end
   s.timing=s.timing+delta
   return true,"Base timing "..s.timing.." deg BTDC"
 elseif wire then
   if not s.cap then return false,"Fit the distributor cap first" end
   local from=s.wires[wire]
   if delta==0 then
     if from>0 then s.wires[wire]=0;return true,"Lead "..wire.." disconnected" end
     if not s.plugs[wire] then return false,"Fit plug "..wire.." first" end
     if occupied(s,wire) then return false,"Plug already connected / Scroll to reroute" end
     s.wires[wire]=wire
   else
     for step=1,8 do
       local n=((from>0 and from or wire)-1+step*delta)%8+1
       if s.plugs[n] and not occupied(s,n) then s.wires[wire]=n;break end
     end
     if s.wires[wire]==from then return false,"Disconnect another lead first" end
   end
   return true,"Lead "..wire.." to plug "..s.wires[wire]
 elseif plug then
   -- Insert and pull by hand; the plug socket turns between the stops.
   local lead=occupied(s,plug)
   if lead then return false,"Release wire "..lead.." first" end
   local bank=plug<=4 and 1 or 2
   if not s.plugs[plug] and d.top.head[bank]==0 then return false,"Fit head "..bank.." first" end
   local level=M.plugSeat(d,plug)
   if delta~=0 then
     if not level then return false,"Hand-start plug "..plug.." first" end
     local n=math.max(0,math.min(3,level+delta))
     if n==level then return false,"Plug "..plug..(n==3 and " already tight" or " already loose") end
     seats(s)[plug]=n
     return true,"Plug "..plug..(n==0 and " loose" or " stop "..n.." / 3")
   end
   if level and level>0 then return false,"Plug "..plug.." is tight   /   Scroll it out with the plug socket" end
   seats(s)[plug]=0
   s.plugs[plug]=not s.plugs[plug]
   return true,"Plug "..plug..(s.plugs[plug] and " hand-started   /   Scroll to tighten" or " removed")
 elseif k=="rotor" and delta~=0 and shadetree_phase260 then return shadetree_phase260.index(d,delta)
 elseif delta~=0 then return false,"E to remove or fit"
 elseif k=="dist" then
   if s.cap or s.rotor then return false,"Remove cap and rotor first" end
   if s.dist and d.bay1000 and not s.free186 then return false,"The hold-down clamp still grips the base" end
   s.clips186=nil
   -- It drops in loose. The clamp goes over the foot and pins the timing.
   if d.bay1000 then
     s.loose180=not s.dist and d.top.cam~=0 or nil
     s.free186=s.loose180
   end
   if s.dist then if not d.bay1000 then s.loose180=nil end;if shadetree_phase260 then shadetree_phase260.reset(d) end end
   if not s.dist and d.top.cam==0 then return false,"Fit the camshaft first" end
 elseif k=="rotor" then
   if not s.dist then return false,"Fit the distributor first" end
   if s.cap then return false,"Remove the distributor cap first" end
 elseif k=="cap" then
   if not s.dist then return false,"Fit the distributor first" end
   for i=1,8 do if s.wires[i]>0 then return false,"Disconnect the plug leads first" end end
   if d.bay1000 then
     local c=s.clips186
     if s.cap and not (c and c[1]==0 and c[2]==0) then return false,"The spring clips hold it down" end
     s.clips186={0,0}
   end
 elseif k=="coil" then
   if not s.coil and shadetree_street120 and shadetree_street120.coil(d) then return false,"Remove the performance coil first" end
   if not s.coil and d.top.head[1]==0 and d.top.head[2]==0 then return false,"Fit a cylinder head first" end
   local B=shadetree_parts120 and shadetree_parts120.bay186
   local why=s.coil and B and B.block(d,"coil")
   if why then return false,why end
   if B then B.fitted(d,"coil",not s.coil) end
 else return false,"Unknown ignition part" end
 s[k]=not s[k]
 return true,({dist="Distributor",cap="Cap",rotor="Rotor",coil="Coil"})[k]..(s[k] and " fitted" or " removed")
end
function M.sparkStatus(d)
 local s=d.spark
 if not s.coil and not (shadetree_street120 and shadetree_street120.coil(d)) then return 8,"No spark / coil missing" end
 if not s.dist then return 8,"No spark / distributor missing" end
 if not s.cap then return 8,"No spark / cap missing" end
 if not s.rotor then return 8,"No spark / rotor missing" end
 if shadetree_phase260 and d.phase260 then
   local st=shadetree_phase260.state(d)
   if st.severe>0 or st.index~=0 then return st.dead,st.dead>0 and st.why or nil end
 end
 local dead,loose=0,0
 for i=1,8 do
   if s.wires[i]~=i or not s.plugs[i] then dead=dead+1
   elseif M.plugSeat(d,i)<3 then dead,loose=dead+1,loose+1 end
 end
 -- A plug short of its seat leaks compression past the threads.
 if dead>0 then return dead,(dead>=4 and "No start / " or "Misfire / ")..dead.." cylinders offline"..(loose>0 and " / "..loose.." loose plug"..(loose>1 and "s" or "") or "") end
 return 0
end
-- A bare or short block ships with coil, distributor, plugs and leads on the cart.
function M.looseSpark(d)
 if shadetree_phase260 then shadetree_phase260.reset(d) end
 local s=d.spark
 s.coil,s.dist,s.cap,s.rotor=false,false,false,false
 s.loose180,s.free186,s.clips186=nil,nil,nil
 for i=1,8 do s.plugs[i],s.wires[i]=false,0 end
 if s.seat then for i=1,8 do s.seat[i]=0 end end
end
-- Gameplay calibration. Factory 10 degrees is unity, 14 is the best setting.
-- Later than 10 costs power in tune.lua only. Until 1.9.5 it was charged here too.
local function sparkScale(d)
 local t=shadetree_efi120 and shadetree_efi120.initial(d) or d.spark.timing
 local timing=t<=14 and 1+math.max(0,t-10)*.00625 or 1.025-(t-14)*.0175
 if shadetree_phase260 and d.phase260 then
   local st=shadetree_phase260.state(d)
   timing=timing*.99^st.ticks*.96^(st.tight-st.severe)
 end
 return timing*(1-math.min(3,(M.sparkStatus(d)))/8)
end
-- Fastener figures for Shadetree's fictional 353, in Nm. Never displayed.
M.spec={mount=60,bolt=12,rocker=24}
function M.serviceTorque(kind,n)
 return M.spec[kind]*n/3
end
local function filled(n,value)
 local out={}
 for i=1,n do out[i]=value end
 return out
end
local function newService()
 return {stage="vehicle",index=0,mounts={3,3},links={coolant=true,harness=true,gearbox=true},
   covers={true,true},bolts=filled(8,3),rockers=filled(16,true),torque=filled(16,3),
   rods=filled(16,true),lifters=filled(16,true)}
end
-- links.coolant was the bypass hose clamp until 1.1.7. The short hose now goes
-- on and off with the water pump. Saves keep the field, nothing reads it.
local connection={harness="Harness plug",gearbox="Bellhousing bolt"}
local sizes={mounts=2,covers=2,bolts=8,rockers=16,torque=16,rods=16,lifters=16}
local levels={mounts=true,bolts=true,torque=true}
-- The hoist and the work card must agree even when a player works out of order.
local removal={"fuel","harness","gearbox","mount1","mount2"}
local installation={"mount1","mount2","gearbox","harness","fuel"}
function M.bell230(s,i)
 return s.bell230 and s.bell230[i] or (s.links.gearbox and 3 or 0)
end
-- No housing in the car, nothing for its bolts to hold.
function M.belled186(d)
 local c=d.business and d.business.car500
 return not (type(c)=="table" and c.bell==0)
end
function M.nextBell230(s,install)
 for i=1,6 do if M.bell230(s,i)~=(install and 3 or 0) then return i end end
end
function M.transferStep(d,install)
 local s=d.service
 local first,left=nil,0
 for _,key in ipairs(install and installation or removal) do
  local i=key=="mount1" and 1 or key=="mount2" and 2
  local done
  if key=="gearbox" then done=install and not M.belled186(d) or not M.nextBell230(s,install)
  elseif i then done=s.mounts[i]==(install and 3 or 0)
  else
   local links=key=="fuel" and d.links or s.links
   done=links[key]==install
  end
  if not done then first=first or key;left=left+1 end
 end
 return first,left
end
function M.canLift(d)
 local key=M.transferStep(d,false)
 if key=="fuel" then return false,"Release the carb fuel union" end
 if key=="gearbox" then return false,"Loosen bellhousing bolt "..M.nextBell230(d.service,false).." with a 9/16 in spanner" end
 if connection[key] then return false,"Disconnect "..connection[key] end
 if key then return false,"Loosen engine mount "..key:sub(-1) end
 return true
end
local function validService(d)
 local s=d.service
 if type(s)~="table" or type(s.links)~="table" or not integer(s.index,0,7) then return false end
 if s.push530~=nil then
  if type(s.push530)~="table" then return false end
  for key,row in pairs(s.push530) do
   local i=type(key)=="string" and tonumber(key:match("^r(%d+)$"))
   if not integer(i,1,16) or key~="r"..i or type(row)~="table" or type(row.tag)~="string" or #row.tag<1 or #row.tag>40 or type(row.w)~="number" or not (row.w>=0 and row.w<=100) then return false end
  end
 end
 local cool=shadetree_systems and shadetree_systems.cool550
 if cool and not cool.validLay183(s) then return false end
 if s.stage~="vehicle" and s.stage~="hoist" and s.stage~="stand" then return false end
 if s.stage~="stand" and s.index~=0 then return false end
 for _,k in ipairs({"coolant","harness","gearbox"}) do if type(s.links[k])~="boolean" then return false end end
 if s.bell230~=nil then
  if type(s.bell230)~="table" or s.links.gearbox then return false end
  for i=1,6 do if not integer(s.bell230[i],0,3) then return false end end
 end
 for k,n in pairs(sizes) do
   local list=s[k]
   if type(list)~="table" then return false end
   for i in pairs(list) do if not integer(i,1,n) then return false end end
   for i=1,n do
     if levels[k] then
       if not integer(list[i],0,3) then return false end
     elseif type(list[i])~="boolean" then return false end
   end
 end
 for i=1,8 do
   if not s.covers[i<=4 and 1 or 2] and s.bolts[i]~=0 then return false end
 end
 for i=1,16 do
   if not s.rockers[i] and s.torque[i]~=0 then return false end
   if s.rockers[i] and not s.rods[i] or s.rods[i] and not s.lifters[i] then return false end
 end
 return s.stage=="vehicle" or M.canLift(d)
end
local function torqueAction(kind,list,i,delta)
 if delta==0 then return false,"Scroll to turn it" end
 local n=math.min(3,math.max(0,list[i]+delta))
 list[i]=n
 return true,kind.." "..i.."   "..n.."/3"
end
function M.serviceAction(d,key,delta)
 if type(key)~="string" or not integer(delta,-1,1) then return false,"Invalid service action" end
 if shadetree_parts120 and key:match("^fix") then return shadetree_parts120.turn(d,key,delta) end
 if shadetree_front1100 and key:match("^front") then return shadetree_front1100.turn(d,key,delta) end
 if shadetree_accessories and key:match("^aux") then return shadetree_accessories.service(d,key,delta) end
 local s=d.service
 if s.stage=="hoist" then return false,"Put the engine on the stand first" end
 local bell=tonumber(key:match("^bell([1-6])$"))
 if bell or key=="gearbox" and d.bay1000 then
  if s.stage~="vehicle" then return false,"Lower the engine into the bay first" end
  if not bell or delta==0 then return false,"Turn the six bellhousing bolts with a 9/16 in spanner" end
  if not M.belled186(d) then return false,"The bellhousing is off" end
  local n=M.bell230(s,bell)+delta
  if n<0 or n>3 then return false,"Bellhousing bolt at limit" end
  if delta>0 and n>1 and shadetree_undercar and shadetree_undercar.trans186 and shadetree_undercar.trans186.gap(d) then
   return false,"It won't pull up   /   The housing stands off the block"
  end
  if not s.bell230 then
   local a=M.bell230(s,1)
   s.bell230={a,a,a,a,a,a}
  end
  s.bell230[bell]=n
  s.links.gearbox=not M.nextBell230(s,true)
  if s.links.gearbox or not M.nextBell230(s,false) then s.bell230=nil end
  return true,"Bellhousing bolt "..bell.."   "..n.."/3"
 end
 if connection[key] or key=="fuel" then
   if s.stage~="vehicle" then return false,"Reinstall engine first" end
   if delta~=0 then return false,"E on this connection" end
   if key=="fuel" then
     local ok,msg=M.connect(d,key)
     if not ok then return false,msg end
     return true,d.links.fuel and "Fuel connected" or "Fuel disconnected"
   end
   s.links[key]=not s.links[key]
   return true,connection[key]..(s.links[key] and " connected" or " disconnected")
 end
 local kind,num=key:match("^(%a+)([1-9]%d?)$")
 local i=tonumber(num)
 if not i or i>16 then return false,"Unknown service point" end
 if kind=="mount" and i<=2 then
   if s.stage~="vehicle" then return false,"Reinstall engine first" end
   local off=d.vehicle600 and d.vehicle600.mountOff180
   if off and off[i==1 and "mountL" or "mountR"] then return false,"Fit the engine mount first" end
   return torqueAction(kind,s.mounts,i,delta)
 elseif kind=="bolt" and i<=8 then
   if not s.covers[i<=4 and 1 or 2] then return false,"Fit cover first" end
   return torqueAction(kind,s.bolts,i,delta)
 elseif kind=="cover" and i<=2 then
   if delta~=0 then return false,"E on the cover" end
   for j=4*i-3,4*i do
     if s.bolts[j]~=0 then return false,"Loosen all four cover bolts" end
   end
   if d.top.head[i]==0 then return false,"Fit head first" end
   local cool=shadetree_systems and shadetree_systems.cool550
   if not s.covers[i] and cool then
     local ok,why=cool.close183(d,i)
     if not ok then return false,why end
   end
   s.covers[i]=not s.covers[i]
   if s.covers[i] and d.parts and d.parts.empty510 and d.parts.empty510["bench:"..key] then
     -- A bare lip stays dry until oil pressure builds.
     d.top.wiped140=d.top.wiped140 or {}
     d.top.wiped140["Cover"..i]=true
   end
   return true,"Cover "..i..(s.covers[i] and " fitted" or " stored")
 end
 if s.covers[i<=8 and 1 or 2] then return false,"Remove valve cover first" end
 if (kind=="rocker" or kind=="rod") and d.top.head[i<=8 and 1 or 2]==0 then return false,"Fit head first" end
 if kind=="rocker" then
   if not d.top.spring[i] then return false,"Fit valve spring first" end
   if not s.rods[i] then return false,"Fit pushrod first" end
   if delta~=0 then
     if not s.rockers[i] then return false,"Fit rocker first" end
     return torqueAction(kind,s.torque,i,delta)
   end
   if s.torque[i]~=0 then return false,"Loosen rocker first" end
   s.rockers[i]=not s.rockers[i]
   if shadetree_phase260 then shadetree_phase260.reset(d,i) end
   return true,"Rocker "..i..(s.rockers[i] and " seated" or " stored")
 end
 if delta~=0 then return false,"E to fit or remove" end
 if kind=="rod" then
   if s.rockers[i] then return false,"Remove rocker first" end
   if not s.lifters[i] then return false,"Fit lifter first" end
   s.rods[i]=not s.rods[i]
   return true,"Pushrod "..i..(s.rods[i] and " fitted" or " stored")
 elseif kind=="lifter" then
   if s.rods[i] then return false,"Remove pushrod first" end
   if d.top.cam==0 then return false,"Fit the cam first" end
   s.lifters[i]=not s.lifters[i]
   return true,"Lifter "..i..(s.lifters[i] and " fitted" or " stored")
 end
 return false,"Unknown service point"
end
local function serviceFault(s,bench,inspect806)
 if not bench then
  if s.stage~="vehicle" then return "Engine on "..s.stage end
  if s.mounts[1]<3 or s.mounts[2]<3 then return "Loose engine mounts" end
  for _,k in ipairs({"gearbox","harness"}) do
    if not s.links[k] then return connection[k].." disconnected" end
  end
 end
 for i=1,16 do
   if not s.lifters[i] then return "Missing lifter "..i end
   if not s.rods[i] then return "Missing pushrod "..i end
   if not s.rockers[i] then return "Missing rocker "..i end
   -- The final missed stop can run and tick. Unseated rockers still block ignition.
   if s.torque[i]<2 then return "Loose rocker "..i end
 end
 if not inspect806 and (not s.covers[1] or not s.covers[2]) then return "Valve cover off" end
 for i=1,8 do if s.bolts[i]<3 and (not inspect806 or s.covers[i<=4 and 1 or 2]) then return "Loose cover bolt "..i end end
end
-- Coolant needs castings to stand in. Gaskets and torque are the player's to
-- remember: M.holds118 says how high it stands without them.
function M.jacket118(d)
 local t=d.top
 for b=1,2 do if t.head[b]==0 then return false,"Fit head "..b end end
 if not t.pump then return false,"Fit the water pump" end
 if not M.manifold(d) then return false,"Fit the intake manifold" end
 return true
end
-- Level the jacket can hold, the share of the rest that finds the lifter
-- valley and the sump, and how fast hot coolant is pushed out while running.
function M.holds118(d)
 local hold,inside,rate,where,most=100,0,0,nil,0
 local t=d.top
 if not t or not d.loc or not M.jacket118(d) then return hold,inside,rate end
 local function run(flow,at) rate=rate+flow;if flow>most then most,where=flow,at end end
 local function open(level,share,flow,at)
  if level<hold then hold,inside=level,share end
  run(flow,at)
 end
 for b=1,2 do
  if t.gasket and t.gasket[b]==false then open(45,.5,2,b==1 and "deckL" or "deckR") end
 end
 for _,side in ipairs({-1,1}) do if not seal(d,side) then open(60,.6,1.5,"intake") end end
 local slack,free=0,0
 for i=1,8 do
  local n=d.rail[i] or 3
  if n<3 then slack=slack+1 end
  if n==0 then free=free+1 end
 end
 if free>1 then open(75,.4,0) end
 run(math.max(0,slack-2)*.15,"intake")
 for i=1,16 do if t.bolt[i]==0 then open(45,.5,.5,i<=8 and "deckL" or "deckR");break end end
 if shadetree_front1100 then
  for i=1,4 do
   local n=shadetree_front1100.level(d,"frontPump"..i)
   if n==0 then open(40,0,.5,"pump") elseif n and n<3 then run(.15,"pump") end
  end
 end
 local stops=d.bay1000 and d.bay1000.stops120
 if stops and d.systems and d.systems.fitted.thermostat>0 then
  for i=1,2 do
   local n=stops["fixthermostat"..i]
   if n==0 then open(90,0,.6,"thermostat") elseif n and n<3 then run(.16,"thermostat") end
  end
 end
 return hold,inside,rate,where
end
-- Parts with nowhere to sit return to the cart, and an open jacket on the
-- stand cannot hold coolant. Also settles saves made before 0.3.5.
local function settle(d)
 local s,t=d.spark,d.top
 for i=1,8 do
   if s.plugs[i] and t.head[i<=4 and 1 or 2]==0 then
     local lead=occupied(s,i)
     if lead then s.wires[lead]=0 end
     s.plugs[i]=false
     if s.seat then s.seat[i]=0 end
   end
 end
 if s.dist and t.cam==0 then
   for i=1,8 do s.wires[i]=0 end
   s.cap,s.rotor,s.dist,s.loose180,s.free186,s.clips186=false,false,false,nil,nil,nil
   if shadetree_phase260 then shadetree_phase260.reset(d) end
 end
 if s.coil and t.head[1]==0 and t.head[2]==0 then s.coil=false end
 if d.bottom.drainOpen then d.bottom.oil=0 end
 if d.service.stage=="stand" and d.bottom.coolant>0 and not M.jacket118(d) then d.bottom.coolant=0 end
 if d.service.stage=="vehicle" and (not t.pump or t.head[1]==0 or t.head[2]==0) then d.bottom.coolant=0 end
 -- An engine closed up without its gaskets lets the level fall to the open seam.
 if d.bottom.coolant>0 then d.bottom.coolant=math.min(d.bottom.coolant,(M.holds118(d))) end
end

-- Optional 1000 records, each module's valid(d) takes the whole save. Unloaded
-- modules or ones without valid are skipped so old saves stay valid. A module
-- that calls back into M.valid while checking only gets the core rules.
M.valid1000={"heads1000","pistons1000","tools1000","stand1000","consequences1000","fixtures1000","bay1000","surface280","phase260"}
local checking1000=false
local function valid1000(d)
 if checking1000 then return true end
 checking1000=true
 for _,k in ipairs(M.valid1000) do
  local m=rawget(_G,"shadetree_"..k)
  if type(m)=="table" and type(m.valid)=="function" then
   local ok,r=pcall(m.valid,d)
   if not ok or not r then checking1000=false return false end
  end
 end
 checking1000=false
 return true
end
function M.valid(d,stored)
 if shadetree_metering900 and shadetree_metering900.rebuild065 and type(d)=='table' and not shadetree_metering900.rebuild065.valid(d) then return false end
 if type(d)=="table" then
  if shadetree_firstfire270 and not shadetree_firstfire270.valid(d.fire270) then return false end
  if d.business~=nil and type(d.business)~="table" then return false end
  if shadetree_race120 and not shadetree_race120.valid(d) then return false end
  if shadetree_trackheat900 and not shadetree_trackheat900.valid(d.business and d.business.trackheat900) then return false end
  if shadetree_metering900 and not shadetree_metering900.valid(d.meter900) then return false end
  if shadetree_sheets900 and not shadetree_sheets900.valid(d) then return false end
  if shadetree_club900 and not shadetree_club900.valid(d) then return false end
  if shadetree_circuit900 and not shadetree_circuit900.valid(d.business and d.business.circuit900) then return false end
 end
 if stored and shadetree_handling700 and not shadetree_handling700.valid(d) then return false end
 if stored and shadetree_machine700 and not shadetree_machine700.valid(d) then return false end
 if type(d)=="table" then
  if shadetree_finish and not shadetree_finish.valid(d) then return false end
  if shadetree_catalog900 and shadetree_catalog900.valid and not shadetree_catalog900.valid(d) then return false end
  if shadetree_systems and not shadetree_systems.valid(d) then return false end
  if shadetree_performance and not shadetree_performance.valid(d) then return false end
  if shadetree_accessories and not shadetree_accessories.valid(d) then return false end
  if shadetree_parts and shadetree_parts.valid and not shadetree_parts.valid(d.parts) then return false end
  if shadetree_engineering and not shadetree_engineering.valid(d) then return false end
  if shadetree_health and not shadetree_health.valid(d.health) then return false end
  if shadetree_tune and not shadetree_tune.valid(d.tune) then return false end
  if not stored and shadetree_business and not shadetree_business.valid(d) then return false end
 end
 if type(d)~="table" or d.schema~=9 or not shadetree_bottom.valid(d.bottom) or not shadetree_top.valid(d.top) or not integer(d.delivery,0,11) or not sparkValid(d.spark) or not integer(d.socket,1,3) or
    d.top.crankgear and not d.bottom.crank or (shadetree_front1100 and not shadetree_front1100.valid(d)) or not integer(d.wing,0,3) or not bounded(d.distance,1.1) or d.distance<.4 then return false end
 for _,key in ipairs({"loc","yaw","floor","owned","bolts"}) do
   if type(d[key])~="table" then return false end
 end
 local used,known={},{}
 for _,id in ipairs(M.parts) do
   known[id]=true
   local n=d.loc[id]
   if not integer(n,-2,15) or not bounded(d.yaw[id],1e6) then return false end
   if n==-2 then
     local p=d.floor[id]
     if type(p)~="table" or #p~=3 then return false end
     for j=1,3 do if not bounded(p[j],8) then return false end end
   elseif n~=0 then
     if used[n] then return false end
     used[n]=true
   end
 end
 for id in pairs(d.loc) do if not known[id] then return false end end
 for id,def in pairs(M.defs) do
   local item=d.owned[id]
   if type(item)~="table" or item.serial~=def.serial or not integer(item.condition,0,100)
      or not integer(item.jet,1,#M.jets) then return false end
 end
 if d.loc.ratchet==0 or #d.bolts~=4 or type(d.rail)~="table" or #d.rail~=8 then return false end
 for i=1,8 do if not integer(d.rail[i],0,3) then return false end end
 if d.loc.iron==0 and d.loc.dual==0 then return false end
 if not M.manifold(d) and railCount(d,0)~=8 then return false end
 for _,side in ipairs({"L","R"}) do
   if d.loc["old"..side]==0 and d.loc["new"..side]==0 then return false end
 end
 for id,def in pairs(M.defs) do
   if d.loc[id]==0 and (M.installed(d)~=id or M.mount(d)~=def.mount) then return false end
 end
 for i=1,4 do if not integer(d.bolts[i],0,3) then return false end end
 local l=d.links
 if type(l)~="table" then return false end
 for _,k in ipairs({"fuel","pump","throttle","vacuum"}) do
   if type(l[k])~="boolean" then return false end
 end
 local gap=not M.installed(d)
 if not stored and not shadetree_fleet.valid(d) then return false end
 if not validService(d) then return false end
 local delivery=0
 for _,u in ipairs(d.top.orders or {}) do if u.at=="box" then delivery=u.sku end end
 if delivery~=d.delivery then return false end
 for i=1,16 do
   if d.service.rockers[i] and not d.top.spring[i] or d.service.lifters[i] and d.top.cam==0 then return false end
   if d.top.head[i<=8 and 1 or 2]==0 and (M.manifold(d) or d.service.rods[i] or d.service.covers[i<=8 and 1 or 2]) then return false end
 end
 if gap and (l.fuel or l.throttle or l.vacuum) then return false end
 if l.fuel and not l.pump then return false end
 if gap and not M.all(d,0) then return false end
 for i=2,#M.stack do
   if d.loc[M.stack[i]]~=0 then gap=true elseif gap then return false end
 end
 if d.loc.nut~=0 and d.wing~=0 or d.loc.base==0 and not M.all(d,3) then return false end
 if not valid1000(d) then return false end
 settle(d)
 return true
end
local function copy(t)
 if type(t)~="table" then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
function M.fromV8(old)
 if type(old)~="table" or old.schema~=8 then return end
 local d=copy(old)
 d.schema=9
 d.bottom=shadetree_bottom.new()
 shadetree_fleet.new(d)
 if M.valid(d) then return d end
end
function M.fromV7(old)
 if type(old)~="table" or old.schema~=7 then return end
 local d=copy(old)
 d.schema=8
 d.top=shadetree_top.new()
 d.delivery=0
 return M.fromV8(d)
end
function M.fromV6(old)
 if type(old)~="table" or old.schema~=6 then return end
 local d=copy(old)
 d.schema=7
 d.service=newService()
 return M.fromV7(d)
end
function M.fromV5(old)
 if type(old)~="table" or old.schema~=5 then return end
 local d=copy(old)
 d.schema=6
 d.spark=newSpark()
 return M.fromV6(d)
end
function M.fromV4(old)
 if type(old)~="table" or old.schema~=4 or type(old.loc)~="table"
    or type(old.yaw)~="table" or type(old.owned)~="table" then return end
 local d=copy(old)
 d.schema=5
 d.rail={3,3,3,3,3,3,3,3}
 for id,n in pairs({iron=0,oldL=0,oldR=0,dual=8,quad=9,newL=10,newR=11}) do
   d.loc[id],d.yaw[id]=n,0
 end
 d.owned.quad={serial=M.defs.quad.serial,condition=100,jet=2}
 return M.fromV5(d)
end
function M.fromV3(old)
 if type(old)~="table" or old.schema~=3 or type(old.loc)~="table" then return end
 local d=copy(old)
 local fitted=M.installed(d)~=nil
 d.schema=4
 if old.links==nil then d.links={fuel=fitted,pump=true,throttle=fitted,vacuum=fitted} end
 return M.fromV4(d)
end
function M.migrate(old)
 if type(old)~="table" or old.schema~=2 or type(old.loc)~="table" or type(old.yaw)~="table" then return end
 local d={schema=3,loc={},yaw={},owned={}}
 for _,k in ipairs({"distance","socket","floor","wing","bolts"}) do d[k]=old[k] end
 for k,n in pairs(old.loc) do d.loc[k]=n;d.yaw[k]=old.yaw[k] end
 d.loc.sport=7;d.yaw.sport=0
 for id,def in pairs(M.defs) do d.owned[id]={serial=def.serial,condition=100,jet=2} end
 return M.fromV3(d)
end
-- An intake gasket lies on the face of its own head.
function M.seal118(d,bank) return seal(d,bank==1 and -1 or 1) end
-- Older saves could pull the head from under it. Put that one on the bench.
function M.stray118(d)
 local moved
 for id,side in pairs(M.seals) do
  if d.loc[id]==0 and d.top and d.top.head[side<0 and 1 or 2]==0 then
   local used={}
   for _,n in pairs(d.loc) do used[n]=true end
   for n=15,1,-1 do if not used[n] then d.loc[id]=n;moved=true;break end end
  end
 end
 return moved
end
function M.fit(d,id,mount,variant)
 if id=="base" and shadetree_turbo130 and shadetree_turbo130.has(d,"turboCool130") then return false,"The throttle hat covers the air horn" end
 if id=="quad" and shadetree_efi120 and (variant or d.catalog900 and d.catalog900.carb)==11 then
  local ok,msg=shadetree_efi120.canMount(d)
  if not ok then return false,msg end
 end
 local b=d.performance and d.performance.roots
 if b and b.base then
  if id=="base" then return false,"The blower's carburetors breathe through its scoop" end
  if M.defs[id] and not b.adapter then return false,b.size==0 and "The manifold has no carb flange   /   The blower goes on first" or "Fit the carb plate first" end
 end
 local wet186=shadetree_performance and shadetree_performance.wet186
 if M.defs[id] and wet186 then
  local why=wet186.seatCarb(d)
  if why then return false,why end
 end
 if M.intakes[id] and (d.top.head[1]==0 or d.top.head[2]==0) then return false,"Fit both heads first" end
 if d.loc[id]~=-1 then return false,"Pick up a part first" end
 local t=M.top(d)
 if t==0 and (M.intakes[id] or M.seals[id]) then
   if M.manifold(d) then return false,"Remove the manifold first" end
   if M.seals[id] and d.top.head[M.seals[id]<0 and 1 or 2]==0 then return false,"Fit the head on this side first" end
   if M.seals[id] and seal(d,M.seals[id]) then return false,"Remove the existing gasket first" end
 elseif t==0 and M.defs[id] then
   if not M.manifold(d) then return false,"Fit a manifold first" end
   if M.defs[id].mount~=M.mount(d) or mount and mount~=M.mount(d) then return false,"Incompatible intake flange" end
 elseif M.stack[t+1]~=id then return false,"Check assembly order" end
 if id=="base" and not M.all(d,3) then return false,"Tighten all four carb nuts first" end
 d.loc[id]=0
 return true
end
-- The thermostat housing comes off with the intake. Only its hose is in the way.
function M.neck142(d)
 local s=d.bay1000 and d.service and d.service.stage=="vehicle" and shadetree_systems and (d.systems or shadetree_systems.new())
 if s and s.fitted.thermostat>0 and s.links.upperHose then return "Release the upper radiator hose first" end
end
function M.lift(d,id)
 if M.defs[id] and shadetree_metering900 and shadetree_metering900.rebuild065 and shadetree_metering900.rebuild065.fault(d) then return false,'Secure the fuel bowls before lifting the carb' end
 if id=="quad" and shadetree_turbo130 and shadetree_turbo130.has(d,"turboCool130") then return false,"The throttle hat is still bolted on top" end
 if id=="dual" and shadetree_street120 and shadetree_street120.rise(d)>0 then return false,"Remove the spacer first" end
 local wet186=shadetree_performance and shadetree_performance.wet186
 if id=="dual" and wet186 and wet186.stacked(d) then return false,wet186.stacked(d) end
 if id=="quad" and shadetree_efi120 and shadetree_efi120.replaces(d,"efiHarness") then return false,"Unplug EFI harness first" end
 local b=d.performance and d.performance.roots
 if b and b.base then
  if id=="quad" and b.scoop then return false,"Remove the scoop first" end
  if id=="quad" and b.rail then return false,"The fuel line is still on it" end
  if id=="dual" and b.size>0 then return false,"The blower is still on it" end
 end
 local _,top=M.top(d)
 if not id or d.loc[id]~=0 then return false,"Part not fitted" end
 if not top and M.intakes[id] then
   local why=M.neck142(d)
   if why then return false,why end
   local left=8-railCount(d,0)
   if left>0 then return false,left..(left==1 and " intake bolt still tight" or " intake bolts still tight") end
 elseif not top and M.seals[id] then
   if M.manifold(d) then return false,"Remove the manifold first" end
 elseif id~=top then return false,"Remove the part above first" end
 if id=="nut" and d.wing>0 then return false,"Loosen the wing nut first" end
 if M.defs[id] and (d.links.fuel or d.links.throttle or d.links.vacuum) then
   local pending={}
   for _,k in ipairs({"fuel","throttle","vacuum"}) do if d.links[k] then pending[#pending+1]=k end end
   return false,"Disconnect "..table.concat(pending,", ")
 end
 if M.defs[id] and not M.all(d,0) then
  local left=0
  for _,n in ipairs(d.bolts) do if n>0 then left=left+1 end end
  return false,left..(left==1 and " carb nut still tight" or " carb nuts still tight").."   /   1/2 in"
 end
 for _,n in pairs(d.loc) do if n==-1 then return false,"Free your hands first" end end
 d.loc[id]=-1
 if id=="dual" and shadetree_performance and shadetree_performance.blower186 then shadetree_performance.blower186.sync(d) end
 return true
end
function M.turn(d,i,delta,size)
 local spec=i==0 and M.fasteners.wing or M.fasteners.flange
 local t=M.top(d)
 if (delta~=1 and delta~=-1) or not integer(i,0,spec.count) then return false,"Invalid turn" end
 if i==0 then
   if t~=5 then return false,"Wing nut missing" end
   d.wing=math.max(0,math.min(spec.turns,d.wing+delta))
 else
   if t~=1 or not size and d.loc.ratchet~=-1 then return false,"Expose the carb and pick up the ratchet" end
   if size and size~="1/2" or not size and d.socket~=spec.socket then return false,"Wrong socket • use 1/2 in  [I]" end
   d.bolts[i]=math.max(0,math.min(spec.turns,d.bolts[i]+delta))
 end
 return true
end
function M.turnRail(d,i,delta,size)
 if not integer(i,1,8) or (delta~=1 and delta~=-1) then return false,"Invalid turn" end
 if M.top(d)~=0 or not M.manifold(d) or not size and d.loc.ratchet~=-1 then
   return false,"Expose the intake and pick up the ratchet"
 end
 if size and size~="9/16" or not size and d.socket~=3 then return false,"Wrong socket • use 9/16 in  [I]" end
 d.rail[i]=math.max(0,math.min(3,d.rail[i]+delta))
 return true
end
function M.connect(d,k)
 if k=="fuel" and d.service.stage~="vehicle" then return false,"Reinstall the engine first" end
 local l=d.links
 if l[k]==nil then return false,"Unknown fitting" end
 if k=="pump" then
   if not l.pump and d.aux and d.aux.fitted.pump==0 and not (shadetree_efi120 and shadetree_efi120.replaces(d,"pump")) then return false,"Fit a fuel pump first" end
   if l.fuel then return false,"Release carb end first" end
 elseif not M.installed(d) then return false,"Fit a carb first"
 elseif k=="fuel" and not l.pump then return false,"Fit the fuel pump first" end
 l[k]=not l[k]
 return true
end
-- The stand supplies its own fuel, cooling and throttle connections, but
-- never a virtual ignition system, valvetrain or induction assembly.
local function coreFault(d,bench,inspect806)
 return shadetree_bottom.fault(d.bottom) or serviceFault(d.service,bench,inspect806) or shadetree_top.fault(d.top,not bench)
   or (shadetree_front1100 and shadetree_front1100.fault(d,not bench))
   or (shadetree_efi120 and shadetree_efi120.fault(d))
   or (shadetree_parts120 and shadetree_parts120.fault(d,not bench))
   or (shadetree_accessories and shadetree_accessories.fault(d,not bench))
   or (shadetree_performance and shadetree_performance.fault(d))
   or (shadetree_engineering and shadetree_engineering.report(d).issue)
end
-- The starter can still spin a complete engine with an open deck.
function M.lowCompression142(d)
 local t=d.top
 for b=1,2 do
  if t.head[b]>0 and not t.gasket[b] then return "Uneven compression   /   No fire" end
 end
end
function M.testFault(d,allowOpenCovers)
 local why=shadetree_metering900 and shadetree_metering900.fault(d) or coreFault(d,true,allowOpenCovers)
 if why then return why end
 if not M.manifold(d) then return "Fit intake manifold" end
 if d.bay1000 and d.systems and d.systems.fitted.thermostat==0 then return "Fit the thermostat housing" end
 if not M.installed(d) then return "Fit carburetor first" end
 local dead,reason=M.sparkStatus(d)
 if dead>=4 then return "Turns over   /   No fire" end
 if d.service.stage=="stand" then
  local b=d.bottom
  if not b.pump or not b.pickup or not b.filter or (b.filterTurns090 or 3)<3 or b.oil<2 then return "Check oil supply before sweep" end
  if M.effect(d)>0 or railCount(d,3)<8 then return "Tighten carb and manifold before sweep" end
  if not seal(d,-1) or not seal(d,1) then return "Fit both intake gaskets before sweep" end
 end
 return M.lowCompression142(d)
end
function M.fault(d,inspect806)
 local fault=(shadetree_catalog900 and shadetree_catalog900.fault(d)) or (shadetree_metering900 and shadetree_metering900.fault(d)) or coreFault(d,false,inspect806) or (shadetree_systems and shadetree_systems.fault(d))
 if fault then return -1,false,fault end
 if not M.manifold(d) then return -1,false,"Intake missing" end
 if not M.installed(d) then return -1,false,"Carb missing" end
 local l=d.links
 if not l.fuel then return -1,not l.throttle,"No fuel supply" end
 local compression=M.lowCompression142(d)
 if compression then return -1,not l.throttle,compression end
 local dead,why=M.sparkStatus(d)
 if dead>0 then return dead>=4 and -1 or 10+dead,not l.throttle,why end
 local loose=M.effect(d)
 local bolts=8-railCount(d,3)
 local leaks=loose+(l.vacuum and 0 or 1)+math.min(3,bolts)
 local left,right=seal(d,-1),seal(d,1)
 if not left or not right then
   local bank=left and "R" or right and "L" or "L + R"
   return math.min(5,leaks+2),not l.throttle,"Missing intake gasket "..bank
 end
 local cool=shadetree_systems and shadetree_systems.cool550
 local aged=cool and ((cool.intake(d,1) and 1 or 0)+(cool.intake(d,2) and 1 or 0)) or 0
 if aged>0 then return math.min(5,leaks+aged*2),not l.throttle,"Tired intake gasket" end
 if bolts>0 then return math.min(5,leaks),not l.throttle,"Loose intake bolts: "..bolts end
 if not l.vacuum then return leaks,not l.throttle,"Vacuum leak" end
 if not l.throttle then return loose,true,"Linkage off / idle only" end
 local blower=shadetree_performance and shadetree_performance.blower186 and shadetree_performance.blower186.rough(d) or 0
 if shadetree_performance and shadetree_performance.wet186 then blower=blower+shadetree_performance.wet186.rough(d) end
 if blower>0 then return math.min(5,loose+blower),false,"Vacuum leak" end
 if loose>0 then return loose,false,"Loose nuts: "..loose end
 return 0,false
end
function M.effect(d)
 local id=M.installed(d)
 if not id then return -1,"stock",1 end
 local loose=0
 for _,t in ipairs(d.bolts) do if t<3 then loose=loose+1 end end
 local item=d.owned[id]
 local factor=(shadetree_efi120 and shadetree_efi120.installed(d) and 1 or ({.87,1,.93})[item.jet])*(.70+.003*item.condition)
 return loose,M.defs[id].profile,factor*sparkScale(d)*engine186.power(d)
end
function M.describe(d,id)
 local item=d.owned[id]
 local t=d.top
 local build=(t.cam~=1 or t.head[1]~=1 or t.head[2]~=1 or t.offset~=0) and string.format(" / Cam %d H%d+%d tooth %+d",t.cam,t.head[1],t.head[2],t.offset) or ""
 if d.catalog900 and id=="quad" and shadetree_catalog900 then
  local x=shadetree_catalog900.spec(d)
  if x and not x.blower and (x.carbId~=1 or x.intakeId~=1) then build=build.." / "..x.carb.." / "..x.intakeName end
 end
 return ((d.bottom.stroke~=3.51 or d.bottom.bore~=4) and string.format("%.0f ci / ",shadetree_bottom.spec(d.bottom).ci) or "")..M.defs[id].title.."  "..item.serial.."  /  "..item.condition.."%  /  "..(shadetree_efi120 and shadetree_efi120.installed(d) and "EFI" or M.jets[item.jet])..(d.spark.timing~=10 and " / "..d.spark.timing.." deg BTDC" or "")..build
end
return M
