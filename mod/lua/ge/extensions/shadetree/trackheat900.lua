-- Track heat: sustained lateral g and hot thin oil uncover the stock pickup.
-- Starvation drops oil pressure and spins rod bearings through shadetree_health.
-- A baffled pan, bought here and hung by hand on the engine stand, holds oil
-- at the pickup. Brakes are owned by running600 (wear) and racing (fade).
-- Owns business.trackheat900 only. Legacy saves are valid when the record is nil.
local M={}
local fmt,min,max,floor,sqrt,abs=string.format,math.min,math.max,math.floor,math.sqrt,math.abs
local PRICE=189
local FULL=5 -- quarts, matches bottom.act fill
local live={g=0,s=0} -- oil temperature and slosh, never saved
local bound -- car and engine reported by the live vitals, never saved
local armed -- confirmation ticket, never saved

local function num(x,a,b) return type(x)=="number" and x==x and x>=a and x<=b end
local function int(x,a,b) return num(x,a,b) and x%1==0 end
local function clip(x) return min(1,max(0,x)) end
local function clone(t)
 if type(t)~="table" then return t end
 local u={}
 for k,v in pairs(t) do u[k]=clone(v) end
 return u
end

function M.valid(r)
 if r==nil then return true end
 if type(r)~="table" or r.v~=1 then return false end
 for _,k in ipairs({"owned","fitted"}) do if r[k]~=nil and type(r[k])~="boolean" then return false end end
 if r.fitted and not r.owned then return false end
 if not int(r.events,0,1e9) or not num(r.seconds,0,1e9) or not num(r.dose,0,1) then return false end
 if not num(r.peakT,0,400) or not num(r.peakG,0,5) or not num(r.worst,0,100) then return false end
 return true
end
local function blank() return {v=1,events=0,seconds=0,dose=0,peakT=0,peakG=0,worst=0} end
-- business table, then record: nil none yet, false damaged.
local function book(d)
 local b=type(d)=="table" and type(d.business)=="table" and d.business or nil
 if not b then return end
 if not M.valid(b.trackheat900) then return b,false end
 return b,b.trackheat900
end
local function bolted(p)
 if type(p)~="table" then return false end
 for i=1,#p do if p[i]~=3 then return false end end
 return #p>0
end
-- Baffle only works when the pan is on and every bolt is at torque.
function M.fitted(d)
 local _,r=book(d)
 local bt=type(d)=="table" and d.bottom
 return r and r.fitted==true and type(bt)=="table" and bt.pan==true and bolted(bt.panBolt) or false
end
-- Pickup uncovers above this sustained g. Low level and thin oil lower it.
local function threshold(d,T)
 local bt=type(d)=="table" and type(d.bottom)=="table" and d.bottom or {}
 local oil=num(bt.oil,0,FULL) and bt.oil or FULL
 return (M.fitted(d) and 1.25 or .88)-.14*(FULL-oil)-.12*clip((T-230)/60)
end

-- Live -----------------------------------------------------------------------
-- Call every frame while driving. lateralG in g, rpm, brake pedal 0..1, speed m/s.
local function step(d,dt,lateralG,rpm,brake,speed,native)
 if type(d)~="table" or not num(dt,0,1) then return end
 local g=num(lateralG,-5,5) and abs(lateralG) or 0
 rpm=num(rpm,0,12000) and rpm or 0
 brake=num(brake,0,1) and brake or 0
 speed=num(speed,0,150) and speed or 0
 local running=rpm>=400
 local T=live.T or 190
 -- Sump settles on rpm and corner load, ram air through the grille pulls it down.
 local target=running and max(160,190+100*(rpm/6500)^2+30*min(1,live.g)-.6*max(0,speed-20)) or 90
 T=T+(target-T)*min(1,dt/(running and 90 or 600))
 live.T=T
 -- Oil follows a 1.2 s blend of cornering and hard braking, not single spikes.
 local load=sqrt(g*g+(.85*brake)^2)
 live.g=live.g+(load-live.g)*min(1,dt/1.2)
 local bt=type(d.bottom)=="table" and d.bottom or nil
 local oil=bt and num(bt.oil,0,FULL) and bt.oil or FULL
 live.thr=threshold(d,T)
 local s=running and rpm>1200 and oil>0 and clip((live.g-live.thr)/.3) or 0
 live.s=s
 if s<=0 then live.on=false;return M.live() end
 local b,r=book(d)
 local rec=r~=false and b and (r and r or blank()) or nil
 if rec and not r then b.trackheat900=rec end
 if rec then
  if not live.on and s>.25 then rec.events=rec.events+1 end
  rec.seconds=rec.seconds+dt
  rec.peakT=max(rec.peakT,min(400,floor(T+.5)))
  rec.peakG=max(rec.peakG,min(5,floor(live.g*100+.5)/100))
 end
 if s>.25 then live.on=true end
 -- Bearing dose in damage points. About 3 per second fully starved at 6000 rpm.
 local dose=(rec and rec.dose or live.dose or 0)+s*(.6+2*(rpm/6000)^2)*(1+.6*clip((T-240)/60))*dt
 -- A bound car starves for real: its own pressure falls, so its own wear
 -- model does the damage and the dash shows it. Nothing is added here.
 if native then dose=rec and rec.dose or live.dose or 0 end
 local whole=floor(dose)
 if whole>0 and type(d.health)=="table" and shadetree_health and shadetree_health.seedFault then
  -- Oil slings away from the inside bank. Cycle cylinders on the starved bank.
  live.cyl=((live.cyl or 0)%4)+1
  local cyl=(lateralG or 0)>=0 and live.cyl or live.cyl+4
  local a=d.health.damage
  local now=min(100,(a and a[24+cyl] or 0)+whole)
  shadetree_health.seedFault(d,"bearing",cyl,now)
  if rec then rec.worst=max(rec.worst,now) end
 end
 dose=dose-whole
 if rec then rec.dose=min(.999,dose) else live.dose=dose end
 return M.live()
end
-- Race sessions call this with their own lateral reading. The street follower
-- below already covers a bound car, so the same corner never counts twice.
function M.tick(d,dt,lateralG,rpm,brake,speed)
 if bound and bound.d==d and bound.on and bound.age<.5 then return M.live() end
 return step(d,dt,lateralG,rpm,brake,speed)
end
function M.bind096(id,d,r)
 if type(d)~="table" or type(r)~="table" then return end
 if not bound or bound.id~=id or bound.d~=d then
  if bound then M.reset() end
  bound={id=id,d=d,sent=0}
 end
 bound.rpm,bound.age=tonumber(r.rpm) or 0,0
end
-- Cornering and braking load come from the car's own motion, on any road.
function M.onUpdate(_,dt)
 local b=bound
 if not b or not num(dt,1e-6,1) then return end
 b.age=b.age+dt
 local v=scenetree and scenetree.findObjectById(b.id)
 if b.age>1.5 or not v then bound=nil;return end
 local vel=v:getVelocity()
 local last,speed=b.vel,vel:length()
 b.vel=vel;b.on=true
 local side,slow=0,0
 if last and dt<=.2 and (vel-last):length()<=dt*60+2 then
  local f=v:getDirectionVector()
  local h=sqrt(f.x*f.x+f.y*f.y)
  if h>.1 then
   side=((vel.x-last.x)*f.y-(vel.y-last.y)*f.x)/h/dt/9.81
   slow=-((vel.x-last.x)*f.x+(vel.y-last.y)*f.y)/h/dt/9.81
  end
 end
 local k=min(1,dt/.15)
 b.side=(b.side or 0)+(max(-5,min(5,side))-(b.side or 0))*k
 b.slow=(b.slow or 0)+(max(0,min(1,slow))-(b.slow or 0))*k
 step(b.d,dt,b.side,b.rpm,b.slow,speed,true)
 local s=floor(live.s*20+.5)/20
 if s~=b.sent then
  b.sent=s
  v:queueLuaCommand(fmt("if stgCarb and stgCarb.pickup096 then stgCarb.pickup096(%.2f) end",s))
 end
end
function M.live()
 return {oilT=live.T and floor(live.T+.5),g=floor(live.g*100+.5)/100,thr=live.thr,starve=live.s,
  pressure=1-.85*live.s}
end
-- Scale any oil pressure reading by the live pickup state.
-- A bound car already reports the starved pressure itself.
function M.pressure(psi)
 if bound and bound.on then return psi end
 return num(psi,0,1e3) and psi*(1-.85*live.s) or psi
end
function M.reset() live={g=0,s=0} end

function M.fault(d)
 local _,r=book(d)
 if r==false then return "Check track oil records" end
 if live.s>.25 then return "Oil pressure dropping in the corner / lift" end
 if live.T and live.T>=275 then return "Oil over 275 °F / back off and cool down" end
 if r and r.events>0 and not M.fitted(d) then
  return r.fitted and "Tighten the baffled pan bolts" or "Oil pressure flicker in long corners / baffled pan advised"
 end
end

-- Laptop ---------------------------------------------------------------------
-- Rows 1 buy pan, 2 swap pan, 3 oil log, 4 clear log.
function M.rows(d)
 local b,r=book(d)
 if not b then return {} end
 local t={}
 local function row(name,spec,tip,action,lines,price)
  t[#t+1]={name=name,spec=spec,tip=tip,action=action,mesh="crankshaft",lines=lines,price=price,value=price and "$"..price or nil}
 end
 if r==false then
  row("Track oil","Check garage records","The track oil record could not be read. Nothing will be changed.","Locked")
  return t
 end
 local owned,fitted=r and r.owned,r and r.fitted
 row("Baffled oil pan",owned and "On the shelf" or "Trap doors   /   windage tray   /   5 qt",
  "Hinged trap doors keep oil around the pickup in long corners. Holds about 1.25 g sustained instead of 0.88 g.",
  owned and "Owned" or "Buy",nil,not owned and PRICE or nil)
 row("Pan on the engine   "..(fitted and "Baffled" or "Stock"),"Engine stand   /   pan off   /   swap by hand",
  "With the engine on the stand and the pan removed, choose which pan goes back on. Then fit gasket, pan and tighten every bolt.",
  not owned and "Buy the pan first" or fitted and "Swap to stock" or "Swap to baffled")
 local T=live.T and floor(live.T+.5)
 local lines={
  fmt("Oil now   %s   /   sustained %.2f g   /   pickup holds %.2f g",T and T.." °F" or "engine cold",live.g,threshold(d,live.T or 190)),
  fmt("Starvation events   %d   /   %.1f s total",r and r.events or 0,r and r.seconds or 0),
  fmt("Peak oil   %d °F   /   peak load %.2f g",r and r.peakT or 0,r and r.peakG or 0),
  M.fitted(d) and "Baffled pan fitted and tight." or "Stock pan. Long sweepers above 0.88 g flicker the pressure."}
 row("Track oil log",fmt("%d events   /   peak %d °F",r and r.events or 0,r and r.peakT or 0),
  "Hot thin oil and low level uncover the pickup sooner. Read only.","Overview",lines)
 row("Clear oil log","Events   /   peaks","Resets the pressure log. The engine keeps whatever wear it has.",armed and "Confirm clear" or "Clear log")
 return t
end
-- Every change commits whole or not at all.
function M.buy(d,i)
 local confirm=armed
 armed=nil
 if not int(i,1,4) then return false,"Choose a row" end
 local b,r=book(d)
 if not b then return false,"Open a workshop first" end
 if r==false then return false,"Check garage records" end
 if i==3 then
  return true,fmt("Track oil   /   %d events   /   peak %d °F",r and r.events or 0,r and r.peakT or 0)
 end
 local old=b.trackheat900
 local cost
 local ok,done,msg=pcall(function()
  local n=old and clone(old) or blank()
  if i==1 then
   if n.owned then return false,"Already on the shelf" end
   if b.economy and not (num(b.cash,PRICE,1e12)) then return false,"Insufficient cash" end
   n.owned=true;cost=PRICE
   b.trackheat900=n
   return true,"Baffled oil pan on the shelf   /   swap it on the engine stand"
  elseif i==2 then
   if not n.owned then return false,"Buy the baffled pan first" end
   if type(d.service)~="table" or d.service.stage~="stand" then return false,"Set engine on stand first" end
   if type(d.bottom)~="table" or d.bottom.pan then return false,"Remove the oil pan first" end
   n.fitted=not n.fitted or nil
   b.trackheat900=n
   return true,(n.fitted and "Baffled" or "Stock").." pan ready   /   fit gasket, pan and tighten the bolts"
  end
  if not old then return false,"No log to clear" end
  if not confirm then armed=true;return true,"Press again to clear the oil log" end
  n.events,n.seconds,n.dose,n.peakT,n.peakG,n.worst=0,0,0,0,0,0
  b.trackheat900=n
  return true,"Oil log cleared"
 end)
 if ok and done and M.valid(b.trackheat900) then
  if cost then
   if shadetree_business and shadetree_business.post700 then
    local cash,journal=b.cash,clone(b.journal)
    local paid,result=pcall(shadetree_business.post700,d,b,"Baffled oil pan",-cost)
    if not paid or result==false then b.cash,b.journal,b.trackheat900=cash,journal,old;return false,"Purchase rolled back" end
   elseif b.economy then b.cash=b.cash-cost end
  end
  return true,msg
 end
 b.trackheat900=old
 armed=nil
 return false,ok and msg or "Change rolled back"
end

function M.onExtensionUnloaded() M.reset();armed=nil;bound=nil end
M.price=PRICE
M.onClientEndMission=M.onExtensionUnloaded
return M
