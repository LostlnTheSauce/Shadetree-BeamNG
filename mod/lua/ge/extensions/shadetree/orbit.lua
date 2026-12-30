-- Precision inspection uses the stock free camera. Never serialize camera state.
local M={}
local z=vec3(0,0,1)
local function clamp(v,a,b) return math.max(a,math.min(v,b)) end
local function axis(S)
  return S.transfer and S.transfer.rot or S.rot
end
local function origin(S)
  return S.mount+axis(S)*vec3(0,0,S.shortblock and -.38 or S.surgery and -.18 or 0)
end
local function frame(S)
  local o=S.orbit
  local focus=origin(S)+o.offset
  local yaw,pitch=o.yaw,o.pitch
  local cp=math.cos(pitch)
  local dir=vec3(cp*math.sin(yaw),cp*math.cos(yaw),math.sin(pitch))
  local p=focus+dir*o.distance
  if S.centre then p.z=math.max(p.z,S.centre.z+.12) end
  local q=quatFromDir(focus-p,z)
  core_camera.setPosRot(0,p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
function M.stop(S)
  if S and S.orbit then
    S.orbit=nil
    S.hold=nil
    commands.setGameCamera()
  end
end
function M.toggle(S)
  if S and S.orbit then M.stop(S);return true,"Back on foot" end
  if not S or not S.mount or not gameplay_walk.isWalking() then return false,"Step out at the workbench" end
  if S.hand then return false,"Set down the part or tool first" end
  local delta=core_camera.getPosition()-origin(S)
  if delta:length()>3.6 then return false,"Move closer to the engine" end
  if S.zoom then core_camera.unicycleZoomToggle(0);S.zoom=nil end
  S.hold=nil
  local yaw=math.atan2(delta.x,delta.y)
  S.orbit={yaw=yaw,pitch=math.rad(S.transfer and 27 or 49),distance=.98,offset=vec3(0,0,0)}
  commands.setFreeCamera()
  frame(S)
  return true,"Inspection camera   /   scroll to zoom"
end
local function snap(S,reset)
  local o=S.orbit
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local points=S.shortblock and S.bottomTargets or S.surgery and S.surgeryTargets or
    S.service and S.serviceTargets or S.ignition and S.sparkTargets or S.pos
  local best,key=.10,nil
  if not reset then
    for k,p in pairs(points or {}) do
      local v=p-eye
      local t=v:dot(f)
      if t>.05 and t<2.6 and (p-S.mount):length()<.86 then
        local score=(v-f*t):length()/t
        if score<best then best,key=score,k end
      end
    end
  end
  if key then
    o.offset=points[key]-origin(S)
    o.distance=math.min(o.distance,.60)
  else
    o.offset=vec3(0,0,0);o.distance=.98
  end
  return key
end
function M.adjust(S,kind,delta)
  if not S or not S.orbit then return false,"Start the inspection camera first" end
  if not gameplay_walk.isWalking() then M.stop(S);return false,"Step out first" end
  local o=S.orbit
  local step=clamp(delta or 0,-5,5)
  if kind=="yaw" then o.yaw=o.yaw+step*math.rad(12)
  elseif kind=="pitch" then o.pitch=clamp(o.pitch+step*math.rad(8),-1.46,1.46)
  elseif kind=="zoom" then o.distance=clamp(o.distance*.88^step,.28,1.72)
  elseif kind=="pan" then o.offset=o.offset+z*(.04*step)
  elseif kind=="slide" then o.offset=o.offset+vec3(-math.cos(o.yaw),math.sin(o.yaw),0)*(.04*step)
  elseif kind=="focus" or kind=="reset" then snap(S,kind=="reset")
  else return false,"Unknown camera control" end
  local n=o.offset:length()
  if n>.80 then o.offset=o.offset*(.8/n) end
  S.hold=nil
  frame(S)
  return true
end
function M.tick(S,dt)
  if not S or not S.orbit then return end
  if not gameplay_walk.isWalking() or not S.mount then M.stop(S);return end
  frame(S)
end
return M
