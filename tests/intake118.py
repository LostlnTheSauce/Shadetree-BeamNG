"""E on the intake lifts it with the carb still bolted on. The carb alone is still its own part."""
from pathlib import Path
src=Path('tests/bay1000.py').read_text(encoding='utf8')
exec(src[:src.rindex('vm.execute("""')])
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
shadetree_installed={model=function(s,k,m) return m end}
shadetree_spark={sound=function()end}
shadetree_service={clearFender180=function() return true end,clearIntake180=function() return true end}
shadetree_tune={valid=function()return true end,new=function() return {primary=68} end}
local M=vec3(0,1,1)
local function rig(top)
 local d=A.new()
 if not top then
  d.wing=0;d.loc.nut=6;d.loc.lid=5;d.loc.filter=4;d.loc.base=3
 end
 assert(A.valid(d))
 B.prepare(d)
 local s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=M,rot=Q,
  pos={iron=M+vec3(0,0,-.108),carb=M,base=M+vec3(0,0,.12)}}
 return s,d
end
local part="carb"
local function aim() return "lift",part,M end
local function at(p,from) eye=from or p+vec3(-.8,-.5,.8);f=(p-eye):normalized() end
local flank=M+vec3(-.12,-.1,-.05)
local function use(s) return B.act(s,"use",0,aim) end
local s,d=rig()
at(flank)
local on,why=B.intake118(s,eye,f,aim)
assert(on and why=="8 intake bolts still tight",tostring(why))
local ok,msg=use(s);assert(ok==false and msg==why and d.loc.iron==0)
for i=1,7 do d.rail[i]=0 end
ok,msg=use(s);assert(ok==false and msg=="1 intake bolt still tight",msg)
d.rail[8]=0
ok,msg=use(s);assert(ok==false and msg=="Disconnect fuel, throttle, vacuum",msg)
d.links.fuel,d.links.throttle=false,false
ok,msg=use(s);assert(msg=="Disconnect vacuum",msg)
-- A carb with its nuts off keeps its wide pickup until the intake is free.
for i=1,4 do d.bolts[i]=0 end
assert(not B.intake118(s,eye,f,aim))
d.links.vacuum=false
assert(B.intake118(s,eye,f,aim))
for i=1,4 do d.bolts[i]=3 end
-- The carb itself is never mistaken for the intake.
at(M+vec3(0,0,.06));assert(not B.intake118(s,eye,f,aim))
-- Looking away, or with full hands, nothing happens.
at(M+vec3(-.7,0,-.05));assert(not B.intake118(s,eye,f,aim))
at(flank);s.hand="lid";assert(not B.intake118(s,eye,f,aim));s.hand=nil
-- A carb nut or a line beside the crosshair does not hide a freed intake. One under it does.
local r=flank-eye;local side=f:cross(vec3(0,0,1)):normalized()
local nut={kind="bolt",id=1,level=3,pos=flank+side*.03}
assert(B.intake118(s,eye,f,aim,nut));nut.pos=flank+side*.01;assert(not B.intake118(s,eye,f,aim,nut))
local line=function() return "link","fuel",flank+side*.03 end
assert(B.intake118(s,eye,f,line));assert(not B.intake118(s,eye,f,function() return "link","fuel",flank end))
d.rail[1]=1;nut.pos=flank+side*.03;assert(not B.intake118(s,eye,f,aim,nut) and not B.intake118(s,eye,f,line));d.rail[1]=0
d.owned.carb.condition=71
ok,msg=use(s);assert(ok==true,msg)
local o=d.bay1000.items[s.grip10]
assert(o and o.bundle and d.loc.iron==-2 and d.loc.carb==-2 and A.valid(d) and B.valid(d))
s.pos.iron,s.pos.carb=nil,nil
-- Down on the floor, saved, picked up and seated again.
look(vec3(-1,5,0));ok,msg=use(s);assert(ok and not s.grip10,msg)
d=reload_save(d);s.data=d;assert(A.valid(d) and B.valid(d))
local id=next(d.bay1000.items);local v=d.bay1000.items[id]
look(vec3(v.x,v.y,v.z+v.h*.5));ok,msg=use(s);assert(ok and s.grip10==id,msg)
look(M);ok,msg=use(s);assert(ok,msg)
assert(d.loc.iron==0 and d.loc.carb==0 and d.owned.carb.condition==71 and A.all(d,3) and not next(d.bay1000.items))
for i=1,8 do assert(d.rail[i]==0) end
-- Air cleaner still on: it blocks the view from above and comes along from the side.
s,d=rig(true);part="nut"
for i=1,8 do d.rail[i]=0 end
d.links.fuel,d.links.throttle,d.links.vacuum=false,false,false
at(flank);assert(not B.intake118(s,eye,f,aim))
part="lid";d.wing=0
at(flank,M+vec3(-.2,-.1,1.2));assert(not B.intake118(s,eye,f,aim))
at(flank,M+vec3(-1,-.3,.25));ok,msg=use(s);assert(ok,msg)
assert(d.loc.lid==-2 and d.loc.iron==-2 and A.valid(d))
""")
vm.execute("""
local A,B=shadetree_assembly,shadetree_bay1000
local d=A.new();d.wing=0;d.loc.nut=6;d.loc.lid=5;d.loc.filter=4;d.loc.base=3
B.prepare(d)
local M=vec3(0,1,1)
local s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=M,rot=Q,pos={carb=M,iron=M+vec3(0,0,-.108)}}
look(M)
for _,k in ipairs({"throttle","vacuum"}) do
 local function aim() return "link",k,M+vec3(.3,0,0) end
 for _,n in ipairs({1,-1}) do
  local ok,msg=B.act(s,"scroll",n,aim)
  assert(ok==true and msg==nil and d.links[k]==true,k)
 end
 -- E and a click are still handed on to the clip.
 assert(B.act(s,"use",0,aim)==nil and B.act(s,"use",1,aim)=="pickup")
end
for i=1,4 do d.bolts[i]=0 end
assert(B.act(s,"scroll",-1,function() return "lift","carb",M end)==true and d.loc.carb==0 and not s.hand)
assert(B.act(s,"scroll",1,function() return "link","fuel",M+vec3(.3,0,0) end)==nil)
""")
print("PASS 1.1.8 wheel leaves the throttle clip and vacuum hose alone")
print("PASS 1.1.8 intake lifts with its carb: what is left, carb alone, floor, save, refit, air cleaner")
