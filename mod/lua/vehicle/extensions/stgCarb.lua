-- Loaded only on the Barstow that entered the workshop.
local M={}
local fault,phase=0,0
local before,last
-- Shape BeamNG's own idle throttle, so its engine sound follows actual AV.
-- Mean RPM rise and pulse depth in RPM for the five cam profiles.
local rise={0,25,102,168,234}
local depth={0,16,97,152,196}
local cam,tooth=1,0
local function clearIdle(e)
  if last and e.idleAVOverwrite==last then e.idleAVOverwrite=before end
  last,before=nil,nil
end
-- Quantities and damage belong to the project. Temperature starts with
-- BeamNG thermals and adds simulated heat from fluid starvation.
local meter
local cfg120
function M.power120(cfg)
 cfg120=type(cfg)=="string" and cfg or nil
 local s=meter and meter.speed
 if s then s.n120=cfg120 and require("power120").configure(s.n120,cfg120) or nil end
end
local function clip(v) return math.max(0,math.min(1,v)) end
-- 79 wear values in thousandths of a percentage point, plus revision.
local function decode(m,packet)
 if not packet then m.damage=nil;return end
 local values={}
 for n in packet:gmatch("%d+") do values[#values+1]=tonumber(n)*.001 end
 if #values~=80 then return end
 local rev=math.floor(table.remove(values,1)*1000+.5)
 -- Preserve sub-millipercent wear when an older GE snapshot is echoed
 -- back after a tuning change. Repairs deliberately change revision.
 if m.damage and m.rev==rev then
  for i=1,79 do values[i]=math.max(values[i],m.damage[i]) end
 end
 if m.rev~=rev then m.dose056=nil;m.load052=nil;m.wet092=nil;m.how097=nil end
 m.rev=rev
 m.damage=values
end
local fire270
local function packet(m,psi,rpm)
 if not m.damage then return "" end
 local t={m.rev}
 for i,n in ipairs(m.damage) do t[i+1]=math.floor(n*1000+.5) end
 t[81]=m.clip or 0;t[82]=m.volume or 0;t[83]=m.pitch or 100
 m.clip=nil
 if m.fire then fire270.report(m.fire,m,t,psi,rpm) end
 return table.concat(t,",")
end
local function loss(n) return clip((n-28)/72) end
-- Litres per second through an open crank seal, as consequences1000 rate.oil.
function M.seep(rpm)
 if type(rpm)~="number" or rpm~=rpm then return 0 end
 return .0009*clip(rpm/1000)
end
local function worst(a,k)
 local w=0
 for i=1,8 do w=math.max(w,a[i+k]) end
 return loss(w)
end
-- Runtime only, independently reset on project exit.
local lab={wear=1,cool=1,drain=1}
function M.lab151(w,c,b)
 lab.wear=math.max(0,math.min(100,w))
 lab.cool=math.max(0,math.min(5,c))
 lab.drain=math.max(0,math.min(10,b))
end
local function wear(a,i,n) a[i]=math.min(100,a[i]+n*lab.wear) end
local function tune()
 return stgPerformance and stgPerformance.tuning and stgPerformance.tuning() or {}
end
-- A carburetor meters by bowl level. As the bowl runs low the jets pull less
-- fuel and the mix goes thin, well before the engine runs out and falls flat.
-- Only a restricted filter does this. A clean stock pump that trails a big
-- carb by a hair at the redline must not cost anyone a piston.
local function thin099(m)
 local s=m.support
 if not s or m.efi then return 0 end
 local low=clip((.85-(s.bowl or 1))/.45)*clip(((s.config and s.config[13] or 0)-20)/15)
 return .27*low*(1-.2*clip((.4-(s.bowl or 1))/.4))
end
-- A foot takes a few tenths to open the throttle, never a single update.
-- Compare the pedal with its lowest point over the last quarter second.
local function stab(m,dt)
 local now=clip(electrics.values.throttle_input or 0)
 local h=m.pedal096 or {}
 m.pedal096=h
 for i=#h,1,-1 do
  h[i][2]=h[i][2]+dt
  if h[i][2]>.25 then table.remove(h,i) end
 end
 local low=now
 for _,x in ipairs(h) do low=math.min(low,x[1]) end
 h[#h+1]={now,0}
 -- The pump refills before it can answer another stab.
 m.shot096=math.max(0,(m.shot096 or 0)-dt)
 return m.shot096>0 and 0 or now-low
end
local function service(m,e,dt,rpm,oilC,pressure,heat,live)
 local a=m.damage
 if not a or not live then return end
 local t=tune()
 local throttle=clip(electrics.values.throttle_input or 0)
 local speed=clip(rpm/5700)
 local load=clip((throttle-.17)*1.35)
 local knock=load*clip(t.knock or 0)
 local mixture=m.efi and m.efi.lambda or (t.lambda or .87)+thin099(m)
 -- Stoichiometric cruise is normal. Blend into power enrichment as
 -- throttle rises, retaining the original full-load threshold.
 local powerLoad=clip((throttle-.38)/.47)
 local lean=load*clip((mixture-(1.06-.09*powerLoad))*3.6)
 local rich=math.max(load*clip((.75-mixture)*4),clip((.8-(t.idleLambda or .96))*4)*(1-load))
 local thrash=clip((rpm-4800)/1400)
 local surge=m.stab096 or 0
 if not e.stgLimiter190 and rpm>(t.limit or 6500) and e.ignitionCutTime<=0 then e:cutIgnition(.064) end
 if surge>.36 and e.ignitionCutTime<=0 then
  local dose=t.pump or 1
  -- One stab gets one shot of fuel. A dead pump leaves a clear flat spot.
  if dose<.8 or dose>1.38 then m.shot096=.6 end
  if dose<.8 then e:cutIgnition(.12*(1-dose)+.18*math.max(0,.5-dose))
  elseif dose>1.38 then e:cutIgnition(.065*(dose-1)) end
 end
 -- Poor vacuum advance curves produce a light-load stumble, not a
 -- second torque penalty at wide-open throttle.
 local cruise=rpm>1200 and clip(1-math.abs(throttle-.28)*3.7) or 0
 local trim=math.min(.07,.0007*((t.vacuum or 10)-10)^2)*cruise
 m.surge=(m.surge or 0)+dt*trim
 if m.surge>.04 and e.ignitionCutTime<=0 then
  e:cutIgnition(.04)
  m.surge=0
 elseif cruise==0 then m.surge=0 end
 local impact=math.max(knock,lean)
 local gasket=loss(math.max(a[78],a[79]))
 local rings=worst(a,0)
 local link=m.bridge170
 m.oil=math.max(0,m.oil-math.max(0,dt*rings*(.0009+.007*speed)-(link and link.ringLoss or 0)))
 m.coolant=math.max(0,m.coolant-math.max(0,dt*gasket*(.06+.59*speed)-(link and link.headLoss or 0)))
 local age=dt*(.00032+speed*speed*.0045+load*.0011)
 -- A light idle and a hard pull at the same low gallery pressure do
 -- different damage. Oil-film loss and combustion heat act on loaded
 -- hardware. Preserve warning time before the first lasting damage.
 local duty=.36+.36*speed+.52*load
 local starve=m.exposed>2.5 and pressure*duty or 0
 local hot=m.exposed>2.5 and heat*(.68+.38*load) or 0
 -- A moment of enrichment is harmless. Extended rich running leaves
 -- deposits and, more slowly, washes lubricant off the cylinder wall.
 -- Correct mixture clears excess fuel, never already damaged parts.
 m.wet092=math.min(8,math.max(0,(m.wet092 or 0)+dt*(rich>.07 and rich or -1)))
 local deposits=rich*clip((m.wet092-2)/4)
 local wash=deposits*(.018+.066*load)*(.55+.45*speed)
 m.ping=(m.ping or 0)+dt*(impact>.09 and 1 or -1)
 m.ping=math.max(0,math.min(m.ping,5))
 local abuse=m.ping>2 and impact or 0
 -- What did the harm, in wear points, for the three failures a teardown can
 -- tell apart. The project files each against the parts it reached.
 local how=m.how097 or {0,0,0,0};m.how097=how
 how[1]=how[1]+lab.wear*dt*starve*3
 how[2]=how[2]+lab.wear*(lean>=knock and dt*abuse*1.1 or 0)
 how[3]=how[3]+lab.wear*dt*hot*2.4
 if stgSmoke and stgSmoke.stress then stgSmoke.stress(m,dt,rpm,oilC,load,rich,starve,hot,abuse) end
 for i=1,8 do
  local k=.85+(i*7%9)*.04
  wear(a,i,k*(age+dt*(abuse*.43+hot*.4+wash)))
  wear(a,8+i,k*(age*.55+dt*abuse*1.1))
  wear(a,16+i,k*(age*.5+dt*starve*.36))
  wear(a,24+i,k*(age+dt*(starve*3+abuse*.22+thrash*.012)))
  wear(a,32+i,age*.43*k)
  wear(a,40+i,k*(age*.66+dt*(hot*.4+(m.ping>2 and lean or 0)*(.07+.06*speed))))
  wear(a,48+i,k*(age*.88+dt*thrash*.025))
  wear(a,56+i,k*(age*1.3+dt*(deposits*.31+loss(a[i])*.07)))
  wear(a,64+i,k*(age+dt*starve*.76))
 end
 wear(a,73,age+dt*starve*.75)
 wear(a,74,age*.93+dt*thrash*.005)
 wear(a,75,age+dt*starve*2)
 wear(a,76,age*.42+dt*starve*1.1)
 wear(a,77,age*.54+dt*starve*.08)
 for i=78,79 do wear(a,i,age*.41+dt*(hot*2.4+abuse*.17)) end
 local bearing=math.max(worst(a,24),loss(a[75]),loss(a[76]),clip((m.wear-35)/65))
 local float=worst(a,48)*clip((rpm-4100)/1300)
 local weak=math.max(worst(a,56)*.64,float,lean*.45,knock*.38,rich*.33)
 m.miss=(m.miss or 0)+dt*weak
 if m.miss>.47 then
  m.miss=0
  if e.ignitionCutTime<=0 then e:cutIgnition(.015+.034*weak) end
 end
 -- Paired metallic impacts sampled on a four-stroke firing interval.
 m.audio=math.max(0,(m.audio or 0)-dt)
 if m.audio==0 then
  local id,volume=0,.14
  local function choose(n,w) if w>volume then id,volume=n,w end end
  choose(1,math.max(bearing,pressure*.6)*(.75+.25*load))
  choose(2,math.max(worst(a,64),loss(a[73])*.68))
  -- A lean pull rattles before it hurts anything. Damage waits until two seconds.
  choose(3,math.max(knock,(m.ping or 0)>.4 and lean*.8 or 0))
  choose(4,worst(a,8)*clip((100-oilC)/45))
  choose(5,gasket*.52)
  choose(6,loss(a[74])*.8)
  if id~=0 then
    m.clip=id;m.volume=math.ceil(volume*49)
    m.pitch=math.floor(math.max(60,math.min(185,rpm/10)))
    m.audio=24/m.pitch
  end
 end
end
-- The engine device still owns the starter, combustion and thermals.
-- Scale available starter torque and model additional restrictions only.
local starter,baseline,applied
local function starterPower(e,factor)
 if starter and starter.starterTorque==applied then starter.starterTorque=baseline end
 starter,baseline,applied=nil,nil,nil
 if factor<1 and type(e.starterTorque)=="number" then
  starter,baseline=e,e.starterTorque
  applied=baseline*factor;e.starterTorque=applied
 end
end
local function configure(m,config)
 if not config then m.support=nil;m.empty140=true;return end
 local p={}
 for x in config:gmatch("[^,]+") do p[#p+1]=tonumber(x) end
 if #p~=18 and #p~=21 and #p~=24 and #p~=26 then m.support=nil;return end
 local s=m.support
 if not s or s.rev~=p[1] then
  -- Moving cables and adjusting the regulator must not refill a dry carb.
  s={rev=p[1],charge=p[2]/100,volts=0,psi=0,bowl=s and s.bowl or 1,
     prime=s and s.prime,miss=0,wait=0,cue=0,pitch=100}
  m.support=s
 end
 if p[20]==0 or m.empty140 then s.bowl=0;s.prime=true end
 m.empty140=nil
 s.config=p
end
local function report(m)
 local s=m.support
 if not s then return "" end
 local packet=string.format("%d,%d,%d,%d,%d,%d",s.rev,math.floor(s.charge*100+.5),math.floor(s.volts*100+.5),math.floor(s.psi*100+.5),s.cue,s.pitch)
 if s.unwired091~=nil then packet=packet..(s.unwired091 and ",1" or ",0") end
 s.cue=0
 return packet
end
-- Beam's stock starter audio is triggered on key-down even if torque is zero.
-- Quiet both sources only for an open circuit or a charge below cranking level.
local function muteStarter(e)
 local a=e.engineMiscSounds
 if not (a and obj and obj.cutSFX) then return end
 if a.starterSoundEngine then obj:cutSFX(a.starterSoundEngine) end
 if a.starterSoundExhaust then obj:cutSFX(a.starterSoundExhaust) end
end
-- The factory ammeter never moved. Give it the fuel gauge's sweep, centred at
-- rest. It swings right while the battery takes a charge and left as it drains.
local dash096
local function ammeter(s,flow,dt)
 local all=v and v.data and v.data.props
 if all and dash096~=all then
  dash096=all
  local needle,sweep
  for _,p in pairs(all) do
   if type(p)=="table" and p.mesh=="barstow_needle_amps" then needle=p
   elseif type(p)=="table" and p.mesh=="barstow_needle_fuel" then sweep=p.rotation and p.rotation.y end
  end
  if needle and needle.rotation and sweep then needle.rotation.y=sweep;needle.min,needle.max=-.5,.5 end
 end
 s.amps096=(s.amps096 or 0)+(math.max(-.46,math.min(.46,flow))-(s.amps096 or 0))*clip(dt*5)
 electrics.values.amps=s.amps096
end
local drive091
local function support(m,e,dt,rpm,running,temp)
 local s=m.support
 if not s then
  if m.empty140 and fault<0 and m.offCar140 then
   starterPower(e,0)
   if (e.starterEngagedCoef or 0)>0 then muteStarter(e) end
  end
  return 0
 end
 local p=s.config
 local on=(electrics.values.ignitionLevel or 0)>=2
 local cranking=(e.starterEngagedCoef or 0)>0
 local connected=p[3]>0
 local contact=p[21] or 1 -- Legacy packets predate the clamp resistance field.
 local wired=connected and contact~=0
 local spin=wired and s.charge>=12 and (.36+.64*clip((s.charge-12)/16)) or 0
 -- Crust between post and clamp starves the starter while the battery holds up.
 local carry=wired and contact<1 and contact or 1
 local sag=2+1.85*(1-spin)
 if carry<1 then spin=carry<.1 and 0 or spin*carry;sag=sag*(.15+.85*carry) end
 -- A grossly advanced distributor loads the starter on each compression pulse.
 local timing=m.efi and 10 or (p[19] or 10)
 local advanced=clip((timing-19)/10)
 local late=clip((1-timing)/10)
 local bad=math.max(advanced,late,tooth*.63)
 if cranking then
  s.crank=(s.crank or 0)+dt
  if spin==0 then muteStarter(e) end
 else s.crank=nil;s.spit=nil end
 local kick=s.crank and advanced>0 and s.crank%.32<.09 and .48*advanced or 0
 local loaded=m.fire and fire270.spin(m.fire,dt,rpm,cranking,spin) or spin
 starterPower(e,loaded*(1-kick))
 local outer,inner,slip=1,1,false
 local lights=(electrics.values.lights_state or 0)>0
 if p[25] then
  drive091=drive091 or require("stgDrives091")
  s.spin091=(s.spin091 or 0)+dt
  outer,inner,slip=drive091.ratios(p[25],p[26],rpm,clip((100-s.charge)/50+(lights and .65 or 0)+clip(electrics.values.throttle_input or 0)*.5),s.spin091)
 end
 s.labOuter,s.labInner=outer,inner
 -- Native prop channel follows the same shaft as the water pump.
 -- Retain a short coast through intermittent contact and starter release.
 local driven=p[8]~=0 and p[18]==1 and p[9]~=0
 local target=driven and rpm*inner*(p[8]==2 and .69 or 1) or 0
 s.blades091=target+((s.blades091 or 0)-target)*math.exp(-math.min(dt,.15)*14)
 electrics.values.stgFanAngle091=((electrics.values.stgFanAngle091 or 0)+s.blades091*6*dt)%360
 local generating=running and rpm*outer>(p[9]==2 and 825 or 575)
 -- An open B+ cable separates terminal voltage from charging current.
 -- Report this bit only for drives subject to intermittent slip.
 s.unwired091=nil
 if p[4]==0 and p[25] then s.unwired091=generating end
 local charging=connected and p[4]>0 and generating
 local blower=p[7]>0 and temp+m.heat>94 and on and connected and s.charge>2
 local tank=m.fire and energyStorage and energyStorage.getStorage and energyStorage.getStorage("mainTank")
 local dry=tank and tank.remainingVolume and tank.remainingVolume<=0
 local boost=(p[11]>0 or m.efi~=nil) and on and connected and s.charge>2 and not dry
 local current=(cranking and spin>0 and .54*(1+spin-loaded) or 0)+(on and .036 or 0)+(lights and .042 or 0)+(blower and .095 or 0)+(boost and .04 or 0)
 -- Compressed shop time. A high-reserve battery drains and recharges more slowly.
 if connected then s.charge=100*clip((s.charge+dt*((charging and .43 or 0)-current*lab.drain)/(p[3]==2 and 1.46 or 1))/100) end
 ammeter(s,not connected and 0 or charging and .05+(100-s.charge)*.012 or -current*3,dt)
 s.volts=connected and (charging and 14.2 or 11.6+s.charge*.011-(cranking and wired and sag or 0)) or 0
 if s.charge<=0 then s.volts=0 end
 local throttle=clip(electrics.values.throttle_input or 0)
 local load=clip(rpm/5600)
 local demand=load*throttle*(p[15]==1 and 1.08 or .72)*(p[16]/3.51)*(1+.035*(cam-1))
 if m.speed and m.speed.blower then demand=demand*(1+m.speed.blower.psi*.058) end
 if m.speed and m.speed.hp>0 then demand=demand+m.speed.hp/395 end
 local capacity=(p[10]==2 and 1.43 or 1.02)+(boost and .52 or 0)
 capacity=capacity*(p[12]==2 and 1.15 or 1)*clip(1-p[13]/100)
 local feed=not dry and p[20]~=0 and p[10]>0 and p[13]<=85 and (rpm>15 or boost)
 s.psi=feed and math.max(0,p[14]-math.max(0,demand-capacity)*11) or 0
 -- Float bowls absorb transient demand. Sustained starvation stumbles.
 if dry or m.fire and m.fire.open or not m.efi and (p[10]==0 or p[13]>85 or p[20]==0) then
  s.bowl=0;s.prime=true
 elseif feed then
  local delivery=m.fire and not boost and clip(rpm/245) or 1
  s.bowl=clip(s.bowl+dt*math.min(.6*delivery,(capacity-demand)*1.6))
 end
 local starvation=clip((.4-s.bowl)/.4)+clip((3.9-p[14])*.85)*demand
 local flood=clip((p[14]-7)/2)*(1-.6*throttle)
 local weak=math.max(starvation,flood)
 local noFuel=p[10]==0 or p[13]>85 or p[20]==0
 -- A newly installed carb needs roughly 1.25 s on a healthy mechanical pump.
 -- Electric assist can fill with key on. Short crank attempts accumulate.
 if s.bowl>=.75 or m.efi then s.prime=nil end
 if m.efi then
  local ecu=m.efi
  ecu.solver.step(ecu,rpm,throttle,temp>=65 and running,boost,dt,m.speed and m.speed.hp,m.speed and (m.speed.blower and m.speed.blower.psi or m.speed.turbo and m.speed.turbo.b.psi))
  s.psi=ecu.psi
  noFuel=s.psi<18
  weak=clip((math.abs(ecu.lambda-ecu.target)-.07)*4)
  if ecu.zone==2 then weak=math.max(weak,clip((math.abs(ecu.advance-42)-10)*.04)) end
 end
 local hungry=m.efi and weak or starvation
 if m.fire then
  local f=m.fire
  f.dry=dry
  noFuel=noFuel or f.open or dry
  f.noFuel=noFuel
  if dry then s.psi=0 end
  fire270.idle(f,m,tune(),rpm,throttle,timing)
  weak=math.max(weak,f.rough*.52)
  if f.blocked then noFuel=true end
 end
 if not connected or s.charge<2 or (not running and (not wired or s.charge<12)) or noFuel then
  if e.ignitionCutTime<.15 then e:cutIgnition(.25) end
 elseif s.prime or (s.crank and bad>0 and s.crank<1+bad*.45) then
  if e.ignitionCutTime<.04 then e:cutIgnition(.075) end
 elseif running and weak>.08 then
  s.miss=s.miss+dt*weak
  if s.miss>.18 and e.ignitionCutTime<=0 then e:cutIgnition(.028+.06*weak);s.miss=0 end
 end
 s.wait=math.max(0,s.wait-dt)
 if s.wait==0 and s.cue==0 then
  if cranking and wired and s.charge>=2 and spin==0 then s.cue,s.wait=1,.45
  elseif cranking and m.fire and m.fire.dead>=4 and spin>0 and not m.fire.noFuel
    and not s.prime and s.crank>.77 and not s.spit and m.fire.blocked then
   s.spit=true;s.cue,s.wait=6,.72
  elseif cranking and fault>=0 and spin>0 and not noFuel and not s.prime and bad>.42 and s.crank>.82 and not s.spit then
   s.spit=true;s.cue,s.wait=6,.7
  -- Too little fuel gasps, too much burbles. A rough idle has its own beat.
  elseif running and hungry>.2 then s.cue,s.wait=2,.39
  elseif running and not m.efi and flood>.2 then s.cue,s.wait=7,.62
  elseif running and slip then s.cue,s.wait=5,4
  elseif running and throttle>.68 and (p[15]==1 or p[17]>1) then s.cue,s.wait=4,.59
  elseif blower then s.cue,s.wait=3,.75 end
  s.pitch=s.cue==5 and math.floor(142+load*23) or math.floor(84+load*43+(p[17]-1)*3)
 end
 -- Native engine work already heats the water jacket. Only account
 -- for differences in heat rejection here, plus disconnected plumbing.
 -- The water circuit leaks faster as it comes up to temperature. A
 -- closed thermostat cuts circulation but does not itself lose coolant.
 if running and p[22] then
  m.coolant=math.max(0,m.coolant-dt*p[22]*.01*(.025+.46*clip((temp-58)/45)))
  m.oil=math.max(0,m.oil-dt*p[23]*.01*(.0007+.002*clip(rpm/5000)))
 end
 if p[5]==0 and running then m.coolant=math.max(0,m.coolant-dt*6) end
 if p[5]==0 or p[18]==0 or (p[24] or 0)%2==1 and temp>88 then return running and 1.55*2.7 or 0 end
 local t=e.thermals
 local rad=v and v.data and v.data.mainEngine
 if running and t and t.additionalCoolantEnergyPerStep and rad and rad.radiatorArea
  and rad.radiatorEffectiveness and m.coolant>=65 and not e.isDisabled then
  local info=t.debugData and t.debugData.engineThermalData
  if not info or (info.coolantMass or 0)>1.5 and (info.coolantLeakRateRadiator or 0)==0 then
   local native=rad.radiatorEffectiveness
   local open=rad.thermostatTemperature or 90
   -- An in-bay change can precede the native part refresh. Never
   -- stack an extra core on the native race radiator.
   -- Race core adds heat exchange area over the native aluminum unit.
   -- Leave fan speed, opening point, leaks and ambient delta independent.
   local core=p[5]==4 and math.max(native,22000) or p[5]==2 and math.max(native,15000) or native
   local thermostat=p[6]==2 and math.min(open,82) or open
   local air=math.abs(obj:getFrontAirflowSpeed())*.8
   local fan=(rad.radiatorFanMaxAirSpeed or 3)*clip(rpm/2500)
   local drive=p[8]==0 and 0 or (p[9]==2 and .85 or 1)
   local function transfer(speed) return math.max(.1,speed/(15+speed)) end
   local before=native*clip(temp-open)*transfer(math.max(air,fan))
   local after=core*inner*clip(temp-thermostat)*transfer(math.max(air,fan*drive*inner,blower and 6 or 0))
   local ambient=obj:getEnvTemperature()-273.15
   local watts=rad.radiatorArea*(after-before)*math.max(0,temp-ambient)
   t.additionalCoolantEnergyPerStep=t.additionalCoolantEnergyPerStep-watts*math.min(dt,.1)
  end
 end
 return running and (1-inner)*1.55*2.7 or 0
end

-- The engine zeroes nitrousOxideTorque immediately before its OWN
-- injection update, after extension updateGFX. Hook only its empty device.
-- An existing BeamNG kit retains exclusive ownership.
local bottleOwner,previous,installed,baseMass,newMass
local driver,superUpdate,superBefore
-- Follow the 353's engine node so the cab, distance and camera affect whine.
-- GE still supplies short belt cues and a fallback when FMOD is unavailable.
local voice,voiceEngine
local function soundFor(e)
 if voiceEngine~=e then
  voice,voiceEngine=nil,e
  if sounds and sounds.createSoundObj and e.engineNodeID then
   local ok,x=pcall(sounds.createSoundObj,"event:>Vehicle>Forced_Induction>Supercharger_01>supercharger","AudioDefaultLoop3D","stgRootsWhine",e.engineNodeID)
   if ok and x and x.obj and x.setVolumePitch then voice=x end
  end
 end
end
local function detach()
 if voice then voice:setVolumePitch(0,0) end
 if driver and driver.updateFixedStep==superUpdate then driver.updateFixedStep=superBefore end
 driver,superUpdate,superBefore=nil,nil,nil
 local e=bottleOwner
 if e then
  if e.nitrousOxideInjection and e.nitrousOxideInjection.updateGFX==installed then
   e.nitrousOxideInjection.updateGFX=previous
   e.nitrousOxideTorque=0
  end
  if newMass and e.inertia==newMass then e.inertia=baseMass;e.invEngInertia=1/baseMass end
 end
 bottleOwner,previous,installed,baseMass,newMass=nil,nil,nil,nil,nil
end
local function speedParts(m,e,config)
 detach()
 if not config then m.speed=nil;return end
 local a={}
 for n in config:gmatch("[^,]+") do a[#a+1]=tonumber(n) end
 if #a~=13 and #a~=25 and #a~=20 then m.speed=nil;return end
 local s=m.speed
 if not s or s.a[1]~=a[1] then
  s={lb=a[2]/10000,psi=0,drop=0,hp=0,lambda=.875,knock=0,float=0,reason=1,cue=0,abuse=0}
  m.speed=s
 end
 s.a=a;s.torque=0
 s.n120=cfg120 and require("power120").configure(s.n120,cfg120) or nil
 bottleOwner=e
 if e.inertia and e.inertia>0 and a[12]~=1 then
  baseMass=e.inertia;newMass=baseMass*a[12]
  e.inertia=newMass;e.invEngInertia=1/newMass
 end
 -- The engine resets forcedInductionCoef every fixed step, immediately
 -- before invoking this callback. Don't compete with a native compressor.
 local super=e.supercharger
 s.blower=nil
 local lastTurbo=s.turbo
 s.turbo=nil
 if (#a==20 or #a==22) and super and not super.isExisting and super.updateFixedStep and not (e.turbocharger and e.turbocharger.isExisting) then
  local solver=require("stgTurbo130")
  local cfg={unpack(a,14,22)}
  if not (cfg[1]==62 or cfg[1]==76 or cfg[1]==88) or cfg[2]<4 or cfg[2]>14 or cfg[7]<=0 then return end
  local original=super.updateFixedStep
  driver,superBefore=super,original
  local turbo=lastTurbo and lastTurbo.cfg[1]==cfg[1] and lastTurbo or {b={psi=0,ratio=1,soak=0,iat=20,rpm=0,back=0}}
  turbo.cfg, turbo.solver=cfg,solver
  s.turbo=turbo
  superUpdate=function(dt)
   original(dt)
   if e==bottleOwner and s.turbo then e.forcedInductionCoef=e.forcedInductionCoef*s.turbo.b.ratio end
  end
  super.updateFixedStep=superUpdate
 end
 if #a==25 and super and not super.isExisting and super.updateFixedStep and not (e.turbocharger and e.turbocharger.isExisting) then
  local solver=require("stgRoots600")
  soundFor(e)
  driver=super
  local original=super.updateFixedStep
  superBefore=original
  s.solver=solver
  -- Settings that change bring their own belt, fresh or worn or none at all.
  s.belt=math.max(s.beltIn==a[23] and s.belt or 0,a[23])
  s.beltIn=a[23]
  s.soak=s.soak or 0
  s.blower={psi=0,ratio=1}
  superUpdate=function(dt)
   original(dt)
   if e==bottleOwner and s.blower then e.forcedInductionCoef=e.forcedInductionCoef*s.blower.ratio end
  end
  super.updateFixedStep=superUpdate
 end
 local n=e.nitrousOxideInjection
 s.native=not n or n.isExisting==true or not n.updateGFX
 -- 0.17.0: hook whenever the kit is plumbed so the cabin panel can arm
 -- without a full resend. Torque is only applied while spraying.
 if s.native or a[5]==0 then return end
 previous=n.updateGFX
 local original=previous
 installed=function(dt)
  original(dt)
  if s.torque>0 and e==bottleOwner then
   e.nitrousOxideTorque=s.torque
   e.engineVolumeCoef=(e.engineVolumeCoef or 1)*1.095
  end
 end
 n.updateGFX=installed
end
function M.spray(on)
 local s=meter and meter.speed
 if s then s.held=on==true and s.a[3]>=1;s.timeout=15 end
end
-- 0.17.0 cabin panel. 0 off, 1 armed for the button, 2 armed for automatic
-- wide-open throttle. The run state and every activation limit stay as they are.
function M.cabin170(x)
 local s=meter and meter.speed
 if not s or (x~=0 and x~=1 and x~=2) then return end
 s.a[3]=x
 if x==0 then s.held=false end
end
local function speedReport(m)
 local s=m.speed
 if not s then return "" end
 local fields={s.a[1],math.floor(s.lb*10000+.5),math.floor(s.psi+.5),math.floor(s.hp+.5),
  math.floor(s.lambda*1000+.5),math.floor(s.knock*1000+.5),math.floor(s.float*1000+.5),s.reason,s.cue}
 if s.turbo then
  local b=s.turbo.b
  fields[10]=math.floor(b.psi*100+.5);fields[11]=math.floor((b.iat*1.8+32)*10+.5)
  fields[12]=math.floor(b.rpm+.5);fields[13]=math.floor(b.back*100+.5)
  fields[14],fields[15]=s.turbo.cfg[1],s.turbo.cfg[2]
 end
 local b=s.blower
 if b then
  fields[10]=math.floor(b.psi*100+.5);fields[11]=math.floor((b.iat*1.8+32)*10+.5)
  fields[12]=math.floor(s.belt*1000+.5);fields[13]=math.floor(b.rpm+.5)
  fields[14]=math.floor(b.shaftHP*10+.5);fields[15]=math.floor(b.slip*1000+.5)
  fields[16]=s.blowerCue or 0;s.blowerCue=0
 end
 s.cue=0
 return string.format(",%q",table.concat(fields,","))
end
local function speed(m,e,dt,rpm,running,coolC)
 local s=m.speed
 if not s then return end
 local a,h,t=s.a,m.damage,tune()
 local throttle=clip(electrics.values.throttle_input or 0)
 if s.held then s.timeout=s.timeout-dt;if s.timeout<=0 then s.held=false end end
 local feed=m.support and m.support.psi or 5.5
 -- EFI wet kit includes a separate low-pressure takeoff.
 if m.efi then feed=5.5*math.min(1,(m.efi.differential or feed)/50) end
 local n12=s.n120
 s.psi=a[4]==1 and ((n12 and n12.psi or 900)-s.drop)*clip(s.lb/1.25) or 0
 local ok=running and rpm>=3000 and rpm<(t.limit or 6000)-125 and (electrics.values.ignitionLevel or 2)>=2
 s.reason=a[3]==0 and 1 or s.native and 10 or a[4]==0 and 2 or a[5]==0 and 3 or s.lb<=.001 and 4
  or not (s.held or a[3]==2) and 9 or a[3]==2 and not s.held and throttle<.91 and 9 or throttle<.91 and 5 or not ok and 6 or feed<3.7 and 7 or 8
 -- Do not spray against a locked transmission or spool up the
 -- progressive timer before the car is released.
 local brake=electrics.values.transbrake
 if s.reason==8 and (brake==true or brake==1 or stgRace120 and stgRace120.staged and stgRace120.staged()) then s.reason=15 end
 local gateN,gateF=1,1
 if n12 then gateN,gateF,s.reason=require("power120").nitrous(n12,s,dt,rpm,throttle,math.max(m.heat,coolC-96)) end
 local active=s.reason==8
 -- Panel lamp for a dash light: 0 off, 1 armed, 2 spraying.
 electrics.values.stg170n2o=a[3]==0 and 0 or active and 2 or 1
 local flow=active and a[6]*math.sqrt(s.psi/900)*gateN or 0
 local fuel=active and a[7]*math.sqrt(feed/5.5)*gateF or 0
 local mismatch=(flow-fuel)/100
 local under=math.max(0,flow*.04-a[8])
 s.lambda=math.max(.5,(m.efi and m.efi.lambda or (t.lambda or .875)+thin099(m))+.22*mismatch)
 local enrichment=clip((throttle-.38)/.47)
 local thin=math.max(0,s.lambda-(1.06-.12*enrichment))*4+under*.16
 s.knock=clip((t.knock or 0)+thin)*throttle
 local boostRisk=0
 if s.turbo then
  local tc=s.turbo
  local pedal=running and e.electricsThrottleName~="shadetreeDisconnected" and throttle or 0
  -- Limit the gate before the spool calculation. Keep the controller's
  -- maximum intact for later gears and the live configuration report.
  local cap=stgChassis and stgChassis.boostLimit and stgChassis.boostLimit(electrics.values.gearIndex)
  local b=tc.solver.solve(tc.cfg,rpm,pedal,tc.b,s.lambda,dt,cap)
  tc.b=b
  s.knock=math.max(s.knock,b.knock)
  boostRisk=clip((b.psi-5)/10)*b.load
 end
 if s.blower then
  local pedal=running and e.electricsThrottleName~="shadetreeDisconnected" and throttle or 0
  local b=s.solver.solve(a,rpm,pedal,feed,s.lambda,s.belt,s.soak)
  s.blower=b
  if voice then
   local level=running and s.belt<100 and (.015*b.psi+.000019*b.rpm) or 0
   voice:setVolumePitch(level,.000075*b.rpm)
  end
  s.lambda=b.lambda;s.knock=math.max(s.knock,b.knock)
  s.soak=math.max(0,math.min(43,s.soak+dt*(b.psi*.145-s.soak*.052)))
  s.whine=math.max(0,(s.whine or 0)-dt)
  if running and s.belt<100 then
   s.belt=math.min(100,s.belt+dt*b.beltRate)
   if s.belt>=100 then s.blowerCue=3
   elseif s.whine==0 and (s.blowerCue or 0)==0 then s.blowerCue=b.slip>.18 and 2 or voice and 0 or 1;s.whine=.55/(.52+1.18*clip(b.rpm/4900)) end
   boostRisk=clip((b.psi-6)/9)*b.load
   if h and boostRisk>0 then
    local shock=dt*boostRisk^2*(.13+.87*s.knock)
    wear(h,75,shock*(a[25]==1 and .32 or 1.41))
    wear(h,76,shock*(a[25]==1 and .2 or 1.05))
    wear(h,78,shock*1.43);wear(h,79,shock*1.78)
   end
  end
 end
 s.float=running and clip((rpm-a[9])/640) or 0
 s.hp=flow*math.max(.12,1-.49*math.abs(mismatch)-.019*math.max(0,a[8]-flow*.04)-.35*s.knock-.6*s.float)
 s.torque=s.hp*7120.91/math.max(rpm,3000)
 s.lb=math.max(0,s.lb-dt*flow*.001)
 s.drop=math.max(0,math.min(260,s.drop+dt*(flow*.16-s.drop*.069)))
 s.sound=math.max(0,(s.sound or 0)-dt)
 if active and s.sound==0 then s.cue=1;s.sound=.55 end
 if not running or not h then return end
 local accel=m.stab096 or 0
 if not m.efi and a[13]==1 and accel>.44 and rpm<2350 and (t.pump or 1)<1.12 and e.ignitionCutTime<=0 then e:cutIgnition(.063);m.shot096=.6 end
 local rod=clip((rpm-a[10])/650)
 local strain=(flow/150+boostRisk)*(a[11]==1 and .14 or .69)
 -- Combined cylinder load makes sustained lean/hot passes harder on rings,
 -- bearings and head gaskets. The existing exposure timer gives time to lift.
 local thermal=clip((coolC-108)/20)
 local lean=clip((s.lambda-.93)*6)*throttle
 local overload=clip(boostRisk+flow/150)
 local detonation=clip(s.knock+strain*.34+overload*(lean*.34+thermal*.28))
 local abuse=math.max(rod,detonation,s.float)
 s.abuse=math.max(0,math.min(4,s.abuse+dt*(abuse>.13 and 1 or -2)))
 -- Charge to the mixture only what the mixture did, not spark knock or boost.
 local fromLean=thin>(t.knock or 0) and clip(thin)*throttle>=detonation*.5
 -- An engine breathing on its own takes several hard pulls to burn a crown,
 -- lean or knocking. Boost or nitrous on top still does it in seconds.
 local pace=overload<=0 and .25 or 1
 if s.abuse>1.4 and m.how097 and fromLean then
  m.how097[4]=m.how097[4]+lab.wear*pace*dt*detonation^2*(a[11]==1 and 1.3 or 4.7)
 end
 local crack,steam=0,math.max(loss(h[78]),loss(h[79]))
 for i=1,8 do
  if s.abuse>1.4 then
   local k=dt*(i==7 and 1.7 or i==5 and 1.25 or .81)
   wear(h,8+i,pace*k*detonation^2*(a[11]==1 and 1.3 or 4.7))
   wear(h,i,pace*k*detonation^2*1.25)
   wear(h,24+i,k*(rod^2*4.8+strain*.25))
   wear(h,48+i,k*s.float^2*1.86)
   wear(h,40+i,k*s.float^2*.72)
  end
  if h[i+8]>=85 then crack=crack+1 end
 end
 if s.abuse>1.4 then
  wear(h,78,pace*dt*detonation^2*1.3)
  wear(h,79,pace*dt*detonation^2*2.16)
 end
 local smoke=math.max(worst(h,0),crack*.43)
 m.oil=math.max(0,m.oil-dt*.003*crack)
 s.smoke=(s.smoke or 0)+dt*math.max(smoke,steam)
 if s.smoke>.13 and not (stgSmoke and stgSmoke.active and stgSmoke.active()) then
  s.smoke=0
  for _,n in pairs(e.thermals and e.thermals.exhaustEndNodes or {}) do
   if type(n)=="table" and n.finish and n.start and obj.addParticleByNodesRelative then
    obj:addParticleByNodesRelative(n.finish,n.start,-4,steam>smoke and 34 or 44,0,1)
   end
  end
 end
 s.miss=(s.miss or 0)+dt*math.max(s.float,crack*.15,s.knock*.14)
 if s.miss>.119 and e.ignitionCutTime<=0 then e:cutIgnition(.021+.058*s.float);s.miss=0 end
 -- 1.9.4: heard from the first light rattle, well before it wears anything, and
 -- louder and quicker the harder it pings.
 if s.knock>.06 and s.sound<.23 and s.cue==0 then
  m.clip=3;m.volume=math.floor(16+58*math.min(.5,s.knock));m.pitch=114;s.sound=.62-.4*math.min(.6,s.knock)
 end
end
local function efiReport(m)
 local s=m.efi
 if not s or not s.zone then return "" end
 local fields={s.a[1],s.rpm,s.psi,s.duty,s.lambda,s.target,s.zone,s.advance,s.learning and 1 or 0,unpack(s.trims)}
 for i,x in ipairs(fields) do fields[i]=string.format("%.3f",x) end
 return (m.speed and "" or ",nil")..string.format(",%q",table.concat(fields,","))
end
local load052
-- Share of the pickup sucking air, from the oil slosh model.
local pickup=0
function M.pickup096(s) pickup=type(s)=="number" and clip(s) or 0 end
-- The Barstow's own dash has an Oil dial (L to H) and a Temp dial. The native
-- props read oiltemp and watertemp after this hook, so the Oil needle can show
-- pressure like the real gauge and Temp includes heat from a dry jacket.
local function dash(m)
 local x=electrics.values
 if not m.dash096 then return end
 x.oiltemp=30+90*clip(m.dash096.psi/80)
 x.watertemp=m.dash096.cool
 m.shown096={oiltemp=x.oiltemp,watertemp=x.watertemp}
 x.oil=m.dash096.psi<6 and (x.ignitionLevel or 2)>=2 and 1 or 0
end
-- The needle value must never come back in as a temperature.
local function native(m,key)
 local n=electrics.values[key]
 m.native096=m.native096 or {}
 if not m.shown096 or n~=m.shown096[key] then m.native096[key]=n end
 return m.native096[key]
end
local fluid170
local function sample(e,dt)
  local m=meter
  local rpm=math.max(0,e.outputAV1*9.549296586)
  -- A spinning starter can reach 450 rpm without a single combustion event.
  local running=rpm>=450 and (e.starterEngagedCoef or 0)<=0 and fault>=0 and m.wear<100
  if m.fire and (m.fire.blocked or (electrics.values.ignitionLevel or 2)<2) then running=false end
  local t=e.thermals or {}
  local link=fluid170 and fluid170.begin(m,t,dt)
  local nativeOil=t.oilTemperature or native(m,"oiltemp") or 85
  local nativeCool=t.coolantTemperature or native(m,"watertemp") or 86
  local load=clip(rpm/5500)
  -- Missing crank seal (risk bit 2) seeps slowly at consequences1000's rate.
  -- GE restores its own seep while running, so this is the only drain.
  if running and m.flags%4>=2 then m.oil=math.max(0,m.oil-dt*M.seep(rpm)) end
  local supply=(m.flags%2==1 and 0 or clip((m.oil-.7)/2.35))*(1-.85*pickup)
  -- Bits above 16 are eighths of the oil a loose pump or pickup never delivers.
  supply=supply*(1-.9*math.min(7,math.floor(m.flags/16))/8)
  if link then supply=math.min(supply,1-link.starve) end
  local excess=support(m,e,dt,rpm,running,nativeCool)
  -- Spin-down or a driven crank on a closed circuit is not first fire.
  if m.fire and (m.fire.noFuel or m.support.prime or m.support.charge<2 or m.support.config[3]==0) then running=false end
  local flow=clip(m.coolant/65)
  local prevHot=m.hotOil
  local heating=running and (.38+1.9*load) or 0
  m.heat=math.min(110,math.max(0,m.heat+dt*(heating*(1-flow)+excess-.02*lab.cool*m.heat)))
  m.hotOil=math.min(110,math.max(0,m.hotOil+dt*(heating*(1-supply)-.014*m.hotOil)))
  local oilC=nativeOil+m.hotOil+.47*m.heat
  local coolC=nativeCool+m.heat
  if link and link.r and t.coolantTemperature and t.oilTemperature then
    -- The native solver owns heat capacity, radiator efficiency and cooling.
    -- Feed only excess heat from the workshop's belt, pump and pickup faults.
    -- Never add the entire accumulated temperature again on the next frame.
    local added=dt*(math.max(0,excess)-.02*(lab.cool-1)*math.max(0,nativeCool-85))
    local friction=math.max(0,m.hotOil-prevHot)*.65
    t.coolantTemperature=math.min(180,nativeCool+added)
    t.oilTemperature=nativeOil+friction
    oilC,coolC=t.oilTemperature,t.coolantTemperature
    link.ot,link.ct=oilC,coolC
  end
  local viscosity=math.max(.33,math.min(2.25,1+(88-oilC)*.015))
  local psi=math.min(68,(20+.013*rpm)*viscosity)*clip(rpm/650)*supply*(1-.007*m.wear)
  if m.damage then
    local h=m.damage
    -- Replacing shells alone cannot seal a heavily worn crank journal.
    -- The larger clearance shows most clearly with warm, thin oil.
    local journal=.8*loss(h[76])*(.5+.5*clip((oilC-35)/55))
    local thin=math.floor((m.support and m.support.config and m.support.config[24] or 0)/2)/10
    psi=psi*(1-.25*thin)*(1-.87*loss(h[77]))*(1-.70*math.max(loss(h[75]),worst(h,24),journal))
  end
  -- Damage reads the true pressure. The gauge climbs toward it after a start.
  local starvation=clip((13-psi)/13)
  if stgStart155==nil and extensions and not m.start155 then m.start155={};pcall(extensions.load,"stgStart155") end
  if stgStart155 then
    m.start155=m.start155 or {}
    psi=stgStart155.prime(m.start155,dt,rpm,psi,oilC,running)
    local cut=stgStart155.cold(m.start155,dt,rpm,oilC,running,electrics.values.throttle)
    if cut>0 and starvation>.3 and (e.ignitionCutTime or 0)<=0 then e:cutIgnition(cut) end
  end
  if m.fire then
    local throttle=electrics.values.throttle_input or electrics.values.throttle or 0
    fire270.bed(m.fire,m,dt,rpm,running)
  end
  -- Oil whipped up with coolant makes a poor film. Slow, but it adds up.
  local milk=m.support and m.support.config and math.floor((m.support.config[24] or 0)/2)/10 or 0
  local overheat=clip(math.max((coolC-115)/23,(oilC-140)/25))
  local shaking=m.flags%8>=4 and clip((rpm-2400)/2600) or 0
  local stress=m.flags%16>=8 and clip((rpm-5300)/1100) or 0
  local severity=math.max(starvation,overheat,shaking*.68,stress*.55,running and milk*.06 or 0)
  if running and severity>0 then
    m.exposed=m.exposed+dt*severity
    if m.exposed>2.5 then
      -- Heat takes the head gaskets first. The lower end follows if you keep going.
      local lower=math.max(starvation,overheat*.3,shaking*.68,stress*.55,milk*.06)
      m.wear=math.min(100,m.wear+dt*lab.wear*lower*(1.35+9*load*load))
    end
  else
    m.exposed=math.max(0,m.exposed-2*dt)
  end
  m.stab096=stab(m,dt)
  service(m,e,dt,rpm,oilC,starvation,overheat,running)
  speed(m,e,dt,rpm,running,coolC)
  if running and m.damage and m.rating and e.combustionTorque then
    load052=load052 or require("stgLoad052")
    load052.step(m,e,dt*lab.wear,rpm,overheat,starvation)
  else m.load052=nil end
  if link then fluid170.finish(m,link,dt,running and starvation or 0,overheat) end
  m.dash096={psi=psi,cool=coolC}
  m.elapsed=m.elapsed+dt
  if m.elapsed>=.125 then
    m.elapsed=m.elapsed%.125
    obj:queueGameEngineLua(string.format("if shadetree_workshop and shadetree_workshop.vitals then shadetree_workshop.vitals(%d,%d,%.1f,%.1f,%.1f,%.1f,%.4f,%.2f,%.3f,%q%s) end;if shadetree_workshop and shadetree_workshop.signal806 then shadetree_workshop.signal806(%d,%.3f,%d,%d,%.6f,%.6f,%.6f,%.6f,%.6f) end",
      obj:getID(),m.serial,rpm,psi,oilC*1.8+32,coolC*1.8+32,m.oil,m.coolant,m.wear,packet(m,psi,rpm),((m.support or m.speed) and string.format(",%q",report(m)) or "")..speedReport(m)..efiReport(m),obj:getID(),electrics.values.throttle or electrics.values.throttle_input or 0,m.serial,m.rev or 0,m.dose056 or 0,unpack(m.how097 or {0,0,0,0}))..(link and fluid170.command(m,link,obj:getID()) or ""))
    if M.watch151 then
     local sp=m.support or {}
     local torque=e.combustionTorque or 0
     local mix=m.efi and m.efi.lambda or tune().lambda
     local v=electrics.values
     local g=powertrain.getDevice("gearbox")
     local a={obj:getID(),m.serial,torque,mix or -1,sp.labOuter or -1,sp.labInner or -1,v.wheelspeed or 0,g and g.gearRatio or 0,v.throttle or 0}
     for i,n in ipairs(a) do if type(n)~="number" or n~=n or math.abs(n)>1e8 then a[i]=0 end end
     obj:queueGameEngineLua("if shadetree_dev151 then shadetree_dev151.sample("..table.concat(a,",")..") end")
    end
    m.dose056=nil;m.how097=nil
  end
  -- Native combustion stutter gives an audible cue before shutdown.
  local warning=math.max(severity,clip((m.wear-42)/55))
  if running and warning>.12 and m.exposed>.6 or running and m.wear>48 then
    m.pulse=m.pulse-dt
    if m.pulse<=0 then
      if e.ignitionCutTime<=0 then e:cutIgnition(.018+.05*warning) end
      m.pulse=1.5-warning*.72-.42*m.wear/100
    end
  end
  return m.wear>=100
end
-- Lift on both sides of the front hem, with equal reaction on the core support.
-- The two factory latch nodes are coincident when shut and can detach without lifting.
local lift1000,lower230=0,0
function M.popHood1000() lower230=0;lift1000=.92 end
function M.closeHood230() lift1000=0;lower230=2.6 end
local function lowerHood230(dt)
 local function finish(msg)
  lower230=0
  if gui and gui.message then gui.message(msg,3,"stgHood") end
 end
 local map=beamstate and beamstate.nodeNameMap
 if not map or not map.h6 or not map.h8 or not map.h6l or not map.h6r or not map.ra3l or not map.ra3r then return finish("Hood unavailable") end
 local gap=(obj:getNodePosition(map.h6)-obj:getNodePosition(map.h8)):length()
 local attached=true
 for _,name in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
  local c=controller.getControllerSafe(name)
  local state=c and c.getGroupState and c.getGroupState()
  if not state or state=="broken" then return finish("Check damaged hood latch") end
  if state~="attached" then
   attached=false
   if gap<.14 and c.tryAttachGroupImpulse and state=="detached" then c.tryAttachGroupImpulse() end
  end
 end
 if attached and gap<.12 then return finish("Hood latched") end
 lower230=lower230-dt
 if lower230<=0 then return finish("Hood not latched. Check for obstructions.") end
 -- Pull evenly on both corners. The native couplers perform the final catch.
 local force=gap>.38 and 82 or 46
 obj:applyForceTime(map.h6l,map.ra3l,force,math.min(.035,dt))
 obj:applyForceTime(map.h6r,map.ra3r,force,math.min(.035,dt))
end
local function assist1000(dt)
 lift1000=lift1000-dt
 local map=beamstate and beamstate.nodeNameMap
 if not map or not map.h6 or not map.h8 or not map.ra3r or not map.ra3l or not map.h6l or not map.h6r then lift1000=0;return end
 local gap=(obj:getNodePosition(map.h6)-obj:getNodePosition(map.h8)):length()
 if gap>.68 then lift1000=0;return end
 if lift1000>.77 then return end
 for _,name in ipairs({"hoodLatchCoupler","hoodCatchCoupler"}) do
  local c=controller.getControllerSafe(name)
  if not c or not c.getGroupState then lift1000=0;return end
  local state=c.getGroupState()
  if state=="attached" then c.detachGroup();return end
  if state=="broken" then lift1000=0;return end
 end
 local force=gap<.16 and -77 or -48
 obj:applyForceTime(map.h6l,map.ra3l,force,math.min(.035,dt))
 obj:applyForceTime(map.h6r,map.ra3r,force,math.min(.035,dt))
end
local key119
local function update(dt)
  local motor=powertrain.getDevice("mainEngine")
  if motor and extensions then
    key119=key119 or require("stgKey119")
    key119.step(motor,dt)
  end
  if lower230>0 then lowerHood230(dt) elseif lift1000>0 then assist1000(dt) end
  if not meter and fault==0 and cam==1 and tooth==0 then return end
  local e=powertrain.getDevice("mainEngine")
  if not e then return end
  local seized=meter and sample(e,dt)
  if meter then dash(meter) end
  if fault<0 or seized then
    -- Cut combustion without disabling the starter or changing engine damage.
    if e.ignitionCutTime<.25 then e:cutIgnition(.5) end
    return
  end
  local calibration=meter and tune() or {}
  local idle=(calibration.idle or 0)+(meter and meter.fire and meter.fire.trim or 0)
  if fault==0 and cam==1 and tooth==0 and idle==0 then clearIdle(e);return end
  phase=phase+dt
  local rpm=e.outputAV1*9.549296586
  if rpm<450 or rpm>1450 or (electrics.values.throttle_input or 0)>.08 then
    clearIdle(e)
    return
  end
  -- Model a leak as low-speed hunting. Do not modify base torque or the limiter.
  if not last then before=e.idleAVOverwrite end
  -- Ignition faults use a separate irregular idle pulse. Driving loss is applied
  -- to the engine curve. BeamNG still owns combustion and the physical cylinders.
  if fault==0 then
    local beat=phase*(12.2-.65*cam)
    local wave=.72*math.sin(beat)+.19*math.sin(beat*2.14)+.09*math.sin(beat*.42)
    local pulse=calibration.lope and 196*calibration.lope^1.35 or depth[cam]
    local lift=rise[cam]+tooth*84+(pulse+tooth*96)*wave
    last=math.max(before,e.idleAV+math.max(-150,lift+idle)*.104719755)
    e.idleAVOverwrite=last
    return
  end
  if fault>=11 then
    local dead=fault-10
    local pulse=math.max(0,math.sin(phase*21.5)+.3*math.sin(phase*9.3))
    last=math.max(before,e.idleAV+(125+55*dead)*pulse*.104719755)
    e.idleAVOverwrite=last
    return
  end
  local wave=.52+.33*math.sin(phase*8.2)+.15*math.sin(phase*13.7)
  last=math.max(before,e.idleAV+(135+135*fault)*wave*.104719755)
  e.idleAVOverwrite=last
end
-- 0.8.8 high-rpm breathing. Nine GE knots from 5000 to 7000 rpm. Neutral
-- until a valid packet arrives, so nothing depends on GE or stgPerformance.
local knots
function M.physics(packet)
  knots=nil
  if type(packet)~="string" then return false end
  local t={}
  for n in packet:gmatch("[^,]+") do t[#t+1]=tonumber(n) end
  if (#t~=9 and not (#t==10 and t[10]==1)) or t[1]~=1 then return false end
  for i=1,9 do if not t[i] or t[i]<.2 or t[i]>1.6 then return false end end
  knots=t
  return true
end
function M.highAnchor() return knots and knots[10]==1 end
function M.high(x)
  if not knots or type(x)~="number" or x<=5000 then return 1 end
  local i=math.min(8,math.floor((x-5000)/250)+1)
  return knots[i]+(knots[i+1]-knots[i])*math.min(1,(x-4750-i*250)/250)
end
-- Report the complete unmodified vehicle curve once per engine, so
-- the GE dyno sweep uses the real jbeam torque rather than its estimate.
local reported
local function reportBase(e)
  if reported==e or not obj or not obj.getID or not obj.queueGameEngineLua or type(e.torqueCurve)~="table" then return end
  if stgPerformance and stgPerformance.owns and stgPerformance.owns(e) then return end
  local t={}
  for x=1000,7000,250 do
    local n=e.torqueCurve[x]
    if type(n)~="number" or n<0 then return end
    t[#t+1]=string.format("%d:%.6f",x,n)
  end
  reported=e
  obj:queueGameEngineLua(string.format("if shadetree_dyno and shadetree_dyno.vehicleBase then shadetree_dyno.vehicleBase(%q,%d) end",table.concat(t,","),obj:getID()))
end
local originalInput,owner
local function restore()
  if owner and owner.electricsThrottleName=="shadetreeDisconnected" then
    owner.electricsThrottleName=originalInput
  end
  owner,originalInput=nil,nil
end
-- A converted Barstow retains the 353 engine device. Account for the
-- fitted bottom end while keeping Beam's accumulated torque damage intact.
local rated130,base130,applied130
function M.restoreRating130(e)
 if rated130 and rated130.maxTorqueRating==applied130 then rated130.maxTorqueRating=base130 end
 rated130,base130,applied130=nil,nil,nil
end
function M.rating130(e,serial,flags,rating)
 M.restoreRating130()
 if not serial or not flags or flags%16>=4 or not e or not e.maxTorqueRating or e.maxTorqueRating<=0 then
  return
 end
  -- Calibrated for the balanced forged V8. Do not stack on uprated devices.
  rated130,base130=e,e.maxTorqueRating
  applied130=math.max(base130,type(rating)=="number" and math.min(1240,rating) or math.min(780,base130*1.4))
  e.maxTorqueRating=applied130
end
function M.set(value,disconnected,profile,offset,serial,oil,coolant,wear,flags,health,systems,performance,physics,efi,rating,fireConfig,pan170,rad170)
  local e=powertrain.getDevice("mainEngine")
  if not e then return end
  M.rating130(e,serial,flags,rating)
  if physics~=nil and physics~=false then M.physics(physics) end
  reportBase(e)
  if meter and meter.wear>=100 and (not serial or wear<100) and e.ignitionCutTime<=.5 then e:cutIgnition(0) end
  starterPower(e,1)
  if serial then
    if not meter or meter.serial~=serial then
      if fluid170 then fluid170.unbind(meter) end
      meter={elapsed=0,hotOil=0,heat=0,serial=serial,pulse=0,exposed=0}
    end
    meter.rating=rating
    if systems~=false then
      configure(meter,systems)
      if fireConfig then
        fire270=fire270 or require("stgFire270")
        fire270.configure(meter,fireConfig)
      else meter.fire=nil end
      meter.offCar140=not systems and disconnected and value<0
    end
    if performance~=false then speedParts(meter,e,performance) end
    if efi~=false then
      local solver=efi and require("stgEfi120")
      local ecu=solver and solver.decode(efi)
      if ecu then
        if meter.efi and meter.efi.a[1]==ecu.a[1] then ecu.trims=meter.efi.trims end
        ecu.solver=solver
      end
      meter.efi=ecu
    end
    if health~=false then decode(meter,health) end
    meter.oil,meter.coolant,meter.wear,meter.flags=oil,coolant,wear,flags
    if pan170~=nil and e.thermals and e.thermals.debugData then
      fluid170=fluid170 or require("stgFluids170")
      fluid170.bind(meter,e.thermals,pan170,rad170,v and v.data and v.data.mainEngine)
    end
  else
    if fluid170 then fluid170.unbind(meter) end
    detach();meter=nil
  end
  if not disconnected or owner~=e then restore() end
  if disconnected and not owner then
    owner,originalInput=e,e.electricsThrottleName
    e.electricsThrottleName="shadetreeDisconnected"
  end
  profile=rise[profile] and profile or 1
  local errorStep=math.min(1,math.abs(offset or 0))
  if value~=fault or profile~=cam or errorStep~=tooth then
    cam,tooth=profile,errorStep
    if fault<0 and e.ignitionCutTime<=.5 then e:cutIgnition(0) end
    clearIdle(e)
    fault=value
    phase=0
  end
  update(0)
end
function M.onReset()
  if key119 then key119.reset() end
 local shape=package.loaded.shadetreeDamage420
 if shape then shape.clear() end
 lower230=0;lift1000=0
 lift1000=0
  local e=powertrain.getDevice("mainEngine")
  if e then clearIdle(e) end
  local blocked=owner~=nil
  restore()
  local m=meter
  if m then
   local config=m.speed and table.concat(m.speed.a,",")
   M.spray(false);M.set(fault,blocked,cam,tooth,m.serial,m.oil,m.coolant,m.wear,m.flags,false,false,config,false,false,m.rating)
  else M.set(fault,blocked,cam,tooth) end
end
function M.onExtensionUnloaded() M.set(0);if key119 then key119.release() end end
M.updateGFX=update
return M
