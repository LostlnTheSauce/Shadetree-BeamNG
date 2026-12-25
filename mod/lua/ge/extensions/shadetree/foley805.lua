-- Original finite cues only. No loop handles left attached to a closed bay.
local M={}
local levels={floor=.26,bench=.21,clamp=.20,terminal=.22,hose=.24,casting=.32,alloy=.245,fastener=.205,tin=.21,soft=.16,pawl=.19,
 drawer=.175,page=.125,cool=.087,road=.054}
local variants={1,.975,1.043,.933,1.021,.99}
local index=0
local function play(k,g,p)
 if not levels[k] or not Engine or not Engine.Audio or not Engine.Audio.playOnce then return false end
 index=index%#variants+1
 return (pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5bay805"..k..".wav",
  {volume=levels[k]*(g or 1),pitch=p or variants[index]}))
end
local kinds={"cam","head","crank","piston"}
function M.held(S)
 if not S then return end
 if S.hand then return S.hand end
 if S.carry then return kinds[S.carry.kind] end
 local tray=S.data and S.data.cargo700
 if tray and tray.items then
  for _,v in ipairs(tray.items) do if v.slot==0 then return v.k end end
 end
end
local materials={head="casting",crank="casting",iron="casting",dual="alloy",
 base="tin",lid="tin",pan="tin",cover="tin",nut="fastener",chain="fastener",
 filter="soft",ratchet="alloy",carb="alloy",sport="alloy",quad="alloy"}
function M.event(S,kind,key)
 if not S then return false end
 if kind=="part" and type(key)=="string" then
  local material=materials[key] or (key:find("seal") and "soft" or "alloy")
  return play(material,M.held(S) and .55 or 1)
 end
 return play(kind)
end
local fittings={upperHose="hose",lowerHose="hose",coolant="hose",harness="terminal",starterCable="terminal",chargeCable="terminal",positive="terminal",ground="terminal"}
function M.join220(S,kind,id)
 if kind~="service" and kind~="systems" and kind~="maintenance" then return false end
 local cue=fittings[id]
 if not cue then return false end
 return play(cue)
end
function M.action(S,delta,before)
 if not S or not S.data then return false end
 if delta==0 then
  local after=M.held(S)
  if before==after then return false end -- washer, adjustment, etc. keep their original sounds
  return M.event(S,"part",before or after)
 end
 if math.abs(delta)==1 and S.data.tool~=2 and not S.turnStop then
  return play("pawl",1,delta<0 and .91 or 1.05)
 end
 return false
end
local car,hot,age,delay,road
function M.stop()
 car,hot,age,delay,road=nil,false,0,0,8
end
M.stop()
-- The engine can stop reporting immediately after key-off. Arm the first
-- tick while still running, then defer it on every running packet.
function M.motor(id,rpm,oilF,coolF)
 if not id or not rpm or rpm<450 then return end
 car,age,delay=id,0,2.9
 hot=(oilF or 0)>=152 or (coolF or 0)>=165
end
function M.update(S,dt)
 if not dt or dt<=0 then return end
 if hot then
  age=age+dt
  if age>52 then hot=false end
 end
 if not S or not S.centre or not core_camera or not core_camera.getPosition then return end
 road=road-dt
 local tick=hot and S.id==car and age>=delay
 if road>0 and not tick then return end
 local eye=core_camera.getPosition()
 local dist=(S.centre-eye):length()
 if road<=0 then
  road=22+index*2
  if dist<9 and not S.radio then play("road",1-dist/9) end
 end
 if tick then
  delay=age+1.4+age*.24+index*.19
  local near=((S.mount or S.centre)-eye):length()
  if near<5 and not S.transfer and play("cool",(1-near/5)*(1-age/60)) and shadetree_radio900 then
   shadetree_radio900.heard("cool",1-near/5)
  end
 end
end
return M
