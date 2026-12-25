-- Shared, fictional throttle-body system. Same steady-state model on the
-- engine dyno and in the vehicle. All values are game calibration.
local M={}
local signal={-.069,.026,.059}
local residual={.984,1.011,.992}
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
-- ECU packet: revision, regulator psi, ci entered/actual, cam entered/actual,
-- learn flag, VE at 5000, fuel volume factor, target[3], advance[3], trim[3].
function M.decode(packet)
 if type(packet)~="string" then return end
 local a={}
 for n in packet:gmatch("[^,]+") do a[#a+1]=tonumber(n) end
 if #a~=18 and #a~=19 and #a~=21 then return end
 if #a==21 and ((a[20]~=0 and a[20]~=1) or (a[21]~=0 and a[21]~=1)) then return end
 if a[19] and not (a[19]>=0 and a[19]<=1) then return end
 return {a=a,trims={a[16],a[17],a[18]}}
end
function M.step(s,rpm,pedal,hot,on,dt,shot,boost)
 local a=s.a
 local i=pedal<.11 and rpm<1450 and 1 or pedal<.68 and 2 or 3
 local target=a[9+i]
 -- High-pressure electric feed. Simulate the injector capacity separately
 -- from the pump, which may also feed a wet plate through its own reducer.
 local load=clamp(.085+pedal*1.02,.085,1)
 local cfm=rpm*a[4]/3456*a[8]*load*(1+(boost or 0)*.058)
 -- Field 19 is the NA pressure coefficient at the installed rating.
 -- Match tune.airflow at WOT. Older 18-field packets preserve their flow.
 if (a[19] or 0)>0 then cfm=cfm*2/(1+math.sqrt(1+4*a[19]*cfm*cfm)) end
 local request=cfm*.875/target*a[9]
 -- In equivalent standard air CFM, four 100 lb/h injectors at 60 psi
 -- support ~1140 CFM at lambda .875. The pump has a separate flow curve.
 -- A boost-referenced regulator requests base + manifold boost. Only the
 -- pressure difference across an injector changes delivered fuel.
 local manifold=math.max(0,boost or 0)
 local base=a[3]/a[4]*(1+(a[5]-a[6])*signal[i])*residual[i]
 local trim=s.trims[i]
 -- Optional fields 20 and 21 select installed pump and matched injector pack.
 local race=a[20]==1
 local capacity=a[21]==1 and 1710 or 1140
 local duty=request/capacity*base*(1+trim*.01)
 local pulse=math.min(1,duty)*capacity
 -- Solve pump flow = actual injection + wet takeoff at the pressure
 -- ceiling. qPump = 1550 - 9*railPsi. Flow through the return takes
 -- the surplus when the regulator can maintain its set point.
 local intercept,slope=race and 2340 or 1550,race and 10.5 or 9
 local avail=math.max(0,intercept-slope*manifold-1.65*math.max(0,shot or 0))
 local maxFlow=2*avail/(pulse+math.sqrt(pulse*pulse+240*slope*avail)+1e-12)
 local flow=on and math.min(math.sqrt(a[2]/60),maxFlow) or 0
 local psi=on and math.min(a[2]+manifold,manifold+60*flow*flow) or 0
 s.differential=60*flow*flow
 s.pumpLimited=on and s.differential<a[2]-.5
 local ratio=math.max(.3,base*(1+trim*.01)*flow/math.max(1,duty))
 local lambda=clamp(target/ratio,.55,1.65)
 local learning=a[7]==1 and hot and rpm>=550 and on and s.differential>40 and not s.pumpLimited and duty<.96 and (shot or 0)==0
 if learning then
  local ideal=clamp(100*(1/(base*flow)-1),-20,20)
  s.trims[i]=trim+(ideal-trim)*clamp(dt*.42,0,1)
 end
 s.zone,s.psi,s.duty,s.target,s.lambda=i,psi,clamp(duty*100,0,100),target,lambda
 s.advance,s.learning,s.rpm=a[12+i],learning,rpm
 return lambda
end
return M
