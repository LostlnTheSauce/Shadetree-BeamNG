-- Intake subassembly. The manifold lifts off with its carb and any mounted
-- filter stack as one piece. Bundled parts wait at loc -2 on the floor, so no
-- bench slot is taken and nothing is duplicated. The caller carries the token.
local M={}
local stack={"base","filter","lid","nut"}
-- Local offsets from the manifold origin, from the workshop stack heights.
local rise={carb=.108,quad=.108,sport=.108,base=.228,filter=.237,lid=.294,nut=.314}
local carbTune={"primary","secondary","valve","pump","mix","mixL","mixR","idle","float","float2","squirt","spring900"}
local function int(x,lo,hi) return type(x)=="number" and x%1==0 and x>=lo and x<=hi end
local function num(x,limit) return type(x)=="number" and x==x and math.abs(x)<=limit end
local function copy(t)
 if type(t)~="table" then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
local function refill(dst,src)
 for k in pairs(dst) do dst[k]=nil end
 for k,v in pairs(src) do dst[k]=v end
end
local function blower(d)
 local b=d.performance and d.performance.roots
 return b~=nil and b.base==true
end
local function point(p)
 if type(p)~="table" or #p~=3 then return false end
 for j=1,3 do if not num(p[j],8) then return false end end
 return true
end

function M.contains(token,key)
 if type(token)~="table" or type(token.parts)~="table" then return false end
 for _,k in ipairs(token.parts) do if k==key then return true end end
 return false
end
-- nil is a legacy save with nothing bundled. Pass d to also check the floor.
function M.valid(token,d)
 if token==nil then return true end
 local A=shadetree_assembly
 if type(token)~="table" or token.v~=1 or type(token.parts)~="table" or type(token.loc)~="table" then return false end
 if token.intake~="iron" and token.intake~="dual" or not A.defs[token.carb] then return false end
 if token.parts[1]~=token.intake or token.parts[2]~=token.carb then return false end
 local n=#token.parts
 if n<2 or n>2+#stack then return false end
 for k in pairs(token.parts) do if not int(k,1,n) then return false end end
 for i=3,n do if token.parts[i]~=stack[i-2] then return false end end
 for k,p in pairs(token.loc) do
  if not M.contains(token,k) or not point(p) then return false end
 end
 for _,k in ipairs(token.parts) do if not token.loc[k] then return false end end
 local b=token.bolts
 if type(b)~="table" or #b~=4 then return false end
 for i=1,4 do if not int(b[i],0,3) then return false end end
 if M.contains(token,"base") then
  for i=1,4 do if b[i]~=3 then return false end end
 end
 if not int(token.wing,0,3) or token.wing~=0 and not M.contains(token,"nut") then return false end
 local l=token.links
 if type(l)~="table" then return false end
 for _,k in ipairs({"fuel","throttle","vacuum"}) do if l[k]~=false then return false end end
 if not int(token.condition,0,100) or not int(token.jet,1,#A.jets) then return false end
 if token.tune~=nil then
  if type(token.tune)~="table" then return false end
  for k,v in pairs(token.tune) do
   local known=false
   for _,f in ipairs(carbTune) do if f==k then known=true end end
   if not known or not num(v,1e4) then return false end
  end
 end
 if token.element and not int(token.element,1,3) then return false end
 if token.spacer and (token.spacer~=true or token.intake~="dual") then return false end
 local c=token.catalog900
 if c~=nil and (type(c)~="table" or not int(c.carb,1,99) or not int(c.intake,1,99)) then return false end
 if d~=nil then
  if type(d)~="table" or type(d.loc)~="table" then return false end
  for _,k in ipairs(token.parts) do if d.loc[k]~=-2 then return false end end
 end
 return true
end

-- Apply a change, keep it only if the whole save still validates.
local function attempt(d,carb,change)
 local s={loc=copy(d.loc),floor=copy(d.floor),bolts=copy(d.bolts),wing=d.wing,links=copy(d.links),
   tune=d.tune,catalog=d.catalog900,owned=d.owned[carb]}
 d.tune,d.catalog900,d.owned[carb]=copy(d.tune),copy(d.catalog900),copy(d.owned[carb])
 change()
 if shadetree_assembly.valid(d) then return true end
 refill(d.loc,s.loc);refill(d.floor,s.floor);refill(d.bolts,s.bolts);refill(d.links,s.links)
 d.wing,d.tune,d.catalog900,d.owned[carb]=s.wing,s.tune,s.catalog,s.owned
 return false
end

-- What still holds the intake down, or nil once it is free.
function M.held118(d)
 local left,on=0,{}
 for i=1,8 do if d.rail[i]~=0 then left=left+1 end end
 if left>0 then return left..(left==1 and " intake bolt still tight" or " intake bolts still tight") end
 for _,k in ipairs({"fuel","throttle","vacuum"}) do if d.links[k] then on[#on+1]=k end end
 if #on>0 then return "Disconnect "..table.concat(on,", ") end
end
-- Optional pos {x,y,z} is the floor spot for the bundle, default the origin.
function M.remove(d,pos)
 local A=shadetree_assembly
 if type(d)~="table" or type(d.loc)~="table" then return nil,"No engine" end
 pos=pos or {0,0,0}
 if not point(pos) then return nil,"Invalid floor spot" end
 if blower(d) then return nil,"Remove the blower first" end
 if shadetree_efi120 and shadetree_efi120.replaces(d,"efiHarness") then return nil,"Unplug the EFI harness first" end
 local intake=A.manifold(d)
 if not intake then return nil,"No intake fitted" end
 local carb=A.installed(d)
 if shadetree_metering900 and shadetree_metering900.rebuild065 and shadetree_metering900.rebuild065.fault(d) then return nil,'Secure the fuel bowls before lifting the intake' end
 if not carb then return nil,"Fit a carb before lifting the intake assembly" end
 local why=M.held118(d)
 if why then return nil,why end
 local item=d.owned[carb]
 local token={v=1,intake=intake,carb=carb,parts={intake,carb},loc={[intake]={0,0,0},[carb]={0,0,rise[carb]}},
   bolts=copy(d.bolts),wing=d.wing,links={fuel=false,throttle=false,vacuum=false},
   condition=item.condition,jet=item.jet}
 for _,k in ipairs(stack) do
  if d.loc[k]~=0 then break end
  token.parts[#token.parts+1]=k
  token.loc[k]={0,0,rise[k]}
 end
 if shadetree_street120 then
  if M.contains(token,"filter") then token.element=shadetree_street120.variant(d) end
  local z=shadetree_street120.rise(d)
  if z>0 then
   token.spacer=true
   for k,p in pairs(token.loc) do if k~=intake then p[3]=p[3]+z end end
  end
 end
 if type(d.tune)=="table" then
  token.tune={}
  for _,k in ipairs(carbTune) do token.tune[k]=d.tune[k] end
 end
 local c=d.catalog900
 if type(c)=="table" then token.catalog900={carb=c.carb,intake=c.intake} end
 if not M.valid(token) then return nil,"Assembly state not recognised" end
 local ok=attempt(d,carb,function()
  for _,k in ipairs(token.parts) do
   local p=token.loc[k]
   d.loc[k]=-2
   d.floor[k]={pos[1]+p[1],pos[2]+p[2],math.min(8,pos[3]+p[3])}
  end
  for i=1,4 do d.bolts[i]=0 end
  d.wing=0
 end)
 if not ok then return nil,"Removal would leave an invalid engine" end
 return token,"Intake assembly lifted / "..#token.parts.." parts"
end

function M.install(d,token)
 local A=shadetree_assembly
 if type(d)~="table" or type(d.loc)~="table" then return false,"No engine" end
 if token==nil or not M.valid(token) then return false,"Nothing to install" end
 if not M.valid(token,d) then return false,"Assembly parts have been separated" end
 if blower(d) then return false,"Remove the blower first" end
 if A.manifold(d) then return false,"Remove the manifold first" end
 if A.installed(d) then return false,"Remove the carb first" end
 if d.top.head[1]==0 or d.top.head[2]==0 then return false,"Fit both heads first" end
 for i=1,8 do if d.rail[i]~=0 then return false,"Loosen all eight intake bolts first" end end
 local c=token.catalog900
 if c and type(d.catalog900)=="table" then
  local own=d.catalog900.owned or {}
  if c.carb>1 and not own["c"..c.carb] or c.intake>1 and not own["i"..c.intake] then
   return false,"Catalog part no longer owned"
  end
 end
 local carb=token.carb
 local ok=attempt(d,carb,function()
  for _,k in ipairs(token.parts) do d.loc[k]=0 end
  for i=1,4 do d.bolts[i]=token.bolts[i] end
  d.wing=token.wing
  for k,v in pairs(token.links) do d.links[k]=v end
  local item=d.owned[carb]
  if item then item.condition,item.jet=token.condition,token.jet end
  if token.element and shadetree_street120 then shadetree_street120.restore(d,token.element) end
  if token.tune and not d.tune and shadetree_tune then d.tune=shadetree_tune.new() end
  if token.tune and type(d.tune)=="table" then
   for _,k in ipairs(carbTune) do d.tune[k]=token.tune[k] end
  end
  if c then
   d.catalog900=d.catalog900 or (shadetree_catalog900 and shadetree_catalog900.new())
   if d.catalog900 then d.catalog900.carb,d.catalog900.intake=c.carb,c.intake end
  end
 end)
 if not ok then return false,"Assembly would not validate here" end
 return true,"Intake assembly seated / tighten the eight intake bolts"
end

-- Display list in coordinates local to the manifold.
function M.models(token)
 if not M.valid(token) or token==nil then return {} end
 local C=shadetree_catalog900
 local view=token.catalog900 and {catalog900=copy(token.catalog900),loc={dual=token.intake=="dual" and 0 or -2}}
 local twin=view and C and C.twin(view)
 local out={}
 for _,k in ipairs(token.parts) do
  local p=token.loc[k]
  local model=view and C and C.model(view,k) or k
  if k=="filter" and not twin and token.element and token.element>1 then model=token.element==2 and "element120" or "elementRace120" end
  -- Keep the saved token on the standard datum, including pre-0.18 saves.
  out[#out+1]={key=k,model=model,x=p[1],y=p[2],z=p[3]+(twin and k~=token.intake and .138 or 0)}
 end
 if token.spacer then out[#out+1]={key="streetSpacer",model="spacer120",x=0,y=0,z=.108} end
 return out
end
return M
