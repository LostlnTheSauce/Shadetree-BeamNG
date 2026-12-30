-- The project keeps the float level. Break-in went in 0.98: progress stays in
-- the packet and old saves, always full. Everything else
-- comes from the connected car. No synthetic time elapses while parked.
local M={}
local floor,min,max=math.floor,math.min,math.max
local live=setmetatable({},{__mode="k"})
local function number(x,n) return type(x)=="number" and x>=0 and x<=n end
function M.valid(s)
 return s==nil or type(s)=="table" and number(s.rev,2147483646) and s.rev%1==0 and s.rev>0
  and number(s.bowl,100) and number(s.progress,100) and number(s.wear,100)
end
local function initial(d)
 if d.fire270 then return d.fire270 end
 local b=d.business or {}
 local fresh=(b.careerSlot==4 or b.careerSlot==7 or b.careerSlot==10)
    and (b.learning210 or {}).fired~=d.serial and (d.meters806 or 0)==0
    and (d.bottom.wear or 0)<1
 return {rev=1,bowl=fresh and 0 or 100,progress=100,wear=0}
end
function M.drain(d)
 local f=initial(d)
 f.rev=f.rev%2147483646+1
 f.bowl=0
 d.fire270=f
 live[d]=nil
end
-- New pistons or a cam start with an empty float bowl and no old wear note.
function M.fresh(d)
 M.drain(d)
 d.fire270.progress=100
 d.fire270.wear=0
end
function M.reading(d)
 local r=live[d]
 if r and r.serial==d.serial and r.rev==initial(d).rev then return r end
end
function M.compression(d,cyl)
 local check=shadetree_health and shadetree_health.diagnostic
 if check and type(cyl)=="number" and cyl>=1 and cyl<=8 and cyl%1==0 then
  return check(d,cyl).psi or 0
 end
 return 0
end
-- Index by plug, not distributor tower. A crossed lead still flashes.
-- The second result tells the diagnostic whether that spark is on time.
function M.spark(d,cyl,stand062)
 local s=d.spark
 if not s or not s.plugs[cyl] or not s.dist or not s.rotor or not s.cap then return false,false end
 if not s.coil and not (shadetree_street120 and shadetree_street120.coil(d)) then return false,false end
 -- The run stand has independent supply leads and a portable ignition loom.
 if not (stand062 and d.service and d.service.stage=="stand") then
  local sys=d.systems
  if sys and (sys.fitted.battery==0 or not sys.links.ground or not sys.links.positive or sys.charge<2) then return false,false end
  if d.service and d.service.links and d.service.links.harness==false then return false,false end
 end
 for tower,n in ipairs(s.wires) do
  if n==cyl then
   if shadetree_phase260 then return true,shadetree_phase260.routed(d,cyl) end
   return true,tower==cyl
  end
 end
 return false,false
end
-- Permit diagnosis at the fender without bypassing missing assembly parts.
-- The vehicle still receives the real fault and cannot start until repaired.
function M.canCrank(d,why,inspect)
 local a=shadetree_assembly
 if not a or not why or d.service.stage~="vehicle" or not a.manifold(d) or not a.installed(d) then return false end
 if why=="Cam timing out by two teeth" then
  -- Timing appears ahead of head checks in top.fault. Test the rest without
  -- moving the player's actual gears or touching his save.
  local q={}
  for k,v in pairs(d) do q[k]=v end
  q.top={}
  for k,v in pairs(d.top) do q.top[k]=v end
  q.top.offset=0
  return a.fault(q,inspect)>=0
 end
 if why=="No fuel supply" or why=="No fuel pressure" or a.lowCompression142 and why==a.lowCompression142(d) then return true end
 local dead,ignition=a.sparkStatus(d)
 return dead>=4 and ignition==why
end
local function pct(v) return floor(v*100+.5) end
-- No saved text is embedded in vehicle commands. All values are bounded
-- numbers. Retain this model's bank numbering used by health.diagnostic.
function M.packet(d,cr)
 if not d.service or d.service.stage~="vehicle" then live[d]=nil;return "nil" end
 local f=initial(d)
 local phase=shadetree_phase260 and shadetree_phase260.state(d) or {}
 local carb=d.meter900 and shadetree_assembly and d.meter900[shadetree_assembly.installed(d)]
 if carb and shadetree_efi120 and shadetree_efi120.installed(d) then carb=nil end
 local open=carb and (carb.bowl1 or carb.bowl2)
 local empty=open or d.links and d.links.fuel==false
 local t=d.tune or {}
 local split=math.abs((t.mixL or t.mix or 1.5)-(t.mixR or t.mix or 1.5))
 local p={f.rev,empty and 0 or pct(f.bowl),10000,pct(f.wear),phase.dead or 0,
    phase.ticks or 0,phase.tight or 0,phase.start==false and 1 or 0,open and 1 or 0,pct(split)}
 local h=shadetree_health
 local mask=0
 for i=1,8 do
  local press=h and h.diagnostic and h.diagnostic(d,i,cr,phase).psi or 0
  local s=d.spark
  if s and s.plugs then
   local seat=shadetree_assembly and shadetree_assembly.plugSeat and shadetree_assembly.plugSeat(d,i)
   if not s.plugs[i] then press=0 elseif seat and seat<3 then press=press*(.16+.19*seat) end
  end
  p[#p+1]=min(400,max(0,floor(press+.5)))
  for k=2*i-1,2*i do
   if shadetree_phase260 and d.service.rockers and d.service.rockers[k] and shadetree_phase260.preload(d,k)>0 then mask=mask+2^(k-1) end
  end
 end
 p[#p+1]=shadetree_phase260 and table.concat(shadetree_phase260.profile.order) or "15426378"
 p[#p+1]=mask
 return string.format("%q",table.concat(p,","))
end
-- Validate the optional numeric trailer of the existing serial-checked
-- health packet before changing either wear or the stored fuel quantity.
function M.decode(d,p,n)
 if #p~=n+12 or p[n+1]~=270 or p[n+2]~=initial(d).rev then return end
 for i=3,12 do
  if p[n+i]>({10000,10000,10000,255,1000,30000,100,100,16,100})[i-2] then return end
 end
 local flags=p[n+6]
 local function bit(mask) return flags%(2*mask)>=mask end
 return {serial=d.serial,rev=p[n+2],bowl=p[n+3]/100,breakIn=p[n+4]/100,wear=p[n+5]/100,
    cranking=bit(1),running=bit(2),priming=bit(4),efi=bit(8),abuse=bit(16),
    noFuel=bit(32),blocked=bit(64),dry=bit(128),psi=p[n+7]/10,rpm=p[n+8],weak=p[n+9]*.01,
    uneven=p[n+10]*.01,ticks=p[n+11],rough=p[n+12]*.01}
end
function M.receive(d,r)
 local f=initial(d)
 live[d]=r
 if f.bowl==r.bowl and f.progress==r.breakIn and f.wear==r.wear then return false end
 f.bowl,f.progress,f.wear=r.bowl,r.breakIn,r.wear
 d.fire270=f
 return true
end
return M
