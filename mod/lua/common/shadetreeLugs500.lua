-- Identify the five nut heads in a transformed BeamNG wheel. This runs
-- once per service shape. The native car and catalog geometry stay intact.
local pi=math.pi
local pitch=2*pi/5
local function polar(x,y,z)
 return {x=x,y=y,z=z,angle=math.atan2(y,-x)}
end
local function byAngle(a,b) return a.angle<b.angle end
local function regular(points)
 if #points~=5 then return false end
 table.sort(points,byAngle)
 local r0,z0
 for j,a in ipairs(points) do
  local r=math.sqrt(a.x*a.x+a.y*a.y)
  if r<.043 or r>.087 then return false end
  if j==1 then r0,z0=r,a.z
  elseif math.abs(a.angle-points[j-1].angle-pitch)>.055 or math.abs(r-r0)>.003 or math.abs(a.z-z0)>.004 then return false end
 end
 return true
end
-- Mesh islands may span more than one COLLADA material. Keep original
-- normal/UV indices, and keep full polygons on quad-based wheels.
local function read(geometry,join)
 local blocks={}
 local function parse(block)
  local head,text=block:match("^(.-<p>)([^<]+)</p>")
  assert(text)
  local step=0
  for n in head:gmatch('offset="(%d+)"') do step=math.max(step,tonumber(n)+1) end
  local input=assert(head:match('<input [^>]-semantic="VERTEX"[^>]*>'))
  local offset=tonumber(input:match('offset="(%d+)"')) or 0
  local ids,counts={},{}
  for n in text:gmatch("%d+") do ids[#ids+1]=tonumber(n) end
  local vcount=head:match("<vcount>([^<]+)</vcount>")
  if vcount then for n in vcount:gmatch("%d+") do counts[#counts+1]=tonumber(n) end
  else for j=1,#ids,step*3 do counts[#counts+1]=3 end end
  local i=1+offset
  for _,n in ipairs(counts) do
   for j=1,n-1 do join(ids[i],ids[i+j*step]) end
   i=i+n*step
  end
  assert(i==#ids+1+offset)
  blocks[#blocks+1]={head=head,ids=ids,counts=counts,offset=offset,step=step,poly=vcount}
 end
 for block in geometry:gmatch("<triangles[^>]*>.-</p>") do parse(block) end
 for block in geometry:gmatch("<polylist[^>]*>.-</p>") do parse(block) end
 assert(#blocks>0)
 return blocks
end
local function strip(geometry,blocks,remove)
 local k=0
 local function rewrite(original)
  k=k+1
  local b=blocks[k]
  local kept,counts={},{}
  local i=1
  for _,n in ipairs(b.counts) do
   local last=i+n*b.step-1
   if not remove(b.ids,i+b.offset,last,b.step) then
    kept[#kept+1]=table.concat(b.ids," ",i,last)
    counts[#counts+1]=n
   end
   i=last+1
  end
  if #kept==#b.counts then return original end
  local h=b.head:gsub('count="%d+"','count="'..#kept..'"',1)
  if b.poly then h=h:gsub("<vcount>[^<]+</vcount>","<vcount>"..table.concat(counts," ").."</vcount>") end
  return h..table.concat(kept," ").."</p>"
 end
 geometry=geometry:gsub("<triangles[^>]*>.-</p>",rewrite)
 return (geometry:gsub("<polylist[^>]*>.-</p>",rewrite))
end
-- The recessed eight-sided fasteners on wheel_02 share the foot of the
-- head with the wheel. Two fivefold rings of 8 vertices, a closed front
-- and 16 side triangles per nut distinguish those from the rim itself.
local function joined(points,vertices,blocks)
 local levels={}
 for id,v in pairs(vertices) do
  if v.r>.038 and v.r<.079 then
   local h=math.floor(v.z*1000+.5)
   levels[h]=levels[h] or {}
   table.insert(levels[h],id)
  end
 end
 for height,top in pairs(levels) do
  if #top==40 then
   local groups={}
   for _,id in ipairs(top) do
    local v=vertices[id]
    local j=math.floor(math.atan2(v.y,-v.x)/pitch+.5)%5+1
    local g=groups[j] or {x=0,y=0,z=0,n=0}
    g.x,g.y,g.z,g.n=g.x+v.x,g.y+v.y,g.z+v.z,g.n+1
    groups[j]=g
   end
   local seats={}
   for _,g in pairs(groups) do
    if g.n==8 then seats[#seats+1]=polar(g.x/8,g.y/8,g.z/8-.013) end
   end
   if regular(seats) then
    for h,foot in pairs(levels) do
     if #foot==40 and height-h>=8 and height-h<=24 then
      local locations={}
      for j,s in ipairs(seats) do
       for _,ids in ipairs({top,foot}) do
        for _,id in ipairs(ids) do
         local v=vertices[id]
         if (v.x-s.x)^2+(v.y-s.y)^2<.015^2 then locations[id]=j end
        end
       end
      end
      local function remove(ids,i,last,step)
       local j=locations[ids[i]]
       if not j then return false end
       for q=i+step,last,step do if locations[ids[q]]~=j then return false end end
       return j
      end
      local count={0,0,0,0,0}
      for _,b in ipairs(blocks) do
       local i=1
       for _,n in ipairs(b.counts) do
        local j=remove(b.ids,i+b.offset,i+n*b.step-1,b.step)
        if j then count[j]=count[j]+n-2 end
        i=i+n*b.step
       end
      end
      if math.min(unpack(count))==22 and math.max(unpack(count))==22 then
       for i=1,5 do points[i]=seats[i] end
       return remove
      end
     end
    end
   end
  end
 end
end
-- With a smooth center cap there is no separate nut in the source. Put
-- the workshop nuts against the actual outside surface on the bolt circle
-- by projecting the center of each seat through the wheel's triangles.
local function face(points,vertices,blocks)
 local candidates={}
 for j=1,5 do
  local a=(j-1)*pitch
  candidates[j]=polar(-.057*math.cos(a),.057*math.sin(a),-.5)
 end
 local function project(a,b,c)
  local ux,uy=b.x-a.x,b.y-a.y
  local vx,vy=c.x-a.x,c.y-a.y
  local det=ux*vy-uy*vx
  if math.abs(det)<1e-10 then return end
  for _,s in ipairs(candidates) do
   local dx,dy=s.x-a.x,s.y-a.y
   local u,v=(dx*vy-dy*vx)/det,(dy*ux-dx*uy)/det
   if u>=-.00001 and v>=-.00001 and u+v<=1.00001 then
    s.z=math.max(s.z,a.z+u*(b.z-a.z)+v*(c.z-a.z))
   end
  end
 end
 for _,b in ipairs(blocks) do
  local i=1+b.offset
  for _,n in ipairs(b.counts) do
   local a=vertices[b.ids[i]]
   for j=1,n-2 do
    local v,w=vertices[b.ids[i+b.step*j]],vertices[b.ids[i+b.step*(j+1)]]
    if math.min(a.x,v.x,w.x)<=.057 and math.max(a.x,v.x,w.x)>=-.057 and
       math.min(a.y,v.y,w.y)<=.057 and math.max(a.y,v.y,w.y)>=-.057 then project(a,v,w) end
   end
   i=i+n*b.step
  end
 end
 for _,s in ipairs(candidates) do if s.z<-.015 then return end end
 table.sort(candidates,byAngle)
 for i=1,5 do points[i]=candidates[i] end
 points.projected=true
end
local function hardware(p,m)
 if p.service then return p.service,p.seats end
 local xyz,parents={},{}
 for x in p.geometry:match("<float_array[^>]*>([^<]+)"):gmatch("%S+") do xyz[#xyz+1]=tonumber(x) end
 local function root(i)
  while parents[i] do i=parents[i] end
  return i
 end
 local function join(a,b)
  a,b=root(a),root(b)
  if a~=b then parents[math.max(a,b)]=math.min(a,b) end
 end
 local blocks=read(p.geometry,join)
 local vertices,groups={},{}
 for i=1,#xyz,3 do
  local index=(i-1)/3
  local id=root(index)
  local function row(j) return xyz[i]*m[j]+xyz[i+1]*m[j+1]+xyz[i+2]*m[j+2]+m[j+3] end
  local x,y,z=row(1),row(5),row(9)
  local g=groups[id] or {n=0,x=0,y=0,z=-1,low=1,inner=1,outer=0}
  vertices[index]={x=x,y=y,z=z,r=math.sqrt(x*x+y*y),g=g}
  g.n,g.x,g.y,g.z,g.low=g.n+1,g.x+x,g.y+y,math.max(g.z,z),math.min(g.low,z)
  groups[id]=g
 end
 for _,g in pairs(groups) do g.x,g.y=g.x/g.n,g.y/g.n end
 for _,v in pairs(vertices) do
  local g=v.g
  local r=math.sqrt((v.x-g.x)^2+(v.y-g.y)^2)
  g.inner,g.outer=math.min(g.inner,r),math.max(g.outer,r)
 end
 local points,heads={},{}
 for _,g in pairs(groups) do
  local x,y=g.x,g.y
  local r=math.sqrt(x*x+y*y)
  if r>.043 and r<.087 and g.n>=8 and g.n<=80 and g.outer<.019 and g.outer>.006 and g.inner<.012 then
   if g.z-g.low>.006 and g.z-g.low<.045 then
    points[#points+1]=polar(x,y,g.z-.013)
    heads[g]=true
   end
  elseif r>.15 and g.n<=50 and g.n>=10 and (not points.valve or g.z>points.valve.z) then
   points.valve={x=x,y=y,z=g.z}
  end
 end
 local remove
 if regular(points) then
  -- Some meshes split the face from the hex barrel. Strip both, without
  -- touching sleeves or washers behind the barrel.
  for _,g in pairs(groups) do
   if not heads[g] and g.outer<.012 and g.n>=6 and g.z-g.low<.006 then
    for _,s in ipairs(points) do
     if math.abs(g.z-s.z-.013)<.001 and (g.x-s.x)^2+(g.y-s.y)^2<.001^2 then heads[g]=true end
    end
   end
  end
  remove=function(ids,i) return heads[vertices[ids[i]].g] end
 else
  points={valve=points.valve}
  remove=joined(points,vertices,blocks)
  if remove then points.joined=true else face(points,vertices,blocks) end
 end
 p.service=remove and strip(p.geometry,blocks,remove) or p.geometry
 p.seats=points
 return p.service,points
end
return hardware

