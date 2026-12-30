-- Physical trays for removed major engine components. Opt in on the laptop.
-- Engine stock and fitted flags stay authoritative. A tray item is only a
-- placed view of one unit that is already counted, so nothing is added twice.
-- Covered parts bench outside at x=-6 y=-6, solvent washer at x=-7.8 y=-6.
local M={}
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local up=vec3(0,0,1)
local kinds={"cam","head","crank","piston"}
local number={cam=1,head=2,crank=3,piston=4}
local timing={"chain","camgear","crankgear"}
local cams={"Factory cam","RV cam","Street cam","Street/Strip cam","Competition cam"}
local heads={[6]="Factory head",[7]="Street head",[8]="Competition head",[9]="Bare factory head",[10]="Bare street head",[11]="Bare competition head"}
local titles={chain="Timing chain",camgear="Cam gear",crankgear="Crank gear",pan="Oil pan"}
local skus={cam={1,5},head={6,11},crank={3,4},piston={7,11}}
local origins={head=2,piston=8}
local fields={k=true,sku=true,rod=true,n=true,slot=true,clean=true,seen=true,refit=true}
-- Bench frame: x along the 2.4 m top, +y faces the garage door. Main deck
-- pads at .92, raised back shelf at 1.30.
M.bench=vec3(-6,-6,0)
M.washer=vec3(-7.8,-6,0)
local washerTop=vec3(-7.8,-6,.95)
local slots={}
local function tray(k,x,y,z,r) slots[#slots+1]={k=k,x=x,y=y,z=z,r=r} end
tray("head",-6.9,-6.2,.92,.2);tray("head",-6.35,-6.2,.92,.2);tray("crank",-5.5,-6.2,.92,.3)
for i=1,8 do tray("piston",-7.05+(i-1)*.14,-5.78,.92,.065) end
tray("pan",-5.4,-5.78,.92,.25)
tray("cam",-6.8,-6.33,1.30,.25);tray("cam",-6.1,-6.33,1.30,.25)
tray("chain",-5.55,-6.33,1.30,.1);tray("camgear",-5.3,-6.33,1.30,.08);tray("crankgear",-5.1,-6.33,1.30,.06)
M.slots=slots
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
-- Map the original tray coordinates to the rail-side drawer bench.
local function at(S,p)
 if S.loft130 then p=vec3(-6.11+(p.y+6),5.73-(p.x+6),p.z) end
 return S.centre+S.rot*p
end
local function along(S) return S.rot*(S.loft130 and vec3(0,-1,0) or vec3(1,0,0)) end
local function front(S) return S.rot*(S.loft130 and vec3(1,0,0) or vec3(0,1,0)) end
local function slotAt(S,i) local s=slots[i];return at(S,vec3(s.x,s.y,s.z)) end
local function name(v)
 if v.k=="cam" then return cams[v.sku] end
 if v.k=="head" then return heads[v.sku] end
 local p=shadetree_bottom and shadetree_bottom.products
 if v.k=="crank" then return p and p[v.sku][1] or "Crankshaft" end
 if v.k=="piston" then return p and p[v.sku][1].." + "..p[v.rod][1] or "Piston and rod" end
 return titles[v.k]
end
local function fromCarry(d,h)
 local n=origins[kinds[h.kind]]
 return {k=kinds[h.kind],sku=h.id,rod=h.kind==4 and (h.rod or d.bottom.wantRod) or nil,n=n and int(h.n,1,n) and h.n or nil,refit=h.refit and true or nil,clean=h.clean and true or nil}
end
local function same(h,v)
 return h and number[v.k]==h.kind and h.id==v.sku and (h.kind~=4 or h.rod==v.rod)
end
local function held(c)
 for i,v in ipairs(c.items) do if v.slot==0 then return v,i end end
end
local function taken(c,i)
 for _,v in ipairs(c.items) do if v.slot==i then return v end end
end
local function free(c,k)
 for i,s in ipairs(slots) do if s.k==k and not taken(c,i) then return i end end
end
local function ensure(d)
 local c=d.cargo700
 if type(c)~="table" then c={on=false,auto=true,items={}};d.cargo700=c end
 return c
end

function M.valid(d)
 local c=type(d)=="table" and d.cargo700
 if c==nil then return true end
 if type(c)~="table" or type(c.items)~="table" then return false end
 if c.on~=nil and type(c.on)~="boolean" or c.auto~=nil and type(c.auto)~="boolean" then return false end
 for k in pairs(c) do if k~="on" and k~="auto" and k~="items" then return false end end
 for k in pairs(c.items) do if not int(k,1,#c.items) then return false end end
 local used,hand={},false
 for _,v in ipairs(c.items) do
  if type(v)~="table" then return false end
  for k in pairs(v) do if not fields[k] then return false end end
  local s=v.slot
  if not titles[v.k] and not number[v.k] or not int(s,0,#slots) then return false end
  if s==0 then
   if hand or number[v.k] then return false end
   hand=true
  elseif used[s] or slots[s].k~=v.k then return false
  else used[s]=true end
  local r=skus[v.k]
  if r then
   local extra=v.k=="crank" and int(v.sku,12,13) or v.k=="piston" and int(v.sku,14,17)
   if not extra and not int(v.sku,r[1],r[2]) then return false end
  elseif v.sku~=nil then return false end
  if v.k=="piston" then if not int(v.rod,5,6) then return false end
  elseif v.rod~=nil then return false end
  if v.n~=nil and not (origins[v.k] and int(v.n,1,origins[v.k])) then return false end
  for _,f in ipairs({"clean","seen","refit"}) do if v[f]~=nil and type(v[f])~="boolean" then return false end end
 end
 return true
end

-- Remaining units per engine. Rack stock for castings and rotating parts,
-- one removed unit for each detached timing piece or pan.
local function budget(S,d)
 local t,b=d.top,d.bottom
 local left={}
 for i=1,11 do left["t"..i]=t.stock[i] or 0 end
 for i=1,17 do left["b"..i]=b.stock[i] or 0 end
 for _,k in ipairs(timing) do left[k]=t[k] and 0 or 1 end
 left.pan=b.pan and 0 or 1
 local h=S and S.carry
 if h and h.id then
  local key=(h.kind<3 and "t" or "b")..h.id
  left[key]=(left[key] or 0)-1
  if h.kind==4 and h.rod then left["b"..h.rod]=(left["b"..h.rod] or 0)-1 end
 end
 return left
end
local function claim(left,v)
 local a=(v.k=="cam" or v.k=="head") and "t"..v.sku or (v.k=="crank" or v.k=="piston") and "b"..v.sku or v.k
 local r=v.rod and "b"..v.rod
 if (left[a] or 0)<1 or r and (left[r] or 0)<1 then return false end
 left[a]=left[a]-1
 if r then left[r]=left[r]-1 end
 return true
end
-- Normal refit controls, sales or swaps can consume a unit on a tray.
-- Drop any view that no longer has a unit behind it.
local function reconcile(d)
 local c=d.cargo700
 if type(c)~="table" or type(c.items)~="table" or not d.top or not d.bottom then return 0 end
 local left,keep=budget(nil,d),{}
 for _,v in ipairs(c.items) do if claim(left,v) then keep[#keep+1]=v end end
 local gone=#c.items-#keep
 c.items=keep
 return gone
end
M.reconcile=reconcile
-- A part left in hand when the bench closed goes back on its tray.
local function session(S)
 if S.cargo700Data==S.data then return end
 S.cargo700Data=S.data
 local c=S.data.cargo700
 local v=c and held(c)
 if v then v.slot=free(c,v.k) or 0 end
end

function M.rows(d,page)
 if page~=1 then return {} end
 local c=type(d.cargo700)=="table" and d.cargo700 or {items={}}
 local r={}
 local function row(name,spec,tip,action) r[#r+1]={name=name,spec=spec,tip=tip,action=action,price=0} end
 local hand,washed=held(c),0
 for _,v in ipairs(c.items) do if v.clean then washed=washed+1 end end
 row("Physical parts handling",c.on and "On   /   covered bench outside left" or "Off",
  "Removed heads, cam, timing set, crank, rods and pistons and the oil pan go to padded trays at the covered parts bench. K pick up or set down, U / O inspect, K at the solvent washer. Normal refit controls still work.",
  c.on and "Turn off" or "Turn on")
 row("Removed parts",c.auto==false and "Carry by hand" or "Auto shelve",
  "Auto shelve puts each removed part on its tray. Carry by hand keeps it in your hands until you set it down.","Switch")
 row("Quick store",(hand and name(hand).." in hand" or "Hands free").."   /   "..#c.items.." on trays, "..washed.." washed",
  "Puts the timing part or pan in hand straight onto its tray. K at the bench top does the same.","Store")
 return r
end
function M.buy(d,i,page)
 if page~=1 then return false,"Select an option" end
 local c=ensure(d)
 if i==1 then
  c.on=not c.on
  local v=held(c)
  if v and not c.on then
   local s=free(c,v.k)
   if s then v.slot=s else for j,w in ipairs(c.items) do if w==v then table.remove(c.items,j);break end end end
  end
  return true,c.on and "Parts bench trays in use   /   outside left" or "Parts bench trays off"
 elseif i==2 then
  c.auto=c.auto==false
  return true,c.auto and "Removed parts auto shelve" or "Removed parts stay in hand"
 elseif i==3 then
  local v=held(c)
  if not v then return false,"Nothing in hand" end
  local s=free(c,v.k)
  if not s then return false,"Tray full" end
  v.slot=s
  return true,name(v).." on tray"
 end
 return false,"Select an option"
end

function M.before(S)
 local d=S and S.data
 if not d or type(d.cargo700)~="table" or not d.top or not d.bottom then return nil end
 local t,b=d.top,d.bottom
 local s={data=d,carry=S.carry,cam=t.cam,head={t.head[1],t.head[2]},stock={},crank=b.crank,crankId=b.crankId,rodId=b.rodId,pistonId=b.pistonId,piston={},pan=b.pan}
 for _,k in ipairs(timing) do s[k]=t[k] end
 for i=1,11 do s.stock[i]=t.stock[i] end
 for i=1,8 do s.piston[i]=b.piston[i] end
 return s
end
function M.after(S,s)
 if not s or not S or S.data~=s.data then return true end
 local d=s.data
 local c=d.cargo700
 if type(c)~="table" then return true end
 local t,b=d.top,d.bottom
 local new={}
 local function add(v) new[#new+1]=v end
 if s.cam~=0 and t.cam==0 then add({k="cam",sku=s.cam,refit=true}) end
 for i=1,2 do
  local h=s.head[i]
  if h~=0 and t.head[i]==0 then
   local bare=(t.stock[h+8] or 0)>(s.stock[h+8] or 0)
   add({k="head",sku=h+(bare and 8 or 5),n=i,refit=true})
  end
 end
 for _,k in ipairs(timing) do if s[k] and not t[k] then add({k=k}) end end
 if s.crank and not b.crank then add({k="crank",sku=s.crankId,refit=true}) end
 for i=1,8 do if s.piston[i] and not b.piston[i] then add({k="piston",sku=s.pistonId,rod=s.rodId,n=i,refit=true}) end end
 if s.pan and not b.pan then add({k="pan"}) end
 local msg
 if c.on then
  for _,v in ipairs(new) do
   -- The parts table pick already put this unit in hand.
   local carried=S.carry and S.carry~=s.carry and same(S.carry,v)
   if not (carried and c.auto==false) then
    local slot
    if c.auto==false and not number[v.k] and not S.carry and not S.hand and not held(c) then slot=0 else slot=free(c,v.k) end
    if slot then
     v.slot=slot;c.items[#c.items+1]=v
     if carried then S.carry=nil end
     msg=name(v)..(slot==0 and "   in hand   /   K at its tray to set down" or "   on padded tray at the parts bench")
    end
   end
  end
 end
 reconcile(d)
 return true,msg
end

local function aim(S,eye,f)
 local t=S.cargo700Targets
 if not t then return end
 local best,key=1,nil
 for k,p in pairs(t) do
  local r=k=="washer" and .3 or slots[k].r
  local v=p-eye
  local depth=v:dot(f)
  if depth>.05 and depth<2.6 then
   local e=(f*depth-v):length()/r
   if e<best then best,key=e,k end
  end
 end
 if key then return key end
 if f.z<-.05 then
  local top=at(S,vec3(-6,-6,.92))
  local depth=(top.z-eye.z)/f.z
  if depth>0 and depth<2.6 then
   local rel=eye+f*depth-top
   if math.abs(rel:dot(along(S)))<1.2 and math.abs(rel:dot(front(S)))<.45 then return "bench" end
  end
 end
end
M.target=aim
local function carry(S,v)
 local d=S.data
 local n=number[v.k]
 S.carry={kind=n,id=v.sku,refit=v.refit,rod=v.rod,clean=v.clean,n=v.n}
 if n<3 then d.top.selected=v.sku
 else
  if v.rod then shadetree_bottom.select(d,v.rod) end
  shadetree_bottom.select(d,v.sku)
 end
 local stage=d.service.stage
 if stage=="stand" or (stage=="vehicle" and n==2 and shadetree_maintenance) then
  S.surgery,S.shortblock=n<3,n>=3
  S.service,S.ignition,S.timingLight=false,false,false
 end
end
local function state(v)
 return v.clean and "Washed, ready to fit" or "Oily   /   K at the solvent washer"
end
-- Returns handled, ok, message. Nothing is handled unless the trays are on
-- and the ray reaches the parts bench or washer.
function M.act(S,eye,f,delta)
 local d=S and S.data
 local c=d and d.cargo700
 if type(c)~="table" or not c.on or not S.centre or S.orbit or not d.top or not d.bottom then return false end
 if delta~=0 and delta~=1 and delta~=-1 then return false end
 session(S)
 local k=aim(S,eye,f)
 if not k then return false end
 local mine=held(c)
 local hand=mine or S.carry and fromCarry(d,S.carry)
 if k=="washer" then
  if delta~=0 then return false end
  if S.hand then return true,false,"Free your hands first" end
  if not hand then return true,false,"Carry a removed part to the washer" end
  if hand.clean then return true,false,name(hand).." already clean" end
  if mine then mine.clean=true else S.carry.clean=true end
  if shadetree_audio700 then shadetree_audio700.play("wash") end
  return true,true,name(hand).." washed   /   dry on its tray"
 end
 if k=="bench" then
  if delta~=0 or not hand or S.hand then return false end
  k=free(c,hand.k)
  if not k then return true,false,"No free "..hand.k.." tray" end
 end
 local v=taken(c,k)
 if delta~=0 then
  if not v then return false end
  v.seen=true
  local from=v.n and (v.k=="head" and "   /   bank "..v.n or "   /   cylinder "..v.n) or ""
  return true,true,name(v)..from.."   /   "..state(v)
 end
 if S.hand then return true,false,"Free your hands first" end
 if v then
  if hand then return true,false,"Hands full   /   set the "..name(hand).." down first" end
  if number[v.k] then
   carry(S,v)
   for j,w in ipairs(c.items) do if w==v then table.remove(c.items,j);break end end
   return true,true,name(v).."   K fit at the engine or back on a tray"
  end
  v.slot=0
  return true,true,name(v).."   fit at the engine or K on its tray"
 end
 if not hand then return true,false,"Empty "..slots[k].k.." tray" end
 if hand.k~=slots[k].k then return true,false,"Use a "..hand.k.." tray" end
 if mine then mine.slot=k
 else
  hand.slot=k;c.items[#c.items+1]=hand
  S.carry=nil
 end
 reconcile(d)
 return true,true,name(hand).." on padded tray"
end

local pan180
local function shape(v)
 if v.k=="cam" then return v.sku>1 and "camshaft"..v.sku or "camshaft",.033,vec3(0,.30,0) end
 if v.k=="head" then return "head"..((v.sku-6)%3+1),.058,vec3(0,0,-.053) end
 if v.k=="crank" then return "crankshaft",.104,vec3(0,-.032,0) end
 if v.k=="piston" then return "piston",.124,vec3(0,0,.052) end
 if v.k=="pan" then return cond180.mesh("sump",pan180),.135,vec3(0,0,0) end
 if v.k=="chain" then return "chain",.012,vec3(0,0,.09) end
 return v.k,.01,vec3(0,0,0)
end
function M.position(S,spawn,move)
 local d=S.data
 local c=d and d.cargo700
 local seen={}
 if type(c)=="table" and c.on and S.centre and d.top and d.bottom then
  session(S);reconcile(d)
  pan180=cond180.unit(d,"pan")
  -- Long parts lie along the bench. Gears and chain lie flat.
  local q=quatFromDir(along(S),up)
  local flat=quatFromDir(up,front(S)*-1)
  local function put(k,model,p,r)
   if not S.objects[k] then spawn(k,model) end
   move(k,p,r);seen[k]=true
  end
  local function place(key,v,p,r)
   local model,h,shift=shape(v)
   local base=p+up*h
   put(key..model,model,base+r*shift,r)
   if v.k=="piston" then put(key.."conrod","conrod",base-r*vec3(0,0,.093),r) end
  end
  local function turn(v) return (number[v.k] or v.k=="pan") and q or flat end
  local t={washer=S.loft130 and S.centre+S.rot*vec3(-6.22,7.48,.95) or at(S,washerTop)}
  local left,shown,occupied=budget(S,d),0,{}
  for _,v in ipairs(c.items) do
   if v.slot>0 then
    occupied[v.slot]=true
    -- A parts table pick of the same unit is shown in hand, not here.
    if claim(left,v) then
     local p=slotAt(S,v.slot)
     place("c7_"..v.slot,v,p,turn(v))
     t[v.slot]=p+up*.05;shown=shown+1
    end
   end
  end
  local hand=held(c)
  local want=hand and hand.k or S.carry and kinds[S.carry.kind]
  if want then for i,s in ipairs(slots) do if s.k==want and not occupied[i] then t[i]=slotAt(S,i)+up*.05 end end end
  if hand and gameplay_walk and gameplay_walk.isWalking() then
   local eye,f=core_camera.getPosition(),core_camera.getForward()
   local r=quatFromDir(f,up)
   local contact=eye+r*(hand.k=="pan" and vec3(0,.62,-.42) or vec3(.14,.45,-.2))
   if shadetree_feel805 then contact=shadetree_feel805.grip(S,hand,contact) end
   place("c7_h",hand,contact,r)
  end
  S.cargo700Targets,S.cargo700Shown=t,shown
 else S.cargo700Targets,S.cargo700Shown=nil,nil end
 if S.centre then
  local hidden=at(S,vec3(-6,-6,-30))
  for k in pairs(S.cargo700Models or {}) do if not seen[k] then move(k,hidden,S.rot) end end
 end
 S.cargo700Models=seen
end

function M.draw(S)
 local c=S.data and S.data.cargo700
 if type(c)~="table" or not c.on or not S.cargo700Targets or S.orbit then return false end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local k=aim(S,eye,f)
 local mine=held(c)
 local hand=mine or S.carry and fromCarry(S.data,S.carry)
 if not k and not mine then return false end
 for key,p in pairs(S.cargo700Targets) do
  local r=p-eye
  if r:length()<2.6 and r:dot(f)>.04 then
   debugDrawer:drawSphere(eye+r:normalized()*.48,key==k and .004 or .002,key==k and ColorF(1,.7,.29,1) or ColorF(.3,.92,.86,1))
  end
 end
 local text
 if not k then text=name(mine).."   Fit at the engine   /   K at its tray"
 elseif k=="washer" then text=hand and (hand.clean and name(hand).." already clean" or "K wash "..name(hand)) or "Solvent washer   /   carry a removed part here"
 elseif k=="bench" then text=hand and "K quick store "..name(hand) or "Parts bench"
 else
  local v=taken(c,k)
  if v then text=name(v).."   "..state(v)..(hand and "" or "   /   K pick up").."   U / O inspect"
  else text=hand and "K set down "..name(hand) or "Empty "..slots[k].k.." tray" end
 end
 shadetree_workshop.hint(k and "PARTS BENCH" or "IN HAND",text)
 debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
 return true
end
return M
