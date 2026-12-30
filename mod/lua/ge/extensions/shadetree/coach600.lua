-- Body/cabin inventory, shared stock slot translation and native paint palette.
local M={}
local freight090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local wear513=extensions and require("stgServiceWear513")
local native350
local showroom=extensions and require("shadetreeShowroom440")
local weight183=extensions and require("stgWeight183") or dofile("mod/lua/common/stgWeight183.lua")
local function carrier()
 if not native350 then
  native350=core_vehicles and require("shadetreePanel350") or dofile("mod/lua/common/shadetreePanel350.lua")
 end
 return native350
end
M.carrier360=carrier
function M.onJbeamLoadingPhase2(_,id,vehicle,_,cfg)
 if native350 then native350.prepare(id,vehicle,cfg) end
end
function M.panelReady350(token,id) if native350 then native350.ready(token,id) end end
function M.onExtensionUnloaded() if native350 then native350.clear() end end
local fields,byKey,items={},{},{}
local function slot(k,name,x,y,z,stock,extra,parent,price)
 local f={k=k,name=name,x=x,y=y,z=z,stock=stock and 1 or 0,parent=parent,id=k=="cluster" and "stg6cluster" or "barstow_"..k,parts={}}
 fields[#fields+1]=f;byKey[k]=f
 local function add(label,part,cost)
  local n=#f.parts+1
  local it={label=label,part=part,price=cost or 0,key=k,id=n,sku=k..n}
  f.parts[n]=it;items[#items+1]=it
 end
 add(name,f.id,price)
 for _,v in ipairs(extra or {}) do add(v[1],"barstow_"..v[2],v[3]) end
end
slot("hood","Steel hood",0,1.91,.84,true,{{"Raised cowl hood","hood_cowl",325},{"Open blower hood","hood_cut",265},{"Twin scoop hood","hood_scoop",340}})
slot("trunk","Deck lid",0,-2.32,.93,true)
slot("spoiler","Deck spoiler",0,-2.48,1.04,false,nil,"trunk",195)
slot("bumper_F","Front bumper",0,2.18,.44,true,{{"Sport front bumper","bumper_F_alt",220}})
slot("bumper_R","Rear bumper",0,-2.64,.42,true,{{"Painted rear bumper","bumper_R_alt",225}})
slot("grille","Grille and lamps",.36,2.08,.69,true,{{"Hidden lamp grille","grille_alt",245}})
for _,a in ipairs({{"L",-1,"Left "},{"R",1,"Right "}}) do
 local k,s,t=a[1],a[2],a[3]
 slot("fender_"..k,t.."fender",s*.83,1.38,.84,true)
 slot("door_"..k,t.."door",s*.92,-.17,.77,true)
 slot("mirror_"..k,t.."mirror",s*.94,.25,.95,true,nil,"door_"..k)
 slot("doorpanel_"..k,t.."door trim",s*.82,.07,.61,true,nil,"door_"..k)
 slot("taillight_"..k,t.."tail lamp",s*.78,-2.5,.66,true)
 slot("quarterglass_"..k,t.."quarter glass",s*.78,-1,1.1,true)
end
slot("glass_F","Windshield",0,.48,1.14,true)
slot("glass_R","Back glass",0,-1.74,1.14,true)
slot("interior","Dash and carpets",.22,.21,.84,true)
slot("rollcage","Roll cage",-.63,-.64,1.27,false,nil,nil,790)
slot("seat_FL","Driver seat",-.43,-.56,.85,true,{{"Driver racing bucket","race_seat_FL",475}},"interior")
slot("seat_FR","Passenger seat",.43,-.56,.85,true,{{"Passenger racing bucket","race_seat_FR",475}},"interior")
slot("seats_R","Back seat",0,-1.15,.68,true,nil,"interior")
slot("steer","Steering wheel",-.44,.06,.81,true,{{"Sport steering wheel","steer_sport",150},{"Three-spoke wheel","steer_01a",190}},"interior")
slot("shiftlight","Shift light",-.55,.24,.99,false,{{"Sequential shift light","shiftlight_multi",230}},"interior",130)
byKey.shiftlight.parts[1].part="barstow_shiftlight_single"
slot("cluster","Eight-gauge panel",0,.25,.98,false,nil,"interior",435)
slot("wheeliebar","Wheelie bars",.35,-2.93,.26,false,nil,nil,450)
-- Append catalog entries to preserve the numeric IDs of old pending orders.
for _,side in ipairs({"F","R"}) do
 local k="bumper_"..side
 local part={label="Race bumper, "..(side=="F" and "front" or "rear"),part="stg120_race_"..side,price=320,key=k,id=3,sku=k.."3"}
 byKey[k].parts[3]=part;items[#items+1]=part
end
-- Keep the original part and every old order index intact. Laminate panels
-- retain their corresponding Barstow shape, hinge nodes and couplers.
local composites={}
local function laminate(k,name,base,price,factor,carry)
 local f=byKey[k]
 local n=#f.parts+1
 local it={key=k,id=n,sku=k..n,label=name,part=f.parts[base].part,price=price,
  factor=factor,bit=2^#composites,carry=carry}
 f.parts[n]=it;items[#items+1]=it;composites[#composites+1]=it
end
laminate("hood","Fiberglass hood • quick pins",1,749,.62,"hood")
laminate("trunk","Fiberglass deck lid",1,495,.66,"deck")
laminate("fender_L","Left fiberglass fender",1,329,.8,"wingL")
laminate("fender_R","Right fiberglass fender",1,329,.8,"wingR")
local function panelBits(a)
 local bits=0
 for _,it in ipairs(composites) do if a.panels[it.key]==it.id then bits=bits+it.bit end end
 return bits
end
local flag="$stg160Laminate"
local function flags(cfg) return cfg and cfg.vars and cfg.vars[flag] or 0 end
-- Phase 1 runs in the game VM on the assembled per-vehicle data. No change
-- to part files or global defaults. Leave subparts, braces, glass, lamps,
-- structural body nodes and bumper geometry alone. Rebalance spring and
-- damping alongside mass so the panel's own modal frequencies stay close.
function M.onJbeamLoadingPhase1(_,objID,vehicle,journal,cfg)
 if shadetree_battery130 and shadetree_battery130.mass160 then shadetree_battery130.mass160(vehicle,cfg) end
 local bits=flags(cfg)
 if bits==0 or not cfg or cfg.model~="barstow" or type(bits)~="number" or bits<1 or bits>15 or bits%1~=0 then return end
 local factor={}
 for _,it in ipairs(composites) do
  if bits%(2*it.bit)>=it.bit then factor[it.part]=it.factor end
 end
 for _,n in pairs(vehicle.nodes or {}) do
  local f=factor[n.partOrigin]
  if f and not n.stgScaled160 and type(n.nodeWeight)=="number" and n.nodeWeight>0 then
   n.nodeWeight=math.min(n.nodeWeight,math.max(.47,n.nodeWeight*f))
   n.stgScaled160=true
  end
 end
 for _,b in pairs(vehicle.beams or {}) do
  local f=factor[b.partOrigin]
  if f and not b.stgScaled160 then
   for _,key in ipairs({"beamSpring","beamDamp","beamDampRebound","beamSpringExpansion"}) do
    if type(b[key])=="number" and b[key]>0 then b[key]=b[key]*f end
   end
   b.stgScaled160=true
  end
 end
end
-- These stay with their parent when removed together. A separate delete
-- removes the child slot at sync instead of just hiding the accessory.
local trim,trimOrder={},{}
local function accessory(k,name,parent,x,y,z)
 trimOrder[#trimOrder+1]=k
 trim[k]={id="barstow_"..k,name=name,parent=parent,x=x,y=y,z=z}
end
for _,s in ipairs({-1,1}) do
 local side,name=s<0 and "L" or "R",s<0 and "Left " or "Right "
 accessory("doorglass_"..side,name.."door glass","door_"..side,.797*s,-.32,1.09)
 accessory("innerfender_F"..side,name.."inner fender","fender_"..side,.55*s,1.43,.70)
 accessory("brace_F"..side,name.."fender brace","fender_"..side,.51*s,.94,.88)
end
accessory("lettering_hood","Hood lettering","hood",0,2.106,.815)
accessory("sunvisors","Sun visors","interior",.42,-.042,1.258)
local function stripped(a,k) return a.strip160 and a.strip160[k] end
M.fields=fields;M.items=items
local paintNames={"Signal orange","Federal blue","Pine metallic","Primer gray","Bone white","Jet black","Wine red","Buttercream","Sea glass"}
local paints={{.8,.23,.04},{.08,.24,.59},{.035,.32,.205},{.37,.4,.43},{.94,.91,.82},{.065,.065,.072},{.54,.07,.1},{.89,.68,.36},{.29,.67,.62}}
local accent={"hood","trunk","fender_L","fender_R","door_L","door_R"}
local function integer(n,hi) return type(n)=="number" and n>=0 and n<=hi and n%1==0 end
-- Coordinates are in car space, right / forward / up, measured from native
-- Barstow mounts. Follow the actual panel nodes when hinged parts swing open.
local mounts,specs,skus={},{},{}
local function physical(k,models,center,rack,mid,bolts,size)
 local g={key=k,center=center,rack=rack,mid=mid,bolts=bolts}
 mounts[k]=g
 local field=byKey[k]
 for i,part in ipairs(field.parts) do
  part.model=part.carry and "laminate160"..part.carry or "coach120"..models[i]
  skus[part.sku]=part
 end
 for i,b in ipairs(bolts) do
  b.id="pin120_"..k..i
  specs[b.id]={key=k,index=i,size=size or "9/16",torque=size and 28 or 42,label=field.name.." bolt "..i}
 end
end
physical("hood",{"hood1","hood2","hood3","hood4"},{0,1.45,.94,"h4"},{-3.35,-5.79,.96},.045,{
 {-.594,.860,.858,"h1ll"}, {-.594,.997,.858,"h3ll"},{.594,.860,.858,"h1rr"},{.594,.997,.858,"h3rr"}})
physical("trunk",{"deck"},{0,-2.42,.88,"t3"},{-3.18,-5.79,.62},.23,{
 {-.601,-2.152,.922,"t1ll"},{.601,-2.152,.922,"t1rr"}})
for _,s in ipairs({-1,1}) do
 local side=s<0 and "L" or "R"
 local suffix=side:lower()
 local function node(k) return k..suffix end
 physical("door_"..side,{"door"..side},{s*.955,-.08,.60,node("d5")},{-2.705+s*.0715,-5.79,.60},.31,{
  {s*.823,.454,.463,node("d4"),-s},{s*.823,.454,.790,node("d7"),-s}})
 physical("fender_"..side,{"wing"..side},{s*.94,1.39,.68,node("fe8")},{-2.99+s*.0715,-5.79,.60},.31,{
  {s*.633,.804,.870,node("fe15")},{s*.641,1.395,.856,node("fe17")},{s*.626,1.917,.811,node("fe19")}},"1/2")
 physical("seat_F"..side,{"seat","bucket"},{s*.42,-.45,.76},{-3.62+s*.34,-7.53,.38},.38,{
  {s*.217,.171,.322},{s*.65,.171,.322},{s*.65,-.621,.322},{s*.217,-.621,.322}},"1/2")
 local front=s==1
 local y=front and 2.193 or -2.647
 physical(front and "bumper_F" or "bumper_R",{"blade1","blade2","blade3"},{0,y,.433,front and "fb2" or "rb2"},{-2.93,-8.67+s*.31,.091},.086,{
  {-.493,front and 2.122 or -2.568,front and .324 or .325,front and "fb4l" or "rb4l"},
  {.493,front and 2.122 or -2.568,front and .324 or .325,front and "fb4r" or "rb4r"}})
end
physical("seats_R",{"bench"},{0,-1.14,.707},{-2.127,-7.53,.38},.38,{{-.57,-.651,.41},{.57,-.651,.41}},"1/2")
local body=extensions and require("shadetreeCoach500") or dofile("mod/lua/common/shadetreeCoach500.lua")
body.register(fields,byKey,items,skus,mounts,specs,slot,trim,trimOrder)
-- A second of the same part is its own part: own dents, paint and place on the
-- floor. It sits at 1000 + the number of the first, so no old order moves.
local second,stock={},{}
for i,it in ipairs(items) do stock[i]=it end
for i,it in ipairs(stock) do
 local f=byKey[it.key]
 f.firsts186=f.firsts186 or #f.parts
end
for i,it in ipairs(stock) do
 local f=byKey[it.key]
 local x={}
 for k,v in pairs(it) do x[k]=v end
 x.id=it.id+f.firsts186
 x.sku,x.first186=it.key..x.id,it
 f.parts[x.id],second[1000+i]=x,x
 if skus[it.sku] then skus[x.sku]=x end
 if it.factor then composites[#composites+1]=x end
end
for i=1,#items do stock[#stock+1]=second[1000+i] end
setmetatable(items,{__index=second})
M.stock186=stock
-- The variant a part is, whichever of the two it is.
function M.base186(k,n)
 local f=byKey[k]
 return f and n and n>f.firsts186 and n-f.firsts186 or n
end
local plainFit=body.fit
local function fitBody(p,k,id)
 local q={}
 for key,n in pairs(p) do q[key]=M.base186(key,n) end
 return plainFit(q,k,M.base186(k,id))
end
-- A second of the same part bolts on like the first.
 local function pins(g,id) return body.pins(g,M.base186(g.key,id)) end
 local noun=body.noun
-- Bolts and prompts speak of the variant that is really on the car.
local function name186(a,k)
 local it=byKey[k].parts[a and a.panels and a.panels[k] or 0]
 return ((it and it.label or byKey[k].name):gsub(" •.*$",""))
end
-- What holds a fitted part. Only its own list, one variant can bolt on elsewhere.
local function held186(a,g) return pins(g,a.panels[g.key]) end
local function quick(it) return it and it.key=="hood" and it.factor end
local function mountingHint(k)
 if k=="hood" then return "Raise hood. Look under both rear hinges." end
 if k=="trunk" then return "Raise lid. Look underneath by both hinges." end
 if k:match("^door_") then return "Open door. Look inside the front jamb." end
 if k:match("^fender_") then return "Raise hood. Check the inner fender rail." end
 if k:match("^bumper_") then return "Look up under both bumper brackets." end
 local g=mounts[k]
 if g and #g.bolts==0 and not g.sets then return "E to release or seat the fitting." end
 return g and g.hint or "Turn the bolts first."
end
local function painted(it) return it and mounts[it.key] and (it.key=="hood" or it.key=="trunk" or it.key:match("^door_") or it.key:match("^fender_")) end
local function coat(a,it) return a.coats160 and a.coats160[it.sku] end
function M.donor160(a,sku)
 if not painted(skus[sku]) then return end
 a.coats160=a.coats160 or {}
 a.coats160[sku]=sku=="hood4" and 7 or 8
end
-- Per-item color belongs to the physical panel, including time in storage.
-- Existing paint slots keep the body finish. Reapply after a native respawn.
local sprayed160={}
local finishes={"Gloss","Satin","Metallic"}
local function sheen(a,it)
 return a.sheen160 and a.sheen160[it.sku] or (coat(a,it)==4 and 2 or 1)
end
local function sprayFinish(a)
 return (a.brush160 or 4)==4 and 2 or a.spotFinish160 or 1
end
local function display350(S,a,it,shape,origin,q,pick)
 local n=coat(a,it)
 local paint,finish
 if n then
  local c=paints[n]
  paint=ColorI(math.floor(c[1]*255+.5),math.floor(c[2]*255+.5),math.floor(c[3]*255+.5),255)
  local f=sheen(a,it)
  finish=f==2 and ColorI(186,6,12,145) or f==3 and ColorI(82,217,204,38) or ColorI(46,46,204,28)
 end
 return carrier().show(S,it,shape,origin,q,paint,finish,n and n*4+sheen(a,it),pick)
end
function M.refresh160(v,d)
 local a=d and d.vehicle600
 if not a or not a.panels or not v or not v.setMeshColor or not ColorI then return end
 local id=v:getID()
 if not a.coats160 and not sprayed160[id] then return end
 local data=core_vehicle_manager.getVehicleData(id)
 if not data or not data.config or not data.vdata or not data.config.paints then return end
 local base=data.config.paints
 local function color(c)
  return ColorI(math.floor(255*c[1]+.5),math.floor(255*c[2]+.5),math.floor(255*c[3]+.5),255)
 end
 local current,prior={},sprayed160[id] or {}
 for _,k in ipairs(accent) do
  local it=byKey[k].parts[a.panels[k]]
  local n=it and coat(a,it)
  if n then current[it.part]=it end
 end
 if not base[1] or not base[1].baseColor then return end
 for _,mesh in pairs(data.vdata.flexbodies or {}) do
  local name=mesh.partOrigin
  local it=current[name]
  if mesh.mesh and (it or prior[name]) then
   if it then
    local c=color(paints[coat(a,it)]);v:setMeshColor(mesh.mesh,c,c,c)
    if v.setMeshPaintData then
     local f=sheen(a,it)
     local finish=f==2 and ColorI(186,6,12,145) or f==3 and ColorI(82,217,204,38) or ColorI(46,46,204,28)
     v:setMeshPaintData(mesh.mesh,finish,finish,finish)
    end
   else
    local function stock(j) return color((base[j] or base[1]).baseColor) end
    v:setMeshColor(mesh.mesh,stock(1),stock(2),stock(3))
    if v.setMeshPaintData then
     local function original(j)
      local p=base[j] or base[1]
      local function b(n) return math.floor((n or 0)*255+.5) end
      return ColorI(b(p.roughness),b(p.metallic),b(p.clearcoat),b(p.clearcoatRoughness))
     end
     v:setMeshPaintData(mesh.mesh,original(1),original(2),original(3))
    end
   end
  end
 end
 sprayed160[id]=next(current) and current or nil
end
function M.spec120(id) return specs[id] end
-- The fixings of one variant of a part, for tests and the picture tour.
function M.pins186(k,id) return mounts[k] and pins(mounts[k],id or 1) end
function M.parent186(k) return byKey[k] and byKey[k].parent end
local function level(a,g,i)
 local bolts=a.fasteners120 and a.fasteners120[g.key]
 return bolts and bolts[i] or (a.panels[g.key]>0 and 3 or 0)
end
local function missing(a,g,want)
 local n=0
 for i=1,#held186(a,g) do if level(a,g,i)~=want then n=n+1 end end
 return n
end
local function bundled(a,k,id)
 for sku,set in pairs(a.pack350 or {}) do if set[k] and (not id or set[k]==id) then return skus[sku] end end
end
local function location(a,it)
 local parent=bundled(a,it.key,it.id)
 if parent then return "Attached to "..parent.label end
 return a.panels[it.key]==it.id and "Installed" or a.loose120 and a.loose120[it.sku] and "On ground" or it.model and "With the spares" or "On shelf"
end
local scale,serial={},0
local function pendingBody(a,tree,cfg)
 if flags(cfg)~=panelBits(a) then return true end
 for _,field in ipairs(fields) do
  local k=field.k
  local slot=M.find(tree,field.id)
  local part=field.parts[a.panels[k]]
  if part and fitBody(a.panels,k,part.id) then part=nil end
  if (slot and slot.chosenPartName or "")~=(part and part.part or "") then return true end
  if part and part.seat then
   local seat=M.find(slot,"race_"..k)
   if not seat or seat.chosenPartName~=part.seat then return true end
  end
 end
 return false
end
local function requestScale(S,v,a)
 if not v.queueLuaCommand or not a or not a.panels then return end
 local cfg=core_vehicle_manager.getVehicleData(S.id).config
 serial=serial+1
 scale={id=S.id,owner=a,token=serial,pending=pendingBody(a,cfg.partsTree,cfg)}
 -- Sum current masses, including fluids and changed cargo. Never infer
 -- weight from part labels or give the player credit for a mesh mask.
 v:queueLuaCommand([[
 local kg=0
 for _,node in pairs(v.data.nodes) do kg=kg+(obj:getNodeMass(node.cid) or 0) end
 obj:queueGameEngineLua(string.format("if shadetree_coach600 then shadetree_coach600.weigh120(%d,%.4f,]]..serial..[[) end",obj:getID(),kg))
 ]])
end
function M.weigh120(id,kg,token)
 if scale.id==id and scale.token==token and type(kg)=="number" and kg>0 and kg<1e5 then scale.kg=kg end
end
local function readScale(a)
 if scale.owner~=a then return "Not weighed yet" end
 if scale.pending then return "Close garage to sync body • weigh again" end
 if not scale.kg then return "Reading vehicle…" end
 return string.format("%.1f kg  /  %.0f lb",scale.kg,scale.kg*2.20462262)
end
function M.hood(d)
 local a=d.vehicle600
 return a and a.panels and a.panels.hood or a and a.bare and 0 or 1
end
-- Bolts of the small pieces that came off with a panel, kept with that panel.
-- A saved row from before a part changed its fixings grows or shrinks to fit.
local function rows186(a)
 for k,row in pairs(type(a.fasteners120)=="table" and a.fasteners120 or {}) do
  local g=mounts[k]
  local n=g and type(row)=="table" and byKey[k].parts[a.panels[k]] and #held186(a,g)
  if n==0 then a.fasteners120[k]=nil
  elseif n then
   for i=1,n do if row[i]==nil then row[i]=3 end end
   for i=#row,n+1,-1 do row[i]=nil end
  end
 end
 for sku,set in pairs(type(a.packed186)=="table" and a.packed186 or {}) do
  if not (type(a.pack350)=="table" and a.pack350[sku]) then a.packed186[sku]=nil
  elseif type(set)=="table" then
   for k in pairs(set) do if type(a.pack350[sku])=="table" and not a.pack350[sku][k] then set[k]=nil end end
  end
 end
end
-- Preserve the old strip switches and default rear plate on pre-0.50 saves.
-- Never guess the contents of an already detached panel.
local function upgrade(a)
 if a.fit500 or not a.panels or not a.owned or not a.choice then return end
 for _,f in ipairs(fields) do
  local k=f.k
  if f.added500 then
   a.choice[k]=1
   local fitted=f.stock==1 and not a.bare and not stripped(a,k) and (not f.parent or (a.panels[f.parent] or 0)>0)
   a.panels[k]=fitted and 1 or 0
   if f.stock==1 then a.owned[k.."1"]=true end
  end
 end
 a.fit500=true
end
function M.ensure(d)
 local a=d.vehicle600 or {};d.vehicle600=a
 if not a.panels then
  a.fit500=true;a.panels={};a.owned={};a.choice={};a.orders={};a.tint=0;a.paint=0;a.accent=4;a.finish=1;a.prep=0;a.weather=0
  for _,f in ipairs(fields) do
   a.panels[f.k]=a.bare and 0 or f.stock
   a.choice[f.k]=1
   if f.stock==1 then a.owned[f.k.."1"]=true end
  end
  if a.bare then
   a.paint=4;a.weather=1
   local c=shadetree_undercar.ensure(d)
   for _,k in ipairs({"gearbox","clutch","pressure","bearing","flywheel","plate","bell","converter","shaft","diff","ratio","pipes"}) do c[k]=0 end
   c.lug340=nil
   for i=1,4 do c.wheels[i]=0;c.mask[i]=0;c.lugs[i]=0 end
   c.managed=true
   if shadetree_running600 then shadetree_running600.ensure(d) end
  end
 end
 upgrade(a)
 rows186(a)
 return a
end
function M.valid(d)
 if shadetree_crash410 and not shadetree_crash410.valid(d) then return false end
 local a=d.vehicle600
 if a==nil then return true end
 if type(a)~="table" then return false end
 if a.panels==nil then return true end
 for _,k in ipairs({"owned","choice","panels","orders"}) do if type(a[k])~="table" then return false end end
 if a.fit500~=nil and a.fit500~=true or a.strip160~=nil and type(a.strip160)~="table" then return false end
 upgrade(a)
 if a.used500~=nil then
  if type(a.used500)~="table" then return false end
  for sku,n in pairs(a.used500) do if not skus[sku] or not a.owned[sku] or not integer(n,99) or n<1 then return false end end
 end
 if a.rack500 and not skus[a.rack500] then return false end
 if a.takeoffs500~=nil then
  if type(a.takeoffs500)~="table" then return false end
  local bytes=0
  for sku,v in pairs(a.takeoffs500) do
   local it=skus[sku]
   if not it or not a.owned[sku] or a.panels[it.key]==it.id or type(v)~="table" then return false end
   if v.bent~=nil and v.bent~=true or v.block~=nil and type(v.block)~="string" then return false end
   bytes=bytes+#(v.block or "")
   if bytes>12000000 then return false end
  end
 end
 for _,f in ipairs(fields) do
  local n=a.panels[f.k]
  if not integer(n,#f.parts) or not integer(a.choice[f.k],#f.parts) or a.choice[f.k]==0 then return false end
 end
 if not integer(a.tint,63) or not integer(a.paint,#paints) or not integer(a.accent,#paints) or a.accent<1 or not integer(a.finish,3) or a.finish<1 or not integer(a.prep,3) then return false end
 if a.mode~=nil and (not integer(a.mode,4) or a.mode<1) then return false end
 if a.brush160~=nil and not integer(a.brush160,#paints) then return false end
 if a.spotFinish160~=nil and (not integer(a.spotFinish160,3) or a.spotFinish160==0) then return false end
 if a.sheen160~=nil then
  if type(a.sheen160)~="table" or type(a.coats160)~="table" then return false end
  for sku,n in pairs(a.sheen160) do
   if not a.coats160[sku] or not integer(n,3) or n==0 then return false end
  end
 end
 if a.rear160~=nil and (a.rear160~=true or not a.owned.cell160) then return false end
 if a.owned.cell160~=nil and a.owned.cell160~=true then return false end
 if a.trayOrder090~=nil and (a.trayOrder090~=true or not a.owned.cell160) then return false end
 if a.strip160~=nil then
  if type(a.strip160)~="table" then return false end
  for k,v in pairs(a.strip160) do if not trim[k] or v~=true then return false end end
 end
 if a.coats160~=nil then
  if type(a.coats160)~="table" then return false end
  for sku,n in pairs(a.coats160) do
   if not painted(skus[sku]) or not a.owned[sku] or not integer(n,#paints) or n==0 then return false end
  end
 end
 if a.locate~=nil and not byKey[a.locate] and not trim[a.locate] then return false end
 rows186(a)
 if a.fasteners120~=nil then
  if type(a.fasteners120)~="table" then return false end
  for k,bolts in pairs(a.fasteners120) do
   local g=mounts[k]
   if not g or type(bolts)~="table" or a.panels[k]==0 or #bolts~=#held186(a,g) then return false end
   for i,n in pairs(bolts) do if not held186(a,g)[i] or not integer(n,3) then return false end end
   for i=1,#held186(a,g) do if not integer(bolts[i],3) then return false end end
  end
 end
 if a.packed186~=nil then
  if type(a.packed186)~="table" then return false end
  for sku,set in pairs(a.packed186) do
   if type(set)~="table" or type(a.pack350[sku])~="table" then return false end
   for k,row in pairs(set) do
    local g=mounts[k]
    if not g or type(row)~="table" then return false end
    local want=#pins(g,a.pack350[sku][k])
    for i,n in pairs(row) do if not integer(i,want) or i==0 or not integer(n,3) then return false end end
    if #row~=want then return false end
   end
  end
 end
 if a.scrap170~=nil then
  if type(a.scrap170)~="table" or type(a.loose120)~="table" then return false end
  for sku,v in pairs(a.scrap170) do
   if v~=true or not skus[sku] or not a.loose120[sku] then return false end
  end
 end
 if a.loose120~=nil then
  if type(a.loose120)~="table" then return false end
  for sku,p in pairs(a.loose120) do
   local it=skus[sku]
   if not it or not a.owned[sku] or a.panels[it.key]==it.id or type(p)~="table" or #p~=4 then return false end
   for i=1,3 do if type(p[i])~="number" or not (math.abs(p[i])<=100) then return false end end
   if not integer(p[4],7) then return false end
  end
 end
 if a.shapes350~=nil then
  if type(a.shapes350)~="table" then return false end
  for sku,s in pairs(a.shapes350) do
   if not skus[sku] or not a.owned[sku] or not carrier().valid(s) then return false end
  end
 end
 if a.pack350~=nil then
  if type(a.pack350)~="table" then return false end
  local listed={}
  for sku,set in pairs(a.pack350) do
   local it=skus[sku]
   if not it or not a.owned[sku] or a.panels[it.key]==it.id or type(set)~="table" then return false end
   for k,n in pairs(set) do
    if not byKey[k] or byKey[k].parent~=it.key or not byKey[k].parts[n] or a.panels[k]==n or listed[k..n] then return false end
    listed[k..n]=true
   end
  end
 end
 if a.factory~=nil then
  if type(a.factory)~="table" or #a.factory~=2 then return false end
  for _,p in ipairs(a.factory) do
   if type(p)~="table" or type(p.baseColor)~="table" then return false end
   for j=1,4 do if type(p.baseColor[j])~="number" then return false end end
   for k,v in pairs(p) do if k~="baseColor" and type(v)~="number" then return false end end
  end
 end
 if a.sprayed~=nil then
  local c=a.sprayed
  if type(c)~="table" or not integer(c.paint,#paints) or c.paint==0 or not integer(c.accent,#paints) or c.accent==0 or not integer(c.finish,3) or c.finish==0 or not integer(c.tint,63) then return false end
 end
 for _,it in ipairs(stock) do
  if a.owned[it.sku]~=nil and a.owned[it.sku]~=true then return false end

 end
 local seen={}
 for k,o in pairs(a.orders) do
  if not integer(k,#a.orders) or k==0 then return false end
  if type(o)~="table" or not integer(o.at,1e10) or not items[o.i] or seen[o.i] or a.owned[items[o.i].sku] then return false end
  if o.used500 and (not integer(o.used500,99) or o.used500==0) then return false end
  seen[o.i]=true
 end
 return true
end
function M.fault(d,check)
 if check=="ignition" then return end
 local a=d.vehicle600
 if not a or not a.panels then return end
 if a.panels.steer==0 then return "Steering wheel missing" end
 if a.panels.seat_FL==0 then return "Fit driver seat" end
 for _,f in ipairs(fields) do
  if (check~="ignition" or f.k:match("^seat")) and mounts[f.k] and a.panels[f.k]>0 and missing(a,mounts[f.k],3)>0 then return "Secure "..name186(a,f.k) end
 end
end
-- A seat on loose bolts slides on its floor track.
function M.seat096(d)
 local a=d.vehicle600
 local g=mounts.seat_FL
 if not a or not a.panels or a.panels.seat_FL==0 or not g or #g.bolts==0 then return 0 end
 local sum=0
 for i=1,#g.bolts do sum=sum+({[0]=1,.65,.25,0})[level(a,g,i)] end
 return sum/#g.bolts
end
-- Vibration backs off partially tightened body fasteners. The body record
-- owns actual turns. A transient distance counter cannot create loose bolts.
local vibration350=setmetatable({},{__mode="k"})
-- Heard from the driver seat, so a loose dash is a buzz, not a flapping panel.
local inside186={interior=true,steer=true,shiftlight=true,cluster=true,doorpanel_L=true,doorpanel_R=true}
function M.road350(d,metres)
 local a=d and d.vehicle600
 if not a or not a.fasteners120 or metres<=0 then return end
 local names,changed,first,hoodPins,outside
 for _,field in ipairs(fields) do
  local k=field.k
  local row=a.fasteners120[k]
  if row and a.panels[k]>0 and not k:match("^seat") then
   local isPin=quick(field.parts[a.panels[k]])
   local progress=vibration350[row] or 0
   local nextTurn=progress+metres
   local loose=false
   for i,n in ipairs(row) do
    if n<3 then
     loose=true
     if not isPin and n>0 and nextTurn>=320 then
      row[i]=math.max(0,n-math.floor(nextTurn/320));changed=true
     end
    end
   end
   if loose then
    if not inside186[k] then outside=true end
    if not vibration350[row] then first=true end
    vibration350[row]=math.max(.001,nextTurn%320)
    names=names or {}
    if isPin then hoodPins=true end
    names[#names+1]=isPin and "Hood pins unlocked" or name186(a,field.k)
   else
    vibration350[row]=nil
   end
  end
 end
 if changed or first then
  if not outside then return changed and "The buzz inside the car is getting louder" or "Something inside the car buzzes",changed or nil end
  if changed then return "Something on the body is flapping",true end
  if hoodPins then return "The hood lifts and shudders in the wind" end
  return "A tinny rattle comes from the bodywork"
 end
end
local function find(t,id)
 if not t then return end
 if t.id==id then return t end
 for _,b in pairs(t.children or {}) do local hit=find(b,id);if hit then return hit end end
end
M.find=find
function M.capture(d,id)
 local a=M.ensure(d)
 if a.factory or a.paint~=0 or not core_vehicle_manager then return end
 local data=core_vehicle_manager.getVehicleData(id)
 local paints=data and data.config and data.config.paints
 if not paints then return end
 local original={}
 for i=1,2 do
  local p=paints[i]
  if not p or not p.baseColor then return end
  local c=p.baseColor
  original[i]={baseColor={c[1],c[2],c[3],c[4] or 1},metallic=p.metallic,roughness=p.roughness,clearcoat=p.clearcoat,clearcoatRoughness=p.clearcoatRoughness}
 end
 a.factory=original
end
function M.configure(config,d)
 local a=d.vehicle600
 if not a or not a.panels then return false end
 upgrade(a)
 local p=a.panels
 local dirty=false
 local battery=a.rear160 and (d.systems and d.systems.fitted.battery or 1) or 0
 if ((config.vars or {})["$stg160Battery"] or 0)~=battery then
  config.vars=config.vars or {}
  config.vars["$stg160Battery"]=battery>0 and battery or nil
  dirty=true
 end
 local function choose(t,n)
  if not t or (t.chosenPartName or "")==n then return end
  t.chosenPartName=n;t.children={};t.decisionMethod="user";dirty=true
 end
 for _,f in ipairs(fields) do
  local n=p[f.k]
  local t=find(config.partsTree,f.id)
  if n>0 and fitBody(p,f.k,n) then n=0 end
  -- A parent variant change clears its child tree. Explicitly write empty
  -- child choices too, or BeamNG will silently install a default part.
  if not t and f.parent and p[f.parent]>0 and f.k~="cluster" and not fitBody(p,f.k,n) then
   local parent=find(config.partsTree,byKey[f.parent].id)
   if parent then
    parent.children=parent.children or {}
    t={id=f.id,chosenPartName="",decisionMethod="user",children={}};parent.children[f.id]=t
    dirty=true
   end
  end
  local part=f.parts[n]
  choose(t,part and part.part or "")
  if t and part and part.seat then
   local key="race_"..f.k
   local child=find(t,key)
   if not child then
    t.children=t.children or {}
    child={id=key,children={}};t.children[key]=child
   end
   choose(child,part.seat)
  end
 end
 local bits=panelBits(a)
 if flags(config)~=bits then
  config.vars=config.vars or {}
  config.vars[flag]=bits>0 and bits or nil
  dirty=true
 end
 local factory=a.factory
 if a.mix then a=a.sprayed or {paint=a.bare and 4 or 0,tint=0,accent=4,finish=1} end
 if a.paint==0 and factory and config.paints then
  local skin=find(config.partsTree,"paint_design")
  if skin and ((skin.chosenPartName or ""):match("^stg6match") or skin.chosenPartName=="barstow_skin_stripes") then choose(skin,"") end
  for i,paint in ipairs(factory) do
   local p=config.paints[i]
   if p and p.baseColor then
    for j=1,4 do if math.abs((p.baseColor[j] or 1)-paint.baseColor[j])>.002 then dirty=true end end
    for k,v in pairs(paint) do p[k]=v end
   end
  end
 end
 if a.paint>0 then
  choose(find(config.partsTree,"paint_design"),a.stripes and "barstow_skin_stripes" or a.tint~=0 and ("stg6match"..a.tint) or "")
  for i,ix in ipairs({a.paint,a.accent}) do
   local paint=config.paints and config.paints[i]
   if paint then
    local col=paints[ix]
    local rough=({.18,.65,.32})[a.finish]
    for j=1,3 do if math.abs(paint.baseColor[j]-col[j])>.002 then dirty=true end end
    if math.abs((paint.roughness or 0)-rough)>.01 then dirty=true end
    paint.baseColor={col[1],col[2],col[3],1.3};paint.roughness=rough;paint.metallic=a.finish==3 and .85 or .18;paint.clearcoat=a.finish==2 and .1 or .8
   end
  end
 end
 return dirty
end
local function now(d) return shadetree_clock600.minutes(d) end
local function due(a,d)
 local n=0
 for _,o in ipairs(a.orders) do if o.at<=now(d) then n=n+1 end end
 return n
end
-- Everything on its way, for the laptop's delivery list.
function M.orders184(d)
 local a,out=M.ensure(d),{}
 for n,o in ipairs(a.orders) do
  local m=math.max(0,math.ceil(o.at-now(d)))
  out[n]={name=items[o.i] and items[o.i].label or "Body part",here=m==0 or nil,when=m>=60 and string.format("%d h %02d min away",math.floor(m/60),m%60) or m.." min away"}
 end
 return out
end
local function pending(a,i)
 for _,o in ipairs(a.orders) do if o.i==i then return o end end
end
-- Which of the two can be ordered. Nil once both are here or on the way.
local function free186(a,i)
 for _,n in ipairs({i,1000+i}) do
  local it=items[n]
  if it and not a.owned[it.sku] and a.panels[it.key]~=it.id and not pending(a,n) and not bundled(a,it.key,it.id) then return n end
 end
end
local function cost(d,n)
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<n then return false end
 if b.economy then b.cash=b.cash-n end
 return true
end
-- Prices and condition are server-side. Changing the displayed row cannot
-- authorize a sale or a duplicate order.
local function bent(a,it)
 return a.takeoffs500 and a.takeoffs500[it.sku] and a.takeoffs500[it.sku].bent
  or a.impact410 and a.impact410[it.key]==it.id
end
-- Glass and lamps with no fasteners have no bench life of their own. A broken
-- one on the shelf is thrown out when its replacement is ordered.
local function spent180(a,it) return not mounts[it.key] and a.owned[it.sku] and a.panels[it.key]~=it.id and bent(a,it) and true or false end
-- A subsequent drive saves only active JBeam sections. Keep removed sections
-- with their own SKU so a new panel cannot inherit the old panel's damage,
-- even if both variants share one native JBeam.
local function damageKey(it)
 local k=it.key
 if k=="hood" or k=="trunk" or k=="grille" or k:match("^glass_") or k:match("^door_")
   or k:match("^bumper_") or k:match("^fender_") or k:match("^taillight_") or k:match("^quarterglass_") or k:match("^brace_F") then return k end
 return "part_"..it.part
end
-- A door window is recorded inside its door.
local crash180=extensions and require("stgCrash170") or dofile("mod/lua/common/stgCrash170.lua")
local function paned(k) local s=k:match("^doorglass_([LR])$");return s and "door_"..s end
local function detachDamage(a,it)
 local k=damageKey(it)
 local block=a.damage420 and a.damage420[k]
 local door=paned(it.key)
 if door and a.damage420 and a.damage420[door] then
  a.damage420[door],block=crash180.pane(a.damage420[door])
 end
 local marked=a.impact410 and a.impact410[it.key]==it.id
 if block or marked then
  a.takeoffs500=a.takeoffs500 or {}
  a.takeoffs500[it.sku]={block=block,bent=marked or nil}
  if block then a.damage420[k]=nil;a.damage420=crash180.trim(a.damage420) end
  if marked then a.impact410[it.key]=nil end
 end
end
local function attachDamage(a,it)
 local saved=a.takeoffs500 and a.takeoffs500[it.sku]
 if not saved then return end
 if saved.block then
  a.damage420=a.damage420 or {}
  local door=paned(it.key)
  if door then a.damage420[door]=crash180.glaze(a.damage420[door],saved.block)
  else a.damage420[damageKey(it)]=saved.block end
 end
 if saved.bent then a.impact410=a.impact410 or {};a.impact410[it.key]=it.id end
 a.takeoffs500[it.sku]=nil
end
-- Metal value of one panel. Also the least a bent one is worth.
local weight183=extensions and require("stgWeight183") or dofile("mod/lua/common/stgWeight183.lua")
local function pounds184(it)
 local t=weight183.part((it.first186 or it).sku)
 return tonumber(t and t:match("(%d+) lb"))
end
local function scrap180(it)
 return ({hood=16,trunk=12,grille=5,rollcage=17,bumper=9,fender=7,door=13,seat=4})[it.key:match("^%a+")] or 2
end
-- A dent costs resale by how bad it is, never below scrap.
local function resale180(a,it,condition)
 if not bent(a,it) then return math.floor(it.price*.25*condition) end
 local n=shadetree_shane180 and shadetree_shane180.dent(a,it) or 0
 local share=n>0 and .20-.16*math.min(1,n/85) or .10
 return math.max(scrap180(it),math.floor(it.price*share*condition))
end
local function market(d,i,held)
 local a=M.ensure(d)
 local it=items[i]
 if not it or not mounts[it.key] or pending(a,i) then return end
 local sku=it.sku
 local installed=a.panels[it.key]==it.id
 if not a.owned[sku] and not installed then
  local day=math.floor(now(d)/1440)
  if (i+day)%3==0 then return nil,math.floor(it.price*.6),65+(i*13+day*7)%28 end
  return
 end
 if installed or bundled(a,it.key,it.id) or a.pack350 and a.pack350[sku] then return end
 local w=shadetree_workshop
 local S=w and w.input800 and w.input800()
 if not held and S and S.data==d and S.coach and S.coach.held==sku then return end
 local condition=(a.used500 and a.used500[sku] or 100)/100
 return resale180(a,it,condition)
end
function M.used500(d,i)
 local _,price,n=market(d,i)
 if not price then return false,"This used part is no longer available" end
 if not cost(d,price) then return false,"Insufficient funds" end
 shadetree_undercar.ensure(d).managed=true
 shadetree_clock600.skip(d,0)
 table.insert(d.vehicle600.orders,{i=i,at=now(d)+60,used500=n})
 return true,items[i].label.." • "..n.."% condition • arriving in one hour"
end
local function retire170(d,it)
 local a=d.vehicle600
 for _,key in ipairs({"owned","used500","loose120","shapes350","sheen160","coats160","takeoffs500","finds094","lay100","scrap170","packed186"}) do
  if a[key] then a[key][it.sku]=nil end
 end
 if a.locate==it.key then a.locate=nil end
 if a.rack500==it.sku then a.rack500=nil end
 if shadetree_crash410 and shadetree_crash410.damaged(d,it.key,it.id) then shadetree_crash410.done(d,it.key) end
end
function M.sell500(d,i)
 local price=market(d,i)
 if not price then return false,"Set down a separate, uninstalled part first" end
 local it=items[i]
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash+price>2147483647 then return false,"Balance limit" end
 if b.economy then b.cash=b.cash+price end
 retire170(d,it)
 return true,"Sold "..it.label..(b.economy and " • +$"..price or "")
end
-- Panels keep their own shape, ownership and damage until the shared bin sale.
local bin170=extensions and require("stgBin100") or dofile("mod/lua/common/stgBin100.lua")
-- What is still fitted to a loose panel rides along to the scrap man.
local function riders184(a,it)
 local t={}
 for k,n in pairs(a.pack350 and a.pack350[it.sku] or {}) do
  local x=byKey[k] and byKey[k].parts[n]
  if x then t[#t+1]=x end
 end
 table.sort(t,function(x,y) return x.sku<y.sku end)
 return t
end
local function value170(S,it)
 local a=S.data.vehicle600
 if not it or not a.owned[it.sku] then return nil,"Only loose parts you own" end
 for i,v in ipairs(stock) do
  if v==it then
   if not mounts[it.key] or a.panels[it.key]==it.id or bundled(a,it.key,it.id) then break end
   -- By weight. What shape it is in is nobody's business.
   local sum,lb=scrap180(it),pounds184(it) or scrap180(it)*4
   for _,x in ipairs(riders184(a,it)) do
    if not x.key:match("^lettering") then sum,lb=sum+scrap180(x),lb+(pounds184(x) or scrap180(x)*4) end
   end
   return sum,nil,lb
  end
 end
 return nil,"Separate the part before scrapping it"
end
function M.binParts170(S,add)
 local a=S.data.vehicle600
 for sku in pairs(a and a.panels and a.scrap170 or {}) do
  local it=skus[sku]
  local floor=a.loose120 and a.loose120[sku]
  if floor and (not S.coach or S.coach.held~=sku) then
   local value,_,lb=value170(S,it)
   if value then add(sku,value,it,lb) end
  end
 end
end
function M.binTake170(S,it)
 local a=S.data.vehicle600
 for _,x in ipairs(riders184(a,it)) do retire170(S.data,x) end
 if a.pack350 then a.pack350[it.sku]=nil end
 retire170(S.data,it)
 if S.cages350 then S.cages350[it.sku]=nil end
 S.coachChanged=true
 S.bayScan=0
end
local modes={"Fit parts","Mask panels","Restore body","Spot paint"}
local bench={
 {"Strip and inspect","Sand to sound metal • E at orange bench"},
 {"Patch and prime","Repair perforations and seal the shell • E at orange bench"},
 {"Spray finish","Apply the selected colors • E at orange bench"}}
local guides={
 {"From a bare shell","Fit the chassis","Press E at the red jack. Support the car on stands and fit front and rear hardware before fitting brakes. Bleed the brakes last."},
 {"Wheels and tires","Order a set, fit it","Wheels come mounted and balanced, as a pair or a set of four. Seat each wheel and tighten the lugs. Set camber, caster and toe at the parts on the car."},
 {"The long block","Build on the stand","Use E on the stand grip to turn the engine over. Torque the heads in the pattern from the shop manual, fit the intake and ignition and connect accessories. The engine manual covers each stage."},
 {"Cabin and sheet metal","Panels and trim","Open a door, hood or trunk to reach the hinges. Scroll to turn the bolts, then E on the loose panel to lift it. Fitted glass, trim and mirrors travel with the door. E sets it down or seats it."},
 {"Blower clearance","Make room","Release the hinges and lift the hood with E. Select matching drive and blower parts in the speed shop. Check fuel delivery, ignition, temperature and belt condition under load."},
 {"Finishing school","Two-tone paint","Pick colors in Paint. Choose Mask panels there, then press E on each panel. Select Restore body and use the orange bench three times. Close the garage to apply native changes."},
 {"Deliveries","One trip","Wait for it on the laptop or rest on the couch. Press E on the carton beside the outdoor pallet. Panels and seats go against the wall by the roll-up door. Scroll there to choose a variant and E to carry it."},
 {"Customer work","Listen first","Take a job under Work on the laptop and walk to the car marked BAY 2. Aim at the parts behind the complaint and press {use} to inspect. Compare readings before ordering on the laptop. Use the right tools, then repeat the test before hand-back."},
 {"First drive","Keep an eye on pressure","Start with a short run. Check oil pressure, water and oil temperatures. Stop and investigate a knock or rising temperatures. Test changes one at a time on the strip."}}
function M.rows(d,page)
 local a=M.ensure(d)
 local r={}
 local function row(name,spec,tip,action,price) r[#r+1]={name=name,spec=spec,tip=tip,action=action,price=price} end
 if page==4 then
  local use=shadetree_controls800 and shadetree_controls800.label and shadetree_controls800.label("use") or "E"
  for _,g in ipairs(guides) do row(g[1],g[2],(g[3]:gsub("{use}",function() return use end))) end
 elseif page==2 then
  row("Main color",paintNames[a.paint] or "Original paint","Cycle through nine mixes. The accent is sprayed only on masked panels. Paint is applied at the orange bench.","Next mix")
  row("Accent color",paintNames[a.accent],"Select a contrasting color for the masked panels or factory stripes.","Next mix")
  row("Clear coat",finishes[a.finish],"Choose a material before spraying.","Change")
  row("Graphics",a.stripes and "Factory stripes" or "Individual panels","Factory stripes replace the panel masks until you change this back.","Switch")
  row("Mask panels","Hood, deck, doors or fenders","Closes the laptop with tape in hand. Press E on a panel to toggle its accent color. G when finished.","Start masking")
  row("Restore body",bench[a.prep+1][1],bench[a.prep+1][2]..". G puts the tools away. Materials cost $180 at the first step.","Take tools",a.prep==0 and 180 or 0)
  row("Fit parts","Panels and cabin trim","Closes the laptop with body tools in hand. Fit or swap the trim you chose in Body & cabin. G when finished.","Take body tools")
  row("Spot paint",paintNames[a.brush160 or 4] or "Match body","Closes the laptop with paint in hand. Aim at a hood, deck, door or fender. Scroll for color, E to spray for $35. G when finished.","Spot paint")
  row("Spot finish",finishes[a.spotFinish160 or 1],"For single panels. Primer gray always dries satin. Match body restores the car’s finish.","Change")
 elseif page==3 then
  row("Receiving",due(a,d).." ready   /   "..#a.orders.." ordered","Collect all arrived parts with E on the carton beside the pallet. Use Clock to skip ahead.","Skip to delivery")
  for _,o in ipairs(a.orders) do row(items[o.i].label,math.max(0,o.at-now(d)).." min","One carton collects every delivered part for this Barstow.") end
  for _,it in ipairs(stock) do if a.owned[it.sku] and a.panels[it.key]~=it.id then row(it.label,location(a,it),it.model and "Find this panel with the spares by the roll-up door or where you left it. Lift with E and carry to the car." or "Choose it for installation at the empty socket.",it.model and "Locate" or "Select") end end
 elseif page==5 then
  for _,f in ipairs(fields) do
   local it=f.parts[a.panels[f.k]]
   row(f.name,it and it.label or "Open socket",mounts[f.k] and #pins(mounts[f.k],a.panels[f.k])==0 and "E to release or seat the fitting." or quick(it) and "Raise hood. E to release each red hinge pin, then E on the hood to lift it." or mounts[f.k] and mountingHint(f.k).." Turn out each "..noun(pins(mounts[f.k],a.panels[f.k]),1)..", then E to lift." or "Paint & body rack  /  E fits or removes this piece. Mark the location here.","Locate")
  end
  row("Vehicle scale",readScale(a),"Live Barstow node mass. Close the garage after body changes, then press the reweigh button by the scale sign.")
 else
  for i,it in ipairs(items) do
   local have=(a.owned[it.sku] or a.panels[it.key]==it.id) and not spent180(a,it)
   local order=pending(a,i)
   local another=have and free186(a,i) or order and free186(a,i)
   local tip=it.key=="cluster" and "Oil pressure, water, oil temperature, boost, AFR, volts, fuel pressure and transmission temperature." or it.model and "Remove the old part. Carry the replacement with E, seat it and tighten the "..(mounts[it.key] and noun(pins(mounts[it.key],it.id),2) or "bolts").."." or "Choose this part and use Paint & body rack. Remove its old counterpart, then E to install."
   if it.factor then tip=(have and "" or "Gray gelcoat. ")..(quick(it) and "E on each red ring to lock the hinge pins. " or "Use the stock mounts. ").."Close the workshop and reweigh. Spot paint each panel under Paint." end
   if painted(it) and coat(a,it) then tip=paintNames[coat(a,it)].." • "..tip end
   if it.part:match("^stg120_race") then tip="Light fiberglass bumper for the strip. Two aluminum brackets bolt to the stock mounts. No plate or marker lights. "..tip end
   row(it.label,have and location(a,it) or order and "In transit" or "Delivery in 60 min",tip,another and "Order" or have and (it.model and "Locate" or "Select") or order and "Check order" or "Order",(another or not have and not order) and it.price or 0)
   local listing=r[#r]
   listing.category500=byKey[it.key].category
   listing.weight183=weight183.part(it.sku)
   listing.slot501=it.key=='roof_accessory' and it.part~='cargo_load_roofbars' and 'beacon501' or it.key
   if it.part:match("^stg120_race") then listing.shot185="race_"..it.key:sub(-1) end
   if it.key=="cluster" then listing.shot185="cluster" end
   local name=it.preview500 or it.part
   if showroom and showroom.supports(name) then listing.preview440=name end
   if mounts[it.key] then
    local sell,used,grade=market(d,i)
    local spare=1000+i
    if not sell and a.owned[items[spare].sku] then sell=market(d,spare) else spare=i end
    listing.offer500=spare;listing.sell500=sell;listing.used500=used
    if sell then
     if a.scrap170 and a.scrap170[it.sku] then listing.spec="On the scrap pile" end
     listing.tip=bent(a,it) and "Sell it as it is, or have Shane’s Frames look at it first." or "Sell this loose part or toss it on the scrap pile."
    end
    local condition=a.used500 and a.used500[it.sku] or order and order.used500
    if condition and not bent(a,it) then listing.spec=listing.spec.." • used "..condition.."%" end
    if #pins(mounts[it.key],it.id)==0 then listing.tip="Carry it over. E to release or seat the fitting." end
    if grade then listing.tip="Used • "..grade.."% condition. "..(painted(it) and "Donor paint. " or "")..listing.tip end
    if a.pack350 and a.pack350[it.sku] then listing.tip="Attached pieces travel with this part. Separate them on the car before selling." end
   end
  end
  -- With deliveries the electrical shelf lists the one kit there is.
  if not (shadetree_delivery170 and d.bay1000) then
  row("Trunk battery kit",a.rear160 and "In trunk" or a.owned.cell160 and "Owned" or "Prewired tray","Lift the battery out. Collect the tray and press E above the plate to open the trunk. E on the right rails installs the tray. Bolt it down, then the battery and its hold-down.",a.owned.cell160 and "Instructions" or "Order",a.owned.cell160 and 0 or 195)
  r[#r].slot501="cell160";r[#r].shot185="trayBase160"
  end
 end
 return r
end
function M.buy(d,i,page)
 local a=M.ensure(d)
 if page==4 then return false,"Reference only" end
 shadetree_undercar.ensure(d).managed=true
 if page==2 then
  if i==9 then a.spotFinish160=(a.spotFinish160 or 1)%3+1;return true,finishes[a.spotFinish160] end
  if i==8 then a.mode=4;a.brush160=a.brush160 or 4;return true,"Scroll for color • E spray one panel • G when finished" end
  if i==7 then a.mode=1;return true,"Body tools ready" end
  if i==1 then a.paint=a.paint%#paints+1
  elseif i==2 then a.accent=a.accent%#paints+1
  elseif i==3 then a.finish=a.finish%3+1
  elseif i==4 then a.stripes=not a.stripes
  else a.mode=({[5]=2,[6]=3,[7]=1})[i] end
  a.mix=true
  return true,modes[a.mode or 1].."  /  Finish at the orange bench"
 end
 if page==5 then
  local k=fields[i] and fields[i].k
  if not k then return false,readScale(a) end

  if mounts[k] then
   if a.panels[k]>0 then a.choice[k]=a.panels[k]
   else a.rack500=k..a.choice[k] end
  end
  a.locate=k;a.mode=1;return true,"Marked by the roll-up door"
 end
 if page==3 then
  if i==1 then return shadetree_clock600.buy(d,5) end
  local record=M.rows(d,page)[i]
  if not record then return false,"Choose a delivery" end
  local name=record.name
  local fetch
  for _,v in ipairs(stock) do if v.label==name and a.owned[v.sku] and a.panels[v.key]~=v.id then fetch=v;break end end
  if fetch then
   a.choice[fetch.key]=fetch.id;a.mode=1;a.locate=fetch.key;a.rack500=fetch.sku
   return true,fetch.label.." • "..location(a,fetch)
  end
  for j,v in ipairs(items) do if v.label==name then i=j;break end end
 end
 if (page==1 or not page) and i==#items+1 then
  if shadetree_delivery170 and d.bay1000 then return freight090.buyTray(d) end
  if a.owned.cell160 then return false,"Lift the battery first. E on the empty trunk tray to switch ends." end
  if not cost(d,195) then return false,"Insufficient funds" end
  a.owned.cell160=true
  return true,"Mounting plate ready. Remove the battery, then E at the trunk latch."
 end
 local it=items[i]
 if not it then return false,"Select part" end
 if a.panels[it.key]==it.id then a.owned[it.sku]=true end
 local another=(a.owned[it.sku] and not spent180(a,it) or bundled(a,it.key,it.id) or pending(a,i)) and free186(a,i)
 if another then
  if not cost(d,it.price) then return false,"Insufficient funds" end
  shadetree_clock600.skip(d,0)
  table.insert(a.orders,{i=another,at=now(d)+60})
  return true,"Ordered • Clock can skip the wait"
 end
 local package=bundled(a,it.key,it.id)
 if package then
  a.choice[package.key]=package.id;a.locate=package.key;a.mode=1
  return true,"Attached to "..package.label.." • "..location(a,package)
 end
 if pending(a,i) then return false,"Check Receiving" end
 local spent=spent180(a,it)
 if spent or not a.owned[it.sku] then
  if not cost(d,it.price) then return false,"Insufficient funds" end
  if spent then
   a.owned[it.sku]=nil;a.takeoffs500[it.sku]=nil
   if a.shapes350 then a.shapes350[it.sku]=nil end
  end
  shadetree_clock600.skip(d,0)
  table.insert(a.orders,{i=i,at=now(d)+60})
  return true,"Ordered • Clock can skip the wait"
 end
 a.choice[it.key]=it.id;a.mode=1;a.locate=it.key;a.rack500=it.sku
 return true,it.model and it.label.." • "..location(a,it)or "Selected "..it.label.." • Choose Fit parts under Paint to fit it"
end
function M.toggle(S)
 if S.coach then
  if S.coach.held then return false,"E   Set down or store the part first" end
  -- A leftover paint mode would stop panels being picked up by hand.
  if S.data.vehicle600 then S.data.vehicle600.mode=1 end
  S.coach=nil;return true,"Body tools stowed"
 end
 if S.grip10 or S.primary1000 then return false,"Return to the car with empty hands" end
 local a=M.ensure(S.data)
 shadetree_undercar.ensure(S.data).managed=true
 S.diagnosis,S.surgery,S.service,S.shortblock,S.ignition,S.timingLight,S.maintenance,S.hold=nil,false,false,false,false,false,nil,nil
 S.coach={}
 if a.mode==4 then return true,"Spot paint • Scroll for color • E spray • G when finished" end
 if a.mode==2 then return true,"Mask panels • E on a panel for the accent color • G when finished" end
 if a.mode==3 then return true,"Restore body • E at the orange bench • G when finished" end
 return true,modes[a.mode or 1].."   /   E   Lift or fit    •    Scroll   Turn bolts    •    G   Finish"
end
local function restore(S,v)
 if v then for mesh,alpha in pairs(S.coachMask or {}) do v:setMeshAlpha(alpha,mesh,false) end end
 S.coachMask=nil
end
local function savedDent(a,k)
 return a.impact410 and a.panels[k]>0 and a.impact410[k]==a.panels[k] and a.shapes350 and a.shapes350[k..a.panels[k]]
end
-- The car itself comes back bent wherever its damage is on record. The stored
-- copy is only for a dent the car knows nothing about.
local function standin(a,k)
 return not (a.damage420 and a.damage420[k]) and savedDent(a,k)
end
local function mask(S,v,a)
 restore(S,v)
 local cfg=core_vehicle_manager.getVehicleData(S.id).config
 local hidden={};S.coachMask=hidden
 local function hide(t)
  if not t then return end
  for _,name in ipairs(t.highlightMeshes or {}) do
   if hidden[name]==nil then
    local alpha=v:getMeshAlpha(name)
    if type(alpha)=="number" then hidden[name]=alpha;v:setMeshAlpha(0,name,false) end
   end
  end
  for _,c in pairs(t.children or {}) do hide(c) end
 end
 for _,f in ipairs(fields) do
  local t=find(cfg.partsTree,f.id)
  local part=f.parts[a.panels[f.k]]
  local seat=part and part.seat and find(t,"race_"..f.k)
  if not part or part.seat and (not seat or seat.chosenPartName~=part.seat) or standin(a,f.k) or S.sag350 and S.sag350[f.k] or mounts[f.k] and t and t.chosenPartName~=f.parts[a.panels[f.k]].part then hide(t) end
 end
 if fitBody(a.panels,"lettering",a.panels.lettering) then hide(find(cfg.partsTree,"barstow_lettering")) end
 M.refresh160(v,S.data)
 S.coachChanged=false
end
-- One disposable customer V8 can run a short verification. No project car
-- commands or persistent vehicle ids. An old reply can never certify a new job.
local crank,token30=nil,0
local function endCrank(car)
 if car and car:getID()==crank.id and car:getJBeamFilename()=="barstow" then car:queueLuaCommand("electrics.setIgnitionLevel(0);electrics.setLightsState(0)") end
 local S=crank.owner
 S.bayTest30,S.bayRPM091,S.bayTime091,S.bayLoad091,S.bayAngle091=nil,nil,nil,nil,nil
 crank=nil
end
function M.read30(id,token,rpm)
 if crank and crank.id==id and crank.token==token and type(rpm)=="number" and rpm>=0 and rpm<15000 then
  crank.rpm=math.floor(rpm+.5)
 end
end
-- Floor poses are save-safe immediately. During an Alt-X release, use
-- garage gravity and rebound relative to the actual ground below the hand.
local falling350=setmetatable({},{__mode="k"})
local lay100=extensions and require("stgLay100") or dofile("mod/lua/common/stgLay100.lua")
local diagnosis370=extensions and require("shadetreeChassis370") or dofile("mod/lua/common/shadetreeChassis370.lua")
function M.onUpdate(dt,sim)
 if shadetree_workshop and shadetree_workshop.input800 then
  local shop=shadetree_workshop.input800()
  if shop then diagnosis370.step(shop,math.min(.1,sim or dt)) end
 end
 for floor,items in pairs(falling350) do
  shadetree_loose1000.step(items,nil,sim or dt)
  if items[1].sleep then
   falling350[floor]=nil
   if items.rest then lay100.tip(floor,items.rest) end
  end
 end
 for _ in ipairs(lay100.step(sim or dt)) do
  local shop=shadetree_workshop and shadetree_workshop.input800 and shadetree_workshop.input800()
  if shop and shadetree_foley805 then shadetree_foley805.event(shop,"tin") end
 end
 local a=crank
 if not a then return end
 local S=a.owner
 local car=scenetree.findObjectById(a.id)
 if not car or S.bayCar~=a.id or S.data~=a.data or not S.job or S.job.ticket~=a.ticket or S.job.task
    or shadetree_workshop.input800 and shadetree_workshop.input800()~=S then
  endCrank(car)
  return
 end
 a.age=a.age+math.min(sim or dt,.25)
 a.wall=a.wall+math.min(dt,.5)
 if a.stall then
  S.bayRPM091,S.bayTime091=160,a.age -- starter circuit under load only
  if a.age>=1.7 or a.wall>=6 then endCrank(car) end
  return
 end
 -- Require two fresh running samples after release.
 if not a.release and a.age>=1.7 then
  car:queueLuaCommand("electrics.setIgnitionLevel(2)")
  a.release,a.rpm=true,nil
 end
 do
  -- Leave a running car available for a walkaround and measurements.
  if a.rpm then S.bayRPM091=a.rpm end
  S.bayTime091=a.age
  local lights=(a.diagnose and a.age%9>4) or (not a.diagnose and a.release) or false
  if a.lights~=lights then
   car:queueLuaCommand("electrics.setLightsState("..(lights and 2 or 0)..")")
   a.lights=lights
  end
  S.bayLoad091=lights and .85 or .18
  local rpm=S.bayRPM091 or 0
  local v=shadetree_service600.engine090.drive(S.job,rpm,S.bayLoad091,a.age)
  local elapsed=math.min(sim or dt,.1)
  a.speed=(a.speed or 0)+(v.fan-(a.speed or 0))*(1-math.exp(-elapsed*14))
  S.bayAngle091=((S.bayAngle091 or 0)+rpm*a.speed*elapsed*math.pi/30)%(2*math.pi)
  if v.squeal and a.age>=(a.sound or 0) then
   local dist=getCameraPosition and (getCameraPosition()-car:getPosition()):length() or 2
   if dist<15 then
    local near=1/(1+.09*dist*dist)
    if shadetree_systems.sound("beltSlip091",.52*near,1.48) and shadetree_radio900 then shadetree_radio900.heard("squeal",near) end
   end
   a.sound=a.age+5
  end
 end
 if not a.passed or a.diagnose then
  if a.age>=2.1 and a.rpm then
   a.hits=a.rpm>450 and a.hits+1 or 0
   if a.diagnose then
    a.passed=a.hits>=2
   elseif a.hits>=2 then
    local ok,msg=shadetree_service600.verify30(S.data,a.ticket,a.rpm)
    if ok then
     a.passed=true
     S.job=shadetree_service600.current(S.data)
     if shadetree_workshop.save800 and not shadetree_workshop.save800() then msg="Running. Reopen the work order to save." end
    end
    S.notice170=msg
   end
   a.rpm=nil
  end
  if (not a.passed or a.diagnose) and a.age>=a.sample then
   a.sample=a.age+.18
   car:queueLuaCommand([[
    obj:queueGameEngineLua(string.format("if shadetree_coach600 then shadetree_coach600.read30(%d,]]..a.token..[[,%.1f) end",obj:getID(),electrics.values.rpm or 0))
   ]])
  end
 end
 if a.age>=(a.diagnose and a.passed and 32 or 5) or a.wall>=(a.diagnose and 65 or 12) then
  if not a.passed then
   S.bayRetry30=a.ticket
   S.notice170="It cranked but did not catch"
  end
  endCrank(car)
 end
end
local function drop(S,k)
 if k=="bayCar" then
  if crank and crank.owner==S then endCrank(scenetree.findObjectById(crank.id)) end
  diagnosis370.release(S)
  S.bayVisual=nil;S.bayTest30=nil;S.bayFrameId=nil;S.bayRetry30=nil
 end
 if S[k] then
  local obj=scenetree.findObjectById(S[k]);S[k]=nil
  if obj and obj:getID()~=S.id and obj:getID()~=be:getPlayerVehicleID(0) and obj:getJBeamFilename()=="barstow" then obj:delete() end
 end
end
local parked
function M.restore()
 if parked then
  local v=scenetree.findObjectById(parked.id)
  if v and v:getJBeamFilename()=="barstow" then
   restore(parked,v)
   if parked.hiddenWheels then shadetree_chassis.mask(parked,true) end
  end
 end
 parked=nil
end
-- Two cars of the player's to look after. The one left behind keeps its
-- open panels and bare hubs until it is bound again.
local left184={}
function M.hold184(id)
 if parked and parked.id~=id then left184[parked.id]=parked;parked=nil end
 if not parked then parked=left184[id] end
 left184[id]=nil
end
function M.reset(id)
 sprayed160[id]=nil
 left184[id]=nil
 if scale.id==id then scale={} end
 if parked and parked.id==id then parked=nil end
end
function M.park(v,d)
 M.restore()
 M.refresh160(v,d)
 if not v or not d.vehicle600 or not d.vehicle600.panels then return end
 local issue=shadetree_undercar.blocked(d)
 if not issue and d.service.stage=="vehicle" then return end
 parked={id=v:getID(),centre=v:getPosition(),data=d}
 mask(parked,v,d.vehicle600)
 if issue and shadetree_undercar.hideBare then shadetree_undercar.hideBare(parked,v) end
end
function M.stop(S,v)
 if native350 then native350.clear(S) end
 restore(S,v)
 drop(S,"bayCar");drop(S,"parkCar")
end
local points={belt={-.046,1.63,.605},plugs={-.36,1.20,.65},battery={.510,1.818,.785},carb={0,1.20,.89},radiator={0,2.025,.77},
 bayMinus={.433,1.818,.805},bayPlus={.587,1.818,.805},bayStart={-.79,.03,1.01},
 bayAlt={-.22,1.567,.665},bayHose={.105,1.672,.765},bayUnion={.132,1.266,.833}}
M.engine090=extensions and require("stgBayView090") or dofile("mod/lua/common/stgBayView090.lua")
-- Register extra control names without giving them legacy target positions.
local controls090={}
for k,p in pairs(M.engine090.points) do
 if not points[k] then points[k]=p;controls090[k]=true end
end
local function batteryPoint(k) return k=="bayMinus" or k=="bayPlus" end
-- Flexbody coordinates refer to the JBeam rest frame. Wheel hubs move with
-- the suspension and are a poor datum for the small battery terminals.
local function bayFrame(S,car,q,start)
 if not car.getNodePosition then return q,start end
 if S.bayFrameId~=S.bayCar then
  local cfg=core_vehicle_manager.getVehicleData(S.bayCar)
  local best=math.huge
  S.bayAnchor=nil
  for _,node in pairs(cfg and cfg.vdata and cfg.vdata.nodes or {}) do
   local p=node.pos
   if p and p.x and node.cid then
    local dist=(p.x+.51)^2+(p.y+1.818)^2+(p.z-.78)^2
    if dist<best then
     best=dist
     S.bayAnchor={id=node.cid,off=vec3(p.x,p.y,-p.z)}
    end
   end
  end
  if S.bayAnchor then S.bayFrameId=S.bayCar end
 end
 local a=S.bayAnchor
 if not a then return q,start end
 local pose=quatFromDir(car:getDirectionVector(),car:getDirectionVectorUp())
 return pose,car:getPosition()+car:getNodePosition(a.id)+pose*a.off
end
for i,k in ipairs({"FL","FR","RL","RR"}) do
 local x=i%2==1 and -.86 or .86
 local y=i<=2 and 1.51 or -1.49
 points["brake"..k]={x,y,.31};points["shock"..k]={x,y,.69}
 if i<=2 then
  points["roll"..k]={x,y,.31}
  points["play"..k]={x,y+.238,.34}
  points["damp"..k]={x,y,.69}
 end
end
-- Local floor anchors shared by the car and its task light. The freight
-- shed has a rail at -1 m and stairs at +6 m. Keep the customer centered
-- in that aisle and the stored project in the adjacent gantry bay.
function M.parkingPoint(loft,k)
 if loft then return vec3(k=="bayCar" and 2.50 or -3.22,19.2,0) end
 return vec3(k=="bayCar" and 14.95 or 19.02,-.3,0)
end
-- A customer's whole car. Everything its record says is on it, hood included.
function M.visit184(car,p,q)
 local pc=jsonReadFile("vehicles/barstow/353m.pc") or {}
 pc.parts=pc.parts or {}
 local body=car.vehicle600
 upgrade(body)
 for _,field in ipairs(fields) do
  local id=body.panels[field.k]
  if field.k~="cluster" then pc.parts[field.id]=id>0 and field.parts[id].part or "" end
 end
 if panelBits(body)>0 then pc.vars=pc.vars or {};pc.vars[flag]=panelBits(body) end
 if body.panels.interior==0 then pc.parts.barstow_interior="barstow_interior" end
 if body.panels.trunk==0 or body.panels.grille==0 then pc.parts.barstow_lettering="" end
 -- The same engine package as the player's own car, so the workshop can open it.
 pc.parts.barstow_mod="stg400_installed"
 local options={config=pc,pos=p,rot=q,autoEnterVehicle=false}
 local paint=body.factory and body.factory[1]
 if paint then
  pc.paints={paint,body.factory[2] or paint,paint}
  options.paint,options.paint2,options.paint3=pc.paints[1],pc.paints[2],pc.paints[3]
 end
 local obj=core_vehicles.spawnNewVehicle("barstow",options)
 if not obj then return end
 M.refresh160(obj,{vehicle600=body})
 obj:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 return obj
end
local function park(S,k,body)
 local present=S[k] and scenetree.findObjectById(S[k])
 if present and S[k]~=S.id and present:getJBeamFilename()=="barstow" then return present end
 S[k]=nil
 local p=S.centre+S.rot*(M.parkingPoint(S.loft130,k)+vec3(0,0,.48))
 local pc=jsonReadFile("vehicles/barstow/353m.pc") or {}
 pc.parts=pc.parts or {}
 if body and body.panels then
  upgrade(body)
  for _,field in ipairs(fields) do
   local id=body.panels[field.k]
   if field.k~="cluster" then pc.parts[field.id]=id>0 and field.parts[id].part or "" end
  end

  if panelBits(body)>0 then pc.vars=pc.vars or {};pc.vars[flag]=panelBits(body) end
  if body.panels.interior==0 then pc.parts.barstow_interior="barstow_interior" end
  if body.panels.trunk==0 or body.panels.grille==0 then pc.parts.barstow_lettering="" end
 elseif k=="bayCar" then
  pc.parts.barstow_hood=""
  pc.parts.barstow_mod="stg400_installed"
  S.bayVisual=nil
 end
 local options={config=pc,pos=p,rot=S.rot,autoEnterVehicle=false}
 if k=="bayCar" and S.job and S.job.paint093 then
  local color=S.job.paint093
  options.paint={baseColor=color,metallic=.36,roughness=.42,clearcoat=.85,clearcoatRoughness=.18}
  pc.paints={options.paint}
 end
 local obj=core_vehicles.spawnNewVehicle("barstow",options)
 if obj then
  S[k]=obj:getID()
  if body then M.refresh160(obj,{vehicle600=body}) end
  if body and body.panels and body.panels.interior==0 then
   local preview={id=S[k]}
   mask(preview,obj,body)
   if body.bare then
    local tree=core_vehicle_manager.getVehicleData(S[k]).config.partsTree
    local function hideEngine(t)
     if not t then return end
     for _,m in ipairs(t.highlightMeshes or {}) do obj:setMeshAlpha(0,m,false) end
     for _,child in pairs(t.children or {}) do hideEngine(child) end
    end
    hideEngine(find(tree,"barstow_engine"))
   end
  end
  local diff=obj:getPosition()-p
  if diff:length()>1.1 and diff:length()<7 and obj.setPosition then obj:setPosition(p) end
  obj:queueLuaCommand("input.event('parkingbrake',1,1);electrics.setIgnitionLevel(0)")
 end
 return obj
end
local function stored(a,it)
 return a.owned[it.sku] and a.panels[it.key]~=it.id and not bundled(a,it.key,it.id) and not (a.loose120 and a.loose120[it.sku])
end
local function shelf(a,k,delta)
 local parts=byKey[k].parts
 local idx=a.choice[k]
 for i=1,#parts do
  if delta or i>1 then idx=(idx-1+(delta or 1))%#parts+1 end
  if stored(a,parts[idx]) then return parts[idx] end
 end
end
-- Read the same live node total as the body-work prompt. dashes mean no current reading.
local digit160={"123456","23","12457","12347","2367","13467","134567","123","1234567","123467"}
local segments160={{0,.034},{.021,.017},{.021,-.017},{0,-.034},{-.021,-.017},{-.021,.017},{0,0}}
local function readout160(S,a,base,spawn,move)
 local ok=a and scale.owner==a and S.id==scale.id and not scale.pending and scale.kg
 local n=ok and string.format("%04d",math.min(9999,math.floor(scale.kg*2.20462262+.5))) or "----"
 if S.digits160==n then return end
 S.digits160=n
 for i,x in ipairs({-.115,-.057,0,.058}) do
  local digits=ok and digit160[tonumber(n:sub(i,i))+1] or "7"
  for j,p in ipairs(segments160) do
   local k="lcd160_"..i..j
   if digits:find(tostring(j),1,true) then
    if not S.objects[k] then spawn(k,p[1]==0 and "coach160litH" or "coach160litV") end
    move(k,base+S.rot*vec3(x+p[1],-.077,1.108+p[2]),S.rot)
   elseif S.objects[k] then move(k,base-vec3(0,0,30),S.rot) end
  end
 end
end
-- In the home workshop the mounting hardware and rack belong to the
-- car, even when another system was last used. Paint and jobs stay opt-in.
local function walkup(S)
 return S.id and S.rear1000 and S.loft130 and not (S.truck700 or S.primary1000 or S.test806)
end
-- Accessories share one staging position beside the panel rack. Locate
-- presents an exact item there, scrolling browses the other stored pieces.
local function stage(a,delta)
 local list={}
 local n=1
 for _,it in ipairs(stock) do
  local g=mounts[it.key]
  if g and g.common and stored(a,it) then
   list[#list+1]=it
   if it.sku==a.rack500 then n=#list end
  end
 end
 if #list>0 then return list[(n-1+(delta or 0))%#list+1] end
end
-- The deformed carrier already includes many attached meshes. Common
-- accessories such as a plate can be absent from the captured cage.
local function captured(shape,it)
 if shape and it and it.shape500 then
  local expected=body.assemblies[it.shape500][1].mesh
  for _,f in ipairs(shape.flex) do if expected==f.mesh then return true end end
 end
end
-- Panel size with whatever is still attached to it, the middle of that box
-- in the mesh, and the same point in the car.
local function box100(a,it)
 local b=it.bounds
 if not b then
  b=shadetree_bounds1000 and shadetree_bounds1000[it.model]
  if b then return b.w,b.l,b.h,vec3(b.x,b.y,b.z+b.h*.5) end
  return
 end
 local lo,hi={},{}
 for i=1,3 do lo[i],hi[i]=b[i]-b[i+3]*.5,b[i]+b[i+3]*.5 end
 for child,n in pairs(a.pack350 and a.pack350[it.sku] or {}) do
  local x=byKey[child] and byKey[child].parts[n]
  local c=x and (x.installedBounds or x.bounds)
  if c and not child:match("^lettering") then
   for i=1,3 do lo[i],hi[i]=math.min(lo[i],c[i]-c[i+3]*.5),math.max(hi[i],c[i]+c[i+3]*.5) end
  end
 end
 local x,y,z=(lo[1]+hi[1])*.5,(lo[2]+hi[2])*.5,(lo[3]+hi[3])*.5
 return hi[1]-lo[1],hi[2]-lo[2],hi[3]-lo[3],vec3(x-b[1],y-b[2],z-b[3]),vec3(x,y,z)
end
local function body100(a,it,x,y,z,yaw,rest)
 local w,l,h=box100(a,it)
 if not w then return end
 local face=lay100.faces[it.key]
 if face and rest then w,l,h=lay100.extent(face,rest,w,l,h) end
 return {x=x,y=y,z=z,yaw=yaw*math.pi/4,w=math.max(.045,w),l=math.max(.045,l),h=math.max(.02,h),material="metal"}
end
local function room100(S,a,sku,body,reach)
 local others={car={x=0,y=-.175,z=0,w=2.06,l=5.05,h=1.43}}
 for k,v in pairs(a.loose120 or {}) do
  if k~=sku and skus[k] then others[k]=body100(a,skus[k],v[1],v[2],v[3],v[4],a.lay100 and a.lay100[k]) end
 end
 local bay=S.data.bay1000
 for key,v in pairs(bay and bay.items or {}) do if not (v.haul390 or v.trunk170 or v.road170) and S.grip10~=key then others["bay_"..key]=v end end
 local surfaces=shadetree_bay1000 and shadetree_bay1000.supports340(S)
 local ok,_,px,py=shadetree_loose1000.probe(others,surfaces,body,body.x,body.y,0,body.yaw,{stack=false})
 if ok and (px-body.x)^2+(py-body.y)^2<=(reach or 1)^2 then return px,py end
end
local function frame100(yaw) return quatFromEuler(0,0,yaw*math.pi/4) end
-- A fender with its inner panel and brace still on is as deep as it is tall.
-- It stands by itself.
local function face100(a,it)
 local face=lay100.faces[it.key]
 local w,l,h=box100(a,it)
 if not face or not w then return end
 if not face.flat and (face.axis=="x" and l or w)>h*.6 then return end
 return face
end
local function flat100(a,it,yaw)
 local face=face100(a,it)
 if not face then return end
 return face.flat and 0 or lay100.angle(face,math.pi*.5,frame100(yaw),vec3(0,0,1))
end
-- Panels an older version left standing on edge lie down once, if they fit.
local function settle100(S,a)
 if a.lay100 or not a.loose120 or not next(a.loose120) or not S.data.bay1000 then return end
 a.lay100={}
 for sku,v in pairs(a.loose120) do
  local it=skus[sku]
  local rest=it and flat100(a,it,v[4])
  local body=rest and rest~=0 and body100(a,it,v[1],v[2],v[3],v[4],rest)
  if body and room100(S,a,sku,body,.3) then a.lay100[sku]=rest end
 end
end
-- Hand to garage spot: lean on a wall behind it, else lie flat, else stand.
local function spot100(S,a,it,x,y,z,yaw)
 local face=face100(a,it)
 local w,l,h=box100(a,it)
 if not w then return end
 local function wall(px,py,pz,dx,dy) return castRayStatic(S.centre+S.rot*vec3(px,py,z+pz),S.rot*vec3(dx,dy,0),1.2) end
 if face and face.lean then
  -- A hood is taller than the shelf rail. It leans lower to go under.
  for _,tilt in ipairs(face.flat and {.24,.45,.66} or {.22}) do
  local lean=face.flat and math.pi*.5-tilt or tilt
  local _,_,tall=lay100.extent(face,lean,w,l,h)
  local hit=lay100.wall(wall,x,y,l,tall)
  if hit then
   -- Turn the panel square to the wall, painted side out into the room.
   local out=vec3(-hit[1],-hit[2],0)
   for turn=0,6,2 do
    local q=frame100(turn)
    local side=q*vec3(1,0,0)
    if math.abs(side:dot(out))>.99 then
     local rest=lay100.angle(face,lean,q,face.flat and out or vec3(0,0,1))
     local top=(lay100.spin("y",rest)*q)*vec3(face.flat and (side:dot(out)>0 and 1 or -1) or 0,0,face.flat and 0 or 1)
     local painted=(lay100.spin("y",rest)*q)*vec3(face.out[1],face.out[2],face.out[3])
     if painted:dot(out)>.5 and (face.flat or top:dot(out)<0) then
      local ex=lay100.extent(face,rest,w,l,h)
      local gap=hit[3]-ex*.5-.012
      local px,py=x+hit[1]*gap,y+hit[2]*gap
      -- Slide along the wall to the nearest gap.
      for _,n in ipairs({0,.1,-.1,.2,-.2,.3,-.3,.4,-.4,.5,-.5}) do
       local qx,qy=px+hit[2]*n,py+hit[1]*n
       local free=n==0 or math.abs((wall(qx,qy,.3,hit[1],hit[2]) or 9)-(hit[3]-gap))<.2
       local body=free and body100(a,it,qx,qy,0,turn,rest)
       if body and room100(S,a,it.sku,body,.012) then return qx,qy,turn,rest,body end
      end
     end
    end
   end
  end
  end
 end
 local rest=flat100(a,it,yaw)
 for _,r in ipairs(rest and rest~=0 and {rest,false} or {false}) do
  local body=body100(a,it,x,y,0,yaw,r or nil)
  -- Keep the edges on this side of a wall.
  local c,s=math.abs(math.cos(body.yaw)),math.abs(math.sin(body.yaw))
  local ex,ey=(body.w*c+body.l*s)*.5+.02,(body.w*s+body.l*c)*.5+.02
  for _,o in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
   local need,free=o[1]~=0 and ex or ey,wall(x,y,.12,o[1],o[2])
   if free and free<need then body.x,body.y=body.x-o[1]*(need-free),body.y-o[2]*(need-free) end
  end
  local px,py=room100(S,a,it.sku,body,r and .45 or nil)
  if px then return px,py,yaw,r or nil,body end
 end
end
-- Spare panels lean on the bare wall inside the roll-up door, tallest at the
-- back, each on the one behind it. Seats and bumpers stand along the same wall.
local WALL184=7.0
local stacks184={{-10.95,"hood","trunk","door_L","door_R"},{-9.0,"fender_L","fender_R"}}
local spots184={seat_FL={6.6,-7.5},seat_FR={6.6,-6.85},seats_R={6.62,-5.75},bumper_F={6.83,-3.7},bumper_R={6.52,-3.7}}
local function against184(face,lean)
 local out=vec3(-1,0,0)
 for turn=0,6,2 do
  local q=frame100(turn)
  local side=q*vec3(1,0,0)
  if math.abs(side.x)>.99 then
   local rest=lay100.angle(face,lean,q,face.flat and out or vec3(0,0,1))
   local r=lay100.spin("y",rest)*q
   local top=r*vec3(face.flat and (side:dot(out)>0 and 1 or -1) or 0,0,face.flat and 0 or 1)
   local painted=r*vec3(face.out[1],face.out[2],face.out[3])
   if painted:dot(out)>.5 and (face.flat or top:dot(out)<0) then return turn,rest end
  end
 end
end
local function spare184(a,staged)
 local out={}
 for _,row in ipairs(stacks184) do
  local list={}
  for i=2,#row do
   local it=shelf(a,row[i])
   local w,l,h=nil,nil,nil
   if it then w,l,h=box100(a,it) end
   if w then
    local face=face100(a,it)
    local tall,thick=h,w
    if face and face.flat then tall,thick=w,h end
    list[#list+1]={it=it,face=face,tall=tall,thick=thick}
   end
  end
  table.sort(list,function(b,c)
   if (b.face~=nil)~=(c.face~=nil) then return b.face~=nil end
   if b.tall~=c.tall then return b.tall>c.tall end
   return b.it.sku<c.it.sku
  end)
  local tilt=.2
  local s,c=math.sin(tilt),math.cos(tilt)
  local foot
  for _,p in ipairs(list) do
   local turn,rest
   if p.face then turn,rest=against184(p.face,p.face.flat and math.pi*.5-tilt or tilt) end
   if turn then
    foot=foot or p.tall*s+.015
    out[p.it.sku]={WALL184-foot+p.tall*s*.5-p.thick*c*.5,row[1],0,turn,rest=rest}
    foot=foot+p.thick/c+.02
   else
    -- Too deep to lean, like a fender with its inner panel. It stands.
    foot=(foot or .02)+.02
    out[p.it.sku]={WALL184-foot-p.thick*.5,row[1],0,0}
    foot=foot+p.thick
   end
  end
 end
 local turn=(frame100(2)*vec3(0,1,0)).x<0 and 2 or 6
 for k,p in pairs(spots184) do
  local it=mounts[k] and shelf(a,k)
  if it then out[it.sku]={p[1],p[2],0,turn} end
 end
 if staged then
  local w,l=box100(a,staged)
  out[staged.sku]={math.min(6.7,WALL184-.06-math.max(w or .4,l or .4)*.5),-12.4,0,0,rest=flat100(a,staged,0) or nil}
 end
 return out
end
local function trestle(S,spawn,move,t)
 if shadetree_scale160 then shadetree_scale160.floor(S,spawn,move) end
 local a=S.data and S.data.vehicle600
 local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 local function rackAt(x,y,z)
  if S.loft130 then x=x-1.93;y=y+.87 end
  return at(x,y,z)
 end
 if not S.loft130 and not S.objects.rack600 then spawn("rack600");move("rack600",rackAt(-2.99,-5.79,0),S.rot) end
 if not S.loft130 and not S.objects.coach120scale then spawn("coach120scale");move("coach120scale",rackAt(-2.17,-5.87,0),S.rot) end
 if shadetree_scale160 and not S.loft130 then readout160(S,a,rackAt(-2.17,-5.87,0),spawn,move) end
 if not a or not a.panels then return end
 upgrade(a)
 local work=t and (S.coach or walkup(S)) and (a.mode or 1)==1
 local held=S.coach and S.coach.held
 settle100(S,a)
 S.boxes100=t and {} or S.boxes100
 if work then
  if held then t.store120=S.loft130 and at(6.55,-10.2,.75) or rackAt(-2.99,-5.79,.73)
  else t.scale120=S.loft130 and shadetree_scale160 and shadetree_scale160.button184(S) or rackAt(-2.17,-5.94,1.11) end
 end
 local staged=stage(a)
 local spares=S.loft130 and spare184(a,staged) or {}
 local attached={}
 for k,g in pairs(mounts) do
  local display=g.common and staged or shelf(a,k)
  for _,it in ipairs(byKey[k].parts) do
   local key="loose120_"..it.sku
   local floor=a.loose120 and a.loose120[it.sku]
   local slot=floor and key or "rack6_"..k
   local spare=not floor and display==it and spares[it.sku]
   floor=floor or spare
   local pos,q,tip
   if held==it.sku then
    -- Keep the centre of the pick ray free, with long panels edge-on.
    local eye,f=core_camera.getPosition(),core_camera.getForward()
    local cam=quatFromDir(f,vec3(0,0,1))
    pos=eye+cam*vec3(.47,.95,-.44)-vec3(0,0,g.mid)
    q=quatFromEuler(0,0,(S.coach.yaw or 0)*math.pi/4)*S.rot
    if k=="hood" or k=="trunk" then
     q=quatFromEuler(0,math.pi/2,(S.coach.yaw or 0)*math.pi/4)*cam
    end
   elseif floor then
    local fall=falling350[floor]
    pos=at(floor[1],floor[2],floor[3]+(fall and fall[1].z or 0))
    q=quatFromEuler(0,0,floor[4]*math.pi/4)*S.rot
    if work and not held and not fall then t[slot]=pos+vec3(0,0,g.mid) end
    local rest,face=spare and spare.rest or a.lay100 and a.lay100[it.sku],lay100.faces[k]
    local w,l,h,mid,ref=box100(a,it)
    if w then
     local moving=fall or lay100.tipping(floor)
     tip={w=w,l=l,h=h,mid=mid,ref=ref,q=q,c=pos+vec3(0,0,h*.5)}
     if rest and face then
      local now=fall and 0 or lay100.now(floor,rest)
      tip.c=pos+lay100.centre(face,now,rest,q,w,l,h)
      tip.q=lay100.spin(face.axis,now)*q
      tip.on=true
     end
     if work and not held and not moving then S.boxes100[slot]=tip;if tip.on then t[slot]=tip.c end end
     if tip.on then q=tip.q;pos=tip.c-q*mid else tip=nil end
    end
   elseif display==it then
    local p=rackAt(unpack(g.rack))
    if g.common and it.bounds then p=p+vec3(0,0,it.bounds[6]/2-g.rack[3]+.025) end
    q=S.rot
    pos=p-vec3(0,0,g.mid)
    if k=="hood" or k=="trunk" then
     q=quatFromEuler(0,math.pi/2,0)*S.rot
     pos=p-q*vec3(0,0,g.mid)
     if k=="trunk" then pos=pos+vec3(0,0,.316) end
    end
    if work and not held then
     t["rack6_"..k]=p
    end
   end
   if pos then
    local shape=a.shapes350 and a.shapes350[it.sku]
    local shown,assemblyOrigin
    if S.id and t and shape then
     local ref=floor and not (held==it.sku) and shape.base or shape.center
     local target=held==it.sku and pos+vec3(0,0,g.mid) or floor and pos or rackAt(unpack(g.rack))
     local pick=not held and slot
     if tip then target,ref=tip.c,tip.ref and {tip.ref.x,tip.ref.y,tip.ref.z} or shape.center end
     assemblyOrigin=target-q*vec3(unpack(ref))
     shown=display350(S,a,it,shape,assemblyOrigin,q,pick)
     if work and floor and not tip and not held and not falling350[floor] then t[slot]=target+vec3(0,0,shape.center[3]-shape.base[3]) end
    end
    if not shown then
     local original=showroom and it.shape500
     if original then
      if held==it.sku then pos=pos+vec3(0,0,g.mid)
      elseif tip then pos=tip.c-q*tip.mid
      elseif floor then
       pos=pos+vec3(0,0,it.bounds[6]/2)
       if work and not held and not falling350[floor] then t[slot]=pos end
      else
       pos=rackAt(unpack(g.rack))
       if g.common then pos=pos+vec3(0,0,it.bounds[6]/2-g.rack[3]+.025)
       elseif not (k=="hood" or k=="trunk") then pos=pos+vec3(0,0,it.bounds[6]/2-g.mid) end
       if work and not held then t["rack6_"..k]=pos end
      end
     end
     local bounds=it.bounds
     if original then assemblyOrigin=pos-q*vec3(bounds[1],bounds[2],bounds[3]) end
     if not S.objects[key] then spawn(key,original or it.model) end
     move(key,pos,q)
    elseif S.objects[key] then move(key,at(0,0,-42),S.rot) end
    if showroom and assemblyOrigin and a.pack350 then
     for child,n in pairs(a.pack350[it.sku] or {}) do
      local extra=byKey[child].parts[n]
      if extra.installedBounds and not (shown and captured(shape,extra)) then
       local id="packed500_"..extra.sku
       attached[id]=true
       local b=extra.installedBounds
       if not S.objects[id] then spawn(id,extra.mounted500) end
       move(id,assemblyOrigin+q*vec3(b[1],b[2],b[3]),q)
      end
     end
    end
   elseif S.objects[key] then move(key,at(0,0,-42),S.rot) end
  end
 end
 for id in pairs(S.packed500 or {}) do
  if not attached[id] and S.objects[id] then move(id,at(0,0,-42),S.rot) end
 end
 S.packed500=attached
end
-- The live car remains intact during wrenching. Releasing a hinge pivots
-- the visible panel around the remaining bolts. Keep the latch, collision
-- and wheel state untouched until the normal workshop configuration sync.
local function capture350(S,a,it)
 local p=S.pose350 and S.pose350[it.key]
 if not p or p.it~=it or not p.car or not p.car.getNodePosition then return end
 local exclude={}

 for _,f in ipairs(fields) do if f.parent==it.key and a.panels[f.k]==0 then exclude[f.id]=true end end
 local ok,shape=pcall(carrier().capture,p.car,S.nodeData120,S.slots120[it.key],p.q,p.anchor,exclude)
 if ok then return shape end
 if log then log("W","Shadetree","Cannot capture "..it.sku.." "..tostring(shape)) end
end
-- Carry a dent through a frame pull and across a save, just like a takeoff.
function M.snapshot410(s,a,x)
 for k,n in pairs(x) do
  local it=mounts[k] and byKey[k].parts[n]
  if it and not (a.shapes350 and a.shapes350[it.sku]) then
   local shape=capture350(s,a,it)
   if shape then a.shapes350=a.shapes350 or {};a.shapes350[it.sku]=shape;s.coachChanged=true end
  end
 end
end
local function hanging350(S,a,it,g,pose,point)
 local k=it.key
 local row=a.fasteners120 and a.fasteners120[k]
 if not row or quick(it) or not S.pose350[k] or not (k=="hood" or k=="trunk" or k:match("^door_")) then return end
 local last=#row/2
 local left,right=false,false
 for i,n in ipairs(row) do
  if n>0 then
   if i<=last then left=true else right=true end
  end
 end
 if left and right then return end
 local shape=S.cages350[it.sku]
 if shape==nil then
  shape=capture350(S,a,it) or false
  S.cages350[it.sku]=shape
 end
 if not shape then return end
 local pivot=point(g.bolts[left and 1 or last+1],true,pose)
 local tilt=k:match("^door_") and quatFromEuler(-.062,0,0) or quatFromEuler(0,left and -.044 or .044,0)
 local twist=pose:inversed()*tilt*pose
 local c=shape.nodes[shape.anchor]
 local anchor=point(g.center,true)
 local shift=not left and not right and vec3(0,0,-.034) or vec3(0,0,0)
 if not left and not right then twist=quatFromEuler(0,0,0) end
 local q=pose*twist
 local pos=pivot+twist*(anchor-pivot)+shift
 if display350(S,a,it,shape,pos-q*vec3(-c[1],-c[2],c[3]),q,not left and not right and k) then
  return {pos=pos,pivot=pivot,twist=twist,q=q,shift=shift}
 end
end
-- Native meshes that have been removed are hidden by mask(). A newly
-- fitted part may not exist on this vehicle until the next native respawn.
-- On an empty socket, prop the refitted panel open until secure. The
-- panel, pick point and fasteners must all follow the same hinge frame.
local function propped350(k)
 if k=="hood" then return vec3(0,.78,.915),quatFromEuler(-.98,0,0) end
 if k=="trunk" then return vec3(0,-2.13,.99),quatFromEuler(1.1,0,0) end
 if k:match("^door_") then
  local side=k=="door_R" and 1 or -1
  return vec3(side*.94,.52,.58),quatFromEuler(0,0,-side*.94)
 end
end
local function panels(S,v,a,t,start,spawn,move,bodyRot)
 local work=(S.coach or walkup(S)) and (a.mode or 1)==1
 local held=work and S.coach and skus[S.coach.held]
 local data=core_vehicle_manager.getVehicleData(S.id)
 if S.nodeData120~=data then
  S.nodeData120=data;S.nodes120={};S.slots120={}
  for _,n in pairs(data.vdata and data.vdata.nodes or {}) do if n.name then S.nodes120[n.name]=n.cid end end
  for k in pairs(mounts) do S.slots120[k]=find(data.config.partsTree,byKey[k].id) end
 end
 if S.nodes120.b3r then start=v:getPosition()+v:getNodePosition(S.nodes120.b3r)-bodyRot*vec3(.31,-.1,.22) end
 -- Follow actual hinge swing using the relative rest-to-current rotation.
 -- Node coordinates in the vehicle file are left/back/up. Comparing two
 -- frames cancels the Barstow's built-in slope, preserving local stand-off.
 local function frame(k,native)
  if not native or k~="hood" and k~="trunk" and not k:match("^door_") then return bodyRot end
  local function delta(a,b,rest)
   local i,j=S.nodes120[a],S.nodes120[b]
   if not i or not j then return end
   if rest then
    local ni,nj=data.vdata.nodes[i],data.vdata.nodes[j]
    if not ni or not ni.pos or not nj or not nj.pos then return end
    local p=vec3(ni.pos)-vec3(nj.pos)
    return vec3(-p.x,-p.y,p.z)
   end
   return v:getNodePosition(i)-v:getNodePosition(j)
  end
  local function orientation(rest)
   local x,y,z
   if k=="hood" then
    x=delta("h1rr","h1ll",rest);y=delta("h3ll","h1ll",rest)
   elseif k=="trunk" then
    x=delta("t1rr","t1ll",rest);y=delta("t1ll","t2ll",rest)
   elseif k:match("^door_") then
    local c=k:sub(-1):lower()
    y=delta("d4"..c,"d5"..c,rest);z=delta("d7"..c,"d4"..c,rest)
   end
   if not y or y:length()<.04 then return end
   if x then z=x:cross(y) end
   if not z or z:length()<.01 then return end
   return quatFromDir(y:normalized(),z:normalized())
  end
  local q=orientation(false)
  local base=q and orientation(true)
  if not base then return bodyRot end
  return base:inversed()*q
 end
 local function point(b,native,pose)
  local cid=native and b[4] and S.nodes120[b[4]]
  if cid and not b.id then return v:getPosition()+v:getNodePosition(cid) end
  if cid then
   local n=data.vdata.nodes[cid]
   if n and n.pos and n.pos.x then
    local off=vec3(b[1]+n.pos.x,b[2]+n.pos.y,b[3]-n.pos.z)
    if off:length()<.20 then return v:getPosition()+v:getNodePosition(cid)+(pose or bodyRot)*off end
   end
  end
  return start+bodyRot*vec3(b[1],b[2],b[3])
 end
 local hidden=S.centre-vec3(0,0,42)
 -- Gate both the rendered bolt and its aim target. A closed panel must
 -- never accept wrench input through its paint. A just-refitted carry model
 -- may have no native hinge yet, so keep that mounting hardware serviceable.
 local function swung(a,b,side)
  local i,j=S.nodes120[a],S.nodes120[b]
  if not i or not j then return true end
  local span=v:getNodePosition(i)-v:getNodePosition(j)
  return math.abs(span:dot(bodyRot*side))>.17
 end
 local hoodOpen=a.panels.hood==0 or not S.nodes120.h1ll or not S.nodes120.h6ll or
  swung("h6ll","h1ll",vec3(0,0,1))
 -- Seat feet are on the floor in this same live body frame. The static
 -- room ray cannot see the firewall, roof, door glass or moving doors.
 local trunkOpen=true
 local cabin={origin=start,q=bodyRot}
 S.cabin140=cabin
 S.pose350={}
 S.cages350=S.cages350 or {}
 local sag,parents={},{}
 for _,field in ipairs(fields) do
  local k,g=field.k,mounts[field.k]
  if g then
  local current=field.parts[a.panels[k]]
  local slot=S.slots120[k]
  if current and fitBody(a.panels,k,current.id) then current=nil end
  local native=current and slot and slot.chosenPartName==current.part and not standin(a,k)
  if native and current.seat then
   local seat=find(slot,"race_"..k)
   native=seat and seat.chosenPartName==current.seat
  end
  if work and (not held and current or held and held.key==k) or S.coach and (a.mode==2 or a.mode==4) and painted(current) then t[k]=point(g.center,native) end
  local pose=frame(k,native)
  local origin
  if current and not native and (showroom and current.shape500 or a.shapes350 and a.shapes350[current.sku]) and missing(a,g,3)>0 then
   local pivot,swing=propped350(k)
   if pivot then
    pose=swing*bodyRot
    origin=start+bodyRot*pivot-pose*pivot
    local c=g.center
    if t[k] then t[k]=origin+pose*vec3(c[1],c[2],c[3]) end
   end
  end
  if native and g.center[4] and S.nodes120[g.center[4]] then
   S.pose350[k]={it=current,car=v,q=pose,anchor=S.nodes120[g.center[4]]}
  elseif native and (k:match("^bumper_") or k=="grille") then S.pose350[k]={it=current,car=v,q=pose} end
  local slant=native and hanging350(S,a,current,g,pose,point)
  if slant then
   sag[k]=true
   if t[k] then t[k]=slant.pos end
  end
  if not current or not a.fasteners120 or not a.fasteners120[k] or missing(a,g,3)==0 then
   if current then S.cages350[current.sku]=nil end
  end
  -- Read the parent's frame only after resolving its swing or droop.
  -- This keeps a mirror, window or badge under the cursor on an open panel.
  local parent=parents[field.parent]
  if parent then
   pose,origin=parent.pose,parent.origin
   local c=g.center
   if t[k] then t[k]=origin+pose*vec3(c[1],c[2],c[3]) end
   if parent.standin then native=captured(parent.shape,current) end
  end
  if current and (k=="trunk" or k=="hood" or k:match("^door_") or k:match("^fender_") or k:match("^bumper_")) then
   local c=g.center
   local orientation=slant and slant.q or pose
   local root=origin or start
   if slant or native and c[4] and S.nodes120[c[4]] then
    -- From where that node sits on a straight car, not from the part's middle.
    -- The bumper nodes are 93 and 43 mm lower, lamps and plate hung too low.
    local n=data.vdata.nodes[S.nodes120[c[4]]]
    local rest=n and n.pos and n.pos.x and vec3(-n.pos.x,-n.pos.y,n.pos.z)
    if not rest or (rest-vec3(c[1],c[2],c[3])):length()>.2 then rest=vec3(c[1],c[2],c[3]) end
    root=(slant and slant.pos or point(c,true))-orientation*rest
   end
   parents[k]={pose=orientation,origin=root,standin=not native or slant,
    shape=slant and S.cages350[current.sku] or a.shapes350 and a.shapes350[current.sku]}
  end
  for _,it in ipairs(byKey[k].parts) do
   local id="mounted120_"..it.sku
   if current==it and not native then
    local p=origin and origin+pose*vec3(g.center[1],g.center[2],g.center[3]) or point(g.center)
    local q=pose
    if k=="bumper_R" then q=quatFromEuler(0,0,math.pi)*q end
    local offset=({hood={0,0,.083},trunk={0,-.14,.31},bumper_F={0,.008,.094},bumper_R={0,.024,.078},
      seat_FL={0,-.19,.47},seat_FR={0,-.19,.47},seats_R={0,-.18,.41},fender_L={-.034,.086,.428},fender_R={.034,.086,.428}})[k]
    if it.factor and k:match("^fender_") then offset[3]=.441 end
    if it.factor and k=="trunk" then offset[3]=.300 end
    local shape=a.shapes350 and a.shapes350[it.sku]
    local c=shape and shape.nodes[shape.anchor]
    if c and display350(S,a,it,shape,origin or (g.center[4] and p-pose*vec3(-c[1],-c[2],c[3]) or start),pose) then
     if S.objects[id] then move(id,hidden,S.rot) end
    else
     if parents[k] then parents[k].shape=nil end
     if showroom and it.mounted500 then
      local b=it.installedBounds
      if not S.objects[id] then spawn(id,it.mounted500) end
      move(id,(origin or start)+pose*vec3(b[1],b[2],b[3]),pose)
     else
      if not S.objects[id] then spawn(id,it.model) end
      move(id,p-q*(offset and vec3(unpack(offset)) or vec3(0,0,g.mid)),q)
     end
    end
   elseif S.objects[id] then move(id,hidden,S.rot) end
  end
  if k:match("^door_") then
   local side=k:sub(-1)
   local node=side:lower()
   cabin[side]=not current or origin~=nil or native and S.nodes120["d6"..node] and S.nodes120["d4"..node]
      and swung("d6"..node,"d4"..node,vec3(1,0,0))
  end
  local access=work and current and not held
  if k=="trunk" and native and S.nodes120.t1ll and S.nodes120.t2ll and S.nodes120.t1rr then
   trunkOpen=math.abs((pose*vec3(0,1,0)):dot(bodyRot*vec3(0,0,1)))>.19
  end
  local underside=g.underside or k=="hood" or k=="trunk" or k:match("^bumper_")
  if access then
   if k:match("^fender_") or k:match("^brace_") or k:match("^innerfender_") or k=="grille" or k=="subframe_brace_F" or k=="hood" and native then access=hoodOpen
   elseif k=="spoiler" then access=trunkOpen
   elseif k:match("^doorpanel_") then access=(cabin[k:sub(-1)] or not S.nodes120["d6"..k:sub(-1):lower()]) and true or false
   elseif k=="trunk" and native and S.nodes120.t1ll and S.nodes120.t2ll and S.nodes120.t1rr then
    access=math.abs((pose*vec3(0,1,0)):dot(bodyRot*vec3(0,0,1)))>.19
   elseif native and k:match("^door_") then
    local side=k:sub(-1):lower()
    access=swung("d6"..side,"d4"..side,vec3(1,0,0))
   end
  end
  local list=pins(g,a.panels[k])
  if g.sets then
   -- A variant with fewer fixings leaves none of the old ones hanging in the air.
   for i=1,8 do
    local id="pin120_"..k..i
    if not list[i] and specs[id] then
     if S.objects[id] then move(id,hidden,S.rot) end
     if S.objects["mount291_"..id] then move("mount291_"..id,hidden,S.rot) end
    end
   end
  end
  for i,b in ipairs(list) do
   local model="retainer160_"..b.id
   if S.objects[model] and (not access or not quick(current)) then move(model,hidden,S.rot) end
   local plate="mount291_"..b.id
   if access then
    local n=level(a,g,i)
    local axis=pose*vec3(b[5] or 0,0,underside and -1 or b[5] and 0 or 1)
    local mount=quatFromEuler(underside and math.pi or 0,-(b[5] or 0)*math.pi/2,0)*pose
    if b.n then
     axis=pose*vec3(b.n[1],b.n[2],b.n[3])
     mount=quatFromDir(pose*vec3(b.u[1],b.u[2],b.u[3]),axis)
    end
    local q=quatFromEuler(0,0,n*1.75)*mount
    local anchor=origin and origin+pose*vec3(b[1],b[2],b[3]) or point(b,native,pose)
    if slant and n==0 then
     anchor=slant.pivot+slant.twist*(anchor-slant.pivot)+slant.shift
     axis=slant.twist*axis
     mount=mount*slant.twist
     q=quatFromEuler(0,0,n*1.75)*mount
    end
    if b.foot then
     if not S.objects[plate] then spawn(plate,b.foot) end
     move(plate,anchor,mount)
    elseif b.n then
     if S.objects[plate] then move(plate,hidden,S.rot) end
    elseif underside or b[5] then
     if not S.objects[plate] then spawn(plate,k=="hood" and "hoodLeaf291" or "panelLeaf291") end
     move(plate,anchor,mount)
    end
    if k:match("^seat") then
     local key="foot"..b.id
     if not S.objects[key] then spawn(key,"coach120foot") end
     move(key,anchor,quatFromEuler(0,0,b[2]>0 and math.pi or 0)*pose)
    end
    if quick(current) then
     if S.objects[b.id] then move(b.id,hidden,S.rot) end
     if not S.objects[model] then spawn(model,"retainer160") end
     local p=anchor+axis*(n==3 and 0 or .021)
     move(model,p,quatFromEuler(0,0,n==3 and 0 or math.pi/2)*mount)
     t[b.id]=p+axis*.018
    else
     local p=anchor+axis*((3-n)*.007)
     t[b.id]=p+axis*.009
     if not S.objects[b.id] then spawn(b.id,b.m or "coach120fastener") end
     move(b.id,p,q)
    end
   else
    if S.objects[b.id] then move(b.id,hidden,S.rot) end
    if S.objects[plate] then move(plate,hidden,S.rot) end
    if S.objects["foot"..b.id] then move("foot"..b.id,hidden,S.rot) end
   end
  end
  end
 end
 local changed=false
 for k in pairs(mounts) do if sag[k]~=(S.sag350 and S.sag350[k]) then changed=true end end
 S.sag350=sag
 if changed then mask(S,v,a) end
 if native350 then native350.sweep(S) end
 return start
end
function M.static(S,spawn,move,t)
 trestle(S,spawn,move,t)
 if not S.loft130 and not S.objects.serviceBays600 then spawn("serviceBays600");move("serviceBays600",S.centre,S.rot) end
end
-- Names the customer car from across the shop and clears once you reach it.
local function signpost(S,car)
 if not S.job or S.tools or S.computer or not debugDrawer or not debugDrawer.drawTextAdvanced then return end
 local p=car:getPosition()
 local far=(p-core_camera.getPosition()):length()
 if far<4 or far>60 then return end
 debugDrawer:drawTextAdvanced(p+vec3(0,0,1.9),string.format("BAY 2   /   %s   /   %s   /   %d m",S.job.name,
  S.job.ready and (S.job.onRig and "Lower car" or "Ready to hand back") or S.job.vehicle,math.floor(far)),ColorF(1,.89,.52,1),true,false,ColorI(12,18,24,210))
end
function M.position(S,v,spawn,move)
 local d,a=S.data,S.data.vehicle600
 -- A new career can reach the car before ever opening the body shop.
 if walkup(S) and not (a and a.panels) then a=M.ensure(d) end
 local function at(x,y,z) return S.centre+S.rot*vec3(x,y,z) end
 local t={};S.coachTargets=t
 if not S.road170 then M.static(S,spawn,move,t) end
 if a and a.panels then
  upgrade(a)
  if not S.road170 and (S.coachChanged or scale.owner~=a or scale.id~=S.id) then requestScale(S,v,a) end
  if S.coachChanged or not S.coachMask then mask(S,v,a) end
  if not S.road170 and due(a,d)>0 then
   local pallet=S.loft130 and shadetree_delivery170 and shadetree_delivery170.origin
   -- The body carton is centered about its pivot, unlike the bottom-origin loose boxes.
   t.parcel=pallet and at(pallet.x-1.12,pallet.y,pallet.z+.177) or at(S.loft130 and 4.31 or 2.76,-3.32,S.loft130 and 1.14 or 1.06)
   if not S.objects.carton then spawn("carton") end
   move("carton",t.parcel,S.rot)
  elseif S.objects.carton then move("carton",at(0,0,-35),S.rot) end
  local hubs=shadetree_chassis.hubs(S)
  -- The garage frame stays level. Hardware and hinge access follow
  -- the moving body, even with only one corner supported.
  local bodyRot=v.getDirectionVector and v.getDirectionVectorUp and quatFromDir(v:getDirectionVector(),v:getDirectionVectorUp()) or S.rot
  local start=#hubs==4 and (hubs[1]+hubs[2])*.5-bodyRot*vec3(0,1.38,.30) or S.centre
  start=panels(S,v,a,t,start,spawn,move,bodyRot) or start
  if S.coach then
   if a.mode==3 then t.bench=at(S.loft130 and 4.46 or 3.03,-3.32,S.loft130 and .90 or .82)
   elseif a.mode~=2 and a.mode~=4 then
    for _,f in ipairs(fields) do
     if not mounts[f.k] and not t[f.k] and not S.coach.held and not bundled(a,f.k)
       and (not f.parent or a.panels[f.parent]>0) and (a.panels[f.k]>0 or a.owned[f.k..a.choice[f.k]]) then t[f.k]=start+bodyRot*vec3(f.x,f.y,f.z) end
    end
   end
  end
 end
 if S.road170 then S.job=nil;S.bayMount090=nil;return end
 if not S.bayScan or S.bayData~=d or S.bayScan<=0 then
  S.bayScan=24;S.bayData=d
  S.job=shadetree_service600.current(d)
  local car=shadetree_ownership600.list(d)[1]
  if S.job then park(S,"bayCar") else drop(S,"bayCar") end
  if S.parkedNumber~=(car and car.id) then drop(S,"parkCar");S.parkedNumber=car and car.id end
  if car then park(S,"parkCar",d.business.motor600.cars[1].vehicle600) else drop(S,"parkCar") end
 end
 S.bayScan=S.bayScan-1
 S.bayMount090=nil
 local customerPose,customerOrigin
 local cornerCar,cornerHubs,cornerQ
 if S.bayCar and S.bayCar~=S.id then
  local car=scenetree.findObjectById(S.bayCar)
  if car and car:getJBeamFilename()~="barstow" then car=nil end
  if car then
   signpost(S,car)
   if S.job and shadetree_installed and shadetree_installed.customer then
    local state=S.job.phase or 0
    for _,r in ipairs(S.job.faults) do state=state*8+r.step+(r.clip and 4 or 0) end
    if S.job.physical090 then state=M.engine090.signature(S.job) end
    if S.bayVisual~=state and shadetree_installed.customer(car,S.job) then S.bayVisual=state end
   end
  end
  if car and (S.coach or walkup(S)) and not (S.coach and S.coach.held) then
   -- Tilt follows the raised body. Each corner keeps its own live hub.
   local q=quatFromDir(car:getDirectionVector(),car.getDirectionVectorUp and car:getDirectionVectorUp() or vec3(0,0,1))
   local hubs=shadetree_chassis.hubs({id=S.bayCar,rot=q})
   local start=#hubs==4 and (hubs[1]+hubs[2])*.5-q*vec3(0,1.53,.30) or car:getPosition()
   local pose,origin=bayFrame(S,car,q,start)
   customerPose,customerOrigin=pose,origin
   if S.job then S.bayMount090=origin+pose*vec3(0,1.2,.75) end
   cornerCar,cornerHubs,cornerQ=car,hubs,q
   local terminals=false
   for _,r in ipairs(S.job and S.job.faults or {}) do
    if r.id=="battery" and r.seen and not r.done then terminals=true end
   end
   local job=S.job
   local sample=S.test370
   if job and job.axle370 and sample and sample.customer and not job.task and not S.computer and not S.tools then
    local h=hubs[sample.index]
    if h and (core_camera.getPosition()-h):length()<3 then diagnosis370.draw(S,h,q) end
   end
   local function addPoint(k)
    if not job then return false end
    if controls090[k] or job.physical090 and M.engine090.points[k] then return false end
    if job.brake080 then return k==job.task end
    if k=="bayStart" then return job.live30 end
    local test=k:match("^roll") or k:match("^play") or k:match("^damp")
    if job.axle370 then
     if not test then return false end
     return not job.task or k:sub(-2)==job.task:sub(-2)
    elseif test then return false end
    if k=="bayMinus" and job.live30 then return true end
    if k:sub(1,3)=="bay" then
     if job.live30 then return job.op and job.op[1]==k end
     return terminals and batteryPoint(k)
    end
    return true
   end
   for k,p in pairs(points) do
    if addPoint(k) then
     local corner=({FL=1,FR=2,RL=3,RR=4})[k:sub(-2)]
     if corner and hubs[corner] then
      local side=corner%2==1 and -1 or 1
      local dy,dz=0,k:sub(1,5)=="shock" and .36 or 0
      if job.axle370 then
       local opened=job.phase and job.phase>1
       if k:match("^play") then
        if opened then
         dy,dz=.108,job.task:match("^damp") and -.07 or 0
        else dy,dz=.245,.045 end
       elseif k:match("^damp") then dz=opened and .231 or .39 end
      end
      t[k]=hubs[corner]+q*vec3(side*.095,dy,dz)
     else
      t[k]=origin+pose*vec3(unpack(p))
     end
    end
   end
  end
 end
 if shadetree_service600.dead119 then shadetree_service600.dead119(S,cornerCar or S.bayCar and scenetree.findObjectById(S.bayCar),.02) end
 if S.job and S.job.physical090 or S.bayEngineDraw090 then
  M.engine090.project(S,spawn,move,customerPose,customerOrigin,t)
 end
 if wear513 then wear513.customer(S,spawn,move,customerPose,customerOrigin) end
 local carb=shadetree_metering900 and shadetree_metering900.rebuild065
 if carb and (S.cbCustomer080 or S.job and S.job.carb080) then
  carb.projectCustomer(S,spawn,move,customerPose,customerOrigin)
 end
 local running=shadetree_service600 and shadetree_service600.running090
 if running and (S.job and S.job.physical090 or S.maskRunning090 or S.targetsRunning090 or S.hardwareRunning090) then
  local car=cornerCar or S.bayCar and scenetree.findObjectById(S.bayCar)
  running.project(S,spawn,move,car,cornerHubs,cornerQ,t)
 end
 local brake=shadetree_service600 and shadetree_service600.brake080
 if brake and ((S.job and S.job.brake080) or S.cornerMask080 or S.bayHardware080) then
  local car=cornerCar or S.bayCar and scenetree.findObjectById(S.bayCar)
  brake.project(S,spawn,move,car,cornerHubs,cornerQ,t)
 end
end
-- Bouncing a corner is done from outside, at the arch. Its point sits behind
-- the inner fender, so it must not answer for things under the hood.
local function reach119(t,k,e)
 local p,s=k:match("^(shock)(F[LR])$")
 if not p then p,s=k:match("^(damp)(F[LR])$") end
 local other=p and t[p..s:sub(1,1)..(s:sub(2)=="L" and "R" or "L")]
 if not other then return true end
 local out=t[k]-other
 return (e-t[k]):dot(out:normalized())>-.25
end
M.reach119=reach119
local dash186={interior=true,steer=true,shiftlight=true,cluster=true}
local function cabinReach(S,key,e,p)
 local id=specs[key] and specs[key].key or key
 -- Screws in the dash are for someone in the car or leaning in at an open door.
 if not id:match("^seat") and not (specs[key] and dash186[id]) then return true end
 local c=S.cabin140
 if not c or (p-e):length()>2 then return false end
 local x,y,z=c.q*vec3(1,0,0),c.q*vec3(0,1,0),c.q*vec3(0,0,1)
 local a,b=e-c.origin,p-c.origin
 local side=a:dot(x)<0 and -1 or 1
 local outside=side*a:dot(x)
 if outside<=.86 then
  -- Leaning through a door can put the camera inside the cabin.
  return a:dot(y)<.455 and a:dot(y)>-1.45 and a:dot(z)>.27 and a:dot(z)<1.34
 end
 if not c[side<0 and "L" or "R"] then return false end
 local through=a+(b-a)*((outside-.86)/(outside-side*b:dot(x)))
 local fore,height=through:dot(y),through:dot(z)
 return fore>-.86 and fore<.45 and height>.27 and height<1.33
end
local function find186(S,e,f)
 local t=S.coachTargets or {}
 S.bayLug080=nil
 S.hitRunning090,S.tireHit141=nil,nil
 -- The opposite wheel can be directly behind the V8 from a fender lean.
 -- Only give first refusal to an actual engine contact in this close view.
 if S.lean105 and S.bayMount090 and S.bayEngineTargets090 and (e-S.bayMount090):length()<1.5 then
  local near=M.engine090.target(S,e,f)
  if near then return near end
 end
 if S.targetsRunning090 and S.job and S.job.physical090 then
  local point=shadetree_service600.running090.target(S,e,f)
  if point then return point end
 end
 if S.bayLugs080 and S.job and S.job.brake080 then
  local nut=shadetree_service.aim(S,e,f,S.bayLugs080,.021)
  if nut then S.bayLug080=tonumber(nut:sub(-1));return S.job.task end
 end
 -- Small hardware wins over the broad panel face. After the last turn
 -- the whole assembly is the pickup target, including overlapping trim.
 if S.bayEngineTargets090 then
  local engine=M.engine090.target(S,e,f)
  if engine then return engine end
 end
 -- Filter before either radius is scored, for walk-up, HUD and wrench.
 local rest={}
 for k,p in pairs(t) do
  local side=k:match("^brake([FR][LR])$")
  local open=side and S.job and S.job.running090 and S.job.running090[side]
  if not (open and open.wheelOff) and (not S.bayEngineTargets090 or not S.bayEngineTargets090[k] and reach119(t,k,e)) and cabinReach(S,k,e,p) then rest[k]=p end
 end
 t=rest
 local hit=shadetree_service.aim(S,e,f,t,.065)
 local parent=hit and (byKey[hit] or trim[hit])
 parent=parent and parent.parent
 local a=S.data.vehicle600
 if parent and mounts[parent] and #held186(a,mounts[parent])>0 and t[parent] and a.panels[parent]>0 and missing(a,mounts[parent],0)==0 then return parent end
 -- A panel that is still held never hides a screw right beside its middle.
 if hit and mounts[hit] and not (S.coach and S.coach.held) and (a.mode or 1)==1 and a.panels and (a.panels[hit] or 0)>0 and missing(a,mounts[hit],0)>0 then
  local pinsOnly={}
  for k,p in pairs(t) do if specs[k] then pinsOnly[k]=p end end
  hit=shadetree_service.aim(S,e,f,pinsOnly,.065) or hit
 end
 if hit then return hit end
 if native350 and S.panelActors350 and not (S.coach and S.coach.held) then
  local edge=native350.pick(S,e,f,t)
  if edge then return edge end
 end
 local bodies={}
 for k,p in pairs(t) do
  if mounts[k] or points[k] or k=="parcel" or k:match("^rack6_") or k:match("^loose120_") or k=="store120" then bodies[k]=p end
 end
 local near=shadetree_service.aim(S,e,f,bodies,S.coach and S.coach.held and .52 or .216)
 if near or S.coach and S.coach.held then return near end
 -- Anywhere on a panel lying about, not only near its middle.
 local best,at=nil,math.min(2.7,castRayStatic(e,f,3)+.12)
 for k,b in pairs(S.boxes100 or {}) do
  local r=e-b.c
  local lo,hi=0,at
  for i,n in ipairs({b.w,b.l,b.h}) do
   local x=b.q*vec3(i==1 and 1 or 0,i==2 and 1 or 0,i==3 and 1 or 0)
   local p,d=r:dot(x),f:dot(x)
   n=n*.5+.02
   if math.abs(d)<.000001 then if math.abs(p)>n then lo=9 end
   else
    local u,v=(-n-p)/d,(n-p)/d
    if u>v then u,v=v,u end
    lo,hi=math.max(lo,u),math.min(hi,v)
   end
  end
  if lo<=hi and lo<at then best,at=k,lo end
 end
 return best
end
local function target(S,e,f)
 local k=find186(S,e,f)
 local spec=k and specs[k]
 if spec and mounts[spec.key] then
  local a=S.data.vehicle600
  local b=held186(a,mounts[spec.key])[spec.index]
  spec.label=name186(a,spec.key).." "..(b and noun({b},1) or "bolt").." "..spec.index
 end
 return k
end
-- Middle of a mounted panel's pickup area, nil for its bolts and other hardware.
function M.face117(S,k) return mounts[k] and S.coachTargets and S.coachTargets[k] or nil end
function M.walkup240(S,e,f)
 local a=S.data and S.data.vehicle600
 if not walkup(S) or not a or not a.panels or S.coach then return end
 if S.cbCustomer080 and shadetree_metering900.rebuild065.target(S.cbCustomer080,e,f) then return end
 local k=target(S,e,f)
 if k=="parcel" or points[k] then return k end
 if (a.mode or 1)~=1 then return end
 if not k then return end
 -- The panel face is for pickup once loose. A latched hood, a fender or
 -- the trunk lid must never steal a bolt, hose, or bottle behind it.
 if specs[k] or k=="scale120" or k=="parcel" or k:match("^rack6_") or k:match("^loose120_") then return k end
 if mounts[k] and a.panels[k]>0 and missing(a,mounts[k],0)==0 then return k end
end
function M.fastener120(S)
 local hit=target(S,core_camera.getPosition(),core_camera.getForward())
 return specs[hit]~=nil or hit and (points[hit] and S.job and S.job.live30 or S.data.vehicle600.mode==4 or hit:match("^rack6_")~=nil) or false
end
local function bounds350(it,x,y,z,yaw)
 if it.bounds then
  local b=it.bounds
  return {x=x,y=y,z=z,yaw=yaw*math.pi/4,w=math.max(.045,b[4]),l=math.max(.045,b[5]),h=math.max(.02,b[6]),material="metal"}
 end
 local b=shadetree_bounds1000 and shadetree_bounds1000[it.model]
 if b then return {x=x,y=y,z=z,yaw=yaw*math.pi/4,w=b.w,l=b.l,h=b.h,material="metal"} end
end
-- Panels on the scrap pile lie flat on whatever is under them.
local function pileBody184(a,it)
 local v=a.loose120[it.sku]
 local rest=a.lay100 and a.lay100[it.sku]
 return v and body100(a,it,v[1],v[2],v[3],v[4],rest)
end
function M.pile184(S)
 local a=S.data.vehicle600
 local out={}
 for sku in pairs(a and a.panels and a.loose120 and a.scrap170 or {}) do
  local it=skus[sku]
  local box=it and a.loose120[sku] and (not S.coach or S.coach.held~=sku) and pileBody184(a,it)
  if box and bin170.inside(box) then out[#out+1]={sku=sku,box=box,floor=a.loose120[sku]} end
 end
 table.sort(out,function(x,y) return x.sku<y.sku end)
 return out
end
local function pilePlace184(S,a,it)
 local best
 for _,yaw in ipairs({0,2}) do
  local rest=flat100(a,it,yaw)
  local box=body100(a,it,0,0,0,yaw,rest)
  if box then
   local w,l=yaw==2 and box.l or box.w,yaw==2 and box.w or box.l
   if not best or l>best.l then best={yaw=yaw,rest=rest,w=w,l=l} end
  end
 end
 if not best then return false end
 local x,y,z=bin170.spot(S,it.sku,best)
 a.loose120=a.loose120 or {};a.lay100=a.lay100 or {};a.scrap170=a.scrap170 or {}
 a.loose120[it.sku]={x,y,z,best.yaw}
 a.lay100[it.sku]=best.rest or nil
 a.scrap170[it.sku]=true
 S.surfaces10=nil
 return true
end
-- Panels an older version left beside the indoor bin.
function M.stagePile184(S)
 local a=S.data.vehicle600
 local list={}
 for sku in pairs(a and a.panels and a.scrap170 or {}) do list[#list+1]=sku end
 table.sort(list)
 for _,sku in ipairs(list) do if skus[sku] and a.loose120 and a.loose120[sku] then pilePlace184(S,a,skus[sku]) end end
end
function M.stage170(S,a,it)
 local value,why=value170(S,it)
 if not value then return false,why end
 if not pilePlace184(S,a,it) then return false,"Set this part down somewhere else" end
 S.coach.held,S.coach.yaw=nil,nil
 a.locate=nil
 return true,it.label.."   /   On the scrap pile"
end
local function put(S,a,e,f,k)
 local held=skus[S.coach.held]
 local id=held.key
 local drop=S.coach.drop350
 if not drop and bin170.aimBin(S,e,f) then return M.stage170(S,a,held) end
 S.coach.drop350=nil
 local hand
 if drop then
  k=nil
  hand=e+quatFromDir(f,vec3(0,0,1))*vec3(.47,.95,-.44)
  e,f=vec3(hand.x,hand.y,math.max(e.z,hand.z)),vec3(0,0,-1)
 end
 if k==id then
  if a.panels[id]~=0 then return false,"Remove the installed part first" end
  local parent=byKey[id].parent
  if parent and a.panels[parent]==0 then return false,"Fit "..byKey[parent].name.." first" end
  if id=="hood" and held.id~=3 and shadetree_performance.raised(S.data) then return false,"Use an open blower hood or leave it off" end
  local why=fitBody(a.panels,id,held.id)
  if why then return false,why end
  a.panels[id]=held.id
  attachDamage(a,held)
  if a.pack350 and a.pack350[held.sku] then
   for k,n in pairs(a.pack350[held.sku]) do a.panels[k]=n end
   a.pack350[held.sku]=nil
  end
  a.fasteners120=a.fasteners120 or {}
  -- The small pieces come back exactly as tight as they left.
  local kept=a.packed186 and a.packed186[held.sku]
  for child,set in pairs(kept or {}) do a.fasteners120[child]=set end
  if kept then a.packed186[held.sku]=nil end
  local row={}
  for i=1,#held186(a,mounts[id]) do row[i]=0 end
  a.fasteners120[id]=#row>0 and row or nil
  S.coachChanged=true
 elseif k~="store120" then
  if f.z>-.1 then return false,"Aim down at clear ground, the other spares or the mount" end
  local dist=castRayStatic(e,f,3.8)
  if not dist or dist<.2 or dist>=3.8 then return false,"Move closer to clear ground" end
  local rel=e+f*dist-S.centre
  local x,y=rel:dot(S.rot*vec3(1,0,0)),rel:dot(S.rot*vec3(0,1,0))
  if math.abs(x)>95 or math.abs(y)>95 or math.abs(rel.z)>8 then return false,"Move closer to the workshop" end
  if math.abs(x)<1.04 and y> -2.7 and y<2.35 then return false,"Choose a spot clear of the car" end
  a.loose120=a.loose120 or {}
  local yaw=S.coach.yaw or 0
  local L=shadetree_loose1000
  local rest
  local body=L and bounds350(held,x,y,0,yaw)
  if body and lay100.faces[held.key] and box100(a,held) then
   local px,py,turn,lie,box=spot100(S,a,held,x,y,rel.z,yaw)
   if not px then return false,"Give the panel more room or rotate it" end
   x,y,yaw,rest,body=px,py,turn,lie,box
  elseif body then
   local others={car={x=0,y=-.175,z=0,w=2.06,l=5.05,h=1.43}}
   for sku,v in pairs(a.loose120) do
    if sku~=held.sku and skus[sku] then others[sku]=bounds350(skus[sku],v[1],v[2],v[3],v[4]) end
   end
   local bay=S.data.bay1000
   for key,v in pairs(bay and bay.items or {}) do others["bay_"..key]=v end
   local surfaces=shadetree_bay1000 and shadetree_bay1000.supports340(S)
   local ok,_,px,py=L.probe(others,surfaces,body,x,y,0,body.yaw,{stack=false})
   if not ok then return false,"Give the panel more room or rotate it" end
   x,y=px,py
  end
  local floor={x,y,rel.z+.008,yaw}
  a.loose120[held.sku]=floor
  a.lay100=a.lay100 or {}
  a.lay100[held.sku]=rest
  if rest and not drop then lay100.tip(floor,lay100.faces[id].flat and 0 or rest) end
  if drop and body and L then
   body.z=math.max(0,hand.z-S.centre.z-floor[3]-mounts[id].mid)
   falling350[floor]={L.drop(body),rest=rest and not lay100.faces[id].flat and rest or nil}
  end
 end
 if (k==id or k=="store120") and a.loose120 then a.loose120[held.sku]=nil;if a.lay100 then a.lay100[held.sku]=nil end end
 S.coach.held,S.coach.yaw=nil,nil
 a.choice[id]=held.id
 if k=="store120" and mounts[id].common then a.rack500=held.sku end
 a.locate=nil
 if k==id then
  local list=held186(a,mounts[id])
  if #list==0 then return true,held.label.." fitted" end
  if quick(held) then return true,"Hood seated • E to lock the four red hinge pins" end
  return true,held.label.." in place • Tighten "..#list.." "..noun(list,#list)
 end
 return true,(k=="store120" and "Stored " or drop and "Dropped " or "Set down ")..held.label
end
local function lift(S,a,it)
 -- Keep a real resting location while carried. Closing the session or
 -- changing vehicles always leaves the same single item there.
 if a.scrap170 and a.scrap170[it.sku] then a.scrap170[it.sku]=nil;S.surfaces10=nil;S.dirtyBench1000=true end
 S.coach.held=it.sku
 S.coach.yaw=a.loose120 and a.loose120[it.sku] and a.loose120[it.sku][4] or 0
 a.choice[it.key]=it.id
 a.locate=nil
 return true,"Carrying "..it.label
end
local function partLabel(k)
 local labels={FL="front left",FR="front right",RL="rear left",RR="rear right"}
 local corner=labels[k:sub(-2)]
 if corner then return corner.." "..k:sub(1,-3) end
 return ({carb="Carburetor",plugs="Spark plugs",belt="Drive belt",radiator="Radiator",battery="Battery"})[k] or k
end
local function repair(job,k)
 for _,r in ipairs(job and job.faults or {}) do if r.id==k and r.seen and not r.done then return r end end
end
-- K is the prompt token for the bound interact key.
local function bayPrompt(job,k,S)
 if job and job.live30 then return shadetree_service600.prompt30(job,k,S) end
 local contact=k
 if batteryPoint(k) then k="battery" end
 local label=partLabel(k)
 label=label:sub(1,1):upper()..label:sub(2)
 if not job then return label,"K   Inspect" end
 local title=job.name.."   /   "..label
 local r=repair(job,k)
 if r then
  if k=="battery" then
   local want,label=shadetree_service600.batteryAction(r)
   local cost=r.price>0 and "   /   $"..r.price or ""
   return title,(contact==want and "K   " or "Next   /   ")..label..cost
  end
  if r.step==0 then return title,"K   Replace "..r.fault..(r.price>0 and "   /   $"..r.price.." "..r.part or "") end
  return title,"K   Step "..(r.step+1).." of "..r.steps.."   /   "..r.next
 end
 for _,v in ipairs(job.faults) do if v.id==k and v.done then
  return title,job.ready and "Repaired   /   Laptop > Work > Hand back" or "Repaired   /   K   Review test result"
 end end
 for _,id in ipairs(job.checked) do if id==k then return title,"No fault found   /   K   Check again" end end
 return title,"K   Inspect   /   "..job.fault
end
function M.act(S,e,f,delta)
 local d=S.data
 local a=M.ensure(d)
 local k=target(S,e,f)
 S.bayScan=0
 if S.coach.held then
  if delta==0 then return put(S,a,e,f,k) end
  S.coach.yaw=(S.coach.yaw+(delta<0 and -1 or 1))%8
  return true
 end
 if not k then return false,"Aim at a socket, customer part or delivery box" end
 if k=="scale120" then
  local v=scenetree and scenetree.findObjectById(S.id)
  if v then
   requestScale(S,v,a)
   if shadetree_scale160 then shadetree_scale160.read(S,v,scale.pending) end
  end
  return true
 end
 local spec=specs[k]
 if spec then
  local g=mounts[spec.key]
  if quick(byKey[spec.key].parts[a.panels[spec.key]]) then
   if delta~=0 then return false,"E   Toggle hinge pin" end
   local row={}
   for i=1,#held186(a,g) do row[i]=level(a,g,i) end
   row[spec.index]=row[spec.index]==3 and 0 or 3
   a.fasteners120=a.fasteners120 or {};a.fasteners120[spec.key]=row
   return true,(row[spec.index]==3 and "Pin locked" or "Pin pulled").." • "..missing(a,g,0).." of 4 locked"
  end
  if delta==0 then
   k=spec.key
  else
   if S.bare10 then return false,"Tab   Choose a wrench" end
   local n=level(a,g,spec.index)
   local ok,msg,step=shadetree_tools1000.check(d,"coach",k,delta,n,S.inspect105)
   if not ok then return false,msg end
   local row={}
   for i=1,#held186(a,g) do row[i]=level(a,g,i) end
   row[spec.index]=n+step
   a.fasteners120=a.fasteners120 or {}
   a.fasteners120[spec.key]=row
   S.stroke106={age=0,delta=delta>0 and 1 or -1}
   local remain=missing(a,g,0)
   if delta<0 and n>0 and row[spec.index]==0 then
    local name=name186(a,spec.key)
    if remain==0 then return true,name.." free • E on panel to lift" end
    if spec.key:match("^door_") then return true,name.." resting on "..(spec.index==1 and "upper" or "lower").." hinge" end
    return true,name.." • "..remain.." of "..#row.." "..noun(held186(a,g),#row).." holding"
   end
   return true,step==0 and msg or nil
  end
 end
 if k:match("^loose120_") then
  local it=skus[k:sub(10)]
  if delta~=0 then return false,"E   Lift" end
  return lift(S,a,it)
 end
 if k:match("^rack6_") then
  local id=k:sub(7)
  local it=mounts[id].common and stage(a) or shelf(a,id)
  if not it then return false,"Rack empty" end
  if delta==0 then return lift(S,a,it) end
  if mounts[id].common then
   local nextItem=stage(a,delta<0 and -1 or 1)
   a.rack500=nextItem.sku;a.choice[nextItem.key]=nextItem.id
  else
   a.choice[id]=it.id
   a.choice[id]=shelf(a,id,delta<0 and -1 or 1).id
  end
  return true
 end
 if k=="parcel" then
  local count=0
  for i=#a.orders,1,-1 do
   local o=a.orders[i]
   if o.at<=now(d) then
    local it=items[o.i];a.owned[it.sku]=true;a.choice[it.key]=it.id
    if mounts[it.key] and mounts[it.key].common then a.rack500=it.sku end
    if o.used500 then
     a.used500=a.used500 or {};a.used500[it.sku]=o.used500
     if painted(it) then
      a.coats160=a.coats160 or {};a.coats160[it.sku]=o.used500%2==0 and 7 or 8
      a.sheen160=a.sheen160 or {};a.sheen160[it.sku]=2
     end
    elseif it.factor then a.coats160=a.coats160 or {};a.coats160[it.sku]=4 end
    table.remove(a.orders,i);count=count+1
   end
  end
  return true,count.." delivered • Panels and seats are against the wall by the roll-up door"
 end
 if points[k] then
  local job=shadetree_service600.current(d)
  if not job or not S.bayCar or S.bayCar==S.id or not S.job or S.job.ticket~=job.ticket then
   return false,"Wait for the customer car in Bay 2."
  end
  if job and job.live30 then
   if crank and crank.owner==S then
    if crank.diagnose and k=="bayStart" and delta==0 then
     endCrank(scenetree.findObjectById(crank.id))
     return true,"Ignition off"
    end
    return false,crank.diagnose and "Stop the engine at the window first" or "Wait for the engine test to finish."
   end
   local tool=not S.bare10 and shadetree_tools1000.current(d)
   local ok,msg,run
   ok,msg,run=shadetree_service600.touch30(d,k,delta,tool,S)
   S.job=shadetree_service600.current(d)
   if job.axle370 and type(run)=="table" then diagnosis370.start(S,k:sub(-2)=="FL" and 1 or 2,run,true) end
   if S.job.task then S.bayRetry30=nil;S.test370=nil end
   if (run=="start" or run=="diagnose" or run=="stall") and S.bayCar then
    local car=scenetree.findObjectById(S.bayCar)
    if car and car:getID()~=be:getPlayerVehicleID(0) then
     token30=token30+1
     crank={id=car:getID(),ticket=job.ticket,token=token30,owner=S,data=S.data,age=0,wall=0,sample=0,hits=0}
     crank.diagnose=run=="diagnose"
     if crank.diagnose then msg="Idle test   /   E at window to stop" end
     S.bayTest30=crank
     crank.stall=run=="stall"
     if crank.stall then
      shadetree_systems.sound("relay",.4,1)
     else
      car:queueLuaCommand("input.event('parkingbrake',1,1);controller.mainController.shiftToGearIndex(0);electrics.setIgnitionLevel(3)")
     end
    end
   end
   S.notice=msg
   if shadetree_tools1000.quiet194 then S.notice=shadetree_tools1000.quiet194(msg,d,delta~=0 and S.contact111~=nil) end
   S.noticeTime=ok and 3.5 or 2
   if ok and delta~=0 and job.task then S.stroke106={age=0,delta=delta} end
   return ok,msg
  end
  if delta~=0 then return false,"K   Inspect or repair" end
  local r=repair(job,batteryPoint(k) and "battery" or k)
  local ok,msg
  if r and r.id=="battery" then ok,msg=shadetree_service600.batteryUse(d,r,k)
  elseif r then ok,msg=shadetree_service600.repair(d,k)
  else ok,msg=shadetree_service600.inspect(d,k) end
  S.job=shadetree_service600.current(d)
  if ok and msg then
   S.notice=msg
   if S.job and S.job.ready and (r or msg:find(" passed,",1,true)) then
    S.notice=(msg:match("fitted%. (.-%.) ") or "Repair complete").."   /   Laptop > Work > Hand back"
   elseif r and r.id~="battery" then
    S.notice=r.label.."   /   "..r.next
   elseif not r then
    S.notice=msg:match("^(.-%. .-%. )") or msg
   end
   S.noticeTime=4
  end
  return ok,msg
 end
 if k=="bench" then
  if a.prep==0 and not cost(d,180) then return false,"Need $180 for abrasives, primer and paint" end
  a.prep=a.prep+1
  if a.prep==3 then
   a.weather=0;a.prep=0;a.mode=1;a.mix=nil
   if a.coats160 then
    for _,key in ipairs(accent) do
     local sku=key..a.panels[key]
     a.coats160[sku]=nil
     if a.sheen160 then a.sheen160[sku]=nil end
    end
    S.coachChanged=true
   end
   if a.paint==0 then a.paint=1 end
   a.sprayed={paint=a.paint,tint=a.tint,accent=a.accent,finish=a.finish,stripes=a.stripes}
   return true,"Clear coat on • close the garage to cure"
  end
  return true,bench[a.prep+1][2]
 end
 local field=byKey[k]
 if a.mode==4 then
  local it=field and field.parts[a.panels[k]]
  if not painted(it) then return false,"Aim at a fitted hood, deck, door or fender" end
  if delta~=0 then
   a.brush160=((a.brush160 or 4)+(delta<0 and -1 or 1))%(#paints+1)
   return true
  end
  local n=a.brush160 or 4
  if (coat(a,it) or 0)==n and (n==0 or sheen(a,it)==sprayFinish(a)) then return false,"Panel already matches" end
  if not cost(d,35) then return false,"Need $35 for panel paint" end
  a.coats160=a.coats160 or {};a.coats160[it.sku]=n~=0 and n or nil
  a.sheen160=a.sheen160 or {};a.sheen160[it.sku]=n~=0 and sprayFinish(a) or nil
  S.coachChanged=true
  return true,it.label.." • "..(paintNames[n] or "Body color")
 end
 if a.mode==2 then
  for i,key in ipairs(accent) do if k==key then
   local w=2^(i-1);local on=a.tint%(w*2)>=w
   a.tint=a.tint+(on and -w or w);a.stripes=false;a.mix=true
   return true,name186(a,field.k)..(on and " • base" or " • accent")
  end end
 end
 if not field then return false,"Aim at a body socket" end
 local p=a.panels
 local g=mounts[k]

 if g then
  if p[k]==0 then return false,"Bring the part over first" end
  if delta~=0 then return false,"Aim at a bolt to turn it" end
  local n=missing(a,g,0)
  if n>0 then return false,(k:match("^door_") and "Remove the hinge bolts • " or "")..n.." of "..#held186(a,g)..(quick(field.parts[p[k]]) and " pins still holding" or " "..noun(held186(a,g),#held186(a,g)).." still holding") end
  -- The brace runs from the fender to the firewall. The fender takes it along
  -- once the firewall end is out.
  local side=k:match("^fender_([LR])$")
  local brace=side and "brace_F"..side
  if brace and p[brace]>0 and level(a,mounts[brace],2)>0 then return false,"The brace still bolts it to the firewall" end
  if k=="interior" or k=="towhitch" then
   for _,child in ipairs(fields) do
    if child.parent==k and p[child.k]>0 then return false,"Remove "..name186(a,child.k).." first" end
   end
  end
  local part=field.parts[p[k]]
  if field.parent and p[field.parent]>0 then
   local parent=byKey[field.parent].parts[p[field.parent]]
   if S.cages350 then S.cages350[parent.sku]=nil end
   -- Retain the parent's dent and captive hardware but omit the individual
   -- child meshes from an existing capture once the child is removed.
   local old=a.shapes350 and a.shapes350[parent.sku]
   if captured(old,part) then
    local remove,keep={},{}
    for _,mesh in ipairs(body.assemblies[part.shape500]) do remove[mesh.mesh]=true end
    for _,f in ipairs(old.flex) do if not remove[f.mesh] then keep[#keep+1]=f end end
    if #keep>0 then
     a.shapes350[parent.sku]={nodes=old.nodes,anchor=old.anchor,center=old.center,base=old.base,flex=keep}
    end
   end
  end
  local shape=standin(a,k) or S.cages350 and S.cages350[part.sku] or capture350(S,a,part) or savedDent(a,k)
  if shape then a.shapes350=a.shapes350 or {};a.shapes350[part.sku]=shape end
  if S.cages350 then S.cages350[part.sku]=nil end
  -- Only children still actually fitted ride along. Preserve their slot
  -- choices with the parent SKU across placement, save, and variant swaps.
  local pack={}
  for _,child in ipairs(fields) do
   if child.parent==k and p[child.k]>0 then
    pack[child.k]=p[child.k]
    p[child.k]=0
    local row=a.fasteners120 and a.fasteners120[child.k]
    if row then
     a.packed186=a.packed186 or {}
     a.packed186[part.sku]=a.packed186[part.sku] or {}
     a.packed186[part.sku][child.k]=row
     a.fasteners120[child.k]=nil
    end
   end
  end
  if next(pack) then a.pack350=a.pack350 or {};a.pack350[part.sku]=pack end
  detachDamage(a,part)
  p[k]=0;a.owned[part.sku]=true
  if a.fasteners120 then a.fasteners120[k]=nil end
  S.coachChanged=true
  return lift(S,a,part)
 end
 if delta~=0 then
  for _=1,#field.parts do
   a.choice[k]=(a.choice[k]-1+delta)%#field.parts+1
   if a.owned[k..a.choice[k]] then break end
  end
  return true,"Staged "..field.parts[a.choice[k]].label
 end
 a.locate=nil;S.coachChanged=true
 if p[k]>0 then
  for _,child in ipairs(fields) do if child.parent==k and p[child.k]>0 then return false,"Remove "..name186(a,child.k).." first" end end
  local part=field.parts[p[k]]
  -- What broke goes on the shelf broken.
  detachDamage(a,part)
  p[k]=0;a.owned[part.sku]=true
  return true,"Shelved "..part.label
 end
 if field.parent and p[field.parent]==0 then return false,"Install "..byKey[field.parent].name.." first" end
 local package=bundled(a,k)
 if package then return false,"Still attached to "..package.label end
 if k=="hood" and M.base186(k,a.choice[k])~=3 and shadetree_performance.raised(d) then return false,"Use the open blower hood or leave off" end
 if not a.owned[k..a.choice[k]] then return false,"Order on the laptop" end
 p[k]=a.choice[k]
 attachDamage(a,field.parts[p[k]])
 -- Same shape as the one that came off. The car must be built anew or it
 -- would show the old panel's dents.
 local twin=field.parts[p[k]].first186 or field.parts[p[k]+field.firsts186]
 if twin and a.owned[twin.sku] then S.refinish410=true end
 return true,"Fitted "..field.parts[p[k]].label.." • native trim updates on garage close"
end
function M.draw(S,dt)
 local e,f=core_camera.getPosition(),core_camera.getForward()
 local k=target(S,e,f)
 local running=shadetree_service600 and shadetree_service600.running090
 if S.inspect105 and running and running.inspect142 then running.inspect142(S,e,f) end
 local a=S.data.vehicle600
 local title="COACHWORK   /   353"
 local msg=modes[a.mode or 1].."   /   E   Interact   •   Tab   Tools"
 if a.mode==4 then msg="Aim at a fitted panel   /   Scroll   Color   •   E   Spray   $35" end
 local held=S.coach and skus[S.coach.held]
 local guide=a.locate
 if guide and mounts[guide] and (a.mode or 1)==1 then
  local it=byKey[guide].parts[a.choice[guide]]
  if a.loose120 and a.loose120[it.sku] then guide="loose120_"..it.sku
  elseif stored(a,it) then guide="rack6_"..guide end
 end
 for key,p in pairs(S.coachTargets or {}) do
  local wheelHit=S.hitRunning090 or S.tireHit141
  if wheelHit and key==wheelHit.key then p=wheelHit.p end
  if S.bayLug080 and S.job and key==S.job.task then p=S.bayLugs080["nut"..S.bayLug080] or p end
  local r=p-e;local lit=k==key or guide==key or key=="parcel" or held and (key==held.key or key=="store120")
  local visible=lit or S.inspect105
  if visible and r:length()<(lit and 12 or 2.65) and r:dot(f)>.04 then
   if key==k then shadetree_service.focus(e,r) end
   local spec=specs[key]
   local color=lit and ColorF(1,.72,.3,1) or ColorF(.2,.84,.99,.9)
   if spec and S.inspect105 then
    color=level(a,mounts[spec.key],spec.index)==3 and ColorF(.22,.96,.64,1) or ColorF(1,.62,.12,1)
   end
   debugDrawer:drawSphere(e+r:normalized()*.49,lit and .0034 or .00185,color)
  end
 end
 if held then
  title=held.label
  msg=k==held.key and "E   Fit on car" or k=="store120" and "E   Put with the spares" or "E   Set down    /    Scroll   Turn    /    Alt X   Drop"
  if bin170.aimBin(S,e,f) then
   local value,why=value170(S,held)
   msg=value and "E   Toss on the scrap pile" or why
   if value and #riders184(a,held)>0 then msg=msg.."   /   What is fitted to it goes too" end
  end
 elseif not (k and k:match("^loose120_")) and bin170.aimBin(S,e,f) then
  title,msg=bin170.hint(S,e,f,shadetree_bay1000 and shadetree_bay1000.pick184)
  if not title then return end
 elseif specs[k] then
  local spec=specs[k]
  local n=level(a,mounts[spec.key],spec.index)
  if quick(byKey[spec.key].parts[a.panels[spec.key]]) then
   title="Quick pin "..spec.index.."   /   "..(n==3 and "Locked" or "Released")
   msg=n==3 and "E   Pull hinge pin" or "E   Lock hinge pin"
  else
   title,msg=shadetree_tools1000.panel194(S,"coach",k,n)
  end
 elseif k and k:match("^rack6_") then
  local id=k:sub(7)
  local it=mounts[id].common and stage(a) or shelf(a,id)
  if not it then return end
  title=it.label
  msg="E   Pick up"..((mounts[id].common or shelf(a,id,1)~=it) and "    /    Scroll   Choose" or "")
 elseif k and k:match("^loose120_") then
  local it=skus[k:sub(10)]
  title=it.label;msg="E   Lift"
  if a.scrap170 and a.scrap170[it.sku] then
   title=title.."   /   Scrap pile"
   msg="E   Take it back"
  end
 elseif k=="scale120" then title="Scale";msg=scale.owner==a and scale.pending and "Close the garage first so the panel changes count" or "E   Reweigh"..(S.loft130 and shadetree_scale160 and shadetree_scale160.note184() and "   /   "..shadetree_scale160.note184() or "")
 elseif k=="parcel" then msg="E   Unpack all arrived parts"
 elseif k=="bench" then msg=bench[a.prep+1][2]
 elseif points[k] then
  title,msg=bayPrompt(S.job,k,S)
  -- The part is what matters here. The car already carries its owner's name.
  local who=S.job and S.job.name and S.job.name.."   /   "
  if who and title:sub(1,#who)==who then title=title:sub(#who+1) end
  if shadetree_service600.panel119 then
   local bolt,advice=shadetree_service600.panel119(S.job,k,S)
   if bolt then title,msg=bolt,advice end
  end
  if S.bayLugs080 and S.job and k==S.job.task then
   local nut,tip=shadetree_service600.brake080.lugHint(S)
   if nut and tip then title,msg=nut,tip elseif nut then msg=nut end
  end
  local wheel=({FL=1,FR=2,RL=3,RR=4})[k:sub(-2)]
  local jack=shadetree_chassis and shadetree_chassis.jack350
  if wheel and jack and jack.customerSupported and jack.customerSupported(S,wheel) and not S.contact111 then
   title=title.."   /   Raised"
  elseif S.job and S.job.brake080 then
   msg=shadetree_service600.brake080.block(S,k,S.job.op) or msg
  end
  if S.bayTest30 and S.bayTest30.diagnose and k~="bayStart" then
   msg="Idle test   /   K at the window to stop"
  elseif k=="bayStart" and S.job and S.bayRetry30==S.job.ticket and S.job.live30 and not S.job.ready then
   msg="K   Retry crank   /   Listen for a steady idle"
  end

 elseif byKey[k] then
  local field=byKey[k];local i=a.panels[k]
  if a.mode==2 then msg="E   Toggle accent   /   "..name186(a,k)
  elseif a.mode==4 then
   title=field.parts[i].label.."   /   "..(paintNames[coat(a,field.parts[i])] or "Body color")
   msg="E   "..(paintNames[a.brush160 or 4] or "Match body")..(a.brush160==0 and "" or " • "..finishes[sprayFinish(a)]).."   $35   /   Scroll   Color"
  elseif mounts[k] then
   title=i>0 and field.parts[i].label or field.name
   local g=mounts[k]
   local n=missing(a,g,0)
   msg=i==0 and "Bring the part over first" or n==0 and "E   Lift" or n.." of "..#held186(a,g).." holding   /   "..(quick(field.parts[i]) and "Raise hood. E on red pins" or mountingHint(k))
  else msg=i>0 and "E   Remove   /   "..field.parts[i].label or "E   Fit   /   "..field.parts[a.choice[k]].label.."   •   Scroll to choose" end
 end
 if not k and not held then return shadetree_workshop.hint() end
 shadetree_workshop.hint(title,msg)
end
return M
