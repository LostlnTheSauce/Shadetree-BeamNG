"""Audio cue dispatch, cleanup, distance, engine state and asset integrity."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import wave
import numpy as np
vm=LuaRuntime()
vm.globals().f=vm.execute(Path('mod/lua/ge/extensions/shadetree/foley805.lua').read_text())
vm.execute("""
local played={}
local d=0
local p=setmetatable({},{__sub=function() return {length=function() return d end} end})
core_camera={getPosition=function() return p end}
local s={id=34,data={tool=1},centre=p}
assert(not f.event(s,'page'))
Engine={Audio={playOnce=function(group,path,props)
 assert(group=='AudioGui' and props.volume>0 and props.volume<=.4)
 local key=assert(path:match('bay805(%a+)%.wav'))
 played[key]=(played[key] or 0)+1
end}}
f.motor(34,550,165,170)
for i=1,90 do f.motor(34,730,166,166);f.update(s,.125) end
assert(not played.cool and not played.ballast and played.road)
for i=1,60 do f.update(s,.125) end
assert(played.cool>0)
f.stop()
played={}
d=12;f.motor(34,880,190,190);f.update(s,20);assert(not next(played))
d=0;f.stop();s.radio=true;f.motor(34,780,90,114);f.update(s,9);assert(not next(played))
f.motor(35,780,190,190);f.update(s,10);assert(not next(played))
f.stop();f.update(nil,.02)
s.carry={kind=2};assert(f.action(s,0,nil) and played.casting)
s.carry=nil;s.data.cargo700={items={{k='pan',slot=0}}}
assert(f.action(s,0,nil) and played.tin)
assert(not f.action(s,0,'pan'))
assert(f.action(s,1,nil) and played.pawl)
s.data.tool=2;assert(not f.action(s,-1,nil))
assert(not f.event(s,'invalid'))
assert(f.event(s,'page') and f.event(s,'drawer'))
for k,v in pairs({nut='fastener',seal1='soft',carb='alloy'}) do
 assert(f.event(s,'part',k) and played[v])
end
""")
files=list(Path('mod/art/shapes/shadetree_grant').glob('stg_s5bay805*.wav'))
assert len(files)==16
for path in files:
    with wave.open(str(path)) as wav:
        assert wav.getparams()[:3]==(1,2,44100)
        pcm=np.frombuffer(wav.readframes(wav.getnframes()),dtype='<i2')
        assert 0==pcm[0]==pcm[-1] and 1000<np.std(pcm) and np.max(abs(pcm))<30000
print('PASS 16 dispatch/PCM assets, warm shutdown, distance, mute and fallback')
