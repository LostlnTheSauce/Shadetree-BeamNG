-- Heads sit on the left of the worktop. From Scratch uses a numbered
-- rack on the right. Other starts retain the optional component vises.
-- Optional record d.fixtures1000 {bank=1|2, cyl=1..8}; nil means bank 1, cylinder 1.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local M={}
local wear510=extensions and require("stgWear510")
local top513=wear510 and require("stgTop513")
local fmt=string.format
M.reach=2.0
M.radius=.026
local CENTRE={.89,6.71,.94}
local W,D=2.6,.78
local HEADX,HEADY=-.62,{-.17,.15}
local CYLY=.12
local function int(n,lo,hi) return type(n)=="number" and n%1==0 and n>=lo and n<=hi end
local function heads() return shadetree_heads1000 end
local function pistons() return shadetree_pistons1000 end

function M.valid(d)
 if type(d)~="table" then return false end
 local f=d.fixtures1000
 if f==nil then return true end
 if type(f)~="table" then return false end
 if f.bank~=nil and not int(f.bank,1,2) then return false end
 if f.cyl~=nil and not int(f.cyl,1,8) then return false end
 return true
end
local function sel(d)
 local f=M.valid(d) and d.fixtures1000 or nil
 return f and f.bank or 1,f and f.cyl or 1
end

-- Worktop local offsets from the table centre, top surface at z=0.
local function local3(x,y,z) return vec3(CENTRE[1]+x,CENTRE[2]+y,CENTRE[3]+z) end
local function valveX(s) return HEADX+(s-4.5)*.068 end
local function cylX(i) return .12+(i-1)*.15 end
M.size={W,D}

-- Head in cradle b as heads1000 sees it: nil when fitted, away or none racked.
local function headSku(d,b)
 local H=heads()
 return H and H.sku and H.sku(d,b) or nil
end
local function inBlock(d,i)
 local b=type(d)=="table" and d.bottom
 return type(b)=="table" and type(b.piston)=="table" and b.piston[i]==true
end

-- Local layout of every part. Used by position and kept public for tests.
function M.layout()
 local L={}
 for b=1,2 do
  local y=HEADY[b]
  L["cradle"..b]={HEADX,y,0}
  L["head"..b]={HEADX,y,.062}
  for s=1,8 do
   local x=valveX(s)
   L["valve"..b.."_"..s]={x,y,.155,hit={x,y-.05,.15}}
   L["spring"..b.."_"..s]={x,y,.154,hit={x,y,.194}}
  end
 end
 for i=1,8 do
  local x=cylX(i)
  L["vise"..i]={x,CYLY,0}
  L["rod"..i]={x,CYLY,.079,hit={x,CYLY,.15}}
  L["bearing"..i]={x,CYLY,.08,hit={x,CYLY-.045,.08}}
  L["piston"..i]={x,CYLY,.224,hit={x,CYLY,.24}}
 end
 L.tagHeads={HEADX,-.36,0,hit={HEADX,-.36,.05}}
 L.tagPistons={.645,-.36,0,hit={.645,-.36,.05}}
 return L
end
local LAYOUT=M.layout()

local function stationLabel(d,kind)
 local bank,cyl=sel(d)
 if kind=="heads" then
  local H=heads()
  return fmt("Head bench   bank %d   %s   scroll to cycle bank",bank,H and H.label(d,bank) or "")
 end
 local P=pistons()
 local state=inBlock(d,cyl) and "in block" or P and select(2,P.ready(d,cyl)) or ""
 return fmt("Piston bench   cylinder %d   %s   scroll to cycle cylinder",cyl,state)
end

-- Several mesh targets can select the same physical assembly.
local function bench130(S,key,id,label,r)
 local a=S.fixtures1000Targets[key]
 if not a then return end
 a.id,a.label,a.radius=id,label,r
end
local function scratch(d)
 return d.business and d.business.careerSlot==10 and d.service.stage=="stand"
end
local function reserved(S,name,i)
 local carry=S.carry
 if carry and carry.bench130==i and (carry.kind==2 and name=="head" or carry.kind==4 and name=="piston") then return true end
 if not scratch(S.data) then return false end
 for _,r in pairs(S.data.carry1000 and S.data.carry1000.items or {}) do
  if r.k==name and r.n==i then return true end
 end
 return false
end
local function groups130(S,H)
 local d=S.data
 if not scratch(d) then return end
 for b=1,2 do
  if not d.top.head[b] or d.top.head[b]==0 then
   local ready=H.ready(d,b)
   for i=1,8 do
    local valve,spring=H.has(d,b,i,"valve"),H.has(d,b,i,"spring")
    local id=b.."_"..i
    local action=ready and "casting" or not valve and "valve" or "spring"
    local label=ready and fmt("Bank %d    E   Lift complete head",b)
     or shadetree_heads160 and shadetree_heads160.quick(d) and fmt("Bank %d    E   %s row",b,not valve and "Seat valve" or not spring and "Fit spring" or "Remove spring")
     or fmt("Bank %d   /   %d    E   %s",b,i,not valve and "Seat valve" or not spring and "Fit spring" or "Remove spring")
    for _,k in ipairs({"valve","spring"}) do bench130(S,k..id,action..id,label,.042) end
   end
  end
 end
end
function M.position(S,spawn,move)
 local d=type(S)=="table" and S.data
 S.fixtures1000Targets={}
 S.cradles118=nil
 local targets=S.fixtures1000Targets
 local seen={}
 local rot=S.rot
 local hidden=S.centre and S.centre+rot*local3(0,0,-30)
 local function hideAll()
  for key in pairs(S.fixtures1000Models or {}) do move(key,hidden,rot) end
  S.fixtures1000Models=nil
 end
 if not S.centre or type(d)~="table" or not M.valid(d) then
  if hidden then hideAll() end
  return
 end
 S.fixtures1000Models=S.fixtures1000Models or {}
 local function at(p) return S.centre+rot*local3(p[1],p[2],p[3]) end
 local function part(key,model,show,r,point)
  key="fx_"..key
  local p=LAYOUT[key:sub(4)]
  S.fgMesh1000=S.fgMesh1000 or {}
  if show and S.objects[key] and S.fgMesh1000[key]~=model and scenetree then
   local old=scenetree.findObjectById(S.objects[key]);if old then old:delete() end
   S.objects[key]=nil
  end
  if show and not S.objects[key] then spawn(key,model);S.fgMesh1000[key]=model end
  if S.objects[key] then
   move(key,show and (point or at(p)) or hidden,r or rot)
   S.fixtures1000Models[key]=true
   seen[key]=true
  end
 end
 local function mark(id,label)
  local p=LAYOUT[id]
  targets[id]={label=label,pos=at(p.hit or p),id=id}
 end
 local H,P=heads(),pistons()
 S.cradles118={}
 local function at118(b) return S.centre+rot*local3(HEADX,HEADY[b],.085) end
 local along=quatFromEuler(0,0,math.pi/2)*rot
 -- Head station.
 -- 1.9.5: a head on the shelf that belongs to neither open bank still lies on a
 -- cradle, also while the engine has its old heads on.
 local first={}
 for b=1,2 do
  local sku=headSku(d,b)
  if b==2 and sku and headSku(d,1)==sku and d.top.stock[sku]==1 and not (d.heads1000 and d.heads1000.bench2) then sku=nil end
  local c=S.carry
  if reserved(S,"head",b) or c and c.kind==2 and (c.refit and c.n==b or c.id==sku and d.top.stock[sku]<2) then sku=nil end
  first[b]=sku
 end
 local spare={}
 local function left(sku)
  local n=d.top.stock[sku] or 0
  for b=1,2 do if first[b]==sku or spare[b]==sku then n=n-1 end end
  if S.carry and S.carry.kind==2 and S.carry.id==sku then n=n-1 end
  return n
 end
 if H and H.away195 and not H.away195(d) then
  S.spare195=S.spare195 or {}
  for b=1,2 do local was=S.spare195[b];if not first[b] and was and left(was)>0 then spare[b]=was end end
  for b=1,2 do if not first[b] and not spare[b] then for sku=6,11 do if left(sku)>0 then spare[b]=sku;break end end end end
  S.spare195[1],S.spare195[2]=spare[1],spare[2]
 end
 for b=1,2 do
  part("cradle"..b,"fg10cradle",true,along)
  -- A head in hand is still counted on the rack until it is fitted or set down.
  local sku=first[b] or spare[b]
  local at=b==2 and sku and (first[1] or spare[1])==sku and d.top.stock[sku]>=2 and 2 or 1
  local values=wear510 and sku and wear510.values(d,{},"head",sku,at)
  part("head"..b,"head"..(sku and (sku-6)%3+1 or 1),sku~=nil,along)
  if first[b] and shadetree_spark and shadetree_spark.headPlugs140 then
   local head=d.heads1000 and d.heads1000["bench"..b]
   shadetree_spark.headPlugs140(head,b,at118(b)-rot*vec3(0,0,.023),along,"head"..b,
    function(k,m,p,q) part(k,m,true,q,p) end)
  end
  S.cradles118[b]={full=sku~=nil,spare195=spare[b],origin=at118(b),rot*vec3(1,0,0),rot*vec3(0,1,0),rot*vec3(0,0,1),half={.305,.10,.085}}
  for s=1,8 do
   local v=first[b] and H.has(d,b,s,"valve") or spare[b] and spare[b]<=8 or false
   local sp=first[b] and H.has(d,b,s,"spring") or spare[b] and spare[b]<=8 or false
   part("valve"..b.."_"..s,wear510 and wear510.face(values,s,"valve") or "valve",v)
   part("spring"..b.."_"..s,top513 and top513.head(values,s) or "spring",sp)
   if first[b] then
    local row=shadetree_heads160 and shadetree_heads160.quick(d)
    mark("valve"..b.."_"..s,row and fmt("Bank %d valves   K %s row",b,v and "remove" or "fit") or fmt("Bank %d valve %d   K %s%s",b,s,v and "remove" or "fit",v and "   /   Aim at the casting to lift the head" or ""))
    if v then mark("spring"..b.."_"..s,row and fmt("Bank %d springs   K %s row",b,sp and "remove" or "fit") or fmt("Bank %d spring %d   K %s%s",b,s,sp and "remove" or "fit",sp and "   /   Aim at the casting to lift the head" or "")) end
   end
  end
 end
 part("tagHeads","fg10tag",true)
 if H then mark("tagHeads",stationLabel(d,"heads")) end
 -- A kit slot is a view of a real unit. Never display eight copies of one spare.
 local rack=d.business and d.business.careerSlot==10
 local holding=S.carry and S.carry.kind==4 and S.carry
 local remaining=0
 for i=1,8 do
  part("vise"..i,"fg10vise",not rack)
  local bore=rack and P and P.boreFor(d,i) or i
  local bench=P and (not rack or scratch(d)) and not inBlock(d,bore) and not (reserved(S,"piston",i))
  if bench then remaining=remaining+1 end
  local stock=d.bottom.stock
  local kit=not d.bottom.pistons1000 or d.bottom.pistons1000.kit~=false
  local rod=bench and P.has(d,bore,"rod") and (not kit or stock[d.bottom.wantRod]>=remaining)
  local brg=bench and P.has(d,bore,"bearing")
  local pin=bench and P.has(d,bore,"piston") and (not kit or stock[d.bottom.wantPiston]>=remaining)
  if rack then
   -- Stowing consumes stock, carrying reserves it until the fit succeeds.
   rod=rod and brg and pin and (not holding or
    (stock[d.bottom.wantRod] >= remaining+(holding.rod==d.bottom.wantRod and 1 or 0)
     and stock[d.bottom.wantPiston] >= remaining+(holding.id==d.bottom.wantPiston and 1 or 0)))
  end
  local piston,bearing,beam="piston","bearingPair","conrod"
  if wear510 and rod then
   piston,bearing,beam=wear510.pair(d,{id=d.bottom.wantPiston,rod=d.bottom.wantRod},remaining)
  end
  part("rod"..i,beam,rod)
  part("bearing"..i,bearing,rod and brg)
  part("piston"..i,piston,rod and pin)
  if rack then
   if rod then
    local label=fmt("Piston and rod %d    E   Pick up",i)
    for _,k in ipairs({"rod","bearing","piston"}) do
     mark(k..i,label)
     bench130(S,k..i,"unit"..i,label,.073)
    end
   end
  elseif bench then
   mark("rod"..i,fmt("Rod %d   K %s",i,rod and "remove" or "set on bench"))
   if rod then
    mark("bearing"..i,fmt("Rod bearing %d   K %s",i,brg and "remove" or "fit"))
    mark("piston"..i,fmt("Piston %d   K %s",i,pin and "remove" or "pin to rod"))
   end
  end
 end
 part("tagPistons","fg10tag",not rack)
 if P and not rack then mark("tagPistons",stationLabel(d,"pistons")) end
 if H and P then groups130(S,H) end
 for key in pairs(S.fixtures1000Models) do if not seen[key] then move(key,hidden,rot) end end
end

-- Room the stands take up on the worktop, in garage coordinates.
function M.solids099(rack)
 local t={}
 local function box(x,y,w,l,h) t[#t+1]={x=CENTRE[1]+x,y=CENTRE[2]+y,z=.934,w=w,l=l,h=h} end
 for b=1,2 do box(HEADX,HEADY[b],.56,.2,.2) end
 box(HEADX,-.36,.2,.05,.09)
 if rack then box(.645,CYLY,1.25,.18,.2)
 else
  box(.645,-.36,.2,.05,.09)
  for i=1,8 do box(cylX(i),CYLY,.09,.09,.2) end
 end
 return t
end

-- The nearest head cradle under the crosshair, holding a head or empty.
local function cradle(S,eye,f,full)
 local ray=shadetree_shortblock and shadetree_shortblock.rayBox099
 if not ray or type(S)~="table" then return end
 local bank,near
 for b,box in pairs(S.cradles118 or {}) do
  if box.full==full then
   local t=ray(box,eye,f)
   if t and t<=M.reach and (not near or t<near) then bank,near=b,t end
  end
 end
 return bank,near
end
function M.cradle118(S,eye,f) return (cradle(S,eye,f,false)) end
-- Closest marker along the view ray within reach.
function M.target(S,eye,f)
 local best,score
 for _,t in pairs(type(S)=="table" and S.fixtures1000Targets or {}) do
  local v=t.pos-eye
  local depth=v:dot(f)
  if depth>.05 and v:length()<=M.reach then
   local miss=(v-f*depth):length()
   if miss<(t.radius or M.radius) then
    local s=miss/depth*aim130.weight(S,"bench",t.id,miss)+depth*.004
    if not score or s<score or s==score and t.id<best.id then best,score=t,s end
   end
  end
 end
 -- Valves and springs keep their own marks. The rest of the casting lifts.
 if not (S and (S.carry or S.grip10 or S.hand)) then
  local b,t=cradle(S,eye,f,true)
  if b and aim130.surface(S.cradles118[b],eye,f,best,M.reach) then
   return {id="head"..b,pos=eye+f*t,label="Cylinder head   /   E   Pick up"}
  end
 end
 return best
end

local function cycle(d,key,delta,n)
 local f=d.fixtures1000 or {}
 local v=((f[key] or 1)-1+(delta>0 and 1 or -1))%n+1
 f[key]=v
 d.fixtures1000=f
 return v
end
function M.act(S,hit,delta)
 local d=type(S)=="table" and S.data
 if type(d)~="table" or not M.valid(d) then return false,"Invalid bench records" end
 if type(hit)~="table" or type(hit.id)~="string" then return false,"Aim at a marker" end
 delta=delta or 0
 local id=hit.id
 local H,P=heads(),pistons()
 if id=="tagHeads" or id=="tagPistons" then
  if delta==0 then return false,"Scroll to cycle" end
  if id=="tagHeads" then
   cycle(d,"bank",delta,2)
   return true,stationLabel(d,"heads")
  end
  cycle(d,"cyl",delta,8)
  return true,stationLabel(d,"pistons")
 end
 if delta~=0 then return false,"Use K" end
 local lift=id:match("^head([12])$")
 if lift then
  if scratch(d) then return shadetree_handling.fromBench130(S,2,tonumber(lift)) end
  return shadetree_handling.liftHead118(S,tonumber(lift))
 end
 if scratch(d) then
  local unit=id:match("^unit([1-8])$")
  local head=id:match("^casting([12])_[1-8]$")
  if unit then
   local target=S.fixtures1000Targets and S.fixtures1000Targets["piston"..unit]
   if not target or target.id~=id or reserved(S,"piston",tonumber(unit)) then return false,"Assembly is off the rack" end
  end
  if unit or head then return shadetree_handling.fromBench130(S,unit and 4 or 2,tonumber(unit or head)) end
  S.dirtyBench1000=true
 end
 local kind,b,s=id:match("^(%a+)(%d)_(%d)$")
 if kind=="valve" or kind=="spring" then
  if not H then return false,"Head bench unavailable" end
  b,s=tonumber(b),tonumber(s)
  local f=d.fixtures1000 or {}
  f.bank=b;d.fixtures1000=f
  return H.turn(d,b,s,kind)
 end
 local i
 kind,i=id:match("^(%a+)(%d)$")
 i=tonumber(i)
 if kind=="rod" or kind=="bearing" or kind=="piston" then
  if not P then return false,"Piston bench unavailable" end
  local f=d.fixtures1000 or {}
  f.cyl=i;d.fixtures1000=f
  return P.turn(d,i,kind)
 end
 return false,"Unknown bench target"
end
return M
