-- 353 top-end rules, independent of scene objects and inventory UI.
local M={}
local function filled(n,value)
 local a={}
 for i=1,n do a[i]=value end
 return a
end
local names={
 belt="Water pump V-belt",pump="Water pump",balancer="Balancer",cover="Timing cover",seal="Cover gasket",
 chain="Timing chain",camgear="Cam gear",crankgear="Crank gear",cam="Camshaft"
}
-- The pump and damper mount on separate axes. Both sit ahead of the
-- cover. The belt spans them, and both have to clear the cover.
local front={
 belt={{"pump","balancer"},{}},pump={{"cover"},{"belt"}},balancer={{"cover"},{"belt"}},
 cover={{"chain"},{"pump","balancer"}},seal={{"chain"},{"cover"}},chain={{"camgear","crankgear"},{"cover","seal"}}
}
local sizes={head=2,gasket=2,exhaust=2,bolt=16,valve=16,spring=16,stock=11}
local function int(x,lo,hi)
 return type(x)=="number" and x%1==0 and x>=lo and x<=hi
end
function M.new()
 local t={head={1,1},gasket={true,true},exhaust={true,true},bolt=filled(16,3),
  valve=filled(16,true),spring=filled(16,true),cam=1,offset=0,stock=filled(11,0),selected=1}
 for k in pairs(names) do if k~="cam" then t[k]=true end end
 return t
end

-- The permanent purchase number is the index. Original donor parts use the
-- stock count alone. An ordered casting keeps its number through stripping.
local function ledger(t)
 if t.orders==nil then return true end
 if type(t.orders)~="table" or #t.orders==0 then return false end
 local used,qty={},{}
 for k in pairs(t.orders) do if not int(k,1,#t.orders) then return false end end
 for i=1,#t.orders do
   local u=t.orders[i]
   if type(u)~="table" or not int(u.sku,1,11) then return false end
   local a=u.at
   if a=="rack" then
     qty[u.sku]=(qty[u.sku] or 0)+1
     if qty[u.sku]>t.stock[u.sku] then return false end
   else
     if used[a] then return false end
     if a=="cam" then
       if u.sku~=t.cam then return false end
     elseif a=="head1" or a=="head2" then
       if u.sku<=5 or (u.sku-6)%3+1~=t.head[a=="head1" and 1 or 2] then return false end
     elseif a~="box" then return false end
     used[a]=true
   end
 end
 return true
end
local function transfer(t,sku,where,fitting)
 local first,exact
 local slot=t.refit and t.stock[sku] or 1
 for _,u in ipairs(t.orders or {}) do
   if fitting and u.sku==sku and u.at=="rack" then
     if u.slot==slot then exact=u
     elseif not u.slot then first=first or u
     elseif u.slot>slot then u.slot=u.slot-1 end
   end
   if not fitting and u.at==where then
     u.sku=sku;u.at="rack"
     if u.blueprint then u.slot=t.stock[sku] end
     return
   end
 end
 local picked=exact or first
 if picked then picked.at=where;picked.slot=nil end
end
function M.valid(t)
 if type(t)~="table" or not int(t.cam,0,5) or not int(t.offset,-2,2) or not int(t.selected,1,11) then return false end
 for k in pairs(names) do
   if k~="cam" and type(t[k])~="boolean" then return false end
 end
 if t.skew230 and (type(t.skew230)~="table" or not int(t.skew230[1],0,960) or not int(t.skew230[2],0,960)) then return false end
 -- Cover and gasket both need the timing chain. The cover can be
 -- bolted on dry, with an oil leak once the engine is running.
 for key,layer in pairs(front) do
   if t[key] then
     for _,inner in ipairs(layer[1]) do if not t[inner] then return false end end
   end
 end
 if not t.camgear and t.offset~=0 or t.cam==0 and t.camgear then return false end
 for k,n in pairs(sizes) do
   local list=t[k]
   if type(list)~="table" then return false end
   for i in pairs(list) do if not int(i,1,n) then return false end end
   for i=1,n do
     if k=="stock" then
       if not int(list[i],0,2147483647) then return false end
     elseif k=="head" or k=="bolt" then
       if not int(list[i],0,3) then return false end
     elseif type(list[i])~="boolean" then return false end
   end
 end
 for b=1,2 do
   local absent=t.head[b]==0
   if absent and t.exhaust[b] then return false end
   for i=b*8-7,b*8 do
     if absent and (t.valve[i] or t.bolt[i]~=0) or t.spring[i] and not t.valve[i] then return false end
   end
 end
 return ledger(t)
end

-- About six minutes at operating temperature takes out a badly seated gasket.
-- The deck seam weeps from the first hot minute, so there is time to catch it.
local beat=setmetatable({},{__mode="k"})
function M.heat230(d,rpm,temp)
 local skew=d.top and d.top.skew230
 if not skew or rpm<500 or temp<175 or not shadetree_health then return end
 beat[skew]=((beat[skew] or 0)+1)%3
 if beat[skew]~=1 then return end
 local failed
 for b=1,2 do
  if type(skew[b])=="number" and skew[b]>0 then
   -- Existing saves count to 960, three eighths of a second a step. High rpm and excess heat
   -- accelerate the failure. Both banks can let go on the same update.
   skew[b]=skew[b]+1+(rpm>=4000 and 1 or 0)+(temp>=220 and 1 or 0)
   if skew[b]>=961 then
    shadetree_health.seedFault(d,"gasket",b==1 and 1 or 5,65)
    skew[b]=0
    failed=true
   end
  end
 end
 return failed
end
local sequence={4,5,3,6,2,7,1,8}
-- Players see each head's bolts numbered in tightening order, 1 to 8.
local shown117={}
for n,j in ipairs(sequence) do shown117[j]=n end
function M.number117(i) return shown117[(i-1)%8+1] end
-- Any order turns. The head only pulls down flat from the middle outward, in
-- one pass or three. Starting bolts by hand and the 20 ft-lb snug do no harm.
local ring={4,3,2,1,1,2,3,4}
local function pinched(t,b,i)
 local n=t.bolt[i]
 if n<1 then return false end
 local own=ring[i-(b-1)*8]
 for j=1,8 do
  if ring[j]<own and t.bolt[(b-1)*8+j]<=n then return true end
 end
 return false
end
function M.nextBolt(t,b)
 for _,n in ipairs(sequence) do
   local i=(b-1)*8+n
   if t.bolt[i]<3 then return i end
 end
end

function M.fault(t,ignition)
 if not M.valid(t) then return "Invalid top end" end
 if t.cam==0 then return "Missing camshaft" end
 for _,key in ipairs({"camgear","crankgear","chain","cover","balancer","pump","belt"}) do
   if not t[key] and not (ignition and key=="belt") then return names[key].." missing" end
 end
 if math.abs(t.offset)>=2 then return "Cam timing out by two teeth" end
 for b=1,2 do
   if t.head[b]==0 then return "Missing head "..b end
   local nextBolt=M.nextBolt(t,b)
   if nextBolt then return "Loose head bolt "..M.number117(nextBolt)..", bank "..b end
   if not t.exhaust[b] then return "Exhaust disconnected at head "..b end
   for i=b*8-7,b*8 do
     if not t.valve[i] then return "Missing valve "..i end
     if not t.spring[i] then return "Missing spring "..i end
   end
 end
end

local function toggle(tbl,k,title)
 tbl[k]=not tbl[k]
 return true,title..(tbl[k] and " fitted" or " removed")
end
local function drive(d,k,delta)
 local t=d.top
 if k=="cam" then
   if t.camgear then return false,"Remove the cam gear" end
   for j=1,16 do if d.service.lifters[j] then return false,"Remove lifter "..j end end
   if t.cam~=0 then
     if d.spark and d.spark.dist then return false,"Remove the distributor at the back of the intake before pulling the cam" end
     if t.stock[t.cam]>=2147483647 then return false,"Camshaft rack full" end
     t.stock[t.cam]=t.stock[t.cam]+1
     transfer(t,t.cam,"cam",false)
     t.cam=0
     return true,"Camshaft on rack"
   end
   local id=t.selected
   if id>5 or t.stock[id]<1 then return false,"Select an owned camshaft" end
   transfer(t,id,"cam",true)
   t.cam=id
   t.stock[id]=t.stock[id]-1
   return true,"Camshaft fitted"
 end
 if k=="camgear" or k=="crankgear" then
   if k=="crankgear" and d.bottom and not d.bottom.crank and not t.crankgear then return false,"Fit crankshaft first" end
   if t.chain then return false,"Remove timing chain" end
   if k=="camgear" and t.cam==0 then return false,"Fit camshaft first" end
   if delta~=0 then
     if not t.camgear then return false,"Fit cam gear first" end
     local n=t.offset+delta
     if math.abs(n)>2 then return false,"Timing adjustment limit" end
     t.offset=n
     if shadetree_phase260 then return true,shadetree_phase260.camLabel(d) end
     return true,n==0 and "Timing marks aligned" or "Timing offset "..n
   end
   if k=="camgear" and shadetree_front1100 then
     local why=shadetree_front1100.change(d,k)
     if why then return false,why end
   end
   if k=="camgear" then t.offset=0 end
   if shadetree_phase260 and k=="crankgear" and d.bottom and not t.crankgear then
     d.bottom.angle=shadetree_phase260.profile.dots
   end
   return toggle(t,k,names[k])
 end
 local layer=front[k]
 if layer then
     local roots=d.performance and d.performance.roots
     if k=="balancer" and t.balancer and d.bay1000 and (not d.aux or d.aux.fitted.pulley~=0) then return false,"Remove crank pulley first" end
     if k=="balancer" and t.balancer and roots and roots.crank>0 then return false,"Remove blower crank pulley first" end
     if k=="belt" and t.belt and d.bay1000 and shadetree_accessories and shadetree_accessories.belted230(d) then
       return false,"Lift off the alternator belt first"
     end
     if k=="belt" and d.bay1000 and d.aux and d.aux.fitted.fan~=0 then return false,"Unbolt and lift off the fan first" end
     for _,outer in ipairs(layer[2]) do
       if t[outer] then return false,"Remove "..names[outer] end
     end
     if k=="chain" and not (t.camgear and t.crankgear) then return false,"Fit both sprockets" end
     for _,inner in ipairs(layer[1]) do
       if not t[inner] then return false,"Fit "..names[inner] end
     end
     if shadetree_front1100 then
       local why=shadetree_front1100.change(d,k)
       if why then return false,why end
     end
     if k=="chain" and shadetree_phase260 and d.bottom then
       local dots=shadetree_phase260.profile.dots
       if not t.chain and d.bottom.angle%360~=dots then return false,"Turn crank to dot up / 3/4 in on snout" end
       d.bottom.angle=dots
       t.chain=not t.chain
       if not t.chain then return true,"Chain off / Scroll the cam gear to match the dots" end
       return true,t.offset==0 and "Dots face / Turn crank once for #1 compression" or "Cam off / E lift chain to correct"
     end
     return toggle(t,k,names[k])
 end
 return false,"Unknown drive component"
end

-- What still holds a fitted head down, in the order it comes apart.
local function attachedLead(d,b)
 for lead,hole in ipairs(d.spark and d.spark.wires or {}) do
  if hole>b*4-4 and hole<=b*4 then return "Disconnect lead "..lead.." from plug "..hole.." first" end
 end
end
function M.held099(d,b)
 local t=d.top
 if d.loc.iron==0 or d.loc.dual==0 then return "Intake manifold is still on" end
 if shadetree_assembly and shadetree_assembly.seal118 and shadetree_assembly.seal118(d,b) then return "Intake gasket is still on" end
 if t.exhaust[b] then return "Exhaust manifold is still on" end
 local rods,bolts=0,0
 for i=b*8-7,b*8 do
   if d.service.rods[i] or d.service.rockers[i] then rods=rods+1 end
   if t.bolt[i]~=0 then bolts=bolts+1 end
 end
 if rods>0 then return "Rockers and pushrods still in" end
 if bolts>0 then return bolts..(bolts==1 and " head bolt" or " head bolts").." still in" end
 return attachedLead(d,b)
end
local function head(d,b)
 local t=d.top
 if d.loc.iron==0 or d.loc.dual==0 then return false,"Remove intake manifold" end
 if t.head[b]~=0 and shadetree_assembly and shadetree_assembly.seal118 and shadetree_assembly.seal118(d,b) then return false,"Take the intake gasket off this head first" end
 if t.exhaust[b] then return false,"Disconnect exhaust" end
 local count=0
 for i=b*8-7,b*8 do
   if d.service.rods[i] or d.service.rockers[i] then return false,"Remove pushrods and rockers" end
   if t.bolt[i]~=0 then return false,"Loosen head bolt "..M.number117(i) end
   count=count+(t.spring[i] and 1 or 0)+(t.valve[i] and 1 or 0)
 end
 local fitted=t.head[b]~=0
 local complete=false
 -- Head bench (heads1000) only once the player has used it. Older saves keep
 -- the legacy whole-head rules.
 local H=d.heads1000~=nil and shadetree_heads1000
 if fitted then
   local lead=attachedLead(d,b)
   if lead then return false,lead end
   if d.service and d.service.lay183 and d.service.lay183["c"..b] then return false,"Lift the valve cover gasket off the head first" end
   if d.spark and d.spark.plugs then
    for i=b*4-3,b*4 do if d.spark.plugs[i] then H=shadetree_heads1000 end end
   end
   -- With valves lying loose in the garage, a half stripped head goes to the
   -- bench, which counts them one by one.
   local missing=d.parts and d.parts.empty510 or {}
   for i=b*8-7,b*8 do
     if missing["surgery:valve"..i] or missing["surgery:spring"..i] then H=H or count~=0 and shadetree_heads1000 end
   end
   if not H and count~=0 and count~=16 then return false,"Store a fully assembled or fully bare head" end
   local id=t.head[b]+(count==16 and 5 or 8)
   if t.stock[id]>=2147483647 then return false,"Head rack full" end
   t.stock[id]=t.stock[id]+1
   transfer(t,id,"head"..b,false)
   t.head[b]=0
   if H then H.off(d,b,id) end
 else
   local id=t.selected
   local hand=t.hand195
   if H and hand and (t.stock[hand.id] or 0)>0 and H.other195 and H.other195(d,b,hand.id,hand.refit) then
     id=hand.id;complete=id<=8
     H.fitOther195(d,b,id,hand.refit)
     H=nil
   end
   local claim=H and d.heads1000["bench"..b]
   if not claim and (id<6 or t.stock[id]<1) then return false,"Select an owned head" end
   complete=id<=8
   if H then
     local other=d.heads1000["bench"..(3-b)]
     if not claim and other and t.head[3-b]==0 and other.sku==id and t.stock[id]<2 then
       return false,"That head is on bench "..(3-b)
     end
     local ok,why=H.ready(d,b)
     if not ok then return false,why end
     id=H.pick(d,b)
     if not id then return false,"Head bench not ready" end
     complete=true
   end
   transfer(t,id,"head"..b,true)
   t.stock[id]=t.stock[id]-1
   t.head[b]=id-(id<=8 and 5 or 8)
 end
 local empty=d.parts and d.parts.empty510
 for j=b*8-7,b*8 do
   t.valve[j],t.spring[j]=complete,complete
   -- A whole head brings its own valves. Loose ones are spares from then on.
   if complete and empty then empty["surgery:valve"..j],empty["surgery:spring"..j]=nil,nil end
 end
 return true,fitted and "Head on rack" or (complete and "Assembled head fitted" or "Bare head fitted / fit valves and springs")
end

-- Quick assembly (heads160): one E works the whole row on a fitted bank.
-- The aimed slot sets the direction. Every rocker on the bank must be off.
local function row(d,b,kind,i)
 local t=d.top
 local on=not t[kind][i]
 for j=b*8-7,b*8 do
   if d.service.rockers[j] then return false,"Remove rocker "..j.." first" end
   if kind=="valve" and not on and t.spring[j] then return false,"Remove spring "..j.." first" end
 end
 local n=0
 for j=b*8-7,b*8 do
   if t[kind][j]~=on and (kind=="valve" or not on or t.valve[j]) then t[kind][j]=on;n=n+1 end
 end
 return true,string.format("Bank %d   %d %s %s",b,n,kind=="valve" and "valves" or "springs",on and "fitted" or "removed")
end

function M.act(d,k,delta)
 if type(d)~="table" or not M.valid(d.top) or type(d.service)~="table" or type(d.loc)~="table" then
   return false,"Invalid assembly"
 end
 local t,s=d.top,d.service
 local bay=s.stage=="vehicle" and shadetree_maintenance
 if (s.stage~="stand" and not bay) or s.index~=0 then return false,"Use the upright stand" end
 if bay and k=="cam" then return false,"Pull the engine for camshaft clearance" end
 if bay and k=="pump" and t.pump and d.systems and d.systems.fitted.radiator>0 and d.systems.links.lowerHose then return false,"Release the lower radiator hose first" end
 if type(k)~="string" or not int(delta,-1,1) then return false,"Invalid top end action" end
 local kind,num=k:match("^(%a+)([1-9]%d?)$")
 if delta~=0 and kind~="bolt" and k~="camgear" then return false,"E at the part" end
 if names[k] then return drive(d,k,delta) end
 local i=tonumber(num)
 if not i or not sizes[kind] or kind=="stock" or i>sizes[kind] then return false,"Unknown top end target" end
 local b=sizes[kind]==2 and i or (i<=8 and 1 or 2)
 if kind=="exhaust" then
   if t.head[b]==0 then return false,"Fit head first" end
   return toggle(t.exhaust,b,"Exhaust")
 end
 if s.covers[b] then return false,"Remove valve cover" end
 if kind=="head" then return head(d,b) end
 if kind=="gasket" then
   if t.head[b]~=0 then return false,"Remove head first" end
   return toggle(t.gasket,b,"Head gasket")
 end
 if t.head[b]==0 then return false,"Fit head first" end
 if kind=="bolt" then
   if delta==0 then return false,"Use U / O to turn head bolt" end
   local wrong=t.gasket[b] and delta>0 and t.bolt[i]<3 and pinched(t,b,i)
   local n=t.bolt[i]+delta
   if n>3 or n<0 then return false,"Head bolt at limit" end
   t.bolt[i]=n
   if wrong then
    t.skew230=t.skew230 or {0,0}
    -- Say nothing here. The deck seam sweats once hot, and a leak-down shows
    -- it, before the gasket lets go.
    if t.skew230[b]==0 then t.skew230[b]=1 end
   elseif delta<0 and t.skew230 then
    local clear=true
    for j=b*8-7,b*8 do if t.bolt[j]>0 then clear=false end end
    if clear then t.skew230[b]=0 end
   end
   return true,"Bolt "..M.number117(i).."  "..({0,20,45,65})[n+1].." / 65 ft-lb"
 end
 if s.rockers[i] then return false,"Remove rocker first" end
 local X=shadetree_heads160
 local quick=X and X.quick(d)
 if kind=="spring" then
   if not t.valve[i] then return false,"Fit valve first" end
   -- Stock springs stay serviceable on the car. Upgraded packs go on the bench.
   local h=type(d.heads1000)=="table" and d.heads1000
   if h and h["perf"..b] then return false,"Pull head "..b.." to service performance springs" end
   if h and h["pack"..b] then
     local pack=X and X.PACKS[h["pack"..b]]
     return false,"Pull head "..b.." to service "..(pack and pack[1] or "upgraded").." springs"
   end
   if quick and not (shadetree_parts and shadetree_parts.repair510 and shadetree_parts.repair510.enabled(d,5)) then return row(d,b,"spring",i) end
   return toggle(t.spring,i,"Spring "..i)
 end
 if t.spring[i] then return false,"Remove spring first" end
 if quick and not (shadetree_parts and shadetree_parts.repair510 and shadetree_parts.repair510.enabled(d,3)) then return row(d,b,"valve",i) end
 return toggle(t.valve,i,"Valve "..i)
end
return M
