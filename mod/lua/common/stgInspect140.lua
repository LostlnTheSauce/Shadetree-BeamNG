-- All adjustments are camera-relative and live only until inspection ends.
-- The reference uses its original object and wear meshes. Never change its
-- owner, inventory slot, physics state or placement transform.
return function(bounds,ray,names,available,aim)
 local M={}
 local up=vec3(0,0,1)
 local function span(g) return math.sqrt(g.w*g.w+g.l*g.l+g.h*g.h) end
 local function carried(v)
  return ({"camshaft","head1","crankshaft","piston"})[v.kind]
 end
 function M.state(S)
  local items=S.data and S.data.bay1000 and S.data.bay1000.items
  local o=items and items[S.grip10]
  -- A loaded tray must stay level. Its contents follow the carrier's
  -- normal transform and can each be inspected once picked up.
  local token=o and o.model~="partsTray140" and o or S.carry or names[S.hand] and S.hand
  if not token or not S.inspect105 or S.edge097 and S.edge097.o==o or S.crank060 or S.hoist140 or S.under and S.under.looseWheel then
   S.view140=nil
   return
  end
  local v=S.view140
  if not v or v.token~=token then
   local model=o and o.model or S.carry and carried(S.carry) or S.hand
   v={token=token,model=model,mode=1,turn=0,tilt=0,roll=0,zoom=1}
   S.view140=v
  end
  local r=v.reference
  if r and (not items or items[v.id]~=r or not available(S,v.id,r)
    or (S.centre+S.rot*vec3(r.x,r.y,r.z+r.h*.5)-core_camera.getPosition()):length()>3.25) then
   v.reference,v.id=nil,nil
  end
  return v
 end
 local function candidate(S)
  local items=S.data.bay1000 and S.data.bay1000.items or {}
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local id,_,box,depth=ray(S,eye,f,items,S.grip10)
  if id and items[id].model~="partsTray140" and not aim.engineBetween(S,eye,f,depth or (box.origin-eye):dot(f)) then return items[id],id end
 end
 function M.click(S,key)
  local v=M.state(S)
  if not v then return end
  if key=="tight" then
   if v.pick then v.pick=nil else v.mode=v.mode%4+1 end
  elseif key=="loose" then
   if v.reference then v.reference,v.id=nil,nil
   else
    v.reference,v.id=candidate(S)
    v.pick=not v.reference
   end
  else return end
  S.visualChange=true
  return true
 end
 function M.wheel(S,step)
  if not S.inspect105 or not step or step==0 then return end
  local v=M.state(S)
  if not v then return end
  v.pick=nil
  step=step>0 and 1 or -1
  if v.mode==1 then v.turn=v.turn+step*math.pi/12
  elseif v.mode==2 then v.tilt=v.tilt+step*math.pi/12
  elseif v.mode==3 then v.zoom=math.min(2.5,math.max(.4,v.zoom*.88^step))
  else v.roll=v.roll+step*math.pi/12 end
  S.visualChange=true
  return true
 end
 local modes={"Spin","Tilt","Zoom","Roll"}
 function M.hint(S,title,extra)
  local v=M.state(S)
  if not v then return end
  if v.pick then
   local item=candidate(S)
   return title,(item and (item.label or item.model) or "Aim at a loose part").."   /   RMB   Compare   /   LMB   Cancel"
  end
  if v.reference then title=title.."  |  "..(v.reference.label or v.reference.model) end
  if extra then title=title.."   /   "..extra end
  return title,"Scroll   "..modes[v.mode].."   /   LMB   "..modes[v.mode%4+1].."   /   RMB   "..(v.reference and "Return" or "Compare")
 end
 function M.pose(S,token,p,q,special)
  local v=S.view140
  if not v or v.pick or token~=v.token and token~=v.reference then return p,q end
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local right=f:cross(up)
  right=right:length()<.0001 and vec3(1,0,0) or right:normalized()
  local high=right:cross(f):normalized()
  if special then
   if v.turn==0 and v.tilt==0 and v.zoom==1 and v.roll==0 then return p,q end
   -- Preserve each existing diagnostic pose, e.g. the magnified firing
   -- end of the plug, and rotate around its point of interest.
   local delta=quatFromAxisAngle(high,v.turn)*quatFromAxisAngle(right,v.tilt)*quatFromAxisAngle(f,v.roll)
   local depth=(p-eye):dot(f)
   local pivot=eye+f*depth
   local offset,rot=delta*(p-pivot),q*delta
   -- A broadside shaft can become end-on. Keep the closest corner
   -- clear of the camera even after a turn at full magnification.
   local g=bounds(v.model)
   local scale=v.model=="plug" and 4 or 1
   local centre=offset+rot*(vec3(g.x,g.y,g.z+g.h*.5)*scale)
   local half=.5*scale*(math.abs((rot*vec3(g.w,0,0)):dot(f))+math.abs((rot*vec3(0,g.l,0)):dot(f))+math.abs((rot*vec3(0,0,g.h)):dot(f)))
   return eye+f*math.max(.105,depth*v.zoom,.085+half-centre:dot(f))+offset,rot
  end
  local base=bounds(v.model)
  local ref=v.reference and bounds(v.reference.model)
  local g=token==v.reference and ref or base
  local size=math.max(span(base),ref and span(ref) or 0)
  local angle=math.rad(math.max(18,math.min(85,core_camera.getFovDeg and core_camera.getFovDeg() or 55))*.5)
  local distance=math.max(.105+size*.5,math.max(.15,(ref and .82 or .65)*size/math.tan(angle))*v.zoom)
  local side=ref and (token==v.reference and .56 or -.56)*size or 0
  local rot=quatFromEuler(0,0,(base.l>base.w and math.pi*.5 or 0)+v.turn)*quatFromEuler(.34+v.tilt,0,0)*quatFromDir(f,high)*quatFromAxisAngle(f,v.roll)
  return eye+f*distance+right*side-rot*vec3(g.x,g.y,g.z+g.h*.5),rot
 end
 return M
end
