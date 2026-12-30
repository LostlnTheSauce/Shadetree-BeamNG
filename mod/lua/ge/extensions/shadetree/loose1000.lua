-- Loose garage items: lightweight box physics in local garage coordinates.
-- Items {x,y,z,yaw,w,l,h,vx,vy,vz,sleep,material}: z is the bottom, x/y centred, w/l/h full extents.
-- Surfaces {x,y,z,w,l,h[,yaw,material]} are static boxes acting as supports and walls. Floor is z=0.
local M={}

local G,MAXDT,TOL,SKIN,NUDGE=9.81,1/60,.01,.002,.02
local IMPACT,BOUNCE,REST,SETTLE,TIP,VMAX=.5,.9,.05,.3,3,25
M.limit,M.floorOut,M.ceiling=200,-5,60

M.materials={
 metal={f=.45,b=.18},iron={f=.5,b=.12},rubber={f=.9,b=.45},wood={f=.55,b=.25},
 cardboard={f=.6,b=.08},plastic={f=.4,b=.3},glass={f=.35,b=.2},cloth={f=.8,b=.02}
}
local default={f=.5,b=.15}

local function num(v) return type(v)=="number" and v==v and v>-math.huge and v<math.huge end
local function mat(it) return M.materials[it.material] or default end

-- Hand releases only. Regular floor settling and bench placement keep their
-- old behavior. These are gameplay estimates in kg for impulse sharing and
-- contact response. All pieces still fall at the same gravitational rate.
local cases={
 battery={mass=19,bounce=.055,rock=.07,cue="floor"},
 gearbox={mass=52,bounce=.038,rock=.055,cue="casting"},
 shaft={mass=9,bounce=.13,rock=.18,cue="tin"},
 carb={mass=4,bounce=.23,rock=.64,cue="alloy"},
 casting={mass=16,bounce=.07,rock=.14,cue="casting"}
}
local function profile(o)
 local id=o.sku120 or o.model
 if type(id)=="string" and id:match("^m4battery[12]$") then return cases.battery end
 if type(o.drive240)=="string" then
  if (o.coreSku090 or o.drive240):match("^gearbox%d") then return cases.gearbox end
  if (o.coreSku090 or o.drive240):match("^shaft%d") then return cases.shaft end
 end
 local k=o.key
 if k=="carb" or k=="sport" or k=="quad" then return cases.carb end
 if k=="iron" or k=="dual" or type(o.cargo)=="table" and (o.cargo.k=="head" or o.cargo.k=="crank") then return cases.casting end
end
-- This transient pitch is presentation only. Position, yaw and velocity
-- remain in the ordinary loose record, so an interrupted drop can settle.
local inFlight=setmetatable({},{__mode="k"})
function M.release360(o,x,y,walkX,walkY)
 local spec=profile(o)
 if not spec then return M.drop(o,0,0,0) end
 local speed=math.min(.55,1.03/math.sqrt(spec.mass))
 local vx,vy=x*speed+walkX*.48,y*speed+walkY*.48
 local cap=math.max(1,math.sqrt(vx*vx+vy*vy)/.92)
 M.drop(o,vx/cap,vy/cap,0)
 inFlight[o]={spec=spec,tilt=0}
 return o
end
function M.pitch360(o)
 local r=inFlight[o]
 if r and not o.sleep then return r.tilt end
end
local function transfer(it,o)
 if not inFlight[it] and not inFlight[o] then return .5 end
 local a,b=profile(it),profile(o)
 if not a and not b then return .5 end
 local m,n=a and a.mass or 3,b and b.mass or 3
 return m/(m+n)
end

local function sized(b)
 return type(b)=="table" and num(b.w) and num(b.l) and num(b.h) and b.w>0 and b.l>0 and b.h>0
end

local function placed(b)
 return num(b.x) and num(b.y) and num(b.z) and math.abs(b.x)<=M.limit and math.abs(b.y)<=M.limit
  and b.z>=M.floorOut and b.z<=M.ceiling
end

-- Axis-aligned half extents of a yawed footprint
local function half(b,yaw)
 yaw=yaw or b.yaw
 if not num(yaw) then yaw=0 end
 local c,s=math.abs(math.cos(yaw)),math.abs(math.sin(yaw))
 local w,l=b.w*.5,b.l*.5
 return c*w+s*l,s*w+c*l
end

-- Highest top at or below bottom+TOL under a footprint; floor otherwise
local function support(list,self,x,y,hx,hy,bottom)
 local top,ref=0,nil
 for i=1,#list do
  local o=list[i]
  if o~=self then
   local t=o.z+o.h
   if t>top and t<=bottom+TOL then
    local ox,oy=half(o)
    if hx+ox-math.abs(x-o.x)>0 and hy+oy-math.abs(y-o.y)>0 then top,ref=t,o end
   end
  end
 end
 return top,ref
end

local function hit(hits,id,it,o,dyn,speed,kind)
 local old=hits[id]
 if old and old.speed>=speed then return end
 local flight=inFlight[it]
 hits[id]={id=id,other=o and dyn[o] or nil,speed=speed,kind=kind,material=it.material,
  cue360=flight and flight.spec.cue,
  otherMaterial=o and o.material or (o==nil and "floor" or nil),x=it.x,y=it.y,z=it.z}
end

local function recover(it)
 it.x=num(it.rx) and it.rx or 0
 it.y=num(it.ry) and it.ry or 0
 it.z=num(it.rz) and it.rz or 0
 if not num(it.yaw) then it.yaw=0 end
 it.vx,it.vy,it.vz,it.still,it.sleep=0,0,0,0,false
end

local function advance(id,it,list,dyn,dt,hits)
 local m=mat(it)
 local flight=inFlight[it]
 local hx,hy=half(it)
 local base,ref=support(list,it,it.x,it.y,hx,hy,it.z)
 if it.sleep then
  if it.z-base<=SKIN*2 then return end
  it.sleep,it.still=false,0
 end
 local vx=num(it.vx) and it.vx or 0
 local vy=num(it.vy) and it.vy or 0
 local vz=(num(it.vz) and it.vz or 0)-G*dt
 if it.z<=base+SKIN and vz<=0 then
  local c=ref and support(list,it,it.x,it.y,0,0,it.z) or base
  if c<base-SKIN then
   -- centre overhangs its support: slide off the edge
   local dx,dy=it.x-ref.x,it.y-ref.y
   local n=math.sqrt(dx*dx+dy*dy)
   if n<1e-6 then dx,dy,n=1,0,1 end
   vx,vy=vx+dx/n*TIP*dt,vy+dy/n*TIP*dt
  else
   local sp,d=math.sqrt(vx*vx+vy*vy),m.f*G*dt
   if sp<=d then vx,vy=0,0 else vx,vy=vx*(1-d/sp),vy*(1-d/sp) end
  end
 end
 local sp=math.sqrt(vx*vx+vy*vy+vz*vz)
 if sp>VMAX then vx,vy,vz=vx*VMAX/sp,vy*VMAX/sp,vz*VMAX/sp end

 -- Side collisions against walls, shelves and other items
 local nx,ny=it.x+vx*dt,it.y+vy*dt
 local z0,z1=it.z,it.z+it.h
 for i=1,#list do
  local o=list[i]
  if o~=it and o.z<z1-TOL and o.z+o.h>z0+TOL then
   local ox,oy=half(o)
   local px,py=hx+ox-math.abs(nx-o.x),hy+oy-math.abs(ny-o.y)
   if px>0 and py>0 then
    local other=dyn[o]
    if px<py then
     local s=nx>=o.x and 1 or -1
     nx=nx+s*px
     if vx*s<0 then
      if other and not o.guard then o.vx,o.sleep,o.still=(num(o.vx) and o.vx or 0)+vx*transfer(it,o),false,0 end
      if math.abs(vx)>IMPACT then hit(hits,id,it,o,dyn,math.abs(vx),"side") end
      vx=-vx*m.b
     end
    else
     local s=ny>=o.y and 1 or -1
     ny=ny+s*py
     if vy*s<0 then
      if other and not o.guard then o.vy,o.sleep,o.still=(num(o.vy) and o.vy or 0)+vy*transfer(it,o),false,0 end
      if math.abs(vy)>IMPACT then hit(hits,id,it,o,dyn,math.abs(vy),"side") end
      vy=-vy*m.b
     end
    end
   end
  end
 end

 -- Vertical: land on floor, shelves or stacked items; stop under overhead boxes
 local nb,nref=support(list,it,nx,ny,hx,hy,it.z)
 local nz=it.z+vz*dt
 if nz<=nb then
  local down=-vz
  if down>IMPACT then hit(hits,id,it,nref,dyn,down,"land") end
  local bounce=flight and flight.spec.bounce or not it.guard and m.b or 0
  vz=down>BOUNCE and down*bounce or 0
  nz=nb
 elseif vz>0 then
  for i=1,#list do
   local o=list[i]
   if o~=it and o.z>=z1-TOL and nz+it.h>o.z then
    local ox,oy=half(o)
    if hx+ox-math.abs(nx-o.x)>0 and hy+oy-math.abs(ny-o.y)>0 then nz,vz=math.max(it.z,o.z-it.h),0 end
   end
  end
 end
 if flight then
  -- Rock about the leading edge in flight. The change in vertical speed
  -- reverses that motion at impact, then damps it against the floor.
  local target=flight.spec.rock*math.max(-.6,math.min(1,-vz*.28))
  flight.tilt=target+(flight.tilt-target)*math.exp(-dt*(nz>nb+SKIN and 12 or 24))
 end
 it.x,it.y,it.z,it.vx,it.vy,it.vz=nx,ny,nz,vx,vy,vz
 if it.guard then it.guard=num(it.guard) and it.guard>dt and it.guard-dt or nil end

 if nz<=nb+SKIN and vx*vx+vy*vy<REST*REST and math.abs(vz)<REST then
  it.still=(it.still or 0)+dt
  if it.still>=SETTLE then
   it.vx,it.vy,it.vz,it.sleep,it.guard=0,0,0,true,nil
   it.rx,it.ry,it.rz=nx,ny,nz
   inFlight[it]=nil
  end
 else
  it.still=0
 end
end

function M.valid(item)
 if type(item)~="table" then return false,"type" end
 if not sized(item) then return false,"size" end
 if not (num(item.x) and num(item.y) and num(item.z)) then return false,"position" end
 if item.yaw~=nil and not num(item.yaw) then return false,"yaw" end
 for _,k in ipairs({"vx","vy","vz"}) do
  if item[k]~=nil and not num(item[k]) then return false,"velocity" end
 end
 if not placed(item) then return false,"bounds" end
 return true
end

function M.drop(item,vx,vy,vz)
 if type(item)~="table" then return item end
 inFlight[item]=nil
 item.vx=num(vx) and vx or 0
 item.vy=num(vy) and vy or 0
 item.vz=num(vz) and vz or 0
 item.sleep,item.still=false,0
 item.guard=M.guard
 return item
end

local function gather(items,surfaces)
 local list,dyn,ids={},{},{}
 if type(surfaces)=="table" then
  for _,s in pairs(surfaces) do
   if sized(s) and num(s.x) and num(s.y) and num(s.z) then list[#list+1]=s end
  end
 end
 for id,it in pairs(items) do
  if sized(it) and placed(it) and not (it.chest095 and it.sleep and it.z< -4) then
   list[#list+1],dyn[it],ids[#ids+1]=it,id,id
  end
 end
 return list,dyn,ids
end

function M.step(items,surfaces,dt)
 local out={}
 if type(items)~="table" or not num(dt) or dt<=0 then return out end
 dt=math.min(dt,.25)
 for id,it in pairs(items) do
  if sized(it) and not placed(it) then
   recover(it)
   out[#out+1]={id=id,kind="recover",speed=0,material=it.material,x=it.x,y=it.y,z=it.z}
  end
 end
 local list,dyn,ids=gather(items,surfaces)
 local order=function(a,b)
  local za,zb=items[a].z,items[b].z
  if za~=zb then return za<zb end
  return tostring(a)<tostring(b)
 end
 local hits={}
 local n=math.ceil(dt/MAXDT)
 local h=dt/n
 for _=1,n do
  table.sort(ids,order)
  for i=1,#ids do
   local id=ids[i]
   advance(id,items[id],list,dyn,h,hits)
  end
 end
 for it,id in pairs(dyn) do
  if not placed(it) then
   recover(it)
   out[#out+1]={id=id,kind="recover",speed=0,material=it.material,x=it.x,y=it.y,z=it.z}
  end
 end
 local landed={}
 for _,e in pairs(hits) do landed[#landed+1]=e end
 table.sort(landed,function(a,b) return a.speed>b.speed end)
 for i=1,#landed do out[#out+1]=landed[i] end
 return out
end

local rings={{0,0}}
for _,r in ipairs({.05,.1,.15,.25}) do
 for k=0,7 do
  local a=k*math.pi/4
  rings[#rings+1]={math.cos(a)*r,math.sin(a)*r}
 end
end

local function blocked(list,self,x,y,hx,hy,bottom,height)
 for i=1,#list do
  local o=list[i]
  if o~=self and o.z<bottom+height-TOL and o.z+o.h>bottom+TOL then
   local ox,oy=half(o)
   if hx+ox-math.abs(x-o.x)>SKIN and hy+oy-math.abs(y-o.y)>SKIN then return true end
  end
 end
 return false
end

-- Where item table it would rest if set down at x,y,z; never mutates. it need not be in items.
-- opts.stack: nil/true any support, false no loose item underneath, or the one item allowed underneath.
-- opts.drop: z is a release height, so the column from the rest spot up to it must be clear too.
-- Returns ok,kind|reason,x,y,top,yaw.
function M.probe(items,surfaces,it,x,y,z,yaw,opts)
 if type(it)~="table" then return false,"missing" end
 if not sized(it) then return false,"size" end
 if not (num(x) and num(y) and num(z)) then return false,"position" end
 if math.abs(x)>M.limit or math.abs(y)>M.limit or z>M.ceiling then return false,"bounds" end
 if not num(yaw) then yaw=num(it.yaw) and it.yaw or 0 end
 opts=type(opts)=="table" and opts or {}
 local only=opts.stack
 local list,dyn=gather(type(items)=="table" and items or {},surfaces)
 local hx,hy=half(it,yaw)
 local function fit(px,py)
  local top,ref=support(list,it,px,py,hx,hy,z)
  local tall=opts.drop and math.max(it.h,z-top+it.h) or it.h
  if blocked(list,it,px,py,hx,hy,top,tall) then return "blocked",top,ref end
  if ref and dyn[ref]~=nil and only~=nil and only~=true and only~=ref then return "stack",top,ref end
  if ref and support(list,it,px,py,0,0,z)<top-SKIN then return "unstable",top,ref end
  return nil,top,ref
 end
 local reason="blocked"
 for i=1,#rings do
  local px,py=x+rings[i][1],y+rings[i][2]
  local r,top,ref=fit(px,py)
  if r=="unstable" and i==1 then
   -- centre overhangs: pull it just inside the support rather than relying on ring samples at the edge
   local ox,oy=half(ref)
   local mx,my=math.min(NUDGE,ox*.5),math.min(NUDGE,oy*.5)
   px=math.max(ref.x-ox+mx,math.min(ref.x+ox-mx,px))
   py=math.max(ref.y-oy+my,math.min(ref.y+oy-my,py))
   r,top,ref=fit(px,py)
  end
  if r then
   reason=r
  else
   return true,ref==nil and "floor" or (dyn[ref]~=nil and "stack" or "surface"),px,py,top,yaw
  end
 end
 return false,reason
end

-- 0.15.5 forgiving snap: with opts.reach set, a missed aim widens the search
-- outward in rings up to that radius, nearest spot first.
local function wider(reach)
 local out={}
 local r=.35
 while r<=reach+1e-9 do
  for k=0,15 do
   local a=k*math.pi/8
   out[#out+1]={math.cos(a)*r,math.sin(a)*r}
  end
  r=r+.1
 end
 return out
end
local probe1000=M.probe
function M.probe(items,surfaces,it,x,y,z,yaw,opts)
 local ok,kind,px,py,top,a=probe1000(items,surfaces,it,x,y,z,yaw,opts)
 if ok or type(opts)~="table" or not num(opts.reach) or opts.reach<.35 or kind=="size" or kind=="position" or kind=="bounds" or kind=="missing" then
  return ok,kind,px,py,top,a
 end
 local reach=math.min(opts.reach,1)
 local inner={}
 for k,v in pairs(opts) do inner[k]=v end
 inner.reach=nil
 for _,r in ipairs(wider(reach)) do
  local ok2,kind2,qx,qy,qt,qa=probe1000(items,surfaces,it,x+r[1],y+r[2],z,yaw,inner)
  -- Never snap down off a shelf or up onto one the aim was not on
  if ok2 and math.abs(qt-z)<=.03 then return ok2,kind2,qx,qy,qt,qa end
 end
 return ok,kind,px,py,top,a
end

-- Yaw within tol of a quarter turn settles square to the bench edges.
function M.align(yaw,tol)
 if not num(yaw) then return 0 end
 tol=num(tol) and tol or .14
 local q=math.pi/2
 local s=math.floor(yaw/q+.5)*q
 if math.abs(yaw-s)<=tol then yaw=s end
 return yaw%(2*math.pi)
end

-- A just-dropped item is guarded briefly: other items do not shove it and
-- the ordinary first landing stays on the shelf. A deliberate hand release
-- can bounce according to the part profile.
M.guard=.8

-- True when a resting item is hard to reach: covered by a static box above
-- it (under a bench or shelf) or pressed into one.
function M.hidden(items,surfaces,id)
 local it=type(items)=="table" and items[id]
 if type(it)~="table" or not sized(it) or not placed(it) then return false end
 local hx,hy=half(it)
 for _,o in pairs(type(surfaces)=="table" and surfaces or {}) do
  if sized(o) and num(o.x) and num(o.y) and num(o.z) then
   local ox,oy=half(o)
   if hx+ox-math.abs(it.x-o.x)>SKIN and hy+oy-math.abs(it.y-o.y)>SKIN and o.z>=it.z+it.h*.5-TOL then return true end
  end
 end
 return false
end

-- Nearest clear floor or surface spot to x,y for a hard to reach item; slides it there.
function M.retrieve(items,surfaces,id,x,y,opts)
 local it=type(items)=="table" and items[id]
 if type(it)~="table" then return false,"missing" end
 if not num(x) or not num(y) then x,y=it.x,it.y end
 opts=type(opts)=="table" and opts or {}
 local reach=num(opts.reach) and math.min(opts.reach,2) or 1.2
 local tries={{0,0}}
 local r=.1
 while r<=reach+1e-9 do
  for k=0,15 do local a=k*math.pi/8;tries[#tries+1]={math.cos(a)*r,math.sin(a)*r} end
  r=r+.1
 end
 local z=num(opts.z) and opts.z or 0
 for _,t in ipairs(tries) do
  local px,py=x+t[1],y+t[2]
  local ok,kind,qx,qy,top=probe1000(items,surfaces,it,px,py,z,it.yaw,{stack=false})
  if ok and math.abs(top-z)<=TOL then
   local was={it.x,it.y,it.z}
   it.x,it.y,it.z=qx,qy,top
   if not M.hidden(items,surfaces,id) then
    it.vx,it.vy,it.vz,it.sleep,it.still,it.guard=0,0,0,true,0,nil
    it.rx,it.ry,it.rz=qx,qy,top
    return true,kind
   end
   it.x,it.y,it.z=was[1],was[2],was[3]
  end
 end
 return false,"blocked"
end

function M.place(items,surfaces,id,x,y,z,yaw,opts)
 local it=type(items)=="table" and items[id]
 if type(it)~="table" then return false,"missing" end
 local ok,kind,px,py,top
 ok,kind,px,py,top,yaw=M.probe(items,surfaces,it,x,y,z,yaw,opts)
 if not ok then return false,kind end
 M.rest130(it,px,py,top,yaw)
 return true,kind
end
-- Commit a successful probe. A cargo token need only leave stock once
-- the controller has found a place for the complete assembly.
function M.rest130(it,px,py,top,yaw)
 it.guard=nil
 inFlight[it]=nil
 it.x,it.y,it.z,it.yaw=px,py,top,yaw
 it.vx,it.vy,it.vz,it.sleep,it.still=0,0,0,true,0
 it.rx,it.ry,it.rz=px,py,top
end

return M
