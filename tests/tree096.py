"""Live rival heats run off the strip's own tree: one green, one red light."""
from pathlib import Path
suite=Path('tests/racing600.py').read_text(encoding='utf8')
OLD="for name in ('business','racing','strip'):"
NEW="for name in ('business','bracket900','racing','strip'):"
RUN='exec(compile(source,"tests/racing500.py","exec"))'
# Modules carry UTF-8 marks (• – −). The locale default (cp1252) re-encodes them,
# so byte patterns like '^• ' would never match the rows.
READ="(root/(name+'.lua')).read_text()"
UTF8="(root/(name+'.lua')).read_text(encoding='utf8')"
assert RUN in suite and 'print("PASS Beam AI' in suite
suite=suite.replace(RUN,f"assert {OLD!r} in source and {READ!r} in source\nsource=source.replace({OLD!r},{NEW!r}).replace({READ!r},{UTF8!r})\n"+RUN)
suite=suite.replace('assert(opt.autoEnterVehicle==false','lastConfig=opt.config;assert(opt.autoEnterVehicle==false')
extra="""
occupied=false
b.economy=true
local real=gameplay_drag_core.getData
local tree={timers={laneTimer=0,dialOffset=0},countDownLights={amberLight1={},amberLight2={},amberLight3={}}}
gameplay_drag_core.getData=function()
 local x=real();x.strip=x.strip or {};x.strip.treeLights=setmetatable({},{__index=function() return tree end});return x
end
-- jump: seconds before the strip's green that the car leaves. Negative is late.
local function heat(row,jump)
 racer.currentPhase=1;racer.timersStarted=false;racer.treeStarted=false;racer.reactionTimeInvalid=false;racer.isDisqualified=false
 tree.timers.laneTimer,tree.timers.dialOffset=0,0
 y=-5
 local ok,msg=C.buy(d,row);assert(ok,msg)
 assert(R.toggle() and C.enabled())
 y=-.02
 local held,first,green,seen=0,nil,nil,false
 for i=1,900 do
  held=held+.1
  if held>1 and racer.currentPhase==1 then racer.currentPhase=2;racer.treeStarted=true end
  local lit=0
  if racer.treeStarted and racer.currentPhase==2 then
   local t=tree.timers
   if t.dialOffset>0 then t.dialOffset=t.dialOffset-.1 else t.laneTimer=t.laneTimer+.1 end
   for k=1,3 do tree.countDownLights['amberLight'..k].isOn=t.laneTimer>=.5+k*.5 and t.laneTimer<1+k*.5 end
   if t.laneTimer>=2.5 then racer.currentPhase=3;racer.timersStarted=true;racer.treeStarted=false;green=i end
  end
  local left=2.5-tree.timers.laneTimer+math.max(0,tree.timers.dialOffset)
  local go=green and i>=green-jump*10 or not green and racer.treeStarted and jump>0 and left<=jump
  if go then y=y+(y<0 and 1.5 or 3);if not green then racer.isDisqualified=true end end
  if launched and not first then first=i end
  if launched and aiY<480 then aiY=aiY+2.5 end
  R.onUpdate(0,.1);C.onUpdate(0,.1)
  local p=R.status()
  if p and p.own then seen=true end
  -- No panel over the tree or the run. It is back for the slip or a foul.
  if p and (p.state=='stage' or p.state=='countdown' or p.state=='running') then assert(p.quiet,p.state..' shows a panel') end
  if p and p.state~='approach' then assert(not p.creep,'creep line outstayed the beams') end
  if p and (p.state=='results' or p.state=='foul') then assert(not p.quiet,p.state..' hides its panel') end
  if C.status() and C.status().result then break end
 end
 assert(C.status().result,'heat did not finish');assert(not seen,'the HUD tree cut in')
 local panel=R.status()
 assert(R.toggle() and not C.enabled())
 return C.history(d)[1],first and green and (first-green)/10,panel
end
-- Row 19 is Wes, heads up. The rival leaves on the same green you do.
local run,gap=heat(19,-.3)
assert(run.valid and run.physical and run.rt>=.1 and run.rt<=.6,run.rt)
assert(gap>=0 and gap<1.2,'rival left '..tostring(gap)..' s from green')
-- Leaving on the last amber is red on the strip and red on the slip.
local bad,_,panel=heat(19,.4)
assert(panel.state=='foul' and not bad.valid and not bad.win)
-- Bracket: the slower car gets its head start before your green comes down.
b.racing500.dial=13.40
local br,lead=heat(30,-.3)
assert(br.valid and br.bracket=='night' and lead<-.8,'head start '..tostring(lead))
print('PASS one tree, rival leaves on it, red light counts once, bracket head start holds')
"""

suite=suite.replace('print("PASS Beam AI',extra+'print("PASS Beam AI',1)
exec(compile(suite,'tests/racing600.py','exec'))
