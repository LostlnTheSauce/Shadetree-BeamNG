-- Keep simulated engine output separate from the load cell readings.
local M={}
local fmt=string.format
local function rounded(n) if type(n)=="number" then return math.floor(n*1000+.5)/1000 end end
function M.project(d,plot)
 local p=plot.calibration
 local series={name=fmt("#%d  ·  %.0f ci",d.serial or 0,plot.ci or 353),points={}}
 if p and p.induction then
  series.name=series.name.."  ·  "..(p.induction.carb or "Carb")
  if shadetree_turbo130 and shadetree_turbo130.size(d)>0 then
   series.name=series.name.."  ·  "..shadetree_turbo130.size(d).." mm"
  end
 end
 for _,q in ipairs((plot.sweep or plot).points) do
  local x={rpm=q.rpm,nm=rounded(q.crankNm or q.nm),hp=rounded(q.crankHP or q.hp),boost=rounded(q.boost),iat=rounded(q.iat)}
  if p then
   if not q.boost then
    local a=shadetree_tune.airflow(p,q.rpm)
    x.cfm,x.drop,x.demand=rounded(a.cfm),rounded(a.drop),rounded(a.demand)
   end
   if p.efi then
    local ecu={a=p.efi.a,trims=p.efi.trims}
    local lambda=require("stgEfi120").step(ecu,q.rpm,1,false,true,0,0,q.boost)
    x.psi,x.duty,x.afr=rounded(ecu.psi),rounded(ecu.duty),rounded(lambda*14.7)
   end
  end
  series.points[#series.points+1]=x
 end
 return series
end
function M.view(d)
 local plot,why=shadetree_dyno.pull(d)
 local a={engine={},wheel={},reason=why}
 if plot then
  a.engine[1]=M.project(d,plot)
  -- Reference the base 353 device and leave externally modified vehicles alone.
  local forged=d.bottom and d.bottom.forged and d.bottom.balanced
  local nm=0
  for _,p in ipairs(a.engine[1].points) do nm=math.max(nm,p.nm or 0) end
  a.strength={stockNm=shadetree_performance and shadetree_performance.strength and shadetree_performance.strength(d) or forged and 770 or 550,forged=forged==true,peak=nm}
  for _,q in ipairs(a.engine[1].points) do
   local low=q.psi and plot.calibration and plot.calibration.efi and q.psi<plot.calibration.efi.a[2]+(q.boost or 0)-.5
   if q.duty and (low or q.duty>=99.95) then
    a.fuelLimit={rpm=q.rpm,psi=q.psi,boost=q.boost,pump=low or false,injectors=q.duty>=99.95,
     racePump=plot.calibration.efi.a[20]==1,racePack=plot.calibration.efi.a[21]==1}
    break
   end
  end
  a.engine[1].name="Now  ·  "..a.engine[1].name
 end
 for _,r in ipairs(d.business and d.business.runs or {}) do
  if r.plot and r.plot.points then
   a.engine[#a.engine+1]={name=(r.plot.name130 or r.name).."  ·  "..r.spec,points=r.plot.points}
  end
 end
 for _,r in ipairs(shadetree_rollers and shadetree_rollers.history() or {}) do
  local gear=type(r.gear150)=="number" and r.gear150
  local ratio=gear and type(r.gears)=="table" and r.gears[gear]
  a.wheel[#a.wheel+1]={name=r.label.."  ·  "..r.date,points=r.points,
   gear150=gear or nil,ratio150=rounded(ratio),final150=rounded(r.final150)}
 end
 if shadetree_turbo130 then a.turbo=shadetree_turbo130.reading(d) end
 return a
end
return M
