"""Offline dispatch tests for the isolated Shadetree session input maps."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import json

ge=Path('mod/lua/ge/extensions')
actions=json.loads((ge/'core/input/actions/shadetree800.json').read_text())
bindings={}
vm=LuaRuntime()
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for dev in ['keyboard','mouse']:
    for row in json.loads(Path(f'mod/settings/inputmaps/{dev}_shadetree800.json').read_text())['bindings']:
        assert row['action'] not in bindings
        bindings[row['action']]=row['control']
assert set(actions)==set(bindings)
for key,spec in actions.items():
    assert spec['actionMap'] in (['STGCreeper'] if key.startswith('stg160_roll') else ['First'] if key=='stg800_launch' else ['STGHands','STGSession','STGFoot'])
    for field in ('onDown','onUp','onChange'):
        if field in spec:
            vm.compile(spec[field])
            if key.startswith('stg160_roll'):
                assert bindings[key]==key[-1] and "key160('"+key[-1]+"'," in spec[field]
            elif key=='stg151_console':
                assert bindings[key]=='ctrl shift f10' and spec['actionMap']=='STGSession'
                assert field=='onDown' and 'shadetree_dev151.toggle()' in spec[field]
            else: assert key[7:] in spec[field]

fixture="""
local deliveries,maps,groups={}, {}, {}
local career=true
local live,busy,onfoot=false,false,false
local menu,paused,phone=0,0,0
local current={}
local garage,panel=current,nil
local turns,puts,picks,ends,exit=0,0,0,0,0
function getMissionFilename() return live and "west_coast_usa" or "" end
local events={}
guihooks={trigger=function(n,t)events[n]=t end}
core_input_bindings={getControlForAction=function(k) if k=="stg800_use" then return "v" end end}
core_input_actionFilter={
 setGroup=function(n,a) groups[n]=a end,
 addAction=function(f,n,v)
 assert(f==0 and groups[n])
 deliveries[n]=v end
}
local function blocked(name)
 for k,on in pairs(deliveries) do
  if on then for _,a in ipairs(groups[k]) do if a==name then return true end end end
 end
 return false
end
scenetree={findObject=function(n)
 if maps[n] then return maps[n] end
 local map={enabled=false,push=function(m) assert(not m.enabled);m.enabled=true end,pop=function(m) assert(m.enabled);m.enabled=false end}
 maps[n]=map;return map
end}
gameplay_walk={isWalking=function()return onfoot end}
shadetree_mode800={active=function()return live end,busy=function()return busy end,
 sandbox=function()return not career end,menu=function() menu=menu+1 end,
 pause=function() paused=paused+1 end,phone=function() phone=phone+1 end}
shadetree_workshop={
 input800=function()return garage,panel end,action=function(n)assert(n==0);picks=picks+1 end,
 start=function(n)turns=turns+n end,stop=function()ends=ends+1 end,
 releaseUse=function()end,putAway800=function()puts=puts+1 end,
 wheel=function(v) turns=turns+v end,
 cancel800=function()
  if garage and garage.tools then garage.tools=nil;exit=exit+1;return true end
 end,
 wheel800=function()
  if garage then garage.tools={selection=1,rows={{id=13,name='Timing light'}}};return garage.tools end
 end,
 choose=function(id) assert(id==13 and garage.tools);garage.tools=nil;return true end
}
local C=dofile('mod/lua/ge/extensions/shadetree/controls800.lua')
local function step() C.onUpdate();C.onUpdate();return C.status() end
local function tap(k,v) C.input(k,v or 1) end
"""
vm.execute(fixture+"""
local hidden,shown=0,0
local view="unicycle"
core_camera={getActiveCamName=function()return view end}
package.loaded["client/canvas"]={
 hideCursor=function()hidden=hidden+1;C.onMouseLocked(true)end,
 showCursor=function()shown=shown+1;C.onMouseLocked(false)end
}
tap("look");assert(hidden==0)
live=true;tap("look");assert(hidden==0)
onfoot=true
local function capture()
 assert(C.input("look",1) and step().look)
 assert(hidden==shown+1)
end
local function freed()
 assert(not step().look and hidden==shown)
end
capture();tap("look");freed()
capture();tap("pause");freed();assert(paused==0)
capture();C.onMouseLocked(false);freed()
C.onMouseLocked(true);tap("look");freed();C.onMouseLocked(false)
capture();panel={};freed();tap("look");freed();panel=nil
capture();current.computer=true;freed();current.computer=nil
capture();onfoot=false;freed();onfoot=true
capture();view="free";freed();view="unicycle"
capture();busy=true;freed();busy=false
capture();tap("phone");freed();assert(phone==1);phone=0
capture();tap("wheel");freed();assert(step().wheel);C.choose(0);exit=0
capture();C.onClientEndMission();assert(hidden==shown)
assert(turns==0 and picks==0)
live,onfoot,busy=false,true,false;tap("keys");assert(not events.ShadetreeKeys099)
live=true;tap("keys")
local k=events.ShadetreeKeys099
assert(k.where=="foot" and #k.groups==5 and k.groups[1].rows[1][1]=="V","rebound use key not shown")
step();assert(events.ShadetreeKeys099==k,"sheet must stay up")
local was=paused;tap("pause");assert(events.ShadetreeKeys099==false and paused==was,"Esc closes only the sheet")
onfoot=false;tap("keys");assert(events.ShadetreeKeys099.where=="car")
onfoot=true;step();assert(events.ShadetreeKeys099==false,"closes when getting out")
tap("keys");busy=true;step();assert(events.ShadetreeKeys099==false);tap("keys");assert(events.ShadetreeKeys099==false);busy=false
print("PASS walking mouse look lifecycle and input isolation")
""")
vm.execute(fixture+"""
tap("launch")
assert(menu==1 and not next(step().maps))
tap("phone");tap("pause");tap("tight");tap("use")
assert(not next(deliveries) and phone==0 and turns==0 and paused==0 and picks==0)
live=true
assert(step().maps.Session and not step().maps.Foot and not step().maps.Hands)
tap("launch");tap("phone");tap("pause");tap("tight");tap("use")
assert(menu==1 and phone==1 and turns==0 and paused==1 and picks==0)
for _,a in ipairs({"toggleMenues","recover_vehicle","recover_to_last_road","dropPlayerAtCamera","dropPlayerAtCameraNoReset","parts_selector","vehicle_selector","reset_physics","reload_vehicle"}) do assert(blocked(a),a) end
assert(not blocked("switch_next_vehicle"))
onfoot=true
assert(step().maps.Foot and step().maps.Hands and blocked("switch_next_vehicle") and C.label("use")=="V")
tap("use");tap("use",0);tap("store");tap("tight");tap("tight",0)
assert(turns==1 and picks==1 and puts==1 and ends==1)
tap("loose");tap("cycle",2)
assert(turns==2)
tap("wheel")
assert(step().wheel and events.ShadetreeWheel800.rows[1].id==13 and not step().maps.Hands)
tap("tight");tap("phone")
assert(turns==2 and phone==1)
assert(C.choose(13) and not C.choose(13))
assert(not step().wheel and step().maps.Hands and events.ShadetreeWheel800==false)
tap("wheel");tap("pause")
assert(exit==1 and paused==1)
garage.tools={}
assert(not step().maps.Hands)
tap("pause")
assert(exit==2 and paused==1)
busy=true
assert(not step().maps.Foot and not step().maps.Hands and blocked("stg353_use"))
tap("use");tap("phone")
assert(phone==1 and picks==1)
busy=false;career=false
assert(step().maps.Hands and not blocked("stg353_use"))
assert(not blocked("recover_vehicle") and not blocked("reset_physics") and not blocked("parts_selector"))
tap("wheel")
garage=nil
assert(not step().wheel and not step().maps.Hands)
live=false
assert(not next(step().maps) and not next(step().filters))
for _,active in pairs(deliveries) do assert(not active) end
live=true;career=true;garage=current;garage.tools=nil
assert(step().maps.Hands)
local down=false
ui_imgui={IsMouseDown=function(i) assert(i==1);return down end,GetIO=function()return {} end}
local binding="button1"
core_input_bindings.getControlForAction=function()return binding end
shadetree_workshop.fastener901=function()return true end
C.onUpdate(1)
local n=turns
down=true;step();assert(turns==n-1)
tap("loose");step();assert(turns==n-1,"one turn per physical edge")
down=false;step();assert(not C.status().held.loose)
binding="button2";down=true;step();assert(turns==n-1,"respect remapped RMB")
step();C.onClientEndMission()
assert(not next(C.status().maps) and not next(C.status().filters))
print("PASS session control isolation, bindings, radial, modal transitions, release, career locks and sandbox")
""")

vm.execute(fixture+"""
live=true;onfoot=true
shadetree_posture155={key160=function() end,release=function(s) s.posture155=nil end}
garage={under={lift='post'}}
assert(not step().maps.Creeper)
garage.posture155={roll={}}
assert(step().maps.Creeper)
tap("pause")
assert(not step().maps.Creeper and not garage.posture155 and paused==0)
garage.posture155={roll={}}
assert(step().maps.Creeper)
live=false
assert(not step().maps.Creeper)
print("PASS creeper control map is conditional and releases on pause and session end")
""")
