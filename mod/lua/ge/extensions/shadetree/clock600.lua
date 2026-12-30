-- Workshop calendar in game minutes. Monday=1. Daylight uses the map's solar clock.
local M={}
local weekdays={"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"}
local initial=4*1440+9*60
local function state(d)
 local b=shadetree_business.ensure(d)
 b.time600=b.time600 or {minute=initial,pace=1}
 return b.time600
end
function M.valid(d)
 local c=d.business and d.business.time600
 return c==nil or type(c)=="table" and type(c.minute)=="number" and c.minute>=0 and c.minute<1e10 and c.minute%1==0 and (c.pace==0 or c.pace==1 or c.pace==2)
end
function M.minutes(d) return d and d.business and d.business.time600 and d.business.time600.minute or initial end
function M.hour(d) return (M.minutes(d)%1440)/60 end
function M.day(d) return math.floor(M.minutes(d)/1440)%7+1 end
function M.label(d)
 local m=M.minutes(d)
 return string.format("%s  %02d:%02d",weekdays[M.day(d)],math.floor(m/60)%24,m%60)
end
local before,last,carry=nil,nil,0
local function sky(d,force)
 if not core_environment or not core_environment.getTimeOfDay then return end
 local m=M.host100 or M.preview151 or M.minutes(d)
 if not force and last and math.abs(m-last)<3 then return end
 local current=core_environment.getTimeOfDay()
 if not current then return end
 if not before then before={time=current.time,play=current.play} end
 local v=(m/1440+.5)%1
 if core_environment.getTimeOfDayValueForNormalizedTime then
  v=core_environment.getTimeOfDayValueForNormalizedTime(v,current) or v
 end
 core_environment.setTimeOfDay({time=v,play=false});last=m
end
function M.skip(d,h)
 if type(h)~="number" or not (h>=0 and h<=168) then return false,"Choose up to one week" end
 local c=state(d)
 c.minute=c.minute+math.floor(h*60+.5);carry=0
 sky(d,true)
 return true,M.label(d)
end
-- A guest sees the host's daylight. Their own calendar still runs its own days.
function M.follow100(m)
 if M.host100==m then return end
 M.host100=m
 local _,d=shadetree_workshop.state800()
 if d and d.business then sky(d,m==nil) end
end
function M.fraction805() return carry or 0 end
function M.tick(d,dt)
 if not d or not d.business or not d.business.time600 then return end
 local c=d.business.time600
 carry=carry+math.max(0,math.min(dt,1))*({[0]=0,.25,1})[c.pace]
 if carry>=1 then
  c.minute=c.minute+math.floor(carry);carry=carry%1
  sky(d)
  return c.minute%5==0
 end
 if not last then sky(d) end
end
function M.daylight151(d,m)
 M.preview151=m
 sky(d,true)
end
function M.stop()
 M.preview151=nil
 if before and core_environment then core_environment.setTimeOfDay(before) end
 before,last,carry=nil,nil,0
end
M.onExtensionUnloaded=M.stop
function M.onClientEndMission() before,last,carry=nil,nil,0 end
local function delay(d,i)
 local now=M.minutes(d)
 if i==1 then return 1 end
 if i==2 then return 4 end
 if i==3 then return (8*60-now%1440-1)%1440/60+1/60 end
 if i==4 then return ((4*1440+18*60-now-1)%10080+1)/60 end
 if i==5 then
  local best
  for _,o in ipairs(d.vehicle600 and d.vehicle600.orders or {}) do if o.at>now then best=math.min(best or o.at,o.at) end end
  if best then return (best-now)/60 end
 end
end
function M.rows(d)
 local c=state(d)
 local rows={}
 for i,name in ipairs({"Wait one hour","Wait four hours","Next morning","Friday race night","Next body-panel delivery"}) do
  local t=delay(d,i)
  rows[i]={name=name,spec=t and string.format("Advance %dh %02dm",math.floor(t),math.floor(t*60+.5)%60) or "No panel orders",tip="Shop clock   /   "..M.label(d)..". A time skip changes daylight and scheduled events. The car stays where you left it.",action=t and "Skip time" or nil}
 end
 rows[6]={name="Clock speed",spec=({[0]="Paused","15×","60×"})[c.pace],tip="Cycle between normal workshop pace, accelerated time and paused time. Manual skips always work.",action="Change speed"}
 return rows
end
function M.buy(d,i)
 local c=state(d)
 if i==6 then c.pace=(c.pace+1)%3;return true,"Clock speed changed" end
 local h=delay(d,i)
 if h then return M.skip(d,h) end
 return false,"Nothing scheduled"
end
return M
