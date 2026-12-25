-- Shadetree 0.9.0 dyno sheets. Named, persistent overlays of roller pulls
-- (shadetree_rollers history) against the estimated crank curve from
-- shadetree_dyno.pull and the full-load mixture and spark from
-- shadetree_tune.report, both snapshotted when the sheet is saved.
--
-- Save record d.sheets900 (nil on legacy saves, which stay valid):
--  {sae=bool, sheets={sheet,...}}  newest first, at most 12, 4 overlaid
--  sheet={name,label,date,shown,wheel={{rpm,hp,nm}},engine={{rpm,hp,nm}},
--   tune={afr,initial,total,curve,knock}|nil,atmo={temp,baro,humidity},cf,
--   gears={...},shifts={rpm,...},sum={peakHP,hpRPM,peakNm,nmRPM,ehp,loss,avg,lo,hi}}
--
-- Interface
--  M.valid(d)          true when d.sheets900 is nil or well formed
--  M.record(d,run)     ok,msg,index. run is a rollers history entry
--                      {points={{rpm,hp,nm}},peakHP,peakNm,label,date} plus
--                      optional name, temp (C), baro (kPa), humidity (%),
--                      gears (ratios, first gear first). nil uses the newest
--                      rollers pull. Missing weather is the SAE standard day.
--  M.rows(d)           laptop rows {name,spec,tip,action}, read-only:
--                      1 save last pull, 2 SAE/observed, 3..n+2 overlay
--                      toggles, n+3..2n+2 delete (press twice)
--  M.buy(d,i)          ok,msg. Commits whole or rolls back.
--  M.rename(d,i,name)  ok,msg for sheet i (1 newest)
--  M.chart(d)          {rpm={...},sae=bool,sheets={{name,whp,wtq,ehp,etq,
--                      afr,timing,cf,loss,avg,lo,hi,shifts,temp,baro,humidity}}}
--                      Overlaid sheets only. Every array matches rpm, 0 where
--                      the sheet has no data. hp and Nm, wheel figures are
--                      SAE corrected when sae is true. Read-only.
local M={}
local floor,max,min,abs,fmt=math.floor,math.max,math.min,math.abs,string.format
local LIMIT,SHOWN=12,4
local GEARS={2.67,1.84,1.33,1}
local GRID={}
for x=1000,6500,250 do GRID[#GRID+1]=x end
local armed -- confirmation ticket for deletes, never saved

local function num(n,a,b) return type(n)=="number" and n==n and n>=a and n<=b end
local function label(s,size) return type(s)=="string" and #s>0 and #s<=(size or 48) and not s:find("%c") end
local function r1(x) return floor(x*10+.5)/10 end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end

local function safe(fn,...)
 if type(fn)~="function" then return end
 local ok,a,b=pcall(fn,...)
 if ok then return a,b end
end
local function list(t,n)
 if type(t)~="table" then return false end
 local count=0
 for k in pairs(t) do
  if type(k)~="number" or k<1 or k%1~=0 or k>#t then return false end
  count=count+1
 end
 return count==#t and count<=n
end
local function curve(t,need)
 if not list(t,200) or #t<need then return false end
 local rpm=0
 for _,p in ipairs(t) do
  if type(p)~="table" or not num(p.rpm,0,20000) or p.rpm<=rpm or not num(p.hp,0,4000) or not num(p.nm,0,4000) then return false end
  rpm=p.rpm
 end
 return true
end
local function sheetValid(s)
 if type(s)~="table" or not label(s.name) or not label(s.label,256) or type(s.date)~="string" or type(s.shown)~="boolean"
  or not curve(s.wheel,5) or not curve(s.engine,0) or not num(s.cf,.8,1.25) or not list(s.gears,8) or not list(s.shifts,8)
  or type(s.atmo)~="table" or not num(s.atmo.temp,-40,60) or not num(s.atmo.baro,50,110) or not num(s.atmo.humidity,0,100)
  or type(s.sum)~="table" or not num(s.sum.peakHP,0,4000) or not num(s.sum.avg,0,4000) then return false end
 for _,g in ipairs(s.gears) do if not num(g,.3,8) then return false end end
 for _,x in ipairs(s.shifts) do if not num(x,0,20000) then return false end end
 local t=s.tune
 return t==nil or type(t)=="table" and num(t.afr,5,25) and num(t.initial,-20,40) and num(t.total,-20,70) and num(t.curve,500,9000)
end
function M.valid(d)
 local r=type(d)=="table" and d.sheets900
 if r==nil then return true end
 if type(r)~="table" or type(r.sae)~="boolean" or not list(r.sheets,LIMIT) then return false end
 local shown=0
 for _,s in ipairs(r.sheets) do
  if not sheetValid(s) then return false end
  if s.shown then shown=shown+1 end
 end
 return shown<=SHOWN
end

-- Analysis ------------------------------------------------------------------
-- Linear between measured bins, 0 outside the pull.
local function at(pts,x,key)
 for i=2,#pts do
  local a,b=pts[i-1],pts[i]
  if x>=a.rpm and x<=b.rpm then return a[key]+(b[key]-a[key])*(x-a.rpm)/(b.rpm-a.rpm) end
 end
 local p=pts[1]
 return p and #pts==1 and p.rpm==x and p[key] or 0
end
-- SAE J1349: 25 C, 99 kPa dry air. Tetens for vapour pressure.
local function correction(a)
 local pv=.61078*math.exp(17.27*a.temp/(a.temp+237.3))*a.humidity/100
 local dry=max(40,a.baro-pv)
 return max(.8,min(1.25,1.18*(99/dry)*math.sqrt((a.temp+273.15)/298.15)-.18))
end
-- Band within 90 percent of peak around the peak, and its mean power.
local function band(pts,peak)
 local top=1
 for i,p in ipairs(pts) do if p.hp>pts[top].hp then top=i end end
 local lo,hi=top,top
 while lo>1 and pts[lo-1].hp>=.9*peak do lo=lo-1 end
 while hi<#pts and pts[hi+1].hp>=.9*peak do hi=hi+1 end
 local area=0
 for i=lo+1,hi do area=area+(pts[i].hp+pts[i-1].hp)*.5*(pts[i].rpm-pts[i-1].rpm) end
 local span=pts[hi].rpm-pts[lo].rpm
 return span>0 and area/span or pts[top].hp,pts[lo].rpm,pts[hi].rpm
end
-- Shift when the next gear gives more thrust at the wheels, else at the
-- top of the pull.
local function shifts(pts,gears)
 local out,last={},pts[#pts].rpm
 for g=1,#gears-1 do
  local k,x=gears[g+1]/gears[g],last
  for rpm=pts[1].rpm,last,50 do
   local drop=rpm*k
   if drop>=pts[1].rpm and at(pts,rpm,"nm")*gears[g]<=at(pts,drop,"nm")*gears[g+1] then x=rpm;break end
  end
  out[g]=x
 end
 return out
end
local function timing(t,x)
 return t.initial+(t.total-t.initial)*max(0,min(1,(x-1000)/max(1,t.curve-1000)))
end
local function environment()
 local k=core_environment and safe(core_environment.getTemperatureK)
 return type(k)=="number" and k>200 and k<340 and k-273.15 or nil
end

-- Record --------------------------------------------------------------------
local function pull()
 local h=shadetree_rollers and safe(shadetree_rollers.history)
 return type(h)=="table" and h[1] or nil
end
local function same(s,run) return s.date==run.date and s.label==run.label and abs(s.sum.peakHP-r1(run.peakHP or 0))<.05 end
local function saved(r,run)
 for _,s in ipairs(r and r.sheets or {}) do if same(s,run) then return true end end
 return false
end
local function build(d,run,count)
 if type(run)~="table" or not curve(run.points,5) or not label(run.label,256) or type(run.date)~="string" then return nil,"No complete pull to save" end
 local wheel,peak,peakNm,hpRPM,nmRPM={},0,0,0,0
 for i,p in ipairs(run.points) do
  wheel[i]={rpm=p.rpm,hp=r1(p.hp),nm=r1(p.nm)}
  if p.hp>peak then peak,hpRPM=p.hp,p.rpm end
  if p.nm>peakNm then peakNm,nmRPM=p.nm,p.rpm end
 end
 local engine,ehp={},nil
 local e=shadetree_dyno and safe(shadetree_dyno.pull,d)
 if type(e)=="table" and e.sweep then e=e.sweep end
 if type(e)=="table" and type(e.points)=="table" then
  for i,p in ipairs(e.points) do engine[i]={rpm=p.rpm,hp=r1(p.hp),nm=r1(p.nm)} end
  ehp=r1(e.peakHP or 0)
  if not curve(engine,0) then engine,ehp={},nil end
 end
 local tune
 local p=shadetree_tune and safe(shadetree_tune.report,d)
 if type(p)=="table" and type(p.afr)=="number" and type(p.advance)=="number" then
  local initial=type(d.spark)=="table" and type(d.spark.timing)=="number" and d.spark.timing or p.advance-24
  local by=type(d.tune)=="table" and type(d.tune.curve)=="number" and d.tune.curve or 3200
  tune={afr=r1(p.afr),initial=initial,total=p.advance,curve=by,knock=r1(p.knock or 0)}
 end
 local atmo={temp=num(run.temp,-40,60) and run.temp or environment() or 25,
  baro=num(run.baro,50,110) and run.baro or 99,humidity=num(run.humidity,0,100) and run.humidity or 0}
 local gears=list(run.gears,8) and #run.gears>=1 and clone(run.gears) or clone(GEARS)
 local avg,lo,hi=band(wheel,peak)
 local s={name=label(run.name) and run.name or fmt("Sheet %d   /   %s",count+1,run.label):sub(1,48):gsub("[\194-\244][\128-\191]*$",""),label=run.label,date=run.date,shown=true,
  wheel=wheel,engine=engine,tune=tune,atmo=atmo,cf=r1(correction(atmo)*1000)/1000,gears=gears,shifts=shifts(wheel,gears),
  sum={peakHP=r1(peak),hpRPM=hpRPM,peakNm=r1(peakNm),nmRPM=nmRPM,ehp=ehp,loss=ehp and ehp>0 and r1((1-peak/ehp)*100) or nil,avg=r1(avg),lo=lo,hi=hi}}
 if not sheetValid(s) then return nil,"Pull data out of range" end
 return s
end
function M.record(d,run)
 if type(d)~="table" or not M.valid(d) then return false,"Check garage records" end
 run=run or pull()
 local r=d.sheets900
 if type(run)=="table" and saved(r,run) then return false,"Pull already on a sheet" end
 if r and #r.sheets>=LIMIT then return false,"Binder full. Delete a sheet first" end
 local s,why=build(d,run,r and #r.sheets or 0)
 if not s then return false,why end
 r=r or {sae=true,sheets={}}
 d.sheets900=r
 table.insert(r.sheets,1,s)
 local shown=0
 for _,x in ipairs(r.sheets) do
  if x.shown then shown=shown+1;if shown>SHOWN then x.shown=false end end
 end
 return true,"Saved "..s.name,1
end
function M.rename(d,i,name)
 local r=type(d)=="table" and d.sheets900
 local s=type(r)=="table" and type(r.sheets)=="table" and r.sheets[i]
 if not s then return false,"Choose a sheet" end
 if not label(name) then return false,"Names are 1 to 48 characters" end
 s.name=name
 return true,"Renamed "..name
end

-- Laptop --------------------------------------------------------------------
local function summary(s)
 local u=s.sum
 return fmt("%.0f whp @ %d   /   %s   /   avg %.0f hp %d-%d",u.peakHP,u.hpRPM,
  u.ehp and fmt("%.0f hp est., %.0f%% loss",u.ehp,u.loss or 0) or "no engine estimate",u.avg,u.lo,u.hi)
end
local function detail(s)
 local t,a,out=s.tune,s.atmo,{}
 for g,x in ipairs(s.shifts) do out[g]=fmt("%d-%d @ %d",g,g+1,x) end
 return fmt("%s %s   /   %s   /   %.0f C, %.1f kPa, %.0f%% RH, SAE x%.3f   /   Shift %s",s.label,s.date,
  t and fmt("%.1f AFR, %.0f-%.0f deg by %d",t.afr,t.initial,t.total,t.curve) or "no tune data",
  a.temp,a.baro,a.humidity,s.cf,#out>0 and table.concat(out,", ") or "single gear")
end
local function make(d)
 local r=type(d.sheets900)=="table" and d.sheets900 or nil
 local sheets=r and r.sheets or {}
 local rows,ops={},{}
 local function add(row,op) rows[#rows+1]=row;ops[#ops+1]=op end
 local last=pull()
 local done=last and saved(r,last)
 add({name="Save last pull",spec=last and fmt("%s   /   %s   /   %.0f whp",tostring(last.label),tostring(last.date),last.peakHP or 0) or "No pull on the rollers yet",
  tip="Saves the newest roller pull with the current engine estimate, mixture, spark and weather.",
  action=not last and "Unavailable" or done and "Saved" or #sheets>=LIMIT and "Binder full" or "Save"},
  function() if not last or done then return false,"Nothing new to save" end return M.record(d,last) end)
 local sae=not r or r.sae
 add({name="Correction",spec=sae and "SAE J1349   /   25 C, 99 kPa dry" or "Observed   /   as measured",
  tip="Corrected figures compare pulls made in different weather.",action="Switch"},
  function()
   if not r then return false,"Save a sheet first" end
   r.sae=not r.sae
   return true,r.sae and "SAE J1349 correction" or "Observed figures"
  end)
 for i,s in ipairs(sheets) do
  add({name=s.name,spec=summary(s),tip=detail(s),action=s.shown and "Hide" or "Overlay"},function()
   if not s.shown then
    local n=0
    for _,x in ipairs(sheets) do if x.shown then n=n+1 end end
    if n>=SHOWN then return false,"Four overlays at most. Hide one first" end
   end
   s.shown=not s.shown
   return true,(s.shown and "Overlaid " or "Hidden ")..s.name
  end)
 end
 for i,s in ipairs(sheets) do
  add({name="Delete   /   "..s.name,spec=s.date,tip="Removes the sheet for good.",action="Delete"},function(confirm,key)
   if confirm~=key then armed=key;return true,"Press again to delete "..s.name end
   table.remove(sheets,i)
   if #sheets==0 then d.sheets900=nil end
   return true,"Deleted "..s.name
  end)
 end
 return rows,ops
end
function M.rows(d)
 if type(d)~="table" or not M.valid(d) then return {} end
 local ok,rows=pcall(function() return (make(d)) end)
 return ok and rows or {}
end
function M.buy(d,i)
 local confirm=armed
 armed=nil
 if type(d)~="table" or type(i)~="number" or i%1~=0 or i<1 then return false,"Choose a row" end
 if not M.valid(d) then return false,"Check garage records" end
 local backup=clone(d.sheets900)
 local ok,done,msg=pcall(function()
  local rows,ops=make(d)
  if not ops[i] then return false,"Choose a row" end
  return ops[i](confirm,"delete:"..tostring(rows[i].name)..":"..tostring(rows[i].spec))
 end)
 if ok and done and M.valid(d) then return true,msg end
 d.sheets900=backup
 armed=nil
 return false,ok and not done and msg or "Change rolled back"
end

-- Chart ---------------------------------------------------------------------
function M.chart(d)
 local out={rpm={},sae=true,sheets={}}
 for i,x in ipairs(GRID) do out.rpm[i]=x end
 if type(d)~="table" or not M.valid(d) or not d.sheets900 then return out end
 local r=d.sheets900
 out.sae=r.sae
 for _,s in ipairs(r.sheets) do
  if s.shown then
   local k=r.sae and s.cf or 1
   local c={name=s.name,whp={},wtq={},ehp={},etq={},afr={},timing={},cf=s.cf,loss=s.sum.loss or 0,
    avg=r1(s.sum.avg*k),lo=s.sum.lo,hi=s.sum.hi,shifts=clone(s.shifts),temp=s.atmo.temp,baro=s.atmo.baro,humidity=s.atmo.humidity}
   for i,x in ipairs(GRID) do
    c.whp[i]=r1(at(s.wheel,x,"hp")*k)
    c.wtq[i]=r1(at(s.wheel,x,"nm")*k)
    c.ehp[i]=r1(at(s.engine,x,"hp"))
    c.etq[i]=r1(at(s.engine,x,"nm"))
    local live=s.tune and (c.etq[i]>0 or c.wtq[i]>0)
    c.afr[i]=live and s.tune.afr or 0
    c.timing[i]=live and r1(timing(s.tune,x)) or 0
   end
   out.sheets[#out.sheets+1]=c
  end
 end
 return out
end
function M.onExtensionUnloaded() armed=nil end
M.onClientEndMission=M.onExtensionUnloaded
return M
