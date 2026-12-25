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
local fittings={
 grille={"7/16",{{-.66,2.002,.80},{.66,2.002,.80}},"Open the hood and look above the headlamps."},
 steer={"3/4",{{-.43,-.046,.833}},"Turn the nut at the center of the wheel."},
 towhitch={"5/8",{{-.39,-2.48,.25},{.39,-2.48,.25}},"Look underneath both receiver brackets.",true},
 rollcage={"9/16",{{-.725,.07,.324},{.725,.07,.324},{-.695,-.94,.402},{.695,-.94,.402}},"Check both feet inside each door."},
 wheeliebar={"9/16",{{-.38,-2.69,.365},{.38,-2.69,.365}},"Look underneath the rear crossbar.",true},
 subframe_brace_F={"9/16",{{-.49,1.46,.815},{.49,1.46,.815}},"Raise the hood and check both ends of the brace."},
}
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
 for i,f in ipairs(fields) do
  local k=f.k
  local family=k:match("^[^_]+")
  f.added500=i>start
  f.category=groups[family] or "Exterior"
  if not mounts[k] and bounds[f.parts[1].part] then
   local row=fittings[k]
   local bolts=row and row[2] or {}
   mounts[k]={key=k,center={f.x,f.y,f.z},rack={-1.97,-6.64,.38},mid=.19,bolts=bolts,
    common=true,hint=row and row[3],underside=row and row[4]}
   for j,b in ipairs(bolts) do
    b.id="pin120_"..k..j
    specs[b.id]={key=k,index=j,size=row[1],torque=28,label=f.name.." bolt "..j}
   end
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
