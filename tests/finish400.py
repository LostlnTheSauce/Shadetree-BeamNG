"""Engine finish: browse without charge, dress-up purchases, paint rack and timed spray coats. Run at project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
# Share the mock vectors, static raycast and quaternion operators from surgery.
mock=Path('tests/surgery11.py').read_text().split('"""')[3]
lua.execute(mock)
lua.execute("""
hints={}
shadetree_workshop={hint=function(name,s) assert(#name>0 and #s>0);hints[#hints+1]=name..' '..s end}
function quatFromDir() return quatFromEuler(0,0,0) end
""")
folder=Path('mod/lua/ge/extensions/shadetree')
for mod in ('hands','parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','desktop','service','accessories','handling','finish'):
    lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text(encoding="utf8"))
lua.execute("""
local A,F,P=shadetree_assembly,shadetree_fleet,shadetree_finish
local d=A.new()
assert(A.valid(d) and P.valid(d) and not d.finish)
-- Rows read lazy defaults without writing the record.
local rows=P.rows(d)
assert(#rows==14 and not d.finish)
for _,r in ipairs(rows) do assert(type(r.label)=="string" and type(r.value)=="string") end
assert(rows[8].value:match("^Blue") and rows[1].value:match("^Red") and rows[3].value:match("^Factory"))
d.business={cash=500,economy=true,mode=1,seed=353,sold={},cart={},journal={},sheets={},runs={}}
assert(A.valid(d))
local b=d.business
-- Browsing is free. K commits and charges once.
assert(P.adjust(d,3,1) and P.adjust(d,3,1) and P.adjust(d,3,-1))
assert(b.cash==500 and d.finish.style==1 and P.rows(d)[3].value:match("Finned.*%$95"))
assert(not P.adjust(d,4,0) and b.cash==500)
local ok,msg=P.adjust(d,3,0)
assert(ok and d.finish.style==2 and b.cash==405 and #b.journal==1,msg)
assert(P.adjust(d,3,-1) and P.adjust(d,3,0) and d.finish.style==1 and b.cash==405)
assert(P.adjust(d,3,1) and P.adjust(d,3,0) and d.finish.style==2 and b.cash==405)
-- No air cleaner costs nothing, wires default to blue and paint rows cannot be bought.
for _=1,3 do assert(P.adjust(d,4,1)) end
assert(P.adjust(d,4,0) and d.finish.air==4 and b.cash==405)
assert(P.adjust(d,8,1) and P.adjust(d,8,0) and d.finish.wire==4 and b.cash==359)
assert(P.adjust(d,5,1) and P.adjust(d,5,0) and d.finish.intake==2 and b.cash==179)
assert(not P.adjust(d,1,0) and not P.adjust(d,2,1) and not P.adjust(d,15,0) and not P.adjust(d,0,0))
-- Spray cans: K buys, U / O never charge, cash is checked first.
assert(not P.adjust(d,10,1) and b.cash==179)
assert(P.adjust(d,10,0) and P.adjust(d,10,0) and d.finish.cans[2]==2 and b.cash==151)
local cash=b.cash;b.cash=10
assert(P.adjust(d,6,1))
assert(not P.adjust(d,6,0) and not P.adjust(d,9,0) and b.cash==10 and d.finish.header==1)
b.cash=cash
assert(A.valid(d) and P.valid(d))
-- Sandbox: no economy, no charge.
b.economy=false
assert(P.adjust(d,11,0) and d.finish.cans[3]==1 and b.cash==cash)
b.economy=true

-- Stand scene.
local s=d.service
s.stage="stand";s.mounts={0,0};d.links.fuel=false
for k in pairs(s.links) do s.links[k]=false end
local r0=quatFromEuler(0,0,0)
local mount=vec3(-1.95,.78,1.18)
local S={objects={},data=d,rot=r0,centre=vec3(0,0,0),bench=vec3(2,0,0),mount=mount,transfer={stage="stand",rot=r0,mount=mount}}
local function spawn(k,m) assert(not S.objects[k]);S.objects[k]=true end
local function move(k,p,q) assert(S.objects[k]);S.objects[k]=p end
local function scene() P.position(S,spawn,move) end
local function shown(k) return S.objects[k] and S.objects[k].z>-2 end
local eye,f
core_camera={getPosition=function() return eye end,getForward=function() return f end}
local function look(p,from) eye=from;f=(p-from):normalized() end
scene()
assert(shown("paintRack") and shown("paintCan2") and shown("paintCan3") and not shown("paintCan1") and not shown("paintHeld"))
-- Nothing targeted: other modules keep control.
look(mount,mount+vec3(.6,-.3,.4))
assert(P.action(S,eye,f,0)==nil and not P.draw(S,.1))
local function rack(c) look(P.slot(S,c)+vec3(0,0,.10),vec3(-1.9,-.6,1.6)) end
rack(1)
assert(P.draw(S,.1) and hints[#hints]:match("Out of stock"))
assert(P.action(S,eye,f,0)==false and not S.spray)
S.hand="ratchet";rack(2);assert(P.action(S,eye,f,0)==false);S.hand=nil
assert(P.action(S,eye,f,1)==false and not S.spray)
assert(P.action(S,eye,f,0)==true and S.spray.color==2)
scene();assert(shown("paintCan2"))
local t=P.targets(S)
local function at(k,dist) look(t[k],t[k]+vec3(-.6,-.5,.62):normalized()*dist) end
-- While holding a can every key is consumed.
at("blockL",.45)
assert(P.action(S,eye,f,1)==false)
s.stage="hoist";assert(P.action(S,eye,f,0)==false and not S.spray.on);s.stage="stand"
assert(P.action(S,eye,f,0)==true and S.spray.on)
local changed
for i=1,7 do local _;_,changed=P.draw(S,.5);assert(not changed) end
assert(d.finish.block==1 and S.finishCoat.blockL.t>=P.need.block)
-- Sweep to the other side with the trigger held.
at("blockR",.40)
assert(S.spray.on)
for i=1,6 do P.draw(S,.5) end
local _;_,changed=P.draw(S,.5)
assert(changed and d.finish.block==2 and not S.spray.on and hints[#hints]:match("Block painted Orange"))
-- Paint covers until the can runs dry, then continue with a fresh one.
at("cover1",.35)
assert(P.action(S,eye,f,0) and S.spray.on)
local guard=0
repeat _,changed=P.draw(S,.25);guard=guard+1 until changed or guard>40
assert(not S.spray and d.finish.cans[2]==1 and not d.finish.open[2] and S.finishCoat.cover1.t>0)
assert(A.valid(d) and P.valid(d))
rack(2);assert(P.action(S,eye,f,0) and S.spray.fill==1)
for _,k in ipairs({"cover1","cover2"}) do
 at(k,.35);if not S.spray.on then assert(P.action(S,eye,f,0)) end
 for i=1,12 do P.draw(S,.25) end
end
assert(d.finish.cover==2 and not S.spray.on)
-- Too far: no coverage, then the trigger releases itself.
at("blockR",1.4)
assert(P.action(S,eye,f,0) and S.spray.on)
local before=S.spray.fill
for i=1,4 do P.draw(S,.4) end
assert(not S.spray.on and S.spray.fill<before and S.spray.fill>0 and not S.finishCoat.blockR and d.finish.open[2])
-- Returning a partly used can keeps its level.
rack(2);assert(P.action(S,eye,f,0) and not S.spray)
local level=d.finish.open[2]
assert(level and level<1 and d.finish.cans[2]==1)
rack(2);assert(P.action(S,eye,f,0) and S.spray.fill==level)
-- Chrome covers refuse paint.
assert(P.adjust(d,3,1) and P.adjust(d,3,0) and d.finish.style==3)
at("cover2",.35);assert(P.action(S,eye,f,0)==false)
rack(2);assert(P.action(S,eye,f,0))
-- Covers on the tray remain targets.
s.covers={false,false};for j=1,8 do s.bolts[j]=0 end
assert(P.targets(S).cover1.z<1.1)
-- Record checks.
assert(A.valid(d) and P.valid(d))
local function bad(k,v) local old=d.finish[k];d.finish[k]=v;assert(not P.valid(d),k);d.finish[k]=old end
bad("block",7);bad("style",0);bad("air",1.5);bad("wire","3");bad("cans",{1,2,3});bad("extra",1)
bad("open",{[1]=.5});bad("paid",{style9=true});bad("paid",{style2=1})
-- Fleet storage keeps finish with its engine. A new project starts on defaults.
s.covers={true,true};for j=1,8 do s.bolts[j]=3 end
assert(F.buy(d,4));assert(F.swap(d,1))
assert(not d.finish and A.valid(d) and P.rows(d)[1].value:match("^Red"))
S.data=d;scene()
assert(not shown("paintCan2"))
assert(F.swap(d,1));assert(d.finish.block==2 and d.finish.cover==2 and d.finish.style==3 and A.valid(d))
S.data=d
-- A can held across a swap is dropped, not carried to another record.
rack(2);assert(P.action(S,eye,f,0) and S.spray)
assert(F.swap(d,1));S.data=d;scene()
assert(not S.spray)
print("PASS finish browse / purchases / cans / stand paint / runs dry / chrome / tray / fleet")
""")
