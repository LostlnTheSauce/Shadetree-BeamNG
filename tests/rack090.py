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
assert(head()==0 and not hit(-5.28,-3.68,.265))
S.data.service.index=4
assert(not head())
S.data.service.index=0
assert(K.commit(d,S.data))
assert(A.valid(d))
print("PASS physical rack choice, moved trunnion, grip, projection, rotation and return")
""")
