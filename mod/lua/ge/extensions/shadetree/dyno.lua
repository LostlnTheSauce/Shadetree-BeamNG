-- GE and vehicle run in separate Lua VMs. tests/power12.py checks solver parity.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local M={}
local rpm={0,900,1800,3000,4200,5500,9000}
local profiles={
  stock={1,1,1,1,1,1,1},
  restricted={1,1,.97,.84,.70,.56,.56},
  quad={1,1,.986,1.036,1.091,1.132,1.132},
  street={1,1,1.012,1.038,1.053,1.065,1.065},
  cam={1,1,.80,.94,1.20,1.32,1.32},
  race={1,1,1.12,1.24,1.35,1.40,1.40},
  worn={1,1,.71,.68,.65,.62,.62}
}
local function scale(t,x)
  for i=2,#rpm do
    if x<=rpm[i] then
      return t[i-1]+(t[i]-t[i-1])*(x-rpm[i-1])/(rpm[i]-rpm[i-1])
    end
  end
  return t[#t]
end
-- Empirical 353 calibration. Cam durations at .050, lift in inches and LSA.
-- Heads are single-port flow ratings, chamber cc and nominal compression.
local cams={{194,202,.410,114},{204,214,.448,112},{218,224,.480,110},{230,236,.510,108},{244,252,.560,106}}
local heads={{180,76,8.5},{240,64,9.6},{305,60,10}}
local function normalized(x) return math.max(0,math.min(1,x)) end
local function solve(id,t,cam,left,right,offset)
  local c,l,r=cams[cam],heads[left],heads[right]
  if not c or not l or not r or type(offset)~="number" or offset%1~=0 or math.abs(offset)>2 then return end
  if cam==1 and left==1 and right==1 and offset==0 then return t end
  -- Normalize valve area-time, overlap and head demand to the factory baseline.
  local duration=(c[1]+c[2])*.5
  local area=(duration*c[3]/(198*.410)-1)/.71
  local overlap=(duration-2*c[4]+30)/66
  local port=((l[1]+r[1])*.5-180)/125
  local compression=((l[3]+r[3])*.5-8.5)*.033
  local inlet=id=="quad" and 1 or id=="street" and .52 or .14
  local breathing=math.min(inlet,.29+.71*port)
  local mismatch=math.max(0,area-breathing)
  local out={}
  for i,x in ipairs(rpm) do
    -- Keep cranking and idle available. Shift the transition toward high
    -- RPM for longer cams. Port velocity and reversion penalize big parts.
    local load=normalized((x-900)/900)
    local high=normalized((x-2000-850*overlap+offset*300)/2450)
    -- Heads, cam and induction share the same airflow ceiling. Extra lift
    -- buys little on stock ports. A larger inlet pays when paired with flow.
    -- High lift and port work share the same cylinder filling.
    -- Reduce their overlap progressively on a matched race top end.
    local fill=area*(.205+.43*breathing)+port*(.032+.115*inlet)-.175*area*port*breathing
    local low=.053*port+.202*overlap^1.55+.047*mismatch
    local mid=.088*math.max(0,1-math.abs(area-.22)/.3)*math.max(0,1-math.abs(x-2400)/1850)
    local gain=compression+mid+high*fill-(1-high)*low-.202*mismatch*high-.065*math.abs(l[1]-r[1])/125
    local mistimed=math.abs(offset)*(.235+offset*.05*(high-.5))
    out[i]=t[i]*math.max(.15,1+load*(gain-mistimed))
  end
  return out
end
-- Use the 353 and its matching chamber as the datum. The head correction
-- already appears in solve(). Only apply deviations due to the short block.
local function geometry(id,x,left,right,ci,cr,stroke)
  if not ci then return 1 end
  local stock=352.86368685
  local chambers={76,64,60}
  local chamber=(chambers[left]+chambers[right])*.5
  local datum=1+stock*16.387064/8/(chamber+19.557)
  local demand=ci/stock
  local high=normalized((x-2900)/2400)
  local restriction=id=="quad" and .29 or id=="street" and .50 or .82
  local choke=high*restriction*math.max(0,demand-1)
  local compression=math.max(-.10,math.min(.09,(cr-datum)*.032))
  -- Mean piston speed in ft/min. Small friction penalty at high speed.
  local friction=math.max(0,(stroke-3.51)*x/6)*.000035*high
  local gain=demand-1+compression-choke-friction
  if math.abs(gain)<.0001 then return 1 end
  return 1+normalized((x-900)/900)*gain
end
local function multiplier(t,id,x,factor,left,right,ci,cr,stroke)
  return scale(t,x)*(1-(1-factor)*normalized((x-900)/900))*geometry(id,x,left,right,ci,cr,stroke)
end
local baseline={297,327,354,378,397,410,417,422,425,426,423,418,408,391,368,339,306}
-- Before the car reports, use the rounded 17-point calibration and the
-- stock 353m upper curve sampled in BeamNG. Above 5000 rpm
-- the factory 353 curve is reshaped by a breathing model relative to stock.
-- stgCarb reports the vehicle's own base curve. Until then use an estimate.
local extension={270.243750,233.025000,205.343788,163.117500,103.404844,46.605000,28.946074,16.020469}
local vehicle,vehicleId
function M.vehicleBase(packet,id)
  if id and scenetree and scenetree.findObjectById and not scenetree.findObjectById(id) then return false end
  if id and shadetree_workshop and shadetree_workshop.state800 then
    local _,_,owner=shadetree_workshop.state800()
    if owner and id~=owner then return false end
  end
  vehicle,vehicleId=nil,nil
  if type(packet)~="string" then return false end
  local t={}
  for k,n in packet:gmatch("(%d+):([%d%.]+)") do t[tonumber(k)]=tonumber(n) end
  -- A complete 353 report includes the actual exhaust restriction. The
  -- older, partial format is only calibrated for the factory exhaust.
  if not t[5000] then return false end
  if id then
    if not t[1000] or math.abs(t[1000]-292)>12 or t[5000]<280 or t[5000]>355 then return false end
  elseif math.abs(t[5000]-baseline[17])>1 then return false end
  -- Older cars only supply 5000 and up. Accept either complete packet.
  local first=t[1000] and 1000 or 5000
  for x=first,7000,250 do if not t[x] or t[x]>2000 then return false end end
  if first==5000 then for x=1000,4750,250 do t[x]=nil end end
  vehicle,vehicleId=t,id
  return true
end
function M.onVehicleDestroyed(id)
  if vehicleId==id then vehicle,vehicleId=nil,nil end
end
local function base(x)
  if x<=5000 then return vehicle and vehicle[x] or baseline[(x-750)/250] end
  return vehicle and vehicle[x] or extension[(x-5000)/250]
end
-- Relative volumetric and mechanical efficiency. Demand against port flow
-- at the available lift/diameter, carb pressure drop, overlap ram tuning,
-- trapped cylinder pressure, spring float and friction from piston speed.
function M.breathing(x,k)
  local demand=k.ci*x/3456
  local curtain=math.min(1,k.lift/k.valve/.28)^.6
  local port=8*k.flow*curtain*.42*(k.duration+50)/250
  local ve=1/(1+(demand/port/1.2)^4)
  local carb=math.max(.5,1-.08*(demand*ve*1.25/k.capacity)^2)
  local tuned=4000+38*(k.duration-198)-300*k.offset
  local ram=1+(.05+.07*normalized(k.overlap/90))*math.exp(-((x-tuned)/1800)^2)
  local pressure=1+.015*(k.dcr-7.5)*(1-normalized((x-3000)/4000))
  local float=1-.3*normalized((x-k.float)/600)^2
  local speed=k.stroke*x/6000
  local friction=1-(.97+.15*speed+.05*speed*speed)/14
  return ve*carb*ram*pressure*float*friction
end
local factory={ci=352.86368685,stroke=3.51,flow=180,lift=.410,valve=1.94,duration=198,offset=0,overlap=20,capacity=350,dcr=7.5,float=5800}
local function inputs(d,id,s,p)
  local t=d.top
  local c=cams[t.cam] or cams[1]
  local l,r=heads[t.head[1]] or heads[1],heads[t.head[2]] or heads[1]
  local k={ci=s.ci or factory.ci,stroke=s.stroke or factory.stroke,flow=(l[1]+r[1])*.5,lift=c[3],valve=1.94,
    duration=(c[1]+c[2])*.5,offset=t.offset or 0,overlap=(c[1]+c[2])*.5+50-2*c[4],
    capacity=id=="quad" and 650 or id=="street" and 500 or 350,dcr=7.5+(s.cr and s.cr-8.5641 or 0)*.8}
  k.float=5800*math.sqrt(.410/c[3])*(c[1]+50)/244
  local ok,h=false,nil
  if shadetree_engineering then ok,h=pcall(shadetree_engineering.report,d) end
  if ok and type(h)=="table" then
    k.flow=h.flow or k.flow
    k.valve=h.valve or k.valve
    k.float=h.floatRPM or k.float
    if h.cam then
      k.duration=(h.cam.intake+h.cam.exhaust)*.5
      k.lift=math.max(h.cam.il,h.cam.el)*.001
      k.overlap=k.duration+50-2*h.cam.lsa
    end
  end
  if p then
    -- Keep the high-rpm shape of the calibrated 650/500/350 curves.
    -- Actual body size is applied exactly once by the tune and highFlow.
    k.dcr=p.dcr or k.dcr
    k.overlap=p.overlap or k.overlap
    k.float=p.floatRPM or k.float
  end
  return k
end
-- Nine knots, 5000 to 7000 rpm. Rounded so both VMs use identical values.
local function knots(k,p)
  local out={}
  local a,b=M.breathing(5000,k),M.breathing(5000,factory)
  -- A long-duration cam and sufficient ports replace the artificial
  -- 353 redline cliff with a curve anchored at the measured 5000 rpm.
  -- Leave a stock combination on its native tail, including exhaust.
  local blend=normalized((k.duration-203)/42)*normalized((k.flow-175)/110)*normalized((k.capacity-350)/300)
  for i=1,9 do
    local x=4750+i*250
    local f=(M.breathing(x,k)/a)/(M.breathing(x,factory)/b)
    if blend>0 then
      local native=i==1 and 1 or extension[i-1]/305.4
      local breathing=M.breathing(x,k)/a
      f=(1-blend)*native*math.min(1.6,f)+blend*breathing
    end
    if shadetree_tune and shadetree_tune.highFlow then f=f*shadetree_tune.highFlow(p,x) end
    out[i]=tonumber(string.format("%.5f",math.max(.2,math.min(1.6,f))))
  end
  if blend>0 then out[10]=1 end
  return out
end
local function knot(t,x)
  if x<=5000 then return 1 end
  local i=math.min(8,math.floor((x-5000)/250)+1)
  return t[i]+(t[i+1]-t[i])*math.min(1,(x-4750-i*250)/250)
end
function M.safeRPM(stroke,risk)
  local fpm=risk%16>=8 and 4300 or 4900
  return math.min(7000,math.floor(fpm*6/stroke/250)*250)
end
function M.physics(d)
  local _,id=shadetree_assembly.effect(d)
  if not profiles[id] then return end
  local p=shadetree_tune and shadetree_tune.report(d)
  return table.concat(knots(inputs(d,id,M.spec(d),p),p),",")
end
function M.spec(d)
  local h=d.top.head
  local chamber={76,64,60}
  local cc=((chamber[h[1]] or 76)+(chamber[h[2]] or 76))*.5
  if shadetree_engineering then cc=shadetree_engineering.chamber(d) end
  local f=shadetree_machine700 and shadetree_machine700.factors(d)
  local block=d.bottom
  if f and (f.bore or 0)~=0 then
    block=setmetatable({bore=d.bottom.bore+f.bore},{__index=d.bottom})
  end
  local s=shadetree_bottom.spec(block,cc)
  s.bore=block.bore
  s.stroke=d.bottom.stroke
  if shadetree_performance and d.performance then shadetree_performance.geometry(d,s) end
  if f then
    s.cr=s.cr+(f.compression or 0)
    s.power=f.power or 1
    s.rpm=f.rpm or 0
  end
  return s
end
-- Packed flags: 1 starvation, 2 leak, 4 imbalance, 8 cast crank. 16 and up
-- counts eighths of the oil lost through a loose pump or pickup.
-- A complete original 353 set has production balance, as on the prebuilt
-- car. This grants neither a machine-shop bonus nor forged-part strength.
local function factorySet180(d)
  local b=d.bottom
  if not b.crank or b.crankId~=3 or b.rodId~=5 or b.pistonId~=7 or b.bore~=4 or not b.piston then return false end
  local fit=d.performance and d.performance.fitted
  if fit and ((fit.rod or 1)~=1 or (fit.piston or 1)~=1) then return false end
  for i=1,8 do if not b.piston[i] then return false end end
  return true
end
function M.risk(d)
  local b=d.bottom
  return (b.pump and b.pickup and b.filter and 0 or 1)
    +(b.frontSeal and b.rearSeal and not (d.top and d.top.cover and d.top.seal==false) and not (shadetree_turbo130 and shadetree_turbo130.effects(d,true,0).drip>0) and 0 or 2)+((b.balanced or factorySet180(d)) and engine186.wobble(d)<.5 and 0 or 4)+(b.forged and 0 or 8)+16*engine186.starve(d)
end
function M.pull(d)
  local A=shadetree_assembly
  local b,t=d.bottom,d.top
  local why=A.testFault(d)
  if why then return nil,why end
  if not A.installed(d) then return nil,"Fit carburetor first" end
  local _,id,factor=A.effect(d)
  local l,r=t.head[1],t.head[2]
  local curve=solve(id,profiles[id],t.cam,l,r,t.offset)
  if not curve then return nil,"Invalid combination" end
  local result=M.spec(d)
  local map=shadetree_tune and shadetree_tune.map(d)
  if map then result.calibration=shadetree_tune.report(d) end
  local turbo=shadetree_turbo130 and shadetree_turbo130.config(d,result.calibration)
  result.points={}
  result.peakHP,result.peakNm=0,0
  for i=1,#baseline do
    local x=750+i*250
    local nm=base(x)*multiplier(curve,id,x,factor,l,r,result.ci,result.cr,result.stroke)
    if map then nm=nm*scale(map,x);if x>=map[11] then nm=0 end end
    local blower=shadetree_performance and shadetree_performance.raised(d) and shadetree_performance.rootEstimate(d,x,result.calibration)
    if turbo then blower=shadetree_turbo130.estimate(turbo,result.calibration,x) end
    if blower then nm=nm*blower.ratio end
    local hp=nm*x/7120.91
    result.points[i]={rpm=x,nm=nm,hp=hp,boost=blower and blower.psi or nil,iat=blower and blower.iat*1.8+32 or nil}
    if hp>result.peakHP then result.peakHP=hp;result.hpRPM=x end
    if nm>result.peakNm then result.peakNm=nm;result.nmRPM=x end
  end
  -- Extended sweep through the limiter and a mechanical piston-speed limit.
  local limit=map and map[11] or 6500
  local safe=M.safeRPM(result.stroke,M.risk(d))
  local k=knots(inputs(d,id,result,result.calibration),result.calibration)
  local sweep={points={},peakHP=0,peakNm=0,limit=limit,safeRPM=safe,physics=table.concat(k,","),source=vehicle and "vehicle" or "estimate"}
  for i,q in ipairs(result.points) do sweep.points[i]=q end
  local x=5250
  while x<=safe and x<limit do
    local f=knot(k,x)
    local nm=base(k[10] and 5000 or x)*multiplier(curve,id,x,factor,l,r,result.ci,result.cr,result.stroke)*f
    if map then nm=nm*scale(map,x) end
    local blower=shadetree_performance and shadetree_performance.raised(d) and shadetree_performance.rootEstimate(d,x,result.calibration)
    if turbo then blower=shadetree_turbo130.estimate(turbo,result.calibration,x) end
    if blower then nm=nm*blower.ratio end
    sweep.points[#sweep.points+1]={rpm=x,nm=nm,hp=nm*x/7120.91,breathing=k[10] and f*305.4/extension[(x-5000)/250] or f,boost=blower and blower.psi or nil,iat=blower and blower.iat*1.8+32 or nil}
    x=x+250
  end
  for _,q in ipairs(sweep.points) do
    if q.hp>sweep.peakHP then sweep.peakHP=q.hp;sweep.hpRPM=q.rpm end
    if q.nm>sweep.peakNm then sweep.peakNm=q.nm;sweep.nmRPM=q.rpm end
  end
  -- Shadetree compares gross combustion curves internally. Match the
  -- native 353 crank report at reference density after mechanical drag.
  for _,q in ipairs(sweep.points) do
    q.crankNm=math.max(0,q.nm-22-.027*q.rpm*math.pi/30)
    q.crankHP=q.crankNm*q.rpm/7120.91
  end
  result.sweep=sweep
  return result
end
return M
