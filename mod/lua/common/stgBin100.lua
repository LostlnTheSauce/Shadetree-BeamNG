-- The scrap bin across from the car and the clipboard on the laptop wall.
-- Parts in the bin are ordinary loose parts lying inside four walls, so they
-- can be lifted out again and an older version still reads the save.
local M={}
local fmt,abs,max,min=string.format,math.abs,math.max,math.min
M.bin={x=-4.75,y=-2.55,w=.84,l=1.16,h=.66,floor=.11}
M.board={x=6.49,y=-.6,z=1.55,w=.05,l=.27,h=.38}
local LIMIT=2147483647
local bin,board=M.bin,M.board
local lay100=extensions and require("stgLay100") or dofile("mod/lua/common/stgLay100.lua")
local wall=.03

-- Scrap money by weight and metal, never by condition.
local cargo={crank=14,cam=4,piston=3}
local engine={[2]=1,[8]=2,[9]=2,[10]=4,[17]=5,[22]=12,[24]=2,[25]=2}
local service={battery=10,radiator=14,pumpFan=2,tray160=4,carb=6,disc=4,drum=5,shoe=2,shock=3,rearShock=3,hub=5,caliper=5,tie=2}
local intake={carb=6,sport=6,quad=7,base=1,filter=1,lid=2,iron=8,dual=7,oldL=1,oldR=1,newL=1,newR=1}
local core={gearbox=25,shaft=6,rear=20,clutch=5}

-- What a loose part is worth as scrap, or why it stays out of the bin.
function M.value(d,o)
 if type(o)~="table" then return nil,"Nothing to toss" end
 local r=shadetree_parts and shadetree_parts.repair510
 if r and r.owner090 and r.owner090(d,o) or o.cb065 and o.cb065.owner090 or o.part090 and o.part090.owner or o.trim090 and o.trim090.owner or o.ticketPart080 then
  return nil,"This belongs to a customer"
 end
 if o.box170 then return nil,"Open the box first" end
 if o.press080 or o.service080 or o.haul390 or o.dock130 then return nil,"Finish with this part first" end
 if o.repair510 then return engine[o.repair510.sku] or 1 end
 if o.cargo then
  local c=o.cargo
  if c.k=="head" then return (c.sku==6 or c.sku==9) and 12 or 18 end
  if cargo[c.k] then return cargo[c.k] end
  return nil,"The engine needs this one back"
 end
 if o.coreSku090 then return core[o.coreSku090:match("^%a+")] or 5 end
 if o.drive240 or o.run500 or o.wheel2302 or o.trim090 or o.tire090 then return nil,"Set it down and sell it on the laptop" end
 if o.sku120 then return nil,"Fit the replacement first" end
 if o.source then return nil,"Fit the replacement first" end
 if o.bundle then return nil,"Take the intake apart first" end
 if o.at060 then return nil,"The gearbox needs this one back" end
 if o.minor then return nil,"The engine needs this one back" end
 if o.key then return intake[o.key] or 1 end
 if o.part090 then return service[o.part090.kind] or 1 end
 if o.cb065 then return 1 end
 return nil,"Set it down somewhere else"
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
function M.aimBin(S,eye,f)
 if not S.loft130 or not S.centre then return end
 local t,z=box(S,eye,f,bin,0,.02,2.9)
 -- Through the open top you are looking at the parts, not at the bin.
 if t then return true,z>bin.h-.02 end
end
function M.aimBoard(S,eye,f)
 if not S.loft130 or not S.centre or not eye then return false end
 return box(S,eye,f,board,board.z-board.h*.5,.03,3.6)~=nil
end
function M.inside(o)
 return abs(o.x-bin.x)<bin.w*.5 and abs(o.y-bin.y)<bin.l*.5 and o.z>=bin.floor-.03 and o.z<1.5
end
function M.supports(S,add)
 add(bin.x,bin.y,0,bin.w,bin.l,bin.floor,"metal")
 for _,s in ipairs({-1,1}) do
  add(bin.x+s*(bin.w-wall)*.5,bin.y,0,wall,bin.l,bin.h,"metal")
  add(bin.x,bin.y+s*(bin.l-wall)*.5,0,bin.w,wall,bin.h,"metal")
 end
end
-- What is in the bin right now. Things that only fell in are left alone.
function M.contents(S,skip)
 local ids,sum={},0
 for id,o in pairs(S.data.bay1000 and S.data.bay1000.items or {}) do
  if id~=skip and M.inside(o) then
   local v=M.value(S.data,o)
   if v then ids[#ids+1]=id;sum=sum+v end
  end
 end
 table.sort(ids)
 return ids,sum
end
-- Parts already lying where the bin now stands move to a shelf, once.
function M.clear(S,recover)
 local b=S.data.bay1000
 if not S.loft130 or not b or b.bin100 then return end
 for id,o in pairs(b.items) do
  if id~=S.grip10 and not o.haul390 and not o.press080 and o.z<bin.h
   and abs(o.x-bin.x)<(bin.w+o.w)*.5+.02 and abs(o.y-bin.y)<(bin.l+o.l)*.5+.02 then
   if recover(b,o,id) then o.rx,o.ry,o.rz=o.x,o.y,o.z end
  end
 end
 b.bin100=true
end
local function foot(v)
 local c,n=abs(math.cos(v.yaw or 0)),abs(math.sin(v.yaw or 0))
 return v.w*c+v.l*n,v.w*n+v.l*c
end
-- The lowest spot in the bin that the part's footprint fits, else the middle.
function M.spot(items,skip,o)
 local best
 local lx,ly=max(0,(bin.w-o.w)*.5-wall),max(0,(bin.l-o.l)*.5-wall)
 -- Big parts pack from the corners, small ones land about the middle.
 local big=o.w*o.l>.03
 for _,i in ipairs(big and {-2,2,0,1,-1} or {0,1,-1,2,-2}) do for _,j in ipairs(big and {-3,3,0,1,-1,2,-2} or {0,2,-2,1,-1,3,-3}) do
  local x,y,top=bin.x+lx*i/2,bin.y+ly*j/3,bin.floor
  for id,v in pairs(items) do
   if id~=skip and M.inside(v) and abs(v.x-x)<(foot(v)+o.w)*.5 and abs(v.y-y)<(select(2,foot(v))+o.l)*.5 then top=max(top,v.z+v.h) end
  end
  if not best or top<best[3]-.001 then best={x,y,top} end
 end end
 return best[1],best[2],best[3]
end
local function fits(o)
 return o.w<=bin.w-2*wall and o.l<=bin.l-2*wall or o.l<=bin.w-2*wall and o.w<=bin.l-2*wall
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
 local g=shadetree_bounds1000 and shadetree_bounds1000[o.model]
 if g then lay100.recline(o,g) end
 if not fits(o) then
  lay100.upright(o)
  if not S.grip10 then shadetree_carry1000.take(S,o.cargo) end
  return false,"Too long for the bin"
 end
 -- Turn a long part along the bin instead of changing its size.
 local yaw=o.w>o.l and math.pi/2 or 0
 local fx,fy=yaw>0 and o.l or o.w,yaw>0 and o.w or o.l
 local x,y,z=M.spot(b.items,id,{w=fx,l=fy})
 if z+o.h>1.05 then
  lay100.upright(o)
  if o.cargo and not S.grip10 then shadetree_carry1000.take(S,o.cargo) end
  return false,"The bin is full   /   Cash it in at the front"
 end
 -- Hands are empty again, so leave the heavy-part view as well.
 if o.cargo and not S.grip10 and S.rear1000 then S.surgery,S.shortblock=false,false end
 b.items[id]=o
 o.x,o.y,o.z,o.yaw=x,y,z+.12,yaw
 shadetree_loose1000.drop(o,0,0,-.5)
 S.grip10=nil;S.wake10=true;S.dirtyBench1000=true;S.binAsk100=nil
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("metal",.35,o.h>.15 and .7 or 1.15) end
 return true,o.label.."   /   In the scrap bin"
end
function M.cash(S)
 local ids,sum=M.contents(S,S.grip10)
 if #ids==0 then return false,"The scrap bin is empty" end
 local b=shadetree_business.ensure(S.data)
 local pay=b.economy and sum or 0
 local key=#ids.."/"..sum
 if S.binAsk100~=key or (S.binTime100 or 0)<os.clock() then
  S.binAsk100,S.binTime100=key,os.clock()+8
  return true,fmt("E again   /   %d part%s gone for good%s",#ids,#ids==1 and "" or "s",pay>0 and "   /   +$"..pay or "")
 end
 S.binAsk100=nil
 if b.cash+pay>LIMIT then return false,"Balance limit" end
 local d=S.data
 for _,id in ipairs(ids) do
  local o=d.bay1000.items[id]
  if o.cargo and d.carry1000 then d.carry1000.items[o.cargo.uid]=nil end
  d.bay1000.items[id]=nil
 end
 b.cash=b.cash+pay
 table.insert(b.journal,1,{name="Scrap bin",spec=pay>0 and "+$"..pay or "Sandbox",tip=#ids.." old part"..(#ids==1 and "" or "s")})
 if #b.journal>40 then table.remove(b.journal) end
 S.wake10=true;S.dirtyBench1000=true
 return true,fmt("Scrap man took %d part%s%s",#ids,#ids==1 and "" or "s",pay>0 and "   /   +$"..pay or "")
end
function M.act(S,cmd,delta,eye,f,item,pick)
 if delta~=0 or cmd=="scroll" then return end
 if not S.grip10 and not S.hand and not peek(S) and M.aimBoard(S,eye,f) then
  if shadetree_mode800 and shadetree_mode800.board and shadetree_mode800.board() then return true end
  return
 end
 local at,top=M.aimBin(S,eye,f)
 if not at then return end
 if held(S) or not S.hand and peek(S) then return M.toss(S,item) end
 if S.hand then return false,"Fit the replacement first" end
 -- Lift a part out through the open top when the aim is on one.
 if top and (not pick or pick(S,eye,f,S.data.bay1000.items)) then return end
 return M.cash(S)
end
function M.hint(S,eye,f,pick)
 if not S.grip10 and not S.hand and not peek(S) and M.aimBoard(S,eye,f) then return "Clipboard","E   Read" end
 local at,top=M.aimBin(S,eye,f)
 if not at then return end
 local o=held(S)
 if o then
  local v,why=M.value(S.data,o)
  if not v then return o.label,why end
  local b=S.data.business
  return o.label,"E   Toss in the scrap bin"..(b and b.economy and "   /   $"..v or "")
 end
 if peek(S) then return "Scrap bin","E   Toss it in" end
 if S.hand then return "Scrap bin","Fit the replacement first" end
 local ids,sum=M.contents(S)
 if top and #ids>0 and (not pick or pick(S,eye,f,S.data.bay1000.items)) then return end
 if #ids==0 then return "Scrap bin","Empty   /   Bring an old part and press E" end
 local ask=S.binAsk100==#ids.."/"..sum and (S.binTime100 or 0)>=os.clock()
 return "Scrap bin",(ask and "E again   /   " or "E   Cash in   /   ")..#ids..(#ids==1 and " part" or " parts")..(S.data.business and S.data.business.economy and "   /   $"..sum or "")
end
function M.position(S,spawn,move)
 if not S.loft130 then return end
 for k,p in pairs({scrapBin100=vec3(bin.x,bin.y,0),clipboard100=vec3(board.x,board.y,board.z)}) do
  if not S.objects[k] then spawn(k,k,true) end
  move(k,S.centre+S.rot*p,S.rot)
 end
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
 if S.loft130 then
  if M.inside(o) then return "scrap bin" end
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
