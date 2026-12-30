from pathlib import Path
base=Path('tests/coach120.py').read_text(encoding='utf8')
exec(base.split('vm.execute("""\nlocal C,T,A')[0])
vm.globals().shadetree_crash410=vm.execute(Path('mod/lua/ge/extensions/shadetree/crash410.lua').read_text(encoding='utf8'))
vm.globals().imp=vm.execute(Path('mod/lua/common/shadetreeImpact410.lua').read_text(encoding='utf8'))
vm.execute("""
local C,A,F=shadetree_coach600,shadetree_assembly,shadetree_crash410
local d=A.new()
local b=shadetree_business.ensure(d)
b.cash=2000;b.economy=true
local a=C.ensure(d)
a.panels.hood=0
local S={data=d,id=20,centre=vec3(0,0,0),rot=quatFromDir(),objects={},bayScan=50,bayData=d}
local db={nodes={{name="s1ll",pos=vec3(.5,-1,.3)},{name="s2ll",pos=vec3(.5,-2,.3)}},beams={},activeParts={}}
local function add(part,count,broken,distortion)
 for i=1,count do
  local id=#db.beams+1
  db.activeParts[id]=part
  db.beams[id]={cid=id,id1=1,id2=2,partPath=id,broken=broken,bend=distortion}
 end
end
local v={beamIsBroken=function(_,i) return db.beams[i].broken end,getBeamDeformation=function(_,i) return db.beams[i].bend end,
 getVelocity=function() return vec3(0,0,0) end}
add("barstow_body",10,false,.01)
add("barstow_hood",8,true,0)
add("barstow_subframe_F",1,true,0)
assert(not F.apply(S,imp.read(db,v)))
add("barstow_fender_L",4,false,.3)
assert(F.apply(S,imp.read(db,v)) and not F.damaged(d,"frame"))
add("barstow_subframe_F",11,false,.5)
add("barstow_suspension_F",5,true,.1)
add("barstow_shock_F",3,false,.2)
add("barstow_glass_F",1,true,0)
local scan=imp.read(db,v)
assert(F.apply(S,scan) and not F.apply(S,scan))
assert(C.valid(d) and F.damaged(d,"frame") and F.damaged(d,"glass_F") and not F.damaged(d,"hood"))
assert(a.running.wear["hub1:1"]>=80 and a.running.wear["shock1:1"]>=80 and a.running.wear["hub2:1"]==0)
a.impact410.other=5;assert(not C.valid(d));a.impact410.other=nil
local pulls=0
shadetree_workshop={straighten410=function() pulls=pulls+1;return true end}
gameplay_walk={isWalking=function() return true end}
scenetree={findObjectById=function() return v end}
function deepcopy(t) local out={} for k,v in pairs(t) do out[k]=v end return out end
-- The phone does not know the rails are bent. Shane has to string them.
local ask=F.status(S,d)
assert(ask.action=="Measure the car" and ask.price==0 and not ask.repairs and not ask.text:lower():find("bent"),ask.text)
local cash0=b.cash
assert(F.hire(S,d,0,save) and b.cash==cash0 and pulls==0 and F.damaged(d,"frame"))
assert(F.status(S,d).note:find("mm apart"))
local pick={"rails"}
local function railPrice() for _,r in ipairs(F.status(S,d).rows) do if r.id=="rails" then return r.price end end end
local price=assert(railPrice());assert(price>0)
local save=function() return C.valid(d) end
assert(not F.hire(nil,d,price,save,pick))
assert(not F.hire(S,d,price+10,save,pick))
S.lifting=true;assert(not F.hire(S,d,price,save,pick));S.lifting=nil
b.cash=1;assert(not F.hire(S,d,price,save,pick));b.cash=2000
assert(not F.hire(S,d,price,function() return false end,pick) and b.cash==2000 and pulls==0 and F.damaged(d,"frame"))
assert(F.hire(S,d,price,save,pick) and not F.damaged(d,"frame") and pulls==1 and b.cash==2000-price)
assert(not F.hire(S,d,price,save,pick) and pulls==1 and F.damaged(d,"fender_L") and F.damaged(d,"hub1"))
F.fitted(d);assert(F.damaged(d,"hub1"))
a.running.wear["hub1:1"]=0
a.running.loose.hub1=true
F.fitted(d);assert(F.damaged(d,"hub1"))
a.running.loose.hub1=nil
-- Tightening the same hub down is not a repair. Taking it off the car is.
F.fitted(d);assert(F.damaged(d,"hub1") and F.damaged(d,"shock1"))
a.running.parts.hub1=0
F.fitted(d);assert(not F.damaged(d,"hub1") and F.damaged(d,"shock1"))
a.running.parts.hub1=1
F.fitted(d);assert(not F.damaged(d,"hub1"))
assert(C.valid(d))
print("PASS impact localization, absent hood, cross-corner isolation, frame checks + rollback, secure refit")
""")
base=Path('tests/tow700.py').read_text(encoding='utf8')
init=base[:base.index('vm.execute("""')]
exec(init)
vm.execute(base.split('vm.execute("""')[1].split("\nsetup()\n")[0]+"""
setup()
player=9
local person=car(9,"unicycle",vec3(500,3,0))
be.getPlayerVehicle=function()return world[player] end
gameplay_walk={isWalking=function()return true end}
local b=d.business;b.cash=500;b.economy=true
assert(T.book410(d,1,home,rot,125,9))
assert(#teleports==1 and teleports[1].reset==false)
assert(T.poll(0) and #teleports==2 and teleports[2].id==9 and b.cash==375)
assert(not T.poll(0) and b.cash==375)
assert(#project.cmds==1 and project.cmds[1]:find("setIgnitionLevel%(0%)") and project.cmds[1]:find("parkingbrake"))
assert(not T.book410(d,1,home,rot,125,9))
assert(#teleports==2)
print("PASS on-foot passenger return, damage-preserving teleport, no repeated charge")
""")
