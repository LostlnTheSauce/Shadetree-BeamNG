-- Shared dyno and vehicle induction model. Game calibration, not tuning advice.
-- Config fields 1..13 are the existing speed shop packet. 14 size, 15 ratio,
-- 16 swept ci, 17 VE, 18 paired CFM, 19 octane, 20 DCR, 21 total advance,
-- 22 tension, 23 belt damage %, 24 boost enrichment clicks, 25 crank type.
-- Size 1 6-71, 2 8-71, 3 small street 177 (0.12.0).
local M={}
local min,max=math.min,math.max
local function sat(x) return min(1,max(0,x)) end
-- Displacement per rotor turn and the rotor speed scale. The 177 is a small
-- case meant to spin fast, so its leakage, efficiency and strain curves are
-- stretched by k. It falls off past its rated speed instead of the big cases'.
local cases={{411,1},{436,1},{177,1.912}}
M.cases=cases
-- Dense air burns faster, so a boosted engine wants less advance. tune.lua takes
-- ((advance-34)/32)^2 off for late timing. Give that back for .85 degrees a psi,
-- so pulling timing against pinging costs power only past that point.
function M.spark(advance,psi)
 if advance>=34 or psi<=0 then return 1 end
 local late=34-advance
 local function loss(x) return min(.32,(x/32)^2) end
 return (1-loss(max(0,late-min(14,.85*psi))))/(1-loss(late))
end
M.rated=5650
function M.limit(size) return M.rated*(cases[size] or cases[1])[2] end
function M.solve(a,rpm,throttle,feed,lambda,wear,soak)
 local size=a[14]
 local case=cases[size] or cases[2]
 local k=case[2]
 local drive=rpm*a[15]
 local load=sat((throttle-.24)/.76)*sat((rpm-600)/950)
 local strain=sat((drive/k-2500)/2600)*load
 local slip=sat((3-a[22])*.15+sat((wear-55)/45)*.62+strain*.12-.11)
 if wear>=100 then slip=1 end
 local rotor=drive*(1-slip)
 local supply=case[1]*rotor/1728
 -- 1.9.5: an engine that swallows a lot of air leaves less of it to leak back
 -- past the rotors. A mild 353 stays under 505 cfm. Heads and cams fill the
 -- cylinders less by themselves once the blower does the pushing. Fitted to dyno
 -- tests of a 383, a 400 and a 496, see docs/Notes195.md.
 local air=rpm*a[16]*a[17]/3456
 local demand=rpm*a[16]*(min(.82,a[17])+max(0,a[17]-.82)*.5)/3456
 local inlet=1/(1+.072*(supply/a[18])^2)
 -- Volumetric leakage falls as the rotors speed up. Port flow and displacement
 -- set how much air the engine can consume per revolution.
 local seal=.605+.109*sat(rotor/(3250*k))-.06*sat((rotor-5100*k)/(1750*k))
  +(size==3 and .10 or .18)*sat((air-505)/200)
 local boost=load*min(20,max(0,supply*seal*inlet/max(1,demand)-1)*14.7)
 local eff=max(.42,.63-.009*math.abs(boost-7)-.09*sat((rotor-5200*k)/(1500*k)))
 local pressure=1+boost/14.7
 local heat=293.15*(pressure^.286-1)/eff
 local iat=20+.63*heat+soak
 local charge=pressure*293.15/(273.15+iat)
 local blowerFuel=.009*a[24]*sat(boost/6)
 local mix=max(.55,lambda-blowerFuel+load*sat((5.1-feed)/3)*.25)
 local required=83.2+5.2*(a[20]-7)+boost*.89+.074*(iat-25)+.63*(a[21]-34)+max(0,mix-.89)*44
 local knock=load*sat((required-a[19])/8)
 -- Drive power follows swept air, so the small case scales by displacement.
 local parasitic=(1.8+boost*1.58)*rotor*(size==3 and case[1]/cases[1][1] or 1)/3500
 local gain=charge-1-parasitic/max(100,235*rpm/4500)
 local ratio=1+gain*(1-.4*knock)-knock*.075-load*sat((mix-.93)*4)*.23
 ratio=ratio*M.spark(a[21],boost)
 if wear>=100 then ratio=1-.45*load end
 return {ratio=max(.52,min(1.91,ratio)),psi=boost,iat=iat,knock=knock,lambda=mix,
  shaftHP=parasitic,rpm=rotor,slip=slip,load=load,overspeed=sat((drive/k-M.rated)/900),
  beltRate=.00028+strain*(.035+.36*math.abs(3-a[22])^2+slip*2)+max(0,drive/k-M.rated)*.0015}
end
return M
