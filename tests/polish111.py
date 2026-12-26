"""Verify physical shortcut routing, hover feedback, audible clicks and independent socket settings."""
from pathlib import Path
import json, wave
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
src=Path('tests/input1000.py').read_text()
vm.execute(src[src.index('local live,busy'):src.index('-- Wheel routes')]+"""
for _,key in ipairs({"bigger","smaller","nextTool","nmUp","nmDown","cycle"}) do
 for _,dt in ipairs({.08,.10,.15,.2}) do
  step(1);local n=#calls
  for i=1,6 do C.input(key,1); C.input(key,0); step(dt) end
  assert(#calls-n==6,key)
 end
end
assert(C.input("nextTool",1))
assert(not C.input("nextTool",1),"reject duplicate packet")
step(1)
assert(not C.viewMouse111("loose",1),"legacy Alt outside lean")
local sent=0
W.start=function(d)sent=sent+d;return true end
garage.lean105=true
assert(C.viewMouse111("loose",1) and sent==-1)
garage.lean105=nil
assert(C.viewMouse111("loose",0) and not C.status().held.loose)
step(1)
garage.inspect105=true
assert(C.viewMouse111("tight",1) and sent==0)
step(1);busy=true;step(1)
assert(C.viewMouse111("loose",1) and sent==0)
""")
root=Path('mod/lua/ge/extensions')
for name in ('shadetree111','shadetree_grant'):
 for v in json.loads((root/'core/input/actions'/(name+'.json')).read_text()).values():
  for key in ('onChange','onDown','onUp'):
   if key in v:vm.compile(v[key])
vm.execute("""
local T=dofile("mod/lua/ge/extensions/shadetree/tools1000.lua")
shadetree_tools1000=T
function vec3() return {} end
core_camera={getPosition=function()end,getForward=function()end}
local B=dofile("mod/lua/ge/extensions/shadetree/bay1000.lua")
local s={data={business={}}}
local d=s.data
local heard={}
shadetree_spark={sound=function(v)heard[#heard+1]=v end}
assert(T.feedback111(s,"bolt",1,3)=="fit")
assert(T.feedback111(s,"rail",1,3)=="mismatch")
-- The panel names the size it wants, on any bolt and with any tool in hand.
for _,x in ipairs({{"rail",1,"9/16 in"},{"service","fuel","5/8 in"},{"service","mount1","5/8 in"},{"shortblock","panBolt1","3/8 in"}}) do
 local fit,why=T.feedback111(s,x[1],x[2],3);assert(fit=="mismatch" and why:find("Needs "..x[3],1,true),why)
 local bare=s.bare10;s.bare10=true;fit,why=T.feedback111(s,x[1],x[2],3);s.bare10=bare
 assert(fit=="empty" and why:find("Choose a "..x[3].." wrench",1,true),why)
end
assert(T.feedback111(s,"wing","nut",3)=="hand")
assert(not B.fitting1100(s,"service","fuel"))
assert(heard[1]=="111reject" and T.current(d).size=="1/2")
assert(T.select(d,"combo","5/8"))
assert(T.feedback111(s,"service","fuel")=="fit")
assert(T.feedback111(s,"surgery","bolt4",2)=="final")
assert(T.select(d,"torque",12))
assert(T.feedback111(s,"surgery","bolt4",2)=="setting")
assert(T.select(d,"torque",90))
assert(T.feedback111(s,"surgery","bolt4",2)=="fit")
shadetree_direct1000={act=function() return true end}
assert(B.turn1100(s,{kind="surgery",id="bolt4",level=2},1))
assert(heard[2]=="111torque")
assert(T.current(d).size=="5/8" and T.current(d).torque==90)
""")
sounds=list(Path('mod/art/shapes/shadetree_grant').glob("stg_111*.wav"))
assert len(sounds)==6
for p in sounds:
 with wave.open(str(p)) as f:
  assert f.getnchannels()==1 and f.getframerate()==44100 and .05<f.getnframes()/44100<.3
print("PASS rapid shortcuts, legacy Alt, held mouse release, fit feedback, torque click and 6 sound files")
