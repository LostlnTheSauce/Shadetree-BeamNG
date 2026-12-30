-- Normalized symptom rates. Emit through the current exhaust endpoints (including damage).
local M={}
local rates={}
local phase={}
local loose=0
local exhaustCount=0
function M.status() return loose,rates[1] or 0,exhaustCount end
local min,max=math.min,math.max
local function clip(n) return min(1,max(0,n)) end
-- Called in vehicle physics only while firing. The vehicle retains the
-- fractional wear and sends it to GE via the existing revisioned 79-part packet.
function M.stress(m,dt,rpm,oilC,load,rich,starve,hot,abuse)
 local a=m.damage
 if not a or dt<=0 then return end
 local rev=clip((rpm-2500)/3200)
 local cold=clip((55-oilC)/40)*rev*load
 local wash=clip((rich-.25)/.75)
 local exposure=max(cold,wash,loose>0 and 1 or 0)
 m.prolonged=max(0,min(30,(m.prolonged or 0)+dt*(exposure>0 and 1 or -2)))
 local ramp=clip((m.prolonged-5)/10)
 if ramp==0 and hot==0 and abuse==0 and starve==0 then return end
 for i=1,8 do
  local lash=math.floor(loose/2^(i-1))%2
  local debris=clip((a[24+i]-55)/45)*starve
  local broken=clip((a[8+i]-65)/35)*max(abuse,hot)
  a[16+i]=min(100,a[16+i]+dt*(ramp*(wash*.036+cold*.055)+broken*.27))
  a[24+i]=min(100,a[24+i]+dt*ramp*cold*.14)
  a[64+i]=min(100,a[64+i]+dt*ramp*lash*(.048+.22*rev+.075*load))
  a[73]=min(100,a[73]+dt*ramp*lash*.014*rev)
  a[76]=min(100,a[76]+dt*debris*.21)
 end
end
-- Native thermal particle pairs used by BeamNG 0.41. Keep the engine's
-- moving exhaust endpoint list live, even when the exhaust has broken.
local slow={36,34,42,48,36}
local fast={38,39,43,49,38}
local coast,cycle=0,0
local oilNode,radiator
-- Seam beads: oil and coolant each fall from the seam they really leave.
local seams={oil={rate=0},water={rate=0}}
local spots={front={"e2r","e2l"},rear={"e1r","e1l"},coverL={"e3l","e4l"},coverR={"e3r","e4r"},
 deckL={"e1l","e2l","e3l","e4l"},deckR={"e1r","e2r","e3r","e4r"},pump={"e2r","e2l","e4r","e4l"},
 intake={"e3r","e4r","e3l","e4l"},upper={"e4r","e4l","radiator"},lower={"e2r","e2l","radiator"},radiator={"radiator"}}
local spotNodes={}
local function resetVisuals()
 coast,cycle=0,0
 for _,x in pairs(seams) do x.age,x.origin,x.velocity=nil,nil,nil end
 oilNode,radiator=nil,nil
 spotNodes={}
end
function M.active()
 return (rates[1] or 0)>0 or (rates[2] or 0)>0
end
function M.set(blue,white,black,steam,blowby,mask,drip,coolant)
 loose=mask or 0
 if blue==nil or blue==false then
  phase={};exhaustCount=0;rates={};resetVisuals()
  seams.oil.rate,seams.water.rate=0,0
  return
 end
 rates={clip(blue),clip(white or 0),clip(black or 0),clip(steam or 0),clip(blowby or 0),clip(drip or 0)}
 if coolant and coolant<=0 then rates[4]=0 end
 for i=1,6 do if rates[i]==0 then phase[i]=0 end end
 if rates[6]==0 then local x=seams.oil;x.age,x.origin,x.velocity=nil,nil,nil end
end
-- GE names the seam. Rates stay 0..1 like every other symptom.
function M.weep(oilAt,water,waterAt)
 seams.oil.at,seams.water.at=oilAt,waterAt
 seams.water.rate=clip(tonumber(water) or 0)
end
local function findNodes()
 if oilNode~=nil then return end
 oilNode=false
 local data=v and v.data
 if not data then return end
 local config=data.mainEngine
 local rad=config and config.radiator
 radiator=rad and rad._engineGroup_nodes
 local pan=config and config.oilpanNodes_nodes
 if pan and pan[1] and pan[1]>=0 then oilNode=pan[1];return end
 for id,n in pairs(data.nodes or {}) do
  if n.name=="oilpan" then oilNode=n.cid or id;break end
 end
end
local function due(i,dt,freq)
 phase[i]=(phase[i] or 0)+dt*freq
 if phase[i]<1 then return false end
 phase[i]=phase[i]%1
 return true
end
-- Resolve a seam to live nodes once. An unknown block falls back to the pan.
local function seat(where)
 local ids=spotNodes[where or ""]
 if ids==nil then
  ids={}
  for _,name in ipairs(spots[where or ""] or {}) do
   for id,n in pairs(v and v.data and v.data.nodes or {}) do
    if n.name==name then ids[#ids+1]=n.cid or id;break end
   end
  end
  if where then spotNodes[where]=ids end
 end
 if #ids==0 then return oilNode and obj:getNodePosition(oilNode) end
 local p
 for _,id in ipairs(ids) do local n=obj:getNodePosition(id);p=p and p+n or n end
 return p*(1/#ids)
end
-- A dark bead forms on the pan, then falls ballistically. Do not substitute
-- a smoke or gasoline particle for oil, or leave persistent world objects.
local function drip(dt,flow,speed,x,i,r,g,b)
 local proxy=obj.debugDrawProxy
 if not (seat(x.at) and proxy and proxy.drawSphere and color and vec3) then return end
 if not x.age and flow>0 and due(i,dt,flow*(1.15+speed*1.45)) then x.age=0 end
 if not x.age then return end
 x.age=x.age+dt
 local t=x.age-.12
 if t>.2 then x.age,x.origin,x.velocity=nil,nil,nil;return end
 if not x.velocity then
  x.origin=obj:getPosition()+seat(x.at)-vec3(0,0,.012)
  if t>=0 then x.velocity=obj:getVelocity() end
 end
 local p=t>=0 and x.origin+x.velocity*t-vec3(0,0,4.905*t*t) or x.origin
 proxy:drawSphere(.004+.003*clip(x.age/.12),p,color(r,g,b,234))
end
-- Pan and core breaches can drip with the ignition off. Keep this separate
-- from the preexisting worn-seal streams, including during spin-down.
local pan170,core170={},{at="radiator"}
function M.damage170(dt,oil,cool,temp,nativeSteam)
 if not (oil>0 or cool>0 or pan170.age or core170.age) then return end
 findNodes()
 if oil>0 or pan170.age then drip(dt,oil,1,pan170,8,53,35,16) end
 if cool>0 or core170.age then drip(dt,cool,1,core170,9,66,178,147) end
 if cool>0 and not nativeSteam and temp>80 and due(10,dt,cool*clip((temp-80)/20)*9) then
  local nodes=radiator
  if nodes and nodes[1] and nodes[2] then obj:addParticleByNodesRelative(nodes[1],nodes[2],0,35,0,1) end
 end
end
function M.updateGFX(dt)
 if not rates[1] or not (dt>0) then return end
 local e=powertrain.getDevice("mainEngine")
 if not e or not e.thermals then resetVisuals();return end
 local av=e.outputAV1 or 0
 local running=av>=38 and not e.isDisabled and (electrics.values.ignitionLevel or 2)>=2
 if running then coast=1 else coast=max(0,coast-dt/7) end
 if not running and coast==0 and not seams.oil.age and not seams.water.age then return end
 local moving=(electrics.values.airspeed or 0)>=10
 local ids=moving and fast or slow
 local load=clip(electrics.values.throttle_input or electrics.values.throttle or 0)
 local speed=clip(av/530)
 local block=e.engineBlockNodes
 dt=min(dt,.12)
 if running then
  cycle=(cycle+dt*(1.1+speed*2.5))%1
  for i=1,3 do
   local strength=rates[i]
   if strength>0 then
    local factor=i==1 and (.39+.6*speed+.36*load) or i==2 and (.6+.5*speed) or (.27+.84*load)
    if due(i,dt,13*strength*factor*(1+.25*math.sin(cycle*6.283+i))) then
     local id=i==3 and strength<.32 and (moving and 41 or 40) or ids[i]
     for _,n in pairs(e.thermals.exhaustEndNodes or {}) do
      if type(n)=="table" and n.finish and n.start then
       exhaustCount=exhaustCount+1
       obj:addParticleByNodesRelative(n.finish,n.start,-2.4-2.6*speed,id,0,1)
      end
     end
    end
   end
  end
 end
 if rates[4]>0 then
  findNodes()
  local temp=e.thermals.coolantTemperature or 0
  local hot=temp>=95
  local nodes=radiator and radiator[2] and radiator or block
  if nodes and nodes[1] and nodes[2] and (running or hot) and due(4,dt,rates[4]*coast*(hot and 11 or 3)) then
   obj:addParticleByNodesRelative(nodes[1],nodes[2],0,hot and (moving and 37 or 35) or ids[4],0,1)
  end
 end
 if running and rates[5]>0 and block and block[1] and block[2] and due(5,dt,rates[5]*(1.8+3.6*load+2.1*speed)) then
  obj:addParticleByNodesRelative(block[2],block[1],-.3,ids[5],0,1)
 end
 if rates[6]>0 then findNodes();drip(dt,rates[6]*coast,speed,seams.oil,6,52,33,14) end
 if seams.water.rate>0 or seams.water.age then findNodes();drip(dt,seams.water.rate*coast,speed,seams.water,7,96,176,84) end
end
function M.onReset() pan170,core170={},{at="radiator"};M.set() end
return M


