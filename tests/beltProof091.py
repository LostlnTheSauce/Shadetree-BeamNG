"""Separate mechanical inputs, visible output and diagnostic proof at idle."""
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute("""
local D=dofile("mod/lua/common/stgDrives091.lua")
local E=dofile("mod/lua/common/stgBayEngine090.lua")
local function job(outer,inner)
 return {engine090={driveWear091={belt=outer,pumpBelt=inner},off={},turns={}},verifyPump=true,verifyBelt=true}
end
local clip,quiet,on,off,low,high=0,0,0,0,1,0
for i=0,719 do
 local t=i/24
 local h=E.drive(job(0,0),735,.85,t)
 assert(h.volts==14.2 and h.pump==1 and h.fan==h.pump and not h.squeal)
 local a,b=E.drive(job(91,0),735,.85,t),E.drive(job(91,0),735,.18,t)
 local p,q=E.drive(job(0,92),735,.85,t),E.drive(job(0,92),735,.18,t)
 assert(p.volts==14.2 and p.fan==p.pump and p.pump==q.pump and p.squeal==q.squeal)
 assert(a.fan==1 and b.fan==1)
 if p.squeal or a.squeal then clip=clip+1 end
 if p.pump<.2 and not p.squeal then quiet=quiet+1 end
 if a.volts<13 then on=on+1 end
 if b.volts<13 then off=off+1 end
 low=math.min(low,p.fan);high=math.max(high,p.fan)
 local _,v,s=D.ratios(0,100,1600,.9,t)
 assert(v==0 and not s)
end
assert(clip>0 and clip<160 and quiet>0 and low<.2 and high>.85 and on>off+300)
assert(not E.proof091(job(91,0),735))
assert(not E.proof091(job(0,92),735))
assert(E.proof091(job(0,0),735))
local j=job(91,0);j.verifyBelt=false;assert(E.proof091(j,735))
local v=E.drive(job(66,65),770,.85,.76)
assert(v.alt>.8 and v.fan>.8)
print(string.format('PASS 30 s, pump ratio %.2f to %.2f, charge dips loaded %.1f%% / unloaded %.1f%%, %d/%d chirp eligible',low,high,on/7.2,off/7.2,clip,720))
""")
