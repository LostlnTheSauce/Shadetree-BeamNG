-- Second engine on the stand while the installed motor keeps driving.
-- Save record {serial=n} lives in business.stand1000 (or d.stand1000 when the
-- save has no business). nil on legacy saves, which stay valid. A serial that
-- has since been swapped in or salvaged simply reads as no selection.
--  M.valid(d)      true when the record is nil or well formed
--  M.rows(d)       one row per rack engine, selected flag on the chosen one
--  M.buy(d,i)      choose rack entry i as the stand project (no charge)
--  M.selected(d)   rack serial or nil
--  M.project(d)    editable copy of the rack entry with globals from active d
--  M.commit(d,x)   validate and write the edited projection back into the rack
--  M.stop(d)       clear the selection
local M={}
-- Projected engines share the customer's ledger, but never the rack.
-- A projection must not be reconciled as though every engine vanished.
local projections=setmetatable({},{__mode="k"})
function M.isProjection(d) return projections[d]==true end
-- Must match shadetree_fleet globals: these stay with the save, not the engine.
local globals={sheets900=true,vehicle600=true,bins=true,business=true,parcel=true,garage=true,eta=true,rack=true,nextSerial=true,tool=true,ship=true,scrap=true}
local function int(x,l,h) return type(x)=="number" and x%1==0 and x>=l and x<=h end
local function clone(t)
 if type(t)~="table" then return t end
 local copy={}
 for k,v in pairs(t) do copy[k]=clone(v) end
 return copy
end
local function home(d)
 return type(d.business)=="table" and d.business or d
end
-- A business opened after selecting still finds the old top level record.
local function record(d)
 if type(d)~="table" then return nil end
 return home(d).stand1000 or d.stand1000
end
local function sound(r)
 if r==nil then return true end
 if type(r)~="table" or not int(r.serial,1,2147483647) then return false end
 for k,v in pairs(r) do if k~="serial" and not (k=="parked140" and v==true) then return false end end
 return true
end
function M.valid(d)
 if type(d)~="table" then return false end
 return sound(d.stand1000) and (type(d.business)~="table" or sound(d.business.stand1000))
end
local function find(d,serial)
 if type(d.rack)~="table" then return nil end
 for i=1,#d.rack do
  local item=d.rack[i]
  if type(item)=="table" and item.serial==serial then return i,item end
 end
end
function M.selected(d)
 if not M.valid(d) then return nil end
 local r=record(d)
 if not r or r.parked140 or r.serial==d.serial or not find(d,r.serial) then return nil end
 return r.serial
end
-- The project never leaves the rack array. Marking it parked keeps its
-- exact slot (even beyond the three displays) without triggering walk-up.
function M.park140(d,serial)
 if not serial or M.selected(d)~=serial then return false end
 record(d).parked140=true
 return true
end
function M.parked140(d)
 local r=record(d)
 if r and r.parked140 and r.serial~=d.serial then return find(d,r.serial) end
end
function M.rows(d)
 local out={}
 if not M.valid(d) or type(d.rack)~="table" then return out end
 local sel=M.selected(d)
 for i=1,#d.rack do
  local item=d.rack[i]
  out[#out+1]={name=string.format("#%04d  %s",item.serial,item.projectName),spec="Rack "..i,
   tip=item.serial==sel and "Selected   /   Use the blue stand head to mount" or "Select for the engine stand",action=item.serial==sel and "Selected" or "Select",
   price=0,mesh="longblock",serial=item.serial,selected=item.serial==sel}
 end
 return out
end
function M.buy(d,i)
 if not M.valid(d) or not shadetree_fleet.valid(d) then return false,"Check engine rack" end
 local item=int(i,1,2147483647) and d.rack[i]
 if not item then return false,"Choose a stored engine" end
 d.stand1000=nil
 home(d).stand1000={serial=item.serial}
 return true,string.format("#%04d selected   /   E at the blue stand head",item.serial)
end
-- The rack has three visible cradles. Further projects can be selected on
-- the laptop. Mount either selection at the actual stand's rotating head.
function M.target090(S,eye,f)
 if not S or not S.loft130 or not S.rear1000 or not S.centre or not S.data or not S.data.service
   or S.truck700 or S.grip10 or S.hand or S.carry or S.spray or S.under and shadetree_direct1000.tied192(S) or S.lifting or S.live062
   or S.hoist140 or S.settling or S.test806 or S.coach or S.cellOrigin or S.measure
   or S.roll070 or S.crank060 or S.basin070 or S.maintenance or S.diagnosis or S.computer or S.tools
   or S.tripod070 or S.fluids1000 and S.fluids1000.held then return end
 local d=S.data
 if S.primary1000 then
  if d.service.stage~="stand" or d.service.index~=0 then return end
 elseif d.service.stage~="vehicle" or not d.rack or #d.rack==0 then return end
 local function hit(x,y,z,r)
  local v=S.centre+S.rot*vec3(x,y,z)-eye
  local a=v:dot(f)
  return a>.05 and a<2.15 and (v-f*a):length()<r
 end
 local main=S.primary1000 or d
 local selected=M.selected(main)
 local loaded=S.primary1000 or selected and shadetree_workshop and shadetree_workshop.onStand120 and shadetree_workshop.onStand120(selected)
 -- Rubber grip on the aisle end of the first red engine cradle.
 if hit(-5.28,-4.18,.566,.118) then
  if loaded and selected then return -2,string.format("E   Return engine #%04d to rack",selected) end
  local _,last=M.parked140(main)
  if last then return -3,string.format("E   Remount engine #%04d",last.serial) end
 end
 if loaded then return end
 if shadetree_stand and shadetree_stand.roll070 then
  local x,y=shadetree_stand.roll070.coords(S)
  if hit(x,y-.435,.84,.115) then
   local n=M.selected(d)
   if n then return 0,string.format("E   Mount engine #%04d",n) end
   return -1,"E   Choose a rack engine"
  end
 end
 for i=1,math.min(#d.rack,3) do
  if S.objects and S.objects["storedlongblock"..i] and hit(-5.28,-4.54+i*.86,.265,.235) then
   local e=d.rack[i]
   if shadetree_workshop and shadetree_workshop.onStand120 and shadetree_workshop.onStand120(e.serial) then return end
   return i,string.format("E   Select #%04d   /   %s",e.serial,e.projectName)
  end
 end
end
function M.stop(d)
 if type(d)~="table" then return false end
 if record(d)==nil then return false,"No stand project" end
 home(d).stand1000=nil
 d.stand1000=nil
 return true,"Stand cleared"
end
-- The rack entry is deep copied; table globals are shared by reference so
-- cash, bins and parcels behave as on the active engine. The rack itself is
-- replaced by an empty one so fleet swaps and salvage cannot touch it.
function M.project(d)
 local serial=M.selected(d)
 if not serial then return nil end
 local _,item=find(d,serial)
 local x=clone(item)
 x.stand1000=nil
 for k in pairs(globals) do x[k]=d[k] end
 x.rack={}
 if shadetree_parts and shadetree_parts.repair510 then shadetree_parts.repair510.transfer(d,x,true)
  shadetree_parts.repair510.snapshot(x)
  shadetree_parts.repair510.migrate(x,true)
 end
 projections[x]=true
 return x
end
function M.commit(d,x)
 local serial=M.selected(d)
 if not serial then return false,"No stand project" end
 if type(x)~="table" or x.serial~=serial then return false,"Stand project changed" end
 if type(x.rack)~="table" or next(x.rack)~=nil or x.nextSerial~=d.nextSerial then return false,"Use the rack from the active engine" end
 local i=find(d,serial)
 local entry={}
 for k,v in pairs(x) do if not globals[k] and k~="stand1000" then entry[k]=clone(v) end end
 -- Save a rotated workpiece upright on the rack. The live stand keeps its angle.
 if entry.service and entry.service.stage=="stand" and int(entry.service.index,0,7) then entry.service.index=0 end
 local c={}
 for k,v in pairs(d) do c[k]=v end
 for k in pairs(globals) do if k~="rack" and k~="nextSerial" then c[k]=x[k] end end
 c.rack={}
 for j=1,#d.rack do c.rack[j]=d.rack[j] end
 c.rack[i]=entry
 if projections[x] and shadetree_parts and shadetree_parts.repair510 then shadetree_parts.repair510.commit(c,entry,x) end
 local ok,valid=pcall(shadetree_assembly.valid,c)
 if not ok or not valid then return false,"Free your hands and settle the stand project" end
 for k in pairs(globals) do if k~="rack" and k~="nextSerial" then d[k]=x[k] end end
 d.bay1000,d.delivery170=c.bay1000,c.delivery170
 d.rack[i]=entry
 if projections[x] and shadetree_parts and shadetree_parts.repair510 then shadetree_parts.repair510.snapshot(x) end
 return true,string.format("#%04d  %s saved",entry.serial,entry.projectName)
end
return M
