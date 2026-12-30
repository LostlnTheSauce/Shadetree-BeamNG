-- Shadetree 0.50. Registered mesh references only. Preserve BeamNG UVs and
-- material bindings, build disposable shapes in the player's local VFS.
local M={}
local profile=require("shadetreeBarstow240")
local body=require("shadetreeBody500")
local running=require("shadetreeRunning500")
local still186=require("stgStill186")
local assemblies,shapes={},{ }
-- Same stamped Gavril dog dish used by 353m.pc. Transform its axle to
-- local +Z for placement on the bench and rotate it with the wheel.
assemblies.hubcap090={{mesh=profile.capMesh,path="/vehicles/common/hubcaps/hubcaps.dae",scale={1.05,1,1},rot={y=-90}}}
local collections={steelwheel_15b_14x6="steelies",wheel_27a_15x7="dreid_gravel_a",wheel_43a_15x10="alder_vulcan"}
local function wheels(key,rim,t)
 local rd=rim.dae or "/vehicles/common/wheels/wheels_collection/"..(collections[rim.mesh] or "generic_wheels")..".dae"
 local td=t.dae or "/vehicles/common/tires/"..(t.tread=="tire_03b_14x6_25" and "tires3" or "tires")..".dae"
 local list={{mesh=rim.mesh,path=rd,scale=rim.scale,material=rim.material},{mesh=t.tread,path=td,scale=t.scale,material=t.material},wheel=true}
 assemblies[key]=list
 return list
end
local function get(key)
 if assemblies[key] then return assemblies[key] end
 local entry=profile.service500 and profile.service500[key]
 if entry then return wheels(key,entry.rim,entry.tire) end
 return still186.list(key,body.assemblies[key]) or running.assemblies[key]
end
for _,rim in ipairs(profile.rims) do
 if not profile.service500 then
  for _,t in ipairs(rim.options) do wheels(t.service,rim,t) end
 end
end
-- Non-physical fitment buck. Never reconfigure a live project to try a rim.
assemblies.fit500={}
for name in ("body hood fender_L fender_R door_L door_R trunk windshield backlight grille headlight_L headlight_R bumper_F bumper_R doorglass_L doorglass_R quarterglass_L quarterglass_R"):gmatch("%S+") do
 table.insert(assemblies.fit500,{mesh="barstow_"..name,path="/vehicles/barstow/barstow.dae"})
end
function M.supports(key) return get(key)~=nil end
function M.fallback(key)
 local entry=profile.service500 and profile.service500[key]
 return entry and entry.fallback
end
-- Cache offsets for only the most recent archives. The wheel shop can
-- browse hundreds of mesh names without retaining every full XML document.
local sources,order={},{}
local function document(path)
 if sources[path] then
  for i,p in ipairs(order) do if p==path then table.remove(order,i);break end end
  order[#order+1]=path
  return sources[path]
 end
 local s=assert(readFile(path),path)
 local a={s=s,unit=tonumber(s:match('<unit[^>]*meter="([^"]+)"')) or 1}
 a.start=assert(s:find("<library_visual_scenes",1,true))
 local index={}
 for i,id in s:gmatch('()<geometry [^>]-id="([^"]+)"') do index[id]=i end
 a.index=index
 if #order==4 then sources[table.remove(order,1)]=nil end
 order[#order+1]=path
 sources[path]=a
 return a
end
local function transform(e,v,u)
 local rot,s,pos=e.rot or {},e.scale or {},e.pos or {}
 local x,y,z=math.rad(rot.x or 0),math.rad(rot.y or 0),math.rad(rot.z or 0)
 local sx,cx,sy,cy,sz,cz=math.sin(x),math.cos(x),math.sin(y),math.cos(y),math.sin(z),math.cos(z)
 local m={}
 for j=1,4 do
  local a,b,c=v[j]*u*(s.x or s[1] or 1),v[j+4]*u*(s.y or s[2] or 1),v[j+8]*u*(s.z or s[3] or 1)
  b,c=b*cx-c*sx,b*sx+c*cx
  a,c=a*cy+c*sy,c*cy-a*sy
  m[j],m[j+4],m[j+8],m[j+12]=a*cz-b*sz,b*cz+a*sz,c,v[j+12]
 end
 m[4],m[8],m[12]=m[4]+(pos.x or 0),m[8]+(pos.y or 0),m[12]+(pos.z or 0)
 return m
end
local function part(e)
 local doc=document(e.path)
 local src=doc.s
 local i=assert(src:find('name="'..e.mesh..'"',doc.start,true),e.mesh)
 local node=src:sub(i,assert(src:find("</node>",i,true))-1)
 local id=assert(node:match('<instance_geometry [^>]-url="#([^"]+)"'),e.mesh)
 local start=assert(doc.index[id],id)
 local _,last=src:find("</geometry>",start,true)
 local geometry=src:sub(start,last)
 local v={}
 local matrix=node:match("<matrix[^>]*>([^<]+)") or "1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"
 for n in matrix:gmatch("%S+") do v[#v+1]=assert(tonumber(n)) end
 if e.side then geometry=running.split500(geometry,e.side,v) end
 local m=transform(e,v,doc.unit)
 return {name=e.mesh,matrix=table.concat(m," "),m=m,geometry=geometry,binding=node:match("<instance_geometry.-</instance_geometry>")}
end
-- Tools, shop gear and the workshop's own parts, straight from their shapes.
local function own184(key)
 local path="/art/shapes/shadetree_grant/stg_"..key..".dae"
 if key:match("^[%w_]+$") and FS and FS:fileExists(path) then return {{mesh="stg_"..key,path=path}} end
end
local function preview(key)
 local list=get(key) or own184(key)
 if not list then return end
 local data={}
 for i,e in ipairs(list) do
  local p=part(e)
  local skin=e.material
  if type(skin)=="table" then local _,v=next(skin);skin=v end
  data[i]={name=p.name,matrix=p.matrix,geometry=p.geometry,skin=type(skin)=="string" and skin or nil,
   kind=list.wheel and (i==1 and "rim" or "tire") or nil}
 end
 return data
end
function M.preview(key)
 local ok,result=pcall(preview,key)
 if ok then return result end
 log("W","Shadetree","Preview unavailable "..tostring(result))
end
-- Find isolated nut components in the five-lug bolt circle. The recess
-- sleeves on rally rims are separate islands and must stay on the wheel.
local seats={}
local hardware=require("shadetreeLugs500")
function M.seats(key) return seats[key] end
local sizes={}
local function measure(p,low,high)
 local m=p.m
 local a=p.geometry:match("<float_array[^>]*>([^<]+)")
 for x,y,z in a:gmatch("(%S+)%s+(%S+)%s+(%S+)") do
  for i=1,3 do
   local j=4*i
   local f=m[j-3]*x+m[j-2]*y+m[j-1]*z+m[j]
   low[i],high[i]=math.min(low[i],f),math.max(high[i],f)
  end
 end
end
local function build(key,list)
 local nodes,mat,geo,used,ps={},{},{},{},{}
 local low,high={1e6,1e6,1e6},{-1e6,-1e6,-1e6}
 for i,e in ipairs(list) do
  local p=part(e)
  ps[i]=p
  if not e.back then measure(p,low,high) end
 end
 local size={}
 for j=1,3 do size[j]=high[j]-low[j];size[j+3]=(low[j]+high[j])*.5 end
 sizes[key]=size
 for i,p in ipairs(ps) do
  local m=p.m
  if list.wheel then
   m={-m[9],-m[10],-m[11],-m[12],m[5],m[6],m[7],m[8],m[1],m[2],m[3],m[4],0,0,0,1}
   if i==1 then
    local ok,g,points=pcall(hardware,p,m)
    if ok then p.geometry=g;seats[key]=points end
   end
  else
   for j=1,3 do m[j*4]=m[j*4]-size[j+3] end
   for j=1,8 do m[j]=-m[j] end
  end
  local prefix="stg"..i.."_"
  local function scoped(s)
   return (s:gsub('id="([^"]+)"','id="'..prefix..'%1"'):gsub('source="#','source="#'..prefix):gsub('url="#','url="#'..prefix))
  end
  geo[i]=scoped(p.geometry)
  local override=list[i].material
  local paints={}
  local binding=scoped(p.binding or ('<instance_geometry url="#'..p.geometry:match('id="([^"]+)"')..'"/>'))
  for id in binding:gmatch('target="#([^"]+)"') do
   -- The game names them x-material, the workshop's own shapes stg_x_mat.
   local label=id:gsub("%-material$",""):gsub("^(stg_.+)_mat$","%1")
   if type(override)=="table" then label=override[label] or label end
   label=still186.paint(label)
   if not used[label] then
    mat[#mat+1]='<material id="'..label..'-material" name="'..label..'"><instance_effect url="#mat"/></material>'
    used[label]=true
   end
   paints[id]=label.."-material"
  end
  binding=binding:gsub('target="#([^"]+)"',function(id) return 'target="#'..paints[id]..'"' end)
  local tag="stg500_"..i
  nodes[i]='<node id="'..tag..'" name="'..tag..'" type="NODE"><matrix sid="transform">'..table.concat(m," ")..'</matrix>'..binding..'</node>'
 end
 local xml=[[<?xml version="1.0" encoding="utf-8"?><COLLADA xmlns="http://www.collada.org/2005/11/COLLADASchema" version="1.4.1">
 <asset><unit meter="1" name="meter"/><up_axis>Z_UP</up_axis></asset>
 <library_effects><effect id="mat"><profile_COMMON><technique sid="common"><lambert><diffuse><color>0.5 0.5 0.5 1</color></diffuse></lambert></technique></profile_COMMON></effect></library_effects>
 <library_materials>]]..table.concat(mat)..'</library_materials><library_geometries>'..table.concat(geo)..'</library_geometries><library_visual_scenes><visual_scene id="Scene" name="Scene">'..table.concat(nodes)..'</visual_scene></library_visual_scenes><scene><instance_visual_scene url="#Scene"/></scene></COLLADA>'
 local path="/temp/stg500/"..key..".dae"
 if not FS:fileExists(path) or readFile(path)~=xml then writeFile(path,xml) end
 assert(FS:fileExists(path),path)
 return path
end

local function load(key)
 local list=get(key)
 if not list or not key:match("^[%w_]+$") then return end
 local id=key
 if shapes[id]==nil then
  local ok,path=pcall(build,key,list)
  shapes[id]=ok and path or false
  if not ok and log then log("W","Shadetree","Unavailable "..id.." "..tostring(path)) end
 end
 return shapes[id],sizes[key],list.wheel
end
function M.shape(key) return load(key) end
M.bodyShape=M.shape
-- Which wheel stands in each well when the store shows a set on the stock
-- body. One axle is the wheel on sale, the other keeps the car's own tires.
function M.fit500(d,id,both)
 local entry=profile.service500 and profile.service500[id]
 local car=d and d.business and d.business.car500
 -- "own" stands the car on the wheels it wears now, to try a body part on.
 if not entry and id~="own" or not car then return end
 local out={}
 for _,i in ipairs({1,3}) do
  local ok,_,t=pcall(profile.resolve,d,i,car.wheels[i])
  local tire=entry and (both or entry.rim.corner==i) and entry.tire or ok and t or entry and entry.tire
  if not tire then return end
  for _,side in ipairs({-1,1}) do
   out[#out+1]={key=side==-1 and tire.rightService or tire.service,side=side,front=i==1,
    sale=entry and (both or entry.rim.corner==i) or nil}
  end
 end
 return out
end
-- TSStatic has no per-vehicle paint input. Use the same ten paints as
-- stgCustomer093, retaining the native tire, UVs, holes and stamped details.
-- Only rendering aliases created from a known stock wheel get its bounds.
local base141={}
function M.customerBase(key) return base141[key] end
function M.customerWheel(key,paint)
 if not profile.service500[key] then return key end
 local color=type(paint)=="number" and paint%1==0 and paint>=1 and paint<=10 and paint or nil
 local id=(color and "br141_"..color.."_" or "br90Chrome_")..key
 if not assemblies[id] then
  local source=get(key)
  if not source or not source.wheel or source[1].mesh~="steelwheel_15b_14x6" then return key end
  local rim={}
  for k,v in pairs(source[1]) do rim[k]=v end
  rim.material={steelwheel_15b=color and "stg_servicePaint141_"..color or "stg_serviceChrome090"}
  base141[id]=key
  assemblies[id]={rim,source[2],wheel=true}
 end
 return M.shape(id) and id or key
end
return M
