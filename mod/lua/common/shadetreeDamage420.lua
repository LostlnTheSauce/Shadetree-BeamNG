-- Vehicle VM. Store only permanent damage, in the car's reference frame.
-- A wheel swap can renumber CIDs. Match part and endpoint identity instead.
local M={}
local impact=require("shadetreeImpact410")
local replay={}
local function part(d,row)
 local p=(d.activeParts or {})[row.partPath] or row.partOrigin
 return type(p)=="string" and p or ""
end
local function nodes(d)
 local labels,count={},{}
 for i=0,#d.nodes do
  local n=d.nodes[i]
  if n then
   local k=part(d,n)
   count[k]=(count[k] or 0)+1
   labels[i]=k.."/"..(n.name or "#"..count[k])
  end
 end
 return labels
end
local function visit(d,fn)
 local ids=nodes(d)
 local dup={}
 for i=0,#d.beams do
  local b=d.beams[i]
  if b and b.beamType~=7 and b.beamType~=6 and b.beamType~=1 and ids[b.id1] and ids[b.id2] then
   local owner=part(d,b)
   local key=owner..":"..ids[b.id1]..":"..ids[b.id2]
   local ordinal=(dup[key] or 0)+1
   dup[key]=ordinal
   fn(b,owner,key..":"..ordinal)
  end
 end
end
local function frame(car)
 return quatFromDir(-car:getDirectionVector(),car:getDirectionVectorUp())
end
local function bounded(x,limit)
 return type(x)=="number" and math.abs(x)<limit
end
local function group(d,b,owner)
 local a,z=d.nodes[b.id1],d.nodes[b.id2]
 if owner:match("wheel[^/]*_[FR]$") or owner:match("^wheel_") or owner:match("^steelwheel_") or owner:match("^tire_") or owner:match("^gavril_hubcap") then
  return "wheel"..((a.pos.y+z.pos.y<0 and 0 or 2)+(a.pos.x+z.pos.x>0 and 1 or 2))
 end
 return impact.zone(owner,a,z) or ("part_"..owner:gsub("[^%w_]","_"))
end
-- Ignore normal flex in body panels and rails. Once a zone actually
-- yields, retain its smaller bends too so replay preserves the contour.
local body420={frame=true,bumper_F=true,bumper_R=true,fender_L=true,fender_R=true,
 glass_F=true,glass_R=true,grille=true,door_L=true,door_R=true,hood=true,trunk=true}
-- Suspension and wheels ride at whatever height the car stands now. Putting a
-- hub back at its recorded height, away from the arms and wheel it is tied to,
-- tore the whole corner off. Its broken and bent beams are enough.
local function rides(k)
 return k:match("^hub%d") or k:match("^rearHub%d") or k:match("^shock%d") or k:match("^rearShock%d")
  or k:match("^disc%d") or k:match("^drum%d") or k:match("^wheel%d")
  or k:match("^part_") and (k:find("suspension") or k:find("axle") or k:find("steering") or k:find("swaybar") or k:find("shock") or k:find("spring") or k:find("brake") or k:find("wheel") or k:find("tire") or k:find("leaf") or k:find("driveshaft")) or false
end
M.rides099=rides
function M.capture(d,car)
 local rot=frame(car):inversed()
 local out,damaged={},{}
 local function localPos(cid)
  local p=rot*car:getNodePosition(cid)
  if p:squaredLength()<64 then return {p.x,p.y,p.z} end
  return false
 end
 visit(d,function(b,owner,key)
  local id=b.cid
  local broken=car:beamIsBroken(id)
  local bend=math.max(math.abs(car:getBeamDeformation(id) or 0),replay[id] or 0)
  if not broken and bend<.001 then return end
  local rest=car:getBeamRestLength(id)
  if not bounded(rest,20) or rest<0 or not bounded(bend,1000) then return end
  local k=group(d,b,owner)
  if broken or bend>.06 or replay[id] then damaged[k]=true end
  local section=out[k] or {shape={}}
  out[k]=section
  section[key]={rest,broken,bend}
 end)
 for k in pairs(out) do
  if body420[k] and not damaged[k] then out[k]=nil end
 end
 -- A damaged beam may have shifted a whole panel. Moving only its two
 -- endpoints stretches the intact metal on reload and creates new damage.
 if next(out) then
  for i,key in pairs(nodes(d)) do
   local k=group(d,{id1=i,id2=i},part(d,d.nodes[i]))
   if out[k] and not rides(k) then out[k].shape[key]=localPos(i) end
  end
 end
 -- Store as opaque JSON blocks. Ordinary tool saves can compare strings.
 for k,x in pairs(out) do out[k]=jsonEncode(x) end
 return out
end
-- commitLoad releases every live coupler without telling its controller. A
-- door then swings freely while its latch still reports "attached", so the
-- handle can't close it either. Repeat the spawn-time closing pass. It only
-- reaches 10 cm, which leaves an open door open. Broken latches stay broken.
local function relatch()
 if not controller or not controller.getControllersByType then return end
 for _,c in ipairs(controller.getControllersByType("advancedCouplerControl")) do
  if c.getGroupState and c.getGroupState()~="broken" and c.reset then c.reset() end
 end
end
local function point(v)
 return type(v)=="table" and bounded(v[1],8) and bounded(v[2],8) and bounded(v[3],8)
end
function M.apply(d,car,blocks,bs)
 local sections,found,skipped={},0,0
 for k,v in pairs(blocks) do
  if type(v)=="string" then
   local ok,t=pcall(jsonDecode,v)
   if ok and type(t)=="table" then
    sections[k]=t
    for key in pairs(t) do if key~="shape" then skipped=skipped+1 end end
   end
  end
 end
 local rot=frame(car)
 local target,beams,active={},{},{}
 local function node(id,p)
  if target[id] or not point(p) then return end
  local q=rot*vec3(p[1],p[2],p[3])
  if (q-car:getNodePosition(id)):squaredLength()<9 then target[id]=q end
 end
 visit(d,function(b,owner,key)
  local rows=sections[group(d,b,owner)]
  local row=rows and rows[key]
  if type(row)~="table" or not bounded(row[1],20) or row[1]<0 or not bounded(row[3],1000)
   or row[3]<0 or type(row[2])~="boolean" then return end
  local rest=car:getBeamRestLength(b.cid)
  if not row[2] and math.abs(rest-row[1])>math.max(.1,rest*1.5) then return end
  active[group(d,b,owner)]=true
  beams[b.cid]=row
  found=found+1;skipped=skipped-1
 end)
 if found==0 then return 0,skipped end
 for i,key in pairs(nodes(d)) do
  local k=group(d,{id1=i,id2=i},part(d,d.nodes[i]))
  local shape=active[k] and not rides(k) and sections[k].shape
  if type(shape)=="table" then node(i,shape[key]) end
 end
 for id,p in pairs(target) do car:setNodePosition(id,p) end
 for id,row in pairs(beams) do
  car:setBeamLength(id,row[1])
  if row[2] and not car:beamIsBroken(id) then car:breakBeam(id) end
  if row[3]>0 then
   replay[id]=row[3]
   bs.onBeamDeformed(id,row[3])
  end
 end
 car:commitLoad()
 relatch()
 return found,skipped
end
-- A donor dent must survive the same capture, repair and replay path as
-- an impact. Only shorten beams wholly within the chosen outer panel.
-- Never move a suspension, rail, fuel tank, glass mount or shared body node.
function M.donor094(zone)
 if not ({fender_L=true,fender_R=true,bumper_R=true,door_R=true,glass_F=true})[zone] then return end
 local d,car=v.data,obj
 local inPanel,cids={},{}
 for i=0,#d.nodes do
  local n=d.nodes[i]
  if n and impact.zone(part(d,n),n,n)==zone then inPanel[i]=true end
 end
 local front=car:getDirectionVector()
 local side=front:cross(car:getDirectionVectorUp())
 local inward=zone=="bumper_R" and front or zone=="fender_L" and side or -side
 visit(d,function(b,owner)
  if inPanel[b.id1] and inPanel[b.id2] and group(d,b,owner)==zone then
   cids[#cids+1]=b
  end
 end)
 if zone=="glass_F" then
  -- Break a couple of windshield beams without detaching the glass.
  for i=1,math.min(2,#cids) do car:breakBeam(cids[i].cid) end
  return
 end
 if #cids<2 then return end
 local pivot=cids[math.ceil(#cids/2)].id1
 local center=car:getNodePosition(pivot)
 local shifted={}
 for id in pairs(inPanel) do
  local p=car:getNodePosition(id)
  local falloff=math.max(0,1-(p-center):length()/.62)
  shifted[id]=p+inward*(.085*falloff*falloff)
 end
 for id,p in pairs(shifted) do car:setNodePosition(id,p) end
 for _,b in ipairs(cids) do
  local l=car:getBeamRestLength(b.cid)
  local n=(shifted[b.id1]-shifted[b.id2]):length()
  if l>.03 and math.abs(l-n)>.001 and math.abs(l-n)<.095 then
   car:setBeamLength(b.cid,n)
   replay[b.cid]=math.min(.22,math.abs(l-n)/l)
  end
 end
 car:commitLoad()
 relatch()
end
function M.clear() replay={} end
function M.restore(blocks)
 M.clear()
 local n,skipped=M.apply(v.data,obj,blocks,beamstate)
 log("I","Shadetree420","Restored "..n.." damaged beams, skipped "..skipped)
end
function M.send(token)
 local blocks=M.capture(v.data,obj)
 local hits=impact.read(v.data,obj)
 obj:queueGameEngineLua("shadetree_crash410.sample420("..obj:getId()..","..token..","..serialize(blocks)..","..serialize(hits)..")")
end
return M
