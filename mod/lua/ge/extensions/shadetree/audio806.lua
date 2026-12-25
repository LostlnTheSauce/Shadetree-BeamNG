-- Supplemental engine sounds, driven by the existing 8 Hz vehicle packet.
-- No sound loops or objects survive a stopped or unloaded engine.
local M={}
local min,max,ceil=math.min,math.max,math.ceil
local voice
local function clip(x) return min(1,max(0,x)) end
function M.stop() voice=nil end
M.onClientEndMission=M.stop
M.onExtensionUnloaded=M.stop
local function gain(id)
 if not (Engine and Engine.Audio and Engine.Audio.playOnce and core_camera and scenetree) then return 0 end
 local car=scenetree.findObjectById(id)
 if not car then return 0 end
 local dist=(car:getPosition()-core_camera.getPosition()):length()
 if dist>=28 then return 0 end
 return clip((28-dist)/11)/(1+.029*dist*dist)
end
local function bearing(d)
 local a=d.health and d.health.damage or {}
 local worst=max(a[75] or 0,a[76] or 0,d.bottom and d.bottom.wear or 0)
 for i=25,32 do worst=max(worst,a[i] or 0) end
 return clip((worst-35)/65)
end
function M.motor(id,d,rpm,psi,oilF,coolF,p,cue700)
 if not id or not d or not p or not rpm or rpm<450 then M.stop();return end
 if not voice or voice.id~=id or voice.d~=d then
  voice={id=id,d=d,rpm=rpm,t=0,seq={},next={}}
 end
 local v=voice
 local delta=rpm-v.rpm
 v.rpm=rpm;v.t=v.t+1
 if cue700=="cold" then v.next.roll=v.t+5;v.next.gulp=v.t+5 end
 local vol=gain(id)
 if vol<=0 then return end
 -- About twelve metres, the same reach audio700 uses.
 if vol>.19 and shadetree_radio900 then shadetree_radio900.running() end
 local function play(key,g,pitch,duration)
  if (v.next[key] or 0)>v.t then return end
  g=g*vol
  if g<.004 then return end
  local j=v.seq[key] or 0
  v.seq[key]=(j+1)%(key=="roll" and 3 or 2)
  pitch=min(1.86,max(.68,pitch))
  v.next[key]=v.t+ceil(duration*8/pitch)
  local ok=pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5beat806"..key..j..".wav",
    {volume=min(.27,g),pitch=pitch})
  if ok and shadetree_radio900 then shadetree_radio900.heard(key,vol) end
  return ok and key or nil
 end
 local speed=rpm/720
 local rod=bearing(d)
 -- Distinguish actual bearing wear from the tune's knock estimate.
 if rod>0 then
  local stress=clip(delta/250)+.5*clip((16-(psi or 25))/15)
  local k=play("rod",(.079+.119*rod)*(1+.19*stress),speed,.645)
  if k then return k end
 end
 if (p.tick or 0)>.07 then
  local k=play("lash",.083+.124*p.tick,speed,.65)
  if k then return k end
 end
 local C=shadetree_consequences1000
 local leak=C and C.leak and d.loc and C.leak(d) or d.links and d.links.vacuum==false and .25 or 0
 if leak>.03 and rpm<2200 then
  local k=play("hiss",.079*(.3+.7*clip(leak/.25))*clip((2500-rpm)/1350),.92+rpm*.000086,1.16)
  if k then return k end
 end
 if delta>180 and rpm>1100 and rpm<5600 and not cue700 then
  -- An exposed intake lets the induction transient through.
  local exposed=d.loc and d.loc.lid and d.loc.lid~=0
  local k=play("gulp",(.045+.049*clip(delta/930))*(exposed and 1.62 or 1),.83+.37*clip(rpm/4700),1.1)
  if k then return k end
 end
 local pulse=clip(p.lope or 0)*clip(((p.idle or 650)+530-rpm)/415)
 if pulse>.05 then
  return play("roll",.035+.118*pulse,speed,.986)
 end
end
return M
