"""All 79 engine damage indices, independent combinations, loose projection and wear cleanup."""
from pathlib import Path
exec(Path('tests/visual510.py').read_text().split('\nvm.execute("""')[0])
vm.execute("""
local V=require("stgWear510")
local T=require("stgTop513")
local K=require("stgBottom513")
local d=shadetree_assembly.new()
shadetree_bay1000.prepare(d)
local a=shadetree_health.new(d).damage
local function view(i)
 local n=(i-1)%8+1
 if i<=16 then return V.piston(d,n)
 elseif i<=24 then return V.bore(d,n)
 elseif i<=32 then return V.cap(d,n)
 elseif i<=48 then return V.valve(d,n*2-(i<=40 and 1 or 0),"valve")
 elseif i<=56 then return T.spring(d,n*2)
 elseif i<=64 then return shadetree_health.plug512(d,n)
 elseif i<=72 then return V.worn("lifter",V.lifter(d,n*2))
 elseif i==73 then return T.cam(d,1)
 elseif i==74 then return T.chain(d)
 elseif i==75 then return K.saddle(d)
 elseif i==76 then return K.crank(d,"")
 elseif i==77 then return K.pump(d)
 else return V.gasket(d,i-77) end
end
local good={}
for i=1,79 do a[i]=0 end
for i=1,79 do good[i]=view(i) end
for i=1,79 do
 a[i]=93
 assert(view(i)~=good[i],"invisible "..i)
 if i<=72 then
  local nexti=i%8==0 and i-1 or i+1
  assert(view(nexti)==good[nexti],"leaked to neighbour "..i)
 end
 a[i]=0
 assert(view(i)==good[i],"stale "..i)
end
local S={data=d,objects={}}
local names={}
local function show(k,m)names[k]=m end
for i=1,8 do
 for _,v in ipairs({{0,0,"piston"},{44,0,"pistonRings513"},{0,45,"pistonScuffed513"},{80,84,"piston_c3"},{0,84,"pistonScuffed513"},{80,100,"piston_c4"},{80,85,"pistonCrackedRings513"},{0,85,"pistonWorn510"}}) do
  a[i],a[8+i]=v[1],v[2]
  assert(view(i)==v[3])
  local cargo={k="piston",sku=7,rod=5,wear={{key="piston7",v={v[1],v[2]}},{key="rod5",v={98}}}}
  a[i],a[8+i]=0,0
  assert(V.loose(S,1,{cargo=cargo},vec3(),quatFromEuler(0,0,0),{},show))
  assert(names.part1==v[3] and names.bearing1=="bearingPairWorn510")
  assert(V.visual(names.part1))
 end
end
print("PASS 79/79 engine damage slots, adjacent isolation and reset, all 64 installed/loose piston states")
""")
