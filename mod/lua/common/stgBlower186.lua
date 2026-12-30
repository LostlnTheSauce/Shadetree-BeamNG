-- 1.8.6 blower kits, bolted up by hand. Seats, real fasteners, what holds what,
-- what a loose piece does to a running engine, and the blower manifold as an
-- ordinary intake (number 7). Millimetres in the comments, metres in the code,
-- everything in the carb pad frame of boost150.py. See docs/RealParts186-blower.md.
local B={}
local aim=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local engine186=extensions and require("stgEngine186") or dofile("mod/lua/common/stgEngine186.lua")
local cond=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local plate195=extensions and require("stgPlate195") or dofile("mod/lua/common/stgPlate195.lua")
B.plate195=plate195
local min,max,abs,ceil=math.min,math.max,math.abs,math.ceil
B.intake=7
B.name="Blower manifold"
local AX,CZ=.056,-.379
-- field, model suffix, label, variant, field holding the piece in hand, needed purchase
local list={
 {"size","Case1","Cascade 6-71",1,"staged","s1"},{"size","Case2","Cascade 8-71",2,"staged","s2"},{"size","Case3","Cascade 177",3,"staged","s3"},
 {"crank","Crank1","32T crank pulley",1,"lower"},{"crank","Crank2","40T crank pulley",2,"lower","drive"},
 {"idler","Idler","Belt idler"},
 {"upper","Snout1","44T snout pulley",1,"top","large"},{"upper","Snout2","38T snout pulley",2,"top","quick"},
 {"upper","Snout3","177 street snout pulley",3,"top3","s3"},{"upper","Snout4","177 hot snout pulley",4,"top3","small"},
 {"belt","Belt","Gilmer belt"},{"adapter","Adapter","Carb plate"},
 {"second","Front","Front four-barrel",nil,nil,"large"},{"rail","Rail","Fuel distribution block",nil,nil,"large"},
 {"scoop","Scoop","Air scoop"}}
B.list=list
local spares={"b1","b2","b3","b4"}
local function roots(d) return d and d.performance and d.performance.roots end
B.roots=roots
local function kit(b) return b and (b.owned.s1 or b.owned.s2 or b.owned.s3) and true or false end
-- The 177 has a shorter carb plate and scoop. One loose piece serves an owner
-- of both kits, so the size in hand only depends on what was bought.
local function short(b) return not (b.owned.s1 or b.owned.s2) end

-- FASTENERS. Each row: position, then how the hex faces, its size and mesh.
local function set(points,label,o)
 local out={}
 for i,p in ipairs(points) do
  out[i]={p[1],p[2],p[3],forward=o.forward,side=o.side,size=o.size,torque=o.torque or 20,mesh=o.mesh,keep=o.keep,
   label=label..(#points>1 and " "..i or "")}
 end
 return out
end
local function corners(x,y,z) return {{-x,-y,z},{x,-y,z},{-x,y,z},{x,y,z}} end
local function three(z)
 local out={}
 for i=0,2 do local a=math.pi*(.5+i*2/3);out[i+1]={.025*math.cos(a),.556,z+.025*math.sin(a)} end
 return out
end
local fixed={
 case=set(corners(.162,.137,.0134),"Blower nut",{size="11/16",torque=12,mesh="r6Nut"}),
 case3=set(corners(.162,.137,.0134),"Blower nut",{size="1/2",torque=12,mesh="r6Nut"}),
 crank=set(three(CZ),"Crank pulley bolt",{size="9/16",torque=40,forward=true}),
 upper=set(three(AX),"Snout pulley bolt",{size="9/16",torque=40,forward=true}),
 key=set({{0,.556,AX}},"Snout pulley bolt",{size="3/4",torque=40,forward=true}),
 adapter=set(corners(.112,.112,.181),"Carb plate bolt",{size="1/2",torque=20}),
 second=set({{-.083,.040,.1965},{.083,.040,.1965},{-.083,.200,.1965},{.083,.200,.1965}},"Front carb nut",{size="1/2",torque=14,mesh="flange180"}),
 scoop=set({{0,-.116,.4185},{0,.116,.4235}},"Scoop wing nut",{size="hand",torque=0,mesh="r6Wing"}),
 scoop3=set({{0,0,.4195}},"Scoop wing nut",{size="hand",torque=0,mesh="r6Wing"})
}
do
 local a=set({{.1291,-.090,.170},{.1291,.090,.170}},"Fuel block screw",{size="7/16",torque=12,side=true,mesh="r6Screw"})
 local b=set({{.134,.018,.257},{.134,.250,.257}},"Fuel line nut",{size="5/8",torque=20,side=true,mesh="r6Union"})
 fixed.rail={a[1],a[2],b[1],b[2]}
end
-- The pulley slides along the slot in the bracket. Its nut goes with it.
local slot={.1015,.108,.115,.116,.117}
B.slot=slot
local idlers={}
for t=1,5 do
 local a=set({{-.094,.500,.094},{.094,.500,.094}},"Idler bracket bolt",{size="1/2",torque=20,forward=true})
 a[3]=set({{slot[t],.567,-.085}},"Idler pulley nut",{size="3/4",torque=60,forward=true,mesh="r6Lock",keep=true})[1]
 idlers[t]=a
end
-- 1.9.6: wet plates under the carburetors lift them, and what is screwed to
-- them, off the carb plate. The fuel block itself stays where it is.
local function wet196() return shadetree_performance and shadetree_performance.wet186 end
local function rise196(d) local W=wet196();return W and W.riseFront and W.riseFront(d) or 0 end
local high={}
local function lifted(field,h)
 if h==0 then return fixed[field] end
 if not high[field] then
  local out={}
  for i,x in ipairs(fixed[field]) do
   local y={};for k,v in pairs(x) do y[k]=v end
   if field~="rail" or i>2 then y[3]=y[3]+h end
   out[i]=y
  end
  high[field]=out
 end
 return high[field]
end
function B.bolts(b,field,variant,h)
 if h and h>0 and (field=="second" or field=="rail" or field=="scoop" and b.size~=3 and b.size>0) then return lifted(field,h) end
 if field=="size" then return variant==3 and fixed.case3 or fixed.case end
 if field=="upper" then return variant>2 and fixed.key or fixed.upper end
 if field=="idler" then return idlers[b.idler and b.tension or 1] end
 if field=="scoop" then return (b.size==3 or b.size==0 and short(b)) and fixed.scoop3 or fixed.scoop end
 return fixed[field]
end
function B.id(field,i) return "fixr6"..field..i end
local function stop(d,field,i)
 local t=d.bay1000 and d.bay1000.stops120
 return t and t[B.id(field,i)] or 3
end
B.stop=stop
-- 0 all tight, 1 all hand loose.
local function loose(d,field,from,to)
 if not (d.bay1000 and d.bay1000.stops120) then return 0 end
 local n=0
 for i=from,to do n=n+3-stop(d,field,i) end
 return n/(3*(to-from+1))
end
B.loose=loose

-- ROWS for parts120: every piece bought with a kit, fitted or not.
local function model(b,suffix)
 local small=short(b)
 if suffix=="Adapter" or suffix=="Scoop" then return "r6"..suffix..(small and "3" or ""),"r6"..suffix..(small and "" or "3") end
 return "r6"..suffix
end
function B.rows(d,add)
 local b=roots(d)
 if not b then return end
 for _,r in ipairs(list) do
  local need=r[6]
  if kit(b) and not need or b.owned[need] or need=="large" and (b.owned.s1 or b.owned.s2) then
   local m,alt=model(b,r[2])
   local row=add("r6"..r[1],r[3],m,b[r[1]]==(r[4] or true),r[5],r[4])
   row.key,row.alt,row.r186,row.bolts="r6"..r[2],alt,r[1],B.bolts(b,r[1],r[4],rise196(d))
  end
 end
 for i,k in ipairs(spares) do
  if b.belts186 and b.belts186[k] then
   local row=add("r6belt","Spare Gilmer belt","r6Belt",false)
   row.key,row.r186,row.spare186="r6Spare"..i,"belt",k
  end
 end
end

-- SEATS.
local function frame(S) return S.engineFrame180 or S.transfer and S.transfer.rot or S.rot end
local function bounds(m) return shadetree_bounds1000 and shadetree_bounds1000[m] end
local function beltMesh(b,shape) return "r6Belt"..max(1,b.crank)..max(1,b.upper)..(shape or "") end
function B.box(S,r)
 local b=roots(S.data)
 local m=r.model
 if r.r186=="belt" then m=beltMesh(b)
 elseif r.r186=="adapter" or r.r186=="scoop" then m="r6"..(r.r186=="adapter" and "Adapter" or "Scoop")..(b.size==3 and "3" or "") end
 local h=rise196(S.data)
 if h>0 and r.r186=="rail" then m,h="r6Rail196",0 elseif r.r186~="second" and r.r186~="scoop" then h=0 end
 local g=bounds(m)
 return g and S.mount and aim.mesh(S.mount+frame(S)*vec3(0,0,h),frame(S),g)
end
local function clear(S,eye,f,depth)
 return depth and depth<2.25 and not (castRayStatic and depth>castRayStatic(eye,f,3)+.065)
end
-- Aim anywhere at the outline. A miss on the engine keeps the part in hand and
-- says so. Returns a point, what is in the way, and the outline to draw.
function B.seat(S,r,eye,f)
 if not S.mount or S.data.service.stage=="hoist" or (S.mount-eye):length()>2.6 then return end
 local box=B.box(S,r)
 if not box then return end
 local why=B.block(S.data,r.r186,true,r.variant,r.spare186)
 local depth=aim.ray(box,eye,f,.055)
 if clear(S,eye,f,depth) then return eye+f*depth,why,box end
 local q=frame(S)
 depth=aim.ray(box,eye,f,.20) or aim.ray(aim.box(S.mount+q*vec3(0,.10,-.10),q,.74,1.08,.98),eye,f,0)
 if clear(S,eye,f,depth) then
  box.near=not why
  return eye+f*depth,why or "Aim at the outline",box
 end
end
-- Aim points for the diagnosis targets: the face of a fitted piece, else the
-- middle of its empty seat.
function B.points(S,t,at)
 local b=roots(S.data)
 for _,s in ipairs(B.shapes(b,rise196(S.data))) do local k="r6"..s[1];t[k]=t[k] or at(s[2],s[3],s[4]) end
 B.rows(S.data,function(id,_,m,on,_,variant)
  local r={model=m,variant=variant}
  if not t[id] and not on then
   r.r186=id:sub(3)
   local box=(r.r186~="size" or b.staged==variant) and B.box(S,r)
   t[id]=box and box.origin or nil
  end
  return r
 end)
end
-- Holding a piece shows its place from anywhere around the engine.
function B.outline(S,r)
 local eye=core_camera and core_camera.getPosition()
 if not eye or not S.mount or (S.mount-eye):length()>3.2 then return end
 local box=B.box(S,r)
 if box then
  local why=B.block(S.data,r.r186,true,r.variant,r.spare186)
  box.near=not why
  aim.draw(box,why,true)
 end
end

-- What is physically in the way. Nil when the piece goes on (or comes off).
-- Nothing here is about bolts: a loose piece stays where it was put.
function B.block(d,k,on,variant,spare)
 local b,p=roots(d),d.performance
 if not b then return "Order a Roots kit first" end
 local A=shadetree_assembly
 local carb=A and A.installed(d)
 if k=="size" then
  if on then
   if not b.base then return d.loc.dual==0 and "This intake has no deck for a blower   /   The blower manifold goes on in its place" or "Nothing to stand on yet   /   Fit the blower manifold first" end
   if carb then return "The carburetor is in the way" end
   if d.service.stage=="vehicle" and shadetree_performance then return shadetree_performance.clearance(d) end
   return
  end
  if b.belt then return "The blower belt still runs over its pulley" end
  if b.adapter then return "The carb plate is still bolted on top" end
  if b.upper>0 then return "The snout pulley is still on the nose" end
  if b.idler then return "The idler bracket is still on its spacers" end
 elseif k=="crank" then
  if b.belt then return "The blower belt is in the way" end
  if on and not d.top.balancer then return "It bolts to the harmonic damper   /   Fit that first" end
  if on and d.aux and d.aux.fitted and d.aux.fitted.pulley==0 then return "It bolts to the V-belt pulley   /   Fit that first" end
 elseif k=="idler" then
  if on and b.size==0 then return "It bolts to the spacers on the blower's front cover   /   Fit the case first" end
  if b.belt then return "The blower belt is still round the idler" end
  if b.upper>0 then return "The snout pulley is in front of the bracket" end
 elseif k=="upper" then
  if on and b.size==0 then return "It goes on the blower's nose   /   Fit the case first" end
  if on and (variant>2)~=(b.size==3) then return "This pulley does not fit the nose of this blower" end
  if b.belt then return "The blower belt is in the way" end
 elseif k=="belt" then
  if not on then return b.tension>1 and "Too tight to slip off   /   Slide the idler in" or nil end
  if b.crank==0 or b.upper==0 or not b.idler then return "Both pulleys and the idler go on before the belt" end
  if (spare and b.belts186[spare] or b.wear)>=100 then return "This belt has snapped" end
  if b.tension>1 then return "Too short to slip over   /   Slide the idler in first" end
 elseif k=="adapter" then
  if on then return b.size==0 and "It bolts to the top of the blower   /   Fit the case first" or nil end
  if b.scoop then return "The scoop is still on top" end
  if carb or b.second then
   -- Bolted to the plate they come along. With the nuts off they would fall.
   if not plate195.held(d) then return "A carburetor is loose on the plate" end
   local W=wet196()
   return plate195.block(d) or W and W.onPlate(d) or nil
  end
  local W=wet196()
  local why=W and W.onPlate(d)
  if why then return why end
 elseif k=="second" or k=="rail" then
  if on and b.size==3 then return "The 177 carries a single four-barrel" end
  if k=="second" then
   if on and not b.adapter then return "It sits on the carb plate   /   Fit that first" end
   if b.scoop then return "The scoop is in the way" end
   if b.rail then return "The fuel line is still on it" end
   local W=on and wet196()
   if W then return W.seatFront(d) end
  elseif on and not (b.second and carb) then return "Its lines reach both carburetors   /   Fit those first"
  elseif on and rise196(d)~=wet196().rise(d) then return "One carburetor stands higher than the other   /   The lines do not reach" end
 elseif k=="scoop" then
  if on and not (carb and b.adapter and (b.size==3 or b.second)) then return b.size==3 and "It stands on the carburetor   /   Fit that first" or "It stands on both carburetors   /   Fit those first" end
  if on and b.size~=3 and rise196(d)~=wet196().rise(d) then return "One carburetor stands higher than the other   /   It does not sit flat" end
 end
end

-- Aiming at what is fitted. Boxes in mm: centre x,y,z then width, length, height.
local cases={{334,0},{374,-13},{245,0}}
local lower,upper={56,70},{77,66.5,49,45}
local function shapes(b,rise)
 local out={}
 rise=(rise or 0)*1000
 local function add(k,x,y,z,w,l,h,round) if k=="second" or k=="scoop" or k=="rail" and z>240 then z=z+rise end;out[#out+1]={k,x*.001,y*.001,z*.001,w*.001,l*.001,h*.001,round} end
 local function span(k,x1,x2,y1,y2,z1,z2) add(k,(x1+x2)*.5,(y1+y2)*.5,(z1+z2)*.5,x2-x1,y2-y1,z2-z1) end
 local s=b.size==3
 if b.size>0 then
  local d,cy=unpack(cases[b.size])
  local front=cy+d*.5
  add("size",0,cy,84,290,d+20,140);add("size",0,0,7,352,300,14)
  add("size",0,(front+478)*.5,56,66,478-front,66)
 end
 if b.crank>0 then add("crank",0,512,-379,lower[b.crank]*2,98,lower[b.crank]*2,true) end
 if b.upper>0 then add("upper",0,532,56,upper[b.upper]*2,58,upper[b.upper]*2,true) end
 if b.idler then
  add("idler",0,496,56,220,14,150);add("idler",70,496,-35,90,14,120);add("idler",slot[b.tension]*1000,534,-85,86,68,86,true)
 end
 if b.belt and b.wear<100 then
  local r=((lower[max(1,b.crank)])+(upper[max(1,b.upper)]))*.5
  add("belt",-r-5,536,-165,50,44,350);add("belt",r+42,536,5,56,44,90);add("belt",r+44,536,-180,60,44,120);add("belt",r+12,536,-275,56,44,110)
 end
 if b.adapter then add("adapter",0,0,170,246,s and 271 or 464,22) end
 if b.second then
  span("second",-100,100,24,232,182,201);span("second",-95,112,24,248,201,265);span("second",-71,71,46,190,265,306)
 end
 if b.rail then
  span("rail",153,206,-59,59,183,238);span("rail",124,202,-74,74,179,183)
  span("rail",118,164,243,257,250,265);span("rail",118,164,11,25,250,265)
  span("rail",165,186,40,250,262,278);span("rail",160,186,-20,25,258,284)
  span("rail",-114,-104,-124,124,260,270);for y=-116,116,232 do span("rail",-114,-104,y-9,y+9,221,266) end
 end
 if b.scoop then
  local m=s and .62 or 1
  local nose=s and 165 or 237
  span("scoop",-131,131,-224*m,nose,300,380);span("scoop",-127,127,-200*m,nose,380,400)
  span("scoop",-100,100,-162*m,190*m,400,415);span("scoop",-129,129,nose-48,nose,380,409)
 end
 return out
end
B.shapes=shapes
-- A pulley is round: the corners of its box are open air.
local function drum(box,eye,f,limit)
 local near,far=aim.ray(box,eye,f,.002,limit)
 if not near then return end
 local v=eye-box.origin
 local x,z,a,c=v:dot(box[1]),v:dot(box[3]),f:dot(box[1]),f:dot(box[3])
 local r=box.half[1]
 local n=a*a+c*c
 if n<1e-9 then return x*x+z*z<=r*r and near or nil end
 local h=(x*a+z*c)/n
 local e=h*h-(x*x+z*z-r*r)/n
 if e<0 then return end
 e=math.sqrt(e)
 near,far=max(near,-h-e),min(far,-h+e)
 return near<=far and near or nil
end
function B.pick(S,eye,f,limit)
 local b=roots(S.data)
 if not b or not S.mount or S.data.service.stage=="hoist" then return end
 local q=frame(S)
 local depth,id
 for _,s in ipairs(shapes(b,rise196(S.data))) do
  local box=aim.box(S.mount+q*vec3(s[2],s[3],s[4]),q,s[5],s[6],s[7])
  local t=s[8] and drum(box,eye,f,limit) or not s[8] and aim.ray(box,eye,f,.002,limit)
  if t and (not depth or t<depth) then depth,id=t,s[1] end
 end
 if id then return {kind="performance",id="r6"..id,pos=eye+f*depth,distance=depth,solid186=true} end
end

-- A hex the player looks straight at. A piece of the kit in front of it still
-- covers it. Real castings have round shoulders, so each plain box is trimmed
-- first, and a hex may sit deep inside the box of its own piece.
local function covered(S,b,own,eye,f,depth)
 local q=frame(S)
 local function trim(x) return x-min(.034,x*.6) end
 for _,s in ipairs(shapes(b,rise196(S.data))) do
  local room=s[1]==own and .13 or .045
  -- Fuel lines are thin enough to see past.
  if depth>room and min(s[5],s[6],s[7])>.015 then
   local box=aim.box(S.mount+q*vec3(s[2],s[3],s[4]),q,trim(s[5]),trim(s[6]),trim(s[7]))
   if (s[8] and drum(box,eye,f,depth-room) or not s[8] and aim.ray(box,eye,f,0,depth-room)) then return true end
  end
 end
 return false
end
function B.hex(S,eye,f,limit)
 local b=roots(S.data)
 local t=S.serviceTargets
 if not b or not t then return end
 local best,edge
 for id,p in pairs(t) do
  local own=id:match("^fixr6(%a+)%d$")
  if own then
   local miss,depth=aim.off(p,eye,f)
   if depth>.05 and depth<=limit and miss<.013 and (not edge or miss<edge) and not covered(S,b,own,eye,f,depth) then
    best,edge={kind="service",id=id,pos=p,distance=(p-eye):length(),hex186=true},miss
   end
  end
 end
 return best,edge
end
function B.title(d,id)
 local b=roots(d)
 for _,r in ipairs(list) do if b and "r6"..r[1]==id and (b[r[1]]==(r[4] or true) or not r[4]) then return r[3] end end
end

-- TURNING AND TENSION.
local function rotation(a) return quatFromEuler(0,a,0) end
local function running(S) return S.run806 and (S.run806.rpm or 0)>1 end
local function ratio(b)
 if b.size==3 then return (b.crank==2 and 40 or 32)/32*(b.upper==4 and 1.9 or 1.75) end
 return (b.crank==2 and 40 or 32)/(b.upper==2 and 38 or 44)
end
B.ratio=ratio
local function driven(b) return b.belt and b.wear<100 and b.crank>0 and b.upper>0 end
B.driven=driven
local function crankTurn(S)
 if running(S) then return S.run806.phase or 0 end
 return -math.rad(S.angle806 or S.data.bottom and S.data.bottom.angle or 0)
end
local function snoutTurn(S)
 local b=roots(S.data)
 local own=S.turn186 or 0
 if driven(b) and (running(S) or b.tension>1) then return crankTurn(S)*ratio(b)+own end
 return own
end
local function vitals(S)
 if S.data.service.stage=="vehicle" and shadetree_workshop and shadetree_workshop.lastVitals then
  local m=shadetree_workshop.lastVitals()
  if m and (not m.id or m.id==S.data.serial) and (m.rpm or 0)>1 then return true end
 end
 return running(S)
end
local STEP=math.pi/9
function B.spin(S,delta)
 local d=S.data
 local b=roots(d)
 if vitals(S) then return false,"Switch off the engine first" end
 if driven(b) and b.tension>1 and d.bottom and d.bottom.crank then
  local ok,msg=shadetree_bottom.act(d,"turn",delta)
  if not ok then return false,msg end
  return true,"The belt takes the crank along"
 end
 S.turn186=((S.turn186 or 0)-delta*STEP)%(2*math.pi)
 return true,"The rotors turn freely"
end
-- The pulley covers the balancer bolt, so a bar on its own bolts turns the engine.
function B.turnCrank(S,delta)
 local d=S.data
 if vitals(S) then return false,"Switch off the engine first" end
 if not d.bottom or not d.bottom.crank then return false,"No crankshaft behind it" end
 if loose(d,"crank",1,3)>0 then return false,"The pulley slips on the balancer" end
 local ok,msg=shadetree_bottom.act(d,"turn",delta)
 return ok,msg
end
local tight={"Falls off the pulleys by hand","Gives about 2 in","Gives about 1 in","Gives about 1/2 in","Hardly gives at all"}
function B.push(S)
 local b=roots(S.data)
 if vitals(S) then return false,"Switch off the engine first" end
 S.push186=os.clock()+.85
 return true,"Belt   /   "..tight[b.tension]
end
function B.slide(d,delta)
 local b=roots(d)
 if stop(d,"idler",3)>1 and d.bay1000 then return false,"The idler pulley nut is tight" end
 local n=min(5,max(1,b.tension+(delta>0 and 1 or -1)))
 if n==b.tension then return false,delta>0 and (b.belt and "It will not go out any further" or "End of the slot") or "All the way in" end
 b.tension=n
 return true,delta>0 and "Idler slid out" or "Idler slid in"
end
function B.scroll(S,k,delta)
 local d=S.data
 local b=roots(d)
 if delta~=1 and delta~=-1 then return false,"Scroll to turn" end
 if k=="upper" and b.upper>0 then return B.spin(S,delta) end
 if k=="crank" and b.crank>0 then return B.turnCrank(S,delta) end
 if (k=="idler" and b.idler or k=="rail" and b.rail) and not vitals(S) then return shadetree_performance.use(d,"r6"..k,delta) end
 if vitals(S) then return false,"Switch off the engine first" end
 return false,"Use E at the part"
end

-- DRAWING. Turning pieces swing about their own shafts.
local function about(S,q,x,z,a)
 local r=rotation(a)*q
 return S.mount+q*vec3(x,0,z)-r*vec3(x,0,z),r
end
local function seatOf(S,q,field)
 if field=="crank" then return about(S,q,0,CZ,crankTurn(S)) end
 if field=="upper" then return about(S,q,0,AX,snoutTurn(S)) end
 return S.mount,q
end
local function beltShape(S,b)
 local pushed=S.push186 and os.clock()<S.push186
 local t=b.tension==1 and "S" or b.tension>3 and "T" or ""
 return beltMesh(b,t..(pushed and "P" or ""))
end
function B.visible(S,q)
 local b,out=roots(S.data),{}
 if not b then return out end
 local function add(m,p,r) out[m]={p or S.mount,r or q} end
 if b.size>0 then
  add("r6Case"..b.size)
  local a,cy=snoutTurn(S),cases[b.size][2]*.001
  for side,x in pairs({L=-.057,R=.057}) do
   add("r6Rotor"..side..b.size,S.mount+q*vec3(x,cy,.078),rotation(side=="L" and -a or a)*q)
  end
 end
 if b.crank>0 then add("r6Crank"..b.crank,seatOf(S,q,"crank")) end
 if b.upper>0 then add("r6Snout"..b.upper,seatOf(S,q,"upper")) end
 if b.idler then add("r6Idler");add("r6IdlerWheel",S.mount+q*vec3(slot[b.tension],0,-.085)) end
 if b.belt and b.wear<100 then
  local m=beltShape(S,b)
  if m==beltMesh(b) then m=cond.mesh(m,cond.level(b.wear)) end
  add(m)
 end
 if b.adapter then add("r6Adapter"..(b.size==3 and "3" or "")) end
 local h=rise196(S.data)
 local up=h>0 and S.mount+q*vec3(0,0,h) or nil
 if b.second then add("r6Front",up) end
 if b.rail then add(h>0 and "r6Rail196" or "r6Rail") end
 if b.scoop then add("r6Scoop"..(b.size==3 and "3" or ""),up) end
 return out
end
-- Bolt heads and their aim points. part() keys its props with svc_ like service.lua.
function B.hardware(S,q,part,hidden,rows,draw)
 local b=roots(S.data)
 if not b and not S.hard186 then return end
 local seen={}
 for _,r in ipairs(rows) do
  if r.r186 and r.installed and r.bolts then
   local p,a=nil,q
   if S.mount then p,a=seatOf(S,q,r.r186) end
   draw(S,r,p,a,part,hidden)
   for i in ipairs(r.bolts) do seen[B.id(r.r186,i)]=r.bolts[i].mesh or "hex105" end
  end
 end
 for id,mesh in pairs(S.hard186 or {}) do if not seen[id] and S.objects["svc_"..id] then part(id,mesh,hidden,q) end end
 S.hard186=next(seen) and seen or nil
end
-- What rides along on a loose piece.
function B.ride(id,v,p,q,show)
 local n=v.sku120:match("^r6Case(%d)$")
 if n then
  n=tonumber(n)
  for side,x in pairs({L=-.057,R=.057}) do show("rotor"..side..id,"r6Rotor"..side..n,p+q*vec3(x,cases[n][2]*.001,.078),q) end
 elseif v.plate195 then plate195.show(id,v,p,q,show)
 elseif v.sku120=="r6Idler" then show("wheel"..id,"r6IdlerWheel",p+q*vec3(slot[1],0,-.085),q) end
end
function B.shape(d,v)
 local b=roots(d)
 local i=v.sku120=="r6Belt" and 0 or v.sku120 and tonumber(v.sku120:match("^r6Spare(%d)$"))
 if not b or not i then return end
 return cond.mesh("r6Belt",cond.level(i==0 and b.wear or b.belts186 and b.belts186[spares[i]]))
end

-- SYMPTOMS. Air leaks run it rough and lose boost, loose fuel lines starve it, a drive that is not tight
-- slips and eats the belt. The engine always cranks.
function B.fault(d)
 local b=roots(d)
 if not b or not b.base then return end
 if b.size==0 then return "The blower manifold is open on top   /   No fire" end
 if b.adapter and b.size~=3 and not b.second then return "The carb plate is half open   /   No fire" end
 if d.service.stage=="vehicle" then return shadetree_performance.clearance(d) end
end
function B.leak(d)
 local b=roots(d)
 if not b or b.size==0 then return 0 end
 local n=loose(d,"size",1,4)*3
 if b.adapter then n=n+loose(d,"adapter",1,4)*3 end
 if b.size~=3 then
  if b.second then n=n+loose(d,"second",1,4)*2 end
 end
 return n
end
-- 1.9.4: the lines to both carbs carry fuel, not air. A loose nut there drips
-- and costs fuel pressure, so the engine leans out when it is asked to work.
-- Share of the pressure that is lost, 0 to 1.
function B.starve(d)
 local b=roots(d)
 if not b or b.size==0 or b.size==3 or not b.second then return 0 end
 return B.spill(d) and 1 or loose(d,"rail",3,4)*.55
end
-- Both lines off their threads, or no lines at all: the pump empties itself over
-- the engine and nothing reaches the carbs. It cranks and does not fire.
function B.spill(d)
 local b=roots(d)
 if not b or b.size==0 or b.size==3 or not b.second then return false end
 return not b.rail or loose(d,"rail",3,4)>=1
end
-- With the engine running a drop falls from each nut that is well loose.
function B.drip(S,q,place)
 local b=roots(S.data)
 if not b or not b.rail or not S.mount or not vitals(S) then return end
 for i=3,4 do
  local n=loose(S.data,"rail",i,i)
  if n>.3 then
   local p=fixed.rail[i]
   local fall=(os.clock()*(.7+n)+i*.37)%1
   place("p5drip194_"..i,S.mount+q*vec3(p[1],p[2],p[3]+rise196(S.data)-.012)-vec3(0,0,.12*fall*fall),q,nil,"p5drip186")
  end
 end
end
-- Vacuum leak steps for assembly.fault, 0 to 5.
function B.rough(d) return min(5,ceil(B.leak(d)-.001)) end
-- Changes the drive numbers of performance.rootPacket.
function B.slack(d,a)
 local b=roots(d)
 a[17]=a[17]*(1+min(.6,B.leak(d)*.11))
 local wobble=loose(d,"crank",1,3)+loose(d,"upper",1,b.size==3 and 1 or 3)+loose(d,"idler",1,2)*.5
 -- The crank pulley runs as true as the balancer and V-belt pulley it is bolted to.
 wobble=wobble+engine186.wobble(d)
 a[22]=max(1,b.tension-min(1.8,wobble*1.6))
 if not b.belt then a[23]=100 end
 return a
end
-- An idler left loose creeps in on its slot while the belt pulls on it.
local creep=setmetatable({},{__mode="k"})
function B.creep(d,rpm)
 local b=roots(d)
 if not b or not driven(b) or b.tension<2 or rpm<600 then return end
 local n=3-stop(d,"idler",3)
 if n<=0 then return end
 creep[b]=(creep[b] or 0)+n
 if creep[b]<60 then return end
 creep[b]=nil
 b.tension=b.tension-1
 return true
end
local rattle=setmetatable({},{__mode="k"})
function B.rattle(d,rpm)
 local b=roots(d)
 if not b or rpm<400 then return end
 local n=(b.scoop and loose(d,"scoop",1,b.size==3 and 1 or 2) or 0)+(b.rail and loose(d,"rail",1,2) or 0)
  +loose(d,"size",1,4)+(b.crank>0 and loose(d,"crank",1,3) or 0)+(b.upper>0 and loose(d,"upper",1,b.size==3 and 1 or 3) or 0)
 if n<=0 then return end
 rattle[b]=(rattle[b] or 0)+1
 if rattle[b]%4==0 and shadetree_systems and shadetree_systems.sound then shadetree_systems.sound("metal",min(.13,.03+.05*n),1.55) end
end

-- SPARE BELTS. Each keeps its own wear. Fitting one swaps places with the belt
-- it replaces, so the old one goes back on the shelf as worn as it came off.
local function items(d) return d.bay1000 and d.bay1000.items end
local function boxed(d,sku)
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if p.sku==sku then return p end end end
end
function B.freeBelt(d,b)
 local gone=d.bay1000 and d.bay1000.issued090 or {}
 for i,k in ipairs(spares) do
  if not b.belts186 or not b.belts186[k] or gone["r6Spare"..i] then return i,k end
 end
end
function B.addBelt(d,b)
 local i,k=B.freeBelt(d,b)
 if not i then return false end
 b.belts186=b.belts186 or {}
 b.belts186[k]=0
 if d.bay1000 and d.bay1000.issued090 then d.bay1000.issued090["r6Spare"..i]=nil end
 return true
end
function B.swapBelt(d,k)
 local b=roots(d)
 local i
 for n,s in ipairs(spares) do if s==k then i=n end end
 b.wear,b.belts186[k]=b.belts186[k],b.wear
 local t,sku=items(d),"r6Spare"..i
 local old=t and t.unit_r6Belt
 if old then t.unit_r6Belt=nil;old.sku120=sku;old.label="Spare Gilmer belt";t["unit_"..sku]=old
 else
  local p=boxed(d,"r6Belt")
  if p then p.sku=sku end
 end
 local gone=d.bay1000 and d.bay1000.issued090
 if gone then gone["r6Belt"],gone[sku]=nil,gone["r6Belt"] end
end
function B.validBelts(b)
 local t=b.belts186
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,v in pairs(t) do
  local known=false
  for _,s in ipairs(spares) do if s==k then known=true end end
  if not known or type(v)~="number" or not (v>=0 and v<=100) then return false end
 end
 return true
end

-- THE MANIFOLD. performance.roots.base follows the intake seat.
function B.sync(d)
 local c,p=d.catalog900,d.performance
 local on=c and c.intake==B.intake and d.loc and d.loc.dual==0 or false
 local b=roots(d)
 if on and not b and shadetree_performance then
  p=p or shadetree_performance.new()
  p.roots=shadetree_performance.newRoots();d.performance=p;b=p.roots
 end
 -- A kit fitted before 1.8.6 stands on a manifold that is not an intake yet.
 -- Only migrate() may change that, once the old intake has a place.
 if b and b.base and not on and (b.size>0 or d.loc and d.loc.dual==0) then return b end
 if b and b.base~=on then
  b.base=on
  p.rev=p.rev%1000000000+1
  if shadetree_performance and shadetree_performance.clearReadings then shadetree_performance.clearReadings(d) end
 end
 return b
end
local function record(d)
 local c=d.catalog900 or shadetree_catalog900.new()
 c.owned["i"..B.intake]=true
 c.issued090=c.issued090 or {}
 c.issued090["i"..B.intake]=true
 d.catalog900=c
 return c
end
local function manifold(d)
 local v=shadetree_bay1000.item120("inlet900"..B.intake,B.name)
 v.key="dual"
 v.info={variant=B.intake,paid090="i"..B.intake}
 return v
end
B.item=manifold
local function store(d,v)
 local b=shadetree_bay1000.bag120(d)
 if shadetree_bay1000.recover120(b,v) then b.items[shadetree_bay1000.key170(b)]=v;return true end
 if shadetree_delivery170 then shadetree_delivery170.ship(d,v);return true end
end
-- Saves from before 1.8.6 had the manifold on top of the 4V intake. It takes
-- that intake's place, once, and the intake it was standing on goes on the shelf.
function B.migrate(d,S)
 local b=roots(d)
 if not d.bay1000 or not shadetree_catalog900 then return end
 if b and b.spare and B.addBelt(d,b) then b.spare=false end
 local t=items(d)
 local old=t.unit_r6Base
 local c=d.catalog900
 if b and b.base and d.loc.dual==0 and not (c and c.intake==B.intake) then
  local n=c and c.intake or 1
  local v=shadetree_bay1000.item120(n>1 and "inlet900"..n or "dual",n>1 and shadetree_catalog900.intakes[n] and shadetree_catalog900.intakes[n][1] or "Shop 4V dual plane")
  v.key="dual"
  v.info={variant=n,paid090=n>1 and "i"..n or nil}
  if store(d,v) then
   for _,o in pairs(t) do if o.source=="dual" then o.source=nil end end
   if d.bay1000.equipped then d.bay1000.equipped.dual=nil end
   c=record(d)
   c.intake,c.stageIntake=B.intake,B.intake
  end
  if old then t.unit_r6Base=nil;old=nil end
 elseif old then
  -- Loose on the shelf or in the hand: the same lump, now an intake.
  local v=manifold(d)
  for _,k in ipairs({"x","y","z","yaw","rx","ry","rz","sleep","lay100","across240","trunk170","haul390","chest095"}) do v[k]=old[k] end
  local id=shadetree_bay1000.key170(d.bay1000)
  t.unit_r6Base=nil;t[id]=v
  if S and S.grip10=="unit_r6Base" then S.grip10=id end
  record(d)
 end
 local p=boxed(d,"r6Base")
 if p then
  local v=manifold(d)
  p.sku,p.item,p.model,p.label=nil,v,v.model,v.label
  record(d)
 end
 B.sync(d)
end
-- A kit that was just paid for ships its manifold with the rest.
function B.ship(d,batch)
 local b,c=roots(d),d.catalog900
 if not kit(b) or not d.bay1000 or not shadetree_catalog900 or b.base or c and c.owned["i"..B.intake] then return true end
 if d.bay1000.issued090 and d.bay1000.issued090.r6Base then return true end
 local v=manifold(d)
 if batch then table.insert(batch.pieces,1,{item=v,label=v.label,model=v.model});batch.title="Roots blower kit"
 elseif not store(d,v) then return false end
 record(d)
 return true
end
-- Buying a second kit after the first manifold left the garage.
function B.again(d)
 local c=d.catalog900
 if not c or not c.owned["i"..B.intake] or c.intake==B.intake or not d.bay1000 then return end
 local function mine(o) return o and o.key=="dual" and o.info and o.info.variant==B.intake end
 for _,o in pairs(d.bay1000.items) do if mine(o) then return end end
 for _,o in ipairs(d.delivery170 and d.delivery170.orders or {}) do for _,p in ipairs(o.pieces) do if mine(p.item) then return end end end
 c.owned["i"..B.intake]=nil
 if c.issued090 then c.issued090["i"..B.intake]=nil end
end
return B
