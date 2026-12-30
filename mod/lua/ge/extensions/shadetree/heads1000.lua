-- Cylinder head bench. A head is only worked on once it is off the engine.
-- Each bank has its own bench with 8 valves and 8 springs (retainers and
-- keepers travel with the spring). Bench heads stay counted in top.stock, so
-- the rack and order ledger are untouched. Per-engine record d.heads1000 is
-- optional; nil means no bench work yet and stock springs on both banks.
--   bench1/bench2 {sku=6..11, valve={8}, spring={8}, perf=true|nil}
--   perf1/perf2   true when the fitted head carries performance springs
-- 0.16.0 fields, all optional and only offered while heads160 is loaded:
--   quick=true, bench.pack|packN 2 or 4, bench.rocker|rockerN 2 or 3
local M={}
local fmt=string.format
local NAMES={"Factory iron","Street alloy","Competition alloy"}
local PACK,LABOR=189,95
M.FLOAT=400
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
local function on(d,b) return d.top.head[b]~=0 end
local function fill(x) local a={} for i=1,8 do a[i]=x end return a end
local function builds() return shadetree_heads160 end

local function bench(e,b)
 local h=e.heads1000
 return h and not on(e,b) and h["bench"..b] or nil
end
-- A head set down by hand has left the rack counts. Keep its spring
-- hardware attached and don't put a second casting in the cradle.
local function loose(d,b)
 local c=d.carry1000
 if type(c)=="table" and type(c.items)=="table" then
  for _,v in pairs(c.items) do
   if type(v)=="table" and v.k=="head" and v.n==b and v.sku and v.refit then return v end
  end
 end
end
local OFF="Pick up the detached head to return it to the stand"
-- Rack heads sent out on a machine700 work order are not in the shop.
local function away(d)
 local W=shadetree_machine700
 if not (W and W.busy) then return false end
 local busy,_,pieces=W.busy(d)
 return busy==true and type(pieces)=="table" and pieces.heads==true
end
local AWAY="Heads are at the machine shop"
-- Stock left after the other bench has claimed its head.
local function free(d,sku,b)
 local o=bench(d,3-b)
 return d.top.stock[sku]-((o and o.sku==sku and not loose(d,3-b)) and 1 or 0)
end
-- Head the bench would take from the rack: the selected head, else the first owned.
local function load(d,b)
 local t=d.top
 local function make(sku)
  local full=sku<=8
  return {sku=sku,valve=fill(full),spring=fill(full)}
 end
 if int(t.selected,6,11) and free(d,t.selected,b)>0 then return make(t.selected) end
 for sku=6,11 do if free(d,sku,b)>0 then return make(sku) end end
end
local function view(d,b)
 if not loose(d,b) then return bench(d,b) or load(d,b) end
end
local function count(B,k) local n=0 for i=1,8 do if B[k][i] then n=n+1 end end return n end

local function list8(a)
 if type(a)~="table" then return false end
 for k,v in pairs(a) do if not int(k,1,8) or type(v)~="boolean" then return false end end
 return #a==8
end
-- Spring pack 2|4 never sits beside perf, and race springs need screw-in studs.
local function grade(perf,pack,rocker)
 if pack~=nil and (pack~=2 and pack~=4 or perf) then return false end
 if rocker~=nil and rocker~=2 and rocker~=3 then return false end
 return pack~=4 or rocker~=nil
end
local function one(e)
 local h=e.heads1000
 if h==nil then return true end
 if type(h)~="table" or type(e.top)~="table" or type(e.top.head)~="table" or type(e.top.stock)~="table" then return false end
 if h.quick~=nil and h.quick~=true then return false end
 for b=1,2 do
  local p=h["perf"..b]
  if p~=nil and type(p)~="boolean" then return false end
  if not grade(p,h["pack"..b],h["rocker"..b]) then return false end
  local B=h["bench"..b]
  if B~=nil then
   if type(B)~="table" or not int(B.sku,6,11) or not list8(B.valve) or not list8(B.spring) then return false end
   if B.perf~=nil and B.perf~=true then return false end
   if not grade(B.perf,B.pack,B.rocker) then return false end
   if B.seats140~=nil then
    if type(B.seats140)~="table" or #B.seats140~=4 then return false end
    for j,n in pairs(B.seats140) do if not int(j,1,4) or not int(n,-1,3) then return false end end
   end
   for i=1,8 do if B.spring[i] and not B.valve[i] then return false end end
  end
 end
 return true
end
-- A bench whose head left the rack (sold, salvaged, fitted elsewhere) is
-- dropped, so its springs never reappear on a later casting of that type.
-- Bench 1 keeps the claim when both benches name the last head.
local function prune(e)
 local h=e.heads1000
 if h==nil then return end
 for b=1,2 do
  local B=h["bench"..b]
  if B then
   local o=b==2 and not loose(e,1) and bench(e,1)
   local need=(o and o.sku==B.sku) and 2 or 1
   local held=loose(e,b)
   if on(e,b) or ((not held or held.sku~=B.sku) and (e.top.stock[B.sku] or 0)<need) then h["bench"..b]=nil end
  end
 end
end
-- Checks the active engine and every stored engine on the rack.
function M.valid(d)
 if type(d)~="table" or not one(d) then return false end
 if type(d.rack)=="table" then
  for _,e in pairs(d.rack) do if type(e)=="table" and not one(e) then return false end end
  for _,e in pairs(d.rack) do if type(e)=="table" then prune(e) end end
 end
 prune(d)
 return true
end
local function ensure(d)
 d.heads1000=d.heads1000 or {}
 return d.heads1000
end
local function usable(d)
 return M.valid(d) and type(d.top)=="table" and type(d.top.head)=="table"
end

-- Spring and rocker words for a bench head (b nil) or fitted bank b.
local function hardware(x,b)
 local k=b or ""
 local perf,pack,rocker=x["perf"..k],x["pack"..k],x["rocker"..k]
 local X=builds()
 local s=perf and "performance" or pack and (X and X.PACKS[pack] and X.PACKS[pack][1] or "upgraded") or "stock"
 local r=rocker and X and X.ROCKERS[rocker] and "   /   "..X.ROCKERS[rocker][1].." rockers" or ""
 return s,r
end
function M.label(d,b)
 if not usable(d) or not int(b,1,2) then return "Head "..tostring(b) end
 local h=d.heads1000 or {}
 local t=d.top
 if on(d,b) then
  local s,r=hardware(h,b)
  return fmt("Head %d fitted   /   %s   /   %s springs%s",b,NAMES[t.head[b]] or "Head",s,r)
 end
 if away(d) then return fmt("Bench %d empty   /   %s",b,AWAY:lower()) end
 local B=view(d,b)
 if not B then return fmt("Bench %d empty   /   no head on the rack",b) end
 local s,r=hardware(B)
 local X=builds()
 return fmt("Bench %d   /   %s%s   /   valves %d/8   /   springs %d/8 %s%s%s",b,NAMES[(B.sku-6)%3+1],X and B.sku>=9 and ", bare casting" or "",
  count(B,"valve"),count(B,"spring"),s,r,X and X.quick(d) and "   /   quick assembly" or "")
end

function M.has(d,b,slot,kind)
 if not usable(d) or not int(b,1,2) or not int(slot,1,8) or (kind~="valve" and kind~="spring") then return false end
 if on(d,b) then return d.top[kind][(b-1)*8+slot]==true end
 local B=not away(d) and view(d,b)
 return B and B[kind][slot]==true or false
end
-- Head sku sitting in cradle b, or nil when it is fitted, away or none is racked.
function M.sku(d,b)
 if not usable(d) or not int(b,1,2) or on(d,b) or away(d) then return nil end
 local B=view(d,b)
 return B and B.sku
end

-- Gates head install. A fitted head always passes.
function M.ready(d,b)
 if not usable(d) or not int(b,1,2) then return false,"Invalid head records" end
 if on(d,b) then return true,"Head "..b.." fitted" end
 if loose(d,b) then return false,OFF end
 if away(d) then return false,AWAY end
 local B=view(d,b)
 if not B then return false,"Select an owned head" end
 if free(d,B.sku,b)<1 then return false,"Bench "..b.." head is no longer on the rack" end
 for i=1,8 do
  if not B.valve[i] then return false,fmt("Fit valve %d on bench %d",i,b) end
  if not B.spring[i] then return false,fmt("Fit spring %d on bench %d",i,b) end
 end
 return true,"Bench "..b.." head ready"
end

function M.turn(d,b,slot,kind)
 if not usable(d) or not int(b,1,2) then return false,"Invalid head records" end
 if on(d,b) then return false,"Pull head "..b.." to the bench first" end
 if loose(d,b) then return false,OFF end
 if away(d) then return false,AWAY end
 if kind=="load" then
  local old=bench(d,b)
  if old and old.seats140 then return false,"Refit the head with its plugs before changing castings" end
  if old and old.perf then return false,"Fit the performance head on bench "..b.." first" end
  if old and (old.pack or old.rocker) then return false,"Fit the upgraded head on bench "..b.." first" end
  local B=load(d,b)
  if not B then return false,"No head on the rack" end
  ensure(d)["bench"..b]=B
  return true,M.label(d,b)
 end
 if not int(slot,1,8) or (kind~="valve" and kind~="spring") then return false,"Unknown bench target" end
 local B=view(d,b)
 if not B then return false,"No head on the rack" end
 local X=builds()
 local msg
 if X and X.quick(d) then
  local ok
  ok,msg=X.row(B,b,slot,kind)
  if not ok then return false,msg end
 else
  if kind=="valve" and B.spring[slot] then return false,"Remove spring "..slot.." first" end
  if kind=="spring" and not B.valve[slot] then return false,"Fit valve "..slot.." first" end
  B[kind][slot]=not B[kind][slot]
  msg=fmt("Bench %d %s %d %s",b,kind=="valve" and "valve" or "spring + retainer",slot,B[kind][slot] and "fitted" or "removed")
 end
 ensure(d)["bench"..b]=B
 if M.ready(d,b) then msg=msg.."   /   head "..b.." ready to fit" end
 return true,msg
end

-- Bench interface for heads160.
local I={view=view,free=free,away=away,on=on,ensure=ensure,count=count,fill=fill,AWAY=AWAY,label=M.label}

-- Fixed rows: per bench, spring pack, shop assembly, shop performance build.
-- heads160 appends its rows after these six while it is loaded.
local JOBS={
 {"Performance spring pack",PACK,"Eight dual springs with chromoly retainers and keepers. Remove all springs on the bench, then fit by hand."},
 {"Machine shop assembly",LABOR,"The shop fits every valve and spring on the bench head with its current pack."},
 {"Machine shop performance build",PACK+LABOR,"Matched performance pack fitted and checked for installed height by the shop."}
}
function M.rows(d)
 local rows={}
 for j,job in ipairs(JOBS) do
  for b=1,2 do
   rows[#rows+1]={name=job[1].."  /  bench "..b,label=job[1],price=job[2],value="$"..job[2],mesh="head"..b,action="Buy",
    spec=M.label(d,b),tip=job[3].." Performance springs add "..M.FLOAT.." rpm before float when fitted on both banks.",
    lines={job[1],M.label(d,b),fmt("Valve float %+d rpm with both banks on performance springs",M.FLOAT)}}
  end
 end
 local X=builds()
 if X then for _,r in ipairs(X.rows(d,I)) do rows[#rows+1]=r end end
 return rows
end
function M.buy(d,i)
 local r=M.rows(d)[i]
 if not r then return false,"Choose a job" end
 if not usable(d) then return false,"Check garage records" end
 if i>#JOBS*2 then return builds().buy(d,i-#JOBS*2,I) end
 local job,b=math.floor((i-1)/2)+1,(i-1)%2+1
 if loose(d,b) then return false,OFF end
 if on(d,b) then return false,"Pull head "..b.." to the bench first" end
 if away(d) then return false,AWAY end
 local B=view(d,b)
 if not B then return false,"No head on the rack for bench "..b end
 if free(d,B.sku,b)<1 then return false,"Bench "..b.." head is no longer on the rack" end
 if job~=2 and B.perf then return false,"Bench "..b.." already has performance springs" end
 if job==1 and count(B,"spring")>0 then return false,"Remove the springs on bench "..b.." first" end
 if job==2 and M.ready(d,b) then return false,"Bench "..b.." head is already assembled" end
 local biz=shadetree_business.ensure(d)
 if biz.economy and biz.cash<r.price then return false,"Insufficient cash" end
 if job~=2 then B.perf,B.pack=true,nil end
 if job~=1 then B.valve,B.spring=fill(true),fill(true) end
 ensure(d)["bench"..b]=B
 shadetree_business.post700(d,biz,r.name,-r.price)
 return true,job==1 and "Performance springs on bench "..b.."   /   fit them by hand" or "Head "..b.." assembled   /   ready to fit"
end

-- Valve float rpm change with both heads fitted. Without heads160 only the
-- performance pack on both banks counts. With it the weaker bank sets float
-- and the result can be negative.
function M.float(d)
 local h=usable(d) and d.heads1000
 if not (h and on(d,1) and on(d,2)) then return 0 end
 local X=builds()
 if X then return X.float(d,h) end
 if h.perf1 and h.perf2 then return M.FLOAT end
 return 0
end
-- Fractional power change at rpm from spring friction and rocker lift.
-- Zero for old saves and whenever heads160 is not loaded.
function M.trim(d,rpm)
 local X=builds()
 local h=X and type(rpm)=="number" and usable(d) and d.heads1000
 if not (h and on(d,1) and on(d,2)) then return 0 end
 return X.trim(d,h,rpm)
end

-- top.lua hooks.
-- pick: call when fitting head b. Returns the sku to fit, or nil,reason.
-- On success the bench is cleared and the spring and rocker grade follow the head.
function M.pick(d,b)
 local ok,why=M.ready(d,b)
 if not ok then return nil,why end
 local B=view(d,b)
 local h=ensure(d)
 if B.seats140 then
  local s=d.spark
  for j,level in ipairs(B.seats140) do
   local i=(b-1)*4+j
   s.plugs[i]=level>=0
   if s.seat then s.seat[i]=math.max(0,level) end
  end
 end
 h["bench"..b]=nil
 h["perf"..b],h["pack"..b],h["rocker"..b]=B.perf,B.pack,B.rocker
 return B.sku
end
-- 1.9.5: another head goes on while the one that came off lies in the garage.
-- The old head's springs are kept in h.kept195[bank] until it is refitted. Its
-- plugs move over finger loose, because a loose head gives them no other way out.
function M.fitOther195(d,b,sku,refit)
 local h=ensure(d)
 local old,kept=h["bench"..b],h.kept195 and h.kept195[tostring(b)]
 local B=refit and kept and kept.sku==sku and kept or nil
 if old and old.seats140 then
  local s=d.spark
  for j,level in ipairs(old.seats140) do
   local i=(b-1)*4+j
   s.plugs[i]=level>=0
   if s.seat then s.seat[i]=0 end
  end
  old.seats140=nil
 end
 if old then h.kept195=h.kept195 or {};h.kept195[tostring(b)]=old
 elseif B then h.kept195[tostring(b)]=nil end
 h["bench"..b]=nil
 h["perf"..b],h["pack"..b],h["rocker"..b]=B and B.perf,B and B.pack,B and B.rocker
end
-- The head in hand is not the one the bench holds for this bank.
function M.other195(d,b,sku,refit)
 if away(d) then return false end
 local B=d.heads1000 and d.heads1000["bench"..b]
 return loose(d,b)~=nil or B~=nil and (B.sku~=sku or not refit)
end
function M.away195(d) return away(d) end
-- off: call after the head is racked as sku and before top clears valves.
-- The head lands on bench b exactly as it came off.
function M.off(d,b,sku)
 local h=ensure(d)
 local t=d.top
 local B={sku=sku,valve={},spring={},perf=h["perf"..b] or nil,pack=h["pack"..b],rocker=h["rocker"..b]}
 -- The casting keeps the actual thread depths, including zero. The
 -- bank's existing ignition tags and damage slots stay reserved for it.
 local s=d.spark
 if s and s.plugs then
  for j=1,4 do
   local i=(b-1)*4+j
   if s.plugs[i] then
    B.seats140=B.seats140 or {-1,-1,-1,-1}
    B.seats140[j]=s.seat and s.seat[i] or 3
    s.plugs[i]=false
    if s.seat then s.seat[i]=0 end
   end
  end
 end
 for i=1,8 do
  B.valve[i]=t.valve[(b-1)*8+i]==true
  B.spring[i]=B.valve[i] and t.spring[(b-1)*8+i]==true
 end
 h["bench"..b],h["perf"..b],h["pack"..b],h["rocker"..b]=B,nil,nil,nil
end
return M
