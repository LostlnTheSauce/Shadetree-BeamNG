"""Geometry selection on the two banks and dynamic cap-to-boot spans."""
from pathlib import Path
exec(Path('tests/finish400.py').read_text().split('local A,F,P')[0].rsplit('lua.execute',1)[0])
for mod in ['spark','installed']:
 lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text())
lua.execute("""
-- The surgery mock uses mathematical positive Y. Beam's quat * vec
-- applies the inverse rotation, as implemented in common/mathlib.lua.
local qmt=getmetatable(quatFromEuler(0,0,0))
local original=qmt.__mul
qmt.__mul=function(a,b)
 if b.angle then return original(a,b) end
 return original(quatFromEuler(0,-a.angle,0),b)
end
local d=shadetree_assembly.new()
local z=vec3(0,0,0)
local s={data=d,mount=z,centre=z,bench=z,pos={},objects={},rot=quatFromEuler(0,0,0)}
local I=shadetree_installed
local f=shadetree_finish.ensure(d)
for style=1,4 do
 f.style=style
 for color=1,6 do
  f.cover=color
  local left=I.model(s,"svc_cover1","cover")
  local right=I.model(s,"svc_cover2","cover")
  assert(left==right,"bank 1 already rotates the badge with its cover")
  for _,key in ipairs({left,right}) do
   local file=assert(io.open("mod/art/shapes/shadetree_grant/stg_"..key..".dae","rb"));file:close()
  end
 end
end
d.aux={fitted={pump=2}}
assert(I.model(s,"pump","pump")=="pumpSport807")
d.aux.fitted.pump=1;assert(I.model(s,"pump","pump")=="pump")
shadetree_maintenance={}
scenetree={findObjectById=function()return {setScale=function(self,v) assert(v.y>0 and v.y<1) end} end}
local poses={}
local function spawn(k,m)s.objects[k]=k end
local function move(k,p,q)poses[k]=p end
for i=1,8 do d.spark.wires[i]=i end
for _,r in ipairs({1,2,0,3}) do
 d.spark.wires[1]=r
 shadetree_spark.position(s,spawn,move,s.rot)
 for i=1,8 do
  local id="wire"..i
  local n=d.spark.wires[i]
  for j=1,10 do assert((poses[id.."arc"..j].z < -10)==(n==0)) end
  if n~=0 then
   local plug=poses["plug"..n]
   local boot=poses[id]
   assert(math.abs((boot-plug):length()-.047)<.0001)
   local tip=boot+(boot-plug):normalized()*.032
   assert((poses[id.."d"]-tip):length()<.016)
   assert((math.abs(boot.x)-.231-(boot.z+.148))/math.sqrt(2)>.086,"boot intersects cover")
   assert((s.sparkTargets[id]-tip):length()<.001)
  end
 end
end
print("PASS 48 cover selections, pump variants, all ignition leads, stow and reroute")
""")
