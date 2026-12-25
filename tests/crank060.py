from pathlib import Path
exec(Path("tests/visual510.py").read_text().split('\nvm.execute("""')[0])
src=Path("tests/phase260.py").read_text()
vm.globals()["shadetree_phase260"]=vm.execute(Path("mod/lua/ge/extensions/shadetree/phase260.lua").read_text())
vm.execute(src.split('\nvm.execute("""')[1].split('for j=0,47 do')[0]+"""
S.transfer={stage="stand",rot=Q}
v.covers={false,false}
for i=1,8 do v.bolts[i]=0 end
show()
aim(S.bottomTargets,"turn",.15,.63,.08)
assert(B.act(S,"use",0,function()end) and S.crank060)
local rocker=assert(S.serviceTargets.rocker5)
eye=rocker+Q*vec3(-.48,.13,.43)
f=(rocker-eye):normalized()
local start=b.angle
local nut=v.torque[5]
for j=1,48 do
 assert(B.act(S,j%2==0 and "scroll" or "wheelFallback",1,function()end))
 assert(b.angle==(start+15*j)%720 and v.torque[5]==nut)
end
local _,text=B.hint(S,function()end)
assert(text:find("Full cycle"),text)
S.inspect105=true
_,text=B.hint(S,function()end)
assert(text:find(" mm"),text)
local token={}
local wear=require("stgWear510")
local _,pose=wear.inspect(S,token,"pushLoose530",0)
assert(math.abs(f:dot(pose*vec3(1,0,0)))<.001,"bow hidden along sightline")
local _,endpose=wear.inspect(S,token,"pushLoose530",math.pi/2)
assert(math.abs(f:dot(endpose*vec3(1,0,0)))>.99,"pushrod not turning")
assert(B.act(S,"scroll",-1,function()end) and b.angle==(start-15)%720)
assert(B.act(S,"use",0,function()end) and not S.crank060)
assert(P.action(S,h,0))
S.run806={rpm=900}
assert(not P.engaged(S,eye))
S.run806=nil
assert(P.action(S,h,0) and not P.engaged(S,S.mount+vec3(3,0,0)))
assert(P.action(S,h,0))
T.next(d,1)
assert(not P.engaged(S,eye))
print("PASS look-away crank rotation without inspection, rocker nut unchanged, measurements, reverse, release, RPM, range, wrench size")
""")
