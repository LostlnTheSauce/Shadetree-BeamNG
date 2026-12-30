-- Vehicle VM. Store only permanent damage, in the car's reference frame.
-- A wheel swap can renumber CIDs. Match part and endpoint identity instead.
local M={}
local impact=require("shadetreeImpact410")
local replay,slack={},{}
local kept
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
-- Names and zones belong to the build of the car, never to its damage. Working
-- them out again for every reading cost thousands of strings during a crash.
local known180=setmetatable({},{__mode="k"})
local group
local function names(d)
 local c=known180[d]
 if not c or c.beams~=d.beams or c.nodes~=d.nodes or c.count~=#d.beams or c.first~=d.beams[0] then
  c={beams=d.beams,nodes=d.nodes,count=#d.beams,first=d.beams[0],labels=nodes(d)};known180[d]=c
 end
 return c
end
local function visit(d,fn)
 local known=names(d)
 if known.rows then
  for _,q in ipairs(known.rows) do fn(q[1],q[2],q[3],q[4]) end
  return
 end
 local ids,rows=known.labels,{}
 local dup={}
 for i=0,#d.beams do
  local b=d.beams[i]
  if b and b.beamType~=7 and b.beamType~=6 and b.beamType~=1 and ids[b.id1] and ids[b.id2] then
   local owner=part(d,b)
   local key=owner..":"..ids[b.id1]..":"..ids[b.id2]
   local ordinal=(dup[key] or 0)+1
   dup[key]=ordinal
   rows[#rows+1]={b,owner,key..":"..ordinal,group(d,b,owner)}
  end
 end
 known.rows=rows
 for _,q in ipairs(rows) do fn(q[1],q[2],q[3],q[4]) end
end
-- The game only says how long a rim beam is now, so note what it was before
-- anything hit it. Tires give without being damaged and stay out of this.
local function rims(d,car)
 local known=names(d)
 if known.rims then return known.rims end
 known.rims={}
 local tread={}
 for _,w in pairs(d.wheels or {}) do for _,n in pairs(w.treadNodes or {}) do tread[n]=true end end
 for i=0,#d.beams do
  local b=d.beams[i]
  if b and b.wheelID and b.cid and not tread[b.id1] and not tread[b.id2] then known.rims[b.cid]=car:getBeamRestLength(b.cid) end
 end
 return known.rims
end
-- Wheels get moved around. All four are built the same way, so a rim beam is
-- known by its place in the wheel, whatever corner that wheel is on.
local function places(d,car)
 local known=names(d)
 if known.places then return known.places end
 local rim=rims(d,car)
 local wheels,where={},{}
 for id,w in pairs(d.wheels or {}) do wheels[id]={axis={[w.node1 or -1]="a",[w.node2 or -1]="b"},own={},rows={}} end
 for i=0,#d.beams do
  local b=d.beams[i]
  local w=b and rim[b.cid] and wheels[b.wheelID]
  if w and d.nodes[b.id1] and d.nodes[b.id2] then
   w.rows[#w.rows+1]=b
   local owner=part(d,b)
   for _,n in ipairs({b.id1,b.id2}) do if not w.axis[n] and part(d,d.nodes[n])==owner then w.own[n]=true end end
  end
 end
 for _,w in pairs(wheels) do
  local list,at,dup={},{},{}
  for n in pairs(w.own) do list[#list+1]=n end
  table.sort(list)
  for i,n in ipairs(list) do at[n]=tostring(i) end
  w.n,w.beams,w.size=#list,#w.rows,0
  for _,b in ipairs(w.rows) do
   local p,q=at[b.id1] or w.axis[b.id1],at[b.id2] or w.axis[b.id2]
   if p and q then
    local key=p..":"..q
    dup[key]=(dup[key] or 0)+1
    where[b.cid]={w,key..":"..dup[key]}
    -- Hubs differ front to rear. The rim alone says what size it is.
    if at[b.id1] and at[b.id2] then w.size=w.size+rim[b.cid] end
   end
  end
 end
 known.places=where
 return where
end
local function frame(car)
 return quatFromDir(-car:getDirectionVector(),car:getDirectionVectorUp())
end
local function bounded(x,limit)
 return type(x)=="number" and math.abs(x)<limit
end
group=function(d,b,owner)
 local a,z=d.nodes[b.id1],d.nodes[b.id2]
 -- The rear spring hangers are listed with the axle but welded to the floor.
 if b.id1==b.id2 and owner:find("suspension_R") and (a.name or ""):match("^rx%d") then return "hanger" end
 return impact.zone(owner,a,z) or ("part_"..owner:gsub("[^%w_]","_"))
end
-- Ignore normal flex in body panels and rails. Once a zone actually
-- yields, retain its smaller bends too so replay preserves the contour.
local body420={support=true,frame=true,bumper_F=true,bumper_R=true,fender_L=true,fender_R=true,
 glass_F=true,glass_R=true,grille=true,door_L=true,door_R=true,hood=true,trunk=true}
-- Suspension and wheels ride at whatever height the car stands now. Putting a
-- hub back at its recorded height, away from the arms and wheel it is tied to,
-- tore the whole corner off. Its broken and bent beams are enough.
local function rides(k)
 return k:match("^lower%d") or k:match("^upper%d") or k:match("^tie%d") or k:match("^spring%d") or k:match("^leaf%d")
  or k:match("^hub%d") or k:match("^rearHub%d") or k:match("^shock%d") or k:match("^rearShock%d")
  or k:match("^disc%d") or k:match("^drum%d") or k:match("^wheel%d")
  or k:match("^part_") and (k:find("suspension") or k:find("axle") or k:find("steering") or k:find("swaybar") or k:find("shock") or k:find("spring") or k:find("brake") or k:find("wheel") or k:find("tire") or k:find("leaf") or k:find("driveshaft")) or false
end
M.rides099=rides
-- A fender or a frame horn can fold a foot out of line without one of its
-- beams reporting any yield. Distances inside the section tell, and they do
-- not change when a door is opened or the whole car is moved.
local folds={frame=true,bumper_F=true,bumper_R=true,fender_L=true,fender_R=true,door_L=true,door_R=true,hood=true,trunk=true,grille=true,part_barstow_body=true}
local FOLD=.08
-- An arm, a rod or an axle housing. Springs are never as long as they are set.
local function stiff(k,b)
 return rides(k) and not k:match("^spring") and not k:match("^leaf") and not k:match("[sS]hock") and not k:match("^wheel")
  and (b.beamType or 0)==0 and (tonumber(b.beamSpring) or 0)>=1e6
end
local function zoned(d)
 local known=names(d)
 if not known.zones then
  known.zones={}
  for i in pairs(known.labels) do known.zones[i]=group(d,{id1=i,id2=i},part(d,d.nodes[i])) end
 end
 return known
end
local function folded(d,car)
 local parts,out={},{}
 local known=zoned(d)
 -- Which nodes to measure never changes either.
 if not known.sheet then
  known.sheet={}
  for i,k in pairs(known.zones) do
   if folds[k] and not part(d,d.nodes[i]):match("^barstow_doorglass_") then known.sheet[i]=k end
  end
 end
 for i=0,#d.nodes do
  local n=d.nodes[i]
  if n and n.pos then
   local k=known.sheet[i]
   if k then
    local list=parts[k] or {}
    parts[k]=list
    local p=car:getNodePosition(i)
    list[#list+1]={p.x,p.y,p.z,n.pos.x,n.pos.y,n.pos.z}
   end
  end
 end
 for k,list in pairs(parts) do
  local worst=0
  for i=2,#list do
   local a=list[i]
   for j=1,i-1 do
    local b=list[j]
    local x,y,z=a[1]-b[1],a[2]-b[2],a[3]-b[3]
    local u,v,w=a[4]-b[4],a[5]-b[5],a[6]-b[6]
    local off=math.abs(math.sqrt(x*x+y*y+z*z)-math.sqrt(u*u+v*v+w*w))
    -- A corner torn clean off is a broken beam, not a fold.
    if off<1.5 and off>worst then worst=off end
   end
  end
  if worst>FOLD then out[k]=worst end
 end
 return out
end
local function latches()
 return controller and controller.getControllersByType and controller.getControllersByType("advancedCouplerControl") or {}
end
-- Everything that is not bent still hangs from metal that is. One bolt a few
-- centimetres out lets a whole tank or engine go, so note where it all sat.
-- The driveline follows its mounts and is only good as long as they are.
local function driven(k)
 return k=="pan" or k=="mounts" or k=="transmission" or k=="exhaust" or k:match("^part_barstow_") and (k:find("_engine") or k:find("_intake")
  or k:find("_header") or k:find("_transmission") or k:find("_exhaust") or k:find("_oilpan") or k:find("_carb")) and true or false
end
local base={"frame","part_barstow_body","part_barstow_subframe_F"}
-- The lining and the mirror are on the door, wherever the door goes.
local function door(k)
 local side=k:match("^part_barstow_doorpanel_([LR])") or k:match("^part_barstow_mirror_([LR])")
 return side and "door_"..side
end
local function pose(d,known,out,localPos)
 local p={base={},nodes={},open={},mounts=out.mounts and true or false}
 for _,k in ipairs(base) do p.base[k]=out[k] and true or false end
 for i,k in pairs(known.zones) do
  if not out[k] and not rides(k) and not k:find("occupant") then
   local q=localPos(i)
   if q then for a=1,3 do q[a]=math.floor(q[a]*10000+.5)/10000 end;p.nodes[known.labels[i]]=q end
  end
 end
 for _,c in ipairs(latches()) do
  local s=c.name and c.getGroupState and c.getGroupState()
  if s and s~="attached" and s~="broken" then p.open[c.name]=true end
 end
 return p
end
-- Only a real hit may change a record. A rebuilt car settles, and refitting
-- it can load a beam that was sound, so the record it was built from stands
-- until something is bent beyond the way it came to rest.
local function same(d,car)
 if not kept or kept.car~=car or kept.beams~=d.beams then return false end
 if not kept.bend then return true end -- still settling
 local ok=true
 visit(d,function(b)
  local id=b.cid
  if ok and (car:beamIsBroken(id) and not kept.broken[id] or impact.bend(car,id)>(kept.bend[id] or 0)+.02) then ok=false end
 end)
 if ok then for k,n in pairs(folded(d,car)) do if n>math.max(FOLD,kept.fold[k] or 0)+.03 then ok=false end end end
 if not ok then kept=nil end
 return ok
end
-- The car is at rest. Whatever is broken or bent now and is not on record is
-- the rebuild's doing, and never counts.
local function hold(d,car)
 kept.broken,kept.bend,kept.fold={},{},folded(d,car)
 visit(d,function(b)
  local id=b.cid
  if car:beamIsBroken(id) then
   kept.broken[id]=true
   if not kept.torn[id] then impact.ours[id]=true end
  elseif not replay[id] then
   local n=math.abs(car:getBeamDeformation(id) or 0)
   if n>0 then impact.eased[id]=n end
  elseif kept.eased[id] then
   impact.eased[id]=math.abs(car:getBeamDeformation(id) or 0)
  else
   local n=impact.bend(car,id)
   if n>0 then kept.bend[id]=n end
  end
 end)
end
function M.capture(d,car)
 if same(d,car) then
  local out={}
  for k,v in pairs(kept.blocks) do out[k]=v end
  return out
 end
 local rot=frame(car):inversed()
 local out,damaged={},{}
 impact.straight180(d,car)
 local rim=rims(d,car)
 local function localPos(cid)
  local p=rot*car:getNodePosition(cid)
  if p:squaredLength()<64 then return {p.x,p.y,p.z} end
  return false
 end
 visit(d,function(b,owner,key,k)
  local id=b.cid
  local broken=car:beamIsBroken(id) and not impact.ours[id]
  local bend=math.max(impact.bend(car,id),replay[id] or 0)
  if not broken and bend<.001 then return end
  local rest=car:getBeamRestLength(id)
  if not bounded(rest,20) or rest<0 or not bounded(bend,1000) then return end
  if broken or bend>(k=="support" and .035 or .06) or replay[id] then damaged[k]=true end
  local section=out[k] or {shape={}}
  out[k]=section
  section[key]={rest,broken,bend}
  -- The game keeps quoting the old length of a bent arm. Measure it.
  if not broken and bend>=.02 and stiff(k,b) then
   local l=(car:getNodePosition(b.id1)-car:getNodePosition(b.id2)):length()
   if math.abs(l-rest)>.003 and math.abs(l-rest)<.15 then section[key][4]=math.floor(l*10000+.5)/10000 end
  end
 end)
 -- Once a rim is bent its small changes count too, or it comes back rounder.
 visit(d,function(b,owner,key,k)
  local was=rim[b.cid]
  if was and out[k] and not out[k][key] and k:match("^wheel%d$") and not car:beamIsBroken(b.cid) then
   local rest=car:getBeamRestLength(b.cid)
   if bounded(rest,20) and rest>0 and math.abs(rest-was)>.0003 then out[k][key]={rest,false,0} end
  end
 end)
 local where=places(d,car)
 visit(d,function(b,owner,key,k)
  local spot,row=where[b.cid],out[k] and out[k][key]
  if spot and row and k:match("^wheel%d$") then
   local w=spot[1]
   local r=out[k].rim or {n=w.n,beams=w.beams,size=w.size,from=k,rows={}}
   out[k].rim=r
   r.rows[spot[2]]={row[1]-rim[b.cid],row[2],row[3]}
  end
 end)
 for k in pairs(out) do
  if body420[k] and not damaged[k] then out[k]=nil end
 end
 if next(damaged) then
  for k,n in pairs(folded(d,car)) do
   out[k]=out[k] or {shape={}}
   out[k]["fold:"..k]={0,false,n}
  end
 end
 -- A damaged beam may have shifted a whole panel. Moving only its two
 -- endpoints stretches the intact metal on reload and creates new damage.
 if next(out) then
  local known=zoned(d)
  for i,key in pairs(known.labels) do
   local k=known.zones[i]
   if out[k] and not rides(k) then out[k].shape[key]=localPos(i) end
  end
 end
 if next(damaged) and next(out) then
  out.pose=pose(d,zoned(d),out,localPos)
  -- How long the rear springs lie between their hangers. The axle sits there.
  if out.frame or out.part_barstow_body then
   out.pose.leaves={}
   visit(d,function(b,owner,key,k)
    if k:match("^leaf") and (b.beamType or 0)==0 and (tonumber(b.beamSpring) or 0)>=1e6 and not car:beamIsBroken(b.cid) then
     out.pose.leaves[key]=math.floor((car:getNodePosition(b.id1)-car:getNodePosition(b.id2)):length()*10000+.5)/10000
    end
   end)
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
-- One that was open when the damage was recorded is left open.
local function relatch(open)
 for _,c in ipairs(latches()) do
  if c.getGroupState and c.getGroupState()~="broken" and c.reset and not (open and open[c.name]) then c.reset() end
 end
end
local function unlatch(open)
 for _,c in ipairs(latches()) do
  if open[c.name] and c.getGroupState and c.getGroupState()=="attached" and c.detachGroup then c.detachGroup() end
 end
end
local function point(v)
 return type(v)=="table" and bounded(v[1],8) and bounded(v[2],8) and bounded(v[3],8)
end
-- Best small turn and shift through a set of {position, move} rows. The
-- second pass leaves out the half that fits worst, which is the crushed end.
local function rigid(rows)
 local use=rows
 local sx,sy,sz,wx,wy,wz,cx,cy,cz
 local function at(x,y,z)
  x,y,z=x-cx,y-cy,z-cz
  return sx+wy*z-wz*y,sy+wz*x-wx*z,sz+wx*y-wy*x
 end
 for pass=1,3 do
  local n=#use
  sx,sy,sz,cx,cy,cz=0,0,0,0,0,0
  for _,r in ipairs(use) do cx,cy,cz,sx,sy,sz=cx+r[1]/n,cy+r[2]/n,cz+r[3]/n,sx+r[4]/n,sy+r[5]/n,sz+r[6]/n end
  local a,b,c,e,f,i,p,q,s=0,0,0,0,0,0,0,0,0
  for _,r in ipairs(use) do
   local x,y,z,u,v,w=r[1]-cx,r[2]-cy,r[3]-cz,r[4]-sx,r[5]-sy,r[6]-sz
   a=a+y*y+z*z;e=e+x*x+z*z;i=i+x*x+y*y;b=b-x*y;c=c-x*z;f=f-y*z
   p=p+y*w-z*v;q=q+z*u-x*w;s=s+x*v-y*u
  end
  local det=a*(e*i-f*f)-b*(b*i-f*c)+c*(b*f-e*c)
  if math.abs(det)<1e-6 then wx,wy,wz=0,0,0 else
   wx=(p*(e*i-f*f)-b*(q*i-f*s)+c*(q*f-e*s))/det
   wy=(a*(q*i-f*s)-p*(b*i-f*c)+c*(b*s-q*c))/det
   wz=(a*(e*s-q*f)-b*(b*s-q*c)+p*(b*f-e*c))/det
  end
  if pass==3 then break end
  local order={}
  for k,r in ipairs(rows) do
   local x,y,z=at(r[1],r[2],r[3])
   order[k]={(r[4]-x)^2+(r[5]-y)^2+(r[6]-z)^2,k}
  end
  table.sort(order,function(m,o) return m[1]<o[1] or m[1]==o[1] and m[2]<o[2] end)
  use={}
  for k=1,math.max(4,math.ceil(#rows/2)) do use[k]=rows[order[k][2]] end
 end
 return at
end
local shell={frame=true,part_barstow_body=true}
-- How far the metal near a point has gone, from a set of {position, move}.
local function near(rows,p)
 local x,y,z,sum=0,0,0,0
 for _,r in ipairs(rows) do
  local n=(p.x-r[1])^2+(p.y-r[2])^2+(p.z-r[3])^2+.01
  n=1/(n*n)
  x,y,z,sum=x+r[4]*n,y+r[5]*n,z+r[6]*n,sum+n
 end
 return x/sum,y/sum,z/sum
end
-- Only what bolts to the body follows it. The engine, its pan and the front
-- crossmember are one assembly and stay where the suspension holds them.
local function hung(k)
 return body420[k] and k~="frame" or k=="cooling" or k:match("^taillight_") or k:match("^quarterglass_") or k:match("^brace_F")
  or k:match("^part_barstow_mirror") or k:match("^part_barstow_doorpanel") or false
end
-- Only plain beams. Hinges, latches and dampers are meant to be off length.
local function plain(b) return (b.beamType or 0)==0 end
function M.apply(d,car,blocks,bs,coreIntact)
 impact.straight180(d,car)
 local rim,where=rims(d,car),places(d,car)
 local sections,found,skipped={},0,0
 local sat
 for k,v in pairs(blocks) do
  if type(v)=="string" then
   local ok,t=pcall(jsonDecode,v)
   if ok and type(t)=="table" and k=="pose" then sat=t
   elseif ok and type(t)=="table" then
    sections[k]=t
    for key in pairs(t) do if key~="shape" and key~="rim" then skipped=skipped+1 end end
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
 visit(d,function(b,owner,key,k)
  local rows=sections[k]
  local row=rows and rows[key]
  local r,spot=rows and rows.rim,where[b.cid]
  if type(r)=="table" and type(r.rows)=="table" then
   if spot then
    -- Another size of rim cannot take this shape. It stays marked as bent.
    local w,v=spot[1],r.rows[spot[2]]
    row=nil
    if type(v)=="table" and bounded(v[1],.2) and r.n==w.n and r.beams==w.beams and bounded(r.size,1e4) and math.abs(r.size-w.size)<.0015*w.beams then
     row={rim[b.cid]+v[1],v[2],v[3]}
    end
   elseif r.from~=k then row=nil end
  end
  if type(row)~="table" or not bounded(row[1],20) or row[1]<0 or not bounded(row[3],1000)
   or row[3]<0 or type(row[2])~="boolean" then return end
  local rest=car:getBeamRestLength(b.cid)
  if not row[2] and math.abs(rest-row[1])>math.max(.1,rest*1.5) then return end
  active[k]=true
  beams[b.cid]=row
  found=found+1;skipped=skipped-1
 end)
 -- A folded section may have no yielded beam to recognise it by.
 for k,t in pairs(sections) do
  if type(t["fold:"..k])=="table" then active[k]=true;found=found+1;skipped=skipped-1 end
 end
 if found==0 then return 0,skipped end
 for i,key in pairs(nodes(d)) do
  local k=group(d,{id1=i,id2=i},part(d,d.nodes[i]))
  local shape=active[k] and not rides(k) and sections[k].shape
  if type(shape)=="table" then node(i,shape[key]) end
 end
 -- Shells and rails that were straightened since put the rest back in place.
 local open
 local rails=not active.frame and sat and type(sat.rails)=="table" and sat.rails
 local pulled={}
 if rails then
  local known=zoned(d)
  for i,k in pairs(known.zones) do
   local q=k=="frame" and rails[known.labels[i]]
   if point(q) then
    q=rot*vec3(q[1],q[2],q[3])
    local p=car:getNodePosition(i)
    if (q-p):squaredLength()<9 then pulled[#pulled+1]={p.x,p.y,p.z,q.x-p.x,q.y-p.y,q.z-p.z} end
   end
  end
  if #pulled<8 then rails=false end
 end
 if sat and type(sat.base)=="table" and type(sat.nodes)=="table" then
  local good=true
  for _,k in ipairs(base) do if (sat.base[k] or false)~=(active[k] or false) and not (rails and k~="part_barstow_body") then good=false end end
  local seated=(sat.mounts or false)==(active.mounts or false)
  -- On straight rails the good parts are simply where a new car has them.
  if good then
   -- A door that was bent then and is straight now has moved away from its trim.
   local bent={door_L=true,door_R=true}
   for i,key in pairs(nodes(d)) do
    if sat.nodes[key] then bent[group(d,{id1=i,id2=i},part(d,d.nodes[i]))]=nil end
   end
   for i,key in pairs(nodes(d)) do
    local p=sat.nodes[key]
    if p and not target[i] then
     local k=group(d,{id1=i,id2=i},part(d,d.nodes[i]))
     local on=door(k)
     if (not rails or on and active[on]) and not (on and bent[on] and not active[on]) and not active[k] and not rides(k) and (seated or not driven(k)) and (k~="hanger" or active.frame or active.part_barstow_body) then node(i,p) end
    end
   end
  end
  if good then
   open=type(sat.open)=="table" and next(sat.open) and sat.open or nil
   if open then unlatch(open) end
  end
 end
 -- The crash also moved the spot the car is measured from. Lay the recorded
 -- shell back over this one so the undamaged end stays where it belongs.
 local zones,rows={},{}
 for i=0,#d.nodes do
  local n=d.nodes[i]
  if n then
   zones[i]=group(d,{id1=i,id2=i},part(d,n))
   local q=target[i]
   -- On a straight floor, or with no note of them, hangers go with the axle.
   if zones[i]=="hanger" and not q then zones[i]="rearHub"..((n.pos and n.pos.x or 0)>0 and 3 or 4) end
   if q and shell[zones[i]] then
    local p=car:getNodePosition(i)
    rows[#rows+1]={p.x,p.y,p.z,q.x-p.x,q.y-p.y,q.z-p.z}
   end
  end
 end
 if rails then
  -- Pulling the rails straight takes everything on them along. A bent panel
  -- keeps its own shape and goes with the end that moved least.
  local at=rigid(pulled)
  for _,r in ipairs(pulled) do
   local x,y,z=at(r[1],r[2],r[3])
   r[4],r[5],r[6]=r[4]-x,r[5]-y,r[6]-z
  end
  local whole={}
  for id in pairs(target) do
   local k=zones[id]
   if active[k] and not shell[k] then
    local x,y,z=near(pulled,car:getNodePosition(id))
    local n=x*x+y*y+z*z
    if not whole[k] or n<whole[k][4] then whole[k]={x,y,z,n} end
   end
  end
  for id,q in pairs(target) do
   local p=car:getNodePosition(id)
   local x,y,z=at(p.x,p.y,p.z)
   local m=whole[door(zones[id]) or zones[id]]
   local a,b,c
   if m then a,b,c=m[1],m[2],m[3] else a,b,c=near(pulled,p) end
   local home,own=vec3(q.x-x-a,q.y-y-b,q.z-z-c),vec3(q.x-x,q.y-y,q.z-z)
   -- Metal the rails never dragged along is not pushed the other way.
   target[id]=not m and (own-p):squaredLength()<(home-p):squaredLength() and own or home
  end
 elseif #rows>=8 then
  local at=rigid(rows)
  for id,q in pairs(target) do
   local p=car:getNodePosition(id)
   local x,y,z=at(p.x,p.y,p.z)
   target[id]=vec3(q.x-x,q.y-y,q.z-z)
  end
 end
 -- A shell that was straightened still sits on rails that were not.
 if active.frame and not active.part_barstow_body and sat and type(sat.base)=="table" and sat.base.part_barstow_body then
  local bent={}
  for id,q in pairs(target) do
   if zones[id]=="frame" then
    local p=car:getNodePosition(id)
    bent[#bent+1]={p.x,p.y,p.z,q.x-p.x,q.y-p.y,q.z-p.z}
   end
  end
  if #bent>0 then
   for i,k in pairs(zones) do
    if k=="part_barstow_body" and not target[i] then
     local p=car:getNodePosition(i)
     local x,y,z=near(bent,p)
     target[i]=vec3(p.x+x,p.y+y,p.z+z)
    end
   end
  end
 end
 -- A straight part hangs from bent metal. Move it whole, along with the
 -- bolted neighbour that is least out of place.
 local carry,moved={},{}
 for id in pairs(target) do moved[id]=true end
 visit(d,function(b,owner)
  if not plain(b) or rides(group(d,b,owner)) then return end
  for _,e in ipairs({{b.id1,b.id2},{b.id2,b.id1}}) do
   local k,q=zones[e[2]],target[e[1]]
   -- Straight rails hold it where it is.
   if not q and shell[zones[e[1]]] then q=car:getNodePosition(e[1]) end
   if q and not active[k] and hung(k) and not target[e[2]] and (hung(zones[e[1]]) or shell[zones[e[1]]]) then
    local p=car:getNodePosition(e[1])
    local x,y,z=q.x-p.x,q.y-p.y,q.z-p.z
    local n=x*x+y*y+z*z
    if not carry[k] or n<carry[k][4] then carry[k]={x,y,z,n} end
   end
  end
 end)
 for _,k in pairs(zones) do
  local on=door(k)
  if on and not active[on] then carry[k]=carry[on] end
 end
 for i,k in pairs(zones) do
  local c=carry[k]
  if c and not target[i] and c[4]>1e-6 then
   local p=car:getNodePosition(i)
   target[i]=vec3(p.x+c[1],p.y+c[2],p.z+c[3]);moved[i]=true
  end
 end
 -- An axle keeps its own height and shape, but it goes where the chassis it
 -- is bolted to has gone. Otherwise the arms take the whole difference.
 local axle={{},{}}
 visit(d,function(b,owner,key,k)
  if not plain(b) then return end
  for _,e in ipairs({{b.id1,b.id2},{b.id2,b.id1}}) do
   local q=target[e[1]]
   if q and rides(zones[e[2]]) and not rides(zones[e[1]]) then
    local p,at=car:getNodePosition(e[1]),d.nodes[e[2]].pos
    local side=axle[at and at.y<0 and 1 or 2]
    side[e[1]]={p.x,p.y,p.z,q.x-p.x,q.y-p.y,q.z-p.z}
   end
  end
 end)
 for n=1,2 do
  local x,y,z,c,list=0,0,0,0,{}
  for _,m in pairs(axle[n]) do x,y,z,c=x+m[4],y+m[5],z+m[6],c+1;list[c]=m end
  -- It turns with the chassis too, or one arm is pulled and the other pushed.
  axle[n]=c>=8 and rigid(list) or c>0 and (x*x+y*y+z*z)/(c*c)>1e-6 and function() return x/c,y/c,z/c end or false
 end
 for i,k in pairs(zones) do
  local at=d.nodes[i].pos
  local m=not target[i] and at and rides(k) and axle[at.y<0 and 1 or 2]
  if m then
   local p=car:getNodePosition(i)
   local x,y,z=m(p.x,p.y,p.z)
   target[i]=vec3(p.x+x,p.y+y,p.z+z);moved[i]=true
  end
 end
 -- Trunk and hood springs are built off length. Those stay as they are.
 local sprung={}
 -- The driveshaft slides two centimetres and no more. It and whatever joins an
 -- axle to the chassis keep the pull they had on the straight car.
 local link={}
 local function apart(b)
  local p,q=car:getNodePosition(b.id1),car:getNodePosition(b.id2)
  return (p-q):length(),((target[b.id1] or p)-(target[b.id2] or q)):length()
 end
 visit(d,function(b,owner)
  local shaft=owner:find("driveshaft") and b.beamType==2
  local row=beams[b.cid]
  if (target[b.id1] or target[b.id2]) and (shaft or plain(b) and rides(zones[b.id1])~=rides(zones[b.id2])) and not (row and row[2]) then
   local was,now=apart(b)
   if math.abs(now-was)>.001 then link[b.cid]=math.max(.01,car:getBeamRestLength(b.cid)+now-was) end
  end
 end)
 -- Props across the door openings, and between the engine and the metal around
 -- it, only push. In a crushed opening a new one would burst or shove.
 for i=0,#d.beams do
  local b=d.beams[i]
  if b and b.cid and b.beamType==7 and (target[b.id1] or target[b.id2]) and d.nodes[b.id1] and d.nodes[b.id2] then
   local _,now=apart(b)
   if now<car:getBeamRestLength(b.cid)*(tonumber(b.beamPrecompression) or 1) then car:setBeamLength(b.cid,now*.98) end
  end
 end
 visit(d,function(b)
  if plain(b) and (moved[b.id1] or moved[b.id2]) then
   local l=math.sqrt((car:getNodePosition(b.id1)-car:getNodePosition(b.id2)):squaredLength())
   sprung[b.cid]=math.abs(l-car:getBeamRestLength(b.cid))>.02
  end
 end)
 for id,p in pairs(target) do car:setNodePosition(id,p) end
 -- A new window goes into the opening the door has now. Its own lengths
 -- belong to a straight door and would burst it on the spot.
 visit(d,function(b,owner)
  if owner:match("^barstow_doorglass_") and not beams[b.cid] and active[group(d,b,owner)] then
   local l=((target[b.id1] or car:getNodePosition(b.id1))-(target[b.id2] or car:getNodePosition(b.id2))):length()
   if math.abs(l-car:getBeamRestLength(b.cid))>.001 then car:setBeamLength(b.cid,l) end
  end
 end)
 -- Everything was at rest when it was recorded. A plain beam that does not
 -- match its two ends now would pull until something tears.
 local fit={}
 visit(d,function(b,owner)
  if (moved[b.id1] or moved[b.id2]) and plain(b) and not sprung[b.cid] and (not rides(group(d,b,owner)) or zones[b.id1]=="hanger" or zones[b.id2]=="hanger") and not rides(zones[b.id1]) and not rides(zones[b.id2]) then
   local row=beams[b.cid]
   local l=math.sqrt(((target[b.id1] or car:getNodePosition(b.id1))-(target[b.id2] or car:getNodePosition(b.id2))):squaredLength())
   if l<20 and math.abs(l-(row and row[1] or car:getBeamRestLength(b.cid)))>.001 then car:setBeamLength(b.cid,l);fit[b.cid]=true;impact.eased[b.cid]=true end
  end
 end)
 for id,l in pairs(link) do
  if not fit[id] then car:setBeamLength(id,l);fit[id]=true;impact.eased[id]=true end
 end
 -- A few beams are only there to say when a part has come off. The fuel tank
 -- drops at a hundred newtons. They sit slack until the car is at rest.
 if car.setBeamSpringDamp then
  visit(d,function(b)
   local s=tonumber(b.beamStrength)
   local row=beams[b.cid]
   if s and s<=1000 and plain(b) and (moved[b.id1] or moved[b.id2]) and not (row and row[2])
     and type(b.beamSpring)=="number" and type(b.beamDamp)=="number" and not car:beamIsBroken(b.cid) then
    car:setBeamSpringDamp(b.cid,0,0,-1,-1)
    slack[b.cid]={b.beamSpring,b.beamDamp}
   end
  end)
 end
 local bent={}
 for id,row in pairs(beams) do
  -- A bent spoke pulls on a rim that is still round, and gives way again if
  -- it has to do that all at once. It goes in little by little, see M.draw.
  local was=rim[id]
  if was and where[id] and not fit[id] and not row[2] and math.abs(row[1]-was)>.002 then bent[id]={was,row[1],true}
  elseif not fit[id] then car:setBeamLength(id,row[1]) end
  if row[2] and not car:beamIsBroken(id) then car:breakBeam(id) end
  if row[3]>0 then
   replay[id]=row[3]
   -- The Barstow also puts radiator_damage on the support itself.
   -- Retain the displaced metal and every other native callback. Suppress
   -- just that duplicate event for the duration of THIS replay, never for
   -- the next hit or a real radiator beam.
   local beam=d.beams[id]
   local g=coreIntact and beam and part(d,beam)=="barstow_radsupport" and bs.deformGroupDamage and bs.deformGroupDamage.radiator_damage
   if g then
    local count,amount=g.eventCount,g.damage
    local triggers=bs.deformGroupsTriggerBeam
    local source=triggers and triggers.radiator_damage
    bs.onBeamDeformed(id,row[3])
    g.eventCount,g.damage=count,amount
    if triggers then triggers.radiator_damage=source end
   else bs.onBeamDeformed(id,row[3]) end
  end
 end
 car:commitLoad()
 relatch(open)
 M.open=open
 kept={car=car,beams=d.beams,blocks=blocks,torn={}}
 M.slow,kept.eased=bent,{}
 for id,row in pairs(beams) do
  if row[2] then kept.torn[id]=true end
  local now=car:getBeamRestLength(id)
  if not row[2] and not fit[id] and not bent[id] and bounded(row[4],20) and row[4]>.01 and math.abs(row[4]-now)<.15 then
   M.slow[id]={now,row[4]};kept.eased[id]=true;impact.eased[id]=true
  end
 end
 -- The rear springs take up their recorded length, and the axle comes along.
 local hung4=false
 for _,k in pairs(zones) do if k=="hanger" then hung4=true end end
 if hung4 and type(sat.leaves)=="table" then
  visit(d,function(b,owner,key,k)
   local id=b.cid
   local l=k:match("^leaf") and sat.leaves[key]
   local row=beams[id]
   local now=link[id] or car:getBeamRestLength(id)
   if bounded(l,20) and l>.01 and plain(b) and not (row and row[2]) and not car:beamIsBroken(id) and math.abs(l-now)>.001 and math.abs(l-now)<.12 then
    M.slow[id]={now,l};kept.eased[id]=true;impact.eased[id]=true
   end
  end)
 end
 local g=coreIntact and bs.deformGroupDamage and bs.deformGroupDamage.radiator_damage
 if g then
  local t=bs.deformGroupsTriggerBeam
  M.calm={g,g.eventCount,g.damage,t,t and t.radiator_damage}
 end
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
function M.clear() kept=nil;M.slow={};replay={};slack={};M.open=nil;impact.eased={};impact.ours={};M.calm=nil end
-- Called once the fitted mounts have settled. What they report now is ours.
-- The car itself takes a second or two more to come to rest.
local function trip(n)
 obj:queueGameEngineLua("local v=be:getObjectByID("..obj:getId()..") if v then v:queueLuaCommand(\"require('shadetreeDamage420').rest("..n..")\") end")
end
-- Bent arms and rods are drawn back to their bent length a little at a time,
-- with the wheel following. Doing it at once would tear them.
function M.draw(car,part)
 for id,v in pairs(M.slow or {}) do
  -- A rim is held at its bent length a moment longer, until it has followed.
  if (part<=1 or v[3]) and not car:beamIsBroken(id) then car:setBeamLength(id,v[1]+(v[2]-v[1])*math.min(1,part)) end
 end
end
local settling,trips
function M.rest(n)
 if not kept or kept.bend then return end
 if n==0 then M.settle(obj);settling,trips=HighPerfTimer and HighPerfTimer(),0 end
 trips=trips+1
 if next(M.slow or {}) and trips<=55 then M.draw(obj,trips/40) end
 if settling and (settling:stop()<2500 or trips<60) then trip(1);return end
 settling=nil;hold(v.data,obj)
end
-- For a car that is known to be still.
function M.hold(d,car) if kept and not kept.bend then hold(d,car) end end
function M.settle(car)
 car=car or obj
 for id,v in pairs(impact.eased) do
  if v==true and not (M.slow and M.slow[id]) then impact.eased[id]=math.abs(car:getBeamDeformation(id) or 0) end
 end
 for id,v in pairs(slack) do car:setBeamSpringDamp(id,v[1],v[2],-1,-1) end
 slack={}
 if M.open then unlatch(M.open);M.open=nil end
 local c=M.calm
 if c then
  c[1].eventCount,c[1].damage=c[2],c[3]
  if c[4] then c[4].radiator_damage=c[5] end
  M.calm=nil
 end
end
function M.restore(blocks,coreIntact)
 M.clear()
 local n,skipped=M.apply(v.data,obj,blocks,beamstate,coreIntact)
 log("I","Shadetree420","Restored "..n.." damaged beams, skipped "..skipped)
 -- There and back takes a few frames, which is long enough to settle.
 if kept then trip(0) end
end
-- BeamNG maintains a sparse deformation tracker for us. No graph walk or
-- JSON transfer on a clean drive, or when cruising with the same old ding.
local count170,sum170
local bent180,turn180=0,0
function M.poll170(token)
 rims(v.data,obj)
 local n,total=0,0
 for id,value in pairs(beamstate and beamstate.deformedBeams or {}) do
  if type(value)=="number" and value>=.001 then
   n=n+1
   total=total+(id+1)*math.floor(value*1000+.5)
  end
 end
 -- A bent wheel is not in that tracker. Look at the wheels about once a second.
 impact.straight180(v.data,obj)
 turn180=(turn180+1)%4
 if turn180==1 then bent180=impact.wheels180(obj) end
 if bent180>0 then n,total=n+1,total+bent180*7919 end
 if n>0 and (n~=count170 or total~=sum170) then
  count170,sum170=n,total
  M.send(token)
 else
  count170,sum170=n,total
  -- Work the names out on a quiet tick, not in the first frame of a crash.
  if n==0 and not zoned(v.data).rows then visit(v.data,function()end);folded(v.data,obj) end
  obj:queueGameEngineLua("if shadetree_crash410 then shadetree_crash410.sample420("..obj:getId()..","..token..",{}, {}) end")
 end
end
function M.send(token)
 local blocks=M.capture(v.data,obj)
 -- Nothing has hit the car while its record still stands.
 local hits=kept and {} or impact.read(v.data,obj)
 obj:queueGameEngineLua("if shadetree_crash410 then shadetree_crash410.sample420("..obj:getId()..","..token..","..serialize(blocks)..","..serialize(hits)..") end")
end
return M
