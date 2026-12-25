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
 if a.elapsed<.18 then return end
 local n=0
 for _,w in pairs(wheels.wheels) do
  local k=w.name
  local f=w.downForce
  if a.sums[k] and f and f>0 then
   a.sums[k]=a.sums[k]+f;n=n+1
  end
 end
 if n~=4 or obj:getVelocity():length()>.12 then
  a.data.unstable=true
 else a.samples=a.samples+1 end
 if a.elapsed<.84 and not a.data.unstable then return end
 local s=a.sums
 local force=s.FL+s.FR+s.RL+s.RR
 local ratio=force/math.max(1,a.samples)/math.max(1,a.data.kg*math.abs(obj:getGravity()))
 if not a.data.unstable and a.samples>=4 and ratio>.94 and ratio<1.06 then
  a.data.loads=s
 else a.data.unstable=true end
 session=nil
 send(a.data)
end
function M.onReset() session=nil end
return M
