-- Native Barstow meshes read from the player's VFS by the showroom.
-- Each key denotes a physical piece. Several variants share one flexbody.
local M={assemblies={},bounds={}}
local body="/vehicles/barstow/barstow.dae"
local brakes="/vehicles/common/disc_brakes.dae"
local function add(key,w,l,h,...)
 key="r50_"..key
 M.assemblies[key]={...}
 M.bounds[key]={x=0,y=0,z=-h/2,w=w,l=l,h=h}
end
local function part(name,side,across)
 return {mesh="barstow_"..name,path=body,side=side,rot=across and {z=90} or nil}
end
local function brake(name,x,s,y,z)
 return {mesh="brake_"..name,path=brakes,scale={x=x,y=s,z=s},rot={y=y or 0,z=z or 0}}
end
for _,side in ipairs({1,-1}) do
 local left=side==1
 local k=left and "L" or "R"
 add("lower"..k,.476,.377,.101,part("lowerarm_F",side))
 add("upper"..k,.285,.192,.047,part("upperarm_F",side))
 add("knuckle"..k,.128,.261,.340,part("hub_F",side))
 add("spring"..k,.133,.124,.164,part("spring_F",side))
 add("shock"..k,.089,.080,.325,part("shock_F",side))
 add("tie"..k,.462,.045,.048,part("tierod_F",side))
 add("leaf"..k,1.212,.148,.258,part("leaf_R",side,true),part("leafblock_R",side,true))
 add("link"..k,.249,.577,.149,part("upperarm_R",side),part("lowerarm_R",side))
 add("rearShock"..k,.166,.170,.312,part("shock_R",side))
 add("coil"..k,.123,.122,.198,part("coilover_R",side))
 add("drum"..k,.089,.267,.267,part("brakedrum_R"..k))
 add("hub"..k,.050,.148,.148,brake("hub_5l",.6,1,0,left and 180 or 0))
 add("caliper"..k,.054,.072,.151,brake("caliper_standard_plain",.8,.87,left and 180 or 0))
 add("raceCaliper"..k,.068,.072,.202,brake("caliper_4pot_yellow_rotopad",.9,.86,left and 180 or 0))
end
add("disc",.014,.271,.271,brake("disc_solid",.8,.97))
add("raceDisc",.020,.281,.281,brake("disc_drilled",.9,.86))
add("sway",1.25,.336,.124,part("swaybar_F"))
add("rearBar",1.072,.388,.080,part("swaybar_R"))
add("axle",1.455,.317,.233,part("axle_R"))
add("box",.086,.177,.145,part("steeringbox"))
add("gearbox",.416,.716,.424,{mesh="barstow_transmission",path="/vehicles/barstow/barstow_engine.dae"})
add("shaft",1.705,.065,.065,part("driveshaft",nil,true))
function M.key(k,n,i)
 -- The workshop has its own of these two since 1.8.6. The native ones have a
 -- bellhousing cast on and other axes. They stay known for older saves.
 if k=="gearbox" or k=="shaft" then return end
 if k=="leaf" and n==3 then k="link"
 elseif k=="rearShock" and n>=7 then return
 elseif k=="rearShock" and n>=3 then k="coil"
 elseif k=="disc" and n==2 then k="raceDisc"
 elseif k=="caliper" and n==2 then k="raceCaliper" end
 local key="r50_"..k
 if M.assemblies[key] then return key end
 key=key..(i and i%2==0 and "R" or "L")
 if M.assemblies[key] then return key end
end
-- An older save's loose gearbox or shaft becomes the one drawn in the car.
function M.renew186(v,mesh,bounds)
 if v.model~="r50_gearbox" and v.model~="r50_shaft" then return end
 local b=bounds and bounds[mesh]
 if not b then return end
 v.model,v.w,v.l,v.h,v.across240=mesh,b.h,b.l,b.w,true
end
function M.register(bounds)
 if bounds then for key,b in pairs(M.bounds) do bounds[key]=b end end
end
-- Each stock left/right pair is two disconnected islands in a single
-- mesh. Preserve its normal, UV and material indices, and collapse unused
-- positions to avoid centering a single arm at the midpoint of the car.
function M.split500(geometry,side,m)
 local xyz,keep={},{}
 for x in geometry:match("<float_array[^>]*>([^<]+)"):gmatch("%S+") do xyz[#xyz+1]=x end
 local anchor
 for i=1,#xyz,3 do
  local x=m[1]*xyz[i]+m[2]*xyz[i+1]+m[3]*xyz[i+2]+m[4]
  if side*x>0 then keep[(i-1)/3]=true;anchor=i end
 end
 assert(anchor,"Missing suspension side")
 for i=1,#xyz,3 do
  if not keep[(i-1)/3] then
   for j=0,2 do xyz[i+j]=xyz[anchor+j] end
  end
 end
 geometry=geometry:gsub("(<float_array[^>]*>)[^<]+","%1"..table.concat(xyz," "),1)
 local total=0
 geometry=geometry:gsub("(<triangles[^>]*>.-<p>)([^<]+)(</p>%s*</triangles>)",function(head,list,tail)
  local step=0
  for off in head:gmatch('offset="(%d+)"') do step=math.max(step,tonumber(off)+1) end
  assert(step>0 and head:match('semantic="VERTEX"[^>]*offset="0"'))
  local ids,out={},{}
  for id in list:gmatch("%d+") do ids[#ids+1]=id end
  local stride=step*3
  for i=1,#ids,stride do
   if keep[tonumber(ids[i])] then
    assert(keep[tonumber(ids[i+step])] and keep[tonumber(ids[i+2*step])],"Unsplit suspension triangle")
    out[#out+1]=table.concat(ids," ",i,i+stride-1)
   end
  end
  if #out==0 then return "" end
  total=total+#out
  return head:gsub('count="%d+"','count="'..#out..'"',1)..table.concat(out," ")..tail
 end)
 assert(total>0,"Missing suspension faces")
 return geometry
end
return M
