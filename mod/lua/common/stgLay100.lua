-- How a part lies once it is out of your hands. Tall, thin things do not
-- stand on edge: panels tip over and lie painted side up, or lean when there
-- is a wall behind them. Small engine parts lie on their side.
local M={}
local pi,abs,sin,cos,max,min=math.pi,math.abs,math.sin,math.cos,math.max,math.min

-- Small parts ----------------------------------------------------------------
-- lay100 "w" swaps width and height, "l" swaps length and height. Both undo
-- exactly, so a part in the hand is always the way it was picked up.
local function plain(o,model)
 if o.lay100 or o.across240 or o.haul390 or o.press080 or o.service080 or o.dock130 or o.chest095 or o.box170 or o.wheel2302
  or o.at060 or o.bundle or o.ticketPart080 or o.trim090 or o.tire090 or o.cb065 then return false end
 if type(o.cargo)=="table" then return false end
 if type(o.drive240)=="string" and (o.coreSku090 or o.drive240):match("^gearbox") then return false end
 -- Cans, jugs and bottles stand on their base.
 return not (model:match("^spray") or model:match("Jug") or model:match("ATF") or model:match("[bB]ottle"))
end
function M.recline(o,g)
 if type(o)~="table" or type(o.model)~="string" or not g or not plain(o,o.model) then return false end
 local thin=min(g.w,g.l)
 -- The part has to be tall in its record too, or it was already laid some other way.
 if g.h<2.5*thin or g.h<.05 or abs(o.h-max(.012,g.h))>.02 then return false end
 if g.w<=g.l then o.lay100="w";o.w,o.h=o.h,o.w else o.lay100="l";o.l,o.h=o.h,o.l end
 return true
end
function M.upright(o)
 if type(o)~="table" or not o.lay100 then return false end
 if o.lay100=="w" then o.w,o.h=o.h,o.w else o.l,o.h=o.h,o.l end
 o.lay100=nil
 return true
end
function M.turn(o)
 if o.lay100=="w" then return quatFromEuler(0,-pi*.5,0) end
 if o.lay100=="l" then return quatFromEuler(pi*.5,0,0) end
end

-- Body panels ----------------------------------------------------------------
-- axis: the panel turns about its own Y or X. out: the painted side.
local faces={}
for _,s in ipairs({-1,1}) do
 local k=s<0 and "L" or "R"
 for _,n in ipairs({"door_","doorpanel_","doorglass_","quarterglass_","fender_"}) do
  faces[n..k]={axis="y",out={s,0,0},lean=n=="door_" or n=="fender_"}
 end
end
faces.grille={axis="x",out={0,1,0}}
faces.steer={axis="x",out={0,-1,0}}
faces.licenseplate_F={axis="x",out={0,1,0}}
faces.licenseplate_R={axis="x",out={0,-1,0}}
faces.hood={axis="y",out={0,0,1},lean=true,flat=true}
faces.trunk={axis="y",out={0,0,1},lean=true,flat=true}
M.faces=faces
function M.spin(axis,a) return axis=="x" and quatFromEuler(a,0,0) or quatFromEuler(0,a,0) end
-- Width, length and height of the box a turned panel fills.
function M.extent(face,a,w,l,h)
 local s,c=abs(sin(a)),abs(cos(a))
 if face.axis=="x" then return w,l*c+h*s,h*c+l*s end
 return w*c+h*s,l,h*c+w*s
end
-- Pick the turn whose painted side ends up along the wanted direction.
-- Tried both ways instead of relying on a sign convention.
function M.angle(face,a,q,want)
 local o=vec3(face.out[1],face.out[2],face.out[3])
 local u=(M.spin(face.axis,a)*q)*o
 local v=(M.spin(face.axis,-a)*q)*o
 return u:dot(want)>=v:dot(want) and a or -a
end
-- Panel centre part way through tipping. It pivots on its lower edge, and
-- ends centred over the saved spot.
function M.centre(face,a,rest,q,w,l,h)
 local t=face.axis=="x" and l or w
 local up=(M.spin(face.axis,rest)*q)*vec3(0,0,1)
 local n=math.sqrt(up.x*up.x+up.y*up.y)
 local s,c=sin(abs(a)),cos(a)
 local z=(h*c+t*s)*.5
 if n<.0001 then return vec3(0,0,z) end
 local S0,C0=sin(abs(rest)),cos(rest)
 local d=((h*s-t*c)-(h*S0-t*C0))*.5/n
 return vec3(up.x*d,up.y*d,z)
end
-- Falling over: slow to start, quick to land, one small rebound.
local tips=setmetatable({},{__mode="k"})
function M.tip(key,rest) if abs(rest)>.02 then tips[key]={a=.09,v=.35,rest=rest} end end
function M.tipping(key) return tips[key]~=nil end
function M.now(key,rest)
 local t=tips[key]
 if not t then return rest end
 return rest<0 and -t.a or t.a
end
-- Returns the keys whose panel just hit the ground or the wall.
function M.step(dt)
 local out={}
 dt=min(dt or 0,.1)
 for k,t in pairs(tips) do
  local goal=abs(t.rest)
  t.v=t.v+13*max(.12,sin(max(t.a,.12)))*dt
  t.a=t.a+t.v*dt
  if t.a>=goal then
   t.a=goal
   if not t.hit then t.hit=true;out[#out+1]=k end
   if t.v>.9 then t.v=-t.v*.16 else tips[k]=nil end
  end
 end
 return out
end
-- A flat, wide enough wall close to the spot. wall(x,y,z,dx,dy) is the clear
-- distance in garage coordinates.
function M.wall(wall,x,y,along,height)
 local best
 for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
  local a=wall(x,y,.30,d[1],d[2])
  if a and a>.02 and a<.62 and (not best or a<best[3]) then
   -- A rail or shelf edge may stand a little proud. Lean on the nearest thing.
   local ok,front=true,a
   for _,s in ipairs({-.38,.38}) do for _,z in ipairs({.30,height*.98}) do
    local b=wall(x+d[2]*along*s,y+d[1]*along*s,z,d[1],d[2])
    if not b or abs(b-a)>.16 then ok=false else front=min(front,b) end
   end end
   if ok then best={d[1],d[2],front} end
  end
 end
 return best
end
return M
