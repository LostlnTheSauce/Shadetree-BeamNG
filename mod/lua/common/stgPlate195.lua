-- 1.9.5: the blower's carb plate lifts off with its carburetors still bolted on.
-- The loose plate carries them in plate195: the rear four-barrel as the ordinary
-- loose carb it would be by itself, how far its nuts are, and the nuts of the
-- front one. On the engine nothing changes, each carb is its own part again.
local M={}
local function roots(d) return d.performance and d.performance.roots end
local function id(i) return "fixr6second"..i end
local function int(n) return type(n)=="number" and n%1==0 and n>=0 and n<=3 end
local function four(t)
 if type(t)~="table" or #t~=4 then return false end
 for i=1,4 do if not int(t[i]) then return false end end
 return true
end
local function sum(t) return t[1]+t[2]+t[3]+t[4] end
local function second(d)
 local t,out=d.bay1000 and d.bay1000.stops120 or {},{}
 for i=1,4 do out[i]=t[id(i)] or 3 end
 return out
end
-- Each carb needs a nut on its studs, or it stays behind when the plate goes up.
function M.held(d)
 local b=roots(d)
 local rear=d.loc.quad==0
 if not b or not b.adapter or not rear and not b.second then return false end
 return (not rear or sum(d.bolts)>0) and (not b.second or sum(second(d))>0)
end
-- What still ties the carbs to the car, or nil.
function M.block(d)
 local b=roots(d)
 if b.rail then return "The fuel line is still on it" end
 if d.loc.quad~=0 then return end
 if d.loc.base==0 then return "The air cleaner is still on top" end
 local e,m=shadetree_efi120,shadetree_metering900
 if e and e.replaces and e.replaces(d,"efiHarness") then return "Unplug the EFI harness first" end
 if m and m.rebuild065 and m.rebuild065.fault(d) then return "Secure the fuel bowls first" end
 local left={}
 for _,k in ipairs({"fuel","throttle","vacuum"}) do if d.links[k] then left[#left+1]=k end end
 if #left>0 then return "Disconnect "..table.concat(left,", ") end
end
-- Carbs off the engine's books. Returns the load and how to undo it.
function M.lift(S)
 local d=S.data
 local b,bay=roots(d),d.bay1000
 if not M.held(d) or M.block(d) then return end
 local load={}
 local old={loc=d.loc.quad,floor=d.floor.quad,bolts={unpack(d.bolts)},second=b.second,equipped=bay.equipped.quad,vacant=bay.vacant094 and bay.vacant094.quad,stops={}}
 if d.loc.quad==0 then
  local v=shadetree_bay1000.stock195(S,"quad")
  v.source=nil
  load.carb,load.bolts=v,{unpack(d.bolts)}
  d.loc.quad,d.floor.quad=-2,{0,0,-.9}
  for i=1,4 do d.bolts[i]=0 end
  bay.equipped.quad=nil
  bay.vacant094=bay.vacant094 or {};bay.vacant094.quad=true
 end
 if b.second then
  load.second=second(d)
  b.second=false
  for i=1,4 do if bay.stops120 then old.stops[i]=bay.stops120[id(i)];bay.stops120[id(i)]=nil end end
 end
 return load,function()
  d.loc.quad,d.floor.quad,b.second=old.loc,old.floor,old.second
  for i=1,4 do d.bolts[i]=old.bolts[i] end
  bay.equipped.quad=old.equipped
  if bay.vacant094 then bay.vacant094.quad=old.vacant end
  for i,n in pairs(old.stops) do bay.stops120=bay.stops120 or {};bay.stops120[id(i)]=n end
 end
end
function M.dress(o,load)
 o.plate195=load
 -- From the underside of the plate to the top of the air horns.
 o.h,o.l=.235,math.max(o.l,.49)
 o.label=load.carb and load.second and "Carb plate with both carburetors" or "Carb plate with carburetor"
end
-- The plate is on its studs. Its carbs are the engine's again.
function M.seat(S,load)
 local d=S.data
 local b,bay=roots(d),d.bay1000
 if load.second then
  b.second=true
  bay.stops120=bay.stops120 or {}
  for i=1,4 do bay.stops120[id(i)]=load.second[i]<3 and load.second[i] or nil end
  if not next(bay.stops120) then bay.stops120=nil end
 end
 if load.carb then
  local key=shadetree_bay1000.key170(bay)
  bay.items[key]=load.carb
  S.grip10=key
  local ok,msg=shadetree_bay1000.fit195(S,load.carb)
  -- Never lost: a carb that does not seat stays in the hands.
  if not ok then return false,msg end
  for i=1,4 do d.bolts[i]=load.bolts[i] end
 end
 d.performance.rev=d.performance.rev%1000000000+1
 S.visualChange=true
 return true
end
-- The front carb is on a loose plate, not on a shelf of its own.
function M.riding(b)
 for _,o in pairs(b and b.items or {}) do if o.plate195 and o.plate195.second then return o end end
end
function M.valid(o,names)
 local t=o.plate195
 if t==nil then return true end
 if type(t)~="table" or not o.sku120 or not o.sku120:match("^r6Adapter") or not t.carb and not t.second then return false end
 if t.second~=nil and not four(t.second) then return false end
 local c=t.carb
 if c==nil then return t.bolts==nil end
 return four(t.bolts) and type(c)=="table" and c.key=="quad" and c.source==nil and type(c.model)=="string" and c.model:match("^[%w_]+$")~=nil and type(c.info)=="table"
end
local stud={{-.083,-.089,.012},{-.083,.089,.012},{.083,-.089,.012},{.083,.089,.012}}
local front={{-.083,.040,.1965},{.083,.040,.1965},{-.083,.200,.1965},{.083,.200,.1965}}
function M.show(id,o,p,q,show)
 local t=o.plate195
 if not t then return end
 local function nuts(name,list,at,levels)
  for i,x in ipairs(list) do
   local seat=at+q*vec3(x[1],x[2],x[3])
   local n=levels[i]
   if name=="rear" then show(name.."Stud"..id.."_"..i,"stud180",seat,q) end
   show(name.."Nut"..id.."_"..i,"flange180",seat+q*vec3(0,0,(3-n)*.0045),quatFromEuler(0,0,n*1.7)*q)
  end
 end
 if t.carb then
  local at=p+q*(o.model=="r6Adapter3" and vec3(0,0,.185) or vec3(0,-.116,.185))
  show("rearCarb"..id,t.carb.model,at,q)
  if t.carb.model~="efiBody120" then show("rearPorts"..id,"ports",at,q) end
  nuts("rear",stud,at,t.bolts)
 end
 if t.second then show("frontCarb"..id,"r6Front",p,q);nuts("front",front,p,t.second) end
end
return M
