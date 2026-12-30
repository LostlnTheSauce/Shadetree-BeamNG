-- Two 45 degree banks about a common crank axis. Coordinates relative to carb pad.
local M={}
local wear510=extensions and require("stgWear510")
local bottom513=extensions and require("stgBottom513")
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local up=vec3(0,0,1)
local phase={0,90,270,180}
local crankSuffix={[3.25]="325",[3.75]="375",[4]="400"}
local function rot(a) return quatFromEuler(0,a,0) end
local function scale(S,key,x,y,z)
  local id=S.objects[key]
  if not id or not scenetree then return end
  S.bottomScale=S.bottomScale or {}
  local old=S.bottomScale[key]
  if old and old.x==x and old.y==y and old.z==z then return end
  local obj=scenetree.findObjectById(id)
  if obj and obj.setScale then
    local v=vec3(x,y,z)
    obj:setScale(v);S.bottomScale[key]=v
  end
end
M.scale=scale
function M.pushLength530(S,i,length)
  scale(S,"svc_rod"..i,1,1,length/.216414408)
end
function M.spring(S,i,rise)
  scale(S,"svc_spring"..i,1,1,1-rise/.060)
end
-- Crank angles are degrees through two revolutions. Banks are separated by 90 deg.
function M.slider(b,i,angle806)
  local side=i>4 and 1 or -1
  local j=(i-1)%4+1
  local radius=.0127*b.stroke
  local L=.0254*b.rod-(b.bend056 and b.bend056[i]>43 and .003 or 0)
  local angle=math.rad((angle806 or b.angle)+phase[j])
  local theta=angle-side*math.pi/4
  local dist=radius*math.cos(theta)+math.sqrt(math.max(0,L*L-(radius*math.sin(theta))^2))
  local y=(j-2.5)*.137+side*.013
  local pin=vec3(radius*math.sin(angle),y,-.379+radius*math.cos(angle))
  local h=.1621+(dist-.0254*b.deck)*math.sqrt(.5)
  local wrist=vec3(side*h,y,-.379+h)
  return pin,wrist,dist
end
-- Cam events from the 353 firing order. Cylinder numbers here are bank-local.
local tdc={675,225,405,135,45,315,495,585}
local lift={.410,.448,.480,.510,.560}
local duration={194,204,218,230,244}
function M.lift(data,i,angle806)
  local b,t,v=data.bottom,data.top,data.service
  if not b or not t or not b.crank or not t.chain or not lift[t.cam] or not v.lifters[i] then return 0,0 end
  local custom
  for _,u in ipairs(t.orders or {}) do if u.at=="cam" then custom=u.blueprint;break end end
  local intake=i%2==1
  local centre=intake and 465 or 250
  if custom then centre=360+(intake and custom.icl or custom.icl-2*custom.lsa) end
  local a=((angle806 or b.angle)+t.offset*18-tdc[math.ceil(i/2)]-centre+360)%720-360
  local dur=custom and (intake and custom.intake or custom.exhaust) or duration[t.cam]+(intake and 0 or 8)
  local width=dur+50
  local travel=custom and .001*(intake and custom.il or custom.el) or lift[t.cam]
  local bias=shadetree_phase260 and shadetree_phase260.preload(data,i) or 0
  local offset=bias==2 and .00060 or bias*.00015
  if math.abs(a)>=width*.5 then return v.rockers[i] and v.rods[i] and math.max(0,offset) or 0,0 end
  local exponent=math.log(.05/travel)/math.log(math.cos(math.pi*.5*dur/width))
  local cam=travel*.0254/1.5*math.cos(a*math.pi/width)^exponent
  local ratio=data.performance and ({1.5,1.6,1.7})[data.performance.fitted.rocker] or 1.5
  local transmitted=wear510 and wear510.transmit(data,i,cam) or cam
  -- A bowed rod loses useful travel between the plunger and rocker.
  -- Leave the tappet motion independent so the two can be compared.
  local output=transmitted
  if wear510 and v.rods[i] then
   local w=wear510.push(data,i)
   if w>43 then output=math.max(0,output-.0009-(w-43)*.000043) end
  end
  return v.rockers[i] and v.rods[i] and math.max(0,output*ratio+offset) or 0,cam,transmitted
end
-- The whole pan is solid: it can be grabbed anywhere, and nothing behind it
-- can be reached through it. Returns the depth where the view ray enters.
function M.rayBox099(box,eye,f)
  local v=eye-box.origin
  local near,far=0,math.huge
  for i,half in ipairs(box.half) do
    local a,d=v:dot(box[i]),f:dot(box[i])
    if math.abs(d)<1e-6 then
      if math.abs(a)>half then return end
    else
      local t,u=(-half-a)/d,(half-a)/d
      if t>u then t,u=u,t end
      near,far=math.max(near,t),math.min(far,u)
      if near>far then return end
    end
  end
  if near>.05 then return near,far end
end
function M.panDepth099(S,eye,f)
  local box=S.pan099
  if not box or not S.data.bottom or not S.data.bottom.pan then return end
  return M.rayBox099(box,eye,f)
end
-- One piston, its rod and everything seen from the deck.
local function cylinder118(S,part,q,b,i)
  local j=(i-1)%4+1
  local side=i>4 and 1 or -1
  local pin,wrist=M.slider(b,i,S.angle806)
  local p=b.piston[i]
  local axis=rot(-side*math.pi/4)*q
  local model=wear510 and wear510.mesh(S,"bt_piston"..i,wear510.piston(S.data,i)) or "piston"
  local k=part("piston"..i,model,p and (S.mount+q*wrist),axis)
  if wear510 then
    local scored=wear510.bore(S.data,i)
    if scored or S.objects["bt_boreScore"..i] then
      part("boreScore"..i,wear510.mesh(S,"bt_boreScore"..i,wear510.score180(S.data,i)),scored and S.mount+q*vec3(side*.1621,(j-2.5)*.137+.013*side,-.2169),axis)
    end
  end
  if p then scale(S,k,b.bore/4,b.bore/4,b.pin/1.55) end
  local h=S.data.health and S.data.health.damage
  local wear=h and math.max(h[i],h[i+8]) or 0
  if shadetree_surface280 then wear=shadetree_surface280.carbon(S.data,i,wear) end
  for j=1,2 do
    local show=p and wear>=(j==1 and 28 or 58)
    local key=part("carbon"..i.."_"..j,"deposits"..j,show and (S.mount+q*wrist),rot(-side*math.pi/4)*q)
    if show then scale(S,key,b.bore/4,b.bore/4,b.pin/1.55) end
  end
  local delta=wrist-pin
  local angle=math.atan2(delta.x,delta.z)
  local R=rot(-angle)
  local crankpin=S.mount+q*pin
  local rr=R*q
  -- Select a fixed-length rod so the big end stays circular.
  local long=b.rod==6
  local beam=wear510 and wear510.beam056(b.rodId,b.bend056 and b.bend056[i]) or (long and "conrod600" or "conrod")
  part("rod"..i,wear510 and wear510.mesh(S,"bt_rod"..i,beam) or beam,p and not long and crankpin,rr)
  if long or S.objects["bt_longRod"..i] then
    part("longRod"..i,wear510 and wear510.mesh(S,"bt_longRod"..i,beam) or beam,p and long and crankpin,rr)
  end
  local cap=b.rodCap[i]
  part("rodCap"..i,wear510 and wear510.mesh(S,"bt_rodCap"..i,wear510.cap(S.data,i)) or "rodCapWork1100",cap and crankpin,rr)
  return pin,wrist,p,cap,crankpin,rr
end
-- 1.1.8: a head can come off in the car. Show the pistons of that bank there,
-- and nothing else of the bottom end.
local function deck118(S,spawn,move,q,hidden)
  local b,t=S.data.bottom,S.data.top
  S.bottomModels=S.bottomModels or {}
  local shown={}
  local function part(key,model,p,r)
    key="bt_"..key
    if p and not S.objects[key] then spawn(key,model) end
    if p and S.objects[key] then
      move(key,p,r or q)
      S.bottomModels[key],shown[key]=true,true
    end
    return key
  end
  for i=1,8 do
    if t.head[i>4 and 2 or 1]==0 then cylinder118(S,part,q,b,i) end
  end
  for key in pairs(S.bottomModels) do if not shown[key] then move(key,hidden,q) end end
end
function M.position(S,spawn,move,q)
  S.saddles510=nil
  S.pan099,S.sumpSeat130,S.pan180=nil,nil,nil
  local b,t,d=S.data.bottom,S.data.top,S.data.service
  local pts,labels,colors={},{},{}
  S.bottomTargets,S.bottomLabels,S.bottomColors=pts,labels,colors
  local hidden=S.bench-up*30
  -- 1.8.0: the lower end is drawn and worked in the car once it is reachable.
  local car=b and d.stage=="vehicle" and under180.live(S)
  local reach=car and under180.open(S)
  S.pan180=car or nil
  if not car and b and d.stage=="vehicle" and S.centre and S.mount and (t.head[1]==0 or t.head[2]==0) then
    return deck118(S,spawn,move,q,hidden)
  end
  if not b or d.stage=="vehicle" and not car or not S.centre then
    for key in pairs(S.bottomModels or {}) do move(key,hidden,q) end
    S.bottomModels=nil
    return
  end
  S.bottomModels=S.bottomModels or {}
  local active=S.shortblock and (d.stage=="stand" or car)
  local shown={}
  local function at(x,y,h) return S.mount+q*vec3(x,y,h) end
  if d.stage=="stand" or reach then
    S.sumpSeat130={origin=at(0,.0055,-.5595),q*vec3(1,0,0),q*vec3(0,1,0),q*vec3(0,0,1),half={.185,.322,.0645}}
    if b.pan then S.pan099=S.sumpSeat130 end
  end
  local function part(key,model,p,r)
    key="bt_"..key
    if p and not S.objects[key] then spawn(key,model) end
    if S.objects[key] then
      move(key,p or hidden,r or q)
      S.bottomModels[key]=true
      shown[key]=true
    end
    return key
  end
  -- Whatever this pass did not touch belongs to a state that has gone.
  local function rest()
    for key in pairs(S.bottomModels) do if not shown[key] then move(key,hidden,q) end end
  end
  local function mark(k,p,title,n)
    if not active or car and not reach and k~="frontSeal" then return end
    pts[k]=p
    labels[k]=title..(type(n)=="boolean" and (n and "   E remove" or "   E fit") or "")
    colors[k]=type(n)=="number" and n or n and 3 or 0
  end
  local function bolt(name,index,title,on,accessible,p,r)
    local k=name..index
    local n=shadetree_bottom.bolt186(b,name,index) or 0
    local model=name=="mainBolt" and "capBolt1100" or name=="panBolt" and "lidBolt1100" or name=="pumpBolt" and "pumpBolt186" or name=="pickupBolt" and "camBolt186" or "rodNut1100"
    local height=name=="panBolt" and .007 or name=="rodBolt" and .009 or .010
    local seat=p+r*vec3(0,0,(3-n)*(name=="mainBolt" and .004 or .003))
    part(k,model,on and seat,quatFromEuler(0,0,n*1.6)*r)
    if accessible then
      mark(k,seat+r*vec3(0,0,height),title..(name=="pickupBolt" and "" or " "..index).."    "..shadetree_bottom.stop(name,n).."   Scroll",n)
    end
  end
  local function panBolt(i)
    local j=(i-1)%4+1
    bolt("panBolt",i,"Pan bolt",b.pan,b.pan,at((i>4 and 1 or -1)*.181,(j-2.5)*.18,-.50),rot(math.pi)*q)
  end
  if car then
    part("filter","oilFilter")
    part("flywheel",shadetree_undercar and shadetree_undercar.wheelMesh186(S.data) or "flywheel")
  end
  local panShape=cond180.mesh(b.drainOpen and "sumpOpenWork080" or "sumpWork1100",cond180.unit(S.data,"pan"))
  if car and b.pan then
    -- Closed up, only the pan, its bolts and an open deck can be seen.
    part("pan",wear510 and wear510.mesh(S,"bt_pan",panShape) or panShape,at(0,0,-.49))
    mark("pan",at(0,0,-.615),"Oil pan",true)
    for i=1,8 do
      panBolt(i)
      if t.head[i>4 and 2 or 1]==0 then cylinder118(S,part,q,b,i) end
    end
    part("frontSeal","crankSeal",b.frontSeal and at(0,.31,-.379))
    if b.crank and not t.cover then mark("frontSeal",at(-.04,.323,-.379),"Front crank seal",b.frontSeal) end
    return rest()
  end
  -- The slider measures positive angles from +Z toward +X. BeamNG's
  -- positive Euler Y turns +Z toward -X. Keep all throws on the rods.
  local shaft=rot(-math.rad(S.angle806 or b.angle))*q
  local suffix=crankSuffix[b.stroke] or ""
  local crankShape=bottom513 and wear510.mesh(S,"bt_crank"..suffix,bottom513.crank(S.data,suffix)) or "crankshaft"..suffix
  local crank=part("crank"..suffix,crankShape,b.crank and at(0,0,-.379),shaft)
  if S.crankModel and S.crankModel~=crank and S.objects[S.crankModel] then
    move(S.crankModel,hidden,q)
  end
  S.crankModel=crank
  local function hardware(k,model,title,x,y,h,enabled,hit,r)
    part(k,model,b[k] and at(x,y,h),r)
    if enabled then mark(k,hit or at(x,y,h),title,b[k]) end
  end
  hardware("pan",wear510 and wear510.mesh(S,"bt_pan",panShape) or panShape,"Oil pan",0,0,-.49,b.pan or b.panSeal,at(0,0,-.615))
  hardware("panSeal","sumpSeal","Oil pan gasket",0,0,-.489,not b.pan,at(.174,.01,-.488))
  local oil=shadetree_maintenance and shadetree_maintenance.oil090
  if car then
    -- The installed filter is one of the fluid parts.
  elseif oil and oil.live(S.data) then
    local n=b.filterTurns090 or 3
    part("filter","oilFilter",b.filter and at(-.243,-.218,-.395-(3-n)*.003),quatFromEuler(0,0,(3-n)*1.8)*q)
    mark("filter",at(-.243,-.218,b.filter and -.473 or -.404),oil.prompt(S.data),b.filter and n or 0)
  else
    hardware("filter","oilFilter","Oil filter",-.243,-.218,-.395,true,at(-.243,-.218,b.filter and -.473 or -.404))
  end
  -- 1.8.6: the pump sits on the rear main cap, over the shaft that comes down
  -- from the distributor. The pickup reaches forward into the sump.
  local back=quatFromEuler(0,0,math.pi)*q
  hardware("pump",bottom513 and wear510.mesh(S,"bt_pump",bottom513.pump(S.data)) or "oilPump","Oil pump",0,-.23,-.466,not b.pan,at(-.015,-.258,-.482),back)
  hardware("pickup","pickup","Oil pickup",0,-.21,-.493,not b.pan and b.pump,at(0,-.015,-.603),back)
  for i=1,2 do bolt("pumpBolt",i,"Oil pump bolt",b.pump,b.pump and not b.pan,at(i==1 and -.040 or .040,-.2734,-.4346),rot(math.pi)*q) end
  bolt("pickupBolt",1,"Pickup bracket bolt",b.pickup,b.pickup and not b.pan,at(-.0315,-.137,-.4236),rot(math.pi)*q)
  if not car then hardware("flywheel",shadetree_undercar and shadetree_undercar.wheelMesh186(S.data) or "flywheel","Flywheel",0,-.333,-.379,b.crank,at(.114,-.35,-.389),shaft) end
  hardware("frontSeal","crankSeal","Front crank seal",0,.31,-.379,b.crank and not t.cover,at(-.04,.323,-.379))
  hardware("rearSeal","crankSeal","Rear crank seal",0,-.309,-.379,b.crank and (car and under180.rear(S.data) or not car and not b.flywheel),at(.04,-.32,-.379))
  local centre=shadetree_front1100 and shadetree_front1100.centre186 and shadetree_front1100.centre186(S.data)
  if b.crank and not S.grip10 and not car and (centre or 3)==3 then
    mark("turn",at(0,shadetree_phase260 and (shadetree_phase260.turnSeat(S.data)+.010) or .397,-.379),shadetree_phase260 and shadetree_phase260.turnLabel(S.data) or ("Crank   "..b.angle.." deg    Scroll 15 deg"),3)
  end
  if not car then
  mark("oil",at(-.24,-.07,-.39),string.format("Oil    %.1f qt   E fill   Scroll down drain",b.oil),b.oil>0 and 3 or 0)
  mark("coolant",at(.215,.31,-.28),string.format("Coolant    %.0f%%   E fill   Scroll down drain",b.coolant),b.coolant>0 and 3 or 0)
  end
  local lower=not b.pan and not b.panSeal and not b.pump
  local any=false
  for i=1,8 do
    local j=(i-1)%4+1
    local side=i>4 and 1 or -1
    panBolt(i)
    local pin,wrist,p,cap,crankpin,rr=cylinder118(S,part,q,b,i)
    any=any or p
    if lower and b.crank then
      local bank=side==1 and 2 or 1
      if not cap and t.head[bank]==0 and not car then
        mark("piston"..i,at(side*.163,wrist.y,-.216),(p and "Piston in bore " or "Empty bore ")..i,p)
      end
      if p then
        mark("rodCap"..i,crankpin+rr*vec3(0,0,-.038),"Rod cap "..i,cap)
      end
    end
    for n=1,2 do
      local pos=crankpin+rr*vec3(n==1 and -.038 or .038,0,-.016)
      bolt("rodBolt",2*i-2+n,"Rod bolt",cap,lower and cap,pos,rot(math.pi)*rr)
    end
  end
  local mains=lower and not any
  local capped=false
  for i=1,5 do
    local y=(i-3)*.137
    local cap=b.main[i]
    capped=capped or cap
    part("main"..i,bottom513 and wear510.mesh(S,"bt_main"..i,bottom513.cap(S.data,false)) or "mainCapWork1100",cap and at(0,y,-.379))
    if bottom513 and (not b.crank or S.objects["bt_saddle"..i]) then
      part("saddle"..i,wear510.mesh(S,"bt_saddle"..i,bottom513.saddle(S.data)),not b.crank and at(0,y,-.379))
    end
    if mains and b.crank then mark("main"..i,at(0,y,-.423),"Main cap "..i,cap) end
    for j=1,2 do
      bolt("mainBolt",2*i-2+j,"Main bolt",cap,mains and cap,at(j==1 and -.058 or .058,y,-.4135),rot(math.pi)*q)
    end
  end
  if mains and not capped and not car then
    mark("crank",at(0,0,-.385),"Crankshaft",b.crank)
    if not b.crank and S.grip10 then
      S.saddles510={}
      for i=1,5 do S.saddles510[i]=at(0,(i-3)*.137,-.379) end
    end
  end
end
function M.label(S,k) return S.bottomLabels and S.bottomLabels[k] end
function M.target(S,eye,f)
  return shadetree_service.aim(S,eye,f,S.bottomTargets,.032,S.bottomColors)
end
function M.draw(S)
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local active=M.target(S,eye,f)
  local b=S.data.bottom
  local label=M.label(S,active) or ("Stand "..(S.data.service.index*45).." deg   Crank "..b.angle.." deg   E fit / remove   Scroll turn")
  for k,p in pairs(S.bottomTargets or {}) do
    local dir=p-eye
    if dir:length()<2.6 and dir:dot(f)>.05 then
      local v=S.bottomColors[k]
      local color=v==3 and ColorF(.27,.94,.52,.92) or v==0 and ColorF(.19,.74,1,.95) or ColorF(1,.52,.19,.96)
      if k==active then color=ColorF(1,.9,.48,1) end
      if k==active then shadetree_service.focus(eye,dir) end
      debugDrawer:drawSphere(eye+dir:normalized()*.5,k==active and .004 or .002,color)
    end
  end
  debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
  if not active then return shadetree_workshop.hint() end
 shadetree_workshop.hint("BOTTOM END",label)
end
return M
