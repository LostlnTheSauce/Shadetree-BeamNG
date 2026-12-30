-- One noncolliding flexbody carrier per visible removed/drooping panel.
-- Load the game's own meshes from the host vehicle's search path. Bind at
-- rest, then restore the deformed cage. Never edit or respawn the host here.
local M={}
local main="stg350_panel"
local still186=extensions and require("stgStill186") or dofile("mod/lua/common/stgStill186.lua")
local serial=0
local actors={}
local function index(n,limit)
 return type(n)=="number" and n>0 and n%1==0 and n<=limit
end
local function array(t,max)
 if type(t)~="table" or #t>max then return false end
 local count=0
 for k in pairs(t) do
  if not index(k,#t) then return false end
  count=count+1
 end
 return count==#t
end
local function vector(t,n,limit)
 if not array(t,n) or #t~=n then return false end
 for i=1,n do if type(t[i])~="number" or not (math.abs(t[i])<limit) then return false end end
 return true
end
-- The wheel carrier uses the same private noncolliding cage. Mesh names
-- stay restricted to this game's supported rim, tread and hubcap families.
local function allowed(name,wheel)
 if wheel then
  return name:match("^tire_[%w_]+$") or name:match("^steelwheel_[%w_]+$")
   or name:match("^wheel_%d[%w_]+$") or name:match("^gavril_hubcap_[%w_]+$")
 end
 return name:match("^barstow_[%w_]+$")
end
function M.valid(s,wheel)
 if type(s)~="table" or not array(s.nodes,wheel and 256 or 128) or #s.nodes<3 or not array(s.flex,32) or #s.flex<1
   or not vector(s.center,3,8) or not vector(s.base,3,8) or not index(s.anchor,#s.nodes) then return false end
 for _,n in ipairs(s.nodes) do if not vector(n,6,8) then return false end end
 for _,f in ipairs(s.flex) do
  if type(f)~="table" or type(f.mesh)~="string" or #f.mesh>96 or not allowed(f.mesh,wheel)
    or not array(f.ids,#s.nodes) or #f.ids<3 then return false end
  for _,id in ipairs(f.ids) do if not index(id,#s.nodes) then return false end end
  for _,k in ipairs({"pos","rot","scale"}) do if f[k] and not vector(f[k],3,k=="rot" and 720 or 10) then return false end end
 end
 return true
end
local function xyz(p) return {p.x,p.y,p.z} end
local function fromCar(n) return vec3(-n.x,-n.y,n.z) end
-- Derive the loose shape about one real attachment, removing the swing of
-- an open door/lid without guessing a 'dent' from a world-axis offset.
function M.capture(car,data,slot,pose,anchor,exclude,wheel)
 if not car or not data or not data.vdata or not slot or not pose or not pose.inversed then return end
 local source=data.vdata
 local include={}
 local function visit(t)
  if not t or not t.chosenPartName or t.chosenPartName=="" or exclude[t.id] then return end
  include[t.chosenPartName]=true
  for _,child in pairs(t.children or {}) do visit(child) end
 end
 if not wheel then visit(slot) end
 local s={nodes={},flex={}}
 local byID={}
 local function add(cid)
  if byID[cid] then return byID[cid] end
  local n=source.nodes[cid]
  if not n or not n.pos then return end
  table.insert(s.nodes,xyz(n.pos))
  byID[cid]=#s.nodes
  return #s.nodes
 end
 s.anchor=anchor and add(anchor)
 local primary
 for _,f in pairs(source.flexbodies or {}) do
  local name=f.originalMesh or (wheel and f.mesh and f.mesh:gsub("D+$","")) or f.mesh
  if (include[f.partOrigin] or wheel and wheel[f.mesh]) and name and allowed(name,wheel) and f._group_nodes then
   local entry={mesh=name,ids={}}
   for _,i in ipairs(f._group_nodes) do
    local index=add(i)
    if index then table.insert(entry.ids,index) end
   end
   if #entry.ids>=3 then
    for _,k in ipairs({"pos","rot","scale"}) do if f[k] then entry[k]=xyz(f[k]) end end
    table.insert(s.flex,entry)
    if wheel or f.partOrigin==slot.chosenPartName then primary=true end
   end
  end
 end
 if not primary then return end
 local cid=anchor
 if not s.anchor then cid=next(byID);s.anchor=byID[cid] end
 local center=fromCar(source.nodes[cid].pos)
 local location=car:getNodePosition(cid)
 local inv=pose:inversed()
 local lo,hi=vec3(99,99,99),vec3(-99,-99,-99)
 for id,j in pairs(byID) do
  local n=s.nodes[j]
  local actual=center+inv*(car:getNodePosition(id)-location)
  n[4],n[5],n[6]=-actual.x,-actual.y,actual.z
  lo.x,lo.y,lo.z=math.min(lo.x,actual.x),math.min(lo.y,actual.y),math.min(lo.z,actual.z)
  hi.x,hi.y,hi.z=math.max(hi.x,actual.x),math.max(hi.y,actual.y),math.max(hi.z,actual.z)
 end
 s.center=xyz((lo+hi)*.5)
 s.base={s.center[1],s.center[2],lo.z}
 if M.valid(s,wheel) then return s end
end
-- Phase 2 follows slot/group resolution. This private JBeam consists of
-- four reference nodes, then a contiguous cage with no colliding geometry,
-- latch controllers, drivetrain, or cross-body beams. Source IDs never
-- address the detached vehicle directly.
function M.prepare(id,v,cfg)
 if not cfg or cfg.mainPartName~=main or not cfg.vars then return end
 local token=cfg.vars["$stgPanel350"]
 local r=actors[token]
 if not r or r.id and r.id~=id or v.maxIDs.nodes~=4 then return end
 local s=r.shape
 local nodes=v.nodes
 for i,n in ipairs(s.nodes) do
  local cid=i+3
  nodes[cid]={cid=cid,name="skin"..i,pos={x=n[1],y=n[2],z=n[3]},nodeWeight=1,fixed=true,
   collision=false,staticCollision=false,selfCollision=false,partOrigin=main}
 end
 v.maxIDs.nodes=4+#s.nodes
 v.flexbodies={}
 for i,e in ipairs(s.flex) do
  local bindings={}
  for j,c in ipairs(e.ids) do bindings[j]=c+3 end
  local f={cid=i-1,mesh=e.mesh,partOrigin=main,_group_nodes=bindings}
  for _,k in ipairs({"pos","rot","scale"}) do
   local p=e[k];if p then f[k]={x=p[1],y=p[2],z=p[3]} end
  end
  v.flexbodies[i-1]=f
 end
 v.maxIDs.flexbodies=#s.flex
 -- Its lamps and mirrors, unlit. Without this they are blank white.
 v.glowMap=still186.glow()
 v.stgPanel350=token
 r.prepared,r.ready,r.frames,r.paintKey=id,nil,0,nil
end
-- A configuration reload can reuse the same scene object. Never assume
-- that an ID (or a previously validated handle) still owns our carrier.
local pending={}
local retryJob
local function identity(r)
 if not r.obj or r.id==r.host then return false end
 if not scenetree or not be then return nil end
 local v=scenetree.findObjectById(r.id)
 if v~=r.obj then return false end
 if v.getJBeamFilename and v:getJBeamFilename()~="barstow" then return false end
 local info=core_vehicle_manager and core_vehicle_manager.getVehicleData(r.id)
 if not info then return nil end
 local cfg=info.config
 local mainName=cfg and cfg.mainPartName
 local key=cfg and cfg.vars and cfg.vars["$stgPanel350"]
 local marker=info.vdata and info.vdata.stgPanel350
 if mainName and mainName~=main or key and key~=r.token or marker and marker~=r.token then return false end
 if marker~=r.token and not (mainName==main and key==r.token) then return nil end
 if be:getPlayerVehicleID(0)==r.id or v.isPlayerControlled and v:isPlayerControlled() then return nil end
 return true
end
-- Keep only a handle and the proof needed to retire it, never the save
-- or workshop. A missing vehicle bundle during reload is inconclusive.
local function retire(r)
 local owned=identity(r)
 if owned==nil then return end
 pending[r]=nil
 if owned then
  -- Older builds registered these IDs. Beam's walk extension does not
  -- clear them on vehicle deletion, so release legacy entries as well.
  if gameplay_walk and gameplay_walk.removeVehicleFromBlacklist then gameplay_walk.removeVehicleFromBlacklist(r.id) end
  r.obj:delete()
 end
end
local function retry()
 for r in pairs(pending) do retire(r) end
end
local function release(r)
 pending[r]=true
 retire(r)
 if pending[r] and not retryJob and core_jobsystem and core_jobsystem.create then
  retryJob=core_jobsystem.create(function(job)
   -- Foreground job mode has no yielding sleep. Sweep retries there.
   while job.running and next(pending) do
    job.sleep(.35)
    retry()
   end
   retryJob=nil
  end)
 end
end
local function remove(r)
 if not r or r.retired then return end
 r.retired=true
 if actors[r.token]==r then actors[r.token]=nil end
 local id=r.id or r.prepared
 if id then release({id=id,obj=r.obj or scenetree.findObjectById(id),host=r.owner.id,token=r.token}) end
end
-- Recover private carriers left in the mission by a GE Lua soft reload.
-- Snapshot candidates before deleting anything from the scene.
local scanned=false
local function recover(S)
 if scanned or not getAllVehicles or not core_vehicle_manager then return end
 scanned=true
 local stale={}
 for _,obj in ipairs(getAllVehicles()) do
  local id=obj:getID()
  local info=core_vehicle_manager.getVehicleData(id)
  local token=info and info.vdata and info.vdata.stgPanel350
  if id~=S.id and type(token)=="number" and not actors[token] then
   serial=math.max(serial,token)
   table.insert(stale,{id=id,obj=obj,host=S.id,token=token})
  end
 end
 for _,r in ipairs(stale) do release(r) end
end
function M.clear(S)
 if not retryJob then retry() end
 local purge={}
 for _,r in pairs(actors) do if not S or r.owner==S then table.insert(purge,r) end end
 for _,r in ipairs(purge) do remove(r) end
 if S then S.panelActors350=nil end
end
function M.sweep(S,wheels)
 recover(S)
 if not retryJob then retry() end
 for sku,r in pairs(S.panelActors350 or {}) do
  if (r.wheel or false)==(wheels or false) then
   if r.seen then r.seen=nil else remove(r);S.panelActors350[sku]=nil end
  end
 end
end
function M.ready(token,id)
 local r=actors[token]
 if not r or r.id~=id or r.prepared~=id then return end
 r.ready=true
end
local function move(r,pos,rot,paint,finish,paintKey)
 local v=r.obj
 local owned=identity(r)
 if not owned then
  r.pos=nil
  if owned==false then return false end
  return
 end
 if not r.private then v.playerUsable=false;r.private=true end
 if not r.ready then
  r.frames=r.frames+1
  if r.frames>180 then return false end
  if r.prepared==r.id and (r.frames==1 or r.frames%35==0) then
   -- In the vehicle VM setNodePosition takes world-aligned displacements
   -- from the reference node. The four carrier reference nodes never bend.
   v:queueLuaCommand([[
    if v.data.stgPanel350==]]..r.token..[[ then
     local a=v.data.refNodes[0]
     local x,y,z=obj:getNodePosition(a.left)*4,obj:getNodePosition(a.back)*4,obj:getNodePosition(a.up)*4
     for i,n in ipairs(]]..serialize(r.shape.nodes)..[[) do
      obj:setNodePosition(i+3,x*n[4]+y*n[5]+z*n[6])
     end
     obj:commitLoad()
     obj:queueGameEngineLua("if shadetree_coach600 then shadetree_coach600.panelReady350(]]..r.token..","..r.id..[[) end")
    end]])
  end
  return
 end
 if paint and r.paintKey~=paintKey then
  for _,f in ipairs(r.shape.flex) do
   v:setMeshColor(f.mesh,paint,paint,paint)
   if finish and v.setMeshPaintData then v:setMeshPaintData(f.mesh,finish,finish,finish) end
  end
  r.paintKey=paintKey
 end
 local q=quatFromDir(v:getDirectionVector(),v:getDirectionVectorUp()):inversed()*rot
 if not r.moved or (v:getPosition()-pos):length()>.0005 or math.abs(q.w)<.999999 then
  v:setClusterPosRelRot(-1,pos.x,pos.y,pos.z,q.x,q.y,q.z,q.w)
  r.moved=true
 end
 r.pos,r.rot=pos,rot
 return true
end
-- A loose panel can be grabbed at its edge. Bound the actual bent points
-- in panel space, so an upright door never has a car-sized pick volume.
local function depth(r,eye,f,limit)
 if not r.half then
  local half=vec3(0,0,0)
  r.center=vec3(unpack(r.shape.center))
  for _,n in ipairs(r.shape.nodes) do
   local d=vec3(-n[4],-n[5],n[6])-r.center
   for _,k in ipairs({"x","y","z"}) do half[k]=math.max(half[k],math.abs(d[k])+.035) end
  end
  r.half=half
 end
 local inv=r.rot:inversed()
 local p,d=inv*(eye-r.pos)-r.center,inv*f
 local enter=.05
 for _,k in ipairs({"x","y","z"}) do
  local bound=r.half[k]
  if math.abs(d[k])<1e-6 then
   if math.abs(p[k])>bound then return end
  else
   local a,b=(-bound-p[k])/d[k],(bound-p[k])/d[k]
   enter=math.max(enter,math.min(a,b))
   limit=math.min(limit,math.max(a,b))
   if limit<enter then return end
  end
 end
 return enter
end
function M.pick(S,eye,f,t)
 local nearest,hit
 for _,r in pairs(S.panelActors350 or {}) do
  if r.pick and r.pos and t[r.pick] and not r.failed then
   nearest=nearest or math.min(2.6,(castRayStatic(eye,f,3) or 3)+.065)
   local at=depth(r,eye,f,nearest)
   if at then nearest,hit=at,r.pick end
  end
 end
 return hit
end
local function launch(S,r)
 local original=core_vehicle_manager.getVehicleData(S.id)
 local paints=deepcopy(original.config.paints or {})
 local cfg={mainPartName=main,partsTree={children={}},paints=paints,vars={["$stgPanel350"]=r.token}}
 local v=core_vehicles.spawnNewVehicle("barstow",{config=cfg,paint=paints[1],paint2=paints[2],paint3=paints[3],
  pos=S.centre-vec3(0,0,30),rot=S.rot,autoEnterVehicle=false,safeSpawn=false,removeTraffic=false,cling=false})
 if not v or v:getID()==S.id then return false end
 r.id,r.obj=v:getID(),v
 return true
end
function M.show(S,it,shape,pos,rot,paint,finish,paintKey,pick)
 if not shape or not core_vehicles or not core_vehicles.spawnNewVehicle or not be then return end
 recover(S)
 S.panelActors350=S.panelActors350 or {}
 local sku=it.sku
 local r=S.panelActors350[sku]
 if r and (shape~=r.shape or not r.failed and actors[r.token]~=r) then remove(r);r=nil end
 if not r then
  if not M.valid(shape,it.wheel360) then return end
  serial=serial+1
  r={owner=S,host=S.id,wheel=it.wheel360,token=serial,shape=shape,frames=0}
  actors[serial]=r
  S.panelActors350[sku]=r
  local ok,res=pcall(launch,S,r)
  if not ok or not res then
   r.failed=true;remove(r)
   log("W","Shadetree","Panel unavailable for "..sku.." "..tostring(res))
  end
 end
 r.seen,r.pick=true,pick
 if r.failed then return end
 local ok,res=pcall(move,r,pos,rot,paint,finish,paintKey)
 if not ok or res==false then
  r.failed=true;remove(r)
  log("W","Shadetree","Using carry model for "..sku.." "..tostring(res))
  return
 end
 return res
end
return M
