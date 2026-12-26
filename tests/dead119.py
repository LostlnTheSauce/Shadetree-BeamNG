"""A customer's own key follows the parts on the car: dead, click, crank only, rough, or healthy."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
g='mod/lua/ge/extensions/shadetree/'
s=Path(g+'service600.lua').read_text(encoding='utf-8-sig')
assert 'stgCarrier093' not in s
p=s[s.index('local keyLua='):s.index('function ready(j)')]
w=Path(g+'workshop.lua').read_text(encoding='utf-8-sig')
q=w[w.index('function M.bayBlocked119'):w.index('local mapOff119')]
L=LuaRuntime();L.execute('''M={};fmt=string.format
local E=dofile("mod/lua/common/stgBayEngine090.lua")
local bad={};local function is(k) return bad[k]==true end
local function key(e,j) j=j or {n=4,state={}};j.engine090=e;return E.key119(j,is) end
local function bay(off,turns) return {off=off or {},turns=turns or {},installed={},replaced={},coolant=100} end
local function same(e,m,x,l) local a,b,c=key(e);assert(a==m and b==(x or 0) and c==(l or 0),m.." got "..a.." "..b.." "..c) end
same(nil,"run");same(bay{bayGround=true},"dead");same(bay{battery=true},"dead")
same(bay(nil,{bayMinus=0}),"dead");same(bay(nil,{bayEarth=0}),"dead");same(bay(nil,{bayMinus=1}),"run")
same(bay{carb=true},"crank");same(bay(nil,{bayUnion=0}),"crank");same(bay{bayCleaner=true},"run")
same(bay{bayBoot3=true},"run",.125);same(bay{bayBoot1=true,bayBoot2=true,bayBoot3=true,bayBoot4=true,bayBoot5=true},"crank")
bad.ground=true;same(nil,"click");same(bay{bayGround=true},"dead");bad.ground=nil
bad.plugs=true;same(nil,"run",.125);bad.plugs=nil;bad.carb=true;same(nil,"run",0,1);bad.carb=nil
-- The panel names the bolt, its stage and the tool it needs.
local k,id,n,key2,more=E.bolt119({ticket=4,engine090=bay(nil,{bayMinus=2})},"bayMinus");assert(k=="bay090" and id=="bayMinus" and n==2 and key2=="4/bayMinus" and more:find("Test drop"))
assert(not E.bolt119({ticket=4,engine090=bay{bayGround=true}},"bayEarth") and not E.bolt119({ticket=4},"battery"))
-- Sent on a change, again each second while it has a fault, never to a healthy car.
local mode,sent={"dead",0,0},{};local j={n=4,live30=true};local engine={key119=function() return unpack(mode) end}
local function get() return nil,nil,j end;local function profile() end;local function faulty() end;local function cannotCrank() end
local car={getID=function() return 9 end,queueLuaCommand=function(_,c) assert(loadstring(c));sent[#sent+1]=c end}
'''+p+'''
local S={job={ticket=4},data={}}
M.dead119(S,car,.02);M.dead119(S,car,.02);assert(#sent==1);for i=1,60 do M.dead119(S,car,.02) end;assert(#sent==2)
mode={"run",0,0};M.dead119(S,car,.02);for i=1,99 do M.dead119(S,car,.02) end;assert(#sent==3)
M.dead119({job={ticket=4},data={}},car,.02);assert(#sent==3)
-- Run those commands against an engine shaped like the game's.
local started,level,clicks=0,2,0
local e={outputTorqueState=1};function e:activateStarter() started=started+1 end
function e:disable() self.isDisabled=true;self.outputTorqueState=0 end;function e:enable() self.isDisabled=false;self.outputTorqueState=1 end
powertrain={getDevice=function() return e end};electrics={values={ignitionLevel=2},setIgnitionLevel=function(v) electrics.values.ignitionLevel=v end,setLightsState=function() end}
obj={queueGameEngineLua=function() clicks=clicks+1 end}
local function put(...) loadstring(string.format(keyLua,...))() end
put("dead",0,0);e:activateStarter();assert(started==0 and clicks==0 and e.isDisabled and electrics.values.ignitionLevel==0)
put("click",0,0);e:activateStarter();assert(started==0 and clicks==1)
put("crank",0,0);e:activateStarter();assert(started==1 and not e.isDisabled and e.outputTorqueState<.01)
put("run",.125,1);assert(e.fastIgnitionErrorChance==.125 and e.outputTorqueState==.82)
put("run",0,0);e:activateStarter();assert(started==2 and e.outputTorqueState==1 and e.fastIgnitionErrorChance==0)
local V={};V.__index=V;function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end;V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(_,b) return b end;function V:length() return math.sqrt(self.x^2+self.y^2+self.z^2) end
shadetree_coach600={parkingPoint=function() return vec3(2.5,19,0) end}
local at=vec3(2.5,18,0.3);function activeVehiclesIterator() return pairs{{getID=function() return 5 end,getPosition=function() return at end}} end
S={centre=vec3(0,0,0),rot=vec3(1,1,1)};_G.S=S
do local S=S
'''+q+'''
assert(M.bayBlocked119());at=vec3(-3,19,0);assert(not M.bayBlocked119());at=vec3(2.5,19,0);S.bayCar=5;assert(not M.bayBlocked119())
end
''');print('PASS')
