"""Physical rack and stand pickup. Uses the real stand coordinate resolver."""
from pathlib import Path
exec(Path("tests/ana510.py").read_text().split('vm.execute(Path("tests/ana510.lua")')[0])
vm.execute(Path("tests/ana510.lua").read_text().split("local x=assert(K.project(d))")[0]+r"""
shadetree_stand=dofile("mod/lua/ge/extensions/shadetree/stand.lua")
local S={data=d,centre=vec3(4,-2,.5),rot=quatFromEuler(0,0,.78),objects={storedlongblock1=true},rear1000=true,loft130=true}
local function hit(x,y,z)
 local p=S.centre+S.rot*vec3(x,y,z)
 local e=p+S.rot*vec3(.75,-.15,.8)
 return K.target090(S,e,(p-e):normalized())
end
b.cart070={x=2.95,y=4.45}
local x,y=shadetree_stand.roll070.coords(S)
local function head() return hit(x,y-.435,.84) end
assert(K.stop(d))
assert(head()==-1)
assert(hit(-5.28,-3.68,.265)==1)
assert(not hit(-5.28,-2.82,.265))
S.grip10="part"
assert(not hit(-5.28,-3.68,.265) and not head())
S.grip10=nil
assert(K.buy(d,1) and head()==0 and d.service.stage=="vehicle")
assert(K.selected(d)==d.rack[1].serial and A.valid(d))
S.primary1000=d
S.data=assert(K.project(d))
local function handle() return hit(-5.28,-4.18,.566) end
assert(not head() and not hit(-5.28,-3.68,.265) and handle()==-2)
S.grip10="part";assert(not head() and not handle());S.grip10=nil
S.data.service.index=4
assert(not head() and not handle())
S.data.service.index=0
local serial=S.data.serial
S.data.spark.wires[8]=0
assert(A.sparkAction(S.data,"plug8",-1))
assert(K.commit(d,S.data))
assert(not K.park140(d,serial+1) and K.park140(d,serial))
d=reload_save(d)
S.data,S.primary1000=d,nil
assert(not K.selected(d) and handle()==-3 and head()==-1 and A.valid(d))
assert(K.buy(d,K.parked140(d)))
local x=assert(K.project(d))
assert(x.serial==serial and A.plugSeat(x,8)==2 and C.bench290(x).serial==serial)
-- Walking back to the car can leave a visible engine on the stand.
shadetree_workshop={onStand120=function(n) return n==serial end}
assert(not head() and handle()==-2)
assert(A.valid(d))
print("PASS physical rack choice, moved trunnion, grip, projection, rotation and return")
""")
