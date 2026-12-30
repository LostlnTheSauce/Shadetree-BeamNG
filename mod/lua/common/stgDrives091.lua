-- Crank grooves on the Barstow 353. A fixed fan shares the pump shaft.
-- Static grip can recover between compression pulses. Crossing the friction
-- threshold with residual grip can chirp. Complete loss of drive is quiet.
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local D={}
local function clip(v) return math.max(0,math.min(1,v)) end
local function grip(w,t,load,electric)
 if w<60 then return 1 end
 if w>=100 then return 0 end
 local glaze=clip((w-60)/35)
 local cycle=.5+.5*math.sin(t*1.91+.75*math.sin(t*2.8))
 -- A surface-polished alternator belt can carry a light electrical load
 -- and still fall behind when the field current increases.
 local sweep=electric and (.18+1.49*clip((load-.18)/.65)) or 1.67
 local loss=clip((glaze-.28)*1.7+cycle*sweep+.46*load-1.24)
 return 1-loss*glaze
end
function D.ratios(outer,inner,rpm,load,t)
 local a=grip(outer,t,load,true)
 local p=grip(inner,t+.57,.42+clip(rpm/3200)*.58)
 local charge=a>.13 and a<.65 and (load>.46 or rpm>1250 or t<2)
 local fan=p>.13 and p<.65 and (rpm>1250 or t<2 or t%14.6<.8)
 return a,p,rpm>500 and (charge or fan) and t%7.3<1.45
end
-- The adjuster and pivot set the tension of the outer drive only.
function D.outer(wear,pivot,adjuster)
 local n=math.min(pivot or 3,adjuster or 3)
 return n<3 and math.max(wear,99-8*n) or wear
end
function D.project(d)
 local b=d.bay1000
 local m=b and b.mounted090
 local o=m and m.auxBelt and m.auxBelt.wear or 0
 local i=m and m.belt and m.belt.wear or 0
 local f=shadetree_front1100
 if f and (not d.aux or d.aux.fitted and d.aux.fitted.alt~=0) then
  o=D.outer(o,f.level(d,"frontAlt1"),f.level(d,"frontAlt2"))
 end
 o,i=engine186.belts(d,o,i)
 return math.floor(o),math.floor(i)
end
return D
