-- Apex single-turbo kit for the Redline EFI: what is bought, what is fitted
-- and what it does to the engine. Every piece is bolted up by hand, see
-- stgTurboKit186. The throttle hat contains a water/air core.
local M={}
local T=extensions and require("stgTurboKit186") or dofile("mod/lua/common/stgTurboKit186.lua")
local fmt=string.format
local list,index=T.list,T.index
M.items=list
M.kit186=T
local state=T.state
local function new() return {owned={},on={},psi=4,v186=1} end
M.valid=T.valid
function M.size(d)
 local k=T.sized(state(d))
 return k and index[k][6] or 0
end
function M.target(d)
 local s=state(d)
 if not T.sized(s) then return 0 end
 return s.on.turboDial130 and s.psi or 4
end
function M.has(d,k) return T.on(d,k) end
-- Nothing about the turbo keeps an engine from starting. See T.hot, T.cold.
function M.fault() end
M.elbow=T.elbow
M.extras=T.extras
M.effects=T.effects
M.prime=T.prime
function M.pick(...) return T.pick(...) end
function M.parts120(d)
 local s=state(d)
 local out={}
 for _,p in ipairs(list) do
  local k=p[1]
  local r={id=k,key=k,label=p[2],model=k,kind="service",owned=s and s.owned[k] or false,installed=T.fitted(s,k),bolts=T.bolts(d,k),size="1/2",torque=22,r186=k,kit186=T}
  out[#out+1]=r
  if s and s.spare and s.spare[k] then
   out[#out+1]={id=k,key=k.."S",label="Spare "..p[2],model=k,kind="service",owned=true,installed=false,bolts=r.bolts,size="1/2",torque=22,r186=k,kit186=T,spare186=k}
  end
 end
 return out
end
M.position120=T.position
local live=setmetatable({},{__mode="k"})
function M.fit120(d,r,on)
 local id=r.id
 local s=state(d)
 if not s or not s.owned[id] or on==T.fitted(s,id) then return false,"Check the mount" end
 local why=T.block(d,id,on)
 if why then return false,why end
 s.on[id]=on or nil
 if index[id][6] then
  -- A turbo off its stand has let its oil run out.
  s.dry=on or nil
 elseif id=="turboDial130" then s.psi=4
 elseif id=="turboPipe186" then s.off186=nil end
 live[d]=nil
 return true,index[id][2]..(on and "   /   In place" or "   /   Off")
end

-- STORE. Rows 1 to 13 are single pieces, 14 to 16 the whole kit per size,
-- 17 to 29 a second unit of each piece, listed once the first one is owned.
local function kitKeys(size)
 local out={"turboHot130","turboGasket186",T.sizes[size]}
 for i=3,#T.kitParts do out[#out+1]=T.kitParts[i] end
 return out
end
local function quote(s,size)
 local sum,missing,taken=0,{},nil
 for _,k in ipairs(T.sizes) do if s.owned[k] and k~=T.sizes[size] then taken=k end end
 for _,k in ipairs(kitKeys(size)) do if not s.owned[k] then missing[#missing+1]=k;sum=sum+index[k][3] end end
 -- The whole kit is a little cheaper than its pieces.
 if #missing==#T.kitParts+1 then sum=math.floor(sum*.96/10+.5)*10 end
 return sum,missing,taken
end
M.quote=quote
local function place(d,k) return shadetree_parts120 and shadetree_parts120.location(d,k) or "In stock" end
local function first(d,s,k) return not s.owned[k] or T.gone(d,k) or false end
local function second(d,s,k) return not first(d,s,k) and (not (s.spare and s.spare[k]) or T.gone(d,k.."S")) or false end
function M.rows(d)
 T.migrate(d)
 local s=state(d) or new()
 local rows={}
 for i,p in ipairs(list) do
  local k=p[1]
  local where=place(d,k)
  local how=first(d,s,k)
  local spec="Single turbo   /   EFI only   /   "..where
  rows[i]={family="turbo",name=p[2],label=p[2],action=how and "Buy" or "Owned",mesh=k,part120=k,price=how and p[3] or nil,
   owned=s.owned[k] or false,installed=T.fitted(s,k),location=where,spec=spec,tip=p[5],detail=p[5],size186=p[6],
   lines={spec,p[5],"One piece of the turbo kit."}}
 end
 for n,k in ipairs(T.sizes) do
  local mm=index[k][6]
  local sum,missing,other=quote(s,n)
  local names={}
  for i,x in ipairs(kitKeys(n)) do names[i]=index[x][2] end
  local name=fmt("Single turbo kit, %d mm",mm)
  local tip="Everything to hang one turbo ahead of the left bank: crossover, turbo, oil lines, downpipe, charge pipe, throttle hat, blow-off valve and boost controller. Delivered in one box. Needs the Redline EFI."
  local all=#missing==0
  local spec=fmt("%d mm   /   4 to 14 psi   /   %d pieces",mm,#names)
  rows[#rows+1]={family="turbo",name=name,label=name,action=all and "Owned" or #missing<#names and "Buy the rest" or "Buy kit",mesh=k,price=not all and sum or nil,
   owned=all,installed=T.fitted(s,k),location=all and "Owned" or "In stock",spec=spec,tip=tip,detail=tip,lines={spec,index[k][5],tip},
   kit186=true,size186=mm,contents186=names,missing186=missing,other186=other and index[other][6] or nil,cost186=sum}
 end
 for _,p in ipairs(list) do
  local k=p[1]
  local how=second(d,s,k)
  local name="Spare "..p[2]
  local where=place(d,k.."S")
  local tip="A second one for the shelf. It keeps its own wear when you swap them."
  rows[#rows+1]={family="turbo",name=name,label=name,action=how and "Buy" or "Owned",mesh=k,price=how and p[3] or nil,owned=not how and not first(d,s,k),installed=false,
   location=where,spec="Spare part   /   "..where,tip=tip,detail=tip,lines={p[5],tip},size186=p[6],spare186=k,hide180=first(d,s,k)}
 end
 return rows
end
function M.buy(d,i)
 local c=d.catalog900 or shadetree_catalog900.new()
 local s=c.turbo or new()
 local b=shadetree_business.ensure(d)
 local cost,title,change
 local before={owned={},spare=s.spare}
 for k in pairs(s.owned) do before.owned[k]=true end
 local issued=d.bay1000 and d.bay1000.issued090
 local back={}
 if list[i] then
  local k=list[i][1]
  if not first(d,s,k) then return false,list[i][2].."   /   "..place(d,k) end
  cost,title=list[i][3],list[i][2]
  change=function()
   s.owned[k]=true
   if s.wear then s.wear[k]=nil end
   if issued and issued[k] then back[k]=true;issued[k]=nil end
   return k
  end
 elseif type(i)=="number" and i>#list and i<=#list+#T.sizes then
  local n=i-#list
  local sum,missing=quote(s,n)
  if #missing==0 then return false,"The whole kit is here already" end
  cost,title=sum,fmt("Single turbo kit, %d mm",index[T.sizes[n]][6])
  change=function() for _,k in ipairs(missing) do s.owned[k]=true end end
 elseif type(i)=="number" and list[i-#list-#T.sizes] then
  local p=list[i-#list-#T.sizes]
  local k=p[1]..'S'
  if first(d,s,p[1]) then return false,"Order the first one from the kit list" end
  if not second(d,s,p[1]) then return false,"Spare "..p[2].."   /   "..place(d,k) end
  cost,title=p[3],"Spare "..p[2]
  change=function()
   s.spare={};for x,w in pairs(before.spare or {}) do s.spare[x]=w end
   s.spare[p[1]]=0
   if issued and issued[k] then back[k]=true;issued[k]=nil end
   return k
  end
 else return false,"Not in the catalog" end
 if b.economy and b.cash<cost then return false,"Insufficient cash" end
 if not shadetree_parts120 or not shadetree_bay1000 then return false,"Workshop unavailable" end
 local old,prior=d.catalog900,c.turbo
 -- An older garage gets its pieces split first, so nothing is sold twice.
 d.catalog900,c.turbo=c,s
 if not s.v186 then shadetree_bay1000.bag120(d);T.migrate(d);return M.buy(d,i) end
 local k=change()
 T.order=not list[i] and title or nil
 local ok=shadetree_parts120.reconcile(d)
 T.order=nil
 if not ok then
  s.owned,s.spare=before.owned,before.spare
  for x in pairs(back) do issued[x]=true end
  d.catalog900,c.turbo=old,prior
  shadetree_parts120.reconcile(d)
  return false,"Clear space on the back shelves"
 end
 shadetree_business.post700(d,b,title,-cost)
 return true,title.."   /   "..place(d,k or "turboHot130")
end

-- RUNNING. Nine numbers for the vehicle: size, gate, flow, compression, octane,
-- advance, breathing, then percent lost from the charge side and the hot side.
function M.config(d,p)
 if M.size(d)==0 then return end
 p=p or shadetree_tune.report(d)
 if not p or not p.capacity or p.capacity<=0 then return end
 local cold,hot=math.floor(T.cold(d)*100+.5),math.floor(T.hot(d)*100+.5)
 local a={M.size(d),M.target(d),p.cfm,p.dcr,p.octane,p.advance,p.capacity}
 if cold>0 or hot>0 then a[8],a[9]=cold,hot end
 return a
end
function M.estimate(a,p,rpm)
 local solver=require("stgTurbo130")
 local b=solver.solve(a,rpm,1)
 if not p.efi then return b end
 local ecu={a=p.efi.a,trims=p.efi.trims}
 local lambda=require("stgEfi120").step(ecu,rpm,1,false,true,0,0,b.psi)
 return solver.solve(a,rpm,1,nil,lambda)
end
function M.receive(d,v)
 if M.size(d)~=v[14] or M.target(d)~=v[15] then return false end
 local previous=live[d]
 local pressure=v[10]/100
 -- Fire once at lift-off. Require another full spool before rearming.
 local armed=previous and previous.armed or false
 if pressure>=3 then armed=true end
 if armed and pressure<1.4 then
  armed=false
  local valve=T.on(d,"turboValve130") and T.on(d,"turboHose186")
  if previous and shadetree_sound500 and shadetree_sound500.play then
   if valve then shadetree_sound500.play("relief130",math.min(.34,.09+v[15]*.017),1.12-(v[14]-62)*.007)
   -- Without its vacuum signal the valve stays shut and the wheel chops the air.
   else shadetree_sound500.play("slip",.2,1.55) end
  end
 end
 live[d]={armed=armed,psi=v[10]/100,iat=v[11]/10,rpm=v[12],back=v[13]/100,target=v[15],lambda=v[5]/1000,knock=v[6]/1000}
 return true
end
-- Called with every live report of the running engine.
function M.step(d,rpm) local r=live[d];return T.step(d,rpm,r and r.psi or 0) end
function M.reading(d) return M.size(d)>0 and live[d] or nil end
return M
