-- A friend's car on this screen, or this car reporting to theirs.
local M={}
local last={}
-- The same script rides in a player's own car to report its dash. Only a copy
-- of somebody else's car may ever be made to pass through things.
local copy,solid=false,true
local function num(x) x=tonumber(x) or 0;return x==x and math.abs(x)<1e6 and x or 0 end
function M.ask()
 local e=electrics.values
 obj:queueGameEngineLua(string.format("if shadetree_crew100 then shadetree_crew100.dash(%d,{%.2f,%.2f,%.3f,%.2f,%.2f,%d,%d,%.0f,%d,%d}) end",obj:getID(),
  num(e.throttle_input or e.throttle),num(e.brake_input or e.brake),num(e.steering_input),num(e.clutch_input or e.clutch),num(e.parkingbrake_input or e.parkingbrake),
  num(e.gearIndex),num(e.ignitionLevel),num(e.rpm),num(e.lights_state),num(e.horn)>0 and 1 or 0))
end
local function send(k,v)
 if last[k]==v then return end
 last[k]=v
 input.event(k,v,1)
end
-- quiet: this player is cranking the same engine by hand, so leave the key alone.
function M.set(t,b,s,c,p,gear,key,rpm,lights,horn,quiet)
 send("steering",s);send("parkingbrake",p);send("brake",b)
 if not quiet then
  send("throttle",t);send("clutch",c)
  local at=electrics.values.ignitionLevel or 0
  if key~=at and not (key==3 and at==2) then electrics.setIgnitionLevel(key) end
  local box=controller.mainController
  if box and box.shiftToGearIndex and last.gear~=gear then last.gear=gear;pcall(box.shiftToGearIndex,gear) end
  local e=powertrain.getDevice("mainEngine")
  if e and rpm>300 and key==2 then
   -- The other game already proved this engine runs. Follow its speed.
   local want=rpm*math.pi/30
   if math.abs((e.outputAV1 or 0)-want)>12 then e.outputAV1=want end
  end
 end
 if last.lights~=lights then last.lights=lights;if electrics.setLightsState then electrics.setLightsState(lights) end end
 if last.horn~=horn then last.horn=horn;if electrics.horn then electrics.horn(horn==1) end end
end
-- Moving a copy. The other game reports where the car is about twenty times a
-- second. Pushing the whole body toward that keeps suspension and tires real.
local T,D
-- Metal on metal. While the cars touch, let physics decide and only lean
-- gently toward the report. The other game sends the outcome a moment later.
local soft,shove=0,nil
function M.solid(on) if not copy then return end;solid=on==true;obj:setGhostEnabled(not solid) end
function M.state110() return copy and (solid and "copy solid" or "copy ghost") or "own" end
function M.copy() copy=true;M.reset() end
function M.shove(x,y,z) shove={v=vec3(x,y,z)/.12,left=.12} end
local function touching() return solid and next(mapmgr.objectCollisionIds or {})~=nil end
local function axes()
 local d,u=vec3(obj:getDirectionVector()),vec3(obj:getDirectionVectorUp())
 return d,u,d:cross(u)
end
-- Small rotation from one set of axes to another, as a world vector.
local function turn(d,u,l,D1,U1,L1) return (d:cross(D1)+u:cross(U1)+l:cross(L1))*.5 end
local function cap(v,n) local a=v:length();return a>n and v*(n/a) or v end
function M.steer(x,y,z,dx,dy,dz,ux,uy,uz,vx,vy,vz,age)
 if not x then T,D=nil,nil;return end
 local d,u=vec3(dx,dy,dz):normalized(),vec3(ux,uy,uz):normalized()
 local n={p=vec3(x,y,z),v=vec3(vx,vy,vz),d=d,u=u,l=d:cross(u),age=num(age),since=0,w=vec3(0,0,0),a=vec3(0,0,0)}
 if T and T.since>.01 and T.since<.4 then
  n.w=cap(turn(T.d,T.u,T.l,n.d,n.u,n.l)/T.since,4)*.6+T.w*.4
  n.a=cap((n.v-T.v)/T.since,14)*.5+T.a*.5
 end
 T=n
end
function M.updateGFX(dt)
 if dt<=0 then return end
 if shove then
  thrusters.applyAccel(shove.v,dt,v.data.refNodes[0].ref)
  shove.left=shove.left-dt;if shove.left<=0 then shove=nil end
  return
 end
 if touching() then soft=1.35 else soft=math.max(0,soft-dt*1.5) end
 if not T then return end
 T.age=T.age+dt;T.since=T.since+dt
 if T.age>1 then T,D=nil,nil;return end
 local d,u,l=axes()
 local w=D and turn(D[1],D[2],D[3],d,u,l)/dt or vec3(0,0,0)
 D={d,u,l}
 local t=math.min(T.age,.4)
 local want=T.p+T.v*t+T.a*(.5*t*t)
 local err=want-vec3(obj:getPosition())
 local vel=T.v+T.a*t+cap(err*7,8)
 local off=turn(d,u,l,T.d,T.u,T.l)+T.w*t
 local spin=T.w+cap(off*8,3)
 local give=math.min(1,soft)
 local rate=math.min(18,.5/dt)*(1-.93*give)
 -- thrusters spreads this over the frame; a bare call only lasts one physics step.
 thrusters.applyAccel(cap((vel-vec3(obj:getVelocity()))*rate,140-133*give),dt,v.data.refNodes[0].ref,cap((spin-w)*rate,60-56*give))
end
function M.reset() last={};T,D=nil,nil;soft,shove=0,nil;M.solid(false) end
function M.onReset()
 M.reset()
 if copy then obj:queueGameEngineLua("if shadetree_crew100 then shadetree_crew100.loose110("..obj:getID()..") end") end
end
return M
