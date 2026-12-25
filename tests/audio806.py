"""Confirm 8 Hz Heartbeat dispatch through game-like camera and sound APIs."""
from pathlib import Path
import wave,struct
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.globals().Audio=vm.execute(Path("mod/lua/ge/extensions/shadetree/audio806.lua").read_text(encoding="utf-8-sig"))
def exists(path):
    assert Path("mod"+path).is_file()
vm.globals().check=exists
vm.execute("""
local distance,count,g=1,0,0
local pos=setmetatable({}, {__sub=function() return {length=function()return distance end} end})
scenetree={findObjectById=function()return {getPosition=function()return pos end}end}
core_camera={getPosition=function()return pos end}
Engine={Audio={playOnce=function(bus,k,x)
 count=count+1;check(k);g=x.volume
 assert(bus=="AudioGui" and x.volume<=.27 and x.pitch>=.68 and x.pitch<=1.86)
end}}
local d={links={vacuum=true},health={damage={}},bottom={wear=0}}
local p={lope=0,idle=650,knock=1}
local function frame(n,k)return Audio.motor(12,d,n or 720,26,190,190,p,k)end
for i=1,64 do assert(not frame()) end
assert(count==0)
p.lope=.95
assert(frame()=="roll")
local near=g
for i=1,79 do frame() end
assert(count==10)
Audio.stop();distance=10;assert(frame()=="roll" and g<near)
distance=29;Audio.stop();assert(not frame())
distance=1;Audio.stop()
assert(frame(1320)==nil and frame(2300)=="gulp")
frame(0);assert(frame(760,"cold")==nil)
p.tick=.72;assert(frame()=="lash")
d.health.damage[26]=75;assert(frame()=="rod")
d.health.damage[26]=0;d.links.vacuum=false
assert(frame()=="hiss")
Audio.stop()
""")
samples=list(Path("mod/art/shapes/shadetree_grant").glob("stg_s5beat806*.wav"))
assert len(samples)==11
for f in samples:
    with wave.open(str(f),'rb') as s:
        assert (s.getnchannels(),s.getframerate(),s.getsampwidth())==(1,44100,2)
        n=s.getnframes()
        a=struct.unpack("<%dh"%n,s.readframes(n))
        assert not a[0] and not a[-1] and 20000<max(map(abs,a))<30000
print("PASS Heartbeat PCM, distance, idle, lash, bearing, vacuum, cold and throttle")
