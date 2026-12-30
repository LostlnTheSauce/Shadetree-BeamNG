local showroom141=extensions and require("shadetreeShowroom440")
local tires090=extensions and require("stgTire090") or dofile("mod/lua/common/stgTire090.lua")
-- Persistent object identities are local to one motor. Coordinates are garage-local.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local M={}
local under180=extensions and require("stgUnder180") or dofile("mod/lua/common/stgUnder180.lua")
local up=vec3(0,0,1)
local spare090=extensions and require("stgFreight090") or dofile("mod/lua/common/stgFreight090.lua")
local bin100=extensions and require("stgBin100") or dofile("mod/lua/common/stgBin100.lua")
local partsTray=extensions and require("stgPartsTray140") or dofile("mod/lua/common/stgPartsTray140.lua")
local lay100=extensions and require("stgLay100") or dofile("mod/lua/common/stgLay100.lua")
local wear510=extensions and require("stgWear510")
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local function repairs() return shadetree_parts and shadetree_parts.repair510 end
local wheels360=extensions and require("shadetreeWheel360") or dofile("mod/lua/common/shadetreeWheel360.lua")
M.capture360=wheels360.capture
M.validWheel500=wheels360.valid
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function bag(d)
 if not d.bay1000 then d.bay1000={items={},next=1,equipped={},turned={}} end
 return d.bay1000
end
local A=shadetree_assembly
local names={carb="Factory two-barrel",sport="Street two-barrel",quad="Four-barrel",base="Base plate",filter="Air filter",lid="Air cleaner lid",iron="Iron intake",dual="Dual plane",oldL="Left gasket",oldR="Right gasket",newL="Left gasket",newR="Right gasket"}
local sale={{"carb",135},{"sport",215},{"quad",350},{"iron",120},{"dual",245},{"filter",18},{"lid",42},{"base",36}}
function M.stock090(key)
 for i,r in ipairs(sale) do if r[1]==key then return r[2],i end end
end
-- A loose piston is carried and placed as one complete assembly. Its
-- origin is the wrist pin, 145 mm above the big end and 171 above the base.
local assemblyBounds={x=0,y=0,z=-.171,w=.1012,l=.1012,h=.2104}
-- Loose plug meshes include threads and a ground strap below the hex seat.
local plugBounds={x=0,y=0,z=-.0235,w=.024,l=.023,h=.0885}
-- The clip-on hubcap is built from the game's own mesh, face up at rest.
local capBounds={x=0,y=0,z=-.0204,w=.2553,l=.2558,h=.0407}
local function bounds(m) return m=="hubcap090" and capBounds or m=="piston" and assemblyBounds or m=="plug" and plugBounds or shadetree_bounds1000[m] or wheels360.bounds500(m) or {x=0,y=0,z=0,w=.19,l=.14,h=.12} end
-- Keep packed and unpacked mesh origins consistent, including asymmetric
-- pieces such as hoses and parts laid on their side.
function M.cargoPose170(o,point,rot)
 local g=bounds(o.model)
 if o.lay100 or o.across240 then
  rot=(lay100.turn(o) or quatFromEuler(0,-math.pi*.5,0))*rot
  return point+up*(o.h*.5)-rot*vec3(g.x,g.y,g.z+g.h*.5),rot
 end
 return point-rot*vec3(g.x,g.y,g.z),rot
end
function M.showBundle170(id,o,p,q,show)
 for i,v in ipairs(shadetree_bundle1000.models(o.bundle)) do show("grp"..id.."_"..i,v.model,p+q*vec3(v.x,v.y,v.z),q) end
 local group=shadetree_bundle1000
 if group.bench142(o.bundle) then
  for i,n in ipairs(o.bundle.bolts) do
   local seat=p+q*group.stud142(o.bundle,i)
   show("carbStud"..id.."_"..i,"stud180",seat,q)
   show("carbNut"..id.."_"..i,"flange180",seat+q*vec3(0,0,(3-n)*.0045),quatFromEuler(0,0,n*1.7)*q)
  end
 end
end
-- The water neck sits 182 mm ahead of the carb and 51 mm above the intake deck.
local neck184=vec3(0,.182,.051)
function M.showNeck184(d,id,o,p,q,show)
 local rec=o.neck184
 if not rec or not shadetree_systems then return end
 local seat=p+q*neck184
 local model="m4thermostat"..rec.n
 local cool=shadetree_systems.cool550
 local mesh=cool and cond180.mesh(model,cond180.level(cool.wear(d,"thermostat",rec.n))) or model
 show("neck"..id..mesh,mesh,seat,q)
 for i,a in ipairs(shadetree_systems.neck142.bolts) do
  local n=rec.stops["fixthermostat"..i]
  show("neckBolt"..id.."_"..i,"hex105",seat+q*vec3(a[1],a[2],a[3]+(3-n)*.004),quatFromEuler(0,0,n*1.5)*q)
 end
end
local function item(model,label)
 local g=bounds(model)
 return {model=model,label=label,x=0,y=0,z=0,yaw=0,w=math.max(.02,g.w),l=math.max(.02,g.l),h=math.max(.012,g.h),sleep=true,material=model=="filter" and "rubber" or "metal"}
end
function M.valid(d)
 local b=d.bay1000
 if b==nil then return true end
 if type(b)~="table" or b.park160~=nil and b.park160~=true then return false end
 if shadetree_carry1000 and shadetree_carry1000.check and not shadetree_carry1000.check(d) then return false end
 if shadetree_minors1000 and not shadetree_minors1000.valid(d) then return false end
 if type(b)~="table" or type(b.next)~="number" or b.next<1 or b.next%1~=0 or type(b.items)~="table" or type(b.turned)~="table" or type(b.equipped)~="table" then return false end
 local repairTags={}
 local pockets=d.parts and d.parts.tray142
 if pockets then
  if type(pockets)~="table" then return false end
  for _,r in pairs(pockets) do
   if type(r)~="table" or type(r.tag)~="string" or repairTags[r.tag] then return false end
   repairTags[r.tag]=true
  end
 end
 local unitTags={}
 local tireTags={}
 for id,v in pairs(b.items) do
  if type(id)~="string" or not id:match("^[%w_]+$") or type(v)~="table" or type(v.model)~="string" or not v.model:match("^[%w_]+$") or not shadetree_loose1000.valid(v) then return false end
  if v.cb065 and not shadetree_metering900.rebuild065.validItem(v) then return false end
  if v.at060 and (not shadetree_undercar or not shadetree_undercar.automatic060.validItem(v)) then return false end
  if v.repair510 and (not repairs() or not repairs().validItem(v,repairTags)) then return false end
  if not tires090.valid(v.tire090,tireTags) or not tires090.valid(v.rubber090,tireTags) then return false end
  if not spare090.validPart(v,unitTags) then return false end
  if (v.cage360~=nil or v.wheel2302~=nil) and not wheels360.valid(v) then return false end
  if v.neck184~=nil and not (shadetree_systems and shadetree_systems.validNeck184(v.neck184) and (v.bundle or A.intakes[v.key])) then return false end
  if v.hurt180~=nil and not (type(v.hurt180)=="number" and v.hurt180>0 and v.hurt180<=100) then return false end
  if v.key and not names[v.key] or v.source and d.loc[v.source]~=-2 then return false end
  if v.cargo and (not shadetree_carry1000.valid(v.cargo) or not d.carry1000 or not d.carry1000.items[v.cargo.uid]) or v.bundle and not shadetree_bundle1000.valid(v.bundle) then return false end
 end
 if shadetree_roadside170 and not shadetree_roadside170.valid(d) then return false end
 if shadetree_parts120 and not shadetree_parts120.valid(d) then return false end
 if shadetree_delivery170 and not shadetree_delivery170.valid(d) then return false end
 return true
end
local function onSite170(S,id,o)
 return not shadetree_roadside170 or shadetree_roadside170.visible(S,id,o)
end
local function ground170(S) return S.road170 and S.road170.floor or S.centre end
local function active170(S,items)
 if not shadetree_roadside170 then return items end
 if not S.road170 then
  local filtered=false
  for _,o in pairs(items) do if o.road170 or o.trunk170 then filtered=true;break end end
  if not filtered then return items end
 end
 local out={}
 for id,o in pairs(items) do if onSite170(S,id,o) then out[id]=o end end
 return out
end
local function floor(S)
 local v=S.bench-S.centre
 return v:dot(S.rot*vec3(1,0,0)),v:dot(S.rot*vec3(0,1,0))
end
local function supports(S)
 if S.road170 then return {} end
 local svc=S.service~=nil or S.transfer~=nil
 local decor=S.data and S.data.business and S.data.business.decor500
 local inserts=decor and decor.spares160
 if S.surfaces10 and S.inserts160==inserts and S.park10==S.cartParked and S.tray130==svc then return S.surfaces10 end
 S.tray130=svc
 S.park10=S.cartParked
 local t={}
 local function box(x,y,z,w,l,h,material)
  t[#t+1]={x=x,y=y,z=z,w=w,l=l,h=h,material=material or "wood"}
 end
 local bx,by=floor(S)
 if S.loft130 then
  bin100.supports(S,box)
  box(bx,-.28,0,1,6.74,.90)
  -- The strip of the ignition tray that the plugs lie on.
  box(bx+.05,by+1.5,.90,.80,.10,.018,"metal")
  box(6.56,6.16,0,.74,2.68,.901)
  box(-6.11,5.73,0,.951,2.43,.9195)
  box(-6.44,5.73,1.27,.31,2.39,.03,"metal")
  box(-6.22,7.48,0,.63,.84,.914,"metal")
  box(.89,6.71,0,2.81,.88,.934)
  box(-4.78,1.475,0,1.20,5.45,.84)
  box(-4.78,3.65,.84,.74,.64,.005,"metal")
  box(-4.78,2.62,.84,.44,.75,.08,"metal")
  box(-4.78,2.79,.92,.28,.32,.032,"metal")
  box(-4.78,2.451,.92,.293,.32,.25,"metal")
  box(-4.78,1.14,.84,.80,1.63,.089,"metal")
  box(-4.78,-.69,.84,1.20,.96,.05)
 else
 box(bx,by,0,.92,1.40,.90)
 box(1.10,3.6,0,1.32,.65,.93)
 box(.89,6.71,0,2.81,.88,.934)
 box(4.48,-.65,0,.73,1.71,1.14)
 box(2.34,2.34,0,.66,.47,.84,"metal")
 box(-2.35,-1.72,0,1.35,.68,.929)
 box(-2.79,S.cartParked and 2.39 or 1.14,0,.716,1.63,.929,"metal")
 box(-1.95,-.69,0,1.3,.89,.899)
 end
 for _,x in ipairs({-1.85,3.73}) do
  if S.loft130 then for _,z in ipairs({.18,.69,1.04,1.39}) do box(x,6.97,z-.03,2.36,.61,.03) end
  else for i=0,4 do box(x,6.97,.15+i*.51,2.36,.61,.03) end end
 end
 if not S.loft130 then
 for _,x in ipairs({-3.36,6.01}) do box(x,1.52,0,.22,12,3.85) end
 box(1.32,7.56,0,9.3,.22,3.85)
 box(-2.875,-4.5,0,.75,.2,3.8);box(4.2,-4.5,0,3.4,.2,3.8)
 if shadetree_battery130 then shadetree_battery130.surface(box) end
 end
 S.inserts160=inserts
 if inserts and shadetree_decor500 then shadetree_decor500.supports(S.data,box) end
 if shadetree_delivery170 then shadetree_delivery170.supports(S,box) end
 if shadetree_tripod070 then shadetree_tripod070.supports(S,box) end
 S.surfaces10=t;return t
end
M.supports340=supports
-- The fixed stands on the back bench. Parts already lying there keep their
-- place, but a new one goes beside a stand, never inside it.
local function clear099(S)
 local list=supports(S)
 if not S.objects or not S.objects.fx_tagHeads then return list end
 local rack=S.objects.fx_vise1==nil or S.data.business and S.data.business.careerSlot==10
 if S.clear099 and S.clear099.from==list and S.clear099.rack==rack then return S.clear099.list end
 local t={}
 for i,o in ipairs(list) do t[i]=o end
 for _,b in ipairs(shadetree_fixtures1000.solids099(rack)) do t[#t+1]=b end
 S.clear099={from=list,rack=rack,list=t}
 return t
end
local function nearest(S,items,eye,f,skip)
 local rel=eye-ground170(S)
 local right,forward=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 local x,y,z=rel:dot(right),rel:dot(forward),rel.z
 local a,b,c=f:dot(right),f:dot(forward),f.z
 local best,face,hit=3.1
 local function inside(p,u)
  local t=math.cos(u.yaw or 0);local r=math.sin(u.yaw or 0)
  local dx,dy=x+a*p-u.x,y+b*p-u.y
  return math.abs(dx*t-dy*r)<u.w*.5+.013 and math.abs(dx*r+dy*t)<u.l*.5+.013
 end
 local function test(u,loose)
  local top=u.z+u.h
  local p=(top-z)/c
  if p>.04 and p<best and inside(p,u) then best,face,hit=p,top,loose and u or nil end
 end
 -- 0.99: aiming at the front of a bench or shelf means its top, just in
 -- from that edge, not the floor behind the face.
 local function side(u)
  local top=u.z+u.h
  if top>1.5 or top>=z or c>=0 then return end
  local t,r=math.cos(u.yaw or 0),math.sin(u.yaw or 0)
  local ox,oy=x-u.x,y-u.y
  local lo,hi=.04,best
  local function slab(p,d,h)
   if math.abs(d)<.000001 then if math.abs(p)>h then hi=-1 end return end
   local m,n=(-h-p)/d,(h-p)/d
   if m>n then m,n=n,m end
   lo,hi=math.max(lo,m),math.min(hi,n)
  end
  slab(ox*t-oy*r,a*t-b*r,u.w*.5);slab(ox*r+oy*t,a*r+b*t,u.l*.5)
  slab(z-u.z-u.h*.5,c,u.h*.5)
  if hi<lo or lo<=.04 or z+c*lo>=top-.0005 then return end
  best,face,hit=lo,top,nil
  local flat=math.sqrt(a*a+b*b)
  return flat>.001 and .12/flat or 0
 end
 local into=0
 if c<-.01 then
  if -z/c<best and z>=0 then best,face=-z/c,0 end
  for _,u in ipairs(supports(S)) do
   local was=best
   test(u)
   if best~=was then into=0 end
   into=side(u) or into
  end
  local was=best
  for id,u in pairs(items) do if id~=skip and not u.haul390 and onSite170(S,id,u) then test(u,true) end end
  if best~=was then into=0 end
 end
 -- Aimed past arm's reach: the floor a step ahead, where the outline shows.
 if not face and c<.05 and z>=0 then
  local flat=math.sqrt(a*a+b*b)
  if flat>.1 then return x+a/flat*1.7,y+b/flat*1.7,0 end
 end
 -- hit: the loose item whose top was aimed at, the only one a placement may stack on
 if face then return x+a*(best+into),y+b*(best+into),face,hit end
end
-- A long gasket should be easy to grab at either end without stealing the
-- part in the next slot. Test the oriented footprint, taking the nearest
-- face. Keep a forgiving halo for very thin parts and small hardware.
local function clip130(p,a,h,lo,hi)
 h=h*.5+.013
 if math.abs(a)<.000001 then
  if math.abs(p)<=h then return lo,hi end
  return
 end
 local l,r=(p-h)/a,(p+h)/a
 if l>r then l,r=r,l end
 lo,hi=math.max(lo,l),math.min(hi,r)
 if hi>=lo then return lo,hi end
end
local function available130(S,id,o)
 return not o.haul390 and not o.press080 and onSite170(S,id,o) and not (shadetree_crew100 and shadetree_crew100.claimed(S.data,id))
end
-- One size check for the creeper's route, prompt, hands and camera. Held at
-- the floor clamp, a taller part would sit in front of the rider's eye.
function M.small150(S,id,o)
 return o and id~=partsTray.id and available130(S,id,o)
  and not (o.box170 or o.dock130 or o.chest095 or o.bundle or o.cargo or o.wheel2302 or o.tire090 or o.drive240 or o.at060)
  and (math.max(o.w,o.l)<=.36 and o.h<=.18 or under180.handy(o))
end
function M.low150(S)
 local D=shadetree_direct1000
 return D and D.rolling099 and D.rolling099(S)
end
local function looseBox(S,o,x,y)
 local rolling=S.roll360 and S.roll360.item==o
 local h=rolling and S.roll360.radius*2 or o.h
 local c,s=math.cos(o.yaw or 0),-math.sin(o.yaw or 0)
 local p=ground170(S)+S.rot*vec3(o.x,o.y,o.z+h*.5+(rolling and S.roll360.lift or 0))
 return {origin=p,x*c+y*s,y*c-x*s,up,half={o.w*.5,o.l*.5,h*.5}}
end
local function ray(S,eye,f,items,skip550)
 local surface=castRayStatic(eye,f,3)
 local limit=math.min(2.7,surface+.14)
 local x,y=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 local dx,dy=f:dot(x),f:dot(y)
 -- Only see into a rack through its open front. Stop at its sides,
 -- back and floor even when the walking hull is the first ray hit.
 if S.loft130 and dy>.001 and surface<2.7 then
  local hit=eye+f*surface-S.centre
  local hx=hit:dot(x)
  if math.abs(hit:dot(y)-6.645)<.025 and hit.z>0 and hit.z<2.26 then
   for _,cx in ipairs({-1.85,3.73}) do
    if math.abs(hx-cx)<1.195 then
     local _,far=clip130(cx-hx,dx,2.39,0,math.min(2.7-surface,.65/dy))
     if far then
      local _,zfar=clip130(1.13-hit.z,f.z,2.26,0,far)
      if zfar then limit=surface+zfar end
     end
    end
   end
  end
 end
 -- A real face under the cursor always beats a near miss. Within one
 -- surface, rank by aim along the part's long axis. This also handles a
 -- spring lying on a large casting without reaching through the casting.
 local front,best,seen=nil,nil,{}
 -- One transform per ray. Reject distant parts using the sphere around
 -- the padded box, before allocating vectors, rotating or checking claims.
 local rel=eye-ground170(S)
 local ex,ey,ez=rel:dot(x),rel:dot(y),rel.z
 local roll=S.roll360
 for id,o in pairs(items) do
  if id~=skip550 and not o.haul390 and not o.press080 then
   local reach=limit
   local moving=roll and roll.item==o
   local height=moving and roll.radius*2 or o.h
   local rx,ry,rz=o.x-ex,o.y-ey,o.z+height*.5+(moving and roll.lift or 0)-ez
   local t=rx*dx+ry*dy+rz*f.z
   local wide=.5*math.max(o.w,o.l,height)
   local pad=.019+.017*t
   -- The largest half-extent bounds every axis, including a turning wheel.
   if t>0 and t<reach+wide+.08 and rx*rx+ry*ry+rz*rz-t*t<=3*(wide+pad)^2 then
    local box=looseBox(S,o,x,y)
    local lo=aim130.ray(box,eye,f,0,reach)
    if (lo or aim130.ray(box,eye,f,pad,reach)) and available130(S,id,o) and not aim130.hidden186(S,eye,lo and eye+f*lo or box.origin) then
     local v,h=box.origin-eye,box.half
     local axis=wide==h[3] and box[3] or wide==h[2] and box[2] or box[1]
     local mid=h[1]+h[2]+h[3]-wide-math.min(h[1],h[2],h[3])
     local e=axis-f*axis:dot(f)
     local offset=v-f*t
     local at=math.max(mid-wide,math.min(wide-mid,-offset:dot(e)/math.max(.0001,e:dot(e))))
     local miss=(offset+e*at):length()
     local score=miss/(pad+mid)+math.min(.24,mid)
     if id==partsTray.id then score=score+2 end
     if S.aim099==id then score=score*.82 end
     if lo then front=math.min(front or lo,lo) end
     seen[#seen+1]={id=id,depth=lo,score=score,box=box}
    end
   end
  end
 end
 for _,h in ipairs(seen) do
  if not front or h.depth and h.depth<=front+.009 then
   if not best or h.score<best.score or h.score==best.score and h.id<best.id then best=h end
  end
 end
 if best then return best.id,best.depth~=nil,best.box,best.depth end
end
M.pick184=ray
M.inspect140=(extensions and require("stgInspect140") or dofile("mod/lua/common/stgInspect140.lua"))(bounds,ray,names,available130,aim130)
local function key(b)
 local own=shadetree_crew100 and shadetree_crew100.serial(b)
 if own then return own end
 local k="p"..b.next;b.next=b.next+1;return k
end
M.key100=key
local function capture(d,k)
 local v={owned=copy(d.owned[k])}
 if k=="filter" and shadetree_street120 then v.variant=shadetree_street120.variant(d) end
 if A.defs[k] then v.tune=copy(d.tune);v.cb065=copy(d.carb065 and d.carb065[k]);v.meter=copy(d.meter900 and d.meter900[k]) end
 if d.catalog900 and k~="filter" then v.variant=k=="quad" and d.catalog900.carb or k=="dual" and d.catalog900.intake or nil end
 if (k=="quad" or k=="dual") and v.variant and v.variant>1 then v.paid090=(k=="quad" and "c" or "i")..v.variant end
 return v
end
local function restore(d,k,v)
 if v.owned then d.owned[k]=copy(v.owned) end
 if k=="filter" and shadetree_street120 then shadetree_street120.restore(d,v.variant or 1) end
 if A.defs[k] then
  if v.tune then
   local tune=d.tune or shadetree_tune.new()
   for _,k2 in ipairs({"primary","secondary","valve","pump","idle","mix","float"}) do
    if v.tune[k2]~=nil then tune[k2]=v.tune[k2] end
   end
   -- Defaults are stored as absent keys. Do not inherit the previous
   -- body's rear float, pump nozzle or secondary spring setting.
   tune.float2,tune.squirt,tune.spring900=v.tune.float2,v.tune.squirt,v.tune.spring900
   -- A saved one-knob carb replaces both side trims on the previous body.
   tune.mixL,tune.mixR=v.tune.mixL,v.tune.mixR
   d.tune=tune
  end
  if d.carb065 or v.cb065 then d.carb065=d.carb065 or {};d.carb065[k]=copy(v.cb065) end
  if d.meter900 or v.meter then d.meter900=d.meter900 or {};d.meter900[k]=copy(v.meter) end
 end
 local c=d.catalog900
 if c and v.variant then
  if k=="quad" then c.carb,c.stageCarb=v.variant,v.variant elseif k=="dual" then c.intake,c.stageIntake=v.variant,v.variant end
 end
end
-- The 4V slot is shared. A loose part must keep its own catalog identity.
local function partName(k,c)
 local C=shadetree_catalog900
 local row
 if C and c then
  if k=="dual" and C.intakes then row=C.manifold186 and C.manifold186(c.intake) or C.intakes[c.intake]
  elseif k=="quad" and C.carbs then row=c.carb==11 and C.efi or C.carbs[c.carb] end
 end
 return row and row[1] or names[k]
end
local function refreshLabel(o)
 if o.bundle then
  local t=o.bundle
  if t.intake=="dual" then o.label=partName("dual",t.catalog900 or {intake=1}).." assembly" end
 elseif (o.key=="dual" or o.key=="quad") and o.info and o.info.variant then
  o.label=partName(o.key,{intake=o.info.variant,carb=o.info.variant})
 end
end
local function stock(S,k)
 local d=S.data
 local m=shadetree_installed.model(S,k,A.seals[k] and "seal" or k)
 local v=item(m,m=="efiBody120" and "Redline 4150 EFI" or partName(k,d.catalog900) or k)
 v.key=k;v.source=k;v.yaw=d.yaw[k] or 0;v.info=capture(d,k)
 if k=="carb" then
  local w=100-v.info.owned.condition
  v.part090=copy(d.bay1000.carb090)
  if v.part090 then v.part090.wear=w else spare090.record(d,v,k,nil,w) end
 end
 return v
end
local function setfloor(d,k)
 d.loc[k]=-2;d.floor[k]={0,0,-.9}
end
local function recover(s,v,id)
 local items=s.items
 local yaw=v.yaw or 0
 local w,l=partsTray.foot(v,yaw)
 if l>.60 then
  if v.l<=.60 then yaw,w,l=0,v.w,v.l
  elseif v.w<=.60 then yaw,w,l=math.pi*.5,v.l,v.w end
 end
 local function clear(x,y,z)
  for k,a in pairs(items) do
   if k~=id and not a.haul390 and z<a.z+a.h+.003 and z+v.h+.003>a.z then
    local aw,al=partsTray.foot(a,a.yaw or 0)
    if math.abs(a.x-x)<(w+aw)*.5+.012 and math.abs(a.y-y)<(l+al)*.5+.012 then return false end
   end
  end
  shadetree_loose1000.rest130(v,x,y,z,yaw)
  v.chest095=nil
  return true
 end
 for _,x in ipairs({-1.85,3.73}) do
  for i=1,3 do for j=-3,3 do
   local px,z=x+j*.31,s.layout170 and ({.69,1.04,1.39})[i] or .18+i*.51
   if v.h<(s.layout170 and i<3 and .315 or .47) and l<=.60 and math.abs(px-x)+w*.5<=1.16 and clear(px,6.97,z) then return true end
  end end
 end
 for i=0,6 do for j=0,10 do
  local x,y=-2.62+j*.69,4.23+i*.29
  if y+l*.5<6.26 and clear(x,y,0) then return true end
 end end
 return false
end
M.bag120,M.recover120,M.item120,M.key170,M.stock195=bag,recover,item,key,stock
function M.deliver120(d,k,model,label,variant)
 local b=bag(d)
 local v=item(model,label)
 v.key=k;v.info={owned=copy(d.owned[k]),variant=variant}
 if (k=="quad" or k=="dual") and variant and variant>1 then v.info.paid090=(k=="quad" and "c" or "i")..variant end
 if v.info.owned then v.info.owned.condition=100;v.info.owned.jet=2;v.info.tune=shadetree_tune.new() end
 if shadetree_delivery170 then
  if d.delivery170 and #d.delivery170.orders>=100 then return false,"Collect existing orders first" end
  local order=shadetree_delivery170.ship(d,v)
  return true,shadetree_delivery170.title(order).."   /   See Coming to you on the laptop"
 end
 if not recover(b,v) then return false,"Clear space on the back shelves" end
 local id=key(b);b.items[id]=v
 return true,label.."   /   "..(v.z>0 and "Back shelves" or "Shop floor")
end
local function location140(items,o)
 if o.trunk170 then return "In the trunk" end
 if o.road170 then return "Left by the road" end
 if type(o.chest095)=="table" and o.chest095.n then return "Tool chest   /   Drawer "..tostring(o.chest095.n) end
 if partsTray.on(items[partsTray.id],o) then return "On the red parts tray" end
 if bin100.inside(o) then return "Scrap pile" end
 if o.y< -9 then return "Outside" end
 if o.z<.1 then return "On the shop floor" end
 if math.abs(o.y-6.97)<.34 and math.min(math.abs(o.x+1.85),math.abs(o.x-3.73))<1.2 then
  local level=o.z>=1.38 and 4 or o.z>=1.03 and 3 or o.z>=.68 and 2 or 1
  return (o.x<0 and "Left" or "Right").." rear shelf   /   Level "..level
 end
 if o.y>6.2 and math.abs(o.x-.89)<1.43 then return "Back bench" end
 if math.abs(o.x-4.46)<.53 and math.abs(o.y+.28)<3.4 then return "Laptop bench" end
 if math.abs(o.x+4.78)<.63 and math.abs(o.y-1.475)<2.76 then return "Long bench" end
 if o.x< -5.6 and o.y>4.5 then return "Wash bench" end
 return "Set down in the garage"
end
function M.rows(d)
 local out={}
 for _,r in ipairs(sale) do out[#out+1]={name=names[r[1]],price=r[2],mesh=r[1],spec="In stock   /   Same-day pickup",action="Buy spare",tip="It shows under Coming to you on the laptop. Each part keeps its own settings."} end
 if shadetree_delivery170 then
  for _,r in ipairs(out) do r.spec="In stock   /   Truck delivery";r.tip="Boxed on the pallet outside between the garage doors. The laptop shows when it lands. Each part keeps its own settings." end
 end
 local b=bag(d)
 local ids={}
 for id,o in pairs(b.items) do if not o.haul390 and not o.press080 then ids[#ids+1]=id end end
 table.sort(ids)
 if #ids==0 then out[#out+1]={name="No spares yet",spec="Shelves are empty",tip="Loose engine parts you take off or have delivered are listed here with where they are.",none119=true} end
 for _,id in ipairs(ids) do
  local o=b.items[id]
  local where=location140(b.items,o)
  if o.trunk170 then
   out[#out+1]={id=id,name=o.label,spec=where,tip="Release the latch above the plate and lift it out of the trunk.",none119=true}
  elseif id==partsTray.id then
   out[#out+1]={name=o.label,spec=where,tip="Set small parts on the mat, then pick up the tray to move them together.",none119=true}
  else
   out[#out+1]={name=o.label,spec=where,tip="Can't reach it? Move it to a free space on the back shelves.",action="Recover",id=id}
  end
 end
 local t=d.business and d.business.trunk170
 for _,k in ipairs({"oilJug","coolantJug","jack","stand1","stand2","stand3","stand4"}) do
  if t and t.deployed and t.deployed[k] then
   local name=({oilJug="Oil jug",coolantJug="Coolant jug",jack="Floor jack"})[k] or "Jack stand "..k:sub(-1)
   out[#out+1]={name=name,spec="Left by the road",tip="Retrieve misplaced equipment at its usual place in the garage.",id="roadTool170_"..k,action="Retrieve equipment",roadTool170=k}
  end
 end
 return out
end
function M.buy(d,i)
 local t=sale[i];local b=bag(d)
 if not t then
  local r=M.rows(d)[i]
  if r and r.roadTool170 then
   d.business.trunk170.deployed[r.roadTool170]=nil
   return true,"Returned to the garage"
  end
  if r and r.id and b.items[r.id].trunk170 then return false,"Unload at the trunk" end
  if shadetree_battery130 and r and r.id and not b.items[r.id].road170 and shadetree_battery130.onPad(b.items[r.id]) then return false,"Lift the battery from the orange charger" end
  if not r or not r.id or not recover(b,b.items[r.id],r.id) then return false,"No clear space" end
  b.items[r.id].road170=nil
  return true,"Returned to stock area"
 end
 local k,price=t[1],t[2]
 local cash=shadetree_business.ensure(d)
 if cash.economy and cash.cash<price then return false,"Insufficient cash" end
 local v=item(k,names[k]);v.key=k;v.info={owned=copy(d.owned[k])}
 if v.info.owned then v.info.owned.condition=100;v.info.owned.jet=2;v.info.tune=shadetree_tune.new() end
 if k=="quad" or k=="dual" then v.info.variant=1 end
 if shadetree_delivery170 then
  if k=="carb" then
   spare090.record(d,v,k,nil,0)
   v.part090.refund=cash.economy and price or nil
  end
  local o=shadetree_delivery170.ship(d,v)
  if not o then return false,"Delivery unavailable   /   No charge" end
  if cash.economy then shadetree_business.post700(d,cash,names[k],-price) end
  return true,shadetree_delivery170.title(o).."   /   Delivery to the pallet outside between the garage doors"
 end
 if not recover(b,v) then return false,"Clear space on the shelves" end
 if cash.economy then shadetree_business.post700(d,cash,names[k],-price) end
 local id=key(b);b.items[id]=v
 return true,names[k].."   /   "..id.." on the back shelves"
end

local function localize(S,p)
 local r=p-ground170(S)
 return r:dot(S.rot*vec3(1,0,0)),r:dot(S.rot*vec3(0,1,0)),r.z
end
local function hold(eye,f,o,S)
 -- Looking down shortens f cross up. Carry a tall intake assembly beside
 -- the reticle even when looking straight at the floor.
 local side=f:cross(up)*.22
 if o and o.bundle then
  local cam=core_camera and core_camera.getQuat and core_camera.getQuat()
  side=cam and cam*vec3(.35,0,0) or (side:length()>.001 and side:normalized() or vec3(1,0,0))*.35
 end
 local pos=eye+f*.69+side-up*.23
 if not (S and S.centre and S.rot and o and o.w and o.l and o.h) or S.view140 or o.wheel2302 or o.bundle or o.model==partsTray.id then return pos end
 -- Pull the hands in when the swept footprint reaches a worktop or the
 -- engine. Keep yaw and the free-placement preview independent of carry.
 local cam=core_camera and core_camera.getQuat and core_camera.getQuat()
 if cam then side=cam*vec3(.22,0,0) end
 pos=eye+f*.69+side-up*(.23+math.min(.13,o.h*.43))
 local right,front=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
 local rel=pos-ground170(S)
 local x,y=rel:dot(right),rel:dot(front)
 local c,s=math.abs(math.cos(o.yaw or 0)),math.abs(math.sin(o.yaw or 0))
 local w,l=(c*o.w+s*o.l)*.5,(c*o.l+s*o.w)*.5
 local lift=0
 for _,b in ipairs(S.surfaces10 or {}) do
  local top=b.z+b.h
  if top<1.6 and top>rel.z-.09 and rel.z+o.h>b.z-.08 then
   local edge=math.max(math.abs(x-b.x)-w-b.w*.5,math.abs(y-b.y)-l-b.l*.5)
   if edge<.09 then lift=math.max(lift,(top+.025-rel.z)*math.min(1,1-edge/.09)) end
  end
 end
 if S.mount and not S.under then
  local v=pos-S.mount
  local approach=math.max(math.abs(v:dot(right))-.59-w,math.abs(v:dot(front))-.60-l)
  if approach<.23 and v.z+o.h>-.55 and v.z<.38 then
   local a=math.min(1,1-approach/.23)
   pos=pos-f*(a*.19)
  end
 end
 pos.z=math.max(pos.z,math.min(eye.z-.15,pos.z+lift),ground170(S).z+.025)
 return pos
end
local function stockSeat(S,k,model)
 local W=shadetree_workshop
 if not (W and W.seat130 and names[k]) then return end
 local p,q,scale=W.seat130(S,k)
 if p then return aim130.mesh(p,q,bounds(model or (A.seals[k] and "seal" or k)),scale) end
end
-- Older garages use numbered bench slots for induction parts. Pick the
-- part itself before consulting the larger slot and recovery areas.
local function stockBox(S,k)
 local p=S.pos and S.pos[k]
 if not p or not names[k] then return end
 if S.data.loc[k]==0 then return stockSeat(S,k) end
 local q=S.rot*quatFromEuler(0,0,S.data.yaw[k] or 0)
 return aim130.mesh(p,q,bounds(A.seals[k] and "seal" or k))
end
function M.stockAt130(S,eye,f,limit)
 local key,depth
 for _,k in ipairs(A.parts) do
  local n=S.data.loc[k]
  if names[k] and n and (n>0 or n==-2) and S.pos[k] and (S.pos[k]-eye):length()<limit+.45 then
   local box=stockBox(S,k)
   local t=box and aim130.ray(box,eye,f,.008,limit)
   if t and (not depth or t<depth) and (n>0 or not M.hidden(S.data,k)) then key,depth=k,t end
  end
 end
 if key then return key,eye+f*depth end
end
-- A near miss on the engine should never turn a fitting attempt into
-- setting the part on the floor behind the block.
local function overMotor(S,eye,f)
 if not S.mount then return false end
 local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
 return aim130.ray(aim130.box(S.mount+q*vec3(0,0,-.19),q,.84,.96,.95),eye,f,.015)~=nil
end
local function near(S,eye,f)
 if not S.mount then return false end
 local held=S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 local k=held and (held.key or held.bundle and held.bundle.intake) or S.hand
 local box=stockSeat(S,k,held and held.model)
 if box then
  local pad=S.seat130==k and .085 or .060
  return aim130.ray(box,eye,f,pad)~=nil,box,k
 end
 if A.seals[k] and shadetree_workshop and shadetree_workshop.sealAim241 then
  local miss,t=aim130.off(shadetree_workshop.sealAim241(S,k,eye,f),eye,f)
  if t>0 and t<2.25 and miss<.065 then return true end
 end
 if not k or not names[k] and not (held and held.bundle) then return overMotor(S,eye,f) end
 local miss,t=aim130.off(S.mount,eye,f)
 return t>0 and t<2.25 and miss<.19
end
function M.hidden(d,k)
 local b=d.bay1000
 if b and type(b.vacant094)=='table' and b.vacant094[k] and d.loc[k]==-2 then return true end
 if type(d.absent182)=='table' and d.absent182[k] and d.loc[k]==-2 then return true end
 if b and k=="carb" and b.issuedCarb090 and d.loc.carb==-2 then return true end
 if k=="nut" and d.captive1000 then return true end
 if b then for _,o in pairs(b.items) do
  if o.source==k or o.bundle and shadetree_bundle1000.contains(o.bundle,k) then return true end
 end end
 return false
end
-- Only shift items resting on retired surfaces. No changes to custom garages.
function M.moveShelves170(S)
 if not S.loft130 then return end
 local b=bag(S.data)
 if b.layout170 then return end
 b.layout170=true
 for k,v in pairs(b.items) do
  if k~=S.grip10 then
   if math.abs(v.y-6.97)<.34 and math.min(math.abs(v.x+1.85),math.abs(v.x-3.73))<1.21 then
    if math.abs(v.z-1.2)<.005 then v.z=1.04
    elseif math.abs(v.z-1.71)<.005 then v.z=1.39
    elseif math.abs(v.z-2.22)<.005 then recover(b,v,k) end
   elseif math.abs(v.x-1.1)<.68 and math.abs(v.y-4.68)<.34 and math.abs(v.z-.93)<.01 then
    v.x,v.y=v.x-4.65,v.y-7.03
   elseif math.abs(v.x+3.35)<.68 and math.abs(v.y+1.94)<.36 and math.abs(v.z-.929)<.01 then
    recover(b,v,k)
   elseif math.abs(v.x-4.86)<.38 and math.abs(v.y+3.05)<.87 and math.abs(v.z-1.14)<.01 then
    recover(b,v,k)
   end
  end
 end
end
function M.moveBenches171(S)
 if not S.loft130 then return end
 local b=bag(S.data)
 if b.layout171 then return end
 local function relocate(v,x,y,h)
  local dx,dy,dz=x-v.x,y-v.y,h-v.z
  v.x,v.y,v.z=x,y,h
  if v.rx then v.rx=v.rx+dx end
  if v.ry then v.ry=v.ry+dy end
  if v.rz then v.rz=v.rz+dz end
 end
 for k,v in pairs(b.items) do
  if k~=S.grip10 then
   local x,y,h=v.x,v.y,v.z
   if x>2.77 and x<3.88 and y>=-2.04 and y<=3.10 and h>=.885 then
    relocate(v,x+1.17,y,h)
   elseif math.abs(x+4.92)<.45 and math.abs(y-(b.park160 and 2.39 or 1.14))<.85 and h>=.92 then
    relocate(v,x+.14,b.park160 and y-1.25 or y,h)
   elseif math.abs(x+3.35)<.65 and math.abs(y+.69)<.52 and h>=.88 then
    relocate(v,x-1.43,y,h)
   elseif math.abs(x+3.26)<.37 and math.abs(y-1.08)<.26 and h>=.83 then
    relocate(v,x-1.52,y-1.03,h)
   elseif math.abs(x+3.28)<.42 and math.abs(y-2.62)<.27 and h>=.90 then
    relocate(v,x-1.5,y,v.dock130 and .952 or math.max(h,.92))
   elseif math.abs(x+3.32)<.41 and math.abs(y-3.77)<.36 and h>=.83 then
    relocate(v,x-1.46,y,h)
   elseif h<.82 and (math.abs(x+4.78)<.60 and y>=-1.25 and y<=4.2 or math.abs(x-4.46)<.5 and y>=-3.65 and y<=3.09) then
    -- Keep floor parts reachable beside a newly occupied footprint.
    relocate(v,x>0 and 3.30 or -3.54,y,h)
   end
  end
 end
 b.layout171=true
end
function M.position(S,spawn,move)
 M.inspect140.state(S)
 S.atBench060,S.atNose060,S.joint068,S.bench186=nil,nil,nil,nil
 if not S.road170 then
  M.moveShelves170(S)
  M.moveBenches171(S)
  M.stockPlugs170(S)
 end
 local b=bag(S.data)
 if S.loft130 and not b.layout230 then
  for k,o in pairs(b.items) do
   if k~=S.grip10 then
    if o.dock130 and math.abs(o.x+4.61)<.005 and math.abs(o.y-2.62)<.005 then
     o.x,o.y,o.z,o.yaw=-4.78,2.79,.952,-math.pi/2
     o.rx,o.ry,o.rz=o.x,o.y,o.z
    elseif math.abs(o.x+3.55)<.67 and math.abs(o.y+3.43)<.34 and o.z>.91 then
     recover(b,o,k)
    end
   end
  end
  b.layout230=true
 end
 if S.loft130 and not b.rail2301 then
  for k,o in pairs(b.items) do
   if k~=S.grip10 then
    -- The old bench had no loose support. Keep any saved washer items
    -- with the basin and clear floor parts under the new footprints.
    if math.abs(o.x+6.22)<.32 and math.abs(o.y-6.25)<.43 and o.z>=.919 then
     o.y,o.z=o.y+1.23,o.z+.021
     o.rx,o.ry,o.rz=o.x,o.y,o.z
    elseif o.x< -5.63 and o.x> -6.62 and o.y>4.51 and o.y<7.91 and o.z<.94 then
     if recover(b,o,k) then o.rx,o.ry,o.rz=o.x,o.y,o.z end
    end
   end
  end
  b.rail2301=true
 end
 if not S.road170 then
  bin100.clear(S)
  bin100.position(S,spawn,move)
  partsTray.ensure(S,b,item,supports)
 end
 -- In the hand a part is upright again, whoever picked it up.
 lay100.upright(b.items[S.grip10])
 if not b.lay100 then
  -- Parts an older version left standing on end lie down where they are.
  b.lay100=true
  for k,o in pairs(b.items) do
   local z=o.z
   if k~=S.grip10 and o.sleep and z>=-1 and lay100.recline(o,bounds(o.model)) then
    local ok,_,px,py,top=shadetree_loose1000.probe(b.items,supports(S),o,o.x,o.y,z,o.yaw,{stack=false})
    if ok and math.abs(top-z)<.02 and (px-o.x)^2+(py-o.y)^2<.02 then o.x,o.y,o.z,o.rx,o.ry,o.rz=px,py,top,px,py,top else lay100.upright(o) end
   end
  end
 end
 local used={}
 local meshes=S.meshes10 or {};S.meshes10=meshes
 local shape,o180
 local shapes=S.shapes180 or {};S.shapes180=shapes
 local function show(k,m,p,q)
  if m~="hubcap090" and not shadetree_bounds1000[m] and not wheels360.bounds500(showroom141 and showroom141.customerBase(m) or m) and not (wear510 and wear510.visual(m)) then return end
  local mesh=shadetree_minors1000 and shadetree_minors1000.loose and shadetree_minors1000.loose(m) or m
  if shape then
   -- The part looks the way it is, wherever it lies.
   local worse=cond180.mesh(mesh,shape)
   if worse==mesh and m~=mesh then
    -- A sound part has no worn mesh. It must not fall back to the base model.
    local base=cond180.mesh(m,shape)
    if base~=m then worse=base end
   end
   if o180 and o180.at060 and m==o180.model then worse=cond180.show(S.data,o180) end
   mesh=worse
  end
  if shapes[k] and shapes[k]~=mesh and S.objects[k] then
   local obj=scenetree.findObjectById(S.objects[k]);if obj then obj:delete() end
   S.objects[k]=nil
   if S.pose805 then S.pose805[k]=nil end
  end
  shapes[k]=mesh
  if not S.objects[k] then spawn(k,mesh,true) end
  move(k,p,q);used[k]=true;meshes[k]=true
  if S.at192 then S.road192=S.road192 or {};S.road192[k]=true end
 end
 local tray=S.grip10==partsTray.id and b.items[partsTray.id]
 local load=tray and partsTray.load(b.items,S)
 local trayPos=tray and hold(core_camera.getPosition(),core_camera.getForward(),tray)
 for id,o in pairs(b.items) do
  -- Chassis work already draws its own upright wheel in hand.
  if onSite170(S,id,o) and not o.haul390 and not (S.under and S.under.looseWheel==id) and not (shadetree_crew100 and shadetree_crew100.claimed(S.data,id)) then
   shape,o180=cond180.item(S.data,o),o
   S.at192=S.near192 and S.near192[id]
   local g=bounds(o.model)
   local q=quatFromEuler(0,0,o.yaw)*S.rot
   local p=S.grip10==id and hold(core_camera.getPosition(),core_camera.getForward(),o,S) or ground170(S)+S.rot*vec3(o.x,o.y,o.z)
   if load and load[id] then p=trayPos+S.rot*vec3(o.x-tray.x,o.y-tray.y,tray.h) end
   if S.grip10==id and S.posture155 and S.posture155.roll then p.z=math.max(S.centre.z+.04,p.z) end
   local tilt=S.grip10~=id and shadetree_loose1000.pitch360 and shadetree_loose1000.pitch360(o)
   if tilt then
    local height=(o.h*math.abs(math.cos(tilt))+o.l*math.abs(math.sin(tilt)))*.5
    q=quatFromEuler(tilt,0,0)*q
    local lie=lay100.turn(o)
    if o.across240 then q=quatFromEuler(0,-math.pi*.5,0)*q elseif lie then q=lie*q end
    p=p+up*height-q*vec3(g.x,g.y,g.z+g.h*.5)
   elseif o.across240 or o.lay100 then
    q=(lay100.turn(o) or quatFromEuler(0,-math.pi*.5,0))*q
    p=p+up*(o.h*.5)-q*vec3(g.x,g.y,g.z+g.h*.5)
   elseif not o.wheel2302 then p=p-q*vec3(g.x,g.y,g.z) end
   if o.minor then
    local part=shadetree_minors1000.part(S.data,o.minor.kind,o.minor.id)
    for _,k in ipairs(part and part.hide or {}) do
     if S.objects[k] then move(k,S.centre-up*30,S.rot) end
    end
   end
   -- Rest the detached lid gasket-side up. Its filler cap stands
   -- 14 mm taller than the opposite bolt heads, so it rocks back 2.3°.
   -- Preserve the footprint, free yaw and ordinary carried/inspection pose.
   if o.model=="cover" and o.minor and S.grip10~=id and o.sleep and not tilt and not o.lay100 and not o.across240 then
    local style=S.data.finish and S.data.finish.style or 1
    local top=style==1 and .130 or style==4 and .157 or .132
    p=p+up*(top-.0075+g.z)
    q=quatFromEuler(-.040,math.pi,0)*q
   end
   if S.view140 then p,q=M.inspect140.pose(S,o,p,q) end
   if S.grip10==id and wear510 and (o.run500 or o.sku120 or o.part090 and o.part090.owner) then p,q=require("stgServiceWear513").inspect(S,o,p,q,wear510) end
   if S.grip10==id and wear510 and S.inspect105 and shadetree_systems and shadetree_systems.cool550 then
    p,q=shadetree_systems.cool550.inspect(S,o,p,q,wear510)
   end
   if o.part090 and shadetree_maintenance and shadetree_maintenance.oil090 and shadetree_maintenance.oil090.loose(id,o,p,q,show) then
    -- A cut filter and its pleats stay where the can was placed.
   elseif o.part090 and shadetree_coach600 and shadetree_coach600.engine090 and
    shadetree_coach600.engine090.loose(id,o,p,q,show) then
    -- A faulty core keeps its witness marks when it leaves the customer car.
   elseif (o.part090 and o.part090.owner or o.trim090 and o.trim090.owner) and shadetree_service600 and shadetree_service600.running090 and
    shadetree_service600.running090.loose(S,id,o,p,q,show) then
    -- Original and used parts use the same condition mesh on and off the car.
   elseif o.ticketPart080 then
    local core=o.ticketPart080=="core" and cond180.mesh(o.model,3) or o.model
    show("part"..id.."_"..core,core,p,q)
    if o.ticketPart080=="core" and core==o.model then show("core080_"..id,o.model=="r6disc1" and "r80Score1" or "r80bell2",p,q) end
   elseif o.cb065 and shadetree_metering900.rebuild065.loose(S,id,o,p,q,show,wear510) then
    -- Complete bowl and internals share their transform.
   elseif o.run500 and shadetree_running600 and shadetree_running600.loose513 and shadetree_running600.loose513(S,id,o,p,q,show) then
    -- Running gear keeps its own spindle, side and wear record.
   elseif (o.drive240 or o.at060) and shadetree_undercar and shadetree_undercar.loose513 and shadetree_undercar.loose513(S,id,o,p,q,show) then
    -- Detached driveline, owned wear follows this unit.
   elseif wear510 and wear510.loose(S,id,o,p,q,g,show) then
    -- Diagnosable part in hand or at rest.
   elseif o.wheel2302 then
    wheels360.show(S,id,o,p,q,show,"part"..id..o.model)
   elseif o.bundle then
    M.showBundle170(id,o,p,q,show)
   else
    if (o.source=="lid" or o.source=="filter") and o.key==o.source and shadetree_installed and shadetree_installed.model then
     -- A loose stock cleaner is still the one being dressed. Independent spares
     -- have no source and retain their own finish. Same lip and footprint.
     local model=shadetree_installed.model(S,o.key,o.key)
     show("part"..id.."_"..model,model,p,q)
    elseif o.model=="cap" and o.minor and o.minor.kind=="spark" and shadetree_installed and shadetree_installed.model then
     -- Retain the saved stock footprint. Only the loose cap mesh changes.
     local model=shadetree_installed.model(S,"cap","cap")
     show("part"..id.."_"..model,model,p,q)
    elseif o.model=="cover" and o.minor and shadetree_installed and shadetree_installed.model then
     local model=shadetree_installed.model(S,"svc_"..o.minor.id,"cover")
     local style=S.data.finish and S.data.finish.style or 1
     local x=(style==1 or style==4) and .052 or .055
     local height=style==1 and .100 or style==4 and .127 or .102
     local oily=cond180.mesh(model,cond180.live(S.data,o.minor.id,model))
     show("part"..id.."_"..oily,oily,p,q)
     local grime=oily==model and wear510 and wear510.tin080 and wear510.tin080(S.data,tonumber(o.minor.id:match("^cover(%d)$")))
     if grime then show("part"..id.."_"..grime,grime,p,q) end
     for j=0,3 do
      show("captive"..id.."_"..j,"lidBolt1100",p+q*vec3(j%2==0 and -x or x,j<2 and -.145 or .145,height+.009),q)
     end
    else
     local worn=shadetree_parts120 and shadetree_parts120.shape186 and shadetree_parts120.shape186(S.data,o) or o.model
     show("part"..id..((o.box170 or worn~=o.model) and worn or ""),worn,p,q)
    end
    if shadetree_systems and shadetree_systems.cool550 then shadetree_systems.cool550.loose(S,id,o,p,q,show) end
    if o.sku120 and shadetree_parts120 then shadetree_parts120.loose(S.data,id,o,p,q,show) end
    if o.box170 and shadetree_delivery170 then shadetree_delivery170.loose(S.data,id,o,p,q,show) end
    if o.key=="lid" and S.data.captive1000 then show("nut"..id,"nut",p+q*vec3(0,0,.02),q) end
    if o.cargo and o.cargo.k=="piston" then
     show("rod"..id,"conrod",p-q*vec3(0,0,.145),q)
     show("bearing"..id,"bearingPair",p-q*vec3(0,0,.144),q)
    end
   end
   if o.neck184 then M.showNeck184(S.data,id,o,p,q,show) end
  end
 end
 shape,S.at192=nil,nil
 wheels360.finish(S)
 if not S.road170 and shadetree_delivery170 then shadetree_delivery170.position(S,show) end
 for k in pairs(meshes) do if not used[k] then
  local obj=scenetree.findObjectById(S.objects[k]);if obj then obj:delete() end
  S.objects[k]=nil;meshes[k]=nil;shapes[k]=nil
 end end
 if S.dirtyBench1000 or not S.fixtures1000Targets or not S.benchTime10 or S.benchTime10<=0 then
  if not S.road170 then shadetree_fixtures1000.position(S,spawn,move) end
  S.dirtyBench1000=nil;S.benchTime10=.65
 end
end
function M.step(S,dt)
 if not S.inspect105 or not S.grip10 then S.core510=nil end
 S.benchTime10=(S.benchTime10 or 0)-dt
 local changed=shadetree_direct1000.update(S,dt)
 if not S.road170 and shadetree_delivery170 then
  if shadetree_delivery170.update(S) then changed=true;S.wake10=true end
  shadetree_delivery170.draw(S)
 end
 local items=active170(S,bag(S.data).items)
 if S.roll360 and M.roll360(S,dt) then changed=true end
 local id=S.grip10 or S.under and S.under.looseWheel;local held=id and items[id]
 if held and lay100.upright(held) then changed=true end
 -- Keep the resting support under the tray load until the whole move commits.
 if held and id~=partsTray.id then items[id]=nil end
 local awake=S.wake10
 if not awake then for _,o in pairs(items) do if not o.haul390 and not o.sleep then awake=true;break end end end
 if not awake then S.awake184=nil end
 if awake then
  local active=items
  for k,o in pairs(items) do
   if o.haul390 or o.press080 then
    active={}
    for id,v in pairs(items) do if not v.haul390 and not v.press080 then active[id]=v end end
    break
   end
  end
  -- Once per wake: what lay on something just taken off the pile comes down.
  if S.loft130 and not S.road170 and (S.wake10 or not S.awake184) and bin100.settle(S) then changed=true end
  S.awake184=true
  local hits=shadetree_loose1000.step(active,supports(S),dt)
  if hits[1] and (hits[1].speed or 0)>.35 then
   local hit=hits[1]
   if hit.cue360 and shadetree_foley805 then
    if hit.speed>1.15 then shadetree_foley805.event(S,hit.otherMaterial=="wood" and "bench" or hit.cue360) end
   else shadetree_spark.sound("click") end
  end
  local sleep=true
  for _,o in pairs(active) do if not o.sleep then sleep=false;break end end
  S.wake10=not sleep
  if sleep then changed=true end
 end
 if held then items[id]=held end
 return changed
end
function M.prepare(d,stock170)
 if repairs() then bag(d);repairs().migrate(d) end
 for _,o in pairs(d.bay1000 and d.bay1000.items or {}) do
  refreshLabel(o)
  if o.cargo and o.cargo.k=="piston" then o.h=assemblyBounds.h end
  if o.model=="plug" then o.h=plugBounds.h end
  if repairs() and repairs().head(o) then o.h=.179 end
 end
 cond180.migrate(d)
 spare090.migrate180(d)
 if shadetree_parts120 then shadetree_parts120.reconcile(d,nil,stock170) end
 local oil=shadetree_maintenance and shadetree_maintenance.oil090
 if oil and oil.live(d) then oil.prepare(d) end
 if d.loc.ratchet==-1 then
  local occupied={}
  for _,slot in pairs(d.loc) do occupied[slot]=true end
  for i=1,15 do if not occupied[i] then d.loc.ratchet=i;break end end
 end
 if d.loc.nut~=0 and d.loc.nut~=-1 and d.wing==0 and not d.captive1000 and not M.hidden(d,"nut") then
  if d.loc.lid==0 then d.loc.nut=0;d.floor.nut=nil
  else setfloor(d,"nut");d.captive1000=true end
 end
end
local function inside105(x,y,S)
 if S and S.road170 then return shadetree_roadside170.safe(S,x,y) end
 -- Customer wheels and tools use the same floor placement as the project.
 if x and S and S.bayCar and S.loft130 and shadetree_coach600 and shadetree_coach600.parkingPoint then
  local p=shadetree_coach600.parkingPoint(true,"bayCar")
  if math.abs(x-p.x)<3.20 and math.abs(y-p.y)<3.9 then return true end
 end
 if x and shadetree_delivery170 and shadetree_delivery170.inside(x,y) then return true end
 if S and S.loft130 and x and x>=-6.60 and x< -5.6 and y>=4.51 and y<=6.95 then return true end
 if S and S.loft130 and x and x>5.9 and x<=6.93 and y>=4.82 and y<=7.45 then return true end
 if S and S.loft130 then return x and x>=-5.6 and x<=5.9 and y>=-6.65 and y<=7.45 end
 return x and x>=-3.25 and x<=5.9 and y>=-4.4 and y<=7.45 end
function M.inside192(S,x,y) return inside105(x,y,S) and true or false end
function M.active192(S) return active170(S,bag(S.data).items) end
function M.supports192(S) return supports(S) end
local function portableModel(k)
 return (k=="oilJug" or k=="coolantJug") and "m4"..k.."130" or "p5"..(k:match("^(.+)_b$") or k)
end
-- The same solver handles both directions, e.g. a wheel set beside a
-- bottle and a bottle set beside a wheel. Keep their save records separate.
local function portableItems(S,skip,includeParts)
 local spots=S.data.business and S.data.business.spots350
 if S.road170 then spots=S.road170.spots end
 local parts=includeParts and S.data.bay1000 and active170(S,S.data.bay1000.items)
 if not spots then return parts or {} end
 local out={}
 if parts then
  for id,o in pairs(parts) do out[id]=o end
 end
 for k,a in pairs(spots) do
  if k~=skip and not (S.data.business.trunk170 and S.data.business.trunk170[k]) then
   local v=item(portableModel(k),k)
   v.x,v.y,v.z,v.yaw=a[1],a[2],a[3],a[4]
   out[includeParts and "portable350_"..k or k]=v
  end
 end
 return out
end
function M.roll360(S,dt)
 return wheels360.step(S,dt,portableItems(S,nil,true),supports(S))
end
-- Released items fall from the hand but are slid sideways out of other items and off loose
-- items they were not aimed at; stacking only if nothing clear is within reach.
local function release105(S,v,x,y,z)
 local L=shadetree_loose1000
 local items=portableItems(S,nil,true)
 local ok,_,px,py,top=L.probe(items,clear099(S),v,x,y,z,v.yaw,{stack=false,drop=true})
 if not ok then ok,_,px,py,top=L.probe(items,clear099(S),v,x,y,z,v.yaw,{drop=true}) end
 if ok and inside105(px,py,S) then return px,py,math.max(z,top) end
 return x,y,z
end
-- 0.15.5: a set-down aim that just misses a clear spot snaps to the nearest
-- one on the same surface within this radius. Preview uses the same value.
local SNAP155=.35
-- A loose piece under a bench or shelf can be reached by aiming at the floor
-- in front of it: the nearest hidden item within reach of that floor point.
local function reach155(S,eye,f,items)
 if f.z>-.05 then return end
 local x,y,z=localize(S,eye)
 local t=-z/f.z
 if t>3.2 then return end
 local px,py=x+f:dot(S.rot*vec3(1,0,0))*t,y+f:dot(S.rot*vec3(0,1,0))*t
 local L,surf=shadetree_loose1000,supports(S)
 local best,id=.5
 for k,o in pairs(items) do
  if k~=S.grip10 and available130(S,k,o) and o.z<.6 and L.hidden(items,surf,k) then
   local dx,dy=o.x-px,o.y-py
   local gap=math.max(0,math.sqrt(dx*dx+dy*dy)-.5*math.max(o.w,o.l))
   local ex,ey=o.x-x,o.y-y
   if gap<best and ex*ex+ey*ey<2.6*2.6 then best,id=gap,k end
  end
 end
 return id
end
M.reach155=reach155
local held105
-- Resolve the resting pose without changing stock, wear or the gripped
-- object. Tall parts often take more space on their side than in the hand.
local function plan130(S,eye,f)
 local held,id=held105(S)
 if not held then return end
 local x,y,z,on=nearest(S,bag(S.data).items,eye,f,id)
 if not inside105(x,y,S) then return end
 local L=shadetree_loose1000
 local items=portableItems(S,nil,true)
 if id==partsTray.id then return partsTray.plan(S,items,clear099(S),x,y,z) end
 local v={}
 for k,n in pairs(held) do v[k]=n end
 if lay100.recline(v,bounds(v.model)) then
  if id then
   local other={}
   for k,o in pairs(items) do if k~=id then other[k]=o end end
   items=other
  end
 else v=held end
 local yaw=L.align(v.yaw)
 local tray=items[partsTray.id]
 -- The rim, the mat and every part already on it all mean the tray.
 if tray and on and (on==tray or partsTray.over(tray,on)) then
  local surf,mat=clear099(S),tray.z+tray.h
  local tx,ty=partsTray.spot(tray,v,items,surf,x,y,yaw)
  if not tx then return v,false,ty,x,y,z,yaw end
  local ok,kind,px,py,top=L.probe(items,surf,v,tx,ty,mat,yaw,{stack=tray})
  if ok and math.abs(px-tx)+math.abs(py-ty)<.001 and math.abs(top-mat)<=.004 and inside105(px,py,S) then
   return v,true,kind,px,py,top,yaw
  end
  return v,false,"Use a clear spot inside the rim",x,y,z,yaw
 end
 local ok,kind,px,py,top=L.probe(items,clear099(S),v,x,y,z,yaw,{stack=on or false,reach=SNAP155})
 if ok and inside105(px,py,S) then return v,true,kind,px,py,top,yaw end
 return v,false,"blocked",x,y,z,yaw
end
local function put(S,eye,f,drop,stow170)
 local d=S.data;local b=bag(d)
 local id=S.grip10
 local v=id and b.items[id]
 local k=S.hand
 local x,y,z,angle
 if stow170 then x,y,z=0,0,0
 elseif drop then
  x,y,z=localize(S,hold(eye,f,v,S))
 else
  local resting,ok,kind
  resting,ok,kind,x,y,z,angle=plan130(S,eye,f)
  if resting and not ok then return false,kind=="blocked" and "Need a clear spot" or kind end
 end
 if not stow170 and not inside105(x,y,S) then return false,S.road170 and "Aim at level ground near the car" or "Aim at a clear surface inside the bay" end
 if id==partsTray.id then return partsTray.put(S,x,y,z) end
 if not v and k and names[k] then v=stock(S,k) end
 if drop and id and v and v.wheel2302 then
  local ok,msg=wheels360.release(S,v,f,x,y,z,portableItems(S,nil,true),supports(S))
  if ok~=nil then return ok,msg end
 end
 if not v then
  local c,msg=shadetree_carry1000.stow(S)
  if not c then return false,msg end
  v=item(shadetree_carry1000.model(c),shadetree_carry1000.label(c));v.cargo=c
  if repairs() and repairs().head(v) then v.h=.179 end
 end
 local slot=id or (v.source and b.equipped[v.source]) or key(b)
 b.items[slot]=v
 v.yaw=angle or shadetree_loose1000.align(v.yaw)
 lay100.recline(v,bounds(v.model))
 if not drop then shadetree_loose1000.rest130(v,x,y,z,v.yaw) end
 if drop then
  x,y,z=release105(S,v,x,y,z)
  v.x,v.y,v.z=x,y,z
  if shadetree_loose1000.release360 then
   local right,forward=S.rot*vec3(1,0,0),S.rot*vec3(0,1,0)
   local walking=gameplay_walk and gameplay_walk.isWalking and gameplay_walk.isWalking()
   local walker=walking and be and be.getPlayerVehicle and be:getPlayerVehicle(0)
   local speed=walker and walker.getVelocity and vec3(walker:getVelocity())
   local dx,dy=speed and speed:dot(right) or 0,speed and speed:dot(forward) or 0
   shadetree_loose1000.release360(v,f:dot(right),f:dot(forward),dx,dy)
  else shadetree_loose1000.drop(v,0,0,0) end
 end
 if shadetree_roadside170 then shadetree_roadside170.placed(S,slot,v) end
 if v.source=="carb" then b.carb090=nil end
 if v.source then b.equipped[v.source]=nil;setfloor(d,v.source) end
 if not drop and shadetree_foley805 then shadetree_foley805.event(S,(v.z or 0)<.28 and "floor" or "bench") end
 S.grip10=nil;S.hand=nil;S.wake10=true
 if stow170 then return true,nil,slot end
 return true
end
-- A bare intake lifted with its thermostat housing on becomes a carried part
-- right away, so the housing has something to stay with.
function M.grip184(S)
 local d=S.data
 local rec=shadetree_systems and shadetree_systems.takeNeck184(d)
 if not rec then return end
 local ok,_,slot=put(S,nil,nil,false,true)
 if not ok then shadetree_systems.seatNeck184(d,rec);return end
 bag(d).items[slot].neck184=rec
 S.grip10=slot
end
-- Stock parts and cargo use the normal removal ledger. The preview
-- must not create a spare, change ownership or consume a part.
function M.cargo170(S,commit)
 if S.grip10 or not (S.hand or S.carry) then return end
 local o,id=held105(S)
 if not o or id then return end
 if not commit then return o end
 local ok,msg,slot=put(S,nil,nil,false,true)
 if not ok then return nil,nil,msg end
 return bag(S.data).items[slot],slot
end
function M.looseAt240(S,eye,f,skip550)
 local b=S.data.bay1000
 -- A logical expression collapses multiple returns and loses hit depth.
 if b and b.items then return ray(S,eye,f,b.items,skip550) end
end
function M.wheelAt(S,eye,f)
 local items=S.data.bay1000.items
 local id=ray(S,eye,f,items)
 if id and (items[id].wheel2302 or items[id].drive240 or items[id].at060) then return id end
end
-- A small part within arm's reach of the creeper. Fittings and chassis work
-- on the crosshair keep it, so a bolt in front of a part still turns.
function M.creeper150(S,eye,f)
 local items=S.data.bay1000 and S.data.bay1000.items
 if not items then return end
 local id,firm,box,depth=ray(S,eye,f,items)
 local o=id and items[id]
 if not M.small150(S,id,o) or o.z>.35 or (box.origin-eye):length()>1.6 then return end
 local D,U=shadetree_direct1000,shadetree_undercar
 local h=D.pick(S,eye,f)
 if h and D.keeps150(eye,f,h.pos,.03,firm,depth) then return end
 local k=U and U.target(S,eye,f)
 -- The jack, stands and board only answer from outside the car.
 if k and k~="jack" and k~="post" and k~="creeper160" and k~="handle501" and not k:match("^stand")
  and D.chassisKeeps150(S,eye,f,k,firm,depth) then return end
 return id
end
-- Takeoffs use the same object and hand as a part picked up on the floor.
-- Keep a legal resting spot in the save in case the player quits mid-carry.
function M.carry340(S,id,v,side)
 local b=bag(S.data)
 if not id then
  id=key(b)
  b.items[id]=v
  local x=(side and side%2==1) and -1.67 or 1.67
  local y=(side and side<=2) and 1.45 or -1.45
  local surfaces=supports(S)
  for j=0,7 do
   if shadetree_loose1000.place(b.items,surfaces,id,x,y*(1-j*.42),0,0) then break end
  end
  if not v.rx then v.x,v.y,v.z=x,y,.35;shadetree_loose1000.drop(v,0,0,0) end
  if S.road170 then shadetree_roadside170.placed(S,id,v) end
 end
 if S.roll360 and S.roll360.id==id then S.roll360=nil end
 S.grip10=id;S.wake10=true;S.dirtyBench1000=true
 return true,b.items[id].label..(b.items[id].wheel2302 and "   /   E   Lay flat   /   Alt X   Roll" or "   /   E   Set down   /   Alt X   Drop")
end
function M.placeWheel(S,id)
 S.grip10=id
 local ok,msg=put(S,core_camera.getPosition(),core_camera.getForward(),false)
 S.grip10=nil
 return ok,msg
end
local function seatReason(S,o)
 local d=S.data
 local k=o and o.key or S.hand
 if o and o.bundle then
  local ok,msg=shadetree_bundle1000.canSeat130(d,o.bundle)
  if not ok then return msg end
  return
 end
 if not names[k] then return "Select a part first" end
 if o and shadetree_catalog900 and shadetree_catalog900.seat090 then
  local ok,msg=shadetree_catalog900.seat090(d,k,o.info)
  if not ok then return msg end
 end
 if d.loc[k]==0 then return "Already fitted" end
 if d.loc[k]==-2 and not (o and o.source) then
  for _,old in pairs(bag(d).items) do
   if old.bundle and shadetree_bundle1000.contains(old.bundle,k) then
    -- Only transferring the attached carb requires undoing its nuts.
    -- A separate physical carb or manifold can use the vacant 4V seat.
    if (k~="dual" and k~="quad") or not o or not o.info or not o.info.variant or not shadetree_bundle1000.bench142(old.bundle) then
     if shadetree_bundle1000.bench142(old.bundle) then return "Loosen the four carb nuts on the removed intake first" end
     return shadetree_bundle1000.access142(old.bundle)
    end
   end
  end
 end
 -- Assembly.fit only changes loc. Test the live fit rules without lifting
 -- inventory, moving the player's hand or reserving shelf space.
 local tmp=setmetatable({loc=copy(d.loc)},{__index=d})
 tmp.loc[k]=-1
 local ok,msg=A.fit(tmp,k,A.mount(d),o and o.info and o.info.variant)
 if not ok then return msg end
end
-- Older saves keep the parked carb's internal parts in the engine slot.
-- Snapshot only when that slot is about to be reused by a different body.
local function parkedBody(d,b)
 for _,v in pairs(b.items) do
  local t=v.bundle
  if t and t.carb=="quad" and not t.body152 then
   local info=capture(d,"quad")
   info.variant=t.catalog900 and t.catalog900.carb or 1
   -- An early stock assembly may not have recorded any tune.
   info.tune=not t.tune and shadetree_tune and shadetree_tune.new() or nil
   return t,info
  end
 end
end
local function fit(S,o)
 local why=seatReason(S,o)
 if why then return false,why end
 local d=S.data;local b=bag(d)
 local k=o and o.key or S.hand
 if o and o.bundle then
  local hold=b.items[S.grip10];b.items[S.grip10]=nil
  -- A replacement manifold put back on the bench can still be the live
  -- slot's source. Detach it before install validates the full bay.
  local slot=o.bundle.intake
  local parked={}
  local other,body
  if o.bundle.carb=="quad" then other,body=parkedBody(d,b) end
  for _,loose in pairs(b.items) do
   if loose.source==slot or loose.source==o.bundle.carb then
    parked[loose]=loose.source;loose.source=nil
   end
  end
  local ok,msg=shadetree_bundle1000.install(d,o.bundle)
  if not ok then
   b.items[S.grip10]=hold
   for loose,source in pairs(parked) do loose.source=source end
  else
   if other then other.body152=body end
   b.equipped[slot],b.equipped[o.bundle.carb]=nil,nil
   if o.neck184 then shadetree_systems.seatNeck184(d,o.neck184) end
   S.grip10=nil;S.visualChange=true
  end
  return ok,msg
 end
 local ledger=o and shadetree_catalog900 and shadetree_catalog900.seat090
 local n=d.loc[k]
 local old
 if o and not o.source then
  if n~=-2 or not M.hidden(d,k) then
   old=stock(S,k);old.source=nil
   old.x,old.y,old.z=localize(S,S.pos[k]);old.z=math.max(0,old.z)
   if not recover(b,old) then return false,"Clear some shelf space first" end
  end
 end
 d.loc[k]=-1
 local ok,msg=A.fit(d,k,A.mount(d),o and o.info and o.info.variant)
 if not ok then d.loc[k]=n;return false,msg end
 if type(b.vacant094)=='table' then b.vacant094[k]=nil end
 if type(d.absent182)=='table' then d.absent182[k]=nil end
 if o then
  spare090.fitted(o)
  if k=="carb" then b.carb090=o.part090;b.issuedCarb090=nil end
  if old then b.items[b.equipped[k] or key(b)]=old end
  for _,p in pairs(b.items) do if p.source==k then p.source=nil end end
  if k=="quad" and n==-2 then
   local other,body=parkedBody(d,b)
   if other then other.body152=body end
  end
  if ledger then ledger(d,k,o.info,true) end
  restore(d,k,o.info or {})
  b.equipped[k]=S.grip10;b.items[S.grip10]=nil;S.grip10=nil
  if o.neck184 then shadetree_systems.seatNeck184(d,o.neck184) end
 end
 if k=="lid" and d.captive1000 then d.loc.nut=0;d.floor.nut=nil;d.captive1000=nil;d.wing=0 end
 if k=="dual" and shadetree_performance and shadetree_performance.blower186 then shadetree_performance.blower186.sync(d) end
 d.floor[k]=nil;S.hand=nil;S.visualChange=true
 return true,"Seated   /   "..partName(k,d.catalog900)
end
M.fit195=fit
function M.bundle(S)
 local d=S.data
 if S.hand or S.carry or S.grip10 or (S.mount-core_camera.getPosition()):length()>2.4 then return false,"Stand by the intake with empty hands" end
 local b=bag(d)
 local manifold=A.manifold(d) or "iron"
 local v=item(shadetree_catalog900 and shadetree_catalog900.model and shadetree_catalog900.model(d,manifold) or manifold,"Intake assembly")
 if shadetree_catalog900 and shadetree_catalog900.twin(d) then
  v.h=.503;v.l=math.max(v.l,.552)
 else v.h=.365 end
 if not recover(b,v) then return false,"Clear some shelf space first" end
 local token,msg=shadetree_bundle1000.remove(d)
 if not token then return false,msg end
 v.bundle=token;refreshLabel(v)
 v.neck184=shadetree_systems and shadetree_systems.takeNeck184(d)
 S.grip10=key(b);b.items[S.grip10]=v
 return true,msg
end

local function loaded(S)
 local c=S.data.cargo700
 for _,obj in ipairs(c and c.items or {}) do if obj.slot==0 then return true end end
 return S.carry~=nil
end
-- A union, clamp or connector is one operation, still requiring a fitting tool.
function M.fitting1100(s,kind,id)
 local t=shadetree_tools1000
 local spec=t.spec(kind,id)
 if not spec then return true end
 local c=t.current(s.data)
 if s.bare10 or c.size~=spec.size or c.tool=="torque" then
  if shadetree_spark and shadetree_spark.sound then shadetree_spark.sound("111reject") end
  return false,s.inspect105 and t.inspect(kind,id) or spec.label.."   /   Check tool    /    Alt I   Inspect"
 end
 return true
end
local function focused(S,eye,f)
 if not S.rear1000 or S.hand or S.grip10 or S.carry then return end
 local kind,id,targets
 if S.shortblock then kind,id,targets="shortblock",shadetree_shortblock.target(S,eye,f),S.bottomTargets
 elseif S.surgery then kind,id,targets="surgery",shadetree_surgery.target(S,eye,f),S.surgeryTargets
 elseif S.service then kind,id,targets="service",shadetree_service.target(S,eye,f),S.serviceTargets
 elseif S.maintenance and shadetree_battery130 then
  local key=shadetree_maintenance.target(S,eye,f)
  if key=="ground" or key=="positive" then kind,id,targets="maintenance",key,S.maintenanceTargets end
 elseif S.ignition then kind,id,targets="spark",shadetree_spark.target(S,eye,f),S.sparkTargets end
 if id and targets and targets[id] then
  local n=shadetree_direct1000.level1100(S,kind,id)
  if n or shadetree_tools1000.spec(kind,id) and (kind=="spark" or kind=="service" and not id:find("%d")) then return {kind=kind,id=id,pos=targets[id],level=n,focus1100=true} end
 end
end
-- A cover bolt and the intake rail behind it can share a pick radius
-- from a fender. Compare the projected centers before taking the rail.
local function railTarget(S,eye,f,hit)
 if not (S.ready1000 and S.serviceTargets and hit.pos) then return hit end
 local h=shadetree_direct1000.pick(S,eye,f)
 if not (h and h.kind=="service" and h.id:match("^bolt%d+$")) then return hit end
 local v,w=h.pos-eye,hit.pos-eye
 local t,u=v:dot(f),w:dot(f)
 if t<=.05 or u<=.05 then return hit end
 local a,b=(v-f*t):length(),(w-f*u):length()
 if a<=.021 and (a*u<b*t or (a<.006 and b<.006 and t<u)) then return h end
 return hit
end
local marker
-- A loose part only near the aim gives way to anything the aim is really on.
local function loose099(S,eye,f,items,aim)
 if M.low150(S) then return M.creeper150(S,eye,f) end
 local id,firm,_,depth=ray(S,eye,f,items)
 if not id then return end
 if not firm and (M.atToolChest(S,eye,f) or shadetree_fixtures1000.target(S,eye,f) or marker(S,eye,f,aim)) then return end
 -- A loose item below a bench can project onto a part or a head cradle.
 if S.pos and S.rear1000 then
  local stock,point=M.stockAt130(S,eye,f,depth or 2.7)
  if stock and (not depth or (point-eye):dot(f)<depth) then return end
  local fix=S.cradles118 and shadetree_fixtures1000.target(S,eye,f)
  if fix and (not depth or (fix.pos-eye):dot(f)<depth-.01) then return end
 end
 return id
end
-- The nitrous jet under a tube nut that is all the way loose.
function M.wetJet186(d,h)
 local wet186=h and h.kind=="service" and shadetree_performance and shadetree_performance.wet186
 return wet186 and wet186.hint(d,h.id)
end
marker=function(S,eye,f,aim)
 if shadetree_direct1000 and shadetree_direct1000.rolling099 and shadetree_direct1000.rolling099(S) then return shadetree_direct1000.pick(S,eye,f) end
 local d=S.data
 -- The carb under a blower or a turbo hat has the same wide grab area as on a bare intake. What
 -- is really under the crosshair comes first: a bolt, then the piece itself.
 local wet186=shadetree_performance and shadetree_performance.wet186 and shadetree_performance.wet186.live(d)
 local early
 local turbo186=shadetree_turbo130 and shadetree_turbo130.kit186
 if not S.hand and not S.grip10 and shadetree_direct1000 and (d.performance and (wet186 or d.performance.roots and d.performance.roots.base) or turbo186 and turbo186.on(d,"turboHot130")) then
  early=shadetree_direct1000.pick(S,eye,f)
  if early and (early.hex186 or early.solid186 and not early.wet186) then return early end
 end
 local a,k,p=aim(eye,f)
 -- A piece of the nitrous kit in plain sight, unless a line end or a nut is right there.
 if early and early.solid186 and a~="link" and a~="bolt" and a~="rail" then return early end
 -- A direct hit on the exposed gasket belongs to intake pickup. Never
 -- let the broad head box behind it steal E or the tool's scroll.
 if a=="lift" and A.seals[k] then return end
 if a=="lift" and (k=="filter" or k=="base" or k=="lid" or k=="nut") and shadetree_service and shadetree_service.cleaner141 then
  local front=shadetree_service.cleaner141(S,eye,f,2.25)
  if front then
   local h=shadetree_direct1000.pick(S,eye,f)
   -- The factory car scales down the cleaner but the hard line still
   -- terminates out front. Its 83 mm body radius can reach the paper.
   -- Require the visible fitting itself, not that broad grab radius.
   if h and h.distance<front-.015 and (h.box or aim130.off(h.pos,eye,f)<.018) then return h end
   if k=="nut" then return {kind="wing",id=k,level=d.wing,pos=p} end
   return
  end
 end
 -- On the 4V the disconnected fuel union can line up exactly with
 -- the oil filler on the far bank. Honor the nearer fitting and its HUD.
 if a=="link" and p and not (S.fluids1000 and S.fluids1000.held) then
  local ray=p+vec3(0,0,.01)-eye
  local depth=ray:dot(f)
  if depth>0 and (ray-f*depth):length()<.019 then
   local fill=shadetree_dipstick130 and S.ready1000 and shadetree_dipstick130.pick(S,eye,f)
   if fill and fill.distance and fill.distance<depth-.035 then return fill end
   return
  end
 end
 if shadetree_dipstick130 and S.ready1000 then
  local h=shadetree_dipstick130.pick(S,eye,f)
  if h then return h end
 end
 -- Intake pickups have a broad grab radius. Let a deliberate aim on a
 -- mounted part win, e.g. a spacer, wet plate or front blower carb.
 if a=="lift" and shadetree_parts120 and k~="nut" then
  local h=shadetree_direct1000.pick(S,eye,f)
  -- A visible hex or wire boot takes priority over the broad pickup
  -- area of the intake behind it, never through an intervening casting.
  if h and p and (h.fastener or h.kind=="spark" or h.kind=="service" and h.id:match("^cover%d")) then
   local v=h.pos-eye
   if v:dot(f)<(p-eye):dot(f)-.035 and (v-f*v:dot(f)):length()<.017 then return h end
  end
  if h and (h.kind=="performance" or h.kind=="service" and (h.id:match("^street") or h.id:match("^efi") or h.id:match("^fix"))) then
   local v=h.pos-eye
   if (v-f*v:dot(f)):length()<.026 then return h end
  end
 end
 if a=="lift" and k=="nut" then return {kind="wing",id=k,level=d.wing,pos=p} end
 if a=="rail" then return railTarget(S,eye,f,{kind=a,id=k,level=d.rail[k],pos=p}) end
 if a=="bolt" then return {kind=a,id=k,level=d.bolts[k],pos=p} end
 if A.installed(d) and A.manifold(d) then
  local best,hit=.034
  for i=1,8 do
   local p=S.pos["rail"..i]
   if p then
    local r=p-eye;local t=r:dot(f);local dist=(r-f*t):length()
    if t>0 and t<2 and dist<best and shadetree_service.clearIntake180(S,eye,f,p) then
     best=dist;hit={kind="rail",id=i,level=d.rail[i],pos=p}
    end
   end
  end
  if hit then return railTarget(S,eye,f,hit) end
 end
 -- The bench's broad pickup radius can overlap the trolley. Only an
 -- accurate hit on the actual cart hardware takes precedence over stock.
 if a=="take" and d.loc[k] and d.loc[k]>0 then
  local hit=shadetree_direct1000.pick(S,eye,f)
  -- The numbered bench slot can align with a bolt or casting on the
  -- stand. Do not reach through it to pick up distant stock.
  if hit and p and (hit.fastener or hit.box) and hit.distance+.06<(p-eye):dot(f) then return hit end
  if hit and hit.kind=="maintenance" and (hit.id=="pan" or hit.id=="coolantJug" or hit.id=="oilJug" or hit.id=="charger") then
   local r=hit.pos-eye
   if (r-f*r:dot(f)):length()<=.052 then return hit end
  end
 end
 if a=="link" or a=="take" or a=="lift" and (k=="dual" or k=="iron" or A.defs[k]) then return end
 return shadetree_direct1000.pick(S,eye,f)
end
local function sound111(k)
 if shadetree_spark and shadetree_spark.sound then shadetree_spark.sound("111"..k) end
end
local function wrench(S,h,delta)
 local d=S.data;local T=shadetree_tools1000
 local kind,id,n=h.kind,h.id,h.level
 if kind=="wing" and delta==0 and n==0 then
  setfloor(d,"nut");d.captive1000=true
  local ok,msg=A.lift(d,"lid")
  if not ok then d.loc.nut=0;d.floor.nut=nil;d.captive1000=nil;return false,msg end
  S.hand="lid";return true,"Wing nut stays with the lid"
 end
 local spec=T.spec(kind,id)
 local fingers=kind=="wing" or spec and spec.size=="hand" and h.fastener
 if not fingers and S.bare10 then sound111("reject");return false,"Empty hands   /   Alt R   Tools" end
 if delta==0 then
  if kind=="wing" then delta=-1 else return false,"Scroll to turn    /    Tab   Tools" end
 end
 if kind=="maintenance" and shadetree_battery130 and (id=="ground" or id=="positive") then
  local why=shadetree_battery130.check(d,id,delta)
  if why then return false,why end
 end
 local ok,msg,steps=T.check(d,kind,id,delta,n,S.inspect105,h.benchKey142)
 if ok and not fingers then S.bare10=nil;S.stroke106={age=0,delta=delta,kind=kind,id=id} end
 if not ok then
  if (delta<0 and n>0 or delta>0 and n<3) then sound111("reject") end
  return false,msg
 end
 if steps==0 then sound111("spanner");return true,msg end
 for i=1,math.abs(steps) do
  local good,why
  if h.bundle142 then h.bundle142.bolts[id]=math.max(0,math.min(3,h.bundle142.bolts[id]+delta));good=true
  elseif kind=="wing" then good,why=A.turn(d,0,delta)
  elseif kind=="rail" or kind=="bolt" then
   if kind=="rail" and A.installed(d) then d.rail[id]=math.max(0,math.min(3,d.rail[id]+delta));good=true
   else good,why=(kind=="rail" and A.turnRail or A.turn)(d,id,delta,T.current(d).size) end
  elseif h.focus1100 then good,why=shadetree_direct1000.focusTurn1100(S,h,delta)
  else good,why=shadetree_direct1000.act(S,h,core_camera.getPosition(),core_camera.getForward(),delta) end
  if not good then return i>1,why end
 end
 if shadetree_feel805 then shadetree_feel805.turn(S,h.pos,delta) end
 if kind=="wing" then shadetree_spark.sound("click")
 else
  local tool=T.current(d).tool
  if (tool=="impact" or tool=="cordless") and shadetree_systems and shadetree_systems.sound then
   local load=math.min(3,delta>0 and n+math.abs(steps) or n)
   shadetree_systems.sound("impact",tool=="impact" and .24 or .13,(tool=="impact" and 1.07 or 1.5)-.105*load)
  elseif tool=="flat" and shadetree_foley805 then shadetree_foley805.event(S,"clamp")
  elseif tool=="torque" and delta>0 and n==2 then sound111("torque")
  elseif delta>0 and n+math.abs(steps)>=3 then shadetree_spark.sound("155seat")
  elseif delta<0 and n==3 then shadetree_spark.sound("155free")
  elseif tool=="combo" then sound111("spanner")
  else sound111("ratchet") end
 end
 return true,msg
end
M.turn1100=wrench
-- The same two bolts and the same wrench as on the engine.
function M.benchNeck184(S,id,eye,f,cmd,delta)
 local o=bag(S.data).items[id]
 local rec=o and o.neck184
 if not rec or not o.sleep or o.lay100 or o.across240 then return end
 local q=quatFromEuler(0,0,o.yaw)*S.rot
 local g=bounds(o.model)
 local seat=ground170(S)+S.rot*vec3(o.x,o.y,o.z)-q*vec3(g.x,g.y,g.z)+q*neck184
 local function off(a)
  local r=a-eye;local z=r:dot(f)
  return z>0 and z<2.55 and (r-f*z):length() or 9
 end
 local best,index,pos=.022,nil,nil
 for i,a in ipairs(shadetree_systems.neck142.bolts) do
  local at=seat+q*vec3(a[1],a[2],a[3]+(3-rec.stops["fixthermostat"..i])*.004+.008)
  local miss=off(at)
  if miss<best then best,index,pos=miss,i,at end
 end
 local left=(rec.stops.fixthermostat1>0 and 1 or 0)+(rec.stops.fixthermostat2>0 and 1 or 0)
 if index and (cmd=="scroll" or not cmd and left>0) then
  local key="fixthermostat"..index
  local n=rec.stops[key]
  if not cmd then
   return shadetree_tools1000.panel194(S,"service",key,n,{name="Thermostat bolt "..index})
  end
  if not available130(S,id,o) then return false,"Part is in use" end
  return wrench(S,{kind="service",id=key,pos=pos,level=n,bundle142={bolts=rec.stops},benchKey142=id.."_"..key},delta)
 end
 if left>0 or off(seat+q*vec3(0,.01,.028))>.045 then return end
 if not cmd then return "Thermostat housing","E   Lift off" end
 if cmd~="use" then return end
 if not available130(S,id,o) then return false,"Part is in use" end
 local unit=shadetree_parts120.freeNeck184(S.data,o)
 if not unit then return false,"Clear some shelf space first" end
 S.grip10=unit;S.wake10=true;S.visualChange=true
 return true,"Thermostat   /   In hand"
end
-- Air cleaner on a loose intake: wing nut by hand, then piece by piece.
local function cleaner192(S,id,eye,f,cmd,delta)
 local d=S.data
 local o=bag(d).items[id]
 local t=o.bundle
 local group=shadetree_bundle1000
 if #t.parts<3 or group.pair192(t) or not o.sleep or o.lay100 or o.across240 then return end
 local q=quatFromEuler(0,0,o.yaw)*S.rot
 local g=bounds(o.model)
 local k=t.parts[#t.parts]
 local p=ground170(S)+S.rot*vec3(o.x,o.y,o.z)-q*vec3(g.x,g.y,g.z)+q*vec3(0,0,t.loc[k][3])
 local r=p-eye;local z=r:dot(f)
 if z<=0 or z>2.55 or (r-f*z):length()>.10 then return end
 if not cmd then
  if t.wing>0 then return shadetree_tools1000.panel194(S,"wing","nut",t.wing) end
  return k=="nut" and "Air cleaner" or partName(k,t.catalog900),k=="nut" and "E   Lift lid with wing nut" or "E   Lift off"
 end
 if not available130(S,id,o) then return false,"Part is in use" end
 if k=="nut" and (cmd=="scroll" or t.wing>0) then
  local n=math.max(0,math.min(3,t.wing+((cmd=="use" or delta<0) and -1 or 1)))
  if n==t.wing then return end
  t.wing=n;S.dirtyBench1000=true
  if shadetree_spark then shadetree_spark.sound("click") end
  return true
 end
 if cmd~="use" then return end
 local part,why=group.unstack192(d,t)
 if not part then return false,why end
 S.hand=part;S.wake10=true;S.visualChange=true
 return true,part=="lid" and "Wing nut stays with the lid" or partName(part,d.catalog900).."   /   In hand"
end
-- Reuse the normal wrench, tool sizes and saved captive turns off the car.
function M.benchCarb142(S,id,eye,f,cmd,delta)
 local d=S.data
 local b=bag(d)
 local o=b.items[id]
 local t=o.bundle
 local group=shadetree_bundle1000
 if t and #t.parts>2 then return cleaner192(S,id,eye,f,cmd,delta) end
 if not t or not o.sleep or not group.bench142(t) or o.lay100 or o.across240 then return end
 local q=quatFromEuler(0,0,o.yaw)*S.rot
 local g=bounds(o.model)
 local p=ground170(S)+S.rot*vec3(o.x,o.y,o.z)-q*vec3(g.x,g.y,g.z)
 local best,index,pos,left=.033,nil,nil,0
 for i,n in ipairs(t.bolts) do
  if n>0 then left=left+1 end
  local a=p+q*(group.stud142(t,i)+vec3(0,0,.009+(3-n)*.0045))
  local r=a-eye;local z=r:dot(f);local miss=(r-f*z):length()
  if z>0 and z<2.55 and miss<best then best,index,pos=miss,i,a end
 end
 if index then
  local n=t.bolts[index]
  if not cmd then
   return shadetree_tools1000.panel194(S,"bolt",index,n)
  end
  if cmd=="scroll" then
   if not available130(S,id,o) then return false,"Part is in use" end
   return wrench(S,{kind="bolt",id=index,pos=pos,level=n,bundle142=t,benchKey142=id.."_"..index},delta)
  end
 end
 local r=p+q*vec3(0,0,t.loc[t.carb][3]+.058)-eye
 local z=r:dot(f)
 if z<=0 or z>2.55 or (r-f*z):length()>.092 then return end
 if not cmd then return partName(t.carb,t.catalog900 or {carb=1}),left==0 and "E   Lift carb" or "E   Pick up assembly   /   "..left.." nuts attached" end
 if cmd~="use" or left>0 then return end
 if not available130(S,id,o) then return false,"Part is in use" end
 if (not t.body152 and d.loc[t.carb]~=-2) or not group.valid(t) then return false,"Check the carb assembly" end
 local k=t.intake
 local variant=k=="dual" and (t.catalog900 and t.catalog900.intake or 1)
 local model=variant and variant>1 and "inlet900"..variant or k
 local listing=variant and variant>1 and shadetree_catalog900 and shadetree_catalog900.intakes[variant]
 if variant and variant>1 and not listing then return false,"Check the manifold type" end
 local bare=item(model,partName(k,t.catalog900 or {intake=1}))
 bare.key=k;bare.info={}
 if variant then
  bare.info.variant=variant
  if variant>1 then bare.info.paid090="i"..variant end
 end
 if d.loc[k]==-2 and (not variant or variant==(d.catalog900 and d.catalog900.intake or 1)) then
  bare.source=k
  for _,part in pairs(b.items) do if part.source==k then bare.source=nil end end
 end
 for _,field in ipairs({"x","y","z","yaw","rx","ry","rz","neck184"}) do bare[field]=o[field] end
 b.items[id]=bare
 if bare.source then b.equipped[k]=nil end
 -- Keep the tune with the body. A second engine-mounted carb can be
 -- using the live tune while this one sits on the bench.
 local carb
 if t.body152 then
  local model=t.carb
  for _,part in ipairs(group.models(t)) do if part.key==t.carb then model=part.model end end
  carb=item(model,partName(t.carb,t.catalog900 or {carb=1}))
  carb.key=t.carb;carb.info=copy(t.body152)
 elseif A.installed(d) then carb=stock(S,t.carb) end
 local info=carb and carb.info or capture(d,t.carb)
 if t.tune then info.tune=copy(t.tune) end
 if info.owned then info.owned.condition,info.owned.jet=t.condition,t.jet end
 if carb then
  if not t.body152 then
   setfloor(d,t.carb)
   if t.carb=="carb" then b.carb090=nil end
   b.equipped[t.carb]=nil
  end
  carb.x,carb.y,carb.z=o.x,o.y,o.z+bare.h
  S.grip10=key(b);b.items[S.grip10]=carb
 else
  restore(d,t.carb,info)
  d.loc[t.carb]=-1;d.floor[t.carb]=nil;S.hand=t.carb
 end
 -- The spacer was only clamped under the carb. It lies loose on the deck now.
 if t.spacer and shadetree_parts120 then shadetree_parts120.freeSpacer192(d,o,.108) end
 S.wake10=true;S.visualChange=true
 return true,"Carb removed"
end
local function card111(S,eye,f)
 if not S.rear1000 or not S.objects or not S.objects.benchCard111 then return false end
 local normal=S.rot*vec3(1,0,0)
 local along=f:dot(normal)
 if along<.2 then return false end
 local r=S.centre+S.rot*(vec3(4.564,-1.04,1.29)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"chest") or vec3(0,0,0)))-eye
 local t=r:dot(normal)/along
 if t<.05 or t>2.05 then return false end
 local miss=r-f*t
 return math.abs(miss:dot(S.rot*vec3(0,1,0)))<.21 and math.abs(miss.z)<.16
end
local function chest(S,eye,f)
 if S.loft130 then return false end
 local r=S.centre+S.rot*(vec3(4.48,-.65,.94)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"chest") or vec3(0,0,0)))-eye
 local t=r:dot(f)
 return t>0 and t<2.1 and (r-f*t):length()<.68 and not aim130.hidden186(S,eye,eye+f*t)
end
function M.atToolChest(S,eye,f)
 return card111(S,eye,f) or chest(S,eye,f)
end
local function getMinor(S,h)
 local b=bag(S.data)
 for id,v in pairs(b.items) do
  if v.minor and v.minor.kind==h.kind and v.minor.id==h.id then return id,v end
 end
end
-- A staged part changes the live bench item only. Independent spares
-- retain their own hardware and metering records when refitted.
function M.reconcile(S)
 local d=S.data
 if A.stray118(d) then S.visualChange=true end
 if not d.bay1000 then return end
 if shadetree_parts120 then shadetree_parts120.reconcile(d,S) end
 for id,v in pairs(d.bay1000.items) do
  local c,k=d.catalog900,v.source
  if c and (k=="quad" or k=="dual") then
   local variant=k=="quad" and c.carb or c.intake
   v.info=v.info or {}
   if (v.info.variant or 1)~=variant and not (k=="quad" and (variant==11 or v.info.variant==11)) then
    v.info.variant=variant
    if k=="quad" then v.info.meter=nil end
    v.model=shadetree_installed.model(S,k,k)
    refreshLabel(v)
   end
  end
  if v.minor then
   local p=shadetree_minors1000.part(d,v.minor.kind,v.minor.id)
   if p and p.on then
    d.bay1000.items[id]=nil
    if S.grip10==id then S.grip10=nil end
   end
  end
 end
end
-- 0.17.0: every plug off the engine is a real loose part. Plugs from older
-- saves or a bare build wait in their organizer pockets on the cart.
function M.stockPlugs170(S)
 local d=S.data
 local sp=shadetree_spark
 if not (sp and sp.pocket and sp.loosePlugs and type(d.spark)=="table" and S.bench and S.centre and S.rot) then return end
 local b=bag(d)
 -- Plugs saved while the tray had no top were lying inside it.
 if S.loft130 then
  local cx,cy=floor(S)
  for _,o in pairs(b.items) do
   if o.model=="plug" and math.abs(o.x-cx-.05)<.41 and math.abs(o.y-cy-1.5)<.09 and o.z>.88 and o.z<.918 then o.z,o.y=.918,cy+1.5 end
  end
 end
 local loose=sp.loosePlugs(d)
 for i=1,8 do
  if not d.spark.plugs[i] and not loose[i] then
   local o=item("plug","Plug "..i)
   o.minor={kind="spark",id="plug"..i}
   if repairs() then repairs().detach(d,o,"spark","plug"..i,true) end
   o.x,o.y,o.z=localize(S,sp.pocket(S,"plug"..i))
   b.items[key(b)]=o
  end
 end
end
-- Ignition mode K on a plug: fit only the plug in hand, and a lifted plug
-- comes out into the hand like any other minor part.
function M.plugAct170(S,id,delta,act)
 local d=S.data
 local i=tonumber(id:match("^plug(%d)$"))
 if not i or not S.rear1000 then return act() end
 if delta~=0 then
  local fits,why=M.fitting1100(S,"spark",id)
  if not fits then return false,why end
  return act()
 end
 local was=d.spark.plugs[i]
 local hid=getMinor(S,{kind="spark",id=id})
 if was and (S.grip10 or S.hand or S.carry) then return false,"Set the part down first" end
 if not was and S.grip10 and repairs() then
  local o=bag(d).items[S.grip10]
  if o and o.repair510 then
   return repairs().fit(S,o,{kind="spark",id=id},core_camera.getPosition(),core_camera.getForward())
  end
 end
 if not was and not hid then return false,"Bring a loose plug to the empty hole" end
 if not was and repairs() and repairs().missing(d,"spark",id) then return false,"Hold the replacement and aim at the empty plug hole" end
 if not was and hid and S.grip10~=hid then return false,"Pick up loose plug "..i.." first" end
 local ok,msg=act()
 if not ok then return ok,msg end
 if was and not d.spark.plugs[i] and not S.grip10 and not S.hand then
  local b=bag(d);local o=item("plug","Plug "..i)
  o.minor={kind="spark",id=id}
  if repairs() then repairs().detach(d,o,"spark",id) end
  if not recover(b,o) then o.x,o.y,o.z=localize(S,hold(core_camera.getPosition(),core_camera.getForward()));o.sleep=false end
  S.grip10=key(b);b.items[S.grip10]=o
  return true,"Plug "..i.."   /   In hand"
 end
 M.reconcile(S)
 return ok,msg
end
local function minorTarget(S,o,eye,f)
 local m=o.minor
 local map=({service=S.serviceTargets,surgery=S.surgeryTargets,shortblock=S.bottomTargets,spark=S.sparkTargets})[m.kind]
 if m.kind=="service" and m.id:match("^rocker%d+$") and map and repairs() then
  -- Test the closest visible stud first, including occupied and incomplete
  -- positions. Aiming at one of those must never fit a neighboring arm.
  local miss,point,hole,why=.042
  for i=1,16 do
   local id="rocker"..i
   local blocked=S.svcBlocked and S.svcBlocked[id]
   local pos=map[id] or blocked and blocked[1]
   if pos then
    local error,t=aim130.off(pos,eye,f)
    if error<miss and t>.02 and t<=2.25 and aim130.mountClear(S,m.kind,id,eye,f,pos) then
     miss,point,hole=error,pos,id
     why=blocked and blocked[2] or S.data.service.rockers[i] and "Rocker already fitted" or nil
    end
   end
  end
  return point,hole,nil,why
 end
 if m.kind=="spark" and m.id:match("^plug%d$") and map then
  -- The slot number tracks the empty hole, not the identity of the plug.
  local score,point,hole=.10
  for i=1,8 do
   local pos=map["plug"..i]
   if pos and not S.data.spark.plugs[i] and S.data.top.head[i<=4 and 1 or 2]~=0 then
    local r=pos-eye
    local t=r:dot(f)
    local miss=(r-f*t):length()
    if t>.02 and t<=2.25 and miss<score and shadetree_service.clearPlug180(S,eye,pos) then
     score,point,hole=miss,pos,"plug"..i
    end
   end
  end
  return point,hole
 end
 local p=map and map[m.id]
 if p and not aim130.mountClear(S,m.kind,m.id,eye,f,p) then return end
 local box=m.kind=="shortblock" and m.id=="pan" and S.sumpSeat130 or m.kind=="surgery" and S.bankSeats130 and S.bankSeats130[m.id]
 if box then
  if not aim130.ray(box,eye,f,.055) then return end
  if not p and m.id=="pan" and not S.data.bottom.panSeal then return box.origin,nil,box,"Fit pan gasket first" end
  if p then return p,nil,box end
 end
 if not p then return nil end
 -- Accept the whole chain and sprocket area for either cover layer.
 if m.kind=="surgery" and (m.id=="cover" or m.id=="seal") then
  local q=S.transfer and S.transfer.rot or S.rot
  for _,z in ipairs({-.16,-.255,-.36,-.41}) do
   local point=S.mount+q*vec3(0,.337,z)
   local r=point-eye
   local t=r:dot(f)
   if t>.02 and t<=2.25 and (r-f*t):length()<.145 then return point end
  end
 end
 local r=p-eye;local t=r:dot(f)
 if t<.02 or t>2.25 or (r-f*t):length()>.18 then return end
 return p
end
-- Direct view probes and E use the same compatible-only held targets.
function M.heldTarget130(S,o,eye,f)
 local p,id,box,why,kind
 if o.repair510 and repairs() then
  local h=repairs().target(S,o,eye,f)
  if h then p,id,box,kind,why=h.pos,h.id,h.box130,h.kind,h.blocked141 end
 elseif o.minor then
  p,id,box,why=minorTarget(S,o,eye,f)
  kind,id=o.minor.kind,id or o.minor.id
 elseif o.part090 and o.part090.kind=="oilCan" then
  local oil=shadetree_maintenance and shadetree_maintenance.oil090
  if oil and oil.bay(S,o,eye,f) then
   kind=S.bottomTargets and S.bottomTargets.filter and "shortblock" or "maintenance"
   id="filter"
   p=S.maintenanceTargets and S.maintenanceTargets.filter or S.bottomTargets and S.bottomTargets.filter
  end
 end
 if p then return {kind=kind,id=id,pos=p,distance=(p-eye):length(),box=box,label=why or o.label} end
end
-- Older bare blocks and the first build display their unfitted valvetrain
-- on a numbered tray. Pick up that existing stock where it is rendered.
-- A loose takeoff or a recorded empty seat already accounts for the part.
local function tray140(S,eye,f,take)
 if not S.rear1000 or not shadetree_minors1000 or S.grip10 or S.hand or S.carry then return end
 local best,miss,kind
 local function scan(points,owner)
  for id,p in pairs(points or {}) do
   local r,t=aim130.off(p,eye,f)
   local stock=S.data.parts
   local spare=owner=="service" and stock and stock.tray142 and stock.tray142[id]
   if t>.025 and t<=2 and r<(id:match("^cover") and .063 or .04) and (not miss or r<miss)
      and not getMinor(S,{kind=owner,id=id}) and (spare or not (repairs() and repairs().missing(S.data,owner,id)))
      and t<=castRayStatic(eye,f,3)+.06 then
    local part=shadetree_minors1000.part(S.data,owner,id)
    if part and (spare or not part.on) then best,miss,kind=id,r,owner end
   end
  end
 end
 scan(S.tray140,"service")
 scan(S.ignitionTray140,"spark")
 if not best then return end
 local part=shadetree_minors1000.part(S.data,kind,best)
 if kind=="service" and best:match("^rocker") then part.label="Rocker" end
 if not take then return part.label,"E   Pick up" end
 local b=bag(S.data)
 local o=item(part.model,part.label)
 o.minor={kind=kind,id=best}
 if repairs() then repairs().detach(S.data,o,kind,best,true) end
 local p=kind=="service" and S.tray140[best] or S.ignitionTray140[best]
 o.x,o.y,o.z=localize(S,p)
 S.grip10=key(b)
 b.items[S.grip10]=o
 S.wake10=true
 return true,part.label.."   /   In hand"
end
local driveSlot091={kind="surgery",id="belt"}
function M.pump091(S,o,eye,f,apply)
 if not minorTarget(S,{minor=driveSlot091},eye,f) then return end
 local d=S.data
 if d.top.belt then return false,"Remove the inner belt first" end
 if not apply then return true,"E   Fit on pump and inner crank groove" end
 local ok,msg=shadetree_direct1000.act(S,driveSlot091,eye,f,0)
 if not ok then return false,msg end
 local _,old=getMinor(S,driveSlot091)
 if old and old~=o then
  old.minor=nil
  if not old.part090 then spare090.record(d,old,"pumpBelt",nil,0) end
 end
 spare090.mount(d,o,"belt")
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil
 S.dirtyBench1000=true
 return true,msg
end
-- A pan from the shelf, the store or another engine. The one that came off
-- becomes an ordinary loose pan and keeps every dent and split it had.
local panSlot180={kind="shortblock",id="pan"}
function M.pan180(S,o,eye,f,apply)
 local p,_,_,why=minorTarget(S,{minor=panSlot180},eye,f)
 if not p then return end
 if why then return false,why end
 local d=S.data
 if d.bottom.pan then return false,"Remove the oil pan first" end
 if not apply then return true,"E   Fit "..o.label end
 local ok,msg=shadetree_direct1000.act(S,panSlot180,eye,f,0)
 if not ok then return false,msg end
 local _,old=getMinor(S,panSlot180)
 if old and old~=o then
  old.minor=nil
  local kind=d.bottom.baffle180 and "oilPan2" or "oilPan"
  spare090.record(d,old,kind,nil,0)
  old.label=kind=="oilPan2" and "Baffled oil pan" or "Oil pan"
  old.part090.hurt180=d.bottom.pan180
 end
 if shadetree_crash410 then shadetree_crash410.done(d,"pan") end
 d.bottom.pan180=o.part090.hurt180
 d.bottom.baffle180=o.part090.kind=="oilPan2" or nil
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil
 S.dirtyBench1000,S.visualChange=true,true
 return true,msg
end
local function partAct(S,h,eye,f,delta)
 local can=shadetree_maintenance and shadetree_maintenance.oil090
 if can and h.id=="filter" and (h.kind=="maintenance" or h.kind=="shortblock") and can.live(S.data) then
  return shadetree_direct1000.act(S,h,eye,f,delta)
 end
 if h.id=="crank" or h.id=="cam" or h.id:match("^head%d$") or h.id:match("^piston%d$") then
  local mode=h.kind=="shortblock" and "shortblock" or "surgery"
  local prev=S[mode];S[mode]=true
  local ok,msg=shadetree_handling.act(S,eye,f,delta,h.id)
  -- A pulled piston still needs the bore targets on the next frame.
  if not (ok and S.carry and S.carry.kind==4) then S[mode]=prev end
  if ok~=nil then return ok,msg end
 end
 local d=S.data
 local part=not (shadetree_parts120 and h.kind=="surgery" and h.id:match("^exhaust")) and shadetree_minors1000 and shadetree_minors1000.part(d,h.kind,h.id)
 if part and not part.on and h.id=="belt" and d.bay1000.issued090 and d.bay1000.issued090.belt then return false,"Bring the inner pump belt" end
 if part and not part.on and not shadetree_minors1000.unsupplied152(d,h.kind,h.id) then return false,"Pick up the loose "..part.label.." first" end
 local ok,msg
 if h.focus1100 then ok,msg=shadetree_direct1000.focusTurn1100(S,h,delta)
 else ok,msg=shadetree_direct1000.act(S,h,eye,f,delta) end
 if ok and delta==0 and h.kind=="service" and shadetree_foley805 then shadetree_foley805.join220(S,h.kind,h.id) end
 if ok and part and part.on and not shadetree_minors1000.part(d,h.kind,h.id).on then
  local b=bag(d);local o=item(part.model,part.label)
  o.minor={kind=h.kind,id=h.id}
  if h.kind=="service" and h.id:match("^rocker%d+$") then
   o.label="Rocker  /  From cyl "..math.ceil(tonumber(h.id:sub(7))/2)
  end
  if h.kind=="surgery" and h.id=="belt" then
   o.material="rubber"
   o.sku120="belt"
   spare090.detach(d,o)
   o.sku120,o.minor=nil,nil
   b.issued090=b.issued090 or {}
   b.issued090.belt=true
  end
  if repairs() then repairs().detach(d,o,h.kind,h.id) end
  if h.kind=="shortblock" and h.id=="pan" and shadetree_crash410 then shadetree_crash410.done(d,"pan") end
  if not recover(b,o) then o.x,o.y,o.z=localize(S,hold(eye,f));o.sleep=false end
  S.grip10=key(b);b.items[S.grip10]=o
  return true,part.label.."   /   In hand"
 end
 return ok,msg
end
-- Pick the visible deck, even when the other bank would be a better fit.
-- The original handling action still owns every transfer and stock check.
local function headSeat(S,eye,f)
 local carry=S.carry
 if not carry or carry.kind~=2 or not S.bankSeats130 then return end
 local bank,box,front
 for b=1,2 do
  local surface=S.bankSeats130["head"..b]
  local t=surface and aim130.ray(surface,eye,f,.035)
  if t and (not front or t<front) then bank,box,front=b,surface,t end
 end
 if not bank then return end
 local key="head"..bank
 local d,why=S.data
 local source=carry.bench130 or carry.refit and carry.n
 if source and source~=bank then why="Aim at bank "..source
 elseif d.service.index~=0 then why="Rotate stand upright first"
 elseif d.top.head[bank]~=0 then why="Head already fitted"
 elseif not (S.surgeryTargets and S.surgeryTargets[key]) then why="Aim at the open deck"
 elseif A.manifold(d) then why="Remove intake manifold" end
 return key,box,why
end
function M.seat180(S,o,eye,f)
 if o.sku120 and shadetree_parts120 then return shadetree_parts120.target(S,o,eye,f)~=nil end
 return M.heldTarget130(S,o,eye,f)~=nil
end
function M.act(S,cmd,delta,aim)
 if (cmd=="scroll" or cmd=="wheelFallback") and M.inspect140.wheel(S,delta) then return true end
 if S.crank060 and shadetree_phase260 then
  if cmd=="use" or cmd=="scroll" or cmd=="wheelFallback" then
   local ok,msg=shadetree_phase260.follow(S,core_camera.getPosition(),delta)
   if ok~=nil then return ok,msg end
  else S.crank060=nil end
 end
 local d=S.data;local b=bag(d)
 local T=shadetree_tools1000
 if cmd=="recommend" then return false,"Alt R   Cycle tools    /    Alt Scroll   Change size" end
 if cmd=="nextTool" then
  local rows=T.rows(d)
  local index=0
  if not S.bare10 then
   for i,r in ipairs(rows) do if r.equipped then index=i;break end end
  end
  for j=1,#rows do
   local i=(index+j-1)%#rows+1
   if rows[i].owned then return T.select(d,T.items[i].id) end
  end
  return false,"No tools available"
 end
 if cmd=="adjustTorque" then return T.adjustTorque(d,delta) end
 if cmd=="equip112" then return T.pick(d,delta) end
 if cmd=="size" then return T.next(d,delta) end
 if cmd=="hands" then S.bare10=true;return true,"Hands   /   E or click to pick up and place" end
 if cmd=="combo" or cmd=="torque" then S.bare10=nil;return T.select(d,cmd) end
 if cmd=="bundle" then return M.bundle(S) end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local full=cmd=="use" and under180.handsFull(S,eye,f)
 if full then return false,full end
 if S.grip10==partsTray.id then
  if cmd=="drop" then S.grip10=nil;return true,"Tray returned" end
  if cmd=="use" and delta==0 then
   if bin100.aimBin(S,eye,f) then return false,"Toss scrap parts one at a time" end
   return put(S,eye,f,false)
  end
  return false,"Keep the tray level   /   E   Set down"
 end
 if cmd=="use" and delta==0 then
  local ok,msg=bin100.act(S,cmd,delta,eye,f,item)
  if ok~=nil then return ok,msg end
 end
 if cmd=="use" and delta==0 and shadetree_surface280 then
  local ok,msg=shadetree_surface280.wash(S,eye,f,true)
  if ok~=nil then return ok,msg end
 end
 if shadetree_dipstick130 then
  local ok,msg=shadetree_dipstick130.action(S,cmd,delta,eye,f)
  if ok~=nil then return ok,msg end
 end
 if cmd=="drop" then return put(S,eye,f,true) end
 if S.grip10 and S.inspect105 and wear510 then
  local ok,msg=wear510.edge097.act(S,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 -- Looking around with RMB can leave a legacy repeat pending on a carb
 -- or intake bolt. An explicit wheel turn takes over that manual stop.
 if (cmd=="scroll" or cmd=="wheelFallback") and S.rear1000 and S.hold
 and (S.hold.kind=="bolt" or S.hold.kind=="rail") and not S.driver105 then
  S.hold=nil
 end
 local cb=shadetree_metering900 and shadetree_metering900.rebuild065
 if cb then
  local ok,msg=cb.bay(S,eye,f,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 local auto060=shadetree_undercar and shadetree_undercar.automatic060
 if auto060 then
  local ok,msg=auto060.bay(S,eye,f,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 -- Raw wheel recovery can only turn hardware. Never lift, shop or place.
 if cmd=="wheelFallback" then
  if S.hand or S.grip10 or S.carry or S.hold or S.driver105 or not S.mount or not S.rear1000 then return end
  if shadetree_direct1000.eligible(S) and not loaded(S) then
   local id=loose099(S,eye,f,b.items,aim)
   if id then
    local ok,msg=M.benchNeck184(S,id,eye,f,"scroll",delta)
    if ok~=nil then return ok,msg end
   end
   if id and b.items[id].bundle then return M.benchCarb142(S,id,eye,f,"scroll",delta) end
  end
  local h=marker(S,eye,f,aim)
  if h and h.kind=="maintenance" and h.id=="drain" and shadetree_maintenance.oil090.live(d) then
   return partAct(S,h,eye,f,delta)
  end
  if h and shadetree_phase260 and shadetree_phase260.wheel(S,h) then return partAct(S,h,eye,f,delta) end
  if h and h.level and T.spec(h.kind,h.id) then return wrench(S,h,delta) end
  if h and h.kind=="performance" and (h.id=="jet" or h.id=="fuel" or h.id=="bottle" or h.id=="retard" or h.id=="n2ramp" or h.id=="n2prog") then return partAct(S,h,eye,f,delta) end
  return
 end
 if S.hold and cmd=="scroll" then return false,"Release the button to scroll" end
 if S.carry and S.rear1000 then
  if shadetree_handling700 and S.data.cargo700 and S.data.cargo700.on and shadetree_handling700.target(S,eye,f) then return nil end
  if cmd=="scroll" then S.carry.angle=((S.carry.angle or 0)+delta*math.pi/8)%(2*math.pi);return true end
  local seat,_,why=headSeat(S,eye,f)
  if why then return false,why end
  if seat or overMotor(S,eye,f) then
   local a,c=S.surgery,S.shortblock
   S.surgery=S.carry.kind<=2;S.shortblock=not S.surgery
   local ok,msg=shadetree_handling.act(S,eye,f,0,seat)
   S.surgery,S.shortblock=a,c
   if ok and not S.carry then S.surgery,S.shortblock=false,false end
   return ok,msg
  end
  local ok,msg
  local cradle=delta>=0 and S.carry.kind==2 and shadetree_fixtures1000.cradle118 and shadetree_fixtures1000.cradle118(S,eye,f)
  if cradle then ok,msg=shadetree_handling.cradle118(S,cradle)
  else ok,msg=put(S,eye,f,delta<0) end
  if ok then S.surgery,S.shortblock=false,false end
  return ok,msg
 end
 if shadetree_battery130 and cmd=="use" and delta==0 then
  local ok,msg=shadetree_battery130.stationAction(S,eye,f,true)
  if ok~=nil then return ok,msg end
 end
 local grip=b.items[S.grip10]
 local unit=grip and (grip.sku120 or grip.part090)
 local arm=S.service and grip and grip.minor and grip.minor.kind=="service" and grip.minor.id:match("^rocker%d+$")
 local looseValve
 -- The optional focused mode used to toggle the seat directly, bypassing
 -- the part in hand and its stamp. Use the same physical pickup as E.
 if S.service and S.rear1000 and not S.hand and not S.grip10 and not S.carry and cmd=="use" and delta==0 then
  local loose=b.items[loose099(S,eye,f,b.items,aim)]
  looseValve=loose and (loose.minor and loose.minor.id:match("^rocker%d+$")
    or loose.repair510 and (loose.repair510.sku==7 or loose.repair510.sku==12))
  if not looseValve then
   local ok,msg=tray140(S,eye,f,true)
   if ok~=nil then return ok,msg end
   local id=shadetree_service.target(S,eye,f)
   if id and (id:match("^rocker%d+$") or id:match("^rod%d+$") or id:match("^lifter%d+$")) then
    if d.service.stage=="hoist" then return false,"Set down the engine first" end
    return partAct(S,{kind="service",id=id,focus1100=true},eye,f,0)
   end
  end
 end
 if not looseValve and not arm and not unit and not (grip and grip.repair510) and (S.service or S.surgery or S.shortblock or S.ignition or S.maintenance) then
  if shadetree_parts120 and S.rear1000 and not loaded(S) and not (S.maintenance and (S.maintenance.held or S.maintenance.pouring)) then
   local kind,id
   if S.service then kind,id="service",shadetree_service.target(S,eye,f)
   elseif S.surgery then kind,id="surgery",shadetree_surgery.target(S,eye,f)
   elseif S.maintenance then kind,id="maintenance",shadetree_maintenance.target(S,eye,f) end
   if id then
    local ok,msg=shadetree_parts120.act(S,kind,id,cmd=="scroll" and delta or 0)
    if ok~=nil then return ok,msg end
   end
  end
  if cmd=="scroll" and (S.carry or loaded(S)) then return nil end
  local h=focused(S,eye,f)
  if h then
   if h.level then
    if delta==0 and h.kind=="service" and h.id:match("^rocker") and h.level==0 then return nil end
    if delta==0 and h.kind=="spark" and h.id:match("^plug%d") and h.level==0 then return nil end
    if delta==0 and h.kind=="service" and shadetree_parts120 and shadetree_parts120.bay186.grip(h.id,h.level) then return nil end
    return wrench(S,h,delta)
   elseif h.kind=="spark" and h.id:match("^plug%d") and getMinor(S,h) then
    return false,"Pick up a loose plug first"
   else
    local fits,why=M.fitting1100(S,h.kind,h.id)
    if not fits then return false,why end
   end
  end
  if cmd=="use" and loaded(S) and not near(S,eye,f) and select(2,localize(S,eye))>3.9 then return put(S,eye,f,false) end
  return nil
 end
 if S.grip10 or names[S.hand] then
  local o=b.items[S.grip10]
  if cmd=="scroll" then
   -- Whole sixteenth turns, so repeated scrolling never drifts off square
   local function turn(a) return math.floor(((a or 0)+delta*math.pi/8)/(math.pi/8)+.5)%16*math.pi/8 end
   if o then o.yaw=turn(o.yaw)
   else d.yaw[S.hand]=turn(d.yaw[S.hand]) end
   return true
  end
  if delta<0 then return put(S,eye,f,true) end
  if cmd=="use" and shadetree_career500 and shadetree_career500.loupe290 then
   local ok,msg=shadetree_career500.loupe290(S,eye,f,o,true)
   if ok~=nil then return ok,msg end
  end
  if o and o.tire090 then return put(S,eye,f,false) end
  local give,receipt=spare090.refund(S,o,eye,f,true)
  if give~=nil then return give,receipt end
  local match,why=spare090.project(S,o,eye,f,true)
  if match~=nil then return match,why end
  -- From the creeper a part goes back on its own seat. Anywhere else it is set down.
  if o and M.low150(S) and M.small150(S,S.grip10,o) and not M.seat180(S,o,eye,f) then return put(S,eye,f,false) end
  if o and (o.trim090 or o.at060 or o.cb065 or o.part090 and not (o.drive240 or o.sku120 or o.repair510 or o.key)) then return put(S,eye,f,false) end
  if o and (o.wheel2302 or o.drive240) then
   if S.under and shadetree_undercar and shadetree_undercar.grip240 then
    local ok,msg=shadetree_undercar.grip240(S,eye,f,o,true)
    if ok~=nil then return ok,msg end
   end
   return put(S,eye,f,false)
  end
  if o and o.repair510 and repairs() then
   local shop=repairs()
   if S.inspect105 then
    if shop.atPallet(S,o,eye,f) then return shop.recycle(S,o) end
    return false,"Release inspect to fit or place"
   end
   local seat=shop.target(S,o,eye,f)
   if seat then return shop.fit(S,o,seat,eye,f) end
   if near(S,eye,f) then
    if o.repair510.sku==1 then return false,"Set the piston down first. Aim at its crown." end
    if o.repair510.sku==9 then return false,"Remove crank and main caps first" end
    return false,"Aim at an empty matching seat"
   end
   return put(S,eye,f,false)
  end
  if o and o.sku120 and shadetree_parts120 then
   local p,why,r=shadetree_parts120.target(S,o,eye,f)
   if p then
    if why then return false,why end
    return shadetree_parts120.fit(S,r)
   elseif near(S,eye,f) then return false,shadetree_parts120.mountHint(S,o) or "Aim at the matching mount" end
  elseif o and o.minor then
   local pos,hole,_,why=minorTarget(S,o,eye,f)
   if why then return false,why end
   if pos then
    local target=hole and {kind=o.minor.kind,id=hole} or o.minor
    local ok,msg
    if arm and hole then
     if d.service.stage=="hoist" then return false,"Set down the engine first" end
     ok,msg=shadetree_direct1000.focusTurn1100(S,target,0)
    end
    if hole and target.kind=="spark" and shadetree_career500 and shadetree_career500.fit290 then ok,msg=shadetree_career500.fit290(S,o,hole,eye,f) end
    if ok==nil then ok,msg=shadetree_direct1000.act(S,target,eye,f,0) end
    if ok and hole and hole~=o.minor.id then
     local _,other=getMinor(S,target)
     if target.kind=="service" then repairs().swapArms142(d,tonumber(o.minor.id:sub(7)),tonumber(hole:sub(7))) end
     if other then
      other.minor.id=o.minor.id
      if target.kind=="spark" then other.label=o.label end
     end
     o.minor.id=hole
    end
    if ok then M.reconcile(S) end
    return ok,msg
   elseif near(S,eye,f) then return false,"Aim at the matching seat" end
  elseif near(S,eye,f) then return fit(S,o)
  elseif (names[S.hand] or o and (o.bundle or o.key)) and overMotor(S,eye,f) then return false,"Aim at the matching seat" end
  return put(S,eye,f,false)
 end
 if S.hand then return nil end
 if loaded(S) then
  if cmd=="scroll" then
   if S.carry then S.carry.angle=((S.carry.angle or 0)+delta*math.pi/8)%(2*math.pi);return true end
   return nil
  end
  local r=S.mount-eye;local t=r:dot(f)
  if t<0 or t>2.55 or (r-f*t):length()>.62 then return put(S,eye,f,delta<0) end
  if S.carry then
   local mode=S.carry.kind<=2 and "surgery" or "shortblock"
   S[mode]=true
   local ok,msg=shadetree_handling.act(S,eye,f,0)
   S[mode]=nil
   return ok,msg
  end
  return nil
 end
 local id=loose099(S,eye,f,b.items,aim)
 if not id and cmd=="use" then
  local cool=shadetree_systems and shadetree_systems.cool550
  local rail=cool and cool.railAt183 and cool.railAt183(S,eye,f)
  if rail then return cool.lift183(S,rail) end
 end
 if id then
  local yes,msg=M.benchNeck184(S,id,eye,f,cmd,delta)
  if yes~=nil then return yes,msg end
 end
 if id and b.items[id].bundle then
  local yes,msg=M.benchCarb142(S,id,eye,f,cmd,delta)
  if yes~=nil then return yes,msg end
 end
 if id and cmd=="scroll" and b.items[id].model=="cover" then
  local c=shadetree_systems and shadetree_systems.cool550
  if c and c.peel141 and available130(S,id,b.items[id]) then
   if delta<0 then return c.peel141(S,b.items[id],true) end
   return false,c.peel141(S,b.items[id],false)
  end
 end
 if id and cmd=="scroll" and b.items[id].model=="pushLoose530" and b.items[id].sleep then
  local roll=S.roll530
  if not roll or roll.o~=b.items[id] then roll={o=b.items[id],angle=0} end
  -- Roll back and forth in the placement envelope. One sweep shows
  -- daylight under the centre, another shows the ends rocking.
  local step=math.pi*.25*delta
  if math.abs(roll.angle+step)>math.pi+.00001 then roll.reverse=true end
  if roll.reverse and math.abs(roll.angle-step)>math.pi+.00001 then roll.reverse=false end
  roll.angle=roll.angle+(roll.reverse and -step or step)
  S.roll530=roll
  return true
 end
 if id and b.items[id].box170 and shadetree_delivery170 then
  local ok,msg=shadetree_delivery170.act(S,id,cmd,delta)
  if ok~=nil then return ok,msg end
 end
 if id and cmd~="scroll" then
  local o=b.items[id]
  if not available130(S,id,o) then return false,"Part is in use" end
  if id==partsTray.id then
   local load,msg=partsTray.load(b.items,S)
   if not load then return false,msg end
  end
  if S.roll530 and S.roll530.o==o then S.roll530=nil end
  if o.cargo then
   if S.inspect105 and repairs() then
    local yes,why=repairs().headAction(S,o,eye,f,true)
    if yes~=nil then return yes,why end
   end
   local ok,msg=shadetree_carry1000.take(S,o.cargo)
   if ok then b.items[id]=nil;S.wake10=true end
   return ok,msg
  end
  if shadetree_battery130 then shadetree_battery130.pickup(d,o) end
  if S.roll360 and S.roll360.id==id then S.roll360=nil end
  S.grip10=id;S.wake10=true;return true,o.label
 end
 if M.atToolChest(S,eye,f) then return "shop" end
 local fix=shadetree_fixtures1000.target(S,eye,f)
 if fix then return shadetree_fixtures1000.act(S,fix,cmd=="scroll" and delta or 0) end
 if cmd=="use" then
  local ok,msg=tray140(S,eye,f,true)
  if ok~=nil then return ok,msg end
 end
 local h=marker(S,eye,f,aim)
 if cmd=="use" and delta==0 then
  local on,why=M.intake118(S,eye,f,aim,h)
  if on then
   if why then return false,why end
   return M.bundle(S)
  end
 end
 if h and h.level and T.spec(h.kind,h.id) then
  if cmd=="use" and delta==0 and h.kind=="service" and h.id:match("^rocker") and h.level==0 then return partAct(S,h,eye,f,0) end
  -- A plug backed out to its last stop lifts out by hand.
  if cmd=="use" and delta==0 and h.kind=="spark" and h.id:match("^plug%d") and h.level==0 then return partAct(S,h,eye,f,0) end
  -- The jet sits under a tube nut that is all the way loose.
  if cmd=="use" and delta==0 and M.wetJet186(d,h) then return partAct(S,h,eye,f,0) end
  if cmd=="use" and delta==0 and h.kind=="service" and shadetree_parts120 and shadetree_parts120.bay186.grip(h.id,h.level) then return partAct(S,h,eye,f,0) end
  return wrench(S,h,delta)
 end
 if h then
  if h.kind=="maintenance" and T.spec(h.kind,h.id) or h.kind=="service" and not h.id:find("%d") then
   local fits,why=M.fitting1100(S,h.kind,h.id)
   if not fits then return false,why end
  end
  if h.kind=="spark" and h.id:match("^plug%d") then
   delta=0
  elseif h.kind=="spark" and cmd=="use" and h.id~="timing" then delta=0 end
  if cmd~="scroll" and h.id~="turn" and h.id~="camgear" and h.kind~="spark" then delta=0 end
  return partAct(S,h,eye,f,delta)
 end
 -- The throttle clip and vacuum hose come off by hand. The wheel is for nuts,
 -- so a notch that lands on one of them does nothing. Nor does it lift a part.
 if cmd=="scroll" then
  local a,k=aim(eye,f)
  if a=="link" and (k=="throttle" or k=="vacuum") or a=="lift" or a=="take" then return true end
 end
 if cmd=="use" and delta==0 then
  local a=aim(eye,f)
  if a=="take" or a=="lift" or a=="link" then return end
  local far=not M.low150(S) and reach155(S,eye,f,b.items)
  if far then
   local o=b.items[far]
   if o.cargo then
    local ok,msg=shadetree_carry1000.take(S,o.cargo)
    if ok then b.items[far]=nil;S.wake10=true end
    return ok,msg
   end
   if shadetree_battery130 then shadetree_battery130.pickup(d,o) end
   S.grip10=far;S.wake10=true;return true,o.label
  end
 end
 if cmd=="use" and delta~=0 then
  local a=aim(eye,f)
  if a=="link" or a=="lift" or a=="take" then return "pickup" end
 end
end
-- E on the intake casting lifts it with the carb still bolted on. Aiming at
-- the carb or air cleaner still takes those off by themselves.
function M.intake118(S,eye,f,aim,h)
 local d=S.data
 local carb,k=A.installed(d),A.manifold(d)
 if not carb or not k or S.hand or S.grip10 or loaded(S) or not S.mount or not S.pos then return end
 local perf=d.performance
 if perf and perf.roots and perf.roots.base then return end
 local why=shadetree_bundle1000.held118(d)
 -- Nuts, bolts and lines have grab areas far wider than they look. Once
 -- nothing holds the intake, bare casting between them is the intake.
 local function wide(p)
  if why or not p then return false end
  local v=p-eye
  return (v-f*v:dot(f)):length()>.02
 end
 if h and (h.kind~="rail" or why) and not wide(h.pos) then return end
 if (S.mount-eye):length()>2.4 then return end
 local a,part,spot=aim(eye,f)
 if a=="link" and not wide(spot) or a=="take" or a=="lift" and part=="nut" and d.wing>0 then return end
 -- While something still holds the intake, a carb that is free to come off keeps its wide pickup area.
 if why and a=="lift" and A.all(d,0) then return end
 local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
 local x,y,z=q*vec3(1,0,0),q*vec3(0,1,0),q*vec3(0,0,1)
 local function box(p,w,l,lo,hi)
  local r=eye-p
  local near,far=0,2.6
  for _,s in ipairs({{r:dot(x),f:dot(x),-w,w},{r:dot(y),f:dot(y),-l,l},{r:dot(z),f:dot(z),lo,hi}}) do
   if math.abs(s[2])<1e-6 then if s[1]<s[3] or s[1]>s[4] then return end
   else
    local t,u=(s[3]-s[1])/s[2],(s[4]-s[1])/s[2]
    near,far=math.max(near,math.min(t,u)),math.min(far,math.max(t,u))
   end
  end
  return near<=far and near or nil
 end
 local body=S.pos[k] and box(S.pos[k],.148,.236,-.01,.108)
 if not body then return end
 local top=S.pos[carb]
 local n=A.top(d)
 for _,t in ipairs({top and box(top,.075,.08,0,.12) or false,n>1 and top and box(top,.18,.18,.118,.21) or false}) do
  if t and t<body then return end
 end
 if not shadetree_service.clearFender180(S,eye,S.mount) then return end
 return true,why
end
function M.driver105(S,aim,delta)
 if S.hand or S.grip10 or S.carry or S.bare10 or S.test806 or S.tools or not S.mount then return end
 local T=shadetree_tools1000
 local tool=T.current(S.data)
 if tool.tool~="cordless" then return end
 local h=marker(S,core_camera.getPosition(),core_camera.getForward(),aim)
 local spec=h and h.level and T.spec(h.kind,h.id)
 if not spec or spec.size~=tool.size or h.level==(delta>0 and 3 or 0) then return end
 if delta>0 and h.level==2 and (spec.torque>60 or T.critical105(h.kind,h.id)) or delta<0 and h.level==3 and spec.torque>60 then return end
 return h.kind.."/"..tostring(h.id)
end
function M.hint(S,aim)
 if S.crank060 and shadetree_phase260 then
  local name,msg=shadetree_phase260.look(S,core_camera.getPosition(),core_camera.getForward())
  if name then return name,msg end
 end
 local d=S.data;local b=bag(d)
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 if S.grip10==partsTray.id then return partsTray.hint(b.items,S,true) end
 local bin,say=bin100.hint(S,eye,f,ray)
 if bin then return bin,say end
 local cb=shadetree_metering900 and shadetree_metering900.rebuild065
 if cb then
  local title,msg=cb.bay(S,eye,f)
  if title then return title,msg end
 end
 local auto060=shadetree_undercar and shadetree_undercar.automatic060
 if auto060 then
  local title,msg=auto060.bay(S,eye,f)
  if title then return title,msg end
 end
 if shadetree_surface280 then
  local name,msg=shadetree_surface280.wash(S,eye,f,false)
  if name then return name,msg end
 end
 if shadetree_battery130 then
  local ok,msg,title=shadetree_battery130.stationAction(S,eye,f,false)
  if ok~=nil then return title or "Battery charger",msg end
 end
 if shadetree_dipstick130 then
  local title,label=shadetree_dipstick130.hint(S,eye,f)
  if title then return title,label end
 end
 if S.inspect105 and M.inspect140.state(S) then
  local o=b.items[S.grip10]
  local title=o and o.label or partName(S.hand,d.catalog900) or S.carry and ({"Camshaft","Cylinder head","Crankshaft","Piston and rod"})[S.carry.kind] or "Part"
  if o and shadetree_career500 and shadetree_career500.loupe290 then
   local ok,msg=shadetree_career500.loupe290(S,eye,f,o,false)
   if ok~=nil then return "Plug loupe",msg end
  end
  if o and o.repair510 and repairs() and repairs().atPallet(S,o,eye,f) then
   return title,S.core510==o and "E again to scrap   /   Release inspect to keep" or "E twice to scrap on pallet"
  end
  local extra=o and wear510 and wear510.inspectionNote140(S,o)
  return M.inspect140.hint(S,title,extra)
 end
 if S.grip10 or names[S.hand] then
  local o=b.items[S.grip10]
  local title=o and o.label or partName(S.hand,d.catalog900)
  local full=under180.handsFull(S,core_camera.getPosition(),core_camera.getForward())
  if full then return title,full end
  if o and o.tire090 then return title,"E   Set down, or toss it on the scrap pile" end
  local give,receipt=spare090.refund(S,o,eye,f,false)
  if give~=nil then return title,receipt end
  local match,why=spare090.project(S,o,eye,f,false)
  if match~=nil then return title,why end
  if o and M.low150(S) and M.small150(S,S.grip10,o) and not M.seat180(S,o,eye,f) then return title,"E   Set down   /   Scroll   Turn   /   Alt X   Drop" end
  if o and o.trim090 then return title,"E   Set down   /   Scroll   Turn" end
  if o and o.part090 and not (o.drive240 or o.sku120 or o.repair510 or o.key) then
   return title,"E   Set down"
  end
  if shadetree_career500 and shadetree_career500.loupe290 then
   local ok,msg=shadetree_career500.loupe290(S,eye,f,o,false)
   if ok~=nil then return "Plug loupe",msg end
  end
  if o and o.repair510 and repairs() then
   local shop=repairs()
   if shop.atPallet(S,o,eye,f) then
    if S.inspect105 then return title,S.core510==o and "Click again to scrap   /   Release inspect to keep" or "Click twice to scrap on pallet" end
    return title,"E   Set down   /   Hold Alt I to scrap"
   end
   if not S.inspect105 then
    local target=shop.target(S,o,eye,f)
    if target then
     if target.blocked141 then return title,target.blocked141 end
     if target.box130 then aim130.draw(target.box130,nil,true)
     else debugDrawer:drawSphere(target.pos,.012,ColorF(.12,1,.4,.95)) end
     return title,"E   Fit "..(target.label or shadetree_minors1000.part(d,target.kind,target.id).label)
    end
    if o.repair510.sku==24 or o.repair510.sku==25 then return title,"Aim at a loose piston   /   Alt I   Inspect rod" end
    local cooling=shadetree_systems and shadetree_systems.cool550
    if cooling and cooling.tips[o.repair510.sku] then return title,cooling.tips[o.repair510.sku] end
    if o.repair510.sku==1 then return title,"Aim at a removed piston on the bench or floor" end
    if o.repair510.sku==9 then return title,"Aim at a main saddle with the crankshaft out" end
    if near(S,eye,f) then return title,"Aim at an empty matching seat   /   Alt I   Inspect" end
   end
   return title,wear510 and wear510.hint(S,o) or "E   Set down   /   Scroll   Turn   /   Alt I   Inspect"
  end
  if S.inspect105 and wear510 and o then
   local text=wear510.hint(S,o)
   if text then return title,text end
  end
  if o and (o.wheel2302 or o.drive240) then
   if S.under and shadetree_undercar and shadetree_undercar.grip240 then
    local _,hint=shadetree_undercar.grip240(S,eye,f,o)
    if hint then return title,hint end
    return title,o.wheel2302 and "E   Lay flat   /   Alt X   Roll" or "E   Set down   /   Alt X   Drop"
   end
   if o.wheel2302 then return title,"E   Lay flat   /   Alt X   Roll   /   Support car to fit" end
   if o.drive240 and o.drive240:match("^gearbox[456]$") then return title,"E   Set on bench or floor   /   Lift by the tail" end
   return title,"E   Set down by car   /   Raise with the floor jack or lift"
  end
  if o and o.sku120 and shadetree_parts120 then
   local p,why,_,box=shadetree_parts120.target(S,o,eye,f)
   if p then
    if box then aim130.draw(box,why,true)
    else debugDrawer:drawSphere(p,.012,why and ColorF(1,.3,.16,.95) or ColorF(.12,1,.4,.95)) end
    if o.sku120=="p5bottle" and d.performance and d.performance.refill then
     return title,why or (d.performance.exchange090 and "E   Fit old bottle   /   Exchange at delivery pallet" or "E   Exchange and seat full 10 lb bottle")
    end
    return title,why or "E   Fit in place"
   end
   local hint=shadetree_parts120.mountHint(S,o)
   if hint then return title,hint end
   if near(S,eye,f) then return title,"Aim at the matching mount" end
  elseif o and o.minor then
   local p,hole,box,why=minorTarget(S,o,eye,f)
   if why and p and not box then return title,why end
   if box then
    aim130.draw(box,why,true)
    return title,why or "E   Fit in place"
   end
   if o.minor.kind=="surgery" and o.minor.id=="cover" and not d.top.seal then
    if p then
     debugDrawer:drawSphere(p,.012,ColorF(1,.55,.13,.95))
     return title,"E   Fit without gasket"
    end
    return title,"E   Set down    /    Gasket on the shelf fits first"
   end
   if p then
    debugDrawer:drawSphere(p,.012,ColorF(.12,1,.4,.95))
    if o.minor.kind=="spark" and o.minor.id:match("^plug%d") then return "Spark plug","E   Hand-start in hole "..hole:sub(5) end
    if hole and o.minor.kind=="service" then return title,"E   Fit on stud "..hole:sub(7) end
    return title,"✓   E   Fit in place"
   elseif near(S,eye,f) then return title,"Aim at the matching seat" end
  elseif names[S.hand] or o and (o.bundle or o.key) then
   local close,box,key=near(S,eye,f)
   S.seat130=close and key or nil
   if close then
    local why=seatReason(S,o)
    aim130.draw(box,why,true)
    return title,why or "E   Fit part"
   end
   if overMotor(S,eye,f) then return title,"Aim at the matching seat" end
  end
  if shadetree_battery130 then
   local name,msg=shadetree_battery130.looseHint(d,o,true)
   if name then return name,msg end
  end
  if wear510 and o then
   local text=wear510.hint(S,o)
   if text then return title,text end
  end
  return title,"E   Set down    /    Scroll   Turn    /    Alt X   Drop"
 end
 if S.carry and S.rear1000 then
  local seat,box,why=headSeat(S,eye,f)
  if seat then
   aim130.draw(box,why,true)
   return "Cylinder head",why or "E   Fit to bank "..seat:sub(-1)
  end
  if not overMotor(S,eye,f) then
   local title=({ "Camshaft","Cylinder head","Crankshaft","Piston and rod" })[S.carry.kind]
   local cradle=S.carry.kind==2 and shadetree_fixtures1000.cradle118 and shadetree_fixtures1000.cradle118(S,eye,f)
   if cradle then
    local wrong=S.carry.refit and S.carry.n and S.carry.n~=cradle
    aim130.draw(S.cradles118[cradle],wrong,true)
    return title,wrong and "Use the original cradle" or "E   Set on the bench cradle"
   end
   if title then return title,"E   Set down   /   Scroll   Turn   /   Alt I   Inspect" end
   return "IN HAND","E   Set down    /    Scroll   Turn    /    Alt X   Drop"
  end
  if S.carry.kind==4 and S.carry.bench130 then
   local title="Piston and rod "..S.carry.bench130
   local key=S.bottomTargets and shadetree_shortblock.target(S,eye,f)
   local bore=key and tonumber(key:match("^piston([1-8])$"))
   if not bore then return title,"Aim at any empty bore" end
   local ok,reason=shadetree_bottom.canFitPiston(d,bore,S.carry.rod,S.carry.id)
   debugDrawer:drawSphere(S.bottomTargets[key],.012,ok and ColorF(.22,.9,.66,.94) or ColorF(.97,.64,.2,.85))
   return title,ok and ("E   Fit in bore "..bore) or reason
  end
 end
 local focus=focused(S,eye,f)
 if focus and not focus.level and S.inspect105 then return shadetree_tools1000.inspect(focus.kind,focus.id),"Alt R   Tools" end
 if focus and focus.level then
  local travel=shadetree_service.travel513 and shadetree_service.travel513(S,focus)
  if travel then return shadetree_tools1000.inspect(focus.kind,focus.id),travel end
  local t=shadetree_tools1000
  return t.panel194(S,focus.kind,focus.id,focus.level)
 end
 local below=shadetree_direct1000 and shadetree_direct1000.rolling099 and shadetree_direct1000.rolling099(S)
 if S.hand or not below and not shadetree_direct1000.eligible(S) or loaded(S) then return end
 local id=loose099(S,eye,f,b.items,aim)
 S.aim099=id or nil
 if not id and shadetree_systems and shadetree_systems.cool550 and shadetree_systems.cool550.railAt183 and shadetree_systems.cool550.railAt183(S,eye,f) then
  return "Valve cover gasket","E   Pick up"
 end
 if id then
  local neck,tip=M.benchNeck184(S,id,eye,f)
  if neck then return neck,tip end
  if b.items[id].bundle then
   local name,msg=M.benchCarb142(S,id,eye,f)
   if name then return name,msg end
   local why=shadetree_bundle1000.access142(b.items[id].bundle)
   if why then return b.items[id].label,"E   Pick up   /   "..why end
  end
  if id==partsTray.id then return partsTray.hint(b.items,S,false) end
  if shadetree_battery130 then
   local name,msg=shadetree_battery130.looseHint(d,b.items[id],false)
   if name then return name,msg end
  end
  if shadetree_delivery170 and b.items[id].box170 then
   local name,msg=shadetree_delivery170.hint(S,id)
   if name then return name,msg end
  end
  if b.items[id].model=="cover" then
   local c=shadetree_systems and shadetree_systems.cool550
   local cue=c and c.peel141 and c.peel141(S,b.items[id],false)
   if cue then return b.items[id].label,cue end
  end
  if b.items[id].model=="pushLoose530" and b.items[id].sleep then
   return b.items[id].label,"E   Pick up   /   Scroll   Roll and watch the ends"
  end
  local cue=repairs() and repairs().headAction(S,b.items[id],eye,f,false)
  return b.items[id].label,cue or "E   Pick up"
 end
 if card111(S,eye,f) then
  if S.inspect105 then
   S.contact111="card";return "Bench notes","Esc   Close"
  end
  return "Shop card","E   Open toolbox    /    Tab   Tools"
 end
 if chest(S,eye,f) then return "Tool chest","E   Open toolbox    /    Tab   Tools" end
 local fix=shadetree_fixtures1000.target(S,eye,f)
 if fix then
  aim130.remember(S,"bench",fix.id)
  local b=tonumber(fix.id:match("^head([12])$") or fix.id:match("^casting([12])_"))
  if not (b and S.cradles118) then debugDrawer:drawSphere(fix.pos,.008,ColorF(.22,.9,.66,.94)) end
  return "Assembly bench",fix.label
 end
 local tray,action=tray140(S,eye,f)
 if tray then return tray,action end
 local h=marker(S,eye,f,aim)
 aim130.remember(S,h and h.kind,h and h.id)
 local on,held=M.intake118(S,eye,f,aim,h)
 if on then
  return "Intake",held or "E   Lift off with the carb on"
 end
 if not h then
  local a,k,p=aim(eye,f)
  if not below and (a=="take" or a=="lift") and names[k] then
   if a=="lift" and A.seals[k] and p then debugDrawer:drawSphere(p,.005,ColorF(1,.74,.22,.95)) end
   return partName(k,d.catalog900),a=="take" and "E   Pick up" or "E   Lift off"
  end
  local far=not below and reach155(S,eye,f,b.items)
  if far then return b.items[far].label,"E   Reach under and pick up" end
  return
 end
 local T=shadetree_tools1000
 local spec=h.level and T.spec(h.kind,h.id)
 if spec then
  local travel=shadetree_service.travel513 and shadetree_service.travel513(S,h)
  if travel then return T.inspect(h.kind,h.id),travel end
  local state,advice=T.feedback111(S,h.kind,h.id,h.level)
  S.contact111=state
  local label230=T.caption240(S,h.kind,h.id,true)
  if h.kind~="rail" and h.kind~="bolt" or not S.marked111 then
   debugDrawer:drawSphere(h.pos,.008,(state=="fit" or state=="hand") and ColorF(.22,.98,.69,.96) or ColorF(1,.51,.13,1))
  end
  if h.kind=="wing" then
   if h.level==0 then return "Air cleaner","E   Lift lid with wing nut" end
   return T.panel194(S,"wing","nut",h.level)
  end
  local hint=h.kind=="service" and h.id:match("^rocker") and h.level==0 and "E   Lift rocker    /    Scroll   Tighten" or nil
  if h.kind=="spark" and h.id:match("^plug%d") and h.level==0 then
   hint="E   Lift out by hand    /    Scroll   Tighten"
   if advice then advice="E   Lift out    /    "..advice end
  end
  if h.kind=="service" and not S.inspect105 then
   local jet=M.wetJet186(d,h)
   if jet then return label230.."   0/3",jet end
  end
  local grip=h.kind=="service" and shadetree_parts120 and shadetree_parts120.bay186.grip(h.id,h.level)
  if grip then
   hint="E   "..grip[3].."    /    Scroll   Tighten"
   if advice then advice="E   "..grip[3].."    /    "..advice end
  end
  local tool=T.current(d)
  if S.inspect105 then
   local report=shadetree_wrench105 and shadetree_wrench105.inspectGroup1100
   return T.inspect(h.kind,h.id),report and report(S,h) or h.level.."/3    /    Alt Scroll   Size"
  end
  if tool.tool=="torque" then hint="Scroll up to tighten    /    Tab   Set torque" end
  if tool.tool=="cordless" and tool.size==spec.size then hint="Hold RMB   Loosen    /    LMB   Tighten" end
  return T.panel194(S,h.kind,h.id,h.level,{name=label230,why=advice,tip=hint})
 end
 if (h.kind=="maintenance" or h.kind=="shortblock") and T.fluid194 then
  local kind,id,n,below=T.fluid194(S,h.id)
  if kind then
   if h.pos then debugDrawer:drawSphere(h.pos,.009,ColorF(.97,.64,.2,.85)) end
   return T.panel194(S,kind,id,n,below and {tip=(n==3 and "Scroll down to loosen" or "Scroll down to loosen   /   Up to tighten").."   /   "..below})
  end
 end
 if h.kind=="spark" and h.id:match("^plug%d") then
  if h.pos then debugDrawer:drawSphere(h.pos,.009,ColorF(.97,.64,.2,.85)) end
  return "Empty plug hole "..h.id:sub(5),"Bring any loose plug from the ignition organizer"
 end
 if T.spec(h.kind,h.id) then
  local state,advice=T.feedback111(S,h.kind,h.id)
  S.contact111=state
  if not S.inspect105 and advice then
   if h.pos then debugDrawer:drawSphere(h.pos,.009,ColorF(1,.51,.13,1)) end
   return T.spec(h.kind,h.id).label,advice
  end
 end
 if S.inspect105 and T.spec(h.kind,h.id) then return T.inspect(h.kind,h.id),"Alt R   Tools" end
 if h.kind=="spark" and h.id:match("^plug%d") and (S.bare10 or T.current(d).size~="5/8 spark") then return "Spark plug","Alt R   Select plug wrench" end
 if h.pos then debugDrawer:drawSphere(h.pos,.009,ColorF(.97,.64,.2,.85)) end
 return h.title or "Workshop",h.label or h.id
end

-- 0.10.5 placement preview: the footprint E would leave, drawn each frame while something is held.
local kinds105={"cam","head","crank","piston"}
-- True when E would set the held thing down rather than fit, wrench or hand off (mirrors M.act).
local function placing105(S,eye,f)
 if S.grip10==partsTray.id then return true end
 local function mount()
  local r=S.mount-eye;local t=r:dot(f)
  return t>0 and t<2.55 and (r-f*t):length()<.62
 end
 if S.carry and S.rear1000 then
  if S.carry.kind==2 and shadetree_fixtures1000.cradle118 and shadetree_fixtures1000.cradle118(S,eye,f) then return false end
  local c=S.data.cargo700
  if shadetree_handling700 and c and c.on and shadetree_handling700.target(S,eye,f) then return false end
  return not headSeat(S,eye,f) and not overMotor(S,eye,f)
 end
 if S.service or S.surgery or S.shortblock or S.ignition or S.maintenance then
  return loaded(S) and not near(S,eye,f) and select(2,localize(S,eye))>3.9
 end
 if S.grip10 or names[S.hand] then
  local o=bag(S.data).items[S.grip10]
  if shadetree_battery130 and shadetree_battery130.stationAction(S,eye,f,false)~=nil then return false end
  if shadetree_career500 and shadetree_career500.loupe290 and shadetree_career500.loupe290(S,eye,f,o,false)~=nil then return false end
  if o and o.sku120 and shadetree_parts120 and shadetree_parts120.target(S,o,eye,f) then return false end
  if o and o.repair510 and (S.inspect105 or repairs().target(S,o,eye,f)) then return false end
  if o and o.minor and minorTarget(S,o,eye,f) then return false end
  if o and (o.wheel2302 or o.drive240) then
   if S.under and shadetree_undercar and shadetree_undercar.grip240 and shadetree_undercar.grip240(S,eye,f,o,false)~=nil then return false end
   return true
  end
  if o and o.part090 and spare090.project(S,o,eye,f,false)~=nil then return false end
  if o and (o.tire090 or o.trim090 or o.part090 and not (o.sku120 or o.repair510 or o.key)) then return true end
  return not near(S,eye,f) and not overMotor(S,eye,f)
 end
 if S.hand then return false end
 return loaded(S) and not mount()
end
-- The box put would create: the gripped item, a stock part or carried cargo.
held105=function(S)
 local d=S.data
 local o=S.grip10 and bag(d).items[S.grip10]
 if o then return o,S.grip10 end
 local k,m,label,rec=S.hand
 if k and names[k] then
  m,label=shadetree_installed.model(S,k,A.seals[k] and "seal" or k),partName(k,d.catalog900)
 elseif shadetree_carry1000 then
  if S.carry then
   local h=S.carry
   rec={uid="p0",k=kinds105[h.kind],sku=h.id,n=(h.kind==2 or h.kind==4) and h.n or nil,rod=h.kind==4 and (h.rod or d.bottom and d.bottom.wantRod) or nil}
  else
   for _,v in ipairs(d.cargo700 and d.cargo700.items or {}) do if v.slot==0 then rec={uid="p0",k=v.k} end end
  end
  m=rec and shadetree_carry1000.model(rec)
  label=m and shadetree_carry1000.label(rec)
  k=m and "cargo"
 end
 if not m then return end
 local g=S.ghost105
 if not g or g.key105~=k or g.model~=m then g=item(m,label);g.key105=k;S.ghost105=g end
 g.cargo=rec
 if rec then g.h=repairs() and repairs().head(g) and .179 or math.max(.012,bounds(m).h) end
 g.yaw=rec and S.carry and S.carry.angle or d.yaw and d.yaw[k] or 0
 return g
end
local function ghost105(S,v,x,y,z,yaw,ok)
 local q=quatFromEuler(0,0,yaw or 0)*S.rot
 local c=ground170(S)+S.rot*vec3(x,y,z+.004)
 local w,l=v.w*.5,v.l*.5
 local p={c+q*vec3(-w,-l,0),c+q*vec3(w,-l,0),c+q*vec3(w,l,0),c+q*vec3(-w,l,0)}
 -- 0.15.5: a valid spot is a faint outline with small corners; only a refusal stands out
 local line=ok and ColorF(.54,.90,1,.48) or ColorF(1,.2,.14,.75)
 for i=1,4 do
  debugDrawer:drawLine(p[i],p[i%4+1],line)
  if debugDrawer.drawSphere then debugDrawer:drawSphere(p[i],ok and .007 or .009,ok and ColorF(.44,.90,1,.9) or ColorF(1,.25,.12,.95)) end
 end
 if debugDrawer.drawTriSolid and color then
  local fill=ok and color(150,215,255,26) or color(255,50,35,46)
  if type(fill)~="number" then return end
  debugDrawer:drawTriSolid(p[1],p[2],p[3],fill);debugDrawer:drawTriSolid(p[1],p[3],p[4],fill)
 end
end
-- A held diagnostic instrument or fluid jug keeps its last resting pose
-- until a successful placement. A cancelled carry or reload is lossless.
function M.rest350(S,k,p,q)
 local b=S.data.business
 local spot=b and b.spots350 and b.spots350[k]
 if not spot then return p,q end
 local r=quatFromEuler(0,0,spot[4])*S.rot
 local g=bounds(portableModel(k))
 return S.centre+S.rot*vec3(spot[1],spot[2],spot[3])-r*vec3(g.x,g.y,g.z),r
end
-- Where a tool rests once its box is gone: a clear spot at the pallet.
function M.beside110(S,v,x,y)
 local L=shadetree_loose1000
 local items,surf=portableItems(S,nil,true),supports(S)
 for r=0,8 do for a=0,7 do
  local ok,_,px,py,z=L.probe(items,surf,v,x+math.cos(a*math.pi/4)*r*.15,y+math.sin(a*math.pi/4)*r*.15,.5,0,{stack=false})
  if ok and z<.3 then return {px,py,z,0} end
 end end
 return {x,y,0,0}
end
-- A clear place on a bench top for something new: {x,y,z,yaw}.
function M.spot110(S,k)
 local L,v=shadetree_loose1000,item(portableModel(k),k)
 local items=portableItems(S,k,true)
 local try={}
 local tx,ty=S.loft130 and -4.78 or 2.34,S.loft130 and 3.65 or 2.68
 for _,s in ipairs(supports(S)) do local top=s.z+s.h
  if top>.8 and top<1.0 and s.w>=.4 and s.l>=.4 then
   for i=1,9 do for j=1,9 do
    local x,y=s.x+(i/10-.5)*s.w,s.y+(j/10-.5)*s.l
    if inside105(x,y,S) then
     try[#try+1]={s=s,top=top,x=x,y=y,d=(x-tx)^2+(y-ty)^2}
    end
   end end
  end
 end
 -- As near the red tray as there is room.
 table.sort(try,function(a,b) return a.d<b.d end)
 for _,a in ipairs(try) do local s=a.s
  local ok,_,px,py,z=L.probe(items,clear099(S),v,a.x,a.y,a.top,0,{stack=false})
  if ok and math.abs(z-a.top)<.02 and math.abs(px-s.x)+v.w*.5<s.w*.5 and math.abs(py-s.y)+v.l*.5<s.l*.5 then return {px,py,z,0} end
 end
end
function M.portableAt350(S,e,f)
 if S.data.business and S.data.business.spots350 then
  return ray(S,e,f,portableItems(S,shadetree_diagnosis and shadetree_diagnosis.held110(S)))
 end
end
function M.portable350(S,k,eye,f,turn,put)
 if not (S.bench and S.data.business and S.centre and shadetree_loose1000) then return end
 -- The red tray takes its own tools back, each to its marked place.
 if shadetree_diagnosis and shadetree_diagnosis.overTray182 and shadetree_diagnosis.overTray182(S,k,eye,f) then
  local spots=S.data.business.spots350
  if put and spots then spots[k]=nil end
  return true,"tray"
 end
 if f.z>=-.04 then return end
 local x,y,z=nearest(S,S.data.bay1000 and S.data.bay1000.items or {},eye,f)
 if not inside105(x,y,S) or z>1.6 then
  if S.road170 and x then return false,"Aim at level ground near the car" end
  return
 end
 -- Don't drop through the engine, car or standing cabinet. Keep test
 -- points selectable when the player's aim drifts slightly off the fitting.
 local pt=ground170(S)+S.rot*vec3(x,y,z)
 if castRayStatic and (pt-eye):length()>castRayStatic(eye,f,3.3)+.16 then return end
 if math.abs(x)<1.08 and math.abs(y)<2.74 or S.mount and (pt-S.mount):length()<.62 then return end
 if S.loft130 and math.abs(x+4.78)<.31 and math.abs(y-3.63)<.53 then return end
 local b=S.data.business
 local last=b.spots350 and b.spots350[k]
 local yaw=shadetree_loose1000.align((last and last[4] or S.loft130 and -math.pi/2 or 0)+(turn or 0))
 local v=item(portableModel(k),k)
 local items=portableItems(S,k,true)
 local ok,_,px,py,top,a=shadetree_loose1000.probe(items,clear099(S),v,x,y,z,yaw,{stack=false,reach=SNAP155})
 ok=ok and inside105(px,py,S) and math.abs(top-z)<.035
 if not put and debugDrawer and debugDrawer.drawLine then
  ghost105(S,v,ok and px or x,ok and py or y,ok and top or z,yaw,ok)
 end
 if not ok then return false,"Find a clear spot" end
 if put then
  if shadetree_roadside170 and (k=="oilJug" or k=="coolantJug") then
   shadetree_roadside170.park(S,k,px,py,top,a)
  end
  if not S.road170 then
   b.spots350=b.spots350 or {}
   b.spots350[k]={px,py,top,a}
  end
  if shadetree_foley805 then shadetree_foley805.event(S,top<.28 and "floor" or "bench") end
 end
 return true
end
-- Call every frame. Draws nothing unless E would place; returns ok,kind|reason,x,y,z when it would.
function M.preview105(S)
 if not S or not S.data or not S.centre then return end
 if S.inspect105 and (S.grip10 or S.carry or names[S.hand]) then return end
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local o=S.grip10 and bag(S.data).items[S.grip10]
 if (o or S.hand or S.carry or loaded(S)) and bin100.aimBin(S,eye,f) then return end
 if o and S.inspect105 and spare090.refund(S,o,eye,f,false)~=nil then return end
 if o and o.cb065 and (S.inspect105 or shadetree_metering900.rebuild065.target(S,eye,f,o.cb065)) then return end
 -- Customer mounts, the press and the filter seat own E when their
 -- read-only picker returns a prompt. Keep the floor visible beside them.
 local auto=shadetree_undercar and shadetree_undercar.automatic060
 if o and auto then
  if o.at060 and (S.inspect105 or auto.seat(S,eye,f,o)) then return end
  if not o.at060 and not o.ticket080 and auto.bay and
     (o.trim090 or o.part090 or o.run500 or o.corner080 or S.job and S.job.physical090)
     and auto.bay(S,eye,f)~=nil then return end
 end
 if not placing105(S,eye,f) then return end
 local v,ok,kind,x,y,z,yaw=plan130(S,eye,f)
 if not v then return end
 ghost105(S,v,x,y,z,yaw,ok)
 return ok,kind,x,y,z
end
return M

