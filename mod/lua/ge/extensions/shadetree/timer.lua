-- Rolling start at 1 mph. Integrate ground speed, independent of wheelspin.
local M={}
local mph=1/.44704
local file="settings/shadetree_runs_v1.json"
local run
local function note(s) require("stgSay193").say(s,6,"shadetree_timer") end
local marks={{"feet60",18.288},{"eighth",201.168},{"quarter",402.336}}
function M.step(r,dt,speed)
 if dt<=0 then return end
 if not r.started then
   if speed* mph<1 then r.speed=speed;return end
   dt=dt*(speed-.44704)/(speed-r.speed)
   r.speed=.44704
   r.started=true
 end
 local old=r.speed
 local dist=(old+speed)*.5*dt
 for _,t in ipairs({30,50,60}) do
   local key="mph"..t
   if not r[key] and speed*mph>=t and old*mph<t then
     r[key]=r.time+dt*(t*.44704-old)/(speed-old)
   end
 end
 for _,m in ipairs(marks) do
   if not r[m[1]] and dist>0 and r.distance+dist>=m[2] then
     local ratio=(m[2]-r.distance)/dist
     r[m[1]]=r.time+dt*ratio
     r[m[1].."Speed"]=(old+(speed-old)*ratio)*mph
   end
 end
 r.distance=r.distance+dist
 r.time=r.time+dt
 r.speed=speed
 if r.quarter then return "complete" end
 if speed<.15 or r.time>60 then return "stopped" end
end
local function finish()
 local r=run
 run=nil
 if not r.mph50 and not r.eighth then note("Short run   /   no time saved");return end
 local ok,h=pcall(jsonReadFile,file)
 if not ok or type(h)~="table" or type(h.runs)~="table" then
   if FS:fileExists(file) then note("Time history unreadable   /   file preserved");return end
   h={runs={}}
 end
 local metric=r.quarter and "quarter" or r.eighth and "eighth" or "mph50"
 local previous
 for i=#h.runs,1,-1 do
   local a=h.runs[i]
   if type(a)=="table" and type(a[metric])=="number" then previous=a[metric];break end
 end
 table.insert(h.runs,r)
 while #h.runs>50 do table.remove(h.runs,1) end
 jsonWriteFile(file,h,true)
 local label=metric=="quarter" and "1/4 mi" or metric=="eighth" and "1/8 mi" or "1–50 mph"
 local delta=previous and string.format("  /  %+.2f s vs last",r[metric]-previous) or ""
 local speed=r[metric.."Speed"]
 note(string.format("%s  /  %s  %.2f s",r.build,label,r[metric])..(speed and string.format("  %.1f mph",speed) or "")..delta)
end
function M.cancel() run=nil end
function M.active() return run~=nil end
function M.arm(id,build)
 if run then run=nil;note("Timer cancelled");return false end
 run={id=id,build=build,speed=0,distance=0,time=0}
 note("Shadetree   /   "..build.."  /  Timer starts at 1 mph")
 return true
end
function M.onUpdate(_,dtSim)
 if not run then return end
 local v=be:getPlayerVehicle(0)
 if not v or v:getID()~=run.id or dtSim>1 then M.cancel();return end
 local speed=v:getVelocity():length()
 local a,b=run.mph50,run.eighth
 if M.step(run,dtSim,speed) then finish()
 elseif not b and run.eighth then note(string.format("1/8 mi  %.2f s   %.1f mph",run.eighth,run.eighthSpeed))
 elseif not a and run.mph50 then note(string.format("1–50 mph  %.2f s",run.mph50)) end
end
M.onClientEndMission=M.cancel
M.onExtensionUnloaded=M.cancel
function M.onVehicleResetted(id) if run and run.id==id then M.cancel() end end
return M
