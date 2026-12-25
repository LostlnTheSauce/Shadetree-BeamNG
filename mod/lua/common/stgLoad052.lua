-- Actual combustion torque, not dyno peak. Ratings and rates are game balance.
-- The driver can cruise a high-power build without paying a passive wear tax.
local M={}
local min,max=math.min,math.max
local stress066
function M.step(m,e,dt,rpm,heat,starve)
 local a=m.damage
 -- A money shift spins the crank with the spark cut and no combustion
 -- torque, so check drivetrain over-speed before the torque gate.
 if a then
  stress066=stress066 or require("stgStress066")
  stress066.step(m,dt,rpm,heat,starve)
 end
 local limit=m.rating
 local nm=e.combustionTorque
 if not a or not limit or limit<100 or type(nm)~="number" or nm~=nm or nm<=0 or rpm<750 or dt<=0 then return end
 -- Average out individual firing pulses. No load memory through an engine swap.
 local q=min(2.5,nm/limit)
 local load=(m.load052 or q)+(q-(m.load052 or q))*min(1,dt*10)
 m.load052=load
 local over=max(0,load-1)
 local cycles=min(1.6,rpm/5000)
 local fatigue=dt*cycles*(.0018*load^3+.23*over^2)
 local distress=dt*over^2*(1+min(1,heat)+min(1,starve))
 local function add(i,w) a[i]=min(100,a[i]+w) end
 for i=1,8 do
  add(24+i,fatigue*(1+starve))
  add(8+i,fatigue*.51+distress*.12)
  add(i,fatigue*.66+distress*.05)
 end
 add(75,fatigue*.62)
 add(76,fatigue*.32)
 add(78,distress*.18)
 add(79,distress*.18)
 -- Plastic deformation requires severe overload. Apply to an individual
 -- beam; shell wear and crank condition are independent.
 local excess=max(0,load-1.28)
 if excess>0 then
  m.dose056=(m.dose056 or 0)+dt*cycles*excess^2*7
 end
end
return M
