-- Barstow five-lug fitment data. No stock geometry is bundled. The wheel
-- and tire IDs select installed parts, tread identifies their native mesh,
-- service identifies our independent removable model. All lengths in metres.
local M={id="barstow",wheelFace=.067,lugRadius=.057,halfTrack=.75,
 corners={"FL","FR","RL","RR"},rimNames={"Steel","Rally","Five-spoke","Drag","Slick","Track"},
 capMesh="gavril_hubcap_01a_10"}
M.engine="barstow_engine_v8_353"
M.intake="barstow_intake_v8_stock"
M.hood={edge="h6",base="h8",openGap=.68,reach=2.25,nose=2.32,height=.82}
M.driveline={
 differential="barstow_differential_R",finalDrive="barstow_finaldrive_R",ratioVar="$finaldrive_R",
 radiator="barstow_radiator",raceRadiator="barstow_radiator_race",
 exhaust="barstow_exhaust_v8",raceExhaust="barstow_exhaust_v8_race",
 transmission="barstow_transmission",gearboxes={"4M","5M","6M_race","3A","4A_drag","3A"},
 flywheel="barstow_flywheel",lightWheel="barstow_flywheel_light",raceWheel="barstow_flywheel_race",
 converter="barstow_converter",highStall="barstow_converter_hi",dragConverter="barstow_converter_drag",
 stalls={"barstow_converter_drag_med","barstow_converter_drag_hi","barstow_converter_drag_lo","barstow_converter_drag_med"}
}
M.maskSlots={"wheel_F_5","wheel_R_5","barstow_transmission","barstow_driveshaft","barstow_exhaust_v8","barstow_brake_F","barstow_brake_R","barstow_spring_F","barstow_shock_F","barstow_shock_R","barstow_leaf_R","barstow_swaybar_F","barstow_swaybar_R"}
function M.wheelSlot(i) return i<=2 and "wheel_F_5" or "wheel_R_5" end
-- BeamNG resolves duplicate flexbody names at spawn. Classify the bound hub
-- in vehicle space once per mask, never infer the corner from the D suffix.
-- Local +X is driver-left and -Y is forward on the Barstow.
function M.corner(body,nodes)
 local p=body.pos
 local x,y=p and tonumber(p.x),p and tonumber(p.y)
 if not x or not y or math.abs(y)<.5 then
  local a,b,count=0,0,0
  for _,cid in ipairs(body._group_nodes or {}) do
   local n=nodes and nodes[cid]
   if n and n.pos and n.pos.x and n.pos.y then
    a,b,count=a+n.pos.x,b+n.pos.y,count+1
   end
  end
  if count==0 then return end
  x,y=a/count,b/count
 end
 if math.abs(x)<.25 or math.abs(y)<.5 then return end
 return (y<0 and 1 or 3)+(x<0 and 1 or 0)
end
-- The first three entries of every option are tire suffix, compound and label.
-- Option and kit order are stable IDs in existing saves.
M.rims={
 {mesh="steelwheel_15b_14x6",options={
  {"695_14_thinww",1,"6.95-14 touring",halfWidth=.091,radius=.325,tread="tire_03b_14x6_25",service="u5wheel1"},
  {"175_65_14_sport_2",2,"175/65R14 sport",halfWidth=.088,radius=.290,tread="tire_01a_14x6_23",service="r6mount1_2"},
  {"195_75_14_standard",1,"195/75R14 street",halfWidth=.097,radius=.317,tread="tire_01a_15x7_27",service="r6mount1_3"},
 }},
 {mesh="wheel_27a_15x7",options={
  {"215_65_15_sport",2,"215/65R15 sport",halfWidth=.105,radius=.330,tread="tire_01c_14x7_26",service="u5wheel2"},
  {"215_65_15_standard",1,"215/65R15 street",halfWidth=.105,radius=.338,tread="tire_01a_15x8_26",service="r6mount2_2"},
  {"195_50_15_race",5,"195/50R15 race",halfWidth=.098,radius=.290,tread="tire_01f_15x7_23",service="r6mount2_3"},
 }},
 {mesh="wheel_06a_17x8",options={
  {"225_45_17_sport",3,"225/45R17 sport",halfWidth=.113,radius=.315,tread="tire_01a_17x8_25",service="u5wheel3"},
  {"225_45_17_race",6,"225/45R17 race",halfWidth=.113,radius=.315,tread="tire_01f_17x8_25",service="r6mount3_2"},
  {"225_50_17_standard",1,"225/50R17 street",halfWidth=.111,radius=.330,tread="tire_01a_17x8_26",service="r6mount3_3"},
 }},
 {mesh="wheel_09a_15x10",options={
  {"26_10_15_drag",4,"26x10-15 drag",halfWidth=.141,radius=.333,tread="tire_01d_15x10_26",service="u5wheel4"},
  {"27_10_15_race",5,"27x10-15 slick",halfWidth=.144,radius=.343,tread="tire_01d_15x10_27",service="r6mount4_2"},
  {"275_50_15_sport",3,"275/50R15 sport",halfWidth=.138,radius=.322,tread="tire_01a_15x10_25",service="r6mount4_3"},
 }},
 {mesh="wheel_43a_15x10",options={
  {"27_10_15_race",5,"27x10-15 slick",halfWidth=.144,radius=.343,tread="tire_01d_15x10_27",service="u5wheel5"},
  {"26_10_15_drag",4,"26x10-15 drag",halfWidth=.141,radius=.333,tread="tire_01d_15x10_26",service="r6mount5_2"},
  {"275_50_15_sport",3,"275/50R15 sport",halfWidth=.138,radius=.322,tread="tire_01a_15x10_25",service="r6mount5_3"},
 }},
 {mesh="wheel_23a_17x8",options={
  {"225_45_17_race",6,"225/45R17 race",halfWidth=.113,radius=.315,tread="tire_01f_17x8_25",service="u5wheel6"},
  {"225_45_17_sport",3,"225/45R17 sport",halfWidth=.113,radius=.315,tread="tire_01a_17x8_25",service="r6mount6_2"},
  {"225_50_17_standard",1,"225/50R17 street",halfWidth=.111,radius=.330,tread="tire_01a_17x8_26",service="r6mount6_3"},
 }},
 {mesh="wheel_09a_15x4",options={
  {"26_4_15_drag",4,"26x4-15 runner",halfWidth=.067,radius=.330,tread="tire_01d_15x4_26",service="u5runner"},
  {"27.5_4_15_drag",4,"27.5x4-15 runner",halfWidth=.067,radius=.350,tread="tire_01d_15x4_27",service="r6mount7_2"},
 }},
 {mesh="wheel_09a_15x8",tireSlotSuffix="_alt",options={
  {"225_50_15_alt_race",5,"225/50R15 slick",halfWidth=.113,radius=.306,tread="tire_01f_15x8_24",service="r6mount8_1"},
  {"225_50_15_alt_sport",3,"225/50R15 sport",halfWidth=.113,radius=.305,tread="tire_01a_15x7_24",service="r6mount8_2"},
  {"225_50_15_alt_standard",1,"225/50R15 street",halfWidth=.113,radius=.305,tread="tire_01a_15x7_24",service="r6mount8_3"},
 }},
}
-- The old six kit numbers and their tire positions are part of the save
-- format. Bind them to the native identifiers before indexing additional
-- parts. New IDs derive from part names, never from a sort or page number.
local data=extensions and require("shadetreeWheelData500") or dofile("mod/lua/common/shadetreeWheelData500.lua")
local axles={[1]={},[3]={}}
local old,slots={},{}
M.service500,M.mesh500,M.wheels500={},{},{}
for _,i in ipairs({1,3}) do
 for n=1,6 do
  local a=M.rims[i==1 and ({[4]=7,[5]=8})[n] or n]
  old[a.mesh..(i==1 and "_F" or "_R")]={n,a}
 end
end
for _,v in ipairs(data.tires) do
 local slot=v[3]
 slots[slot]=slots[slot] or {}
 table.insert(slots[slot],v)
 M.mesh500[v[5]],M.mesh500[v[6]]="tread","tread"
end
for _,v in ipairs(data.wheels) do
 local id,part,side,name,size,finish,slot,default,mesh,right,scale,value,width=unpack(v)
 local i=side=="F" and 1 or 3
 local legacy=old[part]
 local n=legacy and legacy[1] or id
 local a={id=n,family=id,corner=i,part=part,name=name,size=size,finish=finish,slot=slot,mesh=mesh,right=right,
  dae=data.paths[mesh],scale=scale,value=value,options={},byId={},byFamily={}}
 local function add(t,prior,j)
  local option=j or t[1]
  local service=prior and prior.service or ("r6mountX"..side..n.."_"..option)
  local half=prior and prior.halfWidth or math.max(t[9],t[12],width)
  local radius=prior and prior.radius or t[8]
  local b={prior and prior[1] or t[2]:gsub("^tire_[FR]_",""),prior and prior[2] or t[10],prior and prior[3] or t[4],
   id=option,family=t[1],part=t[2],name=t[4],tread=t[5],right=t[6],dae=data.paths[t[5]],scale=t[7],
   halfWidth=half,radius=radius,value=t[11],service=service}
  a.byId[option],a.byFamily[t[1]]=b,b
  a.options[#a.options+1]=b
  M.service500[service]={rim=a,tire=b,bounds={x=0,y=0,z=-half,w=2*radius,l=2*radius,h=2*half},
   fallback=half<.078 and "u5runner" or half>.132 and "u5wheel4" or radius<.315 and "u5wheel1" or "u5wheel3"}
  if mesh~=right or t[5]~=t[6] then
   -- Directional meshes have separate geometry in the same DAE. Both
   -- share the native +X rim axis before the right bank's 180 degree turn.
   b.rightService=service.."_R"
   local original=M.service500[service]
   M.service500[b.rightService]={rim={mesh=right,scale=scale,dae=a.dae},
    tire={id=option,tread=b.right,scale=b.scale,dae=b.dae,name=b.name},bounds=original.bounds,fallback=original.fallback}
  end
 end
 if legacy then
  for j,opt in ipairs(legacy[2].options) do
   for _,t in ipairs(slots[slot]) do if t[2]=="tire_"..side.."_"..opt[1] then add(t,opt,j);break end end
   assert(a.byId[j],part..": missing legacy tire "..opt[1])
  end
 end
 for _,t in ipairs(slots[slot]) do if t[2]==default and not a.byFamily[t[1]] then add(t) end end
 for _,t in ipairs(slots[slot]) do if not a.byFamily[t[1]] then add(t) end end
 M.mesh500[mesh],M.mesh500[right]="rim","rim"
 axles[i][n]=a
 M.wheels500[#M.wheels500+1]=a
end
M.rims=M.wheels500
function M.rim500(i,n) return axles[i<=2 and 1 or 3][n] end
function M.beadRadius(a) return tonumber(a.size:match("^(%d+)x"))*.0127 end
function M.valveRadius(i,n) return M.beadRadius(M.rim500(i,n))-.006 end
function M.choices(i,n) local a=M.rim500(i,n);return a and a.options end
function M.label500(p,model)
 local entry=M.service500[model]
 if not entry or not model:match("^r6mountX") then return p.name end
 local t=entry.tire
 local bank=t.rightService and " / LH" or model:match("_R$") and " / RH" or ""
 local a=M.rim500(p.k=="front" and 1 or 3,p.id)
 return (p.k=="front" and "Front / " or "Rear / ")..a.name.." "..a.size.." "..a.finish.." / "..t.name..bank
end
function M.wheel(i,n) return "t"..i..n end
function M.rubber500(i,n)
 return (i<=2 and "F" or "R")..n..(n>6 and "_" or "")
end
function M.resolve(d,i,n,override)
 local a=M.rim500(i,n)
 if not a then return end
 local r=d and d.vehicle600 and d.vehicle600.running
 local j=override or r and r.fit and r.fit[M.wheel(i,n)]
 return a,j and a.byId[j] or not j and a.options[1] or nil
end
-- A loaded trolley is a support in its own right. Only free the corner
-- whose tire clears the slab. Check the incoming tire on an empty hub.
function M.supported440(u)
 return u.lift=="post" or u.stands or (u.rig350 and u.lift=="jack")
end
function M.clear440(d,u,i)
 if u.clear100 then return u.clear100[i]==true end
 if u.lift=="post" then return true end
 if not M.supported440(u) then return false end
 local r=u.rig350
 if not r then return true end
 local hub=r.hubs and r.hubs[i]
 if not (hub and r.ground) then return false end
 local n=d.business.car500.wheels[i]
 if n==0 and u.hand==(i<=2 and "front" or "rear") then n=u.part end
 local _,t=M.resolve(d,i,n)
 return hub.z-r.ground>(t and t.radius or .20)+.003
end
function M.parts(d,i,n)
 local a,t=M.resolve(d,i,n)
 if not t then return end
 local k=i<=2 and "F" or "R"
 return {wheelSlot=M.wheelSlot(i),wheel=a.part,mesh=i%2==1 and a.mesh or a.right,
  tireSlot=a.slot,tire=t.part,tread=i%2==1 and t.tread or t.right,
  capSlot=n==1 and "hubcap_"..k.."_14_alt" or nil,cap=n==1 and "gavril_hubcap_01a_14_"..k or nil}
end
-- Work meshes and grab points relative to the actual hub, mirrored per bank.
M.at={
 lower={-.15,0,-.14},upper={-.158,0,.138},knuckle={-.148,0,0},spring={-.228,0,-.107},shock={-.228,0,-.107},
 -- The steel wheel web comes within 1 mm of the axle plane. Keep the
 -- installed caliper bolt faces behind it, with the rotor between the pads.
 tie={-.15,-.152,-.067},hub={-.037,0,0},disc={-.072,0,0},caliper={-.067,-.115,.019},pad={-.067,-.115,.019},
 hose={-.082,-.136,.058},leaf={-.176,0,-.106},rearShock={-.238,.025,-.125},rearHub={-.046,0,0},
 cylinder={-.048,0,.079},shoe={-.048,0,0},drum={-.024,0,0},rearHose={-.104,.011,.078}
}
M.handles={
 lower={-.221,.116,-.116},upper={-.202,.12,.148},knuckle={-.14,.053,.093},spring={-.205,-.059,.092},shock={-.205,0,.062},
 tie={-.189,-.161,-.072},hub={-.009,.044,.024},disc={-.055,.08,-.06},caliper={-.036,-.133,.044},pad={-.027,-.098,-.014},
 hose={-.136,-.174,.13},leaf={-.18,.313,-.106},rearShock={-.23,.025,.123},rearHub={.008,0,0},
 cylinder={-.024,0,.08},shoe={-.031,.082,0},drum={.008,.07,-.06},rearHose={-.135,-.076,.076}
}
M.frontBleed={-.052,-.108,.098}
-- Local seats on each actual mesh, in metres. Default axis is outboard,
-- +/-Y for the arm bushings and master, -Z for clamps under the axle.
-- Mirrors below follow the artwork, including the separate LH four-link.
M.seats={
 lower={{-.268,-.19,.02,"-y"},{-.268,.19,.02,"y"}},
 upper={{-.232,-.156,.02,"-y"},{-.232,.156,.02,"y"}},
 knuckle={{.036,0,-.14},{.026,0,.143}},
 shock={{0,0,-.059,"down"},{.028,0,.338}},
 tie={{.029,0,0},{-.421,0,0,"-x"}},
 sway={{-.564,-.157,-.024,"down"},{-.39,0,-.036,"down"},{.39,0,-.036,"down"},{.564,-.157,-.024,"down"}},
 box={{-.066,-.053,-.044,"-x"},{-.066,.053,-.044,"-x"},{-.066,0,.051,"-x"}},
 leaf={{.047,-.635,.103},{.047,.635,.103}},
 link={{.063,.518,.008},{-.193,.403,.183}},
 axle={{-.55,-.05,-.187,"down"},{-.55,.05,-.187,"down"},{.55,-.05,-.187,"down"},{.55,.05,-.187,"down"}},
 linkedAxle={{-.633,0,-.106,"-x"},{-.549,.043,.098,"-x"},{.633,0,-.106},{.549,.043,.098}},
 rearShock={{.033,0,0},{.033,0,.338}},
 hub={{.071,0,0}},
 rearHub={{.029,-.032,-.032},{.029,-.032,.032},{.029,.032,-.032},{.029,.032,.032}},
 caliper={{.053,-.009,-.043},{.053,-.009,.046}},
 cylinder={{.021,-.031,0},{.021,.031,0}},
 master={{-.068,.023,0,"y"},{.068,.023,0,"y"}}
}
-- Nearest point on a long component to a normalized camera ray. Work in
-- the plane normal to the sightline so the result follows the cursor.
function M.span142(a,b,e,f)
 local line=b-a
 local projected=line-f*line:dot(f)
 local len=projected:dot(projected)
 if len<.000001 then return (a-e):dot(f)<(b-e):dot(f) and a or b end
 return a+line*math.max(0,math.min(1,(e-a):dot(projected)/len))
end
function M.blocked142(center,axis,radius,e,f,depth)
 local dot=f:dot(axis)
 if dot>=-.03 then return false end
 local d=(center-e):dot(axis)/dot
 return d>0 and d<depth and (e+f*d-center):length()<=radius
end
local locations={"Front left","Front right","Rear left","Rear right"}
function M.suspension142(k,i,n)
 if k=="tie" then return locations[i].." tie rod"..(n and (n==1 and " outer nut" or " inner nut") or "") end
 if k=="shock" or k=="rearShock" then return locations[i].." shock"..(n and (n==1 and " lower bolt" or " upper bolt") or "") end
end
return M
