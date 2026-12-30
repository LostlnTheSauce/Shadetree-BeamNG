-- Project-owned, matched units. Never equip a paid part from the laptop.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local list={
 {"exhaust",2,"Shorty headers","auxShort",245,"Street pair   /   1 5/8 in","Better midrange for mild builds."},
 {"exhaust",3,"Long tubes","auxLong",435,"Strip pair   /   1 3/4 in","Strongest at speed with a larger cam. Softer low end."},
 {"fan",2,"Clutch fan","auxClutch",126,"Thermal clutch   /   7 blades","Reduces fan drag as engine speed rises."},
 {"pulley",2,"Underdrive pulley","auxRace",89,"Machined alloy   /   85% drive","Slows the accessory drive for a small high-speed gain."},
 {"pump",2,"Street fuel pump","auxFuel",105,"High volume   /   mechanical","Extra delivery at high rpm on a 4V build."},
 {"exhaust",1,"Cast manifolds","auxIron",0,"Factory pair","Quiet street combination with good low-speed response."},
 {"fan",1,"Fixed fan","auxFan",0,"Factory   /   5 blades","Direct drive from the water pump."},
 {"pulley",1,"Steel pulley","auxPulley",0,"Factory crank drive","Full drive speed."},
 {"pump",1,"Fuel pump","auxPump",0,"Factory   /   mechanical","Mounted at the side of the timing cover."},
 {"starter",1,"Starter motor","auxStarter",0,"Factory   /   12 V","Low on the rear of the block near the flywheel."},
 {"alt",1,"Alternator","auxAlternator",0,"Factory   /   belt drive","Front bracket above the crank pulley."}
}
local by={}
for _,item in ipairs(list) do
 local k=item[1]
 by[k]=by[k] or {}
 by[k][item[2]]=item
end
local function fresh()
 return {fitted={fan=1,pulley=1,pump=1,starter=1,alt=1,left=1,right=1},
         nextFit={fan=1,pulley=1,pump=1,starter=1,alt=1,exhaust=1},paid={}}
end
local function owns(a,item) return item and (item[5]==0 or a.paid[item[4]]==true) end
-- Missing donor hardware differs from a removed part on the player's
-- shelf. The normal speed-parts order can supply one side at a time.
local replacement094={auxAlternator=89,auxFan=62,auxPump=58,auxIron1=79,auxIron2=79,auxShort1=123,auxShort2=123,auxLong1=218,auxLong2=218}
local function missing(a,key) return a.out094 and a.out094[key] end
M.new=fresh
function M.bare(d)
 local a=fresh()
 a.belt230=false
 for k in pairs(a.nextFit) do if k~="exhaust" then a.fitted[k]=0 end end
 d.aux=a
end
function M.valid(d)
 local a=d.aux
 if a==nil then return true end
 if type(a)=="table" and a.belt230~=nil and type(a.belt230)~="boolean" then return false end
 if type(a)~="table" or type(a.fitted)~="table" or type(a.nextFit)~="table" or type(a.paid)~="table" then return false end
 if a.out094~=nil then
  if type(a.out094)~="table" then return false end
  for key,v in pairs(a.out094) do if v~=true or not replacement094[key] then return false end end
 end
 for k,options in pairs(by) do
  if not owns(a,options[a.nextFit[k]]) then return false end
  local n=a.fitted[k]
  if k~="exhaust" and n~=0 and not owns(a,options[n]) then return false end
 end
 return owns(a,by.exhaust[a.fitted.left]) and owns(a,by.exhaust[a.fitted.right]) or false
end
-- Coordinates are local to the accessory so hardware moves with a carried
-- pump and spins with the installed fan. +Y faces the radiator.
local pump={{-.008,.066,.037},{.064,.066,.037}}
-- Starter nose plate ears, heads forward. Manifold flange row between the
-- ports, heads outboard; symmetric in Y so the bank 1 half-turn mirrors it.
local starter={{.060,-.118,.018},{.056,-.118,-.050}}
-- Seated on the flange face: 15 mm bosses on the casting, 10 mm plate on the
-- tube headers. They used to float 2 cm out, showing threads when tight.
local function studs(x) return {{x,-.238,0},{x,-.102,0},{x,.102,0},{x,.238,0}} end
local manifolds={studs(.015),studs(.010),studs(.010)}
local function hardware(k,n)
 if k=="pump" then return pump end
 if k=="starter" then return starter end
 if k=="fan" then
  local y,r=n==2 and .047 or .024,n==2 and .031 or .021
  return {{r,y,0},{0,y,r},{-r,y,0},{0,y,-r}}
 end
 -- 1.8.6: three bolts through the pulley hub into the face of the balancer.
 if k=="pulley" then return {{0,-.0112,-.030},{.025981,-.0112,.015},{-.025981,-.0112,.015}} end
end
function M.belted230(d)
 local a=d.aux or fresh()
 return a.belt230~=false and a.fitted.alt>0 and a.fitted.pulley>0 and d.top.belt==true
end
-- Record the inherited belt once, before work changes the three prerequisites.
-- Old complete engines ran the belt automatically. Incomplete ones get it loose.
function M.migrate230(d)
 if not (d.top and d.links) or d.aux and d.aux.belt230~=nil then return end
 if not M.belted230(d) then
  d.aux=d.aux or fresh()
  d.aux.belt230=false
 end
end
-- The alternator left on the road. Its belt goes too, and the lead tears off.
function M.lose119(d)
 local b=d.bay1000
 if not b or not d.top then return false end
 local a=d.aux or fresh()
 if a.fitted.alt==0 then return false end
 local belt=M.belted230(d)
 a.fitted.alt=0
 a.belt230=false
 a.out094=a.out094 or {}
 a.out094.auxAlternator=true
 d.aux=a
 local front=d.top.front1100
 if front then
  front.frontAlt1,front.frontAlt2=nil,nil
  if not next(front) then d.top.front1100=nil end
 end
 if belt and not (b.items and b.items.unit_auxBelt) then
  b.issued090=b.issued090 or {}
  b.issued090.auxBelt=true
  if b.mounted090 then b.mounted090.auxBelt=nil end
 end
 local s=d.systems or shadetree_systems and shadetree_systems.new()
 if s then
  s.links.chargeCable=false
  s.revision=s.revision%1000000000+1
  d.systems=s
 end
 return true
end
-- The hard line to the carb belongs to whichever pump feeds it. Older saves
-- can hold it as a loose part, which goes back on or away with the pump.
function M.line117(d,S)
 if not d.links then return end
 local pump=(d.aux or fresh()).fitted.pump>0 or shadetree_efi120 and shadetree_efi120.replaces(d,"pump")
 d.links.pump=pump and true or false
 if not pump then d.links.fuel=false end
 local items=d.bay1000 and d.bay1000.items
 if items and items.unit_auxLine230 then
  items.unit_auxLine230=nil
  if S and S.grip10=="unit_auxLine230" then S.grip10=nil end
 end
end
function M.parts120(d)
 local a=d.aux or fresh()
 local parts={{kind="service",id="auxbelt230",key="auxBelt",model="auxBelt",title="Alternator belt",
  label="Alternator belt",owned=true,installed=M.belted230(d),stock230=true},
  {kind="service",id="auxline230",key="auxLine230",model="feed105",title="Pump outlet",
   label="Curved fuel line",owned=d.bay1000~=nil and d.bay1000.items.unit_auxLine230~=nil,installed=d.links.pump,stock230=true}}
 for _,r in ipairs(list) do
  local k,n=r[1],r[2]
  if k=="exhaust" then
   for i=1,2 do
    parts[#parts+1]={kind="surgery",id="exhaust"..i,key=r[4]..i,model=r[4]..(i==1 and "Left" or ""),
     label=r[3].."   /   Bank "..i,title="Exhaust bank "..i,owned=owns(a,r) and not missing(a,r[4]..i),variant=n,bank=i,
     installed=d.top.exhaust[i] and a.fitted[i==1 and "left" or "right"]==n,
     bolts=manifolds[n] or manifolds[1],side=true,size="9/16",torque=30}
   end
  else
   parts[#parts+1]={kind="service",id="aux"..k,key=r[4],model=r[4],label=r[3],title=by[k][1][3],
    owned=owns(a,r) and not missing(a,r[4]),installed=a.fitted[k]==n,variant=n,bolts=hardware(k,n),forward=k=="fan" or k=="starter" or k=="pulley",
    size=k=="fan" and "7/16" or (k=="starter" or k=="pulley") and "9/16" or "1/2",torque=k=="fan" and 14 or k=="starter" and 50 or k=="pulley" and 40 or 20}
  end
 end
 return parts
end
function M.rows(d)
 local rows={}
 local a=d.aux or fresh()
 for i,r in ipairs(list) do
  local k,n=r[1],r[2]
  local h=k=="exhaust"
  local active=h and ((a.fitted.left==n and d.top.exhaust[1] and 1 or 0)+(a.fitted.right==n and d.top.exhaust[2] and 1 or 0))
  local status=h and active>0 and active.."/2 installed" or a.fitted[k]==n and "Installed" or owns(a,r) and "On shelf" or "In stock"
  local selected=a.nextFit[k]==n
  local guide=h and "E at each bank to swap." or "E at the mount to swap."
  rows[i]={family=k,name=r[3],spec=r[6].."   /   "..status,tip=r[7].." "..guide,
   mounted=not h and (by[k][a.fitted[k]] and by[k][a.fitted[k]][3] or "Empty") or nil,
   nextPart=not h and by[k][a.nextFit[k]][3] or nil,
   mesh=r[4],price=not owns(a,r) and r[5] or nil,action=selected and "Staged" or owns(a,r) and "Stage" or "Buy + stage"}
  if shadetree_parts120 then
   local item=rows[i]
   local key=r[4]..(h and (a.fitted.left==n and d.top.exhaust[1] and "2" or "1") or "")
   if h and not missing(a,key) and missing(a,r[4].."2") then key=r[4].."2" end
   local where=shadetree_parts120.location(d,key)
   item.location=where;item.part120=key;item.nextPart=nil
   item.spec=r[6].."   /   "..(h and active>0 and active.."/2 installed" or where)
   item.tip=r[7].." "..(k=="pump" and "Release the carb union, then loosen both mount bolts. The fuel line comes with it."
    or k=="fan" and "Loosen the four hub bolts before lifting the fan."
    or k=="pulley" and d.bay1000 and "Held to the balancer by three bolts."
    or k=="starter" and d.bay1000 and "Loosen both nose plate bolts before lifting the starter."
    or h and (d.bay1000 and "Loosen the four flange bolts, then lift each side by hand." or "Fit each side by hand at its matching bank.")
    or "Carry the part to its mount.")
   item.action=not owns(a,r) and "Buy" or where=="Installed" and "Fitted" or "Locate"
   if missing(a,key) then
    item.price,item.action,item.location=replacement094[key],"Order","Missing"
    item.spec=r[6].."   /   "..(h and "Bank "..key:sub(-1).." only" or "Replacement")
    item.tip="Order one missing part for this project. "..r[7]
   end
  end
 end
 return rows
end
function M.action(d,i)
 local r=list[i]
 if not r or not M.valid(d) then return false,"Check accessory order" end
 local a=d.aux or fresh()
 local b=d.business
 if shadetree_parts120 and owns(a,r) then
  local item=M.rows(d)[i]
  if missing(a,item.part120) then
   if not b or not d.bay1000 or not shadetree_delivery170 then return false,"Open your workshop first" end
   if b.economy and b.cash<item.price then return false,"Insufficient cash" end
   a.out094[item.part120]=nil
   if not shadetree_parts120.reconcile(d) then
    a.out094[item.part120]=true
    return false,"Clear space on the back shelves"
   end
   if b.economy then b.cash=b.cash-item.price end
   table.insert(b.journal,1,{name=r[3],spec=b.economy and ("-$"..item.price) or "Sandbox",tip="Replacement   /   "..item.part120})
   if #b.journal>40 then table.remove(b.journal) end
   return true,r[3].." ordered   /   See Coming to you on the laptop"
  end
  return true,r[3].."   /   "..item.location
 end
 if not owns(a,r) then
  if shadetree_parts120 then
   if b and b.economy and b.cash<r[5] then return false,"Insufficient cash" end
   local old=d.aux
   d.aux=a;a.paid[r[4]]=true
   if not shadetree_parts120.reconcile(d) then
    a.paid[r[4]]=nil;d.aux=old;shadetree_parts120.reconcile(d)
    return false,"Clear space on the back shelves"
   end
  end
  if b and b.economy then
   if b.cash<r[5] then return false,"Insufficient cash" end
   b.cash=b.cash-r[5]
   table.insert(b.journal,1,{name=r[3],spec="Speed parts   /   -$"..r[5],tip="Project #"..d.serial.."   /   $"..b.cash.." on account"})
   if #b.journal>40 then table.remove(b.journal) end
  end
  a.paid[r[4]]=true
 end
 a.nextFit[r[1]]=r[2]
 d.aux=a
 if shadetree_parts120 then return true,r[3].."   /   "..M.rows(d)[i].location end
 return true,r[3].." staged   /   "..(r[1]=="exhaust" and "Refit both banks in Top end" or "Refit in Service")
end
local sockets={
 -- Main belt runs at Y=.400. Outer accessory grooves align at Y=.430.
 fan={0,.461,-.210,"pump"},pulley={0,.444,-.379,"balancer"},
 alt={-.226,.429,-.146},starter={.185,-.222,-.392},pump={.180,.274,-.290}
}
function M.service(d,id,delta,variant)
 local k=id:sub(4)
 local p=sockets[k]
 if not p or d.service.stage~="stand" and not (d.service.stage=="vehicle" and shadetree_maintenance) then return false,"Lower the engine first" end
 if delta~=0 then return false,"E at the mount" end
 if p[4] and not d.top[p[4]] then return false,"Fit the drive assembly first" end
 local a=d.aux or fresh()
 local n=a.fitted[k]
 local on=n>0
 if shadetree_parts120 and d.bay1000 and not variant then return false,"Pick up the part by hand" end
 if on and d.service.stage=="vehicle" and d.systems and d.bay1000 then
  if k=="starter" and d.systems.links.starterCable then return false,"Disconnect the starter cable first" end
  if k=="alt" and d.systems.links.chargeCable then return false,"Disconnect the alternator lead first" end
 end
 if not on then n=variant or a.nextFit[k] end
 if not owns(a,by[k][n]) then return false,"Part not owned" end
 if k=="pump" then
  if not on and shadetree_efi120 and shadetree_efi120.replaces(d,k) then return false,"Remove EFI pump first" end
  if variant and on and d.links.fuel then return false,"Release the carb fuel union first" end
 end
 if k=="alt" and shadetree_front1100 then
  local why=shadetree_front1100.change(d,k)
  if why then return false,why end
 end
 a.fitted[k]=on and 0 or n
 d.aux=a
 if k=="pump" then M.line117(d) end
 return true,by[k][n][3]..(on and " on shelf   /   E fit "..by[k][a.nextFit[k]][3] or " fitted")
end
function M.fit120(d,row,on)
 if row.id=="auxline230" then
  return false,"The fuel line stays with its pump"
 end
 if row.id=="auxbelt230" then
  local a=d.aux or fresh()
  if on and (a.fitted.alt==0 or a.fitted.pulley==0 or not d.top.belt) then return false,"Fit inner pump belt, crank pulley and alternator first" end
  if shadetree_front1100 and ((shadetree_front1100.level(d,"frontAlt1") or 0)>0 or (shadetree_front1100.level(d,"frontAlt2") or 0)>0) then return false,"Slacken the pivot and adjuster on the alternator bracket" end
  a.belt230=on;d.aux=a
  return true
 end
 if not on and (row.id=="auxalt" or row.id=="auxpulley") and M.belted230(d) then return false,"Lift off the alternator belt first" end
 if (row.id=="auxalt" or row.id=="auxpulley") and d.aux and d.aux.belt230==nil then d.aux.belt230=false end
 if row.bank then
  if row.bank==1 and not on and shadetree_efi120 and shadetree_efi120.replaces(d,"efiO2") then return false,"Remove the wideband sensor first" end
  local ok,msg=shadetree_top.act(d,row.id,0)
  if ok and on then
   d.aux=d.aux or fresh()
   d.aux.fitted[row.bank==1 and "left" or "right"]=row.variant
  end
  return ok,msg
 end
 return M.service(d,row.id,0,row.variant)
end
function M.state(d,id)
 if id=="auxline230" then return d.links.pump,"aux","Curved fuel line" end
 if id=="auxbelt230" then return M.belted230(d),"aux","Alternator belt" end
 local k=id:sub(4)
 local a=d.aux or fresh()
 local on=a.fitted[k]~=0
 return on,"aux",by[k][on and a.fitted[k] or a.nextFit[k]][3]
end
function M.position(S,q,part,at,hidden)
 local d=S.data
 local a=d.aux or fresh()
 if a.fitted.pump==1 or S.objects["svc_crimp155"] then part("crimp155","crimp155",a.fitted.pump==1 and at(.180,.274,-.29) or hidden,q) end
 for k,p in pairs(sockets) do
  local pos=at(p[1],p[2],p[3])
  local available=not p[4] or d.top[p[4]]
  if available and S.service and (d.service.stage=="stand" or d.service.stage=="vehicle" and shadetree_maintenance) then S.serviceTargets["aux"..k]=pos end
  local spun=shadetree_motion806 and shadetree_motion806.spin(S,k,q) or q
  -- Bolted to the balancer, so it turns with the same crank angle.
  if k=="pulley" and d.bottom then spun=quatFromEuler(0,-math.rad(S.angle806 or d.bottom.angle or 0),0)*q end
  if shadetree_parts120 and (k=="pump" or k=="fan" or k=="starter" or k=="pulley") then
   local n=a.fitted[k]
   local show=available and n>0
   shadetree_parts120.hardware(S,{id="aux"..k,forward=k=="fan" or k=="starter" or k=="pulley",bolts=hardware(k,n)},show and pos or nil,spun,part,hidden)
   if k=="pump" and (show or S.objects.svc_pumpBracket120) then part("pumpBracket120","pumpBracket120",show and pos or hidden,q) end
  end
  for n,item in ipairs(by[k]) do
   local visible=available and a.fitted[k]==n
   local shape=cond180.mesh(item[4],cond180.fitted(d,item[4]))
   cond180.each(item[4],function(mesh)
    local on=visible and mesh==shape
    if on or S.objects["svc_"..mesh] then
     part(mesh,mesh,on and pos or hidden,spun)
    end
   end)
  end
 end
 local held=S.grip10 and d.bay1000 and d.bay1000.items[S.grip10]
 local belt=held and held.part090 and held.part090.kind=="belt" and not held.part090.owner
 if S.service and a.fitted.alt>0 and a.fitted.pulley>0 and (M.belted230(d) or S.grip10=="unit_auxBelt" or belt) then
  -- Upper tangent of the crank and alternator V grooves, clear of the fan hub.
  S.serviceTargets.auxbelt230=at(-.123,.430,a.fitted.pulley==2 and -.195 or -.192)
 end
 local b=d.bay1000 and d.bay1000.mounted090
 local inner=b and b.belt and b.belt.wear>=70 and d.top.belt and cond180.mesh("belt",3)=="belt"
 local outer=b and b.auxBelt and b.auxBelt.wear>=70 and M.belted230(d) and cond180.mesh("auxBelt",3)=="auxBelt"
 if inner or S.objects.svc_crack091 then part("crack091","wear513PumpBelt",inner and at(0,.36,-.21) or hidden,q) end
 if outer or S.objects.svc_glaze091 then part("glaze091","wear513Belt",outer and S.mount or hidden,q) end
 local bp,bq=S.mount,q
 if shadetree_motion806 and shadetree_motion806.belt then bp,bq=shadetree_motion806.belt(S,q) end
 for i,id in ipairs({"auxBelt","auxSportBelt"}) do
  local visible=M.belted230(d) and a.fitted.alt>0 and d.top.belt and a.fitted.pulley==i
  if visible or S.objects["svc_"..id] then part(id,id,visible and bp or hidden,bq) end
 end
 -- Flange bolts ride on the header transform used by surgery.position.
 if shadetree_parts120 then
  for b=1,2 do
   local s=b==1 and -1 or 1
   local fitted=d.top and d.top.exhaust[b]
   shadetree_parts120.hardware(S,{id="exhaust"..b,side=true,bolts=manifolds[S.data.aux and S.data.aux.fitted[b==1 and "left" or "right"] or 1] or manifolds[1]},fitted and at(s*.238,0,-.237) or nil,
    b==1 and quatFromEuler(0,0,math.pi)*q or q,part,hidden)
  end
 end
end
local function side(i) return i==1 and "left" or "right" end
function M.exhaust(d,id)
 local i=tonumber(id:match("^exhaust([12])$"))
 if not i or not d.top.exhaust[i] or not d.aux then return end
 local n=d.aux.nextFit.exhaust
 d.aux.fitted[side(i)]=n
 return by.exhaust[n][3].." fitted   /   bank "..i
end
function M.header(d,i)
 local a=d.aux or fresh()
 local n=d.top.exhaust[i] and a.fitted[side(i)] or a.nextFit.exhaust
 return by.exhaust[n][4],by.exhaust[n][3]
end
function M.fault(d,ignition)
 if not d.aux then return end
 local f=d.aux.fitted
 if f.starter==0 then return "Starter missing" end
 if f.pump==0 and not (shadetree_efi120 and shadetree_efi120.replaces(d,"pump")) then return "No fuel pump" end
 if not ignition and (f.pulley==0 or f.alt==0 or f.fan==0) then return "Incomplete accessory drive" end
end
function M.trim(d,rpm)
 if not d.aux or rpm<=900 then return 0 end
 local f=d.aux.fitted
 local speed=math.min(1,(rpm-900)/4600)
 local high=math.min(1,math.max(0,(rpm-2400)/3000))
 local cam=math.min(1,(d.top.cam-1)/3)
 local gain=(f.fan==2 and .009*speed^2 or 0)+(f.pulley==2 and .005*speed or 0)
 if f.pump==2 and d.loc.quad==0 then gain=gain+.012*high^2 end
 for i=1,2 do
  local n=f[side(i)]
  if d.top.exhaust[i] then
   if n==2 then gain=gain+.013*math.max(0,1-math.abs(rpm-3400)/2500)
   elseif n==3 then gain=gain+speed*((.029+.014*cam)*high-.012*(1-high)) end
  end
 end
 return gain
end
return M
