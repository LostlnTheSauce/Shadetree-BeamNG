-- Barstow 353 workshop. The dimensions are geometric, the airflow and spark
-- maps empirical. See docs/Tuning100.md. Never use a simulation to set a real car.
local M={}
local fuels={"Regular 87","Premium 93","Race 100","E85"}
local rates={87,93,100,102}
local cams={{244,252,114,110,.410},{254,264,112,108,.448},{270,276,110,106,.480},{284,290,108,104,.510},{300,308,106,102,.560}}
local function clamp(x,l,h) return math.max(l,math.min(h,x)) end
local function ramp(x) return clamp(x,0,1) end
local function square(x) return x*x end
-- key, label, default, range, step, format, tip
local fields={
 {"fuel","Fuel",1,1,4,1,"","Octane adds knock margin. E85 needs much more fuel through both circuits."},
 {"primary","Primary jets",68,54,104,1,"#%d","Bigger primary jets richen both the cruise and power mixtures."},
 {"secondary","Secondary jets",74,58,110,1,"#%d","The rear pair supplies fuel as the four-barrel opens. Inactive with a two-barrel."},
 {"valve","Power valve",6.5,2.5,10.5,1,"%.1f inHg","Higher numbers bring enrichment in earlier. Too low can leave a flat spot on tip-in."},
 {"pump","Accelerator pump",30,10,50,5,"%d cc","A longer shot helps sudden throttle changes. Excess fuel can cause a bog."},
 {"mix","Idle mixture",1.5,.5,3,.125,"%.4g turns","Turns both screws together. Turn out to richen. Watch the idle mixture and listen for roughness."},
 {"idle","Idle stop",0,-150,300,25,"%+d rpm","Adds to the cam idle setting. A long-duration cam likes a little extra speed."},
 {"float","Float level",0,-4,4,1,"%+d steps","A low bowl can starve the main jets under load. Too high risks flooding."},
 {"initial","Initial timing",10,-10,30,1,"%d° BTDC","Moves the distributor setting. Check total advance before running hard."},
 {"mechanical","Mechanical advance",24,12,32,1,"%d°","Added to initial timing when the weights reach full travel."},
 {"curve","Full advance by",3200,1800,4400,200,"%d rpm","An early curve can knock at peak torque. A late one can feel lazy."},
 {"vacuum","Vacuum advance",10,0,16,2,"%d°","Extra spark at light load. Drops away at wide-open throttle."},
 {"limit","Rev limiter",6500,3500,7000,250,"%d rpm","Cuts ignition at the selected speed. The factory engine may limit sooner."}
}
function M.new()
 local t={}
 for _,f in ipairs(fields) do if f[1]~="initial" then t[f[1]]=f[3] end end
 return t
end
function M.valid(t)
 if t==nil then return true end
 if type(t)~="table" then return false end
 for _,f in ipairs(fields) do
  if f[1]~="initial" then
   local x=t[f[1]]
   if type(x)~="number" or not (x>=f[4] and x<=f[5]) or (x-f[4])%(f[1]=="mix" and t.mixL and .0625 or f[6])~=0 then return false end
  end
 end
 -- Left and right metering screws use 1/8-turn detents. The mean shown
 -- on the tune sheet can also land halfway between detents.
 if t.mixL~=nil or t.mixR~=nil then
  local function needle(x) return type(x)=="number" and x>=.5 and x<=3 and x%.125==0 end
  if not needle(t.mixL) or not needle(t.mixR) or (t.mixL+t.mixR)*.5~=t.mix then return false end
 end
 -- Optional 0.9.0 bench settings from metering900. Absent in older saves.
 if t.spring900~=nil and t.spring900~=-1 and t.spring900~=0 and t.spring900~=1 then return false end
 local f2,sq=t.float2,t.squirt
 if f2~=nil and (type(f2)~="number" or not (f2>=-4 and f2<=4) or f2%1~=0) then return false end
 if sq~=nil and (type(sq)~="number" or not (sq>=25 and sq<=37) or (sq-25)%3~=0) then return false end
 return true
end
function M.needle(d,key,dir)
 if key~="mixL" and key~="mixR" or dir~=-1 and dir~=1 then return false,"Choose an idle screw" end
 if shadetree_efi120 and shadetree_efi120.installed(d) then return false,"Use the EFI controller" end
 local t=d.tune or M.new()
 local x=(t[key] or t.mix)+dir*.125
 if x<.5 or x>3 then return false,"Adjustment limit" end
 t.mixL,t.mixR=t.mixL or t.mix,t.mixR or t.mix
 t[key]=x
 t.mix=(t.mixL+t.mixR)*.5
 d.tune=t
 return true
end
local function display(f,x)
 return f[1]=="fuel" and fuels[x] or string.format(f[7],x)
end
function M.change(d,i,delta)
 if i==1 and d.business and d.business.fuel210 then return false,"Choose a pump or jug in Fuel" end
 local f=fields[i]
 if shadetree_efi120 and shadetree_efi120.installed(d) and f and i>1 and i<13 and (i<=8 or shadetree_efi120.initial(d)) then
  return false,"Use the EFI controller"
 end
 if not f or delta~=0 and delta~=-1 and delta~=1 then return false,"Choose a setting" end
 d.tune=d.tune or M.new()
 local target=f[1]=="initial" and d.spark or d.tune
 local key=f[1]=="initial" and "timing" or f[1]
 local x=delta==0 and f[3] or target[key]+f[6]*delta
 if x<f[4] or x>f[5] then
  if key~="fuel" then return false,"Adjustment limit" end
  x=x<f[4] and f[5] or f[4]
 end
 if key=="mix" and target.mixL then
  -- Sheet changes turn both screws equally. Reset restores a matched pair.
  if delta==0 then target.mixL,target.mixR=nil,nil
  else
   local a,b=target.mixL+f[6]*delta,target.mixR+f[6]*delta
   if math.min(a,b)<f[4] or math.max(a,b)>f[5] then return false,"Adjustment limit" end
   target.mixL,target.mixR=a,b
  end
 end
 target[key]=x
 return true,f[2].."   "..display(f,x)
end
local function model(d)
 local t=d.tune or M.new()
 local ci=shadetree_dyno.spec(d)
 local h,b=d.top,d.bottom
 local cam=cams[h.cam] or cams[1]
 local hardware=shadetree_engineering and shadetree_engineering.report(d)
 -- Performance springs on both fitted heads (heads1000) raise valve float.
 local bonus=hardware and d.heads1000~=nil and shadetree_heads1000 and shadetree_heads1000.float(d) or 0
 if bonus~=0 then
  local copy={}
  for k,v in pairs(hardware) do copy[k]=v end
  copy.floatRPM=copy.floatRPM+bonus
  hardware=copy
 end
 if hardware and hardware.custom then
  local c=hardware.cam
  cam={c.intake+50,c.exhaust+50,c.lsa,c.icl,c.il*.001}
 end
 local carb=shadetree_assembly.installed(d)
 local quad=carb=="quad"
 local performance=(d.performance or d.catalog900) and shadetree_performance and shadetree_performance.spec(d)
 local inlet=shadetree_catalog900 and shadetree_catalog900.spec(d)
 if inlet and performance then performance.cfm=inlet.cfm end
 local capacity=quad and (inlet and inlet.cfm or performance and performance.cfm or 650) or carb=="sport" and 500 or carb and 350 or 0
 local item=carb and d.owned[carb]
 local coarse=({.89,1,1.11})[item and item.jet or 2]
 local flow={180,240,305}
 local port=((flow[h.head[1]] or 180)+(flow[h.head[2]] or 180))*.5
 if hardware then port=hardware.flow end
 local overlap=(cam[1]+cam[2])/2-2*cam[3]
 -- Offset is in cam teeth. Positive advances closing by 18 crank degrees.
 local ivc=cam[4]+cam[1]/2-180-h.offset*18
 local theta=math.rad(180+ivc)
 local r=b.stroke/2
 local effective=r*(1-math.cos(theta))+b.rod-math.sqrt(math.max(0,b.rod^2-square(r*math.sin(theta))))
 local dcr=1+(ci.cr-1)*effective/b.stroke
 local ve=clamp(.82+(port-180)*.00053+(cam[5]-.410)*.75-.03*math.abs(h.offset),.65,1.04)
 local cfm=ci.ci*5000/3456*ve
 local octane=rates[t.fuel]
 local ethanol=t.fuel==4
 local stoich=ethanol and 9.8 or 14.7
 local required=ethanol and 1.42 or 1
 local repair=shadetree_metering900 and shadetree_metering900.rebuild065
 local faults=repair and repair.symptoms and repair.symptoms(d) or {}
 local primary=(t.primary/68)^1.37
 primary=primary*(faults.primary or 1)
 if faults.seep then primary=primary*.93 end
 local secondary=(t.secondary/74)^1.37
 if quad then secondary=secondary*(faults.secondary or 1) end
 -- The rear float defaults to the front setting, so older tunes are unchanged.
 local rearFloat=t.float2 or t.float
 local function mix(rear)
  local main,level=primary,t.float
  if quad then main=main+(secondary-primary)*rear*.46;level=level+(rearFloat-t.float)*rear*.46 end
  return .875*required/(coarse*main*(1+level*.018))
 end
 local lambda=mix(1)
 local idleLambda=.963*required/(1+(t.mix-1.5)*.26+t.float*.023)
 if faults.valve then idleLambda=idleLambda*.76 end
 -- Pressure past the needle valve lifts the fuel level and floods the idle.
 local sys=d.systems
 local flood=sys and sys.fitted and sys.fitted.regulator==2 and clamp(((sys.pressure or 5.5)-7)/2,0,1)*.35 or 0
 idleLambda=idleLambda*(1-flood)
 local total=d.spark.timing+t.mechanical
 local efi
 if shadetree_efi120 and shadetree_efi120.installed(d) then
  efi=shadetree_efi120.config(d,ve,capacity)
  coarse=1
  idleLambda=require("stgEfi120").step(efi,750,0,false,true,0)
  lambda=require("stgEfi120").step(efi,5000,1,false,true,0)
  total=efi.a[15]
 end
 local demand=84+5.4*(dcr-7)+.33*(ci.cr-8.56)+.63*(total-34)+(efi and efi.timing and 0 or math.max(0,(3200-t.curve)/350))+math.max(0,lambda-.92)*33
 if hardware and hardware.aluminum then demand=demand-1.25*hardware.aluminum end
 local knock=ramp((demand-octane)/9)
 local valid=carb~=nil and b.crank and h.cam~=0 and h.head[1]>0 and h.head[2]>0
 local out={ci=ci.ci,cr=ci.cr,dcr=dcr,ivc=ivc,effective=effective,overlap=overlap,
  octane=octane,advance=total,knock=knock,afr=lambda*stoich,lambda=lambda,idleLambda=idleLambda,
  performance=performance,induction=inlet,quad=quad,capacity=capacity,cfm=cfm,pistonSpeed=b.stroke*5000/6,rodRatio=b.rod/b.stroke,ve=ve,
  limit=clamp(t.limit+(ci.rpm or 0),3500,7000),machining=ci.power or 1,ready=valid,idle=t.idle,vacuum=t.vacuum,
  pump=(faults.pump and .09 or 1)*t.pump/30*(t.squirt or 31)/31,rearFloat=rearFloat,squirt=t.squirt or 31}
 if hardware then
  if hardware.catalogCam then
   out.lope=clamp((overlap-20)/72,0,1)
   out.idle=clamp(t.idle+math.floor(232*out.lope+.5)-({0,25,102,168,234})[h.cam],-150,550)
  end
  out.clearanceIn,out.clearanceEx=hardware.clearanceIn,hardware.clearanceEx
  out.floatRPM,out.issue=hardware.floatRPM,hardware.issue
  if hardware.issue then out.ready=false end
 end
 -- Separate idle feeds. The combined exhaust reads their mean fuel flow.
 -- A large split softens idle even when average lambda looks healthy.
 if not efi then
  local function side(n) return .963*required/(1+(n-1.5)*.26+t.float*.023) end
  local l,r=t.mixL or t.mix,t.mixR or t.mix
  out.idleLambdaL,out.idleLambdaR=side(l),side(r)
  if faults.valve then out.idleLambdaL,out.idleLambdaR=out.idleLambdaL*.76,out.idleLambdaR*.76 end
  out.idleLambdaL,out.idleLambdaR=out.idleLambdaL*(1-flood),out.idleLambdaR*(1-flood)
  local split=math.abs(l-r)
  -- Approximate idle torque loss without touching the full-throttle map.
  -- Equal and opposite changes still unbalance the two circuits.
  local bias=math.max(0,math.abs(idleLambda-.963)-.025)
  local drop=34*square(math.max(0,split-.125))+1280*square(bias)
  out.idle=math.max(-150,out.idle-math.floor(math.min(120,drop)+.5))
 end
 if efi then
  out.efi=efi
  out.idle=efi.idle-650-({0,25,102,168,234})[h.cam>0 and h.cam or 1]
  out.pump=1
  if efi.timing then out.vacuum=efi.a[14]-efi.a[15] end
 end
 -- An open bowl or missing jet on the carb bench stops a healthy run.
 local fault=efi and shadetree_efi120.fault(d) or shadetree_metering900 and shadetree_metering900.fault(d)
 if fault then out.ready,out.issue,out.fault=false,fault,fault end
 return out,t,mix,coarse,hardware
end
function M.report(d) local out=model(d);return out end
function M.baseline(d)
 if shadetree_efi120 and shadetree_efi120.installed(d) then return false,"Run setup on the EFI controller" end
 local p=M.report(d)
 local t=M.new()
 local id=shadetree_assembly.installed(d)
 if id then d.owned[id].jet=2 end
 t.fuel=d.business and d.business.fuel210 and d.business.fuel210.grade or (p.dcr>8.28 and 3 or p.dcr>7.5 and 2 or 1)
 d.spark.timing=p.overlap>=52 and 14 or p.overlap>=34 and 12 or 10
 t.mechanical=34-d.spark.timing
 if p.overlap>=52 then t.valve=4.5;t.idle=75;t.pump=35 end
 t.limit=d.bottom.forged and 6250 or 5500
 d.tune=t
 return true,"Starting calibration applied. Check the wideband and listen under load."
end
function M.rows(d)
 local p,t=model(d)
 local rows={}
 for i,f in ipairs(fields) do
  local x=f[1]=="initial" and d.spark.timing or t[f[1]]
  local value=display(f,x)
  if i==6 and t.mixL and t.mixL~=t.mixR then value=string.format("L %.4g / R %.4g",t.mixL,t.mixR) end
  local spec
  if not p.ready then spec="Estimate only   /   Finish the engine first"
  elseif i==1 then spec=string.format("%.2f static   /   %.2f dynamic   /   %.0f%% knock risk index",p.cr,p.dcr,p.knock*100)
  elseif i==2 or i==3 or i==8 then spec=string.format("Full load   %.2f AFR   /   %.3f lambda   /   %.0f CFM demand",p.afr,p.lambda,p.cfm)
  elseif i<=7 then spec=string.format("Idle lambda %.2f   /   Advertised overlap %.0f°",p.idleLambda,p.overlap)
  elseif i==13 then spec=string.format("Mean piston speed %.0f ft/min at the limit   /   %.2f rod ratio",p.pistonSpeed*t.limit/5000,p.rodRatio)
  else spec=string.format("Full load %.0f°   /   Light cruise up to %.0f°",p.advance,p.advance+t.vacuum) end
  rows[i]={name=f[2],value=value,action="Increase",spec=spec,tip=f[8],mesh=i==13 and "piston" or i>=9 and "camshaft" or "longblock"}
 end
 if d.business and d.business.fuel210 then
  rows[1].tip="Change grade at the pump or use a fuel jug. E85 needs more fuel flow."
  rows[1].action="Open Fuel"
 end
 return rows
end
-- WOT inlet, standard atmosphere. A rating is a flow at a test depression,
-- not a cutoff. With charge density proportional to inlet pressure, solve
-- F + (test / ambient) * (free demand / rating)^2 * F^2 = 1 for F.
local function fill(q,rating,test)
 return 2/(1+math.sqrt(1+4*test/29.92*square(q/rating)))
end
function M.airflow(p,rpm)
 local demand=math.max(0,p.cfm*rpm/5000)
 local test=p.quad and 1.5 or 3
 local inlet=p.induction
 local boosted=inlet and inlet.blower or false
 local rating=p.capacity or 0
 if rating<=0 or boosted then
  -- The Roots solver owns the compressor inlet and its pressure loss.
  return {demand=demand,ratio=1,signal=0,boosted=boosted,ratedDrop=test}
 end
 local f=fill(demand,rating,test)
 -- Each factory 2V and the 650 shop 4V already has a calibrated torque
 -- curve. Only apply the difference from the appropriate reference.
 local ratio=p.quad and f/fill(demand,650,test) or 1
 local signal=not p.efi and inlet and shadetree_catalog900 and shadetree_catalog900.signal and shadetree_catalog900.signal(inlet,rpm) or 0
 return {demand=demand,cfm=demand*f,drop=29.92*(1-f),ratio=ratio,ratedDrop=test,signal=signal}
end
local function mixture(l) return math.min(.60,square(l-.875)*5.6) end
-- Above 5500 the base tune freezes the inlet and mixture at the last real
-- sample. Evaluate their change at the actual 250 rpm sweep points. Never
-- let an injector limit at the synthetic 9000 rpm endpoint leak into a pull.
function M.highFlow(p,x)
 if not p or not p.quad or x<=5500 or p.fault then return 1 end
 local ratio=M.airflow(p,x).ratio/M.airflow(p,5500).ratio
 if p.efi then
  local step=require("stgEfi120").step
  -- Keep the 5000 rpm calibration readout intact during a sweep.
  local sample={a=p.efi.a,trims=p.efi.trims}
  local ref=mixture(step(sample,5500,1,false,true,0))
  local now=mixture(step(sample,x,1,false,true,0))
  ratio=ratio*(1-now)/(1-ref)
 end
 return ratio
end
-- Pack seven matching RPM knots for the separate vehicle VM, followed by
-- live transient settings. Never interpolate twice on a resampled curve.
function M.map(d)
 local p,t,mix,coarse,hardware=model(d)
 local health=shadetree_health and shadetree_health.factor and shadetree_health.factor(d) or 1
 local values={}
 for i,x in ipairs({0,900,1800,3000,4200,5500,9000}) do
  local charge=ramp((x-900)/900)
  local mechanicalSecondaries=p.induction and p.induction.secondary=="mechanical" or not p.induction and p.performance and p.performance.cfm>=750
  local open=not p.efi and p.quad and t.spring900 or 0
  local rear=mechanicalSecondaries and ramp((x-1250-open*450)/850) or ramp((x-1800-open*500)/1500)
  local sample=math.min(5500,x)
  local lambda=p.efi and require("stgEfi120").step(p.efi,sample,1,false,true,0) or mix(rear)
  -- Existing coarse jet selection already changes assembly.factor.
  local fuel=mixture(.875/coarse)-mixture(lambda)
  local mechanical=t.mechanical*ramp((x-1000)/(t.curve-1000))
  local factory=24*ramp((x-1000)/2200)
  local advance=d.spark.timing+mechanical
  if p.efi and p.efi.timing then
   local a=p.efi.a
   advance=a[13]+(a[15]-a[13])*ramp((x-1000)/2200)
  end
  local spark=math.min(.32,square((advance-10-factory)/32))
  local valveTarget=p.overlap>=52 and 4.5 or 6.5
  local enrichment=p.efi and 0 or math.abs(valveTarget-t.valve)*.012*math.max(0,1-math.abs(x-2300)/1600)
  local air=M.airflow(p,sample)
  local valve=ramp((x-5000)/1200)*ramp((p.overlap-35)/50)*.135
  local penalty=spark+enrichment+valve+p.knock*.145
  if open~=0 then
   local velocity=clamp(p.cfm*x/5000/math.max(1,p.capacity),0,1)
   penalty=penalty+(open<0 and .045*rear*(1-velocity)*(1-ramp((x-2000)/1900)) or .056*(1-rear)*velocity)
  end
  if shadetree_accessories then penalty=penalty-shadetree_accessories.trim(d,x) end
  if shadetree_street120 then penalty=penalty-shadetree_street120.trim(d,p,x) end
  if p.performance then penalty=penalty-shadetree_performance.trim(p,x) end
  if d.heads1000 and shadetree_heads1000 and shadetree_heads1000.trim then penalty=penalty-shadetree_heads1000.trim(d,x) end
  if hardware then penalty=penalty-shadetree_engineering.trim(hardware,x) end
  values[i]=1+charge*(clamp(p.machining*health*air.ratio*(1+fuel-penalty),.23,1.13)-1)
  if p.fault then values[i]=.23 end
 end
 for _,k in ipairs({"knock","lambda","idle","limit","afr","pump","vacuum","idleLambda"}) do values[#values+1]=p[k] end
 if p.lope then values[16]=p.lope end
 return values
end
function M.packet(d) return table.concat(M.map(d),",") end
return M
