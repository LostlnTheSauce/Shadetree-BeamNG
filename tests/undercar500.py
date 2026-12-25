"""GE interaction checks using the same aim, act, and tray positions as the workshop."""
from pathlib import Path
from xml.etree import ElementTree as ET
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
function V.__add(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
function V.__sub(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
function V.__mul(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:dot(b)return self.x*b.x+self.y*b.y+self.z*b.z end
function V:length()return math.sqrt(self:dot(self)) end
function V:normalized()return self*(1/self:length())end
function quatFromEuler()return setmetatable({},{__mul=function(a,b)return b end})end
quatFromDir=quatFromEuler
function castRayStatic()return 3 end
local eye,f=vec3(1,0,1.55),vec3(1,0,0)
core_camera={getPosition=function()return eye end,getForward=function()return f end}
function look(p) f=vec3(.6,.68,-.53):normalized();eye=p-f*.92;return eye,f end
models={}
debugDrawer={drawSphere=function() end}
function ColorF()return {}end
shadetree_workshop={hint=function(a,b)assert(b)end}
shadetree_chassis={lift=function(S,h)S.raise=h;return true,"OK" end,hubs=function()return {} end}
""")
for k in ['business','service','undercar','tools1000']:
    vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text())
vm.execute("""
local M,B=shadetree_undercar,shadetree_business
local d={service={stage='vehicle'}}
assert(M.valid(d) and not M.fault(d) and not d.business)
local c=M.ensure(d)
assert(M.valid(d) and B.valid(d) and not M.fault(d))
local S={data=d,rot=quatFromDir(),centre=vec3(0,0,0),objects={}}
local function spawn(k,m)assert(not S.objects[k]);S.objects[k]=true;models[m]=true end
local poses={}
local function move(k,p,r)assert(S.objects[k] and p.x and r);poses[k]=p end
local function refresh()
 assert(M.valid(d) and B.valid(d))
 M.position(S,spawn,move,S.rot)
end
local checks=0
local function hit(k,delta,expected)
 refresh()
 local p=assert(S.underTargets[k],"No target "..k)
 local eye,f=look(p)
 assert(M.target(S,eye,f)==k,"Masked "..k)
 M.draw(S,.3)
 local ok,msg=M.act(S,eye,f,delta or 0)
 assert(ok==(expected~=false),k.." "..tostring(msg))
 checks=checks+1
 refresh()
end
local index={}
for i,p in ipairs(M.items) do index[p.sku]=i;models[p.mesh]=true end
local function buy(s)
 local n=assert(index[s],s)
 assert(M.buy(d,n))
 refresh()
end
local function turn(k,n)
 assert(shadetree_tools1000.select(d,'combo','9/16'))
 hit(k..'Bolt1',n);hit(k..'Bolt2',n)
end
local function drive(k,n)
 local id=({shaft='strap',pressure='clamp',flywheel='crank',converter='flex'})[k]
 if not id then return end
 assert(shadetree_tools1000.select(d,'combo',id=='strap' and '1/2' or '9/16'))
 for j=1,({strap=4,clamp=6,crank=6,flex=3})[id] do hit(id..'Bolt'..j,n) end
end
local function remove(k) drive(k,-1);hit(k) end
local function fit(k)
 hit('rack_'..k);hit(k);drive(k,1)
 if k=='bell' then turn('housing',1) end
 if k=='gearbox' then turn('case',1);hit('cross');turn('cross',1) end
end
local function drop()
 hit('gearbox',0,false);hit('cross',0,false)
 turn('cross',-1);hit('cross');turn('case',-1);hit('gearbox')
 turn('housing',-1);hit('bell')
end
local function wheels(i)
 for _,j in ipairs({1,3,5,2,4})do hit("lug"..i.."_"..j) end
end
local function swap(i)
 wheels(i);hit('wheel'..i)
 assert(M.fault(d))
 hit('rack_'..(i<=2 and 'front' or 'rear'));hit('wheel'..i);wheels(i)
end
d.business.economy=true;d.business.cash=199
assert(not M.buy(d,index.gearbox3));assert(d.business.cash==199 and not c.owned.gearbox3)
d.business.cash=8200
buy("rear4");assert(d.business.cash==7610);buy('rear4');assert(d.business.cash==7610)
assert(M.toggle(S));refresh()
hit('wheel3',0,false);hit('jack');hit('lug3_1',0,false);hit('stands')
assert(not S.underTargets.post);hit('transJack');remove('shaft');fit('shaft');hit('transJack')
hit('lug3_1',-1);hit('lug3_1',-1,false);hit('lug3_1',1);assert(c.psi[3]==32)
c.wear[3]=34
swap(3)
assert(c.used.t31==34 and c.wear[3]==0)
hit('stands',0,false)
swap(4)
assert(not M.fault(d))
hit('valve4',-1);assert(c.psi[4]==31)
hit('stands');hit('jack')
assert(M.toggle(S))
refresh()
for k,p in pairs(poses) do if k=="und_jack_u5jack" then assert(math.abs(p.x-S.centre.x+2.1)<.01 and math.abs(p.y-S.centre.y+3.15)<.01,k) else assert(p.z<0,k) end end
assert(M.toggle(S))
buy('postLift1');assert(c.postLift and not M.buy(d,index.postLift1))
hit('post')
hit('gearbox',0,false);hit('transJack');hit('gearbox',0,false)
remove('shaft');hit('diff');hit('ratio')
buy('ratio373');buy('diff2')
fit('ratio');fit('diff')
drop()
c.clutchWear=52.2
for _,k in ipairs({'bearing','pressure','clutch','flywheel'}) do remove(k) end
assert(c.used.clutch1==52.2)
buy('gearbox5');buy('converter2')
fit('converter');fit('bell');fit('gearbox')
hit('post',0,false)
drop();remove('converter')
for _,k in ipairs({'gearbox2','clutch3','flywheel2','pressure2','shaft2'}) do buy(k) end
for _,k in ipairs({'flywheel','clutch','pressure','bearing','bell','gearbox','shaft'}) do fit(k) end
assert(c.clutchWear==0 and not M.fault(d))
c.broken=true;assert(M.fault(d))
remove('shaft');assert(c.staged.shaft==1)
fit('shaft')
c.broken=true
buy('shaft1');remove('shaft');fit('shaft')
hit('transJack')
assert(not M.fault(d))
hit('post')
d.business.economy=false
local ok,note=M.buy(d,index.rear5)
assert(ok and note:find("Press E at a wheel") and note:find("jack") and note:find("far end"))
refresh()
local row=M.rows(d)[index.rear5]
assert(row.tip:find("right rear wheel") and row.spec:find("Pair on rack"))
local point=S.underTargets.rack_rear
assert(math.abs(point.x-3.66)<.001 and math.abs(point.y+3.165)<.001)
hit("rack_rear");assert(S.under.part==5)
hit("rack_rear")
c.wear[3]=50
buy('rear4');assert(c.wear[3]==50)
hit('post');swap(3);assert(c.wear[3]==0)
hit('rack_rear',-1);assert(c.staged.rear==1)
swap(3);assert(c.wear[3]==34)
swap(4)
hit('post')
assert(M.toggle(S))
refresh()
assert(not M.fault(d))
for i,p in ipairs(M.items) do
 if p.k~='postLift' then assert(M.buy(d,i)) end;assert(M.valid(d) and B.valid(d))
end
assert(#d.business.journal<=40)
assert(#M.rows(d)==#M.items)
c.lugs[4]=4;assert(not M.valid(d));c.lugs[4]=5
c.owned.wrong=true;assert(not M.valid(d));c.owned.wrong=nil
c.psi[1]=0;assert(not M.valid(d));c.psi[1]=32
assert(M.valid(d))
print("Passed",checks,"chassis actions,",#M.items,"catalog SKUs")
""")
for m in vm.globals().models:
    tree=ET.parse('mod/art/shapes/shadetree_grant/stg_'+m+'.dae')
    assert tree.find('.//{*}triangles') is not None,m
print("Validated",len(list(vm.globals().models)),"models.")
