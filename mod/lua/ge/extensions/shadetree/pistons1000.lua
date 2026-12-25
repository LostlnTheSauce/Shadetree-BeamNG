-- Level 2 rotating parts. Each cylinder's rod, rod bearing and piston form a
-- bench subassembly before it goes down the bore; the rod cap stays in
-- bottom.rodCap. Rods and pistons are counted from bottom stock and bearings
-- ship with rods, so nothing is duplicated. A missing d.bottom.pistons1000
-- means preassembled kits, which keeps old saves and stock 353/383 ready.
local M={}
local kinds={rod=true,bearing=true,piston=true}
local function int(n,l,h) return type(n)=="number" and n>=l and n<=h and n%1==0 end
local function bottom() return shadetree_bottom end
local function bench(b) local p=b.pistons1000 return p and p.kit==false and p or nil end
-- Racked rods and pistons sent out for balancing on a machine700 work order.
local AWAY="Rods and pistons are at the machine shop"
local function away(d)
 local W=shadetree_machine700
 if not (W and W.busy) then return false end
 local busy,_,pieces=W.busy(d)
 return busy==true and type(pieces)=="table" and pieces.group==true
end
-- Units on the bench, not in the block, holding part id for this kind.
local function count(b,kind,id)
 local n=0
 for j,c in ipairs(b.pistons1000.cyl) do if not b.piston[j] and c[kind]==id then n=n+1 end end
 return n
end
local function spare(b,kind,id) return (b.stock[id] or 0)>count(b,kind,id) end
-- Installed units follow the block. Bench units beyond rack stock return to the rack.
local function sync(b)
 local p=bench(b)
 if not p then return end
 for i,c in ipairs(p.cyl) do
   if b.piston[i] then c.rod,c.piston,c.bearing=b.rodId,b.pistonId,true end
 end
 for _,kind in ipairs({"rod","piston"}) do
   for i=8,1,-1 do
     local c=p.cyl[i]
     local id=c[kind]
     if not b.piston[i] and id~=0 and count(b,kind,id)>(b.stock[id] or 0) then
       c[kind]=0
       if kind=="rod" then c.piston,c.bearing=0,false end
     end
   end
 end
end
local function assembled(d)
 return d.business and d.business.careerSlot==10
end
-- Rack positions identify physical assemblies. Only a filled bore claims
-- a slot. Older saves implicitly use 1..8, including any loose assemblies.
function M.slotFor(d,bore)
 local p=d.bottom.pistons1000
 return p and p.slots and p.slots[bore] or bore
end
function M.boreFor(d,slot)
 for i=1,8 do if M.slotFor(d,i)==slot then return i end end
end
function M.seated(d,slot,bore)
 if not assembled(d) or not slot then return end
 local source=M.boreFor(d,slot)
 if not source or source==bore then return end
 local b=d.bottom
 b.pistons1000=b.pistons1000 or {kit=true}
 local p=b.pistons1000
 p.slots=p.slots or {1,2,3,4,5,6,7,8}
 -- Exchange the two free positions only after the mechanical fit succeeds.
 p.slots[bore],p.slots[source]=slot,p.slots[bore]
end
function M.valid(d)
 local S=bottom()
 local b=type(d)=="table" and d.bottom
 if not S or type(b)~="table" or not S.valid(b) then return false end
 local p=b.pistons1000
 if p==nil then return true end
 if type(p)~="table" or p.kit~=nil and type(p.kit)~="boolean" then return false end
 if p.slots~=nil then
   if type(p.slots)~="table" then return false end
   local seen={}
   for i=1,8 do
     local n=p.slots[i]
     if not int(n,1,8) or seen[n] then return false end
     seen[n]=true
   end
   for i in pairs(p.slots) do if not int(i,1,8) then return false end end
 end
 if p.kit~=false then return true end
 if type(p.cyl)~="table" then return false end
 for i in pairs(p.cyl) do if not int(i,1,8) then return false end end
 for i=1,8 do
   local c=p.cyl[i]
   if type(c)~="table" or not int(c.rod,0,99) or not int(c.piston,0,99) or type(c.bearing)~="boolean" then return false end
   if c.rod~=0 and not S.rods[c.rod] or c.piston~=0 and not S.crowns[c.piston] then return false end
   if c.rod==0 and (c.piston~=0 or c.bearing) then return false end
 end
 -- Old vise slots only reserved stock. Installed units and stowed cargo
 -- have their own records, so retiring these reservations moves no inventory.
 if assembled(d) then b.pistons1000={kit=true} else sync(b) end
 return true
end
-- Switching to the bench unpacks kits as they arrive: assembled while stock lasts.
local function open(b)
 local p=bench(b)
 if p then return p end
 p={kit=false,cyl={}}
 b.pistons1000=p
 for i=1,8 do
   p.cyl[i]=b.piston[i] and {rod=b.rodId,piston=b.pistonId,bearing=true} or {rod=0,piston=0,bearing=false}
 end
 for i=1,8 do
   if not b.piston[i] and spare(b,"rod",b.wantRod) and spare(b,"piston",b.wantPiston) then
     p.cyl[i]={rod=b.wantRod,piston=b.wantPiston,bearing=true}
   end
 end
 return p
end
local function plan(b,c)
 if c.rod~=0 and c.rod~=b.wantRod or c.piston~=0 and c.piston~=b.wantPiston then return "split" end
 if c.rod~=0 and c.bearing and c.piston~=0 then return "split" end
 return "assemble"
end
function M.has(d,i,kind)
 if not M.valid(d) or not int(i,1,8) then return false end
 local b=d.bottom
 if kind=="cap" then return b.rodCap[i] end
 if not kinds[kind] then return false end
 if b.piston[i] then return true end
 if away(d) then return false end
 local p=bench(b)
 if not p then return b.stock[kind=="piston" and b.wantPiston or b.wantRod]>0 end
 if kind=="bearing" then return p.cyl[i].bearing end
 return p.cyl[i][kind]~=0
end
function M.ready(d,i)
 if not M.valid(d) or not int(i,1,8) then return false,"Invalid piston bench" end
 local b=d.bottom
 local p=bench(b)
 if b.piston[i] then return true,"Ready" end
 if away(d) then return false,AWAY end
 if not p then return true,"Ready" end
 local c=p.cyl[i]
 if c.rod==0 then return false,"Set rod "..i.." on the bench" end
 if c.rod~=b.wantRod then return false,"Rod "..i.." does not match the selected rods" end
 if not c.bearing then return false,"Fit rod bearing "..i end
 if c.piston==0 then return false,"Pin piston "..i.." to its rod" end
 if c.piston~=b.wantPiston then return false,"Piston "..i.." does not match the selected pistons" end
 return true,"Piston "..i.." subassembly ready"
end
function M.turn(d,i,kind)
 if d and assembled(d) then return false,"Take the complete piston and rod from the numbered rack" end
 if not M.valid(d) or not int(i,1,8) or not kinds[kind] then return false,"Invalid piston part" end
 local b=d.bottom
 if b.piston[i] then return false,"Remove piston "..i.." from the block first" end
 if away(d) then return false,AWAY end
 local c=open(b).cyl[i]
 if kind=="rod" then
   if c.rod~=0 then
     if c.piston~=0 or c.bearing then return false,"Remove piston and bearing from rod "..i end
     c.rod=0
     return true,"Rod "..i.." on rack"
   end
   if not spare(b,"rod",b.wantRod) then return false,"No spare rods on rack" end
   c.rod=b.wantRod
   return true,"Rod "..i.." on bench"
 end
 if c.rod==0 then return false,"Set rod "..i.." on the bench first" end
 if kind=="bearing" then
   c.bearing=not c.bearing
   return true,"Rod bearing "..i..(c.bearing and " fitted" or " removed")
 end
 if c.piston~=0 then
   c.piston=0
   return true,"Piston "..i.." on rack"
 end
 if not spare(b,"piston",b.wantPiston) then return false,"No spare pistons on rack" end
 c.piston=b.wantPiston
 return true,"Piston "..i.." pinned to rod"
end
-- Laptop rows: 1 kit mode, 2 bench mode, 3..10 cylinder 1..8. Labour is
-- free; rods and pistons are bought through the existing bottom end orders.
local function row(name,spec,tip,active,action)
 return {name,0,spec,tip,name=name,price=0,value="Own labour",spec=spec,tip=tip,active=active,action=action,mesh="piston",lines={name,spec,tip}}
end
-- First bench cylinder that is neither empty nor a complete selected unit.
local function partial(b,p)
 for i,c in ipairs(p.cyl) do
   if not b.piston[i] and (c.rod~=0 or c.bearing or c.piston~=0) and not (c.rod==b.wantRod and c.bearing and c.piston==b.wantPiston) then return i end
 end
end
function M.rows(d)
 if not M.valid(d) then return {} end
 local b=d.bottom
 local S=bottom()
 local p=bench(b)
 if assembled(d) then
   local n=0
   for i=1,8 do if b.piston[i] then n=n+1 end end
   local r=row("Piston and rod assemblies",n.." of 8 installed",away(d) and AWAY or "Take any compatible assembly from PISTONS. Fit it in any empty bore, then fasten the rod cap underneath.",true,"Assembled")
   r.value="Included"
   return {r}
 end
 local out=away(d)
 local t={
   row("Preassembled kits","Rods, bearings and pistons arrive pinned from the parts counter",p and "Use kit assemblies once every bench cylinder is complete or split" or "Active",not p,p and "Use kits" or "Active"),
   row("Bench subassembly","Fit bearings and pin each piston yourself on the parts table",p and "Active" or "Unpack the racked kits onto the rod vises",p~=nil,p and "Active" or "Work on bench")}
 for i=1,8 do
   local spec,tip,action
   if b.piston[i] then spec,tip,action="In block","Remove from the stand first","In block"
   elseif out then spec,tip,action="At the machine shop",AWAY,"Away"
   elseif not p then spec,tip,action="Kit","Choose bench subassembly to split","Kit"
   else
     local c,s=p.cyl[i],{}
     if c.rod~=0 then s[#s+1]=S.products[c.rod].name end
     if c.bearing then s[#s+1]="bearing" end
     if c.piston~=0 then s[#s+1]=S.products[c.piston].name end
     spec=#s>0 and table.concat(s," / ") or "Split"
     local split=plan(b,c)=="split"
     tip=split and "Select to split onto the rack" or "Select to assemble"
     action=split and "Split" or "Assemble"
   end
   t[#t+1]=row("Cylinder "..i.." subassembly",spec,tip,false,action)
 end
 return t
end
function M.buy(d,i)
 if d and assembled(d) then return false,"Take complete assemblies from the PISTONS rack" end
 if not M.valid(d) or not int(i,1,10) then return false,"Invalid row" end
 local b=d.bottom
 if i==1 then
   local p=bench(b)
   local j=p and partial(b,p)
   if j then return false,"Assemble or split cylinder "..j.." first" end
   b.pistons1000={kit=true}
   return true,"Preassembled kits selected"
 end
 if away(d) then return false,AWAY end
 local p=open(b)
 if i==2 then return true,"Bench subassembly selected" end
 local j=i-2
 if b.piston[j] then return false,"Piston "..j.." is in the block" end
 local c=p.cyl[j]
 if plan(b,c)=="split" then
   c.rod,c.piston,c.bearing=0,0,false
   return true,"Cylinder "..j.." split onto the rack"
 end
 if c.rod==0 and not spare(b,"rod",b.wantRod) then return false,"No spare rods on rack" end
 if c.piston==0 and not spare(b,"piston",b.wantPiston) then return false,"No spare pistons on rack" end
 if c.rod==0 then c.rod=b.wantRod end
 if c.piston==0 then c.piston=b.wantPiston end
 c.bearing=true
 return true,"Cylinder "..j.." subassembly ready"
end
return M
