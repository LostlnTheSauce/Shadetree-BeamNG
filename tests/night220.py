"""Assemble an isolated, same-save road and strip lab. No car spawns or warp."""
import sys
from pathlib import Path
from lupa.lua51 import LuaRuntime
def file(k): return Path("tests/"+k+".inc").read_text()
s=file("swap180").split(" local ok,err=pcall(swap)")[0]
s=s.replace("local r={}","local r={misses={},fallbacks=0,passes={}}")
s=s.replace('if T.current(d).tool=="flat" then break','if T.current(d).tool=="flat" and not S.bare10 then break')
resume='--resume' in sys.argv
if resume:
    s=s[:s.index('  tool();wing(-1)')]+'''
  for key,o in pairs(d.bay1000.items) do if o.source then saved[o.source]=key end end
  assert(saved.lid and saved.base and saved.filter)
  tool()
  if d.links.throttle then
   aim(point(.6,-.20,.44),S.pos.throttle+vec3(0,0,.010))
   use();check(not d.links.throttle,"unlink throttle")
  end
  aim(point(-.60,.24,.47),point(0,0,.066));shot("liftRetry")
  use();check(S.hand=="carb","lift center")
  lay("carb",.12)
''' +s[s.index('  turns("rail",8,-1)'):]
s+="""
 r.loaded={meter=d.meters806,cash=d.business.cash,goals=d.business.friday220}
 assert(d.business.friday220.road and d.business.cash==1230 and d.meters806>=250,"missing road test")
 commands.setGameCamera();wait(.6)
 assert(W.computer("open"));wait(.8)
 be:queueJS([[document.getElementById("shadetree-workshop").shadowRoot.querySelector('#sd5 [data-view210="friday"]').click()]])
 wait(.75);shot("reload");W.computer("close");wait(.8)
 assert(W.close800());wait(.8)
 v=m.project901();be:enterVehicle(0,v);wait(2)
 local function send(cmd) v:queueLuaCommand(cmd) end
"""
if resume:
    s=s.replace("cash==1230","cash==1380").replace(" assert(W.close800());wait(.8)","""
 commands.setFreeCamera();wait(1)
 local ok,err=pcall(swap)
 if not ok then r.swapError=tostring(err);shot("stopped");error(err) end
 commands.setGameCamera();wait(.5)
 assert(W.close800());wait(.8)""")
# Keep stop/start and workshop transitions ahead of the next driving input.
road=file("road2200")
route='   if job.path then route(job.path);wait(.75) end'
off='   if job.off then send("electrics.setIgnitionLevel(0)");wait(.8) end'
assert road.count(route)==road.count(off)==1
road=road.replace(route+'\n','').replace(off+'\n','')
road=road.replace("  for seq=1,80 do",file("heat2200")+"\n  for seq=1,170 do")
road=road.replace("   r.stuck=nil","   r.stuck=nil;attend(job)")
road=road.replace('   if job.pump then',route+'\n   if job.pump then')
s+=road.replace('   if job.save then',off+'\n   if job.save then')
s+="\nend\nlocal co="+file("swap180").split("local co=")[1]
if '--quad' in sys.argv:
    assert not resume
    s=s.replace("cash==1230","cash==1380").replace("d.loc.iron==0 and d.loc.carb==0","d.loc.dual==0 and d.loc.quad==0")
    s=s.replace('   if job.pass then pass(job.pass) end','   if job.pass then assert(not W.raisedHood180(v),"hood open");pass(job.pass) end')
if '--road' in sys.argv:
    assert '--quad' in sys.argv
    s=s[:s.index(' local S=assert(W.input800()')]+"""
 local _,d=W.state800()
 assert(d.loc.dual==0 and d.loc.quad==0 and d.business.friday220.first)
 local v=m.project901()
 local S,c,q
 local C=shadetree_controls800
 local function aim(p,b)
  local t=quatFromDir((b-p):normalized())
  core_camera.setPosRot(0,p.x,p.y,p.z,t.x,t.y,t.z,t.w);wait(.17)
 end
 """+s[s.index(' local function send(cmd)'):]
LuaRuntime().compile(s)
Path("tests/night2200.inc").write_text(s)

