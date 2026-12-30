-- One-shot live scale. Only sample wheel contact forces on a settled vehicle.
local M={}
local session
local function mass()
 local kg=0
 for _,n in pairs(v.data.nodes) do kg=kg+obj:getNodeMass(n.cid) end
 return kg
end
local function send(t)
 obj:queueGameEngineLua("if shadetree_scale160 then shadetree_scale160.receive("..obj:getID()..","..serialize(t)..") end")
end
function M.read(token,pads)
 session=nil
 local t={token=token,kg=mass()}
 if not pads then send(t);return end
 session={elapsed=0,samples=0,sums={FL=0,FR=0,RL=0,RR=0},data=t}
end
function M.updateGFX(dt)
 local a=session
 if not a or dt<=0 then return end
 a.elapsed=a.elapsed+dt
 a.total=(a.total or 0)+dt
 if a.elapsed<.18 then return end
 local n=0
 for _,w in pairs(wheels.wheels) do
  local k=w.name
  local f=w.downForce
  if a.sums[k] and f and f>0 then
   a.sums[k]=a.sums[k]+f;n=n+1
  end
 end
 local speed=obj:getVelocity():length()
 local s=a.sums
 local why
 if n~=4 then why="wheels "..n
 elseif speed>.12 then why="moving "..speed
 else
  a.samples=a.samples+1
  if a.elapsed<.84 then return end
  local ratio=(s.FL+s.FR+s.RL+s.RR)/a.samples/math.max(1,a.data.kg*math.abs(obj:getGravity()))
  if a.samples>=4 and ratio>.94 and ratio<1.06 then
   -- The average, not the sum: at a high frame rate the sum fails the sanity check.
   for k,x in pairs(s) do s[k]=x/a.samples end
   a.data.loads=s
   session=nil
   send(a.data)
   return
  end
  why="load "..ratio
 end
 -- Not settled: start the reading over, and give up on the corners after four seconds.
 a.elapsed,a.samples,a.sums=.1,0,{FL=0,FR=0,RL=0,RR=0}
 if a.total>4 then
  a.data.unstable=true;a.data.why=why
  session=nil
  send(a.data)
 end
end
function M.onReset() session=nil end
return M
