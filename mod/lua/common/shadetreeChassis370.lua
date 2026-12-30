-- Same response model for Bay 2 and a supported project wheel. Values are
-- game calibration. Separate observations so a single click never names a fix.
local D={}
local function scale(w,lo) return math.min(1,math.max(0,(w-lo)/(100-lo))) end
function D.sample(kind,w)
 local b,f,s=scale(w.bearing,46),scale(w.drag,50),scale(w.damper,43)
 local m={kind=kind}
 if kind=="play" or kind=="lift" then
  -- A helper holds the front brakes during the scroll test. Isolates bearing
  -- clearance while play in the steering linkage or arms remains.
  local slack=kind=="play" and scale(w.tie or 0,43) or scale(w.arm or 0,43)
  m.value=.05+1.35*b*(w.braked and .07 or 1)+1.68*slack
  b=math.max(slack,b*(w.braked and .07 or 1))
  m.text=string.format("%.2f mm at rim   /   %s",m.value,b>.46 and "Double knock" or "Quiet")
  m.sound=b>.46 and "metal" or "hose"
  if w.braked then m.text="Brake held   /   "..m.text end
  m.period=.82
 elseif kind=="damp" then
  m.value=math.floor(1+3.9*s)
  m.text=m.value.." rebound"..(m.value>1 and "s" or "").."   /   "..(w.damper>=65 and "Oil trail below seal" or w.damper>=25 and "Dust ring at seal" or "Dry tube")
  if (w.spring or 0)>60 then m.text=m.text.."   /   Low corner";m.low096=true end
  m.period=m.value*.39
  m.sound="hose"
 else
  local bind=scale(w.hydraulic or 0,50)
  f=math.max(bind,f*.65)
  m.value=math.max(.12,2.8-1.86*b-2.52*f)
  -- A hand spin can reveal contact, not lining thickness. That takes
  -- a separate gauge against the exposed friction edge.
  local thin=(w.pad or 0)>=65
  m.feel=f>.44 and "Steady scrape" or b>.43 and "Low rumble" or thin and "Light rasp" or "Quiet"
  m.text=string.format("%.1f turns   /   %s",m.value,m.feel)
  m.sound=f>.44 and "squeal" or b>.43 and "metal" or thin and "squeal" or "hose"
  m.period=.38+m.value*.66
 end
 return m
end
function D.start(S,i,m,customer)
 -- Keep the valve and five-lug pattern where a hand spin stopped until
 -- the wheel is removed. The workshop camera can revisit either side.
 if not customer and S.under then
  S.under.rest370=S.under.rest370 or {}
  m.start=S.under.rest370[i] or 0
 end
 m.index=i;m.age=0;m.customer=customer
 m.ticket1500=customer and S.job and S.job.ticket or nil
 S.test370=m
 if shadetree_systems and shadetree_systems.sound then shadetree_systems.sound(m.sound,m.sound=="squeal" and .1 or .19,.77) end
end
function D.step(S,dt)
 local m=S and S.test370
 if not m then return end
 local last=m.age
 m.age=m.age+math.min(.1,dt)
 if last<.28 and m.age>=.28 and (m.kind=="play" or m.kind=="lift") and m.sound=="metal" and shadetree_systems and shadetree_systems.sound then
  shadetree_systems.sound("metal",.16,.74)
 end
 if not m.customer and m.kind=="roll" and S.under and S.under.rest370 then
  S.under.rest370[m.index]=(m.start+D.rotation(m))%(math.pi*2)
 end
 if m.age>m.period+1.15 then S.test370=nil end
end
function D.rotation(m)
 local t=math.min(1,m.age/m.period)
 if m.kind=="play" or m.kind=="lift" then return 0,m.value*.035*math.sin(6*math.pi*t)
 elseif m.kind=="damp" then return 0,0 end
 return math.pi*2*m.value*(2-t)*t,0
end
-- Bay 2 normally uses native flexbodies. Only borrow the workshop wheel
-- while a comparison is moving, never after changing tickets or opening
-- the corner. Leave the actual vehicle and the rest of its axle alone.
function D.comparison1500(S,i,c)
 local m,j=S.test370,S.job
 if not (j and j.physical090 and j.axle370 and m and m.customer and m.index==i
  and m.ticket1500==j.ticket and m.age<m.period) then return end
 if c and (c.wheelOff or c.turn and c.turn.lug and c.turn.lug~="33333") then return end
 return m
end
function D.travel1500(m)
 if m.kind~="damp" then return 0 end
 local t=math.min(1,m.age/m.period)
 return .049*(1-t)*math.sin(2*math.pi*m.value*t)
end
-- Temporary travel indicator at the rim. Same sweep and scale on both
-- corners. Let the player compare readings without pass/fail colors.
function D.draw(S,hub,R,valve)
 local m=S.test370
 if not (m and hub and debugDrawer and debugDrawer.drawLine) then return end
 local t=math.min(1,m.age/m.period)
 local center=hub+R*vec3(m.index%2==1 and -.164 or .164,0,0)
 local function at(y,z) return center+R*vec3(0,y,z) end
 local light=ColorF(1,.86,.55,1)
 local tick=ColorF(.8,.92,.88,1)
 local function line(y,z,u,v,c) debugDrawer:drawLine(at(y,z),at(u,v),c) end
 if m.kind=="roll" then
  for i=0,11 do
   local angle=math.pi*i/6
   local y,z=math.sin(angle),math.cos(angle)
   line(.206*y,.206*z,.227*y,.227*z,tick)
  end
  local a=D.rotation(m)
  local y,z=math.sin(a),math.cos(a)
  if valve and R.inversed then
   local p=R:inversed()*(valve-hub)
   local radius=math.sqrt(p.y*p.y+p.z*p.z)
   if radius>.01 then y,z=p.y/radius,p.z/radius end
  end
  line(0,0,y*.22,z*.22,light)
 else
  local wide=m.kind=="play"
  for i=-4,4 do
   local a=i*.046
   if wide then line(a,-.01,a,.01,tick) else line(-.01,a,.01,a,tick) end
  end
  local z=(wide or m.kind=="lift") and m.value*.12*math.sin(t*6*math.pi) or .18*(1-t)*math.sin(t*2*m.value*math.pi)
  if wide then line(z,-.053,z,.053,light) else line(-.053,z,.053,z,light) end
 end
end
-- Customer cars now share the movable jack and stands. Never start a
-- second lift controller or place decorative equipment under Bay 2.
function D.release(S)
 if S.test370 and S.test370.customer then S.test370=nil end
end
return D
