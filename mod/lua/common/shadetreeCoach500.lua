-- Append-only fitments. Pending orders refer to the original numeric item list.
-- Keep the slot, selected JBeam and the showroom assembly distinct, since
-- racing seats use a color-specific child under each left/right seat base.
local M={}
local data=extensions and require("shadetreeBody500") or dofile("mod/lua/common/shadetreeBody500.lua")
M.assemblies=data.assemblies
local bounds=data.bounds
local prices={hood=290,trunk=235,bumper_F=185,bumper_R=180,grille=175,glass_F=190,glass_R=165,
 interior=385,steer=110,seats_R=210,lettering=45,licenseplate_R=19,lettering_hood=32,sunvisors=45}
local pair={mirror=36,door=345,doorpanel=95,fender=165,quarterglass=85,taillight=70,seat=215,doorglass=99,brace=44,innerfender=79}
local groups={seat="Interior",seats="Interior",steer="Interior",interior="Interior",rollcage="Interior",sunvisors="Interior",
 gps="Interior",shiftlight="Interior",cluster="Interior",doorpanel="Interior",lettering="Trim",mirror="Trim",taillight="Trim",
 licenseplate="Trim",glass="Glass",doorglass="Glass",quarterglass="Glass",louvers="Trim",towhitch="Accessories",
 hitch="Accessories",wheeliebar="Accessories",roof="Accessories",flashers="Accessories"}
-- Fasteners in car space, right / forward / up. n is the way the head faces,
-- m the model, foot an extra bracket under it. Everything sits on the native
-- panel, checked against the Barstow meshes with lookbody186.py. What each one
-- copies from a real car is in docs/RealParts186-body.md.
local UP,DOWN={0,0,1},{0,0,-1}
local function screw(x,y,z,n,foot) return {x,y,z,n=n or UP,m="screw186",size="flat",foot=foot} end
local function bolt(x,y,z,n,size) return {x,y,z,n=n or UP,size=size} end
local function nut(x,y,z,n,size) return {x,y,z,n=n or UP,size=size,m="nut186"} end
local fittings={
 grille={"1/2",{bolt(-.22,2.075,.759),bolt(.22,2.075,.759),screw(-.60,2.06,.742),screw(.60,2.06,.742)},"Raise the hood. Look along the top edge of the grille."},
 steer={"3/4",{nut(-.43,.039,.794,{0,-.92,.39})},"Turn the nut at the center of the wheel."},
 towhitch={"5/8",{bolt(-.433,-2.42,.435,DOWN),bolt(.433,-2.42,.435,DOWN)},"Look underneath both receiver brackets."},
 rollcage={"9/16",{bolt(-.723,.375,.272),bolt(.723,.375,.272),bolt(-.69,-.79,.27),bolt(.69,-.79,.27)},"Check both feet inside each door."},
 wheeliebar={"9/16",{bolt(-.36,-2.42,.365,DOWN),bolt(.36,-2.42,.365,DOWN)},"Look underneath the rear crossbar."},
 subframe_brace_F={"9/16",{bolt(-.292,.790,.83,{0,.99,.12}),bolt(.292,.790,.83,{0,.99,.12})},"Raise the hood and check both ends of the brace."},
 interior={"flat",{screw(-.55,.45,.913,{0,.08,1}),screw(.10,.45,.914,{0,.08,1}),screw(.55,.45,.913,{0,.08,1}),
  screw(-.655,.188,.79,{0,-.97,.26}),screw(.655,.188,.79,{0,-.97,.26})},"Open a door. Three screws under the windshield, one at each lower corner."},
 shiftlight={"flat",{screw(-.631,.22,.948,{0,.16,.99},"foot186"),screw(-.579,.22,.948,{0,.16,.99})},"Open the driver door. Look at the foot on the dash.",
  sets={[2]={screw(-.458,.430,.916,{0,.08,1},"foot186"),screw(-.406,.430,.916,{0,.08,1})}}},
 cluster={"flat",{screw(-.085,.2395,1.003,{0,-1,0}),screw(.073,.2395,1.003,{0,-1,0}),screw(-.085,.1125,.729,{0,-1,0}),screw(.073,.1125,.729,{0,-1,0})},
  "Open a door. Two screws hold each gauge pod."},
 spoiler={"7/16",{},"Raise the trunk lid. Look up under it at both posts."},
 louvers={"flat",{screw(-.58,-1.35,1.216,{0,-.1,1}),screw(.58,-1.35,1.216,{0,-.1,1}),screw(-.60,-2.05,1.023,{0,-.3,.95}),screw(.60,-2.05,1.023,{0,-.3,.95})},
  "Look at the four corners around the back glass."},
 licenseplate_F={"flat",{screw(-.089,2.226,.465,{0,1,0}),screw(.089,2.226,.465,{0,1,0})},"Two screws through the plate.",sets={[2]={screw(-.2,2.213,.44,{0,.98,-.17}),screw(.2,2.213,.44,{0,.98,-.17})}}},
 licenseplate_R={"flat",{screw(-.089,-2.498,.71,{0,-.92,-.39}),screw(.089,-2.498,.71,{0,-.92,-.39})},"Two screws through the plate."},
 flashers={"1/2",{{-.337,2.17,.519,n={0,.21,.98},foot="foot186"},{.233,2.17,.519,n={0,.21,.98},foot="foot186"}},"Look at the foot of each lamp, on top of the bumper."},
 roof_accessory={"7/16",{},"Look at the clamps along the rain gutters.",sets={
  [2]={bolt(-.60,-.31,1.333,{-.79,0,.62}),bolt(.60,-.31,1.333,{.79,0,.62}),bolt(-.60,-.19,1.333,{-.79,0,.62}),bolt(.60,-.19,1.333,{.79,0,.62})},
  [3]={bolt(-.679,-.10,1.33,{-1,0,0}),bolt(.679,-.10,1.33,{1,0,0}),bolt(-.684,-1.0,1.33,{-1,0,0}),bolt(.684,-1.0,1.33,{1,0,0})}}},
}
-- The sport wheels dish differently, so the shaft nut moves with each hub.
do
 local row=fittings.steer
 row.sets={}
 for i,p in ipairs({{.039,.794},{.055,.794},{.036,.799},{.036,.801},{.036,.801},{.036,.801},{.036,.807},{.036,.797},{.018,.806},{.045,.793}}) do
  row.sets[i]={nut(-.43,p[1],p[2],{0,-.92,.39})}
 end
 for _,s in ipairs({-1,1}) do
  for _,y in ipairs({-2.28,-2.325}) do
   local list=fittings.spoiler[2]
   list[#list+1]=nut(s*.49,y,y==-2.28 and .919 or .892,{s*-.05,.49,-.87})
  end
  local L=s<0 and "L" or "R"
  fittings["mirror_"..L]={"flat",{screw(s*.861,.314,.900,UP,"base186"),screw(s*.861,.358,.900)},"Two screws in the foot of the mirror."}
  fittings["doorpanel_"..L]={"flat",{screw(s*.701,-.12,.60,{-s,.02,-.08}),screw(s*.697,-.35,.60,{-s,.02,-.08}),screw(s*.770,.30,.42,{-s,.05,0}),screw(s*.753,-.60,.42,{-s,0,0})},
   "Open the door. Two screws in the armrest, one low at each end."}
  fittings["taillight_"..L]={"flat",{screw(s*.70,-2.468,.68,{s*.09,-.91,.4}),screw(s*.822,-2.446,.68,{s*.17,-.9,.4})},"Two screws through the lens."}
  fittings["brace_F"..L]={"1/2",{bolt(s*.624,1.468,.834),bolt(s*.155,.789,.862)},"Raise the hood. One bolt at the fender, one at the firewall."}
  fittings["innerfender_F"..L]={"1/2",{bolt(s*.533,1.15,.74,{-s*.51,-.18,.84}),bolt(s*.558,1.36,.77,{-s*.49,0,.87}),bolt(s*.529,1.60,.74,{-s*.52,.23,.82})},
   "Raise the hood. Look along the top of the inner fender."}
 end
end
-- The list that belongs to what is fitted. Variants of one part can bolt on
-- at different places or not at all, like a magnetic beacon.
function M.pins(g,id) return g.sets and g.sets[id] or g.bolts end
function M.noun(list,n)
 local screws,nuts=true,true
 for _,b in ipairs(list) do
  if b.size~="flat" then screws=false end
  if b.m~="nut186" then nuts=false end
 end
 return (screws and "screw" or nuts and "nut" or "bolt")..(n==1 and "" or "s")
end
-- A second axis square to the head, so the game can stand the model on it.
local function face(b)
 local n=b.n
 if not n then return end
 local l=math.sqrt(n[1]^2+n[2]^2+n[3]^2)
 for i=1,3 do n[i]=n[i]/l end
 local r=math.abs(n[3])<.9 and {0,0,1} or {0,1,0}
 local d=n[1]*r[1]+n[2]*r[2]+n[3]*r[3]
 local u={r[1]-n[1]*d,r[2]-n[2]*d,r[3]-n[3]*d}
 l=math.sqrt(u[1]^2+u[2]^2+u[3]^2)
 b.u={u[1]/l,u[2]/l,u[3]/l}
end
local function enroll(g,name,size,specs)
 local lists={g.bolts}
 for _,l in pairs(g.sets or {}) do lists[#lists+1]=l end
 for _,l in ipairs(lists) do
  for j,b in ipairs(l) do
   b.id="pin120_"..g.key..j
   face(b)
   local at=b.size or size
   specs[b.id]=specs[b.id] or {key=g.key,index=j,size=at,torque=at=="flat" and 2 or 28,label=name.." "..(at=="flat" and "screw " or b.m=="nut186" and "nut " or "bolt ")..j}
  end
 end
end
function M.register(fields,byKey,items,skus,mounts,specs,slot,trim,trimOrder)
 local function add(k,label,name,price)
  local f=byKey[k]
  local i=#f.parts+1
  local it={key=k,id=i,sku=k..i,label=label,part=name,price=price}
  f.parts[i]=it;items[#items+1]=it
  return it
 end
 local start=#fields
 for _,k in ipairs(trimOrder) do
  local t=trim[k]
  slot(k,t.name,t.x,t.y,t.z,true,nil,t.parent)
 end
 add("bumper_F","Tubular front guard","barstow_tubularbumper_F",295)
 byKey.bumper_F.parts[2].label="Body-colored front bumper"
 byKey.bumper_R.parts[2].label="Body-colored rear bumper"
 byKey.steer.parts[3].label="Nomi Mod.301 racing wheel"
 for _,s in ipairs({{"02a","Nomi Mod.307",330},{"02b","Nomi Mod.307R",345},{"02c","Nomi Mod.207R drift",355},
  {"03a","Arnida Sportivo",350},{"04a","Arnida Corsa",385},{"05a","Legno Classico",390},{"corse","Corse",310}}) do
  add("steer",s[2].." steering wheel","barstow_steer_"..s[1],s[3])
 end
 for _,side in ipairs({"FL","FR"}) do
  local k="seat_"..side
  local gray=byKey[k].parts[2]
  gray.seat="seat_race_gray"
  local title=gray.label
  gray.label=title.." • gray"
  for _,shade in ipairs({"red","blue","green"}) do
   local it=add(k,title.." • "..shade,gray.part,495)
   it.preview500=gray.part.."_"..shade;it.seat="seat_race_"..shade
  end
 end
 slot("lettering","V8 badge set",.49,-2.43,.80,true)
 byKey.lettering.parts[1].part="barstow_lettering_v8"
 add("lettering","Barstow deck badge","barstow_lettering",26)
 add("lettering","RoadSport badge set","barstow_lettering_roadsport",95)
 add("lettering","TrackSport badge set","barstow_lettering_tracksport",95)
 slot("licenseplate_F","Front license plate",0,2.225,.415,false,{{"European front license plate","licenseplate_F_EU",24}},"bumper_F",19)
 slot("licenseplate_R","Rear license plate",0,-2.48,.66,true,nil,"trunk")
 slot("flashers","Halogen police flashers",.285,2.20,.59,false,nil,"bumper_F",145)
 slot("louvers","Rear window louvers",.36,-1.75,1.14,false,nil,nil,180)
 slot("subframe_brace_F","Front subframe brace",.35,1.21,.73,false,nil,nil,165)
 slot("roof_accessory","Rotating beacon",0,-.25,1.43,false,{{"Twin beacon light bar","lightbar",345},{"Roof bars","cargo_load_roofbars",210}},nil,135)
 byKey.roof_accessory.parts[1].part="barstow_beaconlight"
 byKey.roof_accessory.name="Roof light or bars"
 slot("gps","BeamNavigator",-.04,.41,.97,false,nil,"interior",125)
 byKey.gps.id="gps";byKey.gps.parts[1].part="gps"
 slot("towhitch","Receiver hitch",.23,-2.55,.33,false,nil,nil,195)
 slot("hitch","Straight ball hitch",0,-2.75,.31,false,nil,"towhitch",49)
 byKey.hitch.id="towhitch_receiver_attachment";byKey.hitch.parts[1].part="tow_hitch_straight"
 for _,n in ipairs({2,4,6}) do
  add("hitch",n.." inch drop ball hitch","tow_hitch_drop_"..n,48+4*n)
  add("hitch",n.." inch riser ball hitch","tow_hitch_riser_"..n,48+4*n)
 end
 add("hitch","Shackle mount","tow_hitch_shackle",70)
 add("hitch","European ball hitch","tow_hitch_eu",75)
 -- Bracket holes of the race bumpers, both ends of the car.
 mounts.bumper_F.sets={[3]={bolt(-.493,2.09,.339,DOWN),bolt(.493,2.09,.339,DOWN)}}
 mounts.bumper_R.sets={[3]={bolt(-.493,-2.528,.355,DOWN),bolt(.493,-2.528,.355,DOWN)}}
 for _,k in ipairs({"bumper_F","bumper_R"}) do enroll(mounts[k],byKey[k].name,"9/16",specs) end
 for i,f in ipairs(fields) do
  local k=f.k
  local family=k:match("^[^_]+")
  f.added500=i>start
  f.category=groups[family] or "Exterior"
  if not mounts[k] and (bounds[f.parts[1].part] or k=="cluster") then
   local row=fittings[k]
   local g={key=k,center={f.x,f.y,f.z},rack={-1.97,-6.64,.38},mid=.19,bolts=row and row[2] or {},sets=row and row.sets,
    common=true,hint=row and row[3]}
   mounts[k]=g
   if k=="cluster" then
    -- Both pods come off as one piece with the loom between them.
    g.mid=.18;g.center={-.006,.205,.837};f.parts[1].model="gauges186"
   end
   if row then enroll(g,f.name,row[1],specs) end
  end
  for _,it in ipairs(f.parts) do
   if it.price==0 then it.price=assert(prices[k] or pair[family],k) end
   local name=it.preview500 or it.part
   if bounds[name] then
    it.shape500=name;it.bounds=bounds[name]
    it.mounted500=bounds[name.."_mounted"] and name.."_mounted" or name
    it.installedBounds=bounds[it.mounted500]
    it.model=it.model or name
   end
   skus[it.sku]=it
  end
 end
end
-- Never apply an accessory to a parent that has no matching slot.
function M.fit(p,k,id)
 if k=="licenseplate_F" or k=="flashers" then
  if p.bumper_F>2 then return "Fit a factory chrome or painted front bumper first" end
 elseif k=="lettering" then
  if p.trunk==0 then return "Fit the deck lid first" end
  if id~=2 and p.grille==0 then return "Fit the grille first" end
  if id>2 and (p.fender_L==0 or p.fender_R==0) then return "Fit both fenders first" end
 elseif k=="hitch" and p.towhitch==0 then return "Fit the receiver hitch first"
 end
end
return M
