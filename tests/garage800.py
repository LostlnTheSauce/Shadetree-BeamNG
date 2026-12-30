"""Exercise automatic garage boundaries and station routing in the actual 5.1 module.
Harness additions live in memory and are never packaged.
"""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
lua.execute('package.path="mod/lua/common/?.lua;"..package.path')
source=Path("mod/lua/ge/extensions/shadetree/workshop.lua").read_text(encoding="utf8")
lua.execute('''
local mt={}
mt.__index=mt
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
function mt:dot(v) return self.x*v.x+self.y*v.y+self.z*v.z end
function mt:normalized() return self*(1/self:length()) end
function mt:length() return math.sqrt(self:dot(self)) end
function mt.__add(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
function mt.__sub(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
function mt.__mul(a,n) return vec3(a.x*n,a.y*n,a.z*n) end
function quatFromDir(f,z) return setmetatable({},{__mul=function(a,b) return b end}) end
shadetree_assembly={seals={}}
shadetree_mode800={active=function() return playing end}
shadetree_hands={options=function() return {rows={{id=1}},selection=1} end}
shadetree_coach600={hood=function() return 1 end,park=function() end}
playing=true
walking=true
gameplay_walk={isWalking=function() return walking end}
eye=vec3(0,2,1)
front=vec3(0,1,0)
core_camera={getPosition=function() return eye end,getForward=function() return front end}
wanted=25
be={getPlayerVehicleID=function() return wanted end}
msg=nil
guihooks={trigger=function(k,v) msg=v end}
function ui_message(text) end
v={pos=vec3(0,0,.2),speed=0,dir=front,model="barstow"}
function v:getID() return 25 end
function v:getPosition() return self.pos end
function v:getDirectionVectorUp() return vec3(0,0,1) end
function v:getDirectionVector() return self.dir end
function v:getJBeamFilename() return self.model end
function v:getVelocity() return vec3(0,self.speed,0) end
scenetree={findObjectById=function(id) if id==25 then return v end end}
files={}
function jsonReadFile(p) return files[p] end
function jsonWriteFile(p,d) files[p]=d;return true end
''')
lua.execute(source[:source.rindex('return M')]+'''
local c=vec3(0,0,0)
local r=quatFromDir(front,z)
local d={loc={ratchet=-1,base=1},tool=1}
local opens,closes=0,0
begin=function(car,garage)
 opens=opens+1
 S={id=car:getID(),centre=c,rot=r,bench=vec3(2.5,0,.9),data=d}
 record=d;activeId=S.id
 return true
end
save=function() return true end
finish=function() S=nil;closes=closes+1 end
position=function() end
local p="settings/shadetree_home800_test.json"
assert(M.open800(v,p))
assert(files[p].enabled and files[p].bench[1]==2.5)
assert(M.home800(p)==c)
assert(M.state800()==S)
local n=0
save=function() error("checkpoint attempted gameplay action") end
persist=function(data) assert(data==d);n=n+1;return true end
assert(M.autoSave800()==true and n==1)
for _,field in ipairs({"snap700","relocate700","lifting","settling","hold","flipDelay"}) do
 S[field]={}
 assert(M.autoSave800()==nil and n==1)
 S[field]=nil
end
S.spray={on=true};assert(M.autoSave800()==nil);S.spray=nil
S.maintenance={pouring=0};assert(M.autoSave800()==nil);S.maintenance=nil
panel={run={}};assert(M.autoSave800()==nil);panel=nil
S.snap700={pending=true}
assert(M.save800()==true and S.snap700.pending and n==2)
S.snap700=nil
persist=function(data) return false end
assert(M.autoSave800()==false and M.save800()==false)
persist=function() error("I/O failed") end
assert(M.autoSave800()==false and M.save800()==false)
persist=function(data) return data==d end
save=function() return true end
assert(M.wheel800().rows[1].id==1 and not msg)
assert(M.cancel800() and not M.cancel800())
S.hand="ratchet"
assert(M.putAway800() and not S.hand and d.loc.ratchet==2)
M.hint("A","K take U O Hold K Alt T UK OIL")
assert(msg.text=="E take RMB LMB Hold E TAB UK OIL",msg.text)
-- 1.1.8: Esc unhooks a connected tool but leaves it in hand. G puts it away.
shadetree_diagnosis=dofile("mod/lua/ge/extensions/shadetree/diagnosis.lua")
S.diagnosis={tool="compression",physical=true,contact="plug8",message="Dry 128",ttl=3}
assert(M.cancel800() and S.diagnosis and S.diagnosis.tool=="compression" and not S.diagnosis.contact)
assert(not M.cancel800() and S.diagnosis.tool=="compression","Esc took the tool out of hand")
S.diagnosis={tool="meter",physical=true,red092="a",black092="b"}
assert(M.cancel800() and S.diagnosis.tool=="meter" and not S.diagnosis.red092)
S.diagnosis.contact="plug1"
assert(M.putAway800() and not S.diagnosis)
playing=false
M.hint("A","K take")
assert(msg.text=="K take")
playing=true
local function pointAt(x,y,h,id)
 eye=vec3(x,y-1,h)
 assert(station800()==id)
end
pointAt(1.41,3.58,1.08,29)
pointAt(-2.61,-3.19,.94,1001)
pointAt(2.86,-4.37,1.33,15)
pointAt(.72,3.58,.99,20)
pointAt(2.34,2.68,.89,28)
eye=vec3(0,3.35,1.02)
local old=front
front=vec3(0,-1,0)
assert(station800()==801)
local count=0
function v:queueLuaCommand(cmd) assert(cmd:find("hoodLatchCoupler") and cmd:find("hoodCatchCoupler"));count=count+1 end
assert(M.releaseHood901(v) and M.releaseHood901(v) and count==2)
S.transfer={};assert(station800()==801,"engine on the stand")
local was=S.data.service
S.data.service={stage="hoist"};assert(station800()==nil,"engine over the bay");S.data.service=was;S.transfer=nil
front=old
S.hand="ratchet";assert(station800()==nil);S.hand=nil
S.truck700=true;assert(station800()==nil)
pointAt(1.41,3.58,1.08,29)
walking=false
autoBay800(1);assert(S)
S.truck700=nil
wanted=99;autoBay800(1);assert(S)
wanted=25
S.liftBase=1;autoBay800(1);assert(S)
S.liftBase=nil
S.transfer={};autoBay800(1);assert(S)
S.transfer=nil
S.diagnosis={};autoBay800(1);assert(S)
S.diagnosis=nil
refresh=.5 -- walking reset arrives as the player enters the Barstow
autoBay800(1);assert(not S and closes==1)
local _,stored,id=M.state800();assert(stored==d and id==25)
assert(M.autoSave800()==true)
refresh=.5;assert(M.autoSave800()==nil);refresh=nil
activeId=nil;assert(M.autoSave800()==nil);activeId=25
autoBay800(2);assert(not S)
walking=true
v.speed=.5;autoBay800(.1);assert(not S)
v.speed=0;v.dir=vec3(0,-1,0);autoBay800(.1);assert(not S)
v.dir=front;v.pos=vec3(7,0,.2);autoBay800(.1);assert(not S)
v.pos=vec3(0,0,.2);playing=false;autoBay800(.1);assert(not S)
playing=true;eye=vec3(22,0,1);autoBay800(.1);assert(not S)
eye=vec3(1,1,1)
autoBay800(.1);assert(S and opens==2)
autoBay800(2);assert(S and opens==2)
assert(not M.switchScenario(9))
assert(M.close800())
assert(not M.home800('settings/shadetree_home800_other.json'))
assert(M.home800(p).z==0)
-- A short hop out and back in must not leave the old BeamNG tires active.
autoBay800(2);assert(S)
S.under={}
local swap=false
shadetree_undercar={blocked=function()return "Driveshaft missing" end}
shadetree_chassis={wheelsOnly142=function()return swap end,fit=function()return swap end}
walking=false;autoBay800(.016);assert(S and not M.rebind)
walking=true;autoBay800(.016)
swap=true
assert(not M.close800(),"ordinary workshop exit must still honor the missing shaft")
walking=false;autoBay800(.016)
assert(not S and M.rebind==25 and refresh>0)
print("PASS automatic bay, protected builds, pin isolation, station routing, tool stow, prompts and wheel cancellation")
''')

