-- The job board accepts engines from storage only. No remote repairs or active-car sales.
local M={}
local jobs={
 {"June   /   Daily driver","I commute in this car. Keep the factory carb and give me a little more pull.",235,87,3790,2},
 {"Ray   /   Tow rig","I need at least 315 lb-ft at 3,000 rpm. Keep the idle civil.",240,93,4200,3,427},
 {"Mia   /   Saturday night","A street motor with some lope. Keep it on pump premium.",295,93,5400,4},
 {"Vic   /   Big inches","Build me a healthy 383. I can buy race fuel.",325,100,6900,5}
}
local function ledger(d) return d.business and d.business.contracts or {} end
function M.valid(c)
 if c==nil then return true end
 if type(c)~="table" then return false end
 for k,v in pairs(c) do
  if k=="flips" then
   if type(v)~="number" or v%1~=0 or v<0 or v>2147483647 then return false end
  elseif not (type(k)=="string" and k:match("^job[1-4]$") and type(v)=="number" and v>0 and v%1==0) then return false end
 end
 return true
end
local function eligible(e,j,n,d)
 if not e.paid then return false,"Cash project required" end
 if e.yardCondition and shadetree_health.condition(e)<=e.yardCondition then return false,"Recondition the donor first" end
 if shadetree_health.condition(e)<85 then return false,"Condition under 85%" end
 local plot,why=shadetree_dyno.pull(e)
 if not plot then return false,why or "Incomplete assembly" end
 if e.top.cam>j[6] then return false,"Cam too aggressive" end
 if n==1 and shadetree_assembly.installed(e)~="carb" then return false,"Factory carb required" end
 if n==4 and plot.ci<380 then return false,"Needs 380+ ci" end
 local tune=shadetree_tune.report(e)
 if tune.knock>.001 or tune.octane>j[4] or (e.tune and e.tune.fuel==4) then return false,"Check fuel and timing" end
 if plot.peakHP<j[3] then return false,string.format("%.1f hp, short of target",plot.peakHP) end
 if j[7] and plot.points[9].nm<j[7] then return false,"Below torque target" end
 local verified=false
 for _,run in ipairs(d.business and d.business.runs or {}) do
  local curve=plot.sweep and #run.plot.points==#plot.sweep.points and plot.sweep.points or plot.points
  if run.serial==e.serial and #run.plot.points==#curve then
   verified=true
   for i,pt in ipairs(curve) do
    if math.abs(run.plot.points[i].nm-pt.nm)>.1 then verified=false;break end
   end
   if verified then break end
  end
 end
 if not verified then return false,"Save a stand sweep of this build first" end
 return true,string.format("%.1f hp   /   %d%% condition",plot.peakHP,shadetree_health.condition(e))
end
function M.rows(d,slot)
 local rows={}
 local e=d.rack[slot or 1]
 local c=ledger(d)
 rows[1]={"Offer an engine",e and ("#"..e.serial.."   /   "..e.projectName) or "No engines in storage",
 "Choose a stored cash build. Each buyer needs 85% condition or better. Repair used engines before offering them.",e and "Next engine" or "Check rack"}
 for n,j in ipairs(jobs) do
  local sold=c["job"..n]
  local ok,msg=false,"Buy with cash in My Builds"
  if e and not sold then ok,msg=eligible(e,j,n,d) end
  rows[n+1]={j[1],sold and "Delivered   /   #"..sold or string.format("$%d   /   %d hp   /   %d octane max",j[5],j[3],j[4]),
    sold and "Order completed. Payment recorded in Account." or (j[2].."   "..(e and "#"..e.serial.."   " or "")..msg),sold and "Completed" or ok and "Offer engine" or "Check fit"}
 end
 local _,pb
 if shadetree_strip and shadetree_strip.history then _,pb=shadetree_strip.history() end
 local best=0
 for _,r in ipairs(d.business and d.business.runs or {}) do best=math.max(best,r.plot.peakHP) end
 rows[6]={"Second chances",(c.flips or 0).." profitable donor sales","Repair a used engine from Swap meet. Sell it for more than the purchase price plus tracked checks, parts and machining.","Refresh"}
 rows[7]={"Three hundred club",string.format("%.1f / 300 hp   •   %s",best,best>=300 and "Reached" or "Open"),"Best calculated crank output among your eight most recent saved sweeps.","Refresh"}
 rows[8]={"Beat fifteen",pb and string.format("%.3f s   /   %s",pb.quarter,pb.quarter<15 and "Reached" or "Open") or "Waiting for a time slip","Run under 15 seconds at Alder on West Coast USA. Your quickest recorded slip counts.","Refresh"}
 return rows
end
function M.action(p,result,confirm)
 local d,i=p.d,p.i
 if i==1 then
  if #d.rack==0 then return result(false,"Store a paid project first") end
  p.offer=(p.offer or 1)%#d.rack+1
  return result(true,"Review the buyer requests for this engine")
 end
 if i>5 then return result(true,"Challenge progress refreshed") end
 local b,j=d.business,jobs[i-1]
 if not b or not b.economy then return result(false,"Enable cash purchases in Garage > Account") end
 local c=ledger(d)
 local key="job"..(i-1)
 if c[key] then return result(false,"Already delivered") end
 local slot=p.offer or 1
 local e=d.rack[slot]
 if not e then return result(false,"Choose a stored project") end
 if e.machine700 and e.machine700.order then return result(false,"Collect the machine work first") end
 local ok,why=eligible(e,j,i-1,d)
 if not ok then return result(false,why) end
 local ticket=key.."/"..e.serial
 if confirm~=ticket then
  p.confirm=ticket
  return result(true,"Offer again to permanently sell #"..e.serial.." for $"..j[5])
 end
 if b.cash+j[5]>2147483647 then return result(false,"Account limit reached") end
 c[key]=e.serial;b.contracts=c
 M.flip(b,e,j[5])
 table.remove(d.rack,slot)
 b.cash=b.cash+j[5]
 table.insert(b.journal,1,{name=j[1],spec="+$"..j[5],tip="Delivered #"..e.serial})
 if #b.journal>40 then table.remove(b.journal) end
 p.offer=1
 return result(true,"Delivered #"..e.serial.."   /   +$"..j[5],true)
end
function M.flip(b,e,price)
 local basis=e.yardPrice and (shadetree_career500 and shadetree_career500.basis320 and shadetree_career500.basis320(e) or e.yardPrice)
 if basis and price>basis then
  b.contracts=b.contracts or {}
  b.contracts.flips=math.min(2147483647,(b.contracts.flips or 0)+1)
 end
end
return M
