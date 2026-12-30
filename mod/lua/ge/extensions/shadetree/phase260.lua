-- 353 mechanical phase and ignition. Crank angles increase from +Z toward
-- +X, around the Y axis. Keep the legacy crank and lobe origins intact.
local M={}
local spec={order={1,5,4,2,6,3,7,8},cycle=720,tdc=675,tooth=18,dots=315,step=15,
  crankSize="3/4",pointer=34,crankZ=-.379,balancerY=.412,markR=.0775,plugCount=8}
M.profile=spec
local ranks={}
local camPressure={[0]=1,.87,.57}
for i,v in ipairs(spec.order) do ranks[v]=i-1 end
local function integer(x,lo,hi) return type(x)=="number" and x%1==0 and x>=lo and x<=hi end
function M.valid(d)
 if type(d)~="table" then return false end
 local p=d.phase260
 if p==nil then return true end
 if type(p)~="table" or not integer(p.index,-3,4) or type(p.preload)~="table" then return false end
 -- A full numeric array survives the JSON table/array round trip.
 for i in pairs(p.preload) do if not integer(i,1,2*spec.plugCount) then return false end end
 for i=1,2*spec.plugCount do if not integer(p.preload[i],-2,2) then return false end end
 return true
end
local function ensure(d)
 if not d.phase260 then
  local p={index=0,preload={}}
  for i=1,2*spec.plugCount do p.preload[i]=0 end
  d.phase260=p
 end
 return d.phase260
end
function M.reset(d,i)
 if not d.phase260 then return end
 if i then d.phase260.preload[i]=0 else d.phase260.index=0 end
end
function M.preload(d,i)
 return d.phase260 and d.phase260.preload[i] or 0
end
-- Timing the distributor one tower out fires every cylinder off its
-- compression stroke. A complete re-route can compensate the tooth error.
function M.tower(i) return -ranks[i]*2*math.pi/spec.plugCount end
function M.expected(d,i)
 local shift=d.phase260 and d.phase260.index or 0
 return spec.order[(ranks[i]-shift)%spec.plugCount+1]
end
-- The spark reaches this plug on its own stroke. Says nothing about the seat.
function M.routed(d,i)
 local s=d.spark
 if not s or not s.wires or not s.plugs then return true end
 local shift=d.phase260 and d.phase260.index or 0
 local feed=spec.order[(ranks[i]+shift)%spec.plugCount+1]
 return s.wires[feed]==i and s.plugs[i]
end
function M.fires(d,i)
 local s=d.spark
 return M.routed(d,i) and (not s or not s.seat or s.seat[i]==3)
end
-- A plug short of its seat blows past the threads on every compression.
function M.chuffs(d,i)
 local s=d.spark
 return s and s.plugs and s.plugs[i] and s.seat and (s.seat[i] or 3)<3 or false
end
function M.rotor(d,angle)
 -- Gold +X lug is #1. Rotor runs clockwise viewed from above.
 local t=d.top or {}
 local shaft=t.chain and (angle or d.bottom and d.bottom.angle or 0) or spec.dots
 return ((shaft-spec.tdc+spec.tooth*(t.offset or 0))/2+(d.phase260 and d.phase260.index or 0)*45)%360
end
function M.state(d)
 local t,s,v=d.top or {},d.spark,d.service
 local offset=t.offset or 0
 local a={cam=offset,index=d.phase260 and d.phase260.index or 0,dead=0,ticks=0,tight=0,
   pressure={},start=true,miss={},tickAt={},severe=0}
 for i=1,spec.plugCount do
  local p=camPressure[math.abs(offset)] or .57
  local dead=s and not M.fires(d,i)
  for k=i*2-1,i*2 do
   local n=M.preload(d,k)
   if v and v.rockers and v.rockers[k] then
    if n<0 or v.torque and (v.torque[k] or 0)<3 then
     a.ticks=a.ticks+1
     a.tickAt[i]=true
     p=p*(n==-2 and .89 or .97)
    elseif n>0 then
     a.tight=a.tight+1
     p=p*(n==2 and .16 or .68)
     if n==2 then dead=true;a.severe=a.severe+1 end
    end
   end
  end
  a.pressure[i]=p
  if dead then a.dead=a.dead+1;a.miss[i]=true end
 end
 a.start=math.abs(offset)<2 and a.dead<4
 if math.abs(offset)>=2 then a.why="Cam two teeth out / Remove chain and match the gold dots"
 elseif a.dead>0 and a.index~=0 then a.why="Distributor out of phase / Remove cap, scroll on rotor to zero"
 elseif a.severe>0 then a.why="Valve held open / Back off the rocker adjuster"
 elseif a.dead>0 then a.why="Check plug seating and firing order"
 elseif offset~=0 then a.why="Cam one tooth out / Remove chain and match the gold dots"
 elseif a.tight>0 then a.why="Tight rocker / Check preload at base circle"
 elseif a.ticks>0 then a.why="Rocker tick / Check pivot and preload" end
 return a
end
function M.mark(S,deg)
 local r=math.rad(spec.pointer-(deg or 0))
 return S.mount+(S.engineFrame180 or S.rot)*vec3(spec.markR*math.sin(r),spec.balancerY,spec.crankZ+spec.markR*math.cos(r))
end
function M.pointer(S) return M.mark(S,0) end
-- The keyed snout, damper and accessory pulley are three separate
-- service layers with different front planes. One pick follows the hex.
function M.turnSeat(d)
 if not d.top.balancer then return .3806,true end
 if not d.aux or d.aux.fitted and (d.aux.fitted.pulley or 0)>0 then return .454,false end
 return .418,false
end
function M.crankLabel(d)
 local angle=d.bottom.angle
 local phase=(angle-spec.tdc)%spec.cycle
 local stroke=phase<180 and "Power" or phase<360 and "Exhaust" or phase<540 and "Intake" or "Compression"
 if phase%90==0 then stroke="#"..spec.order[phase/90+1].." compression TDC" end
 if not d.top.chain then
  stroke=angle%360==spec.dots and "Crank dot up" or "Chain off"
 end
 return string.format("Crank %d° / %s / %s in / E keep engaged",phase,stroke,spec.crankSize)
end
-- With the pulley off, the wrench is on the balancer's own bolt.
function M.turnLabel(d)
 local F=shadetree_front1100
 return M.crankLabel(d)..(F and F.centre186 and F.centre186(d) and " / Down loosens the bolt" or "")
end
function M.camLabel(d)
 local t=d.top
 if t.chain then return t.offset==0 and "Valve timing set / E remove chain" or "Cam offset / E remove chain" end
 local offset=t.offset
 local msg=offset==0 and "Dot down / Wheel index" or string.format("%+d / %s",offset,offset>0 and "Scroll down" or "Scroll up")
 return "Cam gear / "..msg.." / E lift"
end
function M.indexLabel(d)
 local idx=d.phase260 and d.phase260.index or 0
 return "Rotor / "..(idx==0 and "On index" or string.format("%+d tower",idx)).." / Wheel index / E lift"
end
function M.index(d,delta)
 local s=d.spark
 if not s.rotor or not s.dist or s.cap then return false,"Remove cap and aim at the fitted rotor" end
 local p=ensure(d)
 p.index=(p.index+delta+3)%8-3
 return true,p.index==0 and "Distributor indexed / #1 tower at #1 compression TDC" or
   string.format("Shaft %+d tower / Off index",p.index)
end
function M.wheel(S,h)
 return (h.kind=="shortblock" and h.id=="turn") or (h.kind=="surgery" and h.id=="camgear")
   or (h.kind=="spark" and (h.id=="rotor" or h.id:match("^wire%d$"))) or
   (h.kind=="service" and (h.id=="turn260" or h.id:match("^lash%d+$")))
end
local function stopped(S)
 if S.test806 or S.run806 and (S.run806.rpm or 0)>1 then return false end
 if S.data.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
  local m=shadetree_workshop.lastVitals()
  if m and (not m.id or m.id==S.data.serial) and (m.rpm or 0)>1 then return false end
 end
 return true
end
local function closed(d,i)
 local _,lift=shadetree_shortblock.lift(d,i)
 return lift<.00001
end
local lashNames={[-2]="Wide",[-1]="Loose",[0]="Set",[1]="Tight",[2]="Valve open"}
function M.lashLabel(d,i)
 if not d.top.chain then return "Fit chain to set preload" end
 if not closed(d,i) then return "Rocker "..i.." lifted / Turn crank until closed" end
 return "Preload "..i.." / "..lashNames[M.preload(d,i)].." / Screwdriver wheel"
end
-- A parked wrench is temporary view state: it never crosses engines or saves.
function M.engaged(S,eye)
 local t=S.crank060
 if not t then return end
 local w=shadetree_tools1000 and shadetree_tools1000.current(S.data)
 if t.engine~=S.data or not S.mount or not S.data.bottom.crank or S.data.service.stage~=t.stage
  or S.bare10 or S.grip10 or S.hand or S.carry or (S.transfer and S.transfer.stage~='stand') or S.hoist140 or S.under and shadetree_direct1000.tied192(S) or S.coach
  or S.diagnosis or S.tools or S.computer or S.measure or S.maintenance or S.bench900
  or not stopped(S) or not w or w.tool~=t.tool or w.size~=spec.crankSize
  or eye and (eye-S.mount):length()>2.45 then
   S.crank060=nil
   S.notice170="Crank wrench released"
   return
 end
 return t
end
function M.follow(S,eye,delta)
 local t=M.engaged(S,eye)
 if not t then return end
 if delta==0 then S.crank060=nil;return true,"Wrench released" end
 return M.action(S,t,delta)
end
function M.look(S,eye,f)
 local t=M.engaged(S,eye)
 if not t then return end
 local d=S.data
 local title=M.crankLabel(d):gsub(" / [%d/]+ in / E keep engaged$","")
 local text="Scroll   Turn crank   /   E   Release wrench"
 if t.progress then
  text="Scroll   Turn   /   "..(t.progress:find("Alt I",1,true) and "Full cycle   /   Alt I measure" or t.progress).."   /   E release"
 end
 if S.inspect105 and S.serviceTargets and shadetree_service and shadetree_service.travel513 then
  local best=.052
  for i=1,16 do
   local p=S.serviceTargets["rocker"..i]
   if p then
    local v=p-eye
    local depth=v:dot(f)
    local dist=(v-f*depth):length()
    if depth>0 and depth<2.4 and dist<best then
     local hint=shadetree_service.travel513(S,{kind="service",id="rocker"..i})
     if hint then best=dist;text=hint.." / E release" end
    end
   end
  end
 end
 return title,text
end
function M.action(S,h,delta)
 if not M.wheel(S,h) then return end
 if not stopped(S) then return false,"Switch off the engine first" end
 local d=S.data
 if h.kind=="spark" or h.kind=="surgery" then return end
 if delta~=0 and delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 local w=shadetree_tools1000 and shadetree_tools1000.current(d)
 if h.id=="turn" or h.id=="turn260" then
  -- Tightening a tight balancer bolt turns the crank. The other way it
  -- comes loose. A wrench parked on it turns the engine both ways.
  local F=shadetree_front1100
  local seat=delta<0 and not S.crank060 and F and F.centre186 and F.centre186(d)
  if seat==3 and w and not S.bare10 and w.size==spec.crankSize then
   local ok,msg,step=shadetree_tools1000.check(d,"service","frontDamper1",delta,seat)
   if not ok then return false,msg end
   for _=1,-step do ok,msg=F.turn(d,"frontDamper1",-1);if not ok then return false,msg end end
   S.stroke106={age=0,delta=delta,kind="service",id="frontDamper1"}
   return true,msg
  end
  if S.bare10 or not w or w.size~=spec.crankSize or (w.tool~="combo" and w.tool~="ratchet") then
   return false,"Select "..spec.crankSize.." in spanner / Scroll on the crank bolt"
  end
  if delta==0 then
   if S.crank060 then S.crank060=nil;return true,"Wrench released" end
   if d.service.stage=="hoist" then return false,"Set the engine down first" end
   if not d.bottom.crank or not S.mount then return false,"Fit the crank first" end
   S.crank060={engine=d,stage=d.service.stage,id=h.id,kind=h.kind,tool=w.tool}
   return true,"Look at the rockers   /   Scroll to turn   /   E release"
  end
  local before=d.bottom.angle
  local ok,msg=shadetree_bottom.act(d,"turn",delta)
  if not ok then return false,msg end
  S.stroke106={age=0,delta=delta,kind=h.kind,id=h.id}
  local read=shadetree_service and shadetree_service.turn513
  local progress=read and shadetree_shortblock and read(S,before)
  if S.crank060 then S.crank060.progress=progress end
  local label=M.crankLabel(d)
  if progress then label=label:gsub(" / [%d/]+ in / E keep engaged$","").."   /   "..progress end
  return true,label
 end
 if delta==0 then return false,"Scroll to turn" end
 local i=tonumber(h.id:match("%d+$"))
 local v=d.service
 if not i or not v.rockers[i] or v.torque[i]~=3 or v.covers[i<=8 and 1 or 2] then return false,"Expose and secure the rocker first" end
 if not d.top.chain or not closed(d,i) then return false,M.lashLabel(d,i) end
 if S.bare10 or not w or w.tool~="flat" then return false,"Select screwdriver / Scroll the slotted adjuster" end
 local p=ensure(d)
 local n=p.preload[i]+delta
 if math.abs(n)>2 then return false,"End of travel / Reverse to return to centre" end
 p.preload[i]=n
 S.stroke106={age=0,delta=delta,kind=h.kind,id=h.id}
 return true,M.lashLabel(d,i)
end
return M
