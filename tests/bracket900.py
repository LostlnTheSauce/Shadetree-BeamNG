"""Live Alder bracket program on the racing600 fixtures with bracket900 loaded."""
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
local B=shadetree_bracket900
local s9=function() return b.racing500.b900 end
occupied=false
b.economy=true
assert(#C.rows(d)==29+B.count and not C.buy(d,30+B.count))
assert(C.rows(d)[30].name:find('Bracket night') and C.rows(d)[37].name=='Rival book' and #C.rows(d)[37].lines==7)
-- Drive one heat. The strip never arms here, so the HUD tree steps in; the rival moves only
-- after Beam receives its launch inputs. jump stages a red light.
local function heat(row,as,jump)
 racer.currentPhase=1;racer.timersStarted=false;racer.reactionTimeInvalid=false
 y=-5
 local ok,msg=C.buy(d,row);assert(ok,msg)
 assert(R.toggle() and C.enabled())
 y=-.02;gas=0
 for i=1,600 do
  local p=R.status()
  if p.state=='results' or p.state=='foul' then
  elseif jump and p.state=='countdown' then y=y+1.5
  elseif p.light==4 then y=y+(y<0 and 1.5 or 3) end
  if launched and gas>0 and aiY<480 then aiY=aiY+as*.1 end
  R.onUpdate(0,.1);C.onUpdate(0,.1)
  if C.status() and C.status().result then break end
 end
 assert(C.status().result)
 assert(R.toggle() and not C.enabled() and deleted)
 assert(C.valid(b.racing500) and shadetree_business.valid(d))
 return C.history(d)[1]
end
-- Live bracket night: handicap start with the slower dial leaving first.
b.racing500.dial=13.40
local cash=b.cash
assert(C.buy(d,30) and s9().pick=='night' and C.rows(d)[30].name:find('^• ') and not C.rows(d)[19].name:find('^• '))
local run=heat(30,25)
assert(run.physical and run.win and run.opponent=='Cole' and run.bracket=='night' and run.ticket==1)
assert(run.dial==13.4 and run.otherDial==15.25 and run.otherRT>0 and run.otherRT<1 and run.otherET>15.5)
assert(run.entry==60 and run.payout==145 and b.cash==cash-60+145)
assert(s9().seq==1 and not s9().pending and s9().rivals.Cole.w==1 and s9().rivals.Cole.et==run.otherET)
-- Same ticket can never pay twice.
local _,again=B.settle(s9(),{b900={kind='night',rival='Cole',purse=145,fee=60},ticket=1},{valid=true,win=true},true)
assert(again==0)
print('PASS live dial-in bracket, handicap tree, physical rival timing, balanced purse, single settlement')
-- Grudge heads-up. Two losses buy the rival the next build.
cash=b.cash
assert(C.buy(d,33) and s9().grudge.rival==2 and C.buy(d,32) and s9().grudge.rival==1)
run=heat(31,25)
assert(run.win and run.bracket=='grudge' and not run.dial and run.otherDial==nil and lastConfig=='vehicles/barstow/353a_sport.pc')
assert(run.payout==80 and b.cash==cash-50+80 and run.result:find('building'))
assert(s9().rivals.Cole.level==2 and s9().rivals.Cole.w==2 and s9().rivals.Cole.skill>.3)
heat(31,25)
assert(lastConfig=='vehicles/barstow/353m_sport.pc')
assert(C.buy(d,34) and s9().grudge.stake==2 and C.rows(d)[34].spec=='$100')
print('PASS grudge stakes, per-opponent records, skill and build evolution')
-- Three-round ladder: one entry, saved progress, escalating rounds.
cash=b.cash
assert(C.buy(d,35) and s9().ladder.id==1 and s9().ladder.round==1 and #s9().ladder.field==3)
local field=s9().ladder.field
local paid=0
for r=1,3 do
 run=heat(35,20)
 assert(run.win and run.opponent==field[r] and run.entry==(r==1 and 150 or 0) and run.payout>0)
 paid=paid+run.payout
 assert(s9().ladder.paid and (r==3 or s9().ladder.round==r+1))
end
assert(s9().ladder.status=='champ' and s9().ladder.won==paid and b.cash==cash-150+paid)
assert(C.rows(d)[35].spec:find('Champion') and run.result:find('champion'))
cash=b.cash
assert(C.buy(d,35) and s9().ladder.id==2 and s9().ladder.status=='open' and not s9().ladder.paid)
run=heat(35,20,true)
assert(not run.valid and not run.win and run.payout==0 and s9().ladder.status=='out' and b.cash==cash-150)
assert(not B.plan(s9(),13.4,{},true))
print('PASS elimination ladder, persisted rounds, single entry, champion, red light elimination')
-- Withdrawal after staging is a loss. Recorded on the next arm.
assert(C.buy(d,32) and C.buy(d,33))
local rival=s9().grudge.rival
local who=({'Cole','Nina','Buck','Rosa','Vince','Dee','Otis'})[rival]
local before=s9().rivals[who] and s9().rivals[who].l or 0
racer.currentPhase=1;racer.timersStarted=false;y=-5
assert(R.toggle());y=-.02
for i=1,12 do if i==6 then racer.currentPhase=2 end;R.onUpdate(0,.1);C.onUpdate(0,.1) end
assert(s9().pending and s9().pending.rival==who)
R.cancel()
assert(C.buy(d,1) and not s9().pick and s9().pending)
assert(not C.rows(d)[31].name:find('^• ') and C.rows(d)[1].name:find('^• '))
assert(R.toggle() and message:find('loss') and not s9().pending and s9().rivals[who].l==before+1)
R.cancel()
-- A lost opponent is a technical stoppage: stake back, nothing recorded.
cash=b.cash
local seq=s9().seq
local record=s9().rivals[who].l+s9().rivals[who].w
racer.currentPhase=1;racer.timersStarted=false;y=-5
assert(C.buy(d,31) and R.toggle());y=-.02
for i=1,12 do if i==6 then racer.currentPhase=2 end;R.onUpdate(0,.1);C.onUpdate(0,.1) end
assert(b.cash<cash and s9().pending)
deleted=true;R.onUpdate(0,.1)
assert(b.cash==cash and not s9().pending and s9().seq==seq and s9().rivals[who].l+s9().rivals[who].w==record)
R.cancel()
print('PASS withdrawal forfeit, technical refund, no stale tickets')
-- Sandbox keeps records and evolution but never moves cash.
b.economy=false
cash=b.cash
run=heat(31,25)
assert(run.win and run.payout==0 and run.entry==0 and b.cash==cash and not s9().pending)
assert(C.rows(d)[30].spec:find('Sandbox'))
b.economy=true
-- Test & tune consistency dial.
local old=b.racing500.dial
assert(C.buy(d,36) and b.racing500.dial>=13.4 and b.racing500.dial<14)
-- Corrupt state is rejected. Legacy saves without b900 stay valid.
local keep=b.racing500.b900
b.racing500.b900={seq=-1}
assert(not C.valid(b.racing500))
b.racing500.b900=nil;assert(C.valid(b.racing500))
b.racing500.b900=keep;assert(C.valid(b.racing500))
assert(C.buy(d,19) and not s9().pick)
occupied=false
print('PASS sandbox records, consistency dial, validation, legacy saves')
"""
suite=suite.replace('print("PASS Beam AI',extra+'print("PASS Beam AI',1)
exec(compile(suite,'tests/racing600.py','exec'))
