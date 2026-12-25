-- Redline single-turbo conversion. Uses a collector bridge, so neither bank
-- needs a second set of headers. The charge elbow contains a water/air core.
local M={}
local fmt=string.format
local body={-.355,.239,.001}
local studs={{-.065,-.054,-.078},{.065,-.054,-.078}}
local list={
 {"turboHot130","Collector bridge + 44 mm wastegate",480,{-.355,.185,-.09},"Both exhaust banks required. Fit below the left turbine flange. Includes crossover, wastegate and four psi spring.",{{-.056,-.072,0},{.056,-.072,0}}},
 {"turbo62130","Apex 62 street turbo",890,body,"Early spool. Fit on the collector bridge. Retains the four psi gate spring without a controller.",studs,62},
 {"turbo76130","Apex 76 street/strip turbo",1250,body,"Midrange response and less hot-side restriction on a modified 353 or 383.",studs,76},
 {"turbo88130","Apex 88 race turbo",1695,body,"Late spool. Needs engine speed, displacement and a suitable launch ratio to earn its keep.",studs,88},
 {"turboDrain130","Braided oil supply and return",79,{-.284,.234,.022},"Fit to the center housing after securing the turbo. Includes the gravity return."},
 {"turboDump130","Stainless turbo downpipe",215,{-.355,.059,-.041},"Clamps behind the turbine. Disconnect before lifting the turbo."},
 {"turboCool130","Water-to-air charge cooler and hat",625,{0,0,.120},"Sealed charge pipe, cooler and throttle hat. Redline EFI on a single 4V only. Remove the round air cleaner and spacer first."},
 {"turboValve130","Piston blow-off valve",119,{-.153,.178,.149},"Press into the charge-pipe flange. Vents trapped pressure on lift."},
 {"turboDial130","Gate controller",185,{-.416,.007,.058},"Optional. Fit on the left inner fender to unlock the boost settings on the laptop."}
}
M.items=list
local index={}
for _,r in ipairs(list) do index[r[1]]=r end
local function state(d) return d.catalog900 and d.catalog900.turbo end
local function turbo(s)
 for i=2,4 do if s and s.on[list[i][1]] then return list[i] end end
end
local function new() return {owned={},on={},psi=4} end
function M.valid(s)
 if type(s)~="table" or type(s.owned)~="table" or type(s.on)~="table" or type(s.psi)~="number" or s.psi%1~=0 or s.psi<4 or s.psi>14 then return false end
 for k,x in pairs(s.owned) do if x~=true or not index[k] then return false end end
 local n=0
 for k,x in pairs(s.on) do
  if x~=true or not s.owned[k] then return false end
  if index[k][7] then n=n+1 end
 end
 local t=s.on
 if n>1 or n>0 and not t.turboHot130 or n==0 and (t.turboDrain130 or t.turboDump130 or t.turboCool130 or t.turboDial130) then return false end
 return not t.turboValve130 or t.turboCool130==true
end
function M.size(d)
 local r=turbo(state(d))
 return r and r[7] or 0
end
function M.target(d)
 local s=state(d)
 if not turbo(s) then return 0 end
 return s.on.turboDial130 and s.psi or 4
end
function M.has(d,k) local s=state(d);return s and s.on[k] end
local function needs(d)
 if d.performance and d.performance.roots and d.performance.roots.base then return "Remove the blower first" end
 if not d.top.exhaust[1] or not d.top.exhaust[2] then return "Fit both exhaust banks first" end
end
local function inlet(d)
 if not shadetree_efi120 or not shadetree_efi120.installed(d) then return "Fit Redline EFI on a single 4V intake" end
 if d.loc.base==0 then return "Remove the round air cleaner and base first" end
 if shadetree_street120 and shadetree_street120.rise(d)>0 then return "Lift the spacer first" end
end
function M.fault(d)
 local s=state(d)
 if not s or not s.on.turboHot130 then return end
 local t=s.on
 return needs(d) or not turbo(s) and "Open turbo flange" or not t.turboDrain130 and "Connect turbo oil supply and return"
  or not t.turboDump130 and "Connect turbine downpipe" or inlet(d) or not t.turboCool130 and "Fit charge cooler and hat"
  or not t.turboValve130 and "Fit blow-off valve on charge pipe" or nil
end
function M.parts120(d)
 local s=state(d)
 local out={}
 for _,p in ipairs(list) do
  local k=p[1]
  out[#out+1]={id=k,key=k,label=p[2],model=k,kind="service",owned=s and s.owned[k] or false,installed=s and s.on[k] or false,bolts=p[6],size="1/2",torque=22}
 end
 return out
end
function M.elbow(d,i)
 if M.has(d,"turboHot130") and d.top.exhaust[i] then
  local a=d.aux and d.aux.fitted
  return "turboElbow"..i.."x"..(a and a[i==1 and "left" or "right"] or 1)
 end
end
function M.position120(S,q,part,at,hidden)
 for i=1,2 do
  local active=M.elbow(S.data,i)
  for j=1,3 do
   local k="turboElbow"..i.."x"..j
   if active==k or S.objects["svc_"..k] then part(k,k,active==k and at(0,0,0) or hidden,q) end
  end
 end
 local s=state(S.data)
 for _,p in ipairs(list) do
  local id=p[1]
  local on=s and s.on[id]
  local target=at(unpack(p[4]))
  if on or s and s.owned[id] and S.grip10=="unit_"..id then S.serviceTargets[id]=target end
  if on or S.objects["svc_"..id] then part(id,id,on and target or hidden,q) end
 end
end
local live=setmetatable({},{__mode="k"})
function M.fit120(d,r,on)
 local id=r.id
 local s=state(d)
 if not s or not s.owned[id] or on==not not s.on[id] then return false,"Check the mount" end
 local p=index[id]
 local t=s.on
 if on then
  local why=needs(d)
  if why then return false,why end
  if p[7] then
   if turbo(s) then return false,"Remove the other turbo first" end
   if not t.turboHot130 then return false,"Fit the collector bridge first" end
  elseif id~="turboHot130" and not turbo(s) then return false,"Seat the turbo first" end
  if id=="turboCool130" then
   why=inlet(d)
   if why then return false,why end
  end
  if id=="turboValve130" and not t.turboCool130 then return false,"Fit the charge pipe first" end
 else
  if id=="turboHot130" and turbo(s) then return false,"Lift the turbo first" end
  if p[7] and (t.turboDrain130 or t.turboDump130 or t.turboCool130 or t.turboDial130) then return false,"Remove the charge pipe, controller, oil lines and downpipe first" end
  if id=="turboCool130" and t.turboValve130 then return false,"Release the blow-off valve first" end
 end
 t[id]=on or nil
 if id=="turboDial130" then s.psi=4 end
 live[d]=nil
 return true,p[2]..(on and " seated" or " removed")
end
function M.rows(d)
 local s=state(d) or new()
 local rows={}
 for i,p in ipairs(list) do
  local k=p[1]
  local paid=s.owned[k]
  local place=shadetree_parts120 and shadetree_parts120.location(d,k) or "In stock"
  local spec="Single turbo   /   EFI only   /   "..place
  rows[i]={family="turbo",name=p[2],label=p[2],action=paid and "Owned" or "Buy",mesh=k,part120=k,price=not paid and p[3] or nil,
   owned=paid or false,installed=s.on[k] or false,location=place,spec=spec,tip=p[5],detail=p[5],lines={spec,p[5],"Choose one turbo and all supporting parts. Controller optional."}}
 end
 if s.on.turboDial130 then
  for i,step in ipairs({-1,1}) do
   local label=step<0 and "Lower boost" or "Raise boost"
   local spec=fmt("%d psi target   /   4–14 psi",s.psi)
   local tip="Check lambda, inlet temperature and knock after each pull. Lift off if pressure falls or the mixture goes lean."
   rows[#rows+1]={family="turbo",name=label,label=label,spec=spec,tip=tip,action=fmt("%+d psi",step),lines={spec,tip}}
  end
 end
 return rows
end
function M.buy(d,i)
 local p=list[i]
 local c=d.catalog900 or shadetree_catalog900.new()
 local s=c.turbo or new()
 if not p then
  if not s.on.turboDial130 or (i~=#list+1 and i~=#list+2) then return false,"Fit a boost controller first" end
  local psi=s.psi+(i==#list+1 and -1 or 1)
  if psi<4 or psi>14 then return false,"Boost target outside 4–14 psi" end
  s.psi=psi
  live[d]=nil
  return true,fmt("Boost target   /   %d psi",psi)
 end
 local k=p[1]
 if s.owned[k] then return false,p[2].."   /   "..shadetree_parts120.location(d,k) end
 local b=shadetree_business.ensure(d)
 if b.economy and b.cash<p[3] then return false,"Insufficient cash" end
 if not shadetree_parts120 or not shadetree_bay1000 then return false,"Workshop unavailable" end
 local old,prior=d.catalog900,c.turbo
 d.catalog900,c.turbo=c,s
 s.owned[k]=true
 if not shadetree_parts120.reconcile(d) then
  s.owned[k]=nil
  d.catalog900,c.turbo=old,prior
  shadetree_parts120.reconcile(d)
  return false,"Clear space on the back shelves"
 end
 shadetree_business.post700(d,b,p[2],-p[3])
 return true,p[2].."   /   "..shadetree_parts120.location(d,k)
end
function M.config(d,p)
 if M.size(d)==0 or M.fault(d) then return end
 p=p or shadetree_tune.report(d)
 return {M.size(d),M.target(d),p.cfm,p.dcr,p.octane,p.advance,p.capacity}
end
function M.estimate(a,p,rpm)
 local solver=require("stgTurbo130")
 local b=solver.solve(a,rpm,1)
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
  if previous and shadetree_sound500 and shadetree_sound500.play then
   shadetree_sound500.play("relief130",math.min(.34,.09+v[15]*.017),1.12-(v[14]-62)*.007)
  end
 end
 live[d]={armed=armed,psi=v[10]/100,iat=v[11]/10,rpm=v[12],back=v[13]/100,target=v[15],lambda=v[5]/1000,knock=v[6]/1000}
 return true
end
function M.reading(d) return M.size(d)>0 and live[d] or nil end
return M
