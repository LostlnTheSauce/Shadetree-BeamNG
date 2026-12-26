-- Portable instruments start on the red tray. Only selected tools expose
-- per-cylinder targets. The default view keeps the kit and staged work visible.
local M={}
local hookup=extensions and require("stgDiagnosis092") or dofile("mod/lua/common/stgDiagnosis092.lua")
M.scroll092=hookup.scroll
-- Esc takes a connected instrument off the car. It stays in hand until it is
-- set down or put away. False when nothing was connected.
local function attached118(m) return m and (m.contact or m.red092 or m.black092 or m.axle092 or m.bayPsi092) and true or false end
function M.unhook118(S)
 local m=S.diagnosis
 if not attached118(m) then return false end
 hookup.release(m)
 m.contact,m.listen092,m.dry310,m.ttl,m.message=nil,nil,nil,0,nil
 return true
end
local function vitals(S)
 if S.live062 then return S.live062.packet end
 local v=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
 if v and (not v.id or v.id==S.data.serial) and S.data.service.stage=="vehicle" then return v end
end
local fmt=string.format
local function P() return shadetree_performance end
function M.rows(d) return P().rows(d) end
function M.buy(d,i) return P().buy(d,i) end
local names={dial092="Dial indicator",remote092="Remote starter switch",bottle="Trunk bottle",valve="Bottle valve",line="Blue feed",feedT="Fuel tee",blue="N2O solenoid",red="Fuel solenoid",
 plate="Wet plate",switch="Switch panel",arm="Arm",retard="Retard",mode="Activation mode",jet="N2O jet",fuel="Fuel jet",
 compression="Compression tester",leak="Leak-down tester",plug="Plug loupe",timing="Timing light",magnet="Drain magnet",filter="Filter cutter"}
local tools={"compression","leak","plug","timing","magnet","filter"}
local extra={"vacuum","fuelGauge","meter","scope","infrared"}
local function instruments() return shadetree_instruments700 end
local function populate()
 if tools[7] or not instruments() then return end
 for _,k in ipairs(extra) do tools[#tools+1]=k;names[k]=instruments().names[k] end
 if shadetree_probe270 then
  for _,k in ipairs({"oilGauge","sparkLamp","coolGauge","dial092","remote092"}) do tools[#tools+1]=k;names[k]=names[k] or shadetree_probe270.names[k] end
 end
end
local function owned(d,k)
 return not shadetree_garage290 or not shadetree_garage290.owns350 or shadetree_garage290.owns350(d,k)
end
-- Preserve the old slot layout on existing careers. Put the starter set
-- together along the near edge on a new bench, in order of first use.
local slots={meter=1,sparkLamp=2,plug=3,compression=4,leak=5,timing=6,
 vacuum=7,fuelGauge=8,oilGauge=9,scope=10,infrared=11,magnet=12,filter=13,coolGauge=14,dial092=15,remote092=16}
local function twin(k) return type(k)=="string" and k:match("^(.+)_b$") or nil end
local function held110(S) local m=S.diagnosis;return m and m.tool and m.tool..(m.spare and "_b" or "") or nil end
M.held110=held110
-- The second one of a tool lies where somebody left it.
local function pair110(S,t,place)
 local G,b=shadetree_garage290,S.data.business
 if not (G and G.spare110 and b and b.spare110 and b.spots350 and shadetree_bay1000 and shadetree_bay1000.rest350) then return end
 local held=held110(S)
 for _,k in ipairs(tools) do local id=k.."_b"
  if id~=held and b.spots350[id] and G.spare110(S.data,k) then
   local p,r=shadetree_bay1000.rest350(S,id)
   t[id]=p;place(id,p,r,nil,"p5"..k)
   if k=="oilGauge" then place("needle270_b",p+r*vec3(0,.032,.032),quatFromEuler(0,0,-1.25*math.pi)*r,nil,"p5needle270") end
  end
 end
end
function M.tray350(S,t,place,tool)
 if S.diagnosis and S.diagnosis.spare then tool=nil end
 populate()
 local tray=S.centre+S.rot*(S.loft130 and vec3(-4.78,3.77,.846) or vec3(2.34,2.68,.846))
 local face=S.loft130 and quatFromEuler(0,0,-math.pi/2)*S.rot or S.rot
 place("tray",tray,face)
 if owned(S.data,"dial092") or owned(S.data,"remote092") then place("wing092",tray,face) end
 if instruments() then
  place("rack",tray,face)
  t.memory=tray+face*vec3(.245,.115,.159)
 end
 S.oilGaugeAxis350=nil
 for index,k in ipairs(tools) do
  if k~=tool and owned(S.data,k) and not (k=="timing" and S.timingLight and not S.saved1000) then
   local i=S.data.business and S.data.business.tools350 and slots[k] or index
   local p=tray+face*(i<=6 and vec3((i-3.5)*.098,0,.014) or vec3((i-9.5)*.098,.114,.128))
   if i>=12 then p=tray+face*vec3(i==12 and .361 or .456,.114,.128) end
   if k=="coolGauge" then p=tray+face*vec3(.379,-.025,0) end
   if k=="dial092" or k=="remote092" then p=tray+face*vec3(k=="dial092" and -.362 or -.461,-.011,.014) end
   local r=face
   if shadetree_bay1000 and shadetree_bay1000.rest350 then p,r=shadetree_bay1000.rest350(S,k,p,r) end
   t[k]=p
   if k=="oilGauge" then S.oilGaugeAxis350=r end
   place(k,p,r)
  end
 end
 pair110(S,t,place)
 return tray,face
end
function M.park350(S,spawn,move)
 local function place(k,p,r,_,model)
  local key="p5"..k
  if not S.objects[key] then spawn(key,model or key) end
  move(key,p,r)
 end
 local t={}
 local tray,face=M.tray350(S,t,place)
 if shadetree_probe270 then
  place("wing270",tray,face)
  if t.oilGauge then
   local r=S.oilGaugeAxis350
   place("needle270",t.oilGauge+r*vec3(0,.032,.032),quatFromEuler(0,0,-1.25*math.pi)*r)
  end
 end
end
local offsets={rocker={-.21,-.12,-.04},spring={.21,-.12,-.04},rod={.12,.132,-.32},piston={-.12,.132,-.245},
 gasket={-.166,-.21,-.18},runner={0,.18,-.052},carb={.08,0,.011},collector={.32,-.26,-.28},
 plate={0,-.08,.004},blue={-.145,.056,.037},red={.145,.056,.037},jet={-.145,.127,.043},fuel={.145,.127,.043},
 feedT={.347,.12,-.07},line={-.359,-.21,-.095},switch={-.41,-.29,.032},arm={-.391,-.29,.05},retard={-.466,-.29,.05},mode={-.366,-.258,.05}}
local function set(S,k,msg)
 S.diagnosis.message=msg;S.diagnosis.ttl=4
 return k,msg
end
function M.toggle(S)
 if not S or not S.centre or S.hand or S.carry or S.data.service.stage=="hoist" then return false,"Park engine and free hands" end
 S.diagnosis=not S.diagnosis and {} or nil
 S.surgery,S.service,S.shortblock,S.ignition,S.timingLight,S.maintenance=false,false,false,false,false,nil
 S.hold=nil
 return true,S.diagnosis and "Choose a probe on the diagnostic tray   /   Esc to return" or "Tools returned"
end
-- The body editor is optional. Resolve the lock even without a panel save.
local function trunkFrame(S)
 S.lock230=nil
 if not (core_vehicle_manager and S.id and scenetree) then return end
 local data=core_vehicle_manager.getVehicleData(S.id)
 if not (data and data.vdata) then return end
 if S.trunkData230~=data then
  S.trunkData230=data
  S.trunkNodes230={}
  for _,n in pairs(data.vdata.nodes or {}) do
   if n.name=="t6" or n.name=="tb4" then S.trunkNodes230[n.name]=n.cid end
  end
 end
 local nodes=S.trunkNodes230
 local v=scenetree.findObjectById(S.id)
 if not (v and nodes.tb4) then return end
 local fixed=v:getNodePosition(nodes.tb4)
 local p=v:getPosition()+fixed
 if nodes.t6 and (v:getNodePosition(nodes.t6)-fixed):length()<.28 then
  S.lock230=p+S.rot*vec3(0,-.05,.12)
 end
 return p+S.rot*vec3(-.192,.51,-.045)
end
function M.position(S,spawn,move,q)
 local d,t,seen=S.data,{},{}
 local p=d.performance or P().new()
 local vehicle=d.service.stage=="vehicle"
 local b=p.roots
 local function at(x,y,z) return S.mount+q*vec3(x,y,z) end
 local function car(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 local raised=b and b.size==3 and b.adapter
 local lift=raised and q*vec3(0,0,.185)
 local function place(k,x,r,scale,model)
  local key="p5"..k
  if raised and (k=="line" or k=="feedT") then key=key.."177" end
  if not S.objects[key] then spawn(key,model or k=="switch" and "dashSwitch170" or k=="vacTap270" and "p5tap270" or key) end
  seen[key]=true;move(key,x,r or q,scale)
 end
 local tool=S.diagnosis and S.diagnosis.tool
 local oil=shadetree_maintenance and shadetree_maintenance.oil090
 if oil and oil.live(S.data) and S.diagnosis and not tool and S.data.bottom.filter then t.can090=at(-.243,-.218,-.45) end
 local tray,face230=M.tray350(S,t,place,tool)
 if tool then
  local e,f=core_camera.getPosition(),core_camera.getForward()
  local r=quatFromDir(f,vec3(0,0,1))
  local m=S.diagnosis
  m.gaugePos=e+r*vec3(.154,.36,-.115)
  m.gaugeAxis=(tool=="oilGauge" or tool=="coolGauge" or shadetree_probe270 and (tool=="vacuum" or tool=="meter" or tool=="dial092" or tool=="remote092")) and quatFromEuler(-1.05,0,0)*r or r
  if m.turn350 then m.gaugeAxis=quatFromEuler(0,0,m.turn350)*m.gaugeAxis end
  if shadetree_probe270 and tool=="meter" then place("liveMeter092",m.gaugePos,m.gaugeAxis)
  elseif tool=="scope" and m.contact then -- Probe follows the listening point
  else place(tool,m.gaugePos,m.gaugeAxis) end
  if instruments() and instruments().targets(tool,t,at) then -- Dedicated probes
  elseif tool=="dial092" or tool=="remote092" or tool=="oilGauge" or tool=="sparkLamp" or tool=="coolGauge" then -- live test points below
  elseif tool=="timing" then t.pointer=at(.01,.374,-.27)
  elseif tool=="magnet" then t.drain=at(-.06,.15,-.579)
  elseif tool=="filter" then
   if oil and oil.live(S.data) then oil.targets(S,t) else t.pleats=at(-.224,-.218,-.45) end
  else
   for i=1,8 do
    local key="plug"..i
    t[key]=S.sparkTargets and S.sparkTargets[key] or at(i<5 and -.283 or .283,((i-1)%4-1.5)*.11,-.177)
   end
  end
 else
  for _,s in ipairs(P().slots) do
   local k=s[1]
   local held=S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
   if held and held.sku120 and held.sku120:match("^p9"..k.."%d$") or not S.data.bay1000 and p.stage[k]~=p.fitted[k] then
    t[k]=at(unpack(offsets[k]))
   end
  end
 end
 if b and not tool then
  t.r6base=at(-.125,-.145,-.017)
  if b.base then t.r6size=at(-.103,0,.098) end
  t.r6crank=at(.01,.57,-.379)
  if b.size==3 then
   -- The 177 case is shorter, so its drive sits closer to the block.
   local o=require("power120").offsets177
   t.r6upper=at(unpack(o.r6upper))
   t.r6idler=at(unpack(o.r6idler))
   if b.idler then t.r6belt=at(unpack(o.r6belt)) end
   t.r6adapter=at(unpack(o.r6adapter))
   if b.adapter then t.r6scoop=at(unpack(o.r6scoop)) end
  elseif b.size>0 then
   t.r6upper=at(0,.57,.036)
   t.r6idler=at(.115,.57,-.085)
   if b.idler then t.r6belt=at(-.071,.533,-.129) end
   t.r6adapter=at(.112,-.076,.166)
   if b.adapter then t.r6second=at(-.054,.114,.262) end
   if b.second then
    t.r6rail=at(.18,0,.214)
    t.r6scoop=at(0,.142,.365)
   end
  end
 end
 S.lock230=nil
 if p.kit then
  local trunk=vehicle and trunkFrame(S) or car(-.34,-1.93,.585)
  -- 0.17.0: the arming panel hangs below the dash in the driver's reach.
  -- Same frame as the coach600 cabin slots, so it follows the body.
  local X=require("power120")
  local hubs=vehicle and shadetree_chassis and shadetree_chassis.hubs and shadetree_chassis.hubs(S) or {}
  local cabin=#hubs==4 and (hubs[1]+hubs[2])*.5-S.rot*vec3(0,1.38,.30) or S.centre
  local function dash(o) return cabin+S.rot*vec3(X.dash(o)) end
  for _,k in ipairs(P().items) do
   if vehicle or k=="plate" or k=="blue" or k=="red" then
    local x=k=="bottle" and trunk+S.rot*vec3(0,0,.115) or k=="switch" and dash(offsets[k]) or at(unpack(offsets[k]))
    local up=lift and (k=="red" or k=="blue" or k=="plate")
    if up then x=x+lift end
    if not tool and (k~="switch" or not p.switch or shadetree_parts120) then t[k]=x end
    if p[k] then
     if k=="switch" then place(k,dash(X.panel170),S.rot)
     elseif k=="bottle" then place(p.open and "bottleOpen230" or k,trunk,S.rot)
     else place(k,up and S.mount+lift or S.mount,q) end
    end
   end
  end
  -- Armed lamp beside the toggle. Lit only while the panel is armed.
  if vehicle and p.switch and p.armed then
   if not S.objects.p17lamp then spawn("p17lamp","coach160litH") end
   seen.p17lamp=true;move("p17lamp",dash({-.43,-.262,.046}),S.rot)
  end
  if vehicle and not tool then t.latch=S.lock230 or car(0,-2.44,.76) end
  if vehicle and not p.bottle then place("cradle230",trunk,S.rot) end
  if vehicle and p.bottle and not tool then t.valve=trunk+S.rot*vec3(-.233,0,p.open and .180 or .164) end
  if vehicle and p.line then
   local off=p.free230 and -.126 or 0
   local endPt=trunk+S.rot*vec3(-.282,off,.108)
   if not tool then t.coupling230=endPt end
   place("union230",endPt,S.rot)
   if quatFromDir then
    local tail=endPt+S.rot*vec3(-.071,.10,-.045)
    local span=at(-.5,-3.13,-.078)-tail
    local n=span:length()
    if n>.001 then
     local dir=span:normalized()
     local normal=math.abs(dir.x)<.95 and vec3(1,0,0) or vec3(0,1,0)
     if not S.objects.p5tail230 then spawn("p5tail230","p5tail230") end
     seen.p5tail230=true
     move("p5tail230",tail,quatFromDir(dir:cross(normal):normalized(),dir),n)
    end
   end
  end
  if not tool then
   for k,on in pairs({jet=p.blue,fuel=p.red,arm=vehicle and p.switch,retard=vehicle and p.switch,mode=vehicle and p.switch}) do
    if on then
     t[k]=X.dash170[k] and dash(offsets[k]) or at(unpack(offsets[k]))
     if lift and (k=="jet" or k=="fuel") then t[k]=t[k]+lift end
     if k=="jet" or k=="fuel" then
      local key="insert_"..k..p[k]
      if not S.objects[key] then spawn(key,"p5insert230_"..p[k]) end
      seen[key]=true;move(key,t[k],q)
     end
    end
   end
  end
  local n=p.n120
  if n and vehicle then
   local base={prog="switch",safety="switch",purge="line",heater="bottle",blanket="bottle",gauge="bottle"}
   for k,o in pairs(X.targets) do
    local part=k:sub(3)
    local show=base[part] and p[base[part]] and n.owned[part] and not n.loose[part]
     or k=="n2ramp" and n.prog or k=="n2heat" and n.heater or k=="n2button" and n.purge
    local onDash=X.dash170[k]
    local x=o[1]=="trunk" and trunk+S.rot*vec3(o[2],o[3],o[4]) or onDash and dash({o[2],o[3],o[4]}) or at(o[2],o[3],o[4])
    if (show or shadetree_parts120 and n.loose[part]) and not tool then t[k]=x end
    local mesh=X.loose[part] and X.loose[part].model
    if n[part] and mesh and X.art[mesh] then
     local key="p12"..part
     if not S.objects[key] then spawn(key,mesh) end
     seen[key]=true;move(key,x,(o[1]=="trunk" or onDash) and S.rot or q)
    end
   end
  end
 end
 if vehicle and p.kit and S.lock230 then
  t.bottle,t.valve,t.coupling230=nil,nil,nil
  for k,o in pairs(require("power120").targets) do if o[1]=="trunk" then t[k]=nil end end
 end
 S.diagnosisTargets=t
 if shadetree_probe270 then
  shadetree_probe270.layout(S,t,at,tool,q,place,tray,face230)
  hookup.layout(S,t,at,tool,q,place,vitals(S))
  shadetree_probe270.lead(S,place)
 end
 for key in pairs(S.diagnosisModels or {}) do if not seen[key] then move(key,car(0,0,-30),q) end end
 S.diagnosisModels=seen
end
function M.target(S,e,f)
 local k=shadetree_service.aim(S,e,f,S.diagnosisTargets,.039)
 if not k and shadetree_bay1000 and shadetree_bay1000.portableAt350 then
  local moved=shadetree_bay1000.portableAt350(S,e,f)
  if moved and S.diagnosisTargets and S.diagnosisTargets[moved] then return moved end
 end
 return k
end
-- The diagnostic tray is pickable before a tool has been taken. Reuse
-- the exact tool centers rendered by position, including the raised row.
function M.tray240(S,e,f)
 if not S.diagnosisTargets then return end
 local k=M.target(S,e,f)
 if k=="memory" then return k,"Review readings" end
 if twin(k) then return k,"Take spare "..names[twin(k)]:lower() end
 for _,id in ipairs(tools) do if id==k and owned(S.data,k) then return id,"Take "..names[id] end end
end
function M.take240(S,e,f)
 local k=M.tray240(S,e,f)
 if not k or S.diagnosis or S.grip10 or S.hand or S.carry or S.data.service.stage=="hoist" then
  return false,"Free your hands and aim at a probe"
 end
 if k=="memory" then
  local readings=S.testLog or {}
  if #readings==0 then return false,"No readings yet" end
  S.recall240=(S.recall240 or 0)%#readings+1
  return true,fmt("%d/%d   %s",S.recall240,#readings,readings[S.recall240])
 end
 S.diagnosis={tool=twin(k) or k,spare=twin(k) and true or nil,physical=true}
 k=twin(k) or k
 S.hold=nil
 return true,names[k].."   /   E   Test or set down    /    G   Put away"
end
local function label(S,k)
 local d,m=S.data,S.diagnosis
 local p=d.performance or P().new()
 local v=P().status(d)
 if k=="can090" then return shadetree_maintenance.oil090.prompt(d) end
 if k and k:match("^pleats090_") then return "E   Cut open the oil filter" end
 if m.tool and shadetree_probe270 and not names[k] and k~="memory" then return shadetree_probe270.label(m.tool,k) end
 if not k then
  if m.tool then return names[m.tool].."   /   K   Test   /   "..(m.physical and "G   Put away" or "Esc   Return") end
  return "Diagnostic tray   /   K take tool   /   U O cycle   /   Esc to return"
 end
 if twin(k) then return "K   Take spare "..names[twin(k)]:lower() end
 for _,tool in ipairs(tools) do if k==tool then return "K   "..(m.tool==k and "Return " or "Take ")..names[k] end end
 if k=="memory" then return "K   Review last eight tests" end
 if m.tool then return "K   "..names[m.tool].."   /   "..(instruments() and instruments().labels[k] or k) end
 for _,s in ipairs(P().slots) do if k==s[1] then return "K   Fit "..s[4+p.stage[k]][1] end end
 if k:sub(1,2)=="r6" and p.roots then
  local b,key=p.roots,k:sub(3)
  local part=b[key]
  local case=b.size>0 and b.size or b.staged
  local small=b.upper>2 and b.upper or b.upper==0 and case==3 and (b.top3 or 3)
  local which={base="blower manifold",size=case==1 and "6-71 case" or case==3 and "177 case" or "8-71 case",
    crank=(b.crank==1 or b.crank==0 and b.lower==1) and "32T crank" or "40T crank",
    upper=small and (small==4 and "177 hot snout" or "177 street snout") or (b.upper==1 or b.upper==0 and b.top==1) and "44T rotor" or "38T rotor",
    idler="idler",belt="Gilmer belt",adapter="carb adapter",second="front 4V",rail="fuel block",scoop="scoop"}
  local action=part and part~=0 and "Remove " or "Fit "
  if key=="idler" and b.idler then return fmt("U / O   tension %d/5   /   K remove",b.tension) end
  if key=="rail" and b.rail then return fmt("U / O   boost fuel +%d   /   K remove",b.enrich) end
  if key=="belt" and b.belt then return fmt("Gilmer   %.0f%% left   /   K remove",100-b.wear) end
  return "K   "..action..which[key]
 end
 if k:sub(1,2)=="n2" then return require("power120").label(d,k) end
 if k=="latch" then return "K   Open / close trunk" end
 if k=="arm" then return p.armed and "K   Disarm   /   "..v.reason or "K   Arm wet kit   /   "..(p.auto and "auto WOT" or "button") end
 if k=="mode" then return "K   "..(p.auto and "Manual button" or "Automatic WOT").."   /   now "..(p.auto and "auto WOT" or "button") end
 if k=="coupling230" then return p.free230 and "E   Connect bottle line" or "E   Disconnect bottle line" end
 if k=="valve" then return fmt("K   %s   %.1f lb   %.0f psi",p.open and "Close" or "Open",p.lb,v.psi) end
 if k=="jet" or k=="fuel" or k=="retard" then return fmt("U / O   %s   %d%s",names[k],k=="retard" and p.retard or P().shot[p[k]],k=="retard" and "°" or " hp") end
 return "K   "..(p[k] and "Remove " or "Fit ")..(names[k] or k)
end
-- What a nose at the plug hole would catch. Soot can hide an oily plug by
-- eye, so ask for the oil film itself. An ordinary cylinder adds nothing.
local function smell(d,i,z)
 local t={}
 if z.plug=="Fouled plug" then t[1]="raw fuel" end
 if select(4,shadetree_health.plug512(d,i)) then t[#t+1]="burnt oil" end
 if z.bore=="Steam washed" or z.source=="Radiator bubbles" and z.percent>16 then t[#t+1]="something sweet" end
 return #t>0 and "   /   Smells of "..table.concat(t," and ") or ""
end
local function read(d,tool,k,rpm,m)
 local i=tonumber(k:match("^plug(%d)$"))
 if i then
  if rpm>450 then return false,"Shut engine off first" end
  local z=shadetree_health.diagnostic(d,i)
  if tool=="plug" then
   if d.spark.plugs[i] then return false,"Remove plug "..i.." with the spark plug socket first" end
   return true,fmt("Plug %d   /   %s   /   %s%s",i,shadetree_health.tip512(z.plug),z.bore,smell(d,i,z))
  end
  if not z.psi then return false,"Complete valve train and short block first" end
  if d.spark.plugs[i] then return false,"Remove plug "..i.." with the spark plug socket first" end
  if tool=="compression" then
   if m.dry310 and m.dry310.cyl==i and m.dry310.psi==z.psi and z.wet then
    m.dry310=nil
    return true,fmt("Cylinder %d   /   Dry %d psi   /   Wet %d psi   /   %+d",i,z.psi,z.wet,z.wet-z.psi)
   end
   m.dry310={cyl=i,psi=z.psi}
   return true,fmt("Cylinder %d   /   Dry %d psi   /   E again for wet test",i,z.psi)
  end
  if tool=="leak" then return true,fmt("Cylinder %d   /   %d%% loss   /   %s",i,z.percent,z.source) end
 end
 if tool=="timing" and k=="pointer" then
  if rpm<=450 then return false,"Start engine and aim at balancer" end
  if shadetree_firstfire270 and shadetree_firstfire270.spark then
   local pulse,timed=shadetree_firstfire270.spark(d,1,d.service.stage=="stand")
   if not pulse then return true,"No pulse on lead to plug 1   /   Check spark" end
   if not timed then return true,"Cylinder 1 flashes off scale   /   Trace its lead to the cap" end
  end
  local t=d.tune or shadetree_tune.new()
  local efi=shadetree_efi120 and shadetree_efi120.initial(d)
  local advance=(efi or d.spark.timing)+t.mechanical*math.max(0,math.min(1,(rpm-1000)/(t.curve-1000)))
  local v=P().status(d)
  -- Slack in the chain lets the cam and distributor hunt both ways about the
  -- true setting. A loose distributor drifts instead.
  local slack=d.health and math.max(0,(d.health.damage[74] or 0)-28)/72 or 0
  local hunt=0
  if slack>0 and not efi then
   m.strobe096=not m.strobe096
   hunt=(m.strobe096 and 1 or -1)*(1+3*slack)
  end
  return true,fmt("Strobe   /   %.1f° BTDC   /   %.0f rpm%s",advance+hunt-(v.hp>0 and d.performance.retard or 0),rpm,
   (d.spark.loose180 and not efi) and "   /   Wandering mark" or hunt~=0 and "   /   Mark jumps both ways" or "")
 end
 if rpm>450 then return false,"Shut engine off first" end
 local h=d.health and d.health.damage or {}
 if k=="drain" and tool=="magnet" then
  if not d.bottom.drainOpen then return false,"Remove the sump plug first" end
  local n=math.max(h[73] or 0,h[74] or 0,h[76] or 0)
  for j=1,8 do n=math.max(n,h[j] or 0,h[j+16] or 0) end
  return true,n>62 and "Steel shards on magnet" or n>35 and "Fine gray fuzz on magnet" or "Clean magnet"
 end
 if k=="pleats" and tool=="filter" then
  if d.bottom.filter then return false,"Take the filter off the block first" end
  local n=math.max(d.bottom.wear,h[75] or 0)
  for j=1,8 do n=math.max(n,h[j+24] or 0) end
  return true,n>55 and "Copper flakes in pleats" or n>32 and "Silver flecks in pleats" or "No visible flakes"
 end
 return false,"Aim at matching component"
end
function M.act(S,eye,f,delta)
 local k,m=M.target(S,eye,f),S.diagnosis
 if k=="can090" and not m.tool then
  local ok,msg=shadetree_maintenance.oil090.act(S,delta or 0)
  if ok and S.grip10 then S.diagnosis=nil end
  return ok,msg
 end
 if S.testSerial~=S.data.serial then S.testSerial=S.data.serial;S.testLog=nil;m.recall=nil;m.dry310=nil end
 if m.tool~="compression" or delta~=0 or not k or not k:match("^plug%d$") then m.dry310=nil end
 populate()
 if m.physical and m.tool then
  if not owned(S.data,m.tool) then return false,"Buy this tool in Shop equipment" end
  if delta~=0 then
   if hookup.scroll(S,delta) then return true end
   m.turn350=((m.turn350 or 0)+delta*math.pi/8)%(2*math.pi)
   m.ttl=0
   return true
  end
  if not k and shadetree_bay1000 and shadetree_bay1000.portable350 then
   local placed,why=shadetree_bay1000.portable350(S,held110(S),eye,f,m.turn350,true)
   if placed then
    local name=names[m.tool]
    hookup.release(m)
    m.tool,m.contact,m.spare=nil,nil,nil
    return true,name.." set down"
   elseif placed==false then return set(S,false,why) end
  end
 end
 if delta~=0 and (not k or m.tool) and instruments() then
  local available={}
  for _,name in ipairs(tools) do if owned(S.data,name) then available[#available+1]=name end end
  local i=delta>0 and 0 or 1
  for j,name in ipairs(available) do if name==m.tool then i=j end end
  hookup.release(m)
  m.tool=available[(i-1+delta)%#available+1];m.spare=nil
  if shadetree_systems then shadetree_systems.sound("switch",.18) end
  return set(S,true,names[m.tool].."   /   K   Test   /   "..(m.physical and "G   Put away" or "Esc   Return"))
 end
 if not k then
  if m.physical and m.tool and shadetree_probe270 then return set(S,false,shadetree_probe270.label(m.tool)) end
  if m.tool then m.tool,m.spare=nil,nil;return set(S,true,"Returned to tray") end
  return false,label(S,k)
 end
 if k=="memory" then
  local log=S.testLog or {}
  if #log==0 then return set(S,false,"No readings yet") end
  m.recall=(m.recall or 0)%#log+1
  return set(S,true,fmt("%d/%d   %s",m.recall,#log,log[m.recall]))
 end
 if k=="latch" then
  local car=scenetree.findObjectById(S.id)
  if car then car:queueLuaCommand("local c=controller.getControllerSafe('trunkCoupler'); if c and c.toggleGroup then c.toggleGroup() end");return true,"Trunk latch" end
  return false,"Return to vehicle"
 end
 local v=shadetree_workshop.lastVitals()
 if v and v.id and v.id~=S.data.serial then v=nil end
 if S.live062 then v=S.live062.packet end
 local rpm=(S.data.service.stage=="vehicle" or S.live062) and v and v.rpm or 0
 local ok,msg
 if twin(k) then
  if delta~=0 then return false,"Use K" end
  hookup.release(m)
  m.turn350=nil;m.tool,m.spare=twin(k),true
  ok,msg=true,names[m.tool].." in hand"
 end
 for _,x in ipairs(tools) do if x==k then
  if not owned(S.data,k) then return false,"Buy this tool in Shop equipment" end
  if delta~=0 then return false,"Use K" end
  hookup.release(m)
  m.turn350=nil
  m.tool=(m.tool~=k or m.spare) and k or nil;m.spare=nil
  ok,msg=true,m.tool and names[k].." in hand" or "Returned to tray"
 end end
 if not ok then
  if k=="bayStart" and m.tool=="meter" then
   local C=shadetree_coach600
   if not C or C.walkup240(S,eye,f)~="bayStart" then return set(S,false,"Aim at the driver's window") end
   local prior=S.coach
   S.coach={physical=true}
   local worked,used,result=pcall(C.act,S,eye,f,0)
   S.coach=prior
   if not worked then error(used) end
   if used and m.red092 and m.black092 then
    result=hookup.meter(S,v).."   /   "..(result or "Starter")
    if S.bayTest30 and S.bayTest30.stall then
     S.notice=result
     S.noticeTime=1.5
    end
   end
   return set(S,used,result)
  end
  if shadetree_probe270 then ok,msg=hookup.use(S,k,v) end
  if ok~=nil then -- Portable instrument handled this point.
  elseif m.tool=="filter" and k:match("^pleats090_") then
   ok,msg=shadetree_maintenance.oil090.cut(S,k)
  elseif shadetree_probe270 and shadetree_probe270.names[m.tool] then
   ok,msg=shadetree_probe270.read(S,m.tool,k,v)
  elseif m.tool and instruments() and instruments().names[m.tool] then
   ok,msg=instruments().read(S.data,m.tool,k,v)
   if ok and shadetree_audio700 then shadetree_audio700.probe(m.tool,msg) end
  elseif m.tool then ok,msg=read(S.data,m.tool,k,rpm,m)
  elseif rpm>450 and k~="arm" and k~="mode" and k~="valve" and k~="n2button" and k~="n2heat" then ok,msg=false,"Shut engine off first"
  else
   if shadetree_parts120 and S.rear1000 then
    ok,msg=shadetree_parts120.act(S,"performance",k,delta)
    if ok~=nil then
     if S.grip10 then S.diagnosis=nil end
     return ok,msg
    end
   end
   ok,msg=P().use(S.data,k,delta)
  end
 end
 if k=="pressureCap" and m.tool=="coolGauge" then hookup.release(m) end
 if shadetree_probe270 then shadetree_probe270.contact(S,k,ok and not names[k] and k~="bayFill") end
 if ok and m.tool and not names[k] and msg then
  S.testLog=S.testLog or {}
  table.insert(S.testLog,1,msg)
  if #S.testLog>8 then table.remove(S.testLog) end
  if shadetree_health and shadetree_health.record096 then shadetree_health.record096(S.data,m.tool,k,names[m.tool],msg) end
  m.recall=0
 end
 if ok and shadetree_systems and not (m.tool and instruments() and instruments().names[m.tool] and not names[k]) then shadetree_systems.sound(m.tool=="leak" and "hose" or "switch") end
 return set(S,ok,msg or label(S,k))
end
function M.draw(S,dt)
 local m=S.diagnosis
 local e,f=core_camera.getPosition(),core_camera.getForward()
 local k=M.target(S,e,f)
 for key,p in pairs(S.diagnosisTargets or {}) do
  local r=p-e
  if (S.inspect105 or key==k) and r:length()<2.6 and r:dot(f)>.04 then
   if key==k then shadetree_service.focus(e,r) end
   debugDrawer:drawSphere(e+r:normalized()*.49,key==k and .004 or .0022,key==k and ColorF(1,.72,.3,1) or ColorF(.27,.91,.82,.9))
  end
 end
 local msg=label(S,k)
 local place,reason
 if not k and m.physical and m.tool and shadetree_bay1000 and shadetree_bay1000.portable350 then
  place,reason=shadetree_bay1000.portable350(S,held110(S),e,f,m.turn350,false)
 end
 local v=vitals(S)
 hookup.tick(S,dt,v)
 local hint=hookup.hint(S,k,v)
 if m.ttl and m.ttl>0 and (m.tool=="remote092" and m.message~=hint or not hint and not m.contact) then msg=m.message;m.ttl=m.ttl-dt
 elseif hint and (k or m.black092 or m.red092 or m.axle092 or m.bayPsi092 or m.contact or place~=true) then msg=hint
 elseif m.tool=="scope" and m.contact and instruments() then
  local ok,live=instruments().read(S.data,"scope",m.contact,v)
  msg=live
  if not ok then m.contact=nil
  elseif shadetree_audio700 and m.listen092 then
   m.listen092=m.listen092-dt
   if m.listen092<=0 then
    shadetree_audio700.probe("scope",live)
    m.listen092=math.max(.58,750/math.max(450,v.rpm))
   end
  end
 elseif m.tool=="coolGauge" and m.contact and m.psi550 then
  msg=shadetree_systems.cool550.gauge(S,dt,shadetree_workshop.lastVitals());m.ttl=0
 elseif m.tool=="oilGauge" and m.contact and shadetree_probe270 then
  local _,live=shadetree_probe270.read(S,m.tool,m.contact,v)
  msg=live;m.ttl=0
 elseif place~=nil then msg=place and "E   Set down    /    Wheel   Rotate" or reason
 elseif m.ttl and m.ttl>0 then msg=m.message;m.ttl=m.ttl-dt
 end
 if not k and not m.tool and not (m.ttl and m.ttl>0) then return shadetree_workshop.hint() end
 shadetree_workshop.hint(m.tool and names[m.tool] or "Diagnostic tray",msg,nil,m.tool and (attached118(m) and "Esc   Disconnect" or m.physical and "G   Put away" or "Esc   Return") or "Hands")
end
return M
