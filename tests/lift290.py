"""One press at the purchased lift raises the car, a second lowers it. Floor jack and old saves still work."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
# Same vector math and drawing stubs as the chassis interaction checks.
vm.execute(Path('tests/undercar500.py').read_text(encoding='utf8').split('"""')[3])
for k in ['business','service','undercar','tools1000']:
    vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text(encoding='utf8'))
vm.execute("""
local M,B=shadetree_undercar,shadetree_business
local eye,f=vec3(0,0,1.6),vec3(0,1,0)
core_camera={getPosition=function()return eye end,getForward=function()return f end}
local function look(p,far) f=vec3(.6,.68,-.53):normalized();eye=p-f*(far or .92) end
local function away() eye,f=vec3(0,0,1.6),vec3(0,1,0) end
local prompt
shadetree_workshop={hint=function(_,text) prompt=assert(text) end}
local parked=true
shadetree_chassis={hubs=function()return {} end,lift=function(S,h)
 if not parked then return false,"Set the parking brake first" end
 S.liftTo=h;S.lifting=true
 return true,"Keep clear of the lift"
end}
local BUTTONS=vec3(1.52,-.156,1.20)
local index={}
for i,p in ipairs(M.items) do index[p.sku]=i end

local function bay(loft)
 local d={service={stage='vehicle'}}
 local c=M.ensure(d)
 d.business.economy=true;d.business.cash=2000
 local S={data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={},rear1000=true,loft130=loft}
 return S,c,d
end
local function refresh(S)
 assert(M.valid(S.data) and B.valid(S.data))
 M.position(S,function(k)S.objects[k]=true end,function(k)assert(S.objects[k],k)end,S.rot)
end
local function settle(S) assert(S.lifting);S.raise=S.liftTo;S.lifting=nil;refresh(S) end
-- The first draw spends any result message, the second shows the standing prompt.
local function shown(S) refresh(S);M.draw(S,3);M.draw(S,3);return prompt end
local function has(text,part) assert(text and text:find(part,1,true),tostring(text).." wanted "..part) end
local function use(S,k,wanted)
 refresh(S)
 look((assert(S.underTargets[k],"No target "..k)))
 assert(M.target(S,eye,f)==k,"Masked "..k)
 local ok,msg=M.act(S,eye,f,0)
 if wanted then assert(not ok,k.." accepted");has(msg,wanted) else assert(ok,k.." "..tostring(msg)) end
 refresh(S)
end

-- Old economy save without the lift: no control, jack work unchanged.
local S,c,d=bay(true)
assert(c.postLift==nil and M.valid(d))
c.postLift=false;assert(M.valid(d));c.postLift=nil
refresh(S);look(BUTTONS)
assert(not M.station290(S,eye,f))
local ok,msg=M.toggle(S)
assert(ok and S.under and not S.under.lift and not S.lifting);has(msg,"red jack")
refresh(S);assert(not S.underTargets.post and M.target(S,eye,f)~="post")
ok,msg=M.use(S,"post",0);assert(not ok);has(msg,"laptop")
assert(M.toggle(S) and not S.under)

-- Purchase tells the player where to press. The laptop shows this text untranslated.
ok,msg=M.buy(d,index.postLift1)
assert(ok and c.postLift==true and d.business.cash==525);has(msg,"Press E at the buttons")
assert(M.valid(d) and B.valid(d))
ok,msg=M.buy(d,index.postLift1);assert(not ok and d.business.cash==525);has(msg,"Press E")
refresh(S)

-- Walk-up prompt at the visible buttons only.
look(BUTTONS)
local id,name,verb=M.station290(S,eye,f)
assert(id==27 and name=="TWO-POST LIFT" and verb=="Raise car")
look(BUTTONS,2.5);assert(not M.station290(S,eye,f))
away();assert(not M.station290(S,eye,f))

-- A refused lift does not leave chassis work open.
look(BUTTONS);parked=false
ok,msg=M.toggle(S);assert(not ok and not S.under and not S.lifting);has(msg,"parking brake")
parked=true

-- One press raises the car.
c.managed=nil
ok,msg=M.toggle(S)
assert(ok and S.under.lift=="post" and S.lifting and S.liftTo==1.60 and c.managed);has(msg,"going up")
assert(not M.station290(S,eye,f))
has(shown(S),"Lift moving")
ok,msg=M.act(S,eye,f,0);assert(not ok);has(msg,"moving")
ok=M.toggle(S);assert(not ok and S.under)
settle(S)

-- The same aim lowers it, including off the centre of the button box.
look(BUTTONS+vec3(0,0,.12));assert(M.target(S,eye,f)=="post")
has(shown(S),"Lower car")
use(S,"jack","either blue post")
c.mask[1],c.lugs[1]=3,2
look(BUTTONS);has(shown(S),"Before lowering")
use(S,"post","held on");assert(S.under.lift=="post" and S.raise==1.60)
c.mask[1],c.lugs[1]=31,5
use(S,"post");assert(S.lifting and S.liftTo==0 and S.under.descending=="post")
settle(S)
assert(M.toggle(S) and not S.under)
refresh(S);look(BUTTONS);assert(M.station290(S,eye,f)==27)

-- Floor jack and stands remain usable after the purchase.
away();assert(M.toggle(S) and not S.under.lift and not S.lifting)
use(S,"jack");assert(S.liftTo==.33);settle(S)
use(S,"post","floor jack")
use(S,"stands");assert(S.under.stands)
use(S,"post","Retract the red stands")
use(S,"jack","Retract")
use(S,"stands");use(S,"jack");settle(S)
-- From open chassis work the post still raises directly.
use(S,"post");assert(S.under.lift=="post" and S.liftTo==1.60);settle(S)
use(S,"post");settle(S)
assert(M.toggle(S) and not S.under)

-- Sandbox garages show the posts without a purchase, so the control works too.
S,c,d=bay(true);d.business.economy=false
refresh(S);look(BUTTONS)
assert(c.postLift==nil and M.station290(S,eye,f)==27)
assert(M.toggle(S) and S.under.lift=="post" and c.postLift==nil and M.valid(d))

-- Older bays keep the two-step entry because their tool menu shares it.
S,c,d=bay(nil);c.postLift=true
refresh(S);look(BUTTONS)
id,name,verb=M.station290(S,eye,f);assert(id==27 and verb=="Use chassis tools")
assert(M.toggle(S) and not S.under.lift and not S.lifting)
use(S,"post");assert(S.under.lift=="post")
print("PASS lift purchase, one-press raise and lower, refusals, floor jack, sandbox and old saves")

-- The left post has the same buttons.
do
 local S,c,d=bay(true)
 c.postLift=true;refresh(S)
 local LEFT=vec3(-1.52,.156,1.20)
 look(LEFT);assert(M.station290(S,eye,f)==27,"left buttons dead")
 local ok,msg=M.toggle(S);assert(ok and S.lifting and S.liftTo==1.60,msg);settle(S)
 look(LEFT);assert(M.target(S,eye,f)=="post")
 assert(M.act(S,eye,f,0) and S.liftTo==0);settle(S)
end
-- A carrier goes in where the axle opening is, not at a point beside it.
do
 local S,c,d=bay(true)
 c.postLift=true;refresh(S);look(LEFT or BUTTONS);assert(M.toggle(S));settle(S)
 c.shaft,c.diff,c.strap160=0,0,nil
 c.owned.diff2=true
 d.bay1000=d.bay1000 or {items={},equipped={}}
 refresh(S)
 local seat=assert(S.underSeats.diff,"no seat")
 assert((seat-S.underTargets.diff):length()>.12)
 local v={drive240="diff2",label="Limited slip",x=0,y=0,z=0}
 d.bay1000.items.part=v
 local function held(at)
  look(at);S.grip10="part"
  local ok,hint=M.grip240(S,eye,f,v)
  return hint
 end
 for _,o in ipairs({vec3(0,0,0),vec3(.08,0,0),vec3(-.08,0,.05),vec3(0,.06,-.1),vec3(.154,0,0)}) do
  local h=held(seat+o);assert(h and h:find("Fit",1,true),"no fit "..o.x.." "..tostring(h))
 end
 assert(held(seat+vec3(.6,0,0))==nil and held(seat+vec3(0,0,.5))==nil,"offers to fit in empty air")
 local gears=c.ratio
 c.ratio=0;refresh(S);assert(held(seat)=="Fit ring and pinion first");c.ratio=gears;refresh(S)
 c.diff=1;refresh(S);assert(not (held(seat) or ""):find("^E   Fit"));c.diff=0;refresh(S)
 held(seat)
 local ok,msg=M.grip240(S,eye,f,v,true)
 assert(ok and c.diff==2 and not S.grip10,tostring(msg))
end
""")
