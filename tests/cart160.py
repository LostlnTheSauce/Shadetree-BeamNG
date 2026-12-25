from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("function vec3(x,y,z) return {x=x,y=y,z=z} end")
root=Path("mod/lua/ge/extensions/shadetree")
for k in ["loose1000","bay1000","handling"]:
    vm.globals()["shadetree_"+k]=vm.execute((root/(k+".lua")).read_text(encoding="utf8"))
vm.execute("""
assert(not shadetree_handling.roll160({loft130=true}))
do
 local x=-2.79
 local b={items={},equipped={},turned={},next=3}
 local d={bay1000=b}
 local s={data=d,loft130=x< -4}
 local function part(x,y,z)
  return {model="filter",label="Filter",x=x,y=y,z=z,w=.12,l=.13,h=.1,yaw=1,sleep=true}
 end
 local items=b.items
 items.a=part(x,1,.929);items.b=part(x,1.4,.929)
 items.c=part(x,2.66,0)
 assert(shadetree_bay1000.valid(d))
 local function roll() return shadetree_handling.roll160(s) end
 assert(not roll() and items.a.y==1 and items.b.y==1.4 and not b.park160)
 items.c.x=x+.85
 assert(roll() and items.a.y==2.25 and items.b.y==2.65 and items.c.y==2.66 and b.park160)
 assert(shadetree_bay1000.valid(d))
 for i=1,18 do assert(roll()) end
 assert(roll() and not b.park160 and items.a.y==1 and items.b.y==1.4)
 b.park160="err";assert(not shadetree_bay1000.valid(d))
end
""")
print("PASS loaded cart, obstruction rollback, fixed warehouse bench and 20 legacy moves")
