local L={}
local repair=require("stgRepair510")
local freight=require("stgFreight090")
local function integer(n,a,b) return type(n)=="number" and n>=a and n<=b and n%1==0 end
function L.catalog(d)
 local rows={}
 for i,r in pairs(repair.catalog151()) do rows[#rows+1]={id="r"..i,name=r[6]..((i==5 or i==7) and " (pair)" or ""),type="Engine"} end
 for i,r in ipairs(freight.rows(d)) do if r.price then rows[#rows+1]={id="f"..i,name=r.name,type="Service"} end end
 for i,r in ipairs(shadetree_undercar.items) do
  if r.k~="postLift" and r.price>0 then rows[#rows+1]={id="u"..i,name=r.name,type="Driveline"} end
 end
 for i,r in ipairs(shadetree_fleet.products) do rows[#rows+1]={id="e"..i,name=r.name,type="Rack"} end
 rows[#rows+1]={id="e6",name="Mystery used engine",type="Rack"}
 table.sort(rows,function(a,b)return a.name<b.name end)
 return rows
end
function L.deliver(d,S,only)
 local n=0
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do
  if (not only or only==o) and not o.box and not o.hold510 and #o.pieces>0 then o.at=shadetree_clock600.minutes(d);n=n+1 end
 end
 if n>0 and S then shadetree_delivery170.update(S) end
 return n>0,n>0 and "Released "..n.." shipment(s) to the pallet queue" or "No pending shipments"
end
function L.spawn(d,S,key,n)
 if not S or not d.bay1000 or S.primary1000 then return false,"Return to the project garage and put away the stand engine" end
 local k,i=key:sub(1,1),tonumber(key:sub(2))
 if not integer(i,1,999) then return false,"Select a part" end
 if k=="e" then
  local ok,msg=shadetree_fleet.buy(d,i==6 and math.random(3,5) or i)
  if not ok then return false,msg end
  local e=d.rack[#d.rack]
  if i==6 then n=math.random(16,58) end
  local h=shadetree_health.new(e,e.serial,100-n)
  if i==6 then h.damage[math.random(1,79)]=math.random(64,94) end
  return true,msg
 end
 if d.delivery170 and #d.delivery170.orders>=100 then return false,"Clear the parcel queue" end
 local ok,msg
 if k=="r" and repair.catalog151()[i] then ok,msg=repair.order(d,i)
 elseif k=="f" then
  local b=d.business;local old=b.economy;b.economy=false
  ok,msg=freight.buy(d,i);b.economy=old
 elseif k=="u" then
  local r=shadetree_undercar.items[i]
  if not r or r.k=="postLift" then return false,"Select hardware" end
  local D=shadetree_delivery170
  if r.k=="front" or r.k=="rear" then ok,msg=D.shipWheels(d,r,2)
  else ok,msg=D.shipDrive240(d,r) end
 end
 if not ok then return false,msg or "Could not issue hardware" end
 local o=d.delivery170.orders[#d.delivery170.orders]
 for _,p in ipairs(o.pieces) do
  local v=p.item
  if v and v.repair510 then v.repair510.w=n;v.repair510.refund090=nil end
  if v and v.part090 then v.part090.wear=n;v.part090.refund=nil end
 end
 return L.deliver(d,S,o)
end
-- Assemble a new story 6 garage. Never repurpose an installed serial or strip the player's car.
function L.build(key)
 local v={}
 if not key:match("^[%d,]+$") then return end
 for z in key:gmatch("%d+") do v[#v+1]=tonumber(z) end
 local block,cam,head,intake,carb,box,gear,diff,front,rear=unpack(v)
 if #v~=10 or not integer(block,1,3) or not integer(cam,1,5) or not integer(head,1,3)
 or not integer(intake,0,5) or not integer(carb,0,10) or (intake==0)~=(carb==0)
 or not integer(box,1,6) or not integer(diff,1,4) or not integer(front,1,6) or not integer(rear,1,6) then return end
 local valid
 for _,p in ipairs(shadetree_undercar.items) do if p.k=="ratio" and p.id==gear then valid=true end end
 if not valid then return end
 local d=shadetree_scenarios.build(6)
 d.top.cam=cam;d.top.head={head,head}
 if block>1 then d.bottom=shadetree_bottom.new("383") end
 if block==3 then d.bottom.dish=3;d.bottom.pistonId=9;d.bottom.wantPiston=9 end
 if intake>0 then
  d.loc.iron,d.loc.dual,d.loc.carb,d.loc.quad=8,0,6,0
  local a=shadetree_catalog900.new()
  a.carb,a.intake,a.stageCarb,a.stageIntake=carb,intake,carb,intake
  if carb>1 then a.owned["c"..carb]=true end
  if intake>1 then a.owned["i"..intake]=true end
  d.catalog900=a
 end
 local c=shadetree_undercar.ensure(d)
 local function put(k,x) c[k]=x;if x>0 then c.owned[k..x]=true;c.staged[k]=x end end
 put("gearbox",box);put("diff",diff);put("ratio",gear)
 if box>=4 then
  for _,k in ipairs({"clutch","pressure","bearing","flywheel"}) do put(k,0) end
  put("converter",box==5 and 3 or 1)
 end
 c.owned["front"..front]=true;c.owned["rear"..rear]=true;c.staged.front=front;c.staged.rear=rear
 c.wheels={front,front,rear,rear}
 if shadetree_fuel210 then shadetree_fuel210.fresh(d) end
 if not shadetree_assembly.valid(d) then return end
 return d
end
function L.hardware(d)
 local a={}
 local function group(name,items,levels,kind)
  for i,v in ipairs(items or {}) do
   a[#a+1]={name=name.." "..i,key=kind and kind..i,step=v,torque=levels and levels[v+1]}
  end
 end
 group("Main cap",d.bottom.mainBolt,{0,20,45,65})
 group("Rod cap",d.bottom.rodBolt,{0,10,20,35})
 group("Cylinder head",d.top.bolt,{0,0,0,65})
 local pump,pick,cam,ring,pulley={},{},{},{},{}
 local F=shadetree_front1100
 for i=1,2 do pump[i]=shadetree_bottom.bolt186(d.bottom,"pumpBolt",i) end
 pick[1]=shadetree_bottom.bolt186(d.bottom,"pickupBolt",1)
 for i=1,3 do
  cam[i]=F and F.level(d,"frontCam"..i)
  pulley[i]=shadetree_parts120 and shadetree_parts120.level(d,"fixauxpulley"..i)
 end
 ring[1]=F and F.level(d,"frontDamper1")
 group("Oil pump",pump);group("Oil pickup",pick);group("Cam gear",cam);group("Balancer",ring);group("Crank pulley",pulley)
 group("Oil pan",d.bottom.panBolt,nil,"pan")
 group("Intake",d.rail,nil,"rail")
 group("Carburetor",d.bolts,nil,"carb")
 group("Valve cover",d.service.bolts,nil,"lid")
 local bell={}
 for i=1,6 do bell[i]=shadetree_assembly.bell230(d.service,i) end
 group("Bellhousing",bell)
 group("Engine mount",d.service.mounts)
 return a
end
function L.loosen(d,key)
 local kind,i=key:match("^(%a+)(%d+)$")
 local parts={pan=d.bottom.panBolt,rail=d.rail,carb=d.bolts,lid=d.service.bolts}
 local t=parts[kind]
 i=tonumber(i)
 if not t or t[i]~=3 then return false,"Choose a fully seated bolt" end
 t[i]=1
 return true,"Backed off one fastener"
end
function L.options()
 local p={intakes={},carbs={},ratios={}}
 for i,r in ipairs(shadetree_catalog900.intakes) do if i<=5 then p.intakes[i]=r[1] end end
 for i,r in ipairs(shadetree_catalog900.carbs) do p.carbs[i]=r[1] end
 for _,r in ipairs(shadetree_undercar.items) do if r.k=="ratio" then p.ratios[#p.ratios+1]=r.id end end
 table.sort(p.ratios);return p
end
return L
