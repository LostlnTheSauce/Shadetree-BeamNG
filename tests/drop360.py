"""Alt X releases carry walking motion, gravity, contact cues and recover on reload."""
from pathlib import Path
fixture360=Path('tests/wheel360.py').read_text(encoding='utf8')
marker='vm.execute("""\nlocal B,U,D='
exec(fixture360[:fixture360.index(marker)])
vm.execute(fixture360.split('vm.execute("""\n',1)[1].split('local p\nfor _,v in ipairs(U.items)')[0]+"""
local L=shadetree_loose1000
local impacts={}
shadetree_delivery170.update=function() end
shadetree_delivery170.draw=function() end
shadetree_direct1000.update=function() end
shadetree_foley805={event=function(_,cue)impacts[#impacts+1]=cue end}
gameplay_walk={isWalking=function()return true end}
be={getPlayerVehicle=function(_,i)return {getVelocity=function()return rot*vec3(.21,0,0)end}end}
local function release(model,k,cue)
 local v=B.item120(model,model)
 v.x,v.y,v.z=-2.2,-2.2,0
 if k=="cell" then v.sku120=model;v.charge=62
 elseif k=="gearbox" then v.across240=true;v.drive240="gearbox1";v.w,v.h=v.h,v.w
 else v.key=k;v.info={owned={serial=10,condition=97}} end
 items.part=v
 assert(B.carry340(S,"part"))
 point(-2.8,-1.15,1.55,0,1,-.13)
 local ok,msg=B.act(S,"drop",0,function()end)
 assert(ok and not S.grip10,tostring(msg))
 local before=v.y
 assert(v.vx>.09 and v.vy>.08 and not v.sleep)
 local rock,up=0,0
 local saved
 for tick=1,180 do
  B.step(S,1/60)
  rock=math.max(rock,math.abs(L.pitch360(v) or 0))
  up=math.max(up,v.vz)
  if tick==12 then saved=reload_save(d).bay1000.items end
 end
 assert(impacts[#impacts]==cue,tostring(impacts[#impacts]))
 assert(v.sleep and not L.pitch360(v) and v.z==0 and v.y>before and v.y-before<.55)
 assert(rock>0 and up>0)
 assert(v==items.part and v.rx==v.x and v.ry==v.y and v.rz==0)
 assert(k~="cell" or v.charge==62)
 assert(k~="carb" or v.info.owned.condition==97)
 for n=1,150 do L.step(saved,B.supports340(S),1/60) end
 assert(saved.part.z==0 and saved.part.sleep and L.valid(saved.part))
 d.bay1000.items=saved
 point(saved.part.x,saved.part.y,1.30,0,0,-1)
 assert(B.act(S,"use",0,function()end) and S.grip10=="part")
 d.bay1000.items=items;S.grip10=nil;items.part=nil
 return rock,up,v.y-before
end
local c1,c2,c3=release("carb","carb","alloy")
local b1,b2,b3=release("m4battery1","cell","floor")
local g1,g2,g3=release("u5gearbox1","gearbox","casting")
assert(c1>b1 and b1>g1 and c2>b2 and b2>g2 and c3>b3 and b3>g3)
local o=B.item120("u5gearbox1","gearbox")
o.drive240="gearbox1"
L.release360(o,1,0,1,0)
assert(L.place({gear=o},{},'gear',1.5,1.5,0,0))
assert(o.sleep and not L.pitch360(o) and o.x==1.5 and o.y==1.5 and o.vx==0)
""")
print("PASS gravity, walking carry, bounce, weight response, distinct cues, airborne save/recovery and exact placement")

