"""Test the working rack, mounted, handheld and native loose drive states."""
from pathlib import Path
src=Path("tests/drivetrain160.py").read_text()
exec(src[src.index("from lupa.lua51 import LuaRuntime",src.index("# Local game math")):src.index('for _,pose in ipairs(')] + '''
local eye,f=vec3(0,0,1.5),vec3(.82,.18,-.44):normalized()
core_camera={getPosition=function()return eye end,getForward=function()return f end}
S.under={lift="post"};S.raise=1.6
local D=dofile("mod/lua/common/stgDrive513.lua")
local function current(part,mesh)
 local key="und_"..part.."_"..mesh
 local v=assert(poses[key],key)
 assert(v[1].z>-5,key)
 if mesh:find("513") then assert(D.visual(mesh),mesh) end
end
for i=1,3 do
 c.shaft=i;c.shaftWear160=86
 refresh()
 current("shaft","u5tube160"..i.."Worn513")
 c.broken=true
 refresh()
 current("shaft","u5tube160"..i.."Broken513")
 c.broken=nil;c.shaftWear160=0
 refresh()
 current("shaft","u5tube160"..i)
end
for i=1,4 do
 c.clutch=i;c.clutchWear=68
 refresh()
 current("clutch","u5clutch"..i.."Worn513")
 c.clutch=0;c.staged.clutch=i;c.used["clutch"..i]=68
 refresh()
 current("rack_clutch","u5clutch"..i.."Worn513")
 S.under.hand,S.under.part="clutch",i
 refresh()
 current("hand","u5clutch"..i.."Worn513")
 c.used["clutch"..i]=nil
 refresh()
 current("hand","u5clutch"..i)
 S.under.hand=nil
end
for _,spec in ipairs({{"shaft",1,"u5joint"},{"shaft",2,"u5joint"},{"shaft",3,"u5joint"},
                      {"gearbox",4,"u5autoPack"},{"gearbox",5,"u5autoPack"},{"gearbox",6,"u5autoPack"}}) do
 local k,n,base=unpack(spec)
 local sku=k..n
 c[k]=0;c.used[sku]=81
 S.under.hand=k;S.under.part=n;S.inspect105=true
 refresh()
 current("hand",base.."Worn513")
 S.under.hand=nil;S.grip10="i1"
 local item={drive240=sku,model="r50_"..k,yaw=.87}
 local model
 local function loose()
  return U.loose513(S,"i1",item,eye,S.rot,function(key,m,p,q)
    assert(D.visual(m) and (q*up):dot(f)<-.85)
    model=m
  end)
 end
 assert(loose() and model==base.."Worn513")
 c[k]=n;c.spare[sku]=true
 assert(loose() and model==base.."513")
 c.spare[sku]=nil;c.used[sku]=nil
 S.inspect105=false
 assert(not loose(),"stock native mesh must remain in use on release")
end
print("PASS all clutch, shaft and auto SKU inspections, broken tubes, clean exchange, native release")
""")
''')

