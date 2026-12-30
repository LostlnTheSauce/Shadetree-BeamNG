-- In-car launch controls for the workshop car (0.12.0). One Launch mode
-- switch and one Launch button: hold the button to stage, let go to launch.
--   off      the button does nothing. Legacy stgChassis line lock and
--            two-step keep working exactly as before.
--   burnout  holding the button traps front brake pressure (line lock).
--   launch   holding the button engages the native transbrake on the Drag
--            4-speed auto and the two-step limiter, whichever are fitted.
-- The vehicle side (stgRace120) owns every hold and drops it on button up,
-- reset, unload, mode change, speed, gear, seat and a timeout. This module
-- only decides what the car owns and remembers the switch position.
-- Every dependency is optional so legacy saves and fixtures still load.
local M={}
M.version=1
local modes={"off","burnout","launch"}
local known={off=true,burnout=true,launch=true}
local names={off="Off",burnout="Burnout / line lock",launch="Launch"}
M.modes=modes
M.names=names
local DRAG=5 -- undercar gearbox 5, Drag 4-speed auto (barstow_transmission_4A_drag)
local function tab(x) return type(x)=="table" and x or nil end
local function car(d)
 local b=tab(d) and tab(d.business)
 return b and tab(b.car500)
end
local track186=extensions and require("stgTrack186") or dofile("mod/lua/common/stgTrack186.lua")
local function running(d)
 local v=tab(d) and tab(d.vehicle600)
 return v and tab(v.running)
end
local function owns(r,k)
 local t=r and tab(r.track)
 return t~=nil and tab(t.own)~=nil and t.own[k]==true,t~=nil and tab(t.own)~=nil and t.own[k]==true and track186.fitted(r,k)
end
local function rpm(r)
 local x=r and tab(r.track) and r.track.launch
 if type(x)~="number" or x~=x then return 4500 end
 return math.max(2500,math.min(6500,math.floor(x+.5)))
end
-- What the car physically has. Each entry is true or a reason string.
function M.capability(d)
 local c,r=car(d),running(d)
 local cap={}
 if not c then cap.transbrake="No workshop driveline"
 elseif c.gearbox~=DRAG then cap.transbrake="Needs the Drag 4-speed auto"
 elseif (c.converter or 0)==0 then cap.transbrake="Fit a torque converter"
 elseif (c.shaft or 0)==0 then cap.transbrake="Fit the driveshaft"
 else cap.transbrake=true end
 local paid,on=owns(r,"lineLock")
 if not paid then cap.lineLock="Order the line lock"
 elseif not on then cap.lineLock="Bolt the line lock on"
 elseif (tab(r.parts) and r.parts.master or 0)==0 or tab(r.loose) and r.loose.master then cap.lineLock="Fit the master cylinder"
 elseif r.fluid==false then cap.lineLock="Fill the master cylinder"
 elseif tab(r.air) and (r.air[1] or r.air[2]) then
  cap.lineLock="Bleed "..(r.air[1] and r.air[2] and "both front brakes" or r.air[1] and "front left" or "front right")
 else cap.lineLock=true end
 paid,on=owns(r,"twoStep")
 cap.twoStep=on or paid and "Bolt the two-step on" or "Order the two-step"
 cap.manual=c~=nil and type(c.gearbox)=="number" and c.gearbox>=1 and c.gearbox<=3
 cap.rpm=rpm(r)
 return cap
end
local function allowed(cap,m)
 if m=="off" then return true end
 if m=="burnout" then return cap.lineLock==true end
 if m=="launch" then return cap.transbrake==true or cap.twoStep==true end
 return false
end
-- The saved switch position. A mode the car can no longer use reads as off.
function M.mode(d)
 local s=tab(d) and tab(d.race120)
 local m=s and known[s.mode] and s.mode or "off"
 if not allowed(M.capability(d),m) then return "off" end
 return m
end
-- UI rows: one per switch position, with the reason when locked.
function M.rows(d)
 local cap,now=M.capability(d),M.mode(d)
 local rows={}
 for _,m in ipairs(modes) do
  local why
  if m=="burnout" and cap.lineLock~=true then why=cap.lineLock end
  if m=="launch" and not allowed(cap,m) then
   why=cap.manual and cap.twoStep or cap.transbrake.."  /  "..cap.twoStep
  end
  rows[#rows+1]={mode=m,name=names[m],selected=m==now,locked=why~=nil,why=why,tip=M.describe(d,m)}
 end
 return rows
end
-- Plain-language description of what holding the Launch button does.
function M.describe(d,m)
 local cap=M.capability(d)
 m=m or M.mode(d)
 if m=="burnout" then
  return "Hold Launch to lock the front brakes, then throttle. Let go to roll."
 elseif m=="launch" then
  local parts={}
  if cap.transbrake==true then parts[#parts+1]="transbrake holds the car in gear" end
  if cap.twoStep==true then parts[#parts+1]="two-step holds "..cap.rpm.." rpm" end
  local how=cap.transbrake==true and "Hold Launch in Drive, bring up the revs, let go to launch."
   or cap.manual and "Hold Launch with the clutch in, let go and drop the clutch."
   or "Hold Launch and the foot brake, let go of both to launch."
  return how.."  ("..table.concat(parts,", ")..")"
 end
 return "Launch button inactive. Pit-laptop line lock and two-step work as before."
end
function M.setMode(d,m)
 if not known[m] then return false,"Unknown launch mode" end
 local cap=M.capability(d)
 if not allowed(cap,m) then
  return false,m=="burnout" and cap.lineLock or (cap.manual and cap.twoStep or cap.transbrake)
 end
 if type(d)~="table" then return false,"No save" end
 if m=="off" then d.race120=nil else d.race120={mode=m} end
 return true,"Launch mode   "..names[m]
end
-- Steps to the next usable position and wraps to off.
local function driverCommand(command)
 local v=be and be:getPlayerVehicle(0)
 if not v then return false,"Enter the workshop car" end
 v:queueLuaCommand(command)
 return true
end
function M.hold(on)
 return driverCommand(on==true and "if stgRace120 then stgRace120.hold(true) end" or "if stgRace120 then stgRace120.hold(false) end")
end
function M.cycle(d)
 if d==nil then return driverCommand("if stgRace120 then stgRace120.cycle() end") end
 local cap,now=M.capability(d),M.mode(d)
 local i=1
 for j,m in ipairs(modes) do if m==now then i=j end end
 for _=1,#modes do
  i=i%#modes+1
  if allowed(cap,modes[i]) then return M.setMode(d,modes[i]) end
 end
 return M.setMode(d,"off")
end
function M.valid(d)
 if type(d)~="table" or d.race120==nil then return true end
 local s=d.race120
 if type(s)~="table" or not known[s.mode] or s.mode=="off" then return false end
 for k in pairs(s) do if k~="mode" then return false end end
 return true
end
-- Packet for stgRace120.set. Hardware the GE side can't vouch for is off.
function M.packet(d)
 local cap=M.capability(d)
 return {v=M.version,mode=M.mode(d),brake=cap.transbrake==true,lock=cap.lineLock==true and track186.works(d,"lineLock"),
  launch=cap.twoStep==true and track186.works(d,"twoStep") and cap.rpm or 0,manual=cap.manual==true}
end
function M.command(d)
 local p=M.packet(d)
 return string.format("if not stgRace120 then extensions.load('stgRace120') end;if stgRace120 then stgRace120.set({v=%d,mode=%q,brake=%s,lock=%s,launch=%d,manual=%s}) end",
  p.v,p.mode,tostring(p.brake),tostring(p.lock),p.launch,tostring(p.manual))
end
M.clearCommand="if stgRace120 then stgRace120.set(nil) end"
-- Vehicle id -> save, so an in-car switch flip can be remembered.
local bound=setmetatable({},{__mode="v"})
local live={}
function M.push(d,veh)
 if not veh or type(veh.queueLuaCommand)~="function" then return false end
 local id=type(veh.getID)=="function" and veh:getID()
 if id then bound[id]=d end
 veh:queueLuaCommand(M.command(d))
 return true
end
function M.clear(veh)
 if not veh or type(veh.queueLuaCommand)~="function" then return end
 local id=type(veh.getID)=="function" and veh:getID()
 if id then bound[id]=nil;live[id]=nil end
 veh:queueLuaCommand(M.clearCommand)
end
-- Called by stgRace120 when the in-car switch moves.
function M.switched(id,m)
 local d=bound[id]
 if not d or not known[m] then return false end
 return M.setMode(d,m)
end
-- Called by stgRace120 on every state change. Read with M.status(id).
function M.report(id,s)
 if type(id)~="number" or type(s)~="table" then return end
 live[id]=s
 local f=rawget(_G,"guihooks")
 if f and f.trigger then f.trigger("stgRace120",{id=id,state=s}) end
end
function M.status(id) return live[id] end
-- Short HUD line for the current car.
function M.label(id)
 local s=live[id]
 if not s or s.mode=="off" then return end
 local held={}
 if s.lock then held[#held+1]="LINE LOCK" end
 if s.brake then held[#held+1]="TRANSBRAKE" end
 if s.limit then held[#held+1]="TWO-STEP" end
 if #held>0 then return table.concat(held," + ").."   /   let go of Launch to release" end
 return names[s.mode].."   /   hold Launch to stage"..(s.event and s.event~="" and "   ("..s.event..")" or "")
end
return M
