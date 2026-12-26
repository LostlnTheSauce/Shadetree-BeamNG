"""1.1.8 toolbox clean-up: one short menu, and body work that starts at the laptop."""
from pathlib import Path
exec(Path("tests/wheels2302.py").read_text().split("local A,B,D,C,U,R=")[0].rsplit("vm.execute",1)[0])
for name in "hands direct1000 diagnosis coach600 workshop".split():
    file=Path('mod/lua/ge/extensions/shadetree',name+'.lua')
    vm.globals()['shadetree_'+name]=vm.execute(file.read_text(encoding='utf8'),name=str(file))
vm.execute("""
local H,W,C=shadetree_hands,shadetree_workshop,shadetree_coach600
local d=shadetree_assembly.new()
d.business={cash=1000}
d.service={stage="vehicle",index=0}
d.top=d.top or {}
local S={id=999,loft130=true,rear1000=true,data=d,centre=vec3(0,0,0),rot=Q,underTargets={}}
local function ids(stage)
 d.service.stage=stage
 local t={}
 for _,r in ipairs(H.options(S).rows) do t[r.id]=r.name end
 return t
end
-- Nothing with its own spot in the garage, or its own laptop page, is listed.
for _,stage in ipairs({"stand","vehicle","hoist"}) do
 local t=ids(stage)
 for _,id in ipairs({9,12,13,14,20,26,29,30}) do assert(not t[id],stage.." still lists "..id) end
end
assert(ids("stand")[11]=="Calipers" and not ids("vehicle")[11])
S.timingLight=true;assert(ids("vehicle")[13]=="Put timing light away");S.timingLight=nil
S.coach={};assert(ids("vehicle")[30]=="Finish body work");S.coach=nil
-- Each paint job picks its own tools. Finishing always clears the mode.
for i,mode in pairs({[5]=2,[6]=3,[7]=1,[8]=4}) do
 local ok=C.buy(d,i,2)
 assert(ok and d.vehicle600.mode==mode,"paint row "..i)
 local rows=C.rows(d,2)
 assert(not (rows[i].tip or ""):find("Paint & body rack",1,true))
 local on,text=C.toggle(S)
 assert(on and S.coach and text:find("G",1,true),text)
 local off=C.toggle(S)
 assert(off and not S.coach and d.vehicle600.mode==1)
end
""")
print("PASS short toolbox, calipers on the stand, body work started and finished from the laptop")
