-- Instrument hookups live only in the operator's hands. Never save a
-- connection across engine swaps, customer tickets or new sessions.
local M={}
local lining=extensions and require("stgLining141") or dofile("mod/lua/common/stgLining141.lua")
local fmt,min,max=string.format,math.min,math.max
local points={earth="Battery –",posts="Battery +",charge="Alternator B+",block092="Block",
 bayMinus="Battery –",bayPlus="Battery +",bayEarth="Engine ground",bayAlt="Alternator B+"}
local clips={supply092="Battery +",trigger092="Starter S"}
local function customer(k) return k and k:sub(1,3)=="bay" end
local function stand(S)
 return S.data.service.stage=="stand" and S.base062 and shadetree_stand and
  shadetree_stand.run062 and shadetree_stand.run062.owned(S.data)
end
local factory
local function circuit(d)
 if d.systems then return d.systems end
 factory=factory or shadetree_systems.new()
 return factory
end
local function ready(S)
 if S.test806 or S.live062 then return "Stop the engine first" end
 local d=S.data
 if d.aux and d.aux.fitted.starter==0 then return "Starter missing" end
 if stand(S) then
  local h=d.business and d.business.run062 or S.sandbox062
  if not h or h.serial~=(d.serial or 0) or not h.power then return "Connect the stand battery leads" end
 elseif d.service.stage=="vehicle" then
  local s=circuit(d)
  if s.fitted.battery==0 or not s.links.positive or not s.links.ground or not s.links.starterCable then return "Open starter circuit" end
  local cable=shadetree_systems and shadetree_systems.cable120
  if s.charge<12 or cable and cable.quality(s)<.1 then return "A click, then silence" end
  if shadetree_undercar then
   local why=shadetree_undercar.blocked(d,"ignition")
   if why then return why end
  end
 else return "Use a powered stand or installed engine" end
end
-- Potentials are relative to the negative battery post. A bad strap
-- has negligible voltage across it until the starter or alternator loads it.
function M.battery(badBattery,badGround)
 return badBattery and 11.8 or 12.65,badBattery and 8.4 or 10.9,badGround and 13.1 or 14.2,badGround and 2.1 or .1
end
local function voltage(S,k,v)
 local d=S.data
 if customer(k) then
  local j=S.job
  local e=j and j.engine090
  if not e then return end
  local off,bad,n=e.off or {},e.worn090 or {},e.turns or {}
  if off.battery then return end
  -- The starter circuit takes load the instant the key turns. The
  -- first vehicle RPM callback can be a frame later.
  local rpm=S.bayRPM091 or S.bayTest30 and S.bayTest30.stall and 160 or 0
  local crank=rpm>0 and rpm<450
  local mod=shadetree_service600 and shadetree_service600.engine090
  local test=mod and mod.drive and mod.drive(j,rpm,S.bayLoad091 or 0,S.bayTime091 or 0)
  local connected=not off.bayGround and n.bayMinus~=0 and n.bayEarth~=0
  local loss=bad.bayGround or (n.bayMinus or 3)<3 or (n.bayEarth or 3)<3
  local rest,sag,running,ground=M.battery(bad.battery,loss)
  local live=connected and n.bayPlus~=0
  local loaded=live and crank
  local charging=live and rpm>=450 and (not test or test.volts>13)
  local battery=loaded and sag or charging and running or rest
  -- Current in the return lead reverses under charging load. A good
  -- positive cable has nearly zero differential in either direction.
  local drop=loaded and ground or charging and (loss and -.68 or -.03) or 0
  if k=="bayMinus" then return 0 end
  if k=="bayPlus" then return battery end
  if not connected then return end
  if k=="bayEarth" then return drop end
  if k=="bayAlt" and n.bayPlus~=0 then return battery end
  return
 end
 if stand(S) then
  local h=d.business and d.business.run062 or S.sandbox062
  if k=="earth" then return 0 end
  if k=="posts" then return v and v.stand062 and v.volts or 12.6 end
  if h and h.power and h.serial==(d.serial or 0) and k=="block092" then return 0 end
  return
 end
 if d.service.stage~="vehicle" then return end
 local s=circuit(d)
 if s.fitted.battery==0 then return end
 local charge,volts=shadetree_systems.readings(d)
 local rpm=v and v.rpm or 0
 local posts=s.links.positive and s.links.ground and volts or 11.6+.011*charge
 if k=="earth" then return 0 end
 if k=="posts" then return posts end
 if not s.links.ground then return end
 -- A crusted clamp only shows itself while the starter is pulling.
 local C=shadetree_systems.cable120
 -- A relay can pull in even if the crank never moves. Prefer the live
 -- starter signal over RPM so a stationary test shows the clamp loss.
 local fire=v and v.fire270
 local cranking=(fire and fire.cranking or not fire and rpm>0 and rpm<450)
  and s.links.positive and s.links.starterCable and s.charge>=2
 if k=="block092" then return cranking and (C and C.drop(s,"ground") or .1) or rpm>0 and posts>13 and -.03 or 0 end
 if k=="charge" and (not d.aux or d.aux.fitted.alt~=0) then
  if s.links.chargeCable and s.links.positive then return cranking and C and C.share(s,"positive")<1 and posts-C.drop(s,"positive") or posts end
  return shadetree_systems.generator091(d,rpm)
 end
end
function M.meter(S,v)
 local m=S.diagnosis
 if not (m.black092 and m.red092) then return "– – . – – V" end
 local neg,pos=voltage(S,m.black092,v),voltage(S,m.red092,v)
 if not neg or not pos then return "Floating lead   /   Check connections" end
 return fmt("%.2f V DC",pos-neg)
end
local function loose(m)
 m.black092,m.red092,m.select092,m.axle092,m.end092=nil,nil,nil,nil,nil
 m.customer092,m.engine092,m.serial092,m.bayPsi092,m.bayPeak092=nil,nil,nil,nil,nil
 m.hold092,m.checked092=nil,nil
 m.probe141,m.mm141,m.dwell141=nil,nil,nil
end
M.release=loose
local function stale(S,m)
 if m.engine092 and (m.engine092~=S.data or m.serial092~=S.data.serial or m.customer092~=(S.job and S.job.ticket)) then
  loose(m)
  return true
 end
end
local function pin(m,e)
 m.engine092,m.serial092=e.data,e.data.serial
 m.customer092=e.job and e.job.ticket
end
local function gaugeWhy(S)
 local e=S.job and S.job.engine090
 if not e or (e.off and e.off.radiator) then return "Fit the radiator" end
 if S.bayTest30 or (S.bayRPM091 or 0)>0 then return "Stop the customer engine first" end
 if (e.coolant or 0)<95 then return "Fill the radiator before testing" end
 if e.turns and e.turns.bayDrain==0 then return "Close the drain first" end
end
function M.use(S,k,v)
 local m=S.diagnosis
 stale(S,m)
 if m.tool=="lining141" then return lining.use(S,k) end
 if m.tool=="meter" and points[k] then
  if m.black092 and customer(k)~=customer(m.black092) then loose(m) end
  pin(m,S)
  local red=m.select092=="red" or m.black092 and not m.select092
  if red then m.red092=k else m.black092=k end
  m.select092,m.checked092="red",nil
  return true,m.red092 and (points[m.black092].." → "..points[m.red092].."   /   "..M.meter(S,v)) or "Black probe connected   /   E   Set down red probe"
 elseif m.tool=="remote092" and clips[k] then
  pin(m,S)
  if k=="trigger092" then m.black092=not m.black092 and k or nil
  else m.red092=not m.red092 and k or nil end
  return true,M.hint(S,k,v)
 elseif m.tool=="dial092" and k:match("^play092_") then
  local i=tonumber(k:sub(-1))
  if m.axle092==i then loose(m);return true,"Indicator removed" end
  if not shadetree_running600.raised092(S,i) then return false,"Lift this corner clear of the ground" end
  if not shadetree_running600.play092(S.data,i) then return false,"Hub missing" end
  pin(m,S)
  m.axle092,m.end092=i,0
  return true,"Zeroed at inner stop   /   Scroll up to pull"
 elseif m.tool=="coolGauge" and k=="bayFill" then
  local why=gaugeWhy(S)
  if why then loose(m);return false,why end
  pin(m,S)
  m.bayPsi092=min(12,(m.bayPsi092 or 0)+4)
  m.bayPeak092,m.hold092,m.checked092=m.bayPsi092,0,nil
  return true,fmt("Bay 2   /   %.1f psi",m.bayPsi092)
 end
end
function M.scroll(S,delta)
 local m=S.diagnosis
 if not m or not delta or delta==0 then return false end
 if stale(S,m) then return true end
 if m.tool=="meter" and m.black092 then
  m.select092=delta>0 and "red" or "black"
 elseif m.tool=="remote092" and m.red092 and m.black092 then
  local why=ready(S)
  local before=S.data.bottom.angle
  local ok,msg
  if not why then ok,msg=shadetree_bottom.act(S.data,"turn",1) end
  if not ok then m.message=why or msg;m.ttl=2;return true end
  S.stroke106={age=0,delta=1,kind="turn",id="turn"}
  if shadetree_service and shadetree_service.turn513 and shadetree_shortblock then shadetree_service.turn513(S,before) end
  if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("relay",.16) end
  if S.data.service.stage=="vehicle" then
   local s=S.data.systems or shadetree_systems.new()
   S.data.systems=s
   s.charge=max(0,s.charge-.02)
   s.revision=(s.revision or 0)%1000000000+1
  end
  m.pulse092=.14
 elseif m.tool=="dial092" and m.axle092 then
  if not shadetree_running600.raised092(S,m.axle092) then loose(m);return true end
  m.end092=delta>0 and shadetree_running600.play092(S.data,m.axle092) or 0
 else return false end
 m.ttl=0
 return true
end
local corners={"Front left","Front right","Rear left","Rear right"}
function M.hint(S,k,v)
 local m=S.diagnosis
 if m.tool=="lining141" and not (m.ttl and m.ttl>0) then
  if k and k:match("^lining141_") then return "E   Measure at lining edge" end
  return "Wheel off   /   Aim at pad edge or exposed shoe"
 end
 if m.tool=="meter" then
  if k=="bayStart" then
   if S.bayTest30 and S.bayTest30.stall then return M.meter(S,v).."   /   Starter load" end
   return M.meter(S,v).."   /   E   "..(S.bayTest30 and "Stop engine" or "Turn key")
  end
  local lead=m.select092=="red" and "red" or "black"
  local target=points[k] or (m.black092 and "contact" or "post, block or B+")
  return M.meter(S,v).."   /   E   "..lead.." → "..target..(m.black092 and "   /   Scroll   Probe" or "")
 elseif m.tool=="remote092" then
  if m.black092 and m.red092 then
   return ready(S) or fmt("%d°   /   Scroll   Bump starter   /   E   Unclip",S.data.bottom.angle)
  end
  return "E   Clip to "..(clips[k] or (not m.red092 and "battery +" or "starter S terminal"))
 elseif m.tool=="dial092" then
  if m.axle092 then
   return fmt("%s   /   %.2f mm   /   Scroll   Pull or push   /   E   Detach",corners[m.axle092],m.end092 or 0)
  end
  return "E   Zero on raised wheel or bare hub"
 elseif m.tool=="coolGauge" and (k=="bayFill" or m.bayPsi092) then
  return m.bayPsi092 and fmt("Bay 2   /   %.1f psi   /   Started %.1f   /   E   Pump",m.bayPsi092,m.bayPeak092) or "E   Pressure test at radiator cap"
 elseif m.tool=="vacuum" and m.contact=="plenum" then
  return fmt("Intake   /   %.1f inHg   /   %d rpm",m.inHg092 or 0,v and v.rpm or 0)
 end
end
function M.tick(S,dt,v)
 local m=S.diagnosis
 if stale(S,m) then return end
 dt=max(0,min(dt,.2))
 local note=shadetree_service600 and shadetree_service600.note093
 if note and m.tool=="meter" and m.black092 and m.red092 and not m.checked092 and (S.bayRPM091 or 0)>0 and S.bayRPM091<450 then
  local other=m.black092=="bayMinus" and m.red092 or m.red092=="bayMinus" and m.black092
  local key=other=="bayPlus" and "battery" or other=="bayEarth" and "ground"
  if key and voltage(S,other,v) then note(S,key);m.checked092=true end
 end
 if m.probe141 then m.dwell141=max(0,m.dwell141-dt) end
 if m.pulse092 then m.pulse092=max(0,m.pulse092-dt) end
 if m.bayPsi092 then
  if gaugeWhy(S) then loose(m);return end
  local e=S.job.engine090
  local loss=e.worn090 and e.worn090.radiator and .65 or 0
  if e.off.bayLower or e.off.bayHose or (e.turns.bayDrain or 3)<3 or (e.turns.bayLower or 3)<3 or (e.turns.bayHose or 3)<3 then loss=loss+1.8 end
  m.bayPsi092=max(0,m.bayPsi092-dt*loss*(.36+.14*m.bayPsi092))
  m.hold092=(m.hold092 or 0)+dt
  if note and not m.checked092 and (m.bayPeak092>=11.5 and m.hold092>=1.99999 or m.bayPeak092-m.bayPsi092>1) then
   note(S,"radiator")
   m.checked092=true
  end
 end
 if m.tool=="vacuum" then
  local rpm=v and v.rpm or 0
  local reading=0
  if m.contact=="plenum" and rpm>450 then
   m.clock092=(m.clock092 or 0)+dt
   if not m.next092 or m.clock092>=m.next092 then
    m.base092,m.swing092=shadetree_instruments700.vacuum(S.data)
    m.next092=m.clock092+.2
   end
   -- Needle inertia damps fast pulses. The regular dip follows one
   -- weak intake event every two revolutions, never arbitrary jitter.
   m.phase092=((m.phase092 or 0)+rpm*dt/120)%1
   local dip=(.5-.5*math.cos(2*math.pi*m.phase092))^3
   reading=max(0,m.base092-(m.swing092+.12)*dip-13*(v.throttle806 or 0))
  end
  m.inHg092=(m.inHg092 or 0)+(reading-(m.inHg092 or 0))*(1-math.exp(-dt*42))
 end
end

local function orient(dir)
 local axis=math.abs(dir.x)<.95 and vec3(1,0,0) or vec3(0,1,0)
 return quatFromDir(dir:cross(axis):normalized(),dir)
end
local function lead(m,place,p,color,sign,t)
 local remote=m.tool=="remote092"
 local socket=m.gaugePos+m.gaugeAxis*(remote and vec3(sign*.008,-.078,.018) or vec3(sign*.015,-.054,.043))
 local tip=p or m.gaugePos+m.gaugeAxis*vec3(sign*.049,.066,.018)
 local axis=p and (socket-tip+vec3(sign*.11,0,.46)):normalized() or m.gaugeAxis*vec3(0,-1,0)
 local len=remote and .065 or .11
 local root=tip+axis*len
 local drop=min(.11,(socket-root):length()*.12)
 -- Route away from the display before dropping into the engine bay.
 local bend=(socket+root)*.5+vec3(sign*drop*.65,0,-drop)+m.gaugeAxis*vec3(sign*.025,-.046,.048)
 place((remote and "clip" or "probe")..color.."092",tip,orient(axis))
 local function cable(i,a,b)
  local delta=b-a
  if delta:length()>.001 then place("lead"..color.."092_"..i,a,orient(delta:normalized()),delta:length(),"p5lead"..color.."092") end
 end
 -- Short strain relief points out of the face, with the flexible
 -- lead routed underneath the meter even when the test is behind it.
 local relief=socket+m.gaugeAxis*vec3(0,-.015,.022)
 local exit=socket+m.gaugeAxis*vec3(sign*.014,-.050,.017)
 if p and t.bayStart and t.bayPlus and t.bayMinus and (socket-t.bayStart):length()<1.35 then
  -- Across the top of the bay, over the driver's fender and around
  -- the A-pillar while the mechanic reaches in through the window.
  local up=vec3(0,0,1)
  local side=(t.bayPlus-t.bayMinus):normalized()
  local front=up:cross(side):normalized()
  local high=root+up*(.296+sign*.021)
  local edge=t.bayStart-side*(.225+sign*.017)+front*(.92+sign*.035)+up*(.105+sign*.025)
  local free=exit+(edge-exit)*.35-up*.085
  cable(1,root,high);cable(2,high,edge)
  cable(5,edge,free);cable(6,free,exit)
 else
  cable(1,root,bend);cable(2,bend,exit)
 end
 cable(3,exit,relief);cable(4,relief,socket)
end

local function display(S,m,place,v)
 local value=tonumber(M.meter(S,v):match("^([%d%.%-]+) V DC"))
 local digits=value and fmt("%05.2f",math.abs(value)):gsub("%.","") or "----"
 for n=1,4 do
  local mesh="p5digit092_"..(tonumber(digits:sub(n,n)) or 10)
  local x=({-.015,-.006,.004,.013})[n]
  place("screen092_"..n.."_"..mesh,m.gaugePos+m.gaugeAxis*vec3(x,.040,.0416),m.gaugeAxis,nil,mesh)
 end
 if value and value<0 then place("sign092",m.gaugePos+m.gaugeAxis*vec3(-.022,.040,.0416),m.gaugeAxis,nil,"p5digit092_10") end
end
function M.layout(S,t,at,tool,q,place,v)
 local m=S.diagnosis
 if not (tool and m and m.gaugePos) then return end
 local bay=S.bayEngineTargets090 or {}
 local mt=S.maintenanceTargets or {}
 local installed=S.data.service.stage=="vehicle"
 if tool=="meter" or tool=="remote092" then
  if stand(S) then
   t.posts=S.base062+S.rot*vec3(-.333,.16,-.67)
   t.earth=S.base062+S.rot*vec3(-.487,.16,-.67)
   t.charge=nil
  elseif not installed then t.posts,t.earth,t.charge=nil,nil,nil
  elseif S.data.systems and S.data.systems.fitted.battery==0 then t.posts,t.earth=nil,nil
  else
   local rear=S.data.vehicle600 and S.data.vehicle600.rear160
   t.posts=mt.positive or not rear and at(.587,.618,.063) or nil
   t.earth=mt.ground or not rear and at(.433,.618,.063) or nil
  end
  if tool=="meter" then
   if installed or stand(S) then t.block092=at(.19,.239,-.108) end
   if S.data.aux and S.data.aux.fitted.alt==0 then t.charge=nil end
   if S.job and S.job.engine090 and not S.job.engine090.off.battery then
    local pins=S.bayPins092 or bay
    t.bayPlus,t.bayMinus,t.bayEarth,t.bayAlt=pins.bayPlus,pins.bayMinus,pins.bayEarth,pins.bayAlt
    if customer(m.black092) and m.red092 and S.coachTargets then t.bayStart=S.coachTargets.bayStart end
   end
  else
   t.supply092=t.posts
   t.posts,t.earth,t.charge=nil,nil,nil
   if (installed or stand(S)) and (not S.data.aux or S.data.aux.fitted.starter~=0) then
    t.trigger092=at(.180,-.163,-.329)
   end
  end
 elseif tool=="coolGauge" then t.bayFill=bay.bayFill or nil
 elseif tool=="dial092" and shadetree_running600 and shadetree_chassis and S.data.business and S.data.business.car500 then
  local hubs=S.under and S.frontHubs080 or shadetree_chassis.hubs(S)
  for i=1,4 do
   if hubs and hubs[i] then t["play092_"..i]=hubs[i]+S.rot*vec3(i%2==1 and -.095 or .095,0,0) end
  end
 end
 stale(S,m)
 if tool=="lining141" then return lining.layout(S,t,m,place) end
 for _,k in pairs({m.red092,m.black092,m.axle092 and "play092_"..m.axle092,m.bayPsi092 and "bayFill"}) do
  if not t[k] or (m.axle092 and not shadetree_running600.raised092(S,m.axle092)) or (m.gaugePos-t[k]):length()>(customer(k) and tool=="meter" and 3.2 or 2) then loose(m);break end
 end
 if tool=="meter" or tool=="remote092" then
  if tool=="meter" then display(S,m,place,v) end
  lead(m,place,t[m.black092],"Black",-1,t)
  lead(m,place,t[m.red092],"Red",1,t)
  if tool=="remote092" and m.red092 and m.black092 and not ready(S) and (m.pulse092 or 0)==0 then
   place("ready092",m.gaugePos+m.gaugeAxis*vec3(0,.006,.039),m.gaugeAxis)
  end
 elseif tool=="vacuum" or tool=="dial092" then
  local p,r=m.gaugePos,m.gaugeAxis
  if tool=="dial092" and m.axle092 then
   local side=m.axle092%2==1 and -1 or 1
   p=t["play092_"..m.axle092]+S.rot*vec3(side*.065,0,.04)
   r=quatFromDir(vec3(0,0,1),S.rot*vec3(side,0,0))
   place(tool,p,r)
   place("shoe092",p,r)
   place("plunger092",p+r*vec3(0,0,.001*min(1.5,m.end092 or 0)),r)
  end
  local fraction=tool=="vacuum" and (m.inHg092 or 0)/30 or (m.end092 or 0)/1.5
  place("hand092",p+r*vec3(0,.032,.033),quatFromEuler(0,0,-(1.25-1.5*min(1,fraction))*math.pi)*r)
 elseif tool=="coolGauge" and m.bayPsi092 and t.bayFill then
  local delta=m.gaugePos-t.bayFill
  if delta:length()>.03 then place("probeLead270",t.bayFill,orient(delta:normalized()),delta:length()) end
 end
end
return M
