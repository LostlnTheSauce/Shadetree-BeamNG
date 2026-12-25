-- Session-only hand inertia and turn confirmation. Never change stored poses.
local M={}
function M.tick(S,dt)
 if not S then return end
 S.step805=math.min(.1,math.max(0,dt or 0))
 S.frame805=(S.frame805 or 0)+1
 local p=S.turn805
 if p then
  p.age=p.age+S.step805
  if p.age>.19 then S.turn805=nil end
 end
end

function M.grip(S,key,target)
 local last=S.grip805
 local frame=S.frame805 or 0
 if last and last.key==key and frame-last.frame<=1 then
  local slip=last.pos-target
  local n=slip:length()
  -- Snap on camera changes, cap visual lag at 38 mm during quick pans.
  if n<.45 and n>.0002 then
   target=target+slip*math.min(.038/n,math.exp(-31*(S.step805 or .016)))
  end
 end
 S.grip805={key=key,pos=target,frame=frame}
 return target
end

function M.turn(S,p,delta)
 if p and (delta==1 or delta==-1) then S.turn805={pos=p,age=0,delta=delta} end
end
function M.draw(S)
 local pulse=S.turn805
 if not pulse or not debugDrawer then return end
 local eye=core_camera.getPosition()
 local axis=pulse.pos-eye
 if axis:length()<.08 or axis:length()>2.7 then return end
 local n=axis:normalized()
 if n:dot(core_camera.getForward())<.94 then return end
 local right=vec3(n.y,-n.x,0)
 right=right:length()<.001 and vec3(1,0,0) or right:normalized()
 local up=right:cross(n)
 local center=eye+n*.458
 local phase=math.min(1,pulse.age/.15)
 local c=pulse.delta>0 and ColorF(.26,1,.76,.98) or ColorF(1,.65,.17,.98)
 for i=0,4 do
  local angle=(1-(1-phase)^2)*math.pi*.64-i*.21
  local point=center+right*(math.sin(angle)*.011*pulse.delta)+up*(math.cos(angle)*.011)
  debugDrawer:drawSphere(point,.0018-i*.00027,c)
 end
end
return M
