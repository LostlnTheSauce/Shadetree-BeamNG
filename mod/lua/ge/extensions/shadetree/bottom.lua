-- 353 workshop dimensions in inches. Oil is US quarts, coolant is percent.
-- A rod and piston travel through the deck as a unit. Installation includes
-- matched bearings, pins and rings. Original caps and accessories stay local.
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
M.phase={0,90,270,180}
M.torque={mainBolt=90,rodBolt=45,panBolt=12,pumpBolt=40,pickupBolt=25}
-- Shown at each stop, in ft-lb. The pan is only run tight.
local shown={mainBolt={0,20,45,65},rodBolt={0,10,20,35}}
function M.stop(k,n)
 local s=shown[k]
 return s and s[n+1].." / "..s[4].." ft-lb" or n.."/3"
end
M.products={
 {"353 rebuild kit",775,"4.000 bore / 3.510 stroke","Factory crank, eight rods and dished pistons"},
 {"383 stroker kit",1590,"4.030 bore / 3.750 stroke","Bore and clearance block first. Includes eight rods and pistons"},
 {"353 cast crank",249,"3.510 stroke","Factory replacement"},
 {"383 forged crank",899,"3.750 stroke","Requires stroker clearancing and shorter pin height"},
 {"Factory rods",225,"5.700 / set of eight","With 1.550 stock or 1.430 stroker pin height"},
 {"Long H-beam rods",495,"6.000 / set of eight","Use 1.130 pin height with 3.750 stroke"},
 {"353 dish pistons",301,"4.000 / 1.550 pin / 7 cc","Standard bore, 5.700 rods and 3.510 stroke"},
 {"383 dish pistons",466,"4.030 / 1.430 pin / 7 cc","Overbore, 5.700 rods and 3.750 stroke"},
 {"383 flat pistons",485,"4.030 / 1.430 pin / 3 cc","Flat crown with reliefs for higher compression"},
 {"Long rod pistons",510,"4.030 / 1.130 pin / 7 cc","For 6.000 rods and 3.750 stroke"},
 {"358 dish pistons",345,"4.030 / 1.550 pin / 7 cc","Overbore with stock stroke and rods"},
 {"327 forged crank",879,"3.250 stroke / forged steel","Use 6.000 rods and 1.380 pin height for a free-revving short stroke"},
 {"408 forged crank",1175,"4.000 stroke / forged steel","Clearance the block. Match to 6.000 rods and 1.005 pins."},
 {"327 flat pistons",514,"4.000 / 1.380 pin / 3 cc","Forged crown for 3.250 stroke with long rods"},
 {"408 flat pistons",640,"4.030 / 1.005 pin / 3 cc","High compression. Check chamber volume and fuel grade."},
 {"408 blower pistons",674,"4.030 / 1.005 pin / 22 cc","Deep forged dish leaves room for boost"},
 {"353 flat pistons",426,"4.000 / 1.550 pin / 3 cc","Use stock stroke and rods for a compression bump"}
}
M.services={
 {"Block inspection",75,"Measure bore, deck and piston clearance","Select to inspect the active project"},
 {"Bore and hone",325,"4.030 finished diameter","Permanent. Strip block first"},
 {"Stroker clearance",200,"Clear for 3.750 or 4.000 stroke","Permanent. Strip block first"},
 {"Deck block",175,"Remove .010 once","Permanent. Verify crown height before assembly"},
 {"Balance rotating group",300,"Crank, rods and pistons","Fit and torque all caps first"},
 {"Sleeve and line hone",495,"Restore cylinder walls and main tunnel","Strip the block. Bearings, crank and oil pump are separate replacement parts."}
}
for _,rows in ipairs({M.products,M.services}) do
 for _,r in ipairs(rows) do r.name,r.price,r.spec,r.tip=unpack(r) end
end
local kits={{3,5,7},{4,5,8}}
local cranks={[3]=3.51,[4]=3.75,[12]=3.25,[13]=4}
local rods={[5]=5.7,[6]=6}
local crowns={[7]={4,1.55,7},[8]={4.03,1.43,7},[9]={4.03,1.43,3},[10]={4.03,1.13,7},[11]={4.03,1.55,7},
 [14]={4,1.38,3},[15]={4.03,1.005,3},[16]={4.03,1.005,22},[17]={4,1.55,3}}
M.cranks,M.crowns,M.rods=cranks,crowns,rods
local parts={"crank","pan","panSeal","pump","pickup","filter","frontSeal","rearSeal","flywheel"}
local arrays={main=5,piston=8,rodCap=8,rodBolt=16,mainBolt=10,panBolt=8}
-- 1.8.6: two bolts hold the oil pump to the rear main cap and one holds the
-- pickup bracket. Saves without the list have them tight.
local extra={pumpBolt=2,pickupBolt=1}
local holds={pumpBolt="pump",pickupBolt="pickup"}
function M.bolt186(b,k,i)
 if not extra[k] then return b[k] and b[k][i] end
 if not b[holds[k]] or i<1 or i>extra[k] then return end
 return b[k] and b[k][i] or 3
end
local function number(n,l,h) return type(n)=="number" and n>=l and n<=h end
local function int(n,l,h) return number(n,l,h) and n%1==0 end
local function all(a,v)
 for _,n in ipairs(a) do if n~=v then return false end end
 return true
end
local function inventory(b)
 for i,k in ipairs(kits) do
   b.stock[i]=math.min(b.stock[k[1]],math.floor(b.stock[k[2]]/8),math.floor(b.stock[k[3]]/8))
 end
end
function M.spec(b,chamber)
 local area=math.pi*b.bore^2/4
 local gap=b.deck-b.stroke/2-b.rod-b.pin
 local swept=area*b.stroke
 local volume=(area*gap+math.pi*4.1^2*.039/4)*16.387064+(chamber or 76)+b.dish
 return {ci=swept*8,cr=1+swept*16.387064/volume,deckGap=gap,clearance=gap+.039}
end
function M.new(style)
 local full=style~="bare"
 local race=style=="383"
 local kit=race and 2 or 1
 local b={bore=race and 4.03 or 4,deck=9.025,angle=0,oil=full and 5 or 0,coolant=full and 100 or 0,wear=0,
   balanced=full,clearanced=race,forged=race,stock={},selected=kit,crankId=kits[kit][1],rodId=5,pistonId=kits[kit][3],
   wantCrank=kits[kit][1],wantRod=5,wantPiston=kits[kit][3],rod=5.7,dish=7,stroke=race and 3.75 or 3.51,pin=race and 1.43 or 1.55}
 for i=1,#M.products do b.stock[i]=0 end
 for _,k in ipairs(parts) do b[k]=full end
 for k,n in pairs(arrays) do
   b[k]={}
   for i=1,n do b[k][i]=M.torque[k] and (full and 3 or 0) or full end
 end
 return b
end
local function pairZero(a,i) return a[2*i]==0 and a[2*i-1]==0 end
-- BeamNG JSON can parse 1.430 as 1.43000000000000016. Restore
-- thousandth-inch dimensions only when within decimal roundoff.
local dimensionKeys={"pin","rod","stroke","bore","deck"}
function M.valid(b)
 if type(b)=="table" then
  if b.petcockOpen~=nil and b.petcockOpen~=true or b.filterGone090~=nil and (b.filterGone090~=true or b.filter) then return false end
  if b.dry090~=nil and (b.dry090~=true or not b.filter) then return false end
  if b.drainTurns096~=nil and (b.drainOpen or not int(b.drainTurns096,1,2)) then return false end
  if b.filterTurns090~=nil and (not b.filter or not int(b.filterTurns090,0,3)) then return false end
 end
 if type(b)=="table" and b.fold096~=nil and shadetree_health and shadetree_health.validFold096 and not shadetree_health.validFold096(b.fold096) then return false end
 if type(b)=="table" and b.bend056~=nil then
  if type(b.bend056)~="table" or #b.bend056~=8 then return false end
  for i=1,8 do local w=b.bend056[i];if type(w)~="number" or not (w>=0 and w<=100) then return false end end
  for i in pairs(b.bend056) do if type(i)~="number" or i%1~=0 or i<1 or i>8 then return false end end
 end
 if type(b)~="table" or not int(b.angle,0,719) or not number(b.oil,0,5) or not number(b.coolant,0,100)
    or not number(b.wear,0,100) or not int(b.selected,1,#M.products) then return false end
 for _,key in ipairs(dimensionKeys) do
   local n=b[key]
   if type(n)=="number" and math.abs(n)<20 then
     local exact=math.floor(n*1000+.5)/1000
     if math.abs(exact-n)<1e-10 then b[key]=exact end
   end
 end
 if (b.bore~=4 and b.bore~=4.03) or (b.deck~=9.025 and b.deck~=9.015) then return false end
 if not cranks[b.crankId] or not rods[b.rodId] or not crowns[b.pistonId]
    or not cranks[b.wantCrank] or not rods[b.wantRod] or not crowns[b.wantPiston] then return false end
 local p=crowns[b.pistonId]
 if b.stroke~=cranks[b.crankId] or b.rod~=rods[b.rodId] or b.pin~=p[2] or b.dish~=p[3] or b.forged~=(b.crankId~=3) then return false end
 if type(b.stock)~="table" or type(b.balanced)~="boolean" or type(b.clearanced)~="boolean" then return false end
 local maxSku=0
 for i in pairs(b.stock) do
   if not int(i,1,#M.products) then return false end
   maxSku=math.max(i,maxSku)
 end
 -- Upgrade complete pre-0.7 stock arrays without repairing partial new ones.
 if maxSku==11 and b.crankId<=11 and b.pistonId<=11 and b.wantCrank<=11 and b.wantPiston<=11 and b.selected<=11 then
   for i=12,#M.products do b.stock[i]=0 end
 end
 for i=1,#M.products do if not int(b.stock[i],0,100000) then return false end end
 for i,k in ipairs(kits) do
   if b.stock[i]~=math.min(b.stock[k[1]],math.floor(b.stock[k[2]]/8),math.floor(b.stock[k[3]]/8)) then return false end
 end
 for _,k in ipairs(parts) do if type(b[k])~="boolean" then return false end end
 for k,n in pairs(extra) do
   if b[k]~=nil then
     if type(b[k])~="table" then return false end
     for i in pairs(b[k]) do if not int(i,1,n) then return false end end
     for i=1,n do if not int(b[k][i],0,3) then return false end end
   end
 end
 for k,n in pairs(arrays) do
   if type(b[k])~="table" then return false end
   for i in pairs(b[k]) do if not int(i,1,n) then return false end end
   for i=1,n do
     if M.torque[k] then
       if not int(b[k][i],0,3) then return false end
     elseif type(b[k][i])~="boolean" then return false end
   end
 end
 if not b.crank and (b.frontSeal or b.rearSeal or b.flywheel or not all(b.main,false) or not all(b.piston,false)) then return false end
 if b.crank and b.stroke>3.51 and not b.clearanced then return false end
 if b.pan and not b.panSeal or not b.pan and (b.oil>0 or not all(b.panBolt,0)) or b.pickup and not b.pump then return false end
 if not all(b.piston,false) and (b.bore~=p[1] or not all(b.mainBolt,3) or M.spec(b).clearance<=0) then return false end
 for i=1,5 do if not b.main[i] and not pairZero(b.mainBolt,i) then return false end end
 for i=1,8 do
   if b.rodCap[i] and not b.piston[i] or not b.rodCap[i] and not pairZero(b.rodBolt,i) then return false end
 end
 return true
end
function M.fault(b)
 if not M.valid(b) then return "Check rotating assembly" end
 if b.wear>=100 then return "Bottom end seized" end
 if not b.crank then return "Missing crankshaft" end
 if not all(b.mainBolt,3) then return "Check main caps and torque" end
 if not all(b.rodBolt,3) then return "Check pistons, rod caps and torque" end
 if not b.flywheel then return "Missing flywheel" end
 if not b.pan or not all(b.panBolt,3) then return "Check pan and bolts" end
end
local function selected(b,i)
 b.selected=i
 if kits[i] then b.wantCrank,b.wantRod,b.wantPiston=unpack(kits[i])
 elseif cranks[i] then b.wantCrank=i
 elseif rods[i] then b.wantRod=i
 else b.wantPiston=i end
end
function M.select(d,i)
 if not d or not M.valid(d.bottom) or not M.products[i] then return false,"Invalid part" end
 selected(d.bottom,i)
 return true,M.products[i][1].." selected"
end
function M.buy(d,i)
 if not d or not M.valid(d.bottom) or not M.products[i] then return false,"Invalid part" end
 local b=d.bottom
 local items=kits[i] or {i}
 for _,id in ipairs(items) do if b.stock[id]>99970 then return false,"Shelf full" end end
 for _,id in ipairs(items) do b.stock[id]=b.stock[id]+(cranks[id] and 1 or 8) end
 selected(b,i)
 inventory(b)
 return true,M.products[i][1].." on rack"
end
function M.machine(d,i)
 if not d or not M.valid(d.bottom) or not M.services[i] then return false,"Invalid service" end
 local b=d.bottom
 if i==1 then
   return true,string.format("Bore %.3f   Deck %.3f   Last geometry %.3f crown gap",b.bore,b.deck,M.spec(b).clearance)
 end
 if not d.service or d.service.stage~="stand" then return false,"Set engine on stand first" end
 if i==5 then
   if not all(b.mainBolt,3) or not all(b.rodBolt,3) then return false,"Finish rotating assembly first" end
   b.balanced=true

 else
   if b.crank or b.pan or b.pump or not d.top or d.top.cam~=0 or not all(d.top.head,0) then return false,"Strip both heads, cam, pan, pump and crank first" end
   if i==6 or i==2 then
     if i==2 and b.bore==4.03 then return false,"Already at 4.030" end
     if d.health then
       for j=17,24 do d.health.damage[j]=0 end
       d.health.rev=d.health.rev%2147483646+1
     end
   end
   if i==6 then b.wear=0
   elseif i==2 then
     b.bore=4.03
   elseif i==3 then
     if b.clearanced then return false,"Already clearanced" end
     b.clearanced=true
   else
     if b.deck==9.015 then return false,"Already decked" end
     b.deck=9.015
   end
 end
 return true,M.services[i][1].." complete"
end

local function toggle(t,k,name)
 t[k]=not t[k]
 return true,name..(t[k] and " fitted" or " stored")
end
local function rotate(b,i)
 -- Lower dead centre for the selected bank keeps the journal accessible.
 b.angle=((i<=4 and -45 or 45)+180-M.phase[(i-1)%4+1])%360
end
-- Optional 1.0 piston bench. Kit mode, old saves and an unloaded module keep 0.9 behaviour.
local function bench(d)
 local P,p=shadetree_pistons1000,d.bottom.pistons1000
 return P and type(p)=="table" and p.kit==false and P or nil
end
-- The placement hint and the actual installation share the same checks.
function M.canFitPiston(d,i,r,p)
 local b=d.bottom
 if b.piston[i] then return false,"Bore occupied   /   Choose an empty bore" end
 if d.top.head[i<=4 and 1 or 2]~=0 then return false,"Remove the head on this bank" end
 if not rods[r] or not crowns[p] then return false,"Check the rod and piston" end
 if not all(b.mainBolt,3) then return false,"Torque all main caps first" end
 if not all(b.piston,false) and (r~=b.rodId or p~=b.pistonId) then return false,"Match the other rods and pistons" end
 local P=bench(d)
 if P then
   local ok,msg=P.ready(d,i)
   if not ok then return false,msg end
 end
 if b.stock[r]==0 or b.stock[p]==0 then return false,"Select stocked rods and pistons" end
 if b.bore~=crowns[p][1] then return false,"Bore does not match piston" end
 local gap=b.deck-b.stroke/2-rods[r]-crowns[p][2]
 if gap+.039<=0 then return false,"Piston hits head / check rod and pin height" end
 if gap>.1 then return false,"Piston too low / check pin height" end
 return true
end
local function piston(d,i)
 local b=d.bottom
 if d.top.head[i<=4 and 1 or 2]~=0 then return false,"Remove the head on this bank" end
 if b.rodCap[i] then return false,"Remove rod cap first" end
 local P=bench(d)
 if b.piston[i] then
   -- The pulled unit returns to the bench assembled. A malformed bench never blocks removal.
   if P and P.valid(d) and bench(d) then
     local c=b.pistons1000.cyl[i]
     c.rod,c.piston,c.bearing=b.rodId,b.pistonId,true
   end
   b.stock[b.rodId]=b.stock[b.rodId]+1
   b.stock[b.pistonId]=b.stock[b.pistonId]+1
 else
   local r,p=b.wantRod,b.wantPiston
   local ok,msg=M.canFitPiston(d,i,r,p)
   if not ok then return false,msg end
   b.rodId,b.pistonId=r,p
   b.rod,b.pin,b.dish=rods[r],crowns[p][2],crowns[p][3]
   b.stock[r]=b.stock[r]-1;b.stock[p]=b.stock[p]-1
 end
 b.balanced=false
 inventory(b);rotate(b,i)
 return toggle(b.piston,i,"Piston and rod "..i)
end
local function crank(d)
 local b=d.bottom
 if not all(b.main,false) then return false,"Remove all main caps first" end
 if b.frontSeal or b.rearSeal or b.flywheel or d.top.crankgear then return false,"Remove sprocket, flywheel and crank seals" end
 if b.crank then
   b.stock[b.crankId]=b.stock[b.crankId]+1
 else
   local id=b.wantCrank
   if b.stock[id]==0 then return false,"Select a stocked crank" end
   if cranks[id]>3.51 and not b.clearanced then return false,"Machine shop / request stroker clearance" end
   b.crankId=id;b.forged=id~=3;b.stroke=cranks[id];b.stock[id]=b.stock[id]-1
 end
 b.balanced=false;b.angle=0;inventory(b)
 local out=b.crank
 local ok,msg=toggle(b,"crank","Crankshaft")
 if out and shadetree_health and shadetree_health.open096 then shadetree_health.open096(d,"crank") end
 return ok,msg
end
local named={mainBolt="Main bolt ",rodBolt="Rod bolt ",panBolt="Pan bolt ",pumpBolt="Oil pump bolt ",pickupBolt="Pickup bracket bolt"}
local function torque(b,k,i,delta)
 local n=(M.bolt186(b,k,i) or 0)+delta
 if delta==0 then return false,"Scroll to turn it" end
 if n<0 or n>3 then return false,"At limit" end
 if extra[k] and not b[k] then
   b[k]={}
   for j=1,extra[k] do b[k][j]=3 end
 end
 b[k][i]=n
 if extra[k] and all(b[k],3) then b[k]=nil end
 return true,named[k]..(k=="pickupBolt" and "" or i).."   "..M.stop(k,n)
end
local rocked=setmetatable({},{__mode="k"})
function M.act(d,key,delta)
 if type(d)~="table" or not M.valid(d.bottom) or type(key)~="string" or not int(delta,-1,1) then return false,"Invalid bottom end action" end
 local b=d.bottom
 if key=="oil" or key=="coolant" then
   if key=="oil" and not b.pan and delta>=0 then return false,"Fit oil pan first" end
   if key=="coolant" and delta>=0 then
     if b.petcockOpen then return false,"Close the coolant drain first" end
     if not d.top or not shadetree_assembly or not shadetree_assembly.jacket118 then return false,"Complete the cooling system first" end
     local ok,msg=shadetree_assembly.jacket118(d)
     if not ok then return false,msg end
   end
   b[key]=delta<0 and 0 or key=="oil" and 5 or 100
   return true,key..(delta<0 and " drained" or " filled")
 end
 local inCar=key=="turn" and shadetree_phase260 and d.service and d.service.stage=="vehicle"
 local below=under180.allows(d,key)
 if key=="crank" and d.service and d.service.stage=="vehicle" and not b.pan then return false,"Pull the engine to lift the crankshaft" end
 if not d.service or not inCar and not below and d.service.stage~="stand" or not d.top then return false,"Use the engine stand" end
 if key=="turn" then
   if not b.crank then return false,"Fit crankshaft first" end
   if b.wear>=100 and b.mainBolt[1]==3 then return false,"Crank jammed. Inspect the journals and main bearings." end
   local step=shadetree_phase260 and shadetree_phase260.profile.step or 15
   -- An older save may carry a non-detent angle. The first turn finds
   -- the next detent in the selected direction, so TDC is always reachable.
   local slot=delta<0 and math.ceil(b.angle/step)-1 or math.floor(b.angle/step)+1
   b.angle=(slot*step)%720
   -- Rock the crank both ways with the cap off. A stretched chain takes up
   -- its slack before the rotor follows.
   local before=rocked[d]
   rocked[d]=delta
   local s=d.spark
   if before and before~=delta and s and s.rotor and s.dist and not s.cap and d.top and d.top.chain then
     local w=d.health and d.health.damage[74] or 0
     return true,"Crank "..b.angle.." deg   /   "..(w>28 and string.format("Rotor waits %.0f deg",2+10*(w-28)/72) or "Rotor follows at once")
   end
   return true,"Crank "..b.angle.." deg"
 end
 local k,n=key:match("^(%a+)([1-9]%d?)$")
 local i=tonumber(n)
 local most=k and (arrays[k] or extra[k])
 if k and (not most or i>most) then return false,"Unknown part" end
 if delta~=0 and not M.torque[k] then return false,"E to fit or remove" end
 if key=="filter" then return toggle(b,key,"Oil filter") end
 if key=="flywheel" or key=="frontSeal" or key=="rearSeal" then
   if not b.crank then return false,"Fit crankshaft first" end
   if key=="frontSeal" and d.top.cover then return false,"Remove timing cover first" end
   if key=="rearSeal" and b.flywheel and not below then return false,"Remove flywheel first" end
   if key=="flywheel" and not b.flywheel and d.bay1000 and shadetree_undercar and not shadetree_undercar.adopt186(d) then
    return false,"No flywheel on the shelf   /   A loose one bolts on from under the car"
   end
   return toggle(b,key,key)
 end
 if k=="panBolt" then
   if not b.pan then return false,"Fit oil pan" end
   return torque(b,k,i,delta)
 end
 if key=="pan" then
   if not all(b.panBolt,0) then return false,"Loosen pan bolts" end
   if not b.panSeal then return false,"Fit pan gasket first" end
   if b.pan then b.oil=0 end
   return toggle(b,key,"Oil pan")
 end
 if b.pan then return false,"Remove oil pan" end
 if key=="panSeal" then return toggle(b,key,"Pan gasket") end
 if key=="pickup" then
   if not b.pump then return false,"Fit pump first" end
   if b.pickup and (b.pickupBolt or d.bay1000) and M.bolt186(b,"pickupBolt",1)>0 then return false,"Its bracket is bolted to the main cap" end
   b.pickupBolt=not b.pickup and d.bay1000 and {0} or nil
   return toggle(b,key,"Pickup")
 end
 if key=="pump" then
   if b.pickup then return false,"Remove pickup first" end
   if b.pump and b.pumpBolt and not all(b.pumpBolt,0) or b.pump and not b.pumpBolt and d.bay1000 then return false,"It is bolted to the rear main cap" end
   b.pumpBolt=not b.pump and d.bay1000 and {0,0} or nil
   return toggle(b,key,"Oil pump")
 end
 if k=="pumpBolt" or k=="pickupBolt" then
   if not b[holds[k]] then return false,"Fit the "..(k=="pumpBolt" and "oil pump" or "pickup").." first" end
   return torque(b,k,i,delta)
 end
 if b.pump or b.panSeal then return false,"Remove pump and pan gasket" end
 if key=="crank" then return crank(d) end
 if not b.crank then return false,"Install crankshaft" end
 if k=="piston" then return piston(d,i) end
 if k=="rodCap" then
   if not b.piston[i] then return false,"Fit rod and piston first" end
   if not pairZero(b.rodBolt,i) then return false,"Loosen both rod bolts" end
   rotate(b,i)
   local out=b.rodCap[i]
   local ok,msg=toggle(b.rodCap,i,"Rod cap "..i)
   if out and shadetree_health and shadetree_health.open096 then shadetree_health.open096(d,"rodCap",i) end
   return ok,msg
 end
 if k=="rodBolt" then
   if not b.rodCap[math.ceil(i/2)] then return false,"Fit rod cap first" end
   return torque(b,k,i,delta)
 end
 if not all(b.piston,false) then return false,"Remove all pistons first" end
 if k=="main" then
   if not pairZero(b.mainBolt,i) then return false,"Loosen both main bolts" end
   return toggle(b.main,i,"Main cap "..i)
 end
 if k=="mainBolt" then
   if not b.main[math.ceil(i/2)] then return false,"Fit main cap first" end
   return torque(b,k,i,delta)
 end
 return false,"Unknown part"
end
return M
