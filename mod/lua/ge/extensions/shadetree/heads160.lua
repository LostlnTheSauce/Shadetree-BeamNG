-- 0.16.0 head builds. Optional companion to heads1000, which delegates here
-- only while this extension is loaded. Every record stays in d.heads1000, so
-- saves without these fields read exactly as before:
--   quick=true               one E fits or removes a whole row of valves or springs
--   bench.pack / pack1,pack2 2 economy, 4 race (performance stays perf=true)
--   bench.rocker / rocker1,2 2 roller tip on screw-in studs, 3 1.60 full roller
-- Effects apply with both heads fitted. Float follows the weaker bank, power
-- trims average the two banks.
local M={}
local fmt=string.format
local function clamp(x) return math.max(0,math.min(1,x)) end
-- name, price, float rpm, power at 2400 rpm, power at 5300 rpm, tip
M.PACKS={
 {"stock",0,0,0,0,"Springs supplied with the head."},
 {"economy",79,-350,.005,.005,"Light single springs. Less friction everywhere, but the valves float 350 rpm sooner. Suits mild cams."},
 {"performance",189,400,0,0,"Eight dual springs with chromoly retainers and keepers."},
 {"race",259,750,-.012,-.006,"High seat load for big lobes. Costs friction, most of it at low speed. Needs screw-in studs."}
}
M.ROCKERS={
 {"pressed studs",0,0,0,0,"Factory 1.50 stamped arms on pressed studs."},
 {"roller tip",149,0,.004,.004,"Machine shop fits screw-in studs, guide plates and 1.50 roller tip arms. Less friction and holds race springs."},
 {"1.60 roller",289,-200,.002,.022,"Machine shop fits screw-in studs and 1.60 full roller arms. More lift for top end power, less spring margin."}
}
-- Laptop rows after the six heads1000 rows: quick toggle, then per bench pairs.
local JOBS={
 {"Economy spring pack","pack",2},
 {"Race spring pack","pack",4},
 {"Roller tip rocker studs","rocker",2},
 {"1.60 roller rocker conversion","rocker",3},
 {"Bench casting","casting"}
}

function M.quick(d)
 return type(d)=="table" and type(d.heads1000)=="table" and d.heads1000.quick==true
end
function M.upgraded(B) return B.perf==true or B.pack~=nil or B.rocker~=nil end

-- Quick assembly on a bench head. The aimed slot sets the direction.
function M.row(B,b,slot,kind)
 local on=not B[kind][slot]
 if kind=="spring" and on and not B.valve[slot] then return false,"Fit valve "..slot.." first" end
 if kind=="valve" and not on then
  for i=1,8 do if B.spring[i] then return false,"Remove the springs on bench "..b.." first" end end
 end
 local n=0
 for i=1,8 do
  if B[kind][i]~=on and (kind=="valve" or not on or B.valve[i]) then B[kind][i]=on;n=n+1 end
 end
 return true,fmt("Bench %d   %d %s %s",b,n,kind=="valve" and "valves" or "springs + retainers",on and "fitted" or "removed")
end

-- Spring and rocker grade on a fitted bank.
local function grade(h,b)
 return h["perf"..b] and 3 or h["pack"..b] or 1,h["rocker"..b] or 1
end
-- A catalog spring set or rocker rail swapped on the car replaces the bench parts.
local function catalog(d,k)
 local p=d.performance
 return type(p)=="table" and type(p.fitted)=="table" and type(p.fitted[k])=="number" and p.fitted[k]>1
end
local function parts(d,h,b)
 local s,r=grade(h,b)
 -- The 0.10 performance pack keeps its bonus alongside catalog springs.
 local S=(catalog(d,"spring") and s~=3) and M.PACKS[1] or M.PACKS[s] or M.PACKS[1]
 local R=catalog(d,"rocker") and M.ROCKERS[1] or M.ROCKERS[r] or M.ROCKERS[1]
 return S,R
end
function M.float(d,h)
 local low
 for b=1,2 do
  local S,R=parts(d,h,b)
  local x=S[3]+R[3]
  low=low and math.min(low,x) or x
 end
 return low
end
-- Fractional power change at rpm. Positive is more power.
function M.trim(d,h,rpm)
 local high=clamp((rpm-2400)/2900)
 local sum=0
 for b=1,2 do
  local S,R=parts(d,h,b)
  sum=sum+S[4]+(S[5]-S[4])*high+R[4]+(R[5]-R[4])*high
 end
 return sum/2
end

local function effect(x)
 return fmt("Float %+d rpm   /   power %+.1f%% at 2,400   /   %+.1f%% at 5,300",x[3],x[4]*100,x[5]*100)
end
-- I is the heads1000 bench interface.
function M.rows(d,I)
 local h=type(d)=="table" and type(d.heads1000)=="table" and d.heads1000 or {}
 local rows={{name="Quick assembly",label="Quick assembly",value=h.quick and "On" or "Off",mesh="head1",action=h.quick and "Turn off" or "Turn on",
  spec=h.quick and "E fits or removes a whole row of valves or springs" or "E fits or removes one valve or spring",
  tip="One E at any valve or spring works the whole row on that head, on the bench or the car. Valves before springs. Opens the head bench for this engine.",
  lines={"Quick assembly",h.quick and "On" or "Off","Valves first, then springs"}}}
 for _,job in ipairs(JOBS) do
  for b=1,2 do
   local spec=I.label(d,b)
   if job[2]=="casting" then
    rows[#rows+1]={name=job[1].."  /  bench "..b,label=job[1],value="Next head",mesh="head"..b,action="Swap",spec=spec,
     tip="Choose between the assembled and bare heads on the rack. A bare casting comes with its eight valves and springs loose.",
     lines={job[1],spec,"Assembled heads are ready to fit. Bare heads build on the bench."}}
   else
    local x=(job[2]=="pack" and M.PACKS or M.ROCKERS)[job[3]]
    rows[#rows+1]={name=job[1].."  /  bench "..b,label=job[1],price=x[2],value="$"..x[2],mesh="head"..b,action="Buy",spec=spec,
     tip=x[6]..(job[2]=="pack" and " Remove all springs on the bench, then fit by hand." or "")..
      " Valve float follows the weaker bank. Upgrade both heads to match.",
     lines={job[1],spec,effect(x)}}
   end
  end
 end
 return rows
end

-- Next owned casting for bench b, assembled or bare.
local function casting(d,b,B,I)
 if M.upgraded(B) then return false,"Fit the upgraded head on bench "..b.." first" end
 local pick
 for sku=6,11 do
  if sku~=B.sku and I.free(d,sku,b)>0 and (not pick or pick<B.sku and sku>B.sku) then pick=sku end
 end
 if not pick then return false,"No other head on the rack" end
 local full=pick<=8
 I.ensure(d)["bench"..b]={sku=pick,valve=I.fill(full),spring=I.fill(full)}
 return true,I.label(d,b)
end

-- j counts from the first row above. heads1000 has already checked the records.
function M.buy(d,j,I)
 local r=M.rows(d,I)[j]
 if not r then return false,"Choose a job" end
 if j==1 then
  local h=I.ensure(d)
  h.quick=not h.quick or nil
  return true,h.quick and "Quick assembly on   /   E fits or removes a whole row" or "Quick assembly off   /   E works one valve or spring"
 end
 local job,b=JOBS[math.floor((j-2)/2)+1],(j-2)%2+1
 if I.on(d,b) then return false,"Pull head "..b.." to the bench first" end
 if I.away(d) then return false,I.AWAY end
 local B=I.view(d,b)
 if not B then return false,"No head on the rack for bench "..b end
 if I.free(d,B.sku,b)<1 then return false,"Bench "..b.." head is no longer on the rack" end
 if job[2]=="casting" then return casting(d,b,B,I) end
 local n=job[3]
 if job[2]=="pack" then
  if B.pack==n then return false,"Bench "..b.." already has "..M.PACKS[n][1].." springs" end
  if I.count(B,"spring")>0 then return false,"Remove the springs on bench "..b.." first" end
  if n==4 and not B.rocker then return false,"Race springs need screw-in studs on bench "..b end
 elseif B.rocker==n then return false,"Bench "..b.." already has "..M.ROCKERS[n][1].." rockers" end
 local biz=shadetree_business.ensure(d)
 if biz.economy and biz.cash<r.price then return false,"Insufficient cash" end
 if job[2]=="pack" then B.pack,B.perf=n,nil else B.rocker=n end
 I.ensure(d)["bench"..b]=B
 shadetree_business.post700(d,biz,r.name,-r.price)
 if job[2]=="pack" then return true,fmt("%s springs on bench %d   /   fit them by hand",M.PACKS[n][1]:gsub("^%l",string.upper),b) end
 return true,fmt("%s rockers on bench %d",M.ROCKERS[n][1]:gsub("^%l",string.upper),b)
end
return M
