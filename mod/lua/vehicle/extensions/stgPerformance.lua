-- Research profiles for the Barstow 353. No automatic load or save changes.
local M={}
-- Fraction of original torque at each RPM breakpoint.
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
local engine,base,owned
local name="stock"
local function settings(m)
 return {knock=m and m[8] or 0,lambda=m and m[9] or .875,idle=m and m[10] or 0,
   limit=m and m[11] or 6500,afr=m and m[12] or 12.8625,pump=m and m[13] or 1,
   vacuum=m and m[14] or 10,idleLambda=m and m[15] or .963,lope=m and m[16]}
end
local calibration=settings()
function M.tuning() return calibration end
local function scale(t,x)
  for i=2,#rpm do
    if x<=rpm[i] then
      return t[i-1]+(t[i]-t[i-1])*(x-rpm[i-1])/(rpm[i]-rpm[i-1])
    end
  end
  return t[#t]
end
-- Borrow only fields owned by this calibration. Never clear accumulated
-- wear, heat, over-rev or over-torque damage during a workshop resend.
local saved={}
local function write(e,k,value)
  if not saved[k] then saved[k]={original=e[k]} end
  saved[k].applied=value
  e[k]=value
end
local function release(e)
  for k,a in pairs(saved) do
    if e[k]==a.applied then e[k]=a.original end
  end
  saved={}
end
local function limit190(e,av,throttle,dt)
  local at=e.maxAV
  if e.isTempRevLimiterActive then at=math.min(at,e.tempRevLimiterAV) end
  local cut=math.min(1,math.max(0,(av-at)/(85*math.pi/30)))
  if cut>0 then e.revLimiterWasActiveTimer=0 end
  return throttle*(1-cut)
end
local function native(e,limit)
  if not e.getTorqueData or not e.maxAV then return end
  local unit=math.pi/30
  write(e,"maxRPM",limit)
  write(e,"maxAV",limit*unit)
  if e.maxPhysicalAV and (e.maxTorqueRating or 0)>550 then
    local mechanical=e.maxTorqueRating>=980 and 7350 or 6800
    write(e,"maxPhysicalAV",math.max(e.maxPhysicalAV,mechanical*unit))
  end
  if not e.hasRevLimiter and e.applyRevLimiter then
    write(e,"applyRevLimiter",limit190)
    write(e,"hasRevLimiter",true)
    write(e,"stgLimiter190",true)
    write(e,"revLimiterRPM",limit)
    write(e,"revLimiterAV",limit*unit)
  end
  local data=e:getTorqueData()
  write(e,"torqueData",data)
  write(e,"maxTorque",data.maxTorque)
  write(e,"maxPower",data.maxPower)
  write(e,"maxPowerThrottleMap",data.maxPower*735.499)
end
local function restore()
  if engine then release(engine) end
  if engine and engine.torqueCurve==owned then engine.torqueCurve=base end
  engine,base,owned=nil,nil,nil
  name="stock"
  calibration=settings()
end
local function has353(tree)
  if type(tree)~="table" then return false end
  if tree.chosenPartName=="barstow_engine_v8_353" then return true end
  for _,child in pairs(tree.children or {}) do
    if has353(child) then return true end
  end
  return false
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
function M.apply(id,factor,cam,left,right,offset,ci,cr,stroke,map)
  local neutral=true
  if map then
    if type(map)~="table" or (#map~=15 and #map~=16) then return false,"Invalid calibration" end
    for i=1,#map do
      local n=map[i]
      if type(n)~="number" or not (n>=-150 and n<=7000) or i<=7 and (n<.2 or n>1.14) then return false,"Invalid tune value" end
      if i<=7 and n~=1 then neutral=false end
    end
    if map[16] and (map[16]<0 or map[16]>1) then return false,"Invalid cam overlap" end
    if map[11]<3500 then return false,"Invalid rev limit" end
  end
  factor=factor or 1
  if type(factor)~="number" or not (factor>=.25 and factor<=1.025) then return false,"Invalid performance factor" end

  local t=profiles[id]
  if not t then return false,"Unknown profile" end
  -- Missing hardware is gated by the no-start command, never simulate a
  -- missing cam as a tune. Old two-argument calls use stock geometry.
  if cam==0 or left==0 or right==0 then cam,left,right,offset=1,1,1,0 end
  t=solve(id,t,cam or 1,left or 1,right or 1,offset or 0)
  if not t then return false,"Invalid top end" end
  if ci then
    if type(ci)~="number" or type(cr)~="number" or type(stroke)~="number"
      or not (ci>100 and ci<800 and cr>=2 and cr<=35 and stroke>1 and stroke<8) then return false,"Invalid block dimensions" end
  end
  if neutral and ci and stgCarb and stgCarb.high then
    for x=5250,7000,250 do if stgCarb.high(x)~=1 then neutral=false;break end end
  end
  if neutral and t==profiles.stock and factor==1 and (not ci or math.abs(ci-352.86368685)<.001 and math.abs(cr-8.5641)<.001 and math.abs(stroke-3.51)<.001) then restore();calibration=settings(map);return true end
  local e=powertrain.getDevice("mainEngine")
  if not e or not e.torqueCurve or not (has353(v.config.partsTree) or (not v.config.partsTree and v.config.parts and v.config.parts.barstow_engine=="barstow_engine_v8_353")) then
    return false,"Requires the Barstow 353"
  end
  if engine and (engine~=e or e.torqueCurve~=owned) then
    restore()
    return false,"Engine or curve changed externally"
  end
  if engine then release(engine) end
  engine,base=e,base or e.torqueCurve
  local curve={}
  local anchor=stgCarb and stgCarb.highAnchor and stgCarb.highAnchor() and base[5000]
  for k,val in pairs(base) do
    if anchor and k>5000 then val=anchor*normalized((7600-k)/600) end
    curve[k]=val*(stgCarb and stgCarb.high and stgCarb.high(k) or 1)*multiplier(t,id,k,factor,left or 1,right or 1,ci,cr,stroke)*(map and scale(map,k) or 1)
  end
  calibration=settings(map)
  owned,e.torqueCurve,name=curve,curve,id
  if map then native(e,calibration.limit) end
  return true
end
function M.owns(e) return engine~=nil and engine==e and e.torqueCurve==owned end
function M.current() return name end
function M.onReset()
  -- Beam may recompute its torque metadata before extensions reset.
  local e=engine
  local refresh=e and e.torqueCurve==owned and saved.torqueData and e.torqueData~=saved.torqueData.applied
  restore()
  if refresh then
    local data=e:getTorqueData()
    e.torqueData,e.maxTorque,e.maxPower=data,data.maxTorque,data.maxPower
    e.maxPowerThrottleMap=data.maxPower*735.499
  end
end
M.onExtensionUnloaded=restore
return M
