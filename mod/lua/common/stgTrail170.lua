-- Shop spills use the normal cleanup system. On the road, reuse a small
-- set of non-colliding films. They never become saved garage coordinates.
local M={}
local rows={{key="oil",path="PoolBlack",y=1.18},{key="coolant",path="Coolant",y=1.85}}
local function remove(a)
 local o=a.id and scenetree.findObjectById(a.id)
 if o then o:delete() end
end
function M.clear()
 for _,r in ipairs(rows) do
  for _,a in ipairs(r.list or {}) do remove(a) end
  r.list=nil
 end
 M.busy=false
end
local down=vec3(0,0,-1)
local function slope(p,v)
 -- Two short probes straddle the footprint, only on new patches.
 -- Reject cliffs/curbs instead of leaning the puddle up a wall.
 local f=v:getDirectionVector()
 local dir=vec3(f.x,f.y,0)
 if dir:length()<.01 then dir=vec3(0,1,0) end
 dir=dir:normalized()
 local function tangent(a)
  local ray=castRayStatic(p+a*.18-down*.25,down,.52)
  local dz=ray and .258-ray or 0
  return a-down*(math.abs(dz)<.13 and dz/.18 or 0)
 end
 local forward=tangent(dir)
 return quatFromDir(forward:normalized(),forward:cross(tangent(dir:cross(down))):normalized())
end
local function road(r,v,amount)
 if not v or not castRayStatic then return end
 local p=v:getPosition()+v:getDirectionVector()*r.y+vec3(0,0,.8)
 local ray=castRayStatic(p,vec3(0,0,-1),4)
 if not ray or ray>=3.99 or ray<=0 then return end
 p.z=p.z-ray+.008
 r.list=r.list or {}
 local list=r.list
 local a=list[#list]
 if not a or (p-a.p):length()>.25 then
  if #list>=12 then a=table.remove(list,1) else a={} end
  a.q,a.p,a.rot=0,p,slope(p,v)
  list[#list+1]=a
 end
 a.q=math.min(1,a.q+amount)
 a.age=0
 M.busy=true
 local o=a.id and scenetree.findObjectById(a.id)
 if not o then
  o=createObject("TSStatic")
  o:setField("shapeName",0,"art/shapes/shadetree_grant/stg_slick080"..r.path..".dae")
  o:setField("collisionType",0,"None")
  o:setField("decalType",0,"None")
  o:setField("castShadows",0,"0")
  o:registerObject("")
  scenetree.MissionGroup:addObject(o)
  a.id=o:getID()
 end
 local s=math.min(1.35,.09+math.sqrt(a.q)*1.35)
 local q=a.rot
 o:setPosRot(a.p.x,a.p.y,a.p.z,q.x,q.y,q.z,q.w)
 o:setScale(vec3(s,s,1))
end
function M.age(dt)
 if not M.busy or dt<=0 then return end
 M.busy=false
 for _,r in ipairs(rows) do
  local list=r.list
  if list then
   for i=#list,1,-1 do
    local a=list[i]
    a.age=a.age+dt
    if a.age>=35 then remove(a);table.remove(list,i) else M.busy=true end
   end
  end
 end
end
local function spill(S,r,amount)
 local basin=require("stgBasin070")
 local t=S.maintenanceTargets
 local oil=r.key=="oil"
 local tip=t and (oil and t.drain or not oil and (t.petcock or t.radiator))
 if not basin.shown095(S) then return end
 if not tip and S.mount then
  local q=S.engineFrame180 or S.rot
  tip=S.mount+q*(oil and vec3(0,.335,-.588) or vec3(.306,.65,-.553))
 end
 if not tip then return end
 local st=require("stgFluid057").sync(S.data)
 local sample=oil and {w=st.w,m=st.m,s=st.s,a=st.a} or {k=st.k}
 if S.basinBase070 and basin.catches(S,oil and "drain" or "petcock",tip) then
  local p=st.pool or {q=0,w=0,m=0,s=0,a=0,c=0,k=0}
  local key=oil and "q" or "c"
  local add=amount*(oil and 5 or 100)
  for k,n in pairs(sample) do p[k]=(p[k]*p[key]+n*add)/(p[key]+add) end
  p[key]=math.min(oil and 50 or 1000,p[key]+add)
  st.pool=p
 else
  local _,_,i=basin.spill170(S,tip,sample,amount)
  if i then
   S.wet170=S.wet170 or {}
   S.wet170[S.data.business.basin070.spills[i]]=.6
  end
 end
 S.visualChange=true
end
function M.deposit(S,v,oil,coolant)
 for i,r in ipairs(rows) do
  local q=i==1 and oil or coolant
  if q>0 then
   if S and not S.road170 and S.loft130 then spill(S,r,q) else road(r,v,q) end
  end
 end
end
return M
