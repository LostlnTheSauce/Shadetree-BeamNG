"""Placement, prompt, ring and recovery caches: what they skip and what must still update."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

shop = Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf-8-sig')
wrench = Path('mod/lua/ge/extensions/shadetree/wrench105.lua').read_text(encoding='utf-8-sig')
recovery = Path('mod/lua/common/shadetreeRecovery390.lua').read_text(encoding='utf-8-sig')


def part(text, start, end):
    first = text.index(start)
    return text[first:text.index(end, first)]


VEC = """
local V={}
V.__index=V
made=0
function vec3(x,y,z) made=made+1;return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b)return vec3(a.x+b.x,a.y+b.y,a.z+b.z)end
V.__sub=function(a,b)return vec3(a.x-b.x,a.y-b.y,a.z-b.z)end
V.__mul=function(a,b)return vec3(a.x*b,a.y*b,a.z*b)end
function V:length()return math.sqrt(self.x*self.x+self.y*self.y+self.z*self.z)end
function V:normalized()return self*(1/self:length())end
function V:cross(b)return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x)end
"""

# A small scene that records every engine write.
SCENE = """
local live,nextId={},0
function createObject()
 nextId=nextId+1
 local o={id=reuse or nextId,poses=0,scales=0,hidden=false}
 function o:setField() end
 function o:registerObject() live[self.id]=self;return true end
 function o:getID() return self.id end
 function o:delete() live[self.id]=nil end
 function o:setHidden(h) self.hidden=h end
 function o:setScale(s) self.scales=self.scales+1;self.scale=s.z end
 function o:setPosRot(x,y,z,a,b,c,w) self.poses=self.poses+1;self.x,self.z,self.w=x,z,w end
 return o
end
scenetree={findObjectById=function(id)return live[id]end,MissionGroup={addObject=function()end}}
function Q(w) return {x=0,y=0,z=0,w=w or 1} end
"""

vm = LuaRuntime()
vm.execute(VEC + SCENE + "local M={fitout095={stored=function()return false end}};local link1000={};local S={objects={},shapes130={},centre=vec3(0,0,0)}\nlocal folder=''\nlocal showroom\n"
           + part(shop, "local function spawnProp(", "local function slot(") + """
spawnProp("cable")
local o=scenetree.findObjectById(S.objects.cable)
move("cable",vec3(1,0,1),Q(),1)
assert(o.poses==1 and o.scales==1)
for i=1,5 do move("cable",vec3(1,0,1),Q(),1) end
assert(o.poses==1 and o.scales==1 and S.stats805.skipped==5)
-- Sub-tolerance drift is measured from the last write, not the last call.
move("cable",vec3(1.00005,0,1),Q(),1);assert(o.poses==1)
move("cable",vec3(1.0001,0,1),Q(),1);assert(o.poses==2 and o.x==1.0001)
move("cable",vec3(1.0001,0,1),Q(.9999),1);assert(o.poses==3 and o.w==.9999)
-- The same holds for stretch, including when the pose moved in between.
move("cable",vec3(1.0001,0,1),Q(.9999),1.0003);assert(o.poses==3 and o.scales==1)
move("cable",vec3(1.2,0,1),Q(),1.0003);assert(o.poses==4 and o.scales==1)
move("cable",vec3(1.2,0,1),Q(),1.0006);assert(o.scales==2 and o.scale==1.0006)
move("cable",vec3(1.2,0,1),Q(),1.3);assert(o.scales==3 and o.scale==1.3)
-- A hidden part ignores the rocking engine. It returns at the exact pose.
move("cable",vec3(1.2,0,-500),Q(),1.3);assert(o.hidden)
local n=o.poses
for i=1,20 do move("cable",vec3(1.2+i*.01,0,-500+i*.01),Q(),1.3) end
assert(o.poses==n and o.hidden)
move("cable",vec3(1.2,0,1),Q(),1.5)
assert(not o.hidden and o.poses==n+1 and o.z==1 and o.scale==1.5)
-- A visible part moving the same small amounts must still follow.
for i=1,20 do move("cable",vec3(1.2+i*.01,0,1),Q(),1.5) end
assert(o.poses==n+21)
-- A respawned mesh starts unscaled, even if the engine reuses its id.
reuse=o.id;o:delete();spawnProp("cable")
local fresh=scenetree.findObjectById(S.objects.cable)
move("cable",vec3(1.4,0,1),Q(),1.5)
assert(fresh~=o and fresh.poses==1 and fresh.scale==1.5)
""")
print('PASS prop writes, drift, stretch, hidden parts and respawn')

vm = LuaRuntime()
vm.execute("""
local M,reading={},{}
local full,coach,time=0,0,0
local pos=setmetatable({},{__sub=function()return {length=function()return 0 end} end})
local v={getPosition=function()return pos end}
local s={centre=true,rear1000=true,bayCar=7,stats805={moved=0}}
local spawnProp,move
local shadetree_coach600={position=function()coach=coach+1 end}
shadetree_chassis={jack350={carrying=function()return false end}}
local function position(_,sim) full=full+1;time=time+sim;shadetree_coach600.position() end
""" + part(shop, "function M.place410(", "local function tick(dt,dtSim)") + """
local function frame() M.place410(s,v,.02,.02) end
for i=1,7 do frame() end
assert(full==2 and coach==7 and math.abs(time-.14)<.00001,"Bay 2 must track every frame while the shop rests")
local function awake(why,set,clear)
 local n=full
 set();frame();frame();frame()
 assert(full==n+3 and not s.rest410,why)
 clear();frame();frame()
 assert(full==n+4 and s.rest410,why.." released")
end
awake("jack",function()s.under={}end,function()s.under=nil end)
awake("drain",function()s.fluids1000={drip057={left=2}}end,function()s.fluids1000.drip057.left=0 end)
awake("engine",function()reading.rpm=650 end,function()reading.rpm=0 end)
awake("carry",function()s.carry=true end,function()s.carry=nil end)
awake("held tool",function()s.coach={}end,function()s.coach=nil end)
-- Arrival, exchange and departure each place the shop at once.
for _,id in ipairs({8,false,9}) do
 local n=full
 s.bayCar=id or nil;frame();assert(full==n+1)
 frame();assert(full==n+1)
end
-- An empty bay keeps the original rest, with no extra coach pass.
s.bayCar=nil;frame()
local n,c=full,coach
frame();assert(full==n and coach==c)
""")
print('PASS Bay 2 rest, live customer pass, jack, drain, engine, carrying and exchange')

vm = LuaRuntime()
vm.execute("""
local M,prompt800={}
local managed,now,reads=true,100,0
local bind={}
os={time=function()return now end}
local function managed800() return managed end
shadetree_controls800={label=function(k)reads=reads+1;return bind[k]end}
""" + part(shop, "local prompts800,", "function M.hint(") + """
local function original(text)
 local function L(k,f)return bind[k] or f end
 local wheel=L("wheel","TAB")
 local tags={K=L("use","E"),O=L("tight","LMB"),U=L("loose","RMB")}
 local out=text:gsub("%f[%a]Tab%f[%A]",wheel):gsub("Alt J",L("lean","Alt J")):gsub("Alt I",L("inspect","Alt I")):gsub("Alt %+ right click",wheel):gsub("Alt T",wheel):gsub("%f[%a]([KOU])%f[^%a%-]",tags):gsub("%f[%a]Q   Lean in",L("leanQuick","Q").."   Lean in")
 return out
end
local texts={"Tab   Stop or blip","K turn   /   Hold U loosen   O tighten","Alt T tools   /   Alt J lean   /   Alt I inspect",
 "Q   Lean in","Alt + right click","V8 TEST   OK   K-member   Table",""}
local function same() for _,t in ipairs(texts) do assert(prompt800(t)==original(t),t) end end
same()
local n=reads
assert(n>0)
for i=1,50 do same() end
assert(reads==n,"labels were read again inside the window")
assert(select("#",prompt800(texts[1]))==1)
-- A rebound key appears after the window, on every text.
bind={use="F",wheel="G",tight="MB4",lean="L",leanQuick="Z"}
now=102;same();assert(reads>n)
-- A clock set back must not freeze old labels.
bind={use="H"};now=50;same()
managed=false;assert(prompt800("K turn")=="K turn")
managed=true;assert(prompt800(nil)==nil and prompt800(false)==false)
""")
print('PASS prompt text, shared label window, rebinding and unmanaged text')

vm = LuaRuntime()
vm.execute(VEC + """
local eye,lines
core_camera={getPosition=function()return eye end}
local colors=0
function ColorF(r,g,b,a) colors=colors+1;return {r=r,g=g,b=b,a=a} end
debugDrawer={drawLine=function(_,a,b,c)lines[#lines+1]={a.x,a.y,a.z,b.x,b.y,b.z,c}end}
""" + part(wrench, "local circle={}", "-- Inspect siblings") + """
local function original(p,r)
 local out={}
 local v=(eye-p):normalized()
 local x=v:cross(vec3(0,0,1))
 if x:length()<.01 then x=vec3(1,0,0) else x=x:normalized() end
 local y=v:cross(x)
 local center=p+v*.018+vec3(0,0,.011)
 local last=center+x*r
 for i=1,16 do
  local a=i*math.pi/8
  local point=center+x*(math.cos(a)*r)+y*(math.sin(a)*r)
  out[i]={last.x,last.y,last.z,point.x,point.y,point.z}
  last=point
 end
 return out
end
local p=vec3(-230,602,42)
for _,e in ipairs({{.4,-.7,.5},{-.6,.1,-.3},{0,0,.8},{0,0,-.8},{.001,0,.8},{1,0,0}}) do
 eye=vec3(p.x+e[1],p.y+e[2],p.z+e[3])
 for _,r in ipairs({.017,.021}) do
  local want=original(p,r)
  lines={};ring(p,r,"tint")
  assert(#lines==16)
  for i=1,16 do
   for j=1,6 do assert(math.abs(lines[i][j]-want[i][j])<1e-9,"segment "..i) end
   assert(lines[i][7]=="tint")
  end
 end
end
local n=made
for i=1,100 do lines={};ring(p,.02,"tint") end
assert(made==n,"ring allocated points")
-- An eye on the marker must not produce NaN.
eye=p;lines={};ring(p,.02,"tint")
for _,l in ipairs(lines) do for j=1,6 do assert(l[j]==l[j]) end end
for i=1,9 do
 assert(tint(3).g==.95 and tint(0).g==.56 and tint(1).g==.29 and tint(2)==tint(1))
 assert(tint("advice").g==.51 and tint("aim").b==.80)
end
assert(colors==5)
""")
print('PASS ring geometry from six views, reused points and marker colours')

vm = LuaRuntime()
vm.execute(VEC + """
local M={}
local o={poses=0,scales=0}
function o:setScale(v) self.scales=self.scales+1;self.scale=v.x end
function o:setPosRot() self.poses=self.poses+1 end
local s={objects={held106combo=1},centre=vec3(0,0,0),data={}}
local fov=55
local turn=setmetatable({},{__mul=function(_,b)return b end})
core_camera={getPosition=function()return vec3(0,0,0)end,getQuat=function()return turn end,getFovDeg=function()return fov end}
quatFromDir=function()return {x=0,y=0,z=0,w=1}end
scenetree={findObjectById=function()return o end}
local function sightline() end
local function handTool() return "combo" end
""" + part(wrench, "function M.held106(", "return M") + """
local function frame() M.held106(s,nil,nil,.016) end
frame();assert(o.scales==1 and o.poses==1)
fov=55.001;frame();assert(o.scales==1 and o.poses==2,"the tool still follows the eye")
fov=32;frame();assert(o.scales==2 and o.poses==3 and o.scale<.6)
s.held106=nil;frame();assert(o.scales==3,"a tool change rescales")
""")
print('PASS held tool scale and full rate pose')

vm = LuaRuntime()
vm.execute(VEC + SCENE + part(recovery, "local V,abs", "local function span(") + """
local function at(x,w,l) show("cable","line390",vec3(x,0,1),Q(w),l) end
at(1,1,2)
local o=props.cable.obj
assert(o.poses==1 and o.scales==1)
for i=1,9 do props.cable.used=nil;at(1,1,2);assert(props.cable.used,"a skipped write must not retire the cable") end
assert(o.poses==1 and o.scales==1)
at(1.00005,1,2);assert(o.poses==1)
at(1.0001,1,2);assert(o.poses==2)
at(1.0001,.9999,2);assert(o.poses==3)
at(1.0001,.9999,2.0003);assert(o.scales==1)
at(1.0001,.9999,2.0006);assert(o.scales==2 and o.scale==2.0006 and o.poses==3)
at(1.5,1,2.4);assert(o.poses==4 and o.scales==3)
-- Deleted by a level change, then drawn again in the same place.
o:delete();at(1.5,1,2.4)
local fresh=props.cable.obj
assert(fresh~=o and fresh.poses==1 and fresh.scales==1)
show("cable","web390",vec3(1.5,0,1),Q(),2.4)
assert(props.cable.obj~=fresh and props.cable.obj.poses==1)
""")
print('PASS recovery cable writes, drift, stretch and recreation')
