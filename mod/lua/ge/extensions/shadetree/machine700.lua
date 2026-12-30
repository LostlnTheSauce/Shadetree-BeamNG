-- Machine shop work orders. d.machine700 is not a fleet global, so the record,
-- any open order and its refinements travel with this engine through the rack.
-- Head work follows the casting type and crank work the crank part, so the
-- refinements carry through later builds while those parts stay in the engine.
-- Damage is repaired where health.lua keeps it: walls, mains and gaskets in the
-- live array, removed heads, cranks and rods in their shelf queues.
local M={}
local floor,min,max,fmt=math.floor,math.min,math.max,string.format
local LIMIT=2147483647
local LOW="Insufficient cash. Sell a project or switch to sandbox."
local TRIP,COURIER,TRANSIT=45,40,60 -- own drive minutes, courier fee and minutes, each way
local function driving() return shadetree_world700 and shadetree_world700.atMill() and 0 or TRIP end
local DAYS={"Mon","Tue","Wed","Thu","Fri","Sat","Sun"}
local CASTINGS={"Factory iron","Street alloy","Competition alloy"}
local PORTS={"Bowl blend","Street port","Competition port"}
local PORT_PRICE,PORT_TIME,PORT_GAIN={120,260,490},{240,480,840},{.015,.03,.05}
-- Factory iron gains most from hand work. Race castings arrive close to finished.
local RESPONSE={1,.75,.5}
local CC=.085 -- chamber cc removed per thousandth milled
local PIECES={"block","heads","crank","group"}
local LABEL={block="Block",heads="Cylinder heads",crank="Crankshaft",group="Rotating group"}
local TYPES={t1=true,t2=true,t3=true}
M.apps={"Machine shop   /   Block","Machine shop   /   Heads","Machine shop   /   Work order"}
local function part195(t,id) return type(id)=="number" and shadetree_bottom[t][id]~=nil end
local function int(n,a,b) return type(n)=="number" and n%1==0 and n>=a and n<=b end
local function now(d) return shadetree_clock600.minutes(d) end
local function stamp(m) return fmt("%s %02d:%02d",DAYS[floor(m/1440)%7+1],floor(m/60)%24,m%60) end
local function hours(n) return fmt("%dh %02dm",floor(n/60),n%60) end
local function wear(d,i) return d.health and d.health.damage[i] or 0 end
local function bump(d) if d.health then d.health.rev=d.health.rev%2147483646+1 end end
local function fresh()
 return {v=1,courier=false,seen={0,0},block={clean=false,inspect=false,test=false,hone=false,over=0,deck=0},
  visit={clean=false,inspect=false,test=false},heads={},cranks={},log={}}
end
local function ensure(d)
 if type(d.machine700)~="table" then d.machine700=fresh() end
 return d.machine700
end
local function casting(m,k)
 local r=m.heads["t"..k]
 if not r then r={mill=0,port=0,valve=false};m.heads["t"..k]=r end
 return r
end
local function note(m,at,msg)
 table.insert(m.log,1,(stamp(at).."   /   "..msg):sub(1,160))
 if #m.log>12 then table.remove(m.log) end
end
local function journal(d,name,v)
 local b=d.business
 if type(b)~="table" or type(b.journal)~="table" then return end
 table.insert(b.journal,1,{name=("Machine shop   /   "..name):sub(1,120),spec=shadetree_clock600.label(d).."    /    "..(b.economy and fmt("%+d USD",v) or "Sandbox"),
  tip="Project #"..tostring(d.serial).."   /   $"..b.cash.." on account"})
 if #b.journal>40 then table.remove(b.journal) end
end
-- Returns the amount actually taken, 0 in sandbox, nil when short.
local function charge(d,n,name)
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<n then return end
 local v=b.economy and n or 0
 b.cash=b.cash-v
 if d.core320 then d.core320.machine=min(LIMIT,d.core320.machine+v) end
 journal(d,name,-v)
 return v
end
local function refund(d,n,name)
 local b=d.business
 if n<=0 or type(b)~="table" then return end
 b.cash=min(LIMIT,b.cash+n)
 if d.core320 then d.core320.machine=max(0,d.core320.machine-n) end
 journal(d,name,n)
end

-- Measurements. Units follow health.lua rows: .00008 in of taper per point.
local function walls(d)
 local w=0
 for i=17,24 do w=max(w,wear(d,i)) end
 return w
end
local function cracked(d)
 local out={}
 for i=1,8 do if wear(d,16+i)>=90 then out[#out+1]=i end end
 return out
end
local function banks(m)
 local out={}
 for b=1,2 do if m.seen[b]>0 then out[#out+1]=b end end
 if #out==0 then out={1,2} end
 return out
end
-- Most recently shelved entries first. Entries keep their slot, only values change.
local function latest(d,keys,n)
 local out={}
 local h=d.health
 if not h then return out end
 for _,k in ipairs(keys) do for _,r in ipairs(h.shelf[k] or {}) do out[#out+1]=r end end
 table.sort(out,function(a,b) return a.at>b.at end)
 for i=#out,n+1,-1 do out[i]=nil end
 return out
end
local function headKeys(k) return {"head"..(k+5),"head"..(k+8)} end
-- The castings this engine last ran, or for older records the first two racked.
local function headSet(d,m)
 local t=d.top
 local want,n={},0
 for b=1,2 do
  local k=m.seen[b]
  if k>0 then want[k]=(want[k] or 0)+1;n=n+1 end
 end
 if n==0 then
  for k=1,3 do
   local c=min(2-n,t.stock[k+5]+t.stock[k+8])
   if c>0 then want[k]=c;n=n+c end
  end
 end
 if n==0 then return nil,"Put the cylinder heads on the rack" end
 local set={}
 for k=1,3 do
  if want[k] then
   if t.stock[k+5]+t.stock[k+8]<want[k] then return nil,"Rack this engine's "..CASTINGS[k].." heads" end
   set[#set+1]={k=k,n=want[k]}
  end
 end
 return set,n
end
-- Flatness is the casting's own, in thousandths. A new gasket changes nothing.
-- One cooked past .014 has also opened up between the seats.
local function warp(d,m)
 local w,cracks=0,0
 for _,s in ipairs(headSet(d,m) or {}) do
  for _,r in ipairs(latest(d,headKeys(s.k),s.n)) do
   local n=r.warp097 or 0
   w=max(w,n);if n>=14 then cracks=cracks+1 end
  end
 end
 return w,cracks
end
local function headCracks(d,m) return (select(2,warp(d,m))) end
local function count(d,m)
 local _,n=headSet(d,m)
 return type(n)=="number" and n or 0
end
-- Entry layout per cylinder: intake seat, exhaust seat, spring.
local function headWear(d,set)
 local seat,spring=0,0
 for _,s in ipairs(set or {}) do
  for _,r in ipairs(latest(d,headKeys(s.k),s.n)) do
   for c,v in ipairs(r.v) do if c%3==0 then spring=max(spring,v) else seat=max(seat,v) end end
  end
 end
 return seat,spring
end
local function crankWear(d)
 local b=d.bottom
 local r=latest(d,{"crank"..b.crankId},1)[1]
 local pin=r and r.v[1] or 0
 local rods=0
 for _,e in ipairs(latest(d,{"rod"..b.rodId},8)) do rods=max(rods,e.v[1]) end
 return max(pin,rods,wear(d,75),b.wear),pin
end
local function depth(w) return w<=15 and 0 or w<=60 and 10 or w<=85 and 20 or 30 end
local function matched(d,m)
 local b,r=d.bottom,m.balance
 if not r or not b.crank or r.crank~=b.crankId or r.rod~=b.rodId or r.piston~=b.pistonId then return false end
 for i=1,8 do if not b.piston[i] then return false end end
 return true
end

-- Which parts can leave the shop. Checked on drop-off and again when each
-- job finishes, so work on a part refitted in the meantime is refunded.
local function piece(d,m,p)
 local b,t=d.bottom,d.top
 if p=="block" then
  if not d.service or d.service.stage~="stand" then return "Pull the engine and set it on the stand" end
  if b.crank or b.pan or b.pump or t.cam~=0 or t.head[1]~=0 or t.head[2]~=0 then return "Strip both heads, cam, pan, pump and crank first" end
 elseif p=="heads" then
  if t.head[1]~=0 or t.head[2]~=0 then return "Remove both cylinder heads" end
  local set,why=headSet(d,m)
  if not set then return why end
 elseif p=="crank" then
  if b.crank then return "Remove the crankshaft" end
  if b.stock[b.crankId]<1 then return "Put the crankshaft on the rack" end
 elseif b.crank then return "Remove the crankshaft, rods and pistons"
 elseif b.stock[b.wantCrank]<1 or b.stock[b.wantRod]<8 or b.stock[b.wantPiston]<8 then
  return "Rack the selected crank, eight rods and eight pistons"
 end
end
local function away(m,p) return m.order~=nil and m.order.pieces[p]==true end
local plan={} -- quote estimates only, never saved
local function queued(m,key)
 for _,j in ipairs(m.order and m.order.jobs or {}) do if j.op==key and not j.done then return j end end
end
local function prepared(m,s,clean,word)
 if not (s.clean or queued(m,clean) or plan[clean]) then return "Clean the "..word.." first" end
end
local function ready(s,word)
 if not (s.inspect and s.test) then return "Wait for the "..word.." measurements and pressure test" end
end
local function portLevel(d,m)
 local lvl=1
 for _,s in ipairs(headSet(d,m) or {}) do
  local r=m.heads["t"..s.k]
  if r then lvl=max(lvl,r.port+1) end
 end
 return lvl
end

local OPS,BLOCK,HEADS={},{},{}
local function def(list,o) list[#list+1]=o;OPS[o.key]=o end
local function fixed(n) return function() return n end end
def(BLOCK,{key="clean",piece="block",name="Hot tank and clean",minutes=fixed(180),price=fixed(95),
 tip="Caustic tank, gallery plugs out and brushed. The shop only measures clean castings.",
 check=function(d,m) if m.block.clean then return "Block already clean" end end,
 apply=function(d,m) m.block.clean=true
  if shadetree_surface280 then for i=1,2 do shadetree_surface280.fit(d,"deck"..i,{clean=true}) end end
  return "Block hot-tanked and galleries brushed" end})
def(BLOCK,{key="inspect",piece="block",name="Inspect and measure",minutes=fixed(90),price=fixed(85),
 tip="Bore taper and out of round, deck flatness and main bearing wear. The quote follows these readings.",
 check=function(d,m)
  if m.block.inspect then return "Block already measured" end
  return prepared(m,m.block,"clean","block")
 end,
 apply=function(d,m) m.block.inspect=true;return fmt("Block measured   /   worst taper %.4f in",.00008*walls(d)) end})
def(BLOCK,{key="test",piece="block",name="Pressure test",minutes=fixed(90),price=fixed(90),
 tip="Plug the jackets and hold 30 psi of air. Finds cracked cylinders before money goes into machining.",
 check=function(d,m)
  if m.block.test then return "Block already pressure tested" end
  return prepared(m,m.block,"clean","block")
 end,
 apply=function(d,m)
  m.block.test=true
  local c=cracked(d)
  return #c>0 and "Pressure test   /   leaks into cylinder "..table.concat(c,", ") or "Pressure test   /   jackets hold 30 psi"
 end})
def(BLOCK,{key="hone",piece="block",name="Plateau hone",minutes=fixed(150),price=fixed(140),
 tip="Torque-plate hone. Clears light wall wear and leaves a crosshatch that seats new rings.",
 check=function(d,m)
  local why=ready(m.block,"block")
  if why then return why end
  if #cracked(d)>0 then return "Cracked cylinder   /   bore and sleeve it" end
 end,
 apply=function(d,m)
  local left=0
  if d.health then
   for i=17,24 do d.health.damage[i]=max(0,d.health.damage[i]-35);left=max(left,d.health.damage[i]) end
   bump(d)
  end
  m.block.hone=true
  return left>0 and fmt("Plateau hone   /   %.4f in taper remains, bore to clean up",.00008*left) or "Plateau hone   /   walls round and crosshatched"
 end})
def(BLOCK,{key="bore",piece="block",name="Bore and hone",minutes=fixed(360),
 tip="Bore to the next size and finish hone. Past 4.030 the price includes matched oversize pistons and rings. Cracked cylinders are sleeved. At .030 over all eight are sleeved back to 4.030.",
 detail=function(d,m)
  local b=d.bottom
  if b.bore==4 then return "To 4.030 in" end
  if m.block.over>=30 then return "Sleeve all eight to 4.030 in" end
  return fmt("To %.3f in",b.bore+(m.block.over+10)/1000)
 end,
 price=function(d,m)
  if d.bottom.bore~=4 and m.block.over>=30 then return 1085 end
  return 325+(d.bottom.bore==4 and 0 or 150)+120*#cracked(d)
 end,
 check=function(d,m) return ready(m.block,"block") end,
 apply=function(d,m)
  local b=d.bottom
  if b.bore==4 then b.bore=4.03
  elseif m.block.over>=30 then m.block.over=0
  else m.block.over=m.block.over+10 end
  if d.health then for i=17,24 do d.health.damage[i]=0 end;bump(d) end
  m.block.hone=true
  return fmt("Bored and honed   /   %.3f in%s",b.bore+m.block.over/1000,m.block.over==0 and ", fit 4.030 pistons" or "")
 end})
-- 1.9.5: without this order no 383 or 408 crank goes in the block.
def(BLOCK,{key="stroke195",piece="block",name="Stroker clearance",minutes=fixed(120),price=fixed(200),
 tip="Grinds room in the pan rails and bore bottoms for a 3.750 or 4.000 in crank. A stock crank still fits.",
 check=function(d,m)
  if d.bottom.clearanced then return "Block already cleared" end
  return ready(m.block,"block")
 end,
 apply=function(d) d.bottom.clearanced=true;return "Block cleared for a 3.750 or 4.000 in crank" end})
def(BLOCK,{key="deck",piece="block",name="Deck block",minutes=fixed(240),price=fixed(175),
 tip="Square both decks to the main line. The first cut takes .010, then .005 per pass. Raises compression.",
 detail=function(d,m)
  local b=d.bottom
  return fmt("To %.3f in",b.deck==9.025 and 9.015 or b.deck-(m.block.deck+5)/1000)
 end,
 check=function(d,m)
  local why=ready(m.block,"block")
  if why then return why end
  local b=d.bottom
  if b.deck~=9.025 and m.block.deck>=10 then return "Deck at minimum safe height" end
  local deck=b.deck==9.025 and 9.015 or b.deck-(m.block.deck+5)/1000
  if deck-b.stroke/2-b.rod-b.pin+.039<.035 then return "Too little piston to head clearance for this group" end
 end,
 apply=function(d,m)
  local b=d.bottom
  if b.deck==9.025 then b.deck=9.015 else m.block.deck=m.block.deck+5 end
  return fmt("Decked   /   %.3f in deck height",b.deck-m.block.deck/1000)
 end})
def(BLOCK,{key="grind",piece="crank",name="Crank grind",minutes=fixed(300),
 tip="Magnaflux, grind the journals to the next undersize and polish. Includes matched main and rod bearings.",
 detail=function(d)
  local n=depth(crankWear(d))
  return n==0 and "Polish only" or fmt("Grind .%03d under",n)
 end,
 price=function(d)
  local n=depth(crankWear(d))
  return n==0 and 95 or 195+4*n,{n=n}
 end,
 check=function(d,m)
  if crankWear(d)>=100 or (m.cranks["c"..d.bottom.crankId] or 0)+depth(crankWear(d))>30 then return "Journals past .030 under   /   replace the crankshaft" end
 end,
 apply=function(d,m,j)
  local b=d.bottom
  local key="c"..b.crankId
  m.cranks[key]=(m.cranks[key] or 0)+j.n
  for _,r in ipairs(latest(d,{"crank"..b.crankId},1)) do r.v[1]=0;r.washed=true end
  for _,r in ipairs(latest(d,{"rod"..b.rodId},8)) do r.v[1]=0 end
  if d.health then d.health.damage[75]=0;bump(d) end
  b.wear=0
  return j.n==0 and "Crank polished   /   new bearings matched" or fmt("Crank ground .%03d under   /   bearings matched",m.cranks[key])
 end})
def(BLOCK,{key="balance",piece="group",name="Balance rotating group",minutes=fixed(300),
 tip="Match the selected rods and pistons by weight and spin balance the crank. Keep these parts together to keep the result.",
 price=function(d)
  local b=d.bottom
  return 300,{ids={b.wantCrank,b.wantRod,b.wantPiston}}
 end,
 check=function(d,m)
  local b,r=d.bottom,m.balance
  if r and r.crank==b.wantCrank and r.rod==b.wantRod and r.piston==b.wantPiston then return "Selected group already balanced" end
 end,
 apply=function(d,m,j)
  m.balance={crank=j.ids[1],rod=j.ids[2],piston=j.ids[3]}
  return "Rotating group balanced   /   fit these parts together"
 end})
def(HEADS,{key="hclean",piece="heads",name="Strip and clean heads",minutes=fixed(120),
 tip="Valves out, hot tank and bead blast the chambers.",
 price=function(d,m) return 45*count(d,m) end,
 check=function(d,m) if m.visit.clean then return "Heads already clean" end end,
 apply=function(d,m)
  m.visit.clean=true
  for _,s in ipairs(headSet(d,m) or {}) do
   for _,r in ipairs(latest(d,headKeys(s.k),s.n)) do r.washed=true end
  end
  return "Heads stripped and cleaned"
 end})
def(HEADS,{key="hinspect",piece="heads",name="Inspect and measure heads",minutes=fixed(90),
 tip="Seat recession, guide wear, spring pressure and deck flatness.",
 price=function(d,m) return 35*count(d,m) end,
 check=function(d,m)
  if m.visit.inspect then return "Heads already measured" end
  return prepared(m,m.visit,"hclean","heads")
 end,
 apply=function(d,m)
  m.visit.inspect=true
  return fmt("Heads measured   /   seats %.4f in recessed",.0004*headWear(d,(headSet(d,m))))
 end})
def(HEADS,{key="htest",piece="heads",name="Pressure test heads",minutes=fixed(90),
 tip="Pressurize the water jackets. Steam-washed gaskets often hide a crack between the seats.",
 price=function(d,m) return 40*count(d,m) end,
 check=function(d,m)
  if m.visit.test then return "Heads already pressure tested" end
  return prepared(m,m.visit,"hclean","heads")
 end,
 apply=function(d,m)
  m.visit.test=true
  local c=headCracks(d,m)
  return c>0 and fmt("Head pressure test   /   %d cracked between the seats",c) or "Head pressure test   /   no leaks"
 end})
def(HEADS,{key="resurface",piece="heads",name="Resurface heads",minutes=fixed(180),
 tip="Mill .010 off the deck face. Pins and stitches a cracked head. Takes out up to .010 of warp and shrinks the chambers.",
 detail=function() return "Mill .010" end,
 price=function(d,m) return 80*count(d,m)+140*headCracks(d,m) end,
 check=function(d,m)
  local why=ready(m.visit,"head")
  if why then return why end
  for _,s in ipairs(headSet(d,m) or {}) do
   local r=m.heads["t"..s.k]
   if r and r.mill>=30 then return CASTINGS[s.k].." heads already milled .030" end
  end
 end,
 apply=function(d,m)
  local r
  for _,s in ipairs(headSet(d,m)) do r=casting(m,s.k);r.mill=r.mill+10 end
  for _,s in ipairs(headSet(d,m)) do for _,h in ipairs(latest(d,headKeys(s.k),s.n)) do
   if h.warp097 then h.warp097=h.warp097>10 and h.warp097-10 or nil end
  end end
  if d.health then bump(d) end
  return fmt("Heads resurfaced   /   .%03d total, chambers %.1f cc smaller",r.mill,r.mill*CC)
 end})
def(HEADS,{key="valve",piece="heads",name="Valve job",minutes=fixed(300),
 tip="Three-angle seats, guides checked and weak springs replaced. Restores sealing and adds a little flow and valve control.",
 price=function(d,m) return 175*count(d,m) end,
 check=function(d,m) return ready(m.visit,"head") end,
 apply=function(d,m)
  for _,s in ipairs(headSet(d,m)) do
   casting(m,s.k).valve=true
   for _,r in ipairs(latest(d,headKeys(s.k),s.n)) do for c=1,#r.v do r.v[c]=0 end end
  end
  bump(d)
  return "Valve job   /   three-angle seats, guides and springs serviced"
 end})
def(HEADS,{key="port",piece="heads",name="Port work",
 tip="Hand port the runners and bowls one stage at a time. Factory iron responds best. The full port suits high RPM.",
 detail=function(d,m) return PORTS[portLevel(d,m)] end,
 minutes=function(d,m) return PORT_TIME[portLevel(d,m)] end,
 price=function(d,m)
  local lvl=portLevel(d,m)
  return PORT_PRICE[lvl]*count(d,m),{n=lvl}
 end,
 check=function(d,m)
  local why=ready(m.visit,"head")
  if why then return why end
  if portLevel(d,m)>3 then return "Heads already competition ported" end
 end,
 apply=function(d,m,j)
  for _,s in ipairs(headSet(d,m)) do local r=casting(m,s.k);r.port=max(r.port,j.n) end
  return PORTS[j.n].." finished"
 end})

-- Booking. A part's first job pays its trip: the courier fee or your drive.
local function can(d,m,o)
 local order=m.order
 if order and order.back then return "Parts are on the way back" end
 local j=queued(m,o.key)
 if j then return "On the work order   /   ready "..stamp(j.at) end
 if not away(m,o.piece) then
  local why=piece(d,m,o.piece)
  if why then return why end
 end
 local why=o.check(d,m)
 if why then return why end
 local price,extra=o.price(d,m)
 return nil,price,extra,not away(m,o.piece) and m.courier and COURIER or 0
end
local function book(d,m,o)
 local why,price,extra,leg=can(d,m,o)
 if why then return false,why end
 local paid=charge(d,price+leg,o.name)
 if not paid then return false,LOW end
 local order=m.order or {pieces={},jobs={}}
 m.order=order
 local start,trip=now(d),""
 if not order.pieces[o.piece] then
  order.pieces[o.piece]=true
  if m.courier then start=start+TRANSIT;trip="Courier collects   /   "
  else shadetree_clock600.skip(d,driving()/60);start=now(d);trip="Dropped off   /   " end
 end
 local last=order.jobs[#order.jobs]
 local at=max(start,last and last.at or 0)+o.minutes(d,m)
 local job={op=o.key,at=at,done=false,paid=paid}
 for k,v in pairs(extra or {}) do job[k]=v end
 order.jobs[#order.jobs+1]=job
 return true,trip..o.name.."   /   ready "..stamp(at)
end
local function advance(d,m)
 local o=m.order
 if not o then return end
 local t=now(d)
 for _,j in ipairs(o.jobs) do
  if not j.done and j.at<=t then
   j.done=true
   local op=OPS[j.op]
   local why=piece(d,m,op.piece)
   if why then
    refund(d,j.paid,op.name.." refund")
    note(m,j.at,op.name.." cancelled   /   "..why)
   else note(m,j.at,op.apply(d,m,j)) end
  end
 end
 if o.back and o.back<=t then
  m.order=nil
  note(m,o.back,"Courier delivered the parts")
 end
end
local function settle(d,m)
 local b,t=d.bottom,d.top
 for i=1,2 do if t.head[i]>0 then m.seen[i]=t.head[i] end end
 -- Measurements describe one teardown. Reassembly starts the next visit fresh.
 if b.crank and not away(m,"block") then m.block.clean,m.block.inspect,m.block.test=false,false,false end
 if (t.head[1]>0 or t.head[2]>0) and not away(m,"heads") then m.visit.clean,m.visit.inspect,m.visit.test=false,false,false end
 if matched(d,m) then b.balanced=true end
end
local function skipTo(d,m,at)
 local ok,msg=shadetree_clock600.skip(d,min(168,max(0,(at-now(d))/60)))
 if not ok then return false,msg end
 advance(d,m)
 return true,"Clock   /   "..msg
end
local function collect(d,m)
 local o=m.order
 if not o then return false,"No open work order" end
 if o.back then return skipTo(d,m,o.back) end
 local last=o.jobs[#o.jobs]
 if not last.done then return skipTo(d,m,last.at) end
 if m.courier then
  if not charge(d,COURIER,"Courier return") then return false,LOW end
  o.back=now(d)+TRANSIT
  return true,"Courier returns "..stamp(o.back)
 end
 shadetree_clock600.skip(d,driving()/60)
 m.order=nil
 note(m,now(d),"Collected the parts")
 return true,"Parts back on your rack"
end
local function bookAll(d,m,keys)
 local done,first={},nil
 for _,k in ipairs(keys) do
  local ok,msg=book(d,m,OPS[k])
  if ok then done[#done+1]=OPS[k].name elseif not first then first=msg end
 end
 if #done==0 then return false,first or "Nothing to book" end
 return true,#done.." booked   /   "..table.concat(done,", ")
end

-- Desk rows.
local function blockLines(d,m)
 local b,s=d.bottom,m.block
 local lines={}
 if s.inspect then
  lines[#lines+1]=fmt("Bore %.3f in   /   deck %.3f in",b.bore+s.over/1000,b.deck-s.deck/1000)
  for i=1,8 do
   local w=wear(d,16+i)
   lines[#lines+1]=fmt("Cylinder %d   /   taper %.4f in   /   out of round %.4f in",i,.00008*w,.00005*w)
  end
  lines[#lines+1]=fmt("Main bearings %.0f%% worn",wear(d,75))
 else lines[#lines+1]="Not measured   /   clean, inspect and pressure test for a quote" end
 if s.test then
  local c=cracked(d)
  lines[#lines+1]=#c>0 and "Pressure test   /   cracked cylinder "..table.concat(c,", ") or "Pressure test   /   holds 30 psi"
 end
 if not b.crank and b.stock[b.crankId]>0 then
  local w,pin=crankWear(d)
  local n=depth(w)
  lines[#lines+1]=fmt("Crank journals   /   taper %.4f in   /   %s",.00004*pin,n==0 and "polish" or fmt("grind .%03d under",n))
 end
 return lines
end
local function headLines(d,m)
 local set=headSet(d,m)
 local lines={}
 for _,s in ipairs(set or {}) do
  local r=m.heads["t"..s.k]
  lines[#lines+1]=fmt("%d x %s%s",s.n,CASTINGS[s.k],r and fmt("   /   milled .%03d, %s%s",r.mill,r.port>0 and PORTS[r.port] or "as cast",r.valve and ", valve job" or "") or "")
 end
 if not m.visit.inspect then lines[#lines+1]="Not measured   /   clean, inspect and pressure test for a quote"
 elseif set then
  local seat,spring=headWear(d,set)
  lines[#lines+1]=fmt("Seat recession %.4f in   /   springs %.0f%% weak",.0004*seat,spring)
  lines[#lines+1]=fmt("Deck warp %.4f in   /   limit .0040",(warp(d,m))/1000)
 end
 if m.visit.test then
  local c=headCracks(d,m)
  lines[#lines+1]=c>0 and fmt("Pressure test   /   %d cracked between the seats",c) or "Pressure test   /   no leaks"
 end
 return lines
end
local function opRow(d,m,o,add)
 local why,price,_,leg=can(d,m,o)
 local lines={o.tip}
 local spec=why
 if not why then
  spec=(o.detail and o.detail(d,m).."   /   " or "")..hours(o.minutes(d,m))
  if leg>0 then lines[#lines+1]=fmt("Courier pickup $%d included",leg)
  elseif not away(m,o.piece) then lines[#lines+1]=fmt("You haul it   /   %d min drive",driving()) end
 end
 add({name=o.name,spec=spec,tip=o.tip,price=not why and price+leg or nil,action=why and "Unavailable" or "Book",lines=lines},
  function() return book(d,m,o) end)
end
local function quoteRow(d,m,app,add)
 local keys,lines={},{}
 local function want(k) if not queued(m,k) then keys[#keys+1]=k end end
 if app==1 then
  local s=m.block
  local why=not away(m,"block") and piece(d,m,"block")
  if why then lines[#lines+1]="Block   /   "..why
  else
   if not s.clean then want("clean") end
   if not s.inspect then want("inspect") end
   if not s.test then want("test") end
   if s.inspect and s.test then
    local w=walls(d)
    if #cracked(d)>0 or w>35 then want("bore") elseif w>3 then want("hone") end
   else lines[#lines+1]="Block   /   machining quoted after measuring" end
  end
  -- Journals are measured with the block.
  local cw=not away(m,"crank") and piece(d,m,"crank")
  if cw then lines[#lines+1]="Crankshaft   /   "..cw
  elseif s.inspect and crankWear(d)>15 then want("grind") end
 else
  local s=m.visit
  local why=not away(m,"heads") and piece(d,m,"heads")
  if why then lines[#lines+1]="Heads   /   "..why
  else
   if not s.clean then want("hclean") end
   if not s.inspect then want("hinspect") end
   if not s.test then want("htest") end
   if s.inspect and s.test then
    local seat,spring=headWear(d,(headSet(d,m)))
    if seat>20 or spring>30 then want("valve") end
    if warp(d,m)>4 or headCracks(d,m)>0 then want("resurface") end
   else lines[#lines+1]="Heads   /   machining quoted after measuring" end
  end
 end
 local sum,ok,legs={},{},{}
 local total=0
 for _,k in ipairs(keys) do
  local o=OPS[k]
  local why,price,_,leg=can(d,m,o)
  plan[k]=true
  if why then lines[#lines+1]=o.name.."   /   "..why
  else
   if legs[o.piece] then leg=0 end
   legs[o.piece]=true
   total=total+price+leg
   ok[#ok+1]=k
   sum[#sum+1]=fmt("%s   /   $%d",o.name,price+leg)
  end
 end
 plan={}
 for i=#sum,1,-1 do table.insert(lines,1,sum[i]) end
 if #ok==0 and #lines==0 then lines[1]="No machining needed on the measured parts" end
 add({name="Quote",spec=#ok>0 and fmt("%d jobs   /   $%d",#ok,total) or "Nothing to book",
  tip="Recommended work from the shop's last measurements. Measuring comes first, machining after the results.",
  price=#ok>0 and total or nil,action=#ok>0 and "Book quoted work" or "Up to date",lines=lines},
  function() return bookAll(d,m,ok) end)
end
local function records(d,m)
 local b,s=d.bottom,m.block
 local P=shadetree_bottom.products
 local lines={fmt("Block   /   %.3f in bore%s   /   %.3f in deck%s",b.bore+s.over/1000,s.over>0 and fmt(" (.%03d over)",s.over) or "",b.deck-s.deck/1000,s.hone and "   /   plateau hone" or "")}
 for k=1,3 do
  local r=m.heads["t"..k]
  if r then lines[#lines+1]=fmt("%s heads   /   milled .%03d   /   %s%s",CASTINGS[k],r.mill,r.port>0 and PORTS[r.port] or "as cast",r.valve and "   /   valve job" or "") end
 end
 for _,k in ipairs({3,4,12,13}) do
  local n=m.cranks["c"..k]
  if n then lines[#lines+1]=fmt("%s   /   %s",P[k][1],n>0 and fmt(".%03d under",n) or "polished") end
 end
 local r=m.balance
 if r then lines[#lines+1]=fmt("Balanced   /   %s, %s, %s%s",P[r.crank][1],P[r.rod][1],P[r.piston][1],matched(d,m) and "   /   installed" or "") end
 local f=M.factors(d)
 lines[#lines+1]=fmt("Dyno effect   /   %+.1f%% power   /   %+.2f compression   /   %+d rpm",(f.power-1)*100,f.compression,f.rpm)
 return lines
end
local function orderRow(d,m,add)
 local o=m.order
 local lines,spec,action,price={}
 if not o then spec,action="No open order","Up to date"
 else
  local p={}
  for _,k in ipairs(PIECES) do if o.pieces[k] then p[#p+1]=LABEL[k] end end
  lines[1]="At the shop   /   "..table.concat(p,", ")
  for _,j in ipairs(o.jobs) do lines[#lines+1]=fmt("%s   /   %s",OPS[j.op].name,j.done and "done" or "ready "..stamp(j.at)) end
  local last=o.jobs[#o.jobs]
  if o.back then spec,action="Courier due "..stamp(o.back),"Skip to delivery"
  elseif not last.done then spec,action="In the shop   /   ready "..stamp(last.at),"Skip to ready"
  elseif m.courier then spec,action,price="Ready   /   courier "..TRANSIT.." min","Courier return",COURIER
  else spec,action="Ready for pickup   /   "..driving().." min drive","Pick up" end
 end
 add({name="Work order",spec=spec,tip="Parts stay at the machine shop until they come back. Skipping time moves the shop clock and daylight.",action=action,price=price,lines=lines},
  function() return collect(d,m) end)
end
local function build(d,m,app)
 local rows,ops={},{}
 local function add(r,op)
  rows[#rows+1]=r
  ops[#ops+1]=op or function() return true,"Up to date" end
 end
 if app==1 then
  add({name="Block and bottom end",spec=away(m,"block") and "At the machine shop" or piece(d,m,"block") or "Bare block on the stand",
   tip="Strip the block on the stand to send it out. Crank and rotating group go separately from the rack.",action="Refresh",lines=blockLines(d,m)})
  for _,o in ipairs(BLOCK) do opRow(d,m,o,add) end
  quoteRow(d,m,1,add)
 elseif app==2 then
  add({name="Cylinder heads",spec=away(m,"heads") and "At the machine shop" or piece(d,m,"heads") or fmt("%d on the rack",count(d,m)),
   tip="Remove both heads to send them out. Their work follows the casting into later builds.",action="Refresh",lines=headLines(d,m)})
  for _,o in ipairs(HEADS) do opRow(d,m,o,add) end
  quoteRow(d,m,2,add)
 else
  orderRow(d,m,add)
  add({name="Delivery",spec=m.courier and fmt("Courier   /   $%d each way",COURIER) or fmt("Haul it yourself   /   %d min each way",driving()),
   tip="Your own trips move the shop clock. The courier costs money and spends an hour in transit each way.",action="Switch",
   lines={"Applies to the next drop-off or return.",fmt("Courier $%d and %d min per leg",COURIER,TRANSIT),fmt("Own car %d min per leg",driving())}},
   function()
    m.courier=not m.courier
    return true,m.courier and "Courier booked for the next trip" or "You haul the parts yourself"
   end)
  add({name="Refinements",spec="This engine",tip="Machined work stays with the block, the casting type and the crank through every rebuild.",action="Refresh",lines=records(d,m)})
  local log={}
  for i,v in ipairs(m.log) do log[i]=v end
  add({name="Shop history",spec=#log.." entries",tip="Completed and cancelled machine shop jobs for this engine.",action="Refresh",lines=log})
 end
 return rows,ops
end
local function usable(d,app)
 return type(d)=="table" and int(app,1,3) and shadetree_bottom.valid(d.bottom) and shadetree_top.valid(d.top)
end
function M.rows(d,app)
 if not usable(d,app) then return {} end
 local m=ensure(d)
 advance(d,m);settle(d,m)
 return (build(d,m,app))
end
function M.buy(d,i,app)
 if not usable(d,app) or not int(i,1,99) then return false,"Choose a row" end
 local m=ensure(d)
 advance(d,m);settle(d,m)
 local _,ops=build(d,m,app)
 if not ops[i] then return false,"Choose a row" end
 return ops[i]()
end

-- Validation. Records on rack engines are checked but never settled.
local function flags(s,keys)
 if type(s)~="table" then return false end
 for _,k in ipairs(keys) do if type(s[k])~="boolean" then return false end end
 return true
end
local function step(n,hi,by) return int(n,0,hi) and n%by==0 end
local function validJob(j)
 if type(j)~="table" or not OPS[j.op] or not int(j.at,0,1e10) or type(j.done)~="boolean" or not int(j.paid,0,99999) then return false end
 if j.n~=nil and not int(j.n,0,30) then return false end
 local v=j.ids
 if v~=nil and (type(v)~="table" or #v~=3 or not part195("cranks",v[1]) or not part195("rods",v[2]) or not part195("crowns",v[3])) then return false end
 return true
end
local function record(m)
 if m==nil then return true end
 if type(m)~="table" or m.v~=1 or type(m.courier)~="boolean" then return false end
 local s=m.seen
 if type(s)~="table" or not int(s[1],0,3) or not int(s[2],0,3) then return false end
 for k in pairs(s) do if k~=1 and k~=2 then return false end end
 if not flags(m.block,{"clean","inspect","test","hone"}) or not step(m.block.over,30,10) or not step(m.block.deck,10,5) then return false end
 if not flags(m.visit,{"clean","inspect","test"}) then return false end
 if type(m.heads)~="table" or type(m.cranks)~="table" or type(m.log)~="table" then return false end
 for k,r in pairs(m.heads) do
  if not TYPES[k] or type(r)~="table" or not step(r.mill,30,10) or not int(r.port,0,3) or type(r.valve)~="boolean" then return false end
 end
 for k,n in pairs(m.cranks) do if type(k)~="string" or not part195("cranks",tonumber(k:match("^c(%d+)$"))) or not step(n,30,10) then return false end end
 local r=m.balance
 if r~=nil and (type(r)~="table" or not part195("cranks",r.crank) or not part195("rods",r.rod) or not part195("crowns",r.piston)) then return false end
 if #m.log>12 then return false end
 for k,v in pairs(m.log) do if not int(k,1,#m.log) or type(v)~="string" or #v>160 then return false end end
 local o=m.order
 if o~=nil then
  if type(o)~="table" or type(o.pieces)~="table" or type(o.jobs)~="table" or #o.jobs==0 or #o.jobs>32 then return false end
  if o.back~=nil and not int(o.back,0,1e10) then return false end
  for k,v in pairs(o.pieces) do if not LABEL[k] or v~=true then return false end end
  for k in pairs(o.jobs) do if not int(k,1,#o.jobs) then return false end end
  for _,j in ipairs(o.jobs) do if not validJob(j) then return false end end
 end
 return true
end
function M.valid(d)
 if type(d)~="table" or not record(d.machine700) then return false end
 if type(d.rack)=="table" then
  for _,item in pairs(d.rack) do if type(item)=="table" and not record(item.machine700) then return false end end
 end
 local m=d.machine700
 if m and shadetree_clock600 and shadetree_bottom.valid(d.bottom) and shadetree_top.valid(d.top) then
  advance(d,m);settle(d,m)
 end
 return true
end

-- Parts away at the shop or on the courier van. Second value is a hint line.
function M.busy(d)
 local m=type(d)=="table" and d.machine700
 if type(m)~="table" or not m.order then return false end
 if shadetree_clock600 then advance(d,m) end
 local o=m.order
 if not o then return false end
 local p={}
 for _,k in ipairs(PIECES) do if o.pieces[k] then p[#p+1]=LABEL[k] end end
 return true,table.concat(p,", ")..(o.back and " on the courier van" or " at the machine shop"),o.pieces
end

-- Dyno multipliers for the parts fitted now. Compression includes overbore,
-- extra deck cuts and milled chambers. Bore is extra inches past d.bottom.bore.
function M.factors(d)
 local f={power=1,compression=0,rpm=0,bore=0}
 local m=type(d)=="table" and d.machine700
 if type(m)~="table" or type(d.top)~="table" or type(d.bottom)~="table" then return f end
 local b,t,s=d.bottom,d.top,m.block
 local gain,milled,valves,ports=0,0,true,3
 for i=1,2 do
  local k=t.head[i]
  local r=k>0 and m.heads["t"..k]
  if r then
   gain=gain+(PORT_GAIN[r.port] or 0)*RESPONSE[k]+(r.valve and .01 or 0)
   milled=milled+r.mill*CC
   valves=valves and r.valve
   ports=min(ports,r.port)
  else valves,ports=false,0 end
 end
 local balanced=matched(d,m)
 f.power=(s.hone and 1.006 or 1)*(1+gain/2)*(balanced and 1.004 or 1)
 f.rpm=(balanced and 300 or 0)+(valves and 150 or 0)+(ports>=3 and 250 or ports>=2 and 100 or 0)
 f.bore=s.over/1000
 if s.over>0 or s.deck>0 or milled>0 then
  local cc=shadetree_engineering and shadetree_engineering.chamber and shadetree_engineering.chamber(d) or 76
  local g={}
  for k,v in pairs(b) do g[k]=v end
  g.bore=b.bore+f.bore;g.deck=b.deck-s.deck/1000
  f.compression=shadetree_bottom.spec(g,cc-milled/2).cr-shadetree_bottom.spec(b,cc).cr
 end
 return f
end
return M
