"""0.38 engine motion. Healthy idle stays calm. A dead cylinder lurches and pops on
its own firing slot, a lumpy cam scatters without popping, blips rock and settle on
the mounts, belt and loose lid follow the same events, and stop, stand, truck,
transfer and foreign packets leave the rest pose untouched. Run from the repo root."""
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(r"""
local mt={}
mt.__index={length=function(a)return math.sqrt(a.x*a.x+a.y*a.y+a.z*a.z)end}
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},mt)end
mt.__add=function(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
mt.__sub=function(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
local qt={__mul=function(a,b)return b end}
function quatFromEuler(x,y,z)return setmetatable({x=x,y=y,z=z},qt)end
played={}
Engine={Audio={playOnce=function(_,file,o)played[#played+1]={file=file,volume=o.volume}end}}
camera=vec3(0,2,1)
core_camera={getPosition=function()return camera end}
""")
vm.execute(r"""
local m=dofile("mod/lua/ge/extensions/shadetree/motion806.lua")
local beat=dofile("mod/lua/common/stgBeat380.lua")
local phase=dofile("mod/lua/ge/extensions/shadetree/phase260.lua")
local function build()
 local d={service={stage="vehicle"},serial=7,top={belt=true,balancer=true,exhaust={true,true}},bottom={angle=0},
  aux={fitted={fan=1,pulley=1,alt=1},belt230=true},links={},loc={lid=0,nut=0},wing=3,health={damage={}}}
 for i=1,80 do d.health.damage[i]=0 end
 return d
end
local base=vec3(0,0,0)
local Q=quatFromEuler(0,0,0)
local function engine(d) return {data=d,centre=true,mount=base,objects={},bench=base} end
-- Vitals at 8 Hz, frames at 60 Hz, mount reset each frame as workshop.position does.
local function run(S,seconds,rpm,throttle,each,id)
 local live,wait=nil,0
 for i=1,math.floor(seconds*60+.5) do
  local t=i/60
  wait=wait-1/60
  if wait<=1e-9 then
   wait=wait+.125
   live={id=id or S.data.serial,rpm=type(rpm)=="function" and rpm(t) or rpm,
    throttle806=type(throttle)=="function" and throttle(t) or throttle or 0,charge=100}
  end
  S.mount=base
  local r=m.step(S,Q,1/60,live)
  assert(S.rest806==nil or S.rest806.mount==base and S.rest806.q==Q,"rest frame moved")
  if S.angle806 then
   local x=((S.data.bottom.angle+S.run806.crank)-S.angle806)%720
   assert(x<1e-6 or x>720-1e-6,"rotor and firing slots disagree")
  end
  if each then each(t,S.run806,r,S) end
 end
end
local function span(S,seconds,rpm,throttle)
 local lo,hi=1,-1
 run(S,seconds,rpm,throttle,function(t,h) lo=math.min(lo,h.roll);hi=math.max(hi,h.roll) end)
 return hi-lo,lo,hi
end

-- Firing slots match the distributor.
for i,c in ipairs(phase.profile.order) do assert(beat.order[i]==c) end
assert(beat.tdc==phase.profile.tdc and beat.fire(1)==675 and beat.fire(5)==45 and beat.fire(8)==585)

-- A misfire shakes without leaning. A healthy engine has no deficit at all.
local one={strength={1,1,.14,1,1,1,1,1},spread={0,0,0,0,0,0,0,0}}
local sum,N=0,0
for T=0,720*4-.25,.25 do sum=sum+beat.deficit(one,T);N=N+1 end
assert(math.abs(sum/N)<2e-3,"misfire leans the block "..sum/N)
local even={strength={1,1,1,1,1,1,1,1},spread={0,0,0,0,0,0,0,0}}
for T=0,720,5 do assert(beat.deficit(even,T)==0) end

-- Per-cylinder sources come from the build: damage, phase260 and bank vacuum.
local d=build();d.health.damage[59]=100
local c=beat.cylinders(d,0,0)
assert(math.abs(c.strength[3]-.14)<1e-9 and c.strength[2]==1 and c.dead==1)
d=build();d.spark={wires={1,2,3,4,5,6,7,8},plugs={true,true,true,true,true,true,true,true}}
shadetree_phase260={state=function()return {miss={[6]=true},pressure={.87,.87*.68,.87,.87,.87,.87,.87,.87}}end}
c=beat.cylinders(d,0,0)
assert(c.strength[6]==0 and math.abs(c.strength[2]-.68)<1e-9 and c.strength[1]==1 and c.dead==1,"cam tooth must not read as uneven")
shadetree_phase260=nil
shadetree_consequences1000={vacuum=function()return .5,0 end}
c=beat.cylinders(build(),1,0)
assert(math.abs(c.spread[1]-.7)<1e-9 and math.abs(c.spread[5]-.3)<1e-9 and c.dead==0)
shadetree_consequences1000=nil
d=build();d.wing=1
local l=beat.loose(d);assert(math.abs(l.lid-2/3)<1e-9 and math.abs(l.gap-.004)<1e-12)
d.loc.nut=-1;assert(beat.loose(d).lid==0)

-- Healthy idle settles to a steady lean and stays quiet.
played={}
local S=engine(build())
run(S,3,700,0)
local calm,lo=span(S,1.5,700)
assert(calm<2e-4 and math.abs(lo-.0032)<2e-4,"healthy idle moves "..calm.." at "..lo)
assert(not S.run806.heard380.miss and not S.run806.heard380.lid and #played==0)

-- Dead #3: a lurch and a pop once per cycle, at #3's power stroke.
played={}
d=build();d.health.damage[59]=100;d.wing=1
S=engine(d)
run(S,3,700,0)
local seen=S.run806.heard380.miss or 0
local pops,lo,hi,flutter,lift=0,1,-1,0,0
run(S,1.5,700,0,function(t,h,r,S)
 lo=math.min(lo,h.roll);hi=math.max(hi,h.roll)
 flutter=math.max(flutter,math.abs(h.belt380));lift=math.max(lift,h.lift380)
 if (h.heard380.miss or 0)>seen then
  seen=h.heard380.miss;pops=pops+1
  assert((S.angle806-beat.fire(3)-8)%720<80,"pop off its slot at "..S.angle806)
 end
 if h.lift380>0 then
  local p=m.rattle(S,"lid",vec3(1,2,3),Q)
  assert(math.abs(p.z-3-h.lift380)<1e-12 and m.rattle(S,"nut",base,Q)==base)
 end
end)
local dead=hi-lo
assert(dead>.003,"dead cylinder barely moves "..dead)
assert(pops>=7 and pops<=10,"pops "..pops)
local skips=0
for _,s in ipairs(played) do
 assert(s.volume<=.27)
 if s.file=="/art/shapes/shadetree_grant/stg_skip.wav" then skips=skips+1 end
end
assert(skips>0,"no audible pop")
assert(m.voiced380(S) and m.voiced380(),"other cues cannot see the pop")
assert(flutter>0 and flutter<=.0045+1e-12,"belt "..flutter)
local p,r=m.belt(S,Q)
assert(lift>0 and lift<=.004+1e-12 and (S.run806.heard380.lid or 0)>0,"lid "..lift)
assert(not S.run806.heard380.header,"misfire should not reach the header")
local spawned,moved={},{}
m.details(S,function(k)spawned[k]=true;S.objects[k]=1 end,function(k,p)moved[k]=p end,Q)
assert(spawned.stamp806 and moved.stamp806.y==.434 and moved.rotor806)

-- Same engine, no alternator belt: nothing flutters and the belt frame is the engine frame.
d=build();d.health.damage[59]=100;d.aux.belt230=false
S=engine(d)
run(S,2,700,0,function(t,h) assert(h.belt380==0) end)
p,r=m.belt(S,Q);assert(p==S.mount and r==Q)

-- Out of earshot the pop still happens, silently.
played={};camera=vec3(0,100,0)
S=engine((function()local d=build();d.health.damage[59]=100;return d end)())
run(S,2,700,0)
assert((S.run806.heard380.miss or 0)>0 and #played==0)
camera=vec3(0,2,1)

-- A lumpy cam scatters, never pops, and stays smaller than a dead hole.
shadetree_pulse806={profile=function()return {lope=.8}end}
S=engine(build())
run(S,3,700,0)
local lumpy=span(S,1.5,700)
assert(lumpy>calm and lumpy<dead and not S.run806.heard380.miss,"lope "..lumpy)
shadetree_pulse806=nil

-- Once a healthy idle settles, a loose lid sits still. The catch may rattle it.
d=build();d.wing=1;S=engine(d)
run(S,2,700,0)
local heard=S.run806.heard380.lid or 0
run(S,1.5,700,0,function(t,h) assert(h.lift380==0,"lid hops on a smooth idle") end)
assert((S.run806.heard380.lid or 0)==heard)

-- A blip leans on the mounts, overshoots back on the fall, and settles.
local function rpm(t)
 if t<1 then return 700 elseif t<1.4 then return 700+2300*(t-1)/.4
 elseif t<2 then return 3000-2300*(t-1.4)/.6 end
 return 700
end
local function thr(t) return t>=1 and t<1.35 and 1 or 0 end
for _,open in ipairs({false,true}) do
 d=build();if open then d.top.exhaust={false,false} end
 S=engine(d)
 local peak,back,worst=-1,1,0
 run(S,4,rpm,thr,function(t,h)
  worst=math.max(worst,math.abs(h.roll))
  if t>=1 and t<1.6 then peak=math.max(peak,h.roll) end
  if t>=1.4 and t<2.3 then back=math.min(back,h.roll) end
 end)
 assert(peak>.015 and back<.0012 and worst<=.035+1e-12,"blip "..peak.." "..back.." "..worst)
 local _,lo=span(S,1,700)
 assert(math.abs(lo-.0032)<3e-4,"blip did not settle "..lo)
 if open then assert(not S.run806.heard380.header) else assert((S.run806.heard380.header or 0)>=1) end
end

-- Driving at 3000 rpm under load: steady lean, the half order is past the mounts.
d=build();d.health.damage[59]=100
S=engine(d)
run(S,3,3000,.6)
local cruise,lo=span(S,1.5,3000,.6)
assert(cruise<3e-4 and math.abs(lo-.0134)<5e-4 and not S.run806.heard380.miss,"drive "..cruise.." "..lo)

-- Stop: a shutdown rock, then exactly the rest pose.
S=engine(build())
run(S,2,700,0)
local dip,same=1
run(S,2,0,0,function(t,h,r) if t<.5 then dip=math.min(dip,h.roll) end;same=r==Q end)
assert(dip<0 and same and S.run806.roll==0 and S.run806.rpm==0 and S.angle806==nil,"stop")

-- Packets for another engine never move this one.
S=engine(build())
run(S,2,700,0,function(t,h,r) assert(r==Q and h.roll==0 and h.rpm==0) end,8)

-- Stand, truck and transfer drop motion at once.
for _,k in ipairs({"stand","truck","transfer"}) do
 S=engine(build());run(S,1,700,0)
 if k=="stand" then S.data.service.stage="stand" elseif k=="truck" then S.truck700=true else S.transfer={} end
 local r=m.step(S,Q,1/60,{id=7,rpm=700})
 assert(r==Q and S.run806==nil and S.rest806==nil and S.angle806==nil,k)
end
""")
print("PASS firing slots, calm idle, timed misfire lurch and pop, lope scatter, blip rock, belt, lid, drive, stop, isolation")
