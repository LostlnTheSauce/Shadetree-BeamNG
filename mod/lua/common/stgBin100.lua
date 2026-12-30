-- The scrap pile outside and the clipboard on the laptop wall.
-- The pile is a steel sheet on timbers against the right outside wall, just
-- round the front corner. Junk on it is ordinary loose parts, so any of it can
-- be lifted off again until the scrap man has been.
local M={}
local fmt,abs,max,min=string.format,math.abs,math.max,math.min
M.pile={x=8.05,y=-11.6,w=1.3,l=2.6,h=.06}
M.board={x=6.49,y=-.6,z=1.55,w=.05,l=.27,h=.38}
-- Where the indoor bin stood up to 1.8.3. Only used to carry its contents out.
local old={x=-4.75,y=-2.55,w=.84,l=1.16}
local LIMIT=2147483647
local pile,board=M.pile,M.board
local lay100=extensions and require("stgLay100") or dofile("mod/lua/common/stgLay100.lua")

-- Scrap money by weight and metal, never by condition.
local cargo={crank=14,cam=4,piston=3}
local engine={[2]=1,[8]=2,[9]=2,[10]=4,[17]=5,[22]=12,[24]=2,[25]=2}
local service={oilPan=5,oilPan2=6,mountL=2,mountR=2,alt=6,fan=2,fan2=4,battery2=12,radiator2=9,radiator4=11,battery=10,radiator=14,pumpFan=2,tray160=4,carb=6,disc=4,drum=5,shoe=2,shock=3,rearShock=3,hub=5,caliper=5,tie=2}
local intake={carb=6,sport=6,quad=7,base=1,filter=1,lid=2,iron=8,dual=7,oldL=1,oldR=1,newL=1,newR=1}
local core={gearbox=25,shaft=6,rear=20,clutch=5}

-- What a loose part is worth as scrap, or why it stays off the pile.
function M.value(d,o,on)
 if type(o)~="table" then return nil,"Nothing to toss" end
 if o.model=="partsTray140" then return nil,"Toss scrap parts one at a time" end
 local head=o.cargo and o.cargo.k=="head" and o.cargo.refit and o.cargo.n and d.heads1000 and d.heads1000["bench"..o.cargo.n]
 if head and head.seats140 then return nil,"Fit the head and remove its plugs first" end
 local r=shadetree_parts and shadetree_parts.repair510
 if r and r.owner090 and r.owner090(d,o) or o.cb065 and o.cb065.owner090 or o.part090 and o.part090.owner or o.trim090 and o.trim090.owner or o.ticketPart080 then
  return nil,"This belongs to a customer"
 end
 if o.box170 then return nil,"Open the box first" end
 if o.press080 or o.service080 or o.haul390 or o.dock130 then return nil,"Finish with this part first" end
 if o.repair510 then return engine[o.repair510.sku] or 1 end
 if o.part090 and o.part090.takeoff142 then return service[o.part090.kind] or 1 end
 if o.cargo then
  local c=o.cargo
  if c.k=="head" then return (c.sku==6 or c.sku==9) and 12 or 18 end
  if cargo[c.k] then return cargo[c.k] end
  return nil,"The engine needs this one back"
 end
 if o.coreSku090 then return core[o.coreSku090:match("^%a+")] or 5 end
 if o.wheel2302 and shadetree_undercar and shadetree_undercar.scrapWheel170 then
  return shadetree_undercar.scrapWheel170(d,o)
 end
 if o.tire090 then return 0 end
 if o.trim090 and o.trim090.kind=="cap" then return nil,"Keep the cap to refit on the wheel" end
 if o.run500 or o.drive240 and o.drive240~="core090" then
  local owner=o.run500 and shadetree_running600 or not o.run500 and shadetree_undercar
  if owner and owner.scrap184 then return owner.scrap184(d,o,false,on) end
 end
 if o.drive240 or o.run500 or o.wheel2302 or o.trim090 then return nil,"Set it down and sell it on the laptop" end
 if o.sku120 then return nil,"Fit the replacement first" end
 if o.source then return nil,"Fit the replacement first" end
 if o.neck184 then return nil,"Unbolt the thermostat housing first" end
 if o.bundle then return nil,"Take the intake apart first" end
 if o.at060 then return nil,"The gearbox needs this one back" end
 if o.minor then return nil,"The engine needs this one back" end
 if o.key then return intake[o.key] or 1 end
 if o.part090 then return service[o.part090.kind] or 1 end
 if o.cb065 then return 1 end
 return nil,"Set it down somewhere else"
end

-- What the scale reads, in pounds. Light alloy and copper pay more per pound.
local rate={crank=.22,cam=.42,piston=1.7,head=.36,carb=1.1,sport=1.1,quad=1,dual=.32,iron=.18,radiator=.6,radiator2=.45,radiator4=.45,battery=.26,battery2=.27,alt=.5}
function M.weight(d,o,value)
 if o.tire090 then return 22 end
 if o.wheel2302 then return 42 end
 if o.drive240 and (o.coreSku090 or o.drive240):match("^gearbox") then return 115 end
 local k=o.cargo and o.cargo.k or o.key or o.part090 and o.part090.kind
 return max(1,math.floor((value or 1)/(rate[k] or .24)+.5))
end

local function slab(p,a,lo,hi,near,far)
 if abs(a)<1e-6 then if p<lo or p>hi then return end;return near,far end
 local u,v=(lo-p)/a,(hi-p)/a
 if u>v then u,v=v,u end
 near,far=max(near,u),min(far,v)
 if near<=far then return near,far end
end
local function box(S,eye,f,b,z,pad,reach)
 local r=eye-S.centre
 local x,y=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 local px,py,ax,ay=r:dot(x),r:dot(y),f:dot(x),f:dot(y)
 local n,m=slab(px,ax,b.x-b.w*.5-pad,b.x+b.w*.5+pad,0,reach)
 if n then n,m=slab(py,ay,b.y-b.l*.5-pad,b.y+b.l*.5+pad,n,m) end
 if n then n,m=slab(r.z,f.z,z-pad,z+b.h+pad,n,m) end
 if n then return n,r.z+f.z*n end
end
function M.inside(o)
 return not (o.trunk170 or o.road170 or o.haul390 or o.chest095) and abs(o.x-pile.x)<pile.w*.5+.02 and abs(o.y-pile.y)<pile.l*.5+.02 and o.z>-.1 and o.z<6
end
local function foot(v)
 local c,n=abs(math.cos(v.yaw or 0)),abs(math.sin(v.yaw or 0))
 return v.w*c+v.l*n,v.w*n+v.l*c
end
-- Body panels lying on the pile, as boxes. They keep their own records.
local function panels(S)
 local C=shadetree_coach600
 return C and C.pile184 and C.pile184(S) or {}
end
local function height(S)
 local top=pile.h
 for id,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
  if id~=S.grip10 and M.inside(o) then top=max(top,o.z+o.h) end
 end
 for _,p in ipairs(panels(S)) do top=max(top,p.box.z+p.box.h) end
 return top
end
function M.aimBin(S,eye,f)
 if not S.loft130 or not S.centre or S.road170 then return end
 local r=eye-S.centre
 if abs(r:dot(S.rot*vec3(1,0,0))-pile.x)>4 or abs(r:dot(S.rot*vec3(0,1,0))-pile.y)>4.6 then return end
 return box(S,eye,f,{x=pile.x,y=pile.y,w=pile.w,l=pile.l,h=height(S)+.05},-.06,.02,3.2)~=nil
end
function M.aimBoard(S,eye,f)
 if not S.loft130 or not S.centre or not eye then return false end
 return box(S,eye,f,board,board.z-board.h*.5,.03,3.6)~=nil
end
function M.supports(S,add)
 add(pile.x,pile.y,0,pile.w,pile.l,pile.h,"metal")
 for _,p in ipairs(panels(S)) do
  local w,l=foot(p.box)
  add(p.box.x,p.box.y,p.box.z,w,l,p.box.h,"metal")
 end
end
-- Everything the scrap man would take now, and what it weighs and pays.
-- Whatever merely fell here and still belongs somewhere is left alone.
function M.contents(S,skip)
 local ids,sum,lb,names,panel,stay={},0,0,{},{},0
 local d=S.data
 local bay=d.bay1000 and d.bay1000.items or {}
 local function on(id) return bay[id] and id~=skip and M.inside(bay[id]) end
 for id,o in pairs(bay) do
  if id~=skip and M.inside(o) and not (shadetree_crew100 and shadetree_crew100.claimed and shadetree_crew100.claimed(d,id)) then
   local v=M.value(d,o,on)
   if v then ids[#ids+1]=id;sum=sum+v;lb=lb+M.weight(d,o,v);names[id]=o.label else stay=stay+1 end
  end
 end
 local C=shadetree_coach600
 if C and C.binParts170 then
  C.binParts170(S,function(sku,value,it,pounds)
   local id="panel:"..sku
   panel[id]=it;names[id]=it.label
   ids[#ids+1]=id
   sum,lb=sum+value,lb+(pounds or value*4)
  end)
 end
 table.sort(ids)
 return ids,sum,panel,lb,names,stay
end
-- The lowest spot on the pile that the part's footprint fits, else the middle.
-- Never full: a crowded pile only gets taller.
local function over(a,x,y,w,l)
 local aw,al=foot(a)
 return abs(a.x-x)<(aw+w)*.5-.012 and abs(a.y-y)<(al+l)*.5-.012
end
function M.spot(S,skip,o)
 local best
 local lx,ly=max(0,(pile.w-o.w)*.5),max(0,(pile.l-o.l)*.5)
 local solid={}
 for id,v in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do if id~=skip and id~=S.grip10 and M.inside(v) then solid[#solid+1]=v end end
 for _,p in ipairs(panels(S)) do if p.sku~=skip then solid[#solid+1]=p.box end end
 -- Big parts pack from the wall and corners, small ones land about the middle.
 local big=o.w*o.l>.06
 for _,i in ipairs(big and {-3,3,0,-2,2,-1,1} or {0,-1,1,-2,2,-3,3}) do for _,j in ipairs(big and {-5,5,0,-4,4,-2,2,-3,3,-1,1} or {0,-1,1,-2,2,-3,3,-4,4,-5,5}) do
  local x,y,top=pile.x+lx*i/3,pile.y+ly*j/5,pile.h
  for _,v in ipairs(solid) do if over(v,x,y,o.w,o.l) then top=max(top,v.z+v.h) end end
  if not best or top<best[3]-.001 then best={x,y,top} end
 end end
 return best[1],best[2],best[3]
end
-- When something is pulled out, what lay on it comes down.
function M.settle(S)
 local all={}
 for id,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
  if id~=S.grip10 and not (o.trunk170 or o.road170 or o.haul390 or o.chest095) and abs(o.x-pile.x)<3 and abs(o.y-pile.y)<4 then
   all[#all+1]={b=o,z=o.z,id=tostring(id),item=true,stay=not o.sleep or not M.inside(o)}
  end
 end
 for _,p in ipairs(panels(S)) do all[#all+1]={b=p.box,z=p.box.z,id=p.sku,floor=p.floor} end
 if #all==0 then return false end
 table.sort(all,function(a,b) if a.z~=b.z then return a.z<b.z end;return a.id<b.id end)
 local moved
 for i,a in ipairs(all) do
  local w,l=foot(a.b)
  local top=pile.h
  for j=1,i-1 do local b=all[j].b;if over(b,a.b.x,a.b.y,w,l) and b.z+b.h<=a.z+.02 then top=max(top,b.z+b.h) end end
  if not a.stay and top<a.b.z-.012 then
   a.b.z,moved=top,true
   if a.item then a.b.rx,a.b.ry,a.b.rz=a.b.x,a.b.y,top else a.floor[3]=top end
  end
 end
 if moved then S.surfaces10=nil end
 return moved
end
local function lay(S,id,o)
 local g=shadetree_bounds1000 and shadetree_bounds1000[o.model]
 if g then lay100.recline(o,g) end
 local turn=o.w>o.l and math.pi/2 or 0
 -- A few degrees of twist, always the same for the same part.
 local n=0
 for i=1,#tostring(id) do n=(n*31+tostring(id):byte(i))%997 end
 if o.w<1 and o.l<1.6 then turn=turn+(n%25-12)*.012 end
 o.yaw=turn
 local w,l=foot(o)
 o.x,o.y,o.z=M.spot(S,id,{w=w,l=l})
 o.rx,o.ry,o.rz=o.x,o.y,o.z
 -- At rest at once. The box physics would slide an overhanging part off.
 o.vx,o.vy,o.vz,o.still,o.sleep=0,0,0,0,true
 S.surfaces10=nil
end
-- Up to 1.8.3 the bin was indoors. Its contents go out to the pile, once.
function M.clear(S)
 local b=S.data.bay1000
 if not S.loft130 or not b or b.pile184 then return end
 local list={}
 if b.bin100 then
  for id,o in pairs(b.items) do
   if id~=S.grip10 and not (o.trunk170 or o.road170 or o.haul390 or o.press080 or o.chest095)
    and abs(o.x-old.x)<old.w*.5 and abs(o.y-old.y)<old.l*.5 and o.z>=.08 and o.z<1.5 then list[#list+1]=id end
  end
 end
 table.sort(list,function(x,y) local p,q=b.items[x],b.items[y];if p.z~=q.z then return p.z<q.z end;return x<y end)
 for _,id in ipairs(list) do lay(S,id,b.items[id]) end
 local C=shadetree_coach600
 if C and C.stagePile184 then C.stagePile184(S) end
 b.bin100,b.pile184=true,true
 S.surfaces10=nil
end
local function held(S)
 local b=S.data.bay1000
 return S.grip10 and b and b.items[S.grip10]
end
local function peek(S)
 local c=S.data.cargo700
 for _,v in ipairs(c and c.items or {}) do if v.slot==0 then return true end end
 return S.carry~=nil
end
function M.toss(S,item)
 local b=S.data.bay1000
 local o,id=held(S),S.grip10
 if o then
  local v,why=M.value(S.data,o)
  if not v then return false,why end
 end
 if not o then
  -- Heavy parts leave the hands through the same record as setting them down.
  local c,msg=shadetree_carry1000.stow(S)
  if not c then return false,msg end
  o=item(shadetree_carry1000.model(c),shadetree_carry1000.label(c));o.cargo=c
  local r=shadetree_parts and shadetree_parts.repair510
  if r and r.head and r.head(o) then o.h=.179 end
  id=shadetree_bay1000.key170(b)
  if not M.value(S.data,o) then
   if shadetree_carry1000.take(S,c) then return false,select(2,M.value(S.data,o)) end
  end
 end
 -- Hands are empty again, so leave the heavy-part view as well.
 if o.cargo and not S.grip10 and S.rear1000 then S.surgery,S.shortblock=false,false end
 b.items[id]=o
 o.trunk170,o.road170=nil,nil
 lay(S,id,o)
 S.grip10=nil;S.wake10=true;S.dirtyBench1000=true
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("metal",.35,o.h>.15 and .7 or 1.15) end
 return true,o.label.."   /   On the scrap pile"
end
local function pounds(n) return n<10 and n.." lb" or fmt("%d lb",math.floor(n/5+.5)*5) end
-- What the phone shows before you call him.
function M.quote(d)
 local ids,_,_,lb,names,stay=M.contents({data=d})
 local t={}
 for _,id in ipairs(ids) do t[#t+1]=tostring(names[id]) end
 table.sort(t)
 return {n=#ids,lb=pounds(lb),names=t,stay=stay}
end
-- He weighs it, pays and leaves. Whatever is in a hand stays.
function M.haul(S)
 local d=S.data
 local ids,sum,panel,lb=M.contents(S,S.grip10)
 if #ids==0 then return false,"Nothing on the scrap pile" end
 local b=shadetree_business.ensure(d)
 local pay=b.economy and sum or 0
 if b.cash+pay>LIMIT then return false,"Balance limit" end
 local bay=d.bay1000.items
 local function on() return true end
 for _,id in ipairs(ids) do
  if panel[id] then shadetree_coach600.binTake170(S,panel[id])
  elseif bay[id] then
   local o=bay[id]
   if o.cargo and d.carry1000 then d.carry1000.items[o.cargo.uid]=nil end
   if o.wheel2302 then shadetree_undercar.scrapWheel170(d,o,true)
   elseif o.run500 and shadetree_running600 and shadetree_running600.scrap184 then shadetree_running600.scrap184(d,o,true,on)
   elseif o.drive240 and o.drive240~="core090" and shadetree_undercar and shadetree_undercar.scrap184 then shadetree_undercar.scrap184(d,o,true,on) end
   bay[id]=nil
  end
 end
 b.cash=b.cash+pay
 table.insert(b.journal,1,{name="Scrap man",spec=b.economy and "+$"..pay or "Sandbox",tip=pounds(lb).."   /   "..#ids.." old part"..(#ids==1 and "" or "s")})
 if #b.journal>40 then table.remove(b.journal) end
 S.surfaces10=nil;S.wake10=true;S.dirtyBench1000=true
 M.settle(S)
 return true,"Scrap man hauled off "..pounds(lb)..(b.economy and "   /   +$"..pay or "")
end
function M.act(S,cmd,delta,eye,f,item)
 if delta~=0 or cmd=="scroll" then return end
 if not S.grip10 and not S.hand and not peek(S) and M.aimBoard(S,eye,f) then
  if shadetree_mode800 and shadetree_mode800.board and shadetree_mode800.board() then return true end
  return
 end
 if not (S.grip10 or S.hand or peek(S)) or not M.aimBin(S,eye,f) then return end
 if held(S) or not S.hand then return M.toss(S,item) end
 return false,"Fit the replacement first"
end
function M.hint(S,eye,f,pick)
 if not S.grip10 and not S.hand and not peek(S) and M.aimBoard(S,eye,f) then return "Clipboard","E   Read" end
 if not M.aimBin(S,eye,f) then return end
 local o=held(S)
 if o then
  local v,why=M.value(S.data,o)
  if not v then return o.label,why end
  return o.label,"E   Toss on the scrap pile"
 end
 if peek(S) then return "Scrap pile","E   Toss it on" end
 if S.hand then return "Scrap pile","Fit the replacement first" end
 -- With empty hands the junk itself answers first.
 if S.coach and S.coach.held or pick and pick(S,eye,f,S.data.bay1000.items) then return end
 for _,p in ipairs(panels(S)) do
  local w,l=foot(p.box)
  if box(S,eye,f,{x=p.box.x,y=p.box.y,w=w,l=l,h=p.box.h},p.box.z,.03,2.9) then return end
 end
 local ids,_,_,lb,_,stay=M.contents(S)
 if #ids==0 and stay>0 then return "Scrap pile","He cannot take these   /   Bring the rest of the set or take them back" end
 if #ids==0 then return "Scrap pile","Empty   /   Bring any old part and press E" end
 return "Scrap pile   /   About "..pounds(lb),"Call the scrap man from your phone"
end
function M.position(S,spawn,move)
 if not S.loft130 then return end
 for k,p in pairs({scrapPile184=vec3(pile.x,pile.y,0),clipboard100=vec3(board.x,board.y,board.z)}) do
  if not S.objects[k] then spawn(k,k,true) end
  move(k,S.centre+S.rot*p,S.rot)
 end
 M.settle(S)
end

-- Clipboard ------------------------------------------------------------------
local NOTE=400
function M.clean(s)
 if type(s)~="string" then return "" end
 s=s:gsub("\r\n?","\n"):gsub("[%z\1-\9\11-\31\127]"," ")
 if #s>NOTE then
  s=s:sub(1,NOTE)
  -- Never cut a letter in half.
  while #s>0 and s:byte(-1)>=128 and s:byte(-1)<192 do s=s:sub(1,-2) end
  if #s>0 and s:byte(-1)>=192 then s=s:sub(1,-2) end
 end
 return s
end
function M.note(d,s)
 if type(d)~="table" or not d.business then return false end
 s=M.clean(s)
 local old=type(d.business.board100)=="table" and d.business.board100.t or ""
 if s==old then return false end
 d.business.board100=s~="" and {t=s} or nil
 return true
end
local function where(S,id,o)
 if not S or not S.centre then return "" end
 if S.grip10==id then return "in hand" end
 if o.chest095 and type(o.chest095)=="table" then return "drawer "..tostring(o.chest095.n) end
 local items=S.data and S.data.bay1000 and S.data.bay1000.items
 local tray=items and items.partsTray140
 if tray and math.abs(o.z-tray.z-tray.h)<.005 and math.abs(o.x-tray.x)<.26 and math.abs(o.y-tray.y)<.15 then return "parts tray" end
 if S.loft130 then
  if M.inside(o) then return "scrap pile" end
  if o.trunk170 then return "trunk" end
  if o.road170 then return "roadside" end
  if o.y< -9 then return "outside" end
  if o.z<.28 and o.y<6.6 then return "floor" end
  if o.x>3.6 and o.x<5.2 and o.y<4 then return "laptop bench" end
  if o.x< -4 and o.y<4.6 then return "long bench" end
  if o.x< -5 then return "wash bench" end
  if o.y>6.2 then return abs(o.x-.89)<1.45 and "back bench" or "shelves" end
  if o.x>5.9 then return "side bench" end
 end
 return o.z<.28 and "floor" or "bench"
end
-- Everything the player took off, grouped, with where it lies now. Seats that
-- are empty because the part is gone say so. Nothing here reads condition.
function M.off(d,S)
 local groups,order={},{}
 local function add(label,n,at)
  local g=groups[label]
  if not g then g={label=label,n={},at={}};groups[label]=g;order[#order+1]=g end
  if n then g.n[#g.n+1]=n end
  g.count=(g.count or 0)+1
  if at and at~="" then g.at[at]=(g.at[at] or 0)+1 end
 end
 if S and S.data==d and shadetree_coach600 and shadetree_coach600.binParts170 then
  shadetree_coach600.binParts170(S,function(_,_,it) add(it.label,nil,"scrap pile") end)
 end
 local seats,b={},d.bay1000 or {}
 local rows={}
 for id,o in pairs(b.items or {}) do rows[#rows+1]={id,o} end
 table.sort(rows,function(x,y) return x[1]<y[1] end)
 for _,e in ipairs(rows) do
  local id,o=e[1],e[2]
  local r=o.repair510
  local mine=r and r.index and not r.used or o.source or o.minor or o.cargo and (o.cargo.n or o.cargo.refit or not o.cargo.sku)
   or o.sku120 or o.run500 or o.drive240 and o.drive240~="core090" or o.wheel2302 or o.trim090
  local gone=o.box170 or o.part090 and (o.part090.owner or o.part090.parcel) or o.trim090 and o.trim090.owner
  if mine and not gone then
   local label,n=tostring(o.label or "Part"):match("^(.-)%s+/%s+From cyl (%d+)$")
   if not label and o.minor then label,n=tostring(o.label):match("^(%a[%a ]-) (%d+)$") end
   if label=="Plug" then label="Spark plug" end
   if not label then label=tostring(o.label or "Part"):gsub("^Project%s+/%s+",""):gsub("%s+/%s+",", ") end
   if r and r.slot then seats[r.sku..":"..r.index]=true end
   add(label,tonumber(n),where(S,id,o))
  end
 end
 local out={}
 for _,g in ipairs(order) do
  table.sort(g.n)
  local seen,nums={},{}
  for _,n in ipairs(g.n) do if not seen[n] then seen[n]=true;nums[#nums+1]=n end end
  local label=g.label
  if #nums==8 then label=label.."s, all" elseif #nums>0 then label=label..((#nums>1 or g.count>1) and "s" or "").."  "..table.concat(nums," ") elseif g.count>1 then label=label.."  x"..g.count end
  local places={}
  for k in pairs(g.at) do places[#places+1]=k end
  table.sort(places)
  out[#out+1]={label,#places>1 and "mixed" or places[1] or ""}
 end
 return out
end
-- Only tests the player ran, newest first.
function M.readings(d)
 local out={}
 local log=d.health and type(d.health.log096)=="table" and d.health.log096 or {}
 local press,leak,pw,lw={},{},nil,nil
 local rest={}
 for _,r in ipairs(log) do
  local i=tonumber(tostring(r.k):match("plug(%d)$"))
  local dry,loss=tostring(r.s):match("Dry (%d+) psi"),tostring(r.s):match("(%d+)%% loss")
  if i and dry then press[i]=press[i] or dry;pw=pw or r.w
  elseif i and loss then leak[i]=leak[i] or loss.."%";lw=lw or r.w
  else rest[#rest+1]={r.n,(tostring(r.s):gsub("%s+/%s+",", ")),r.w} end
 end
 local function eight(name,t,w)
  if not next(t) then return end
  local a={}
  for i=1,8 do a[i]=t[i] or "–" end
  out[#out+1]={name,table.concat(a,"  ",1,4),w}
  out[#out+1]={"",table.concat(a,"  ",5,8),""}
 end
 eight("Compression 1–8",press,pw)
 eight("Leak-down 1–8",leak,lw)
 for i=1,min(4,#rest) do out[#out+1]=rest[i] end
 local runs=d.business and d.business.racing500 and d.business.racing500.runs
 for _,t in ipairs(type(runs)=="table" and runs or {}) do
  if t.kind=="drag" and t.valid and type(t.elapsed)=="number" then
   out[#out+1]={"Last pass",fmt("%.3f s @ %.1f",t.elapsed,t.mph or 0),""};break
  end
 end
 return out
end
function M.payload(d,S)
 d=d or {}
 local off=M.off(d,S)
 local more=max(0,#off-24)
 while #off>24 do table.remove(off) end
 local stand=S and S.primary1000~=nil
 local note=d.business and type(d.business.board100)=="table" and d.business.board100.t
 return {title=stand and "Engine on the stand" or "Barstow",date=shadetree_clock600 and d.business and shadetree_clock600.label and shadetree_clock600.label(d) or "",
  off=off,more=more,readings=M.readings(d),note=M.clean(note or ""),limit=NOTE}
end
return M
