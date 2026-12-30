-- Garage radio, two original instrumental stations rendered by radio900.py.
-- Finite two-bar clips chained with playOnce, like audio806. Nothing loops, so a
-- clip already sent finishes (5.2 s max) and nothing new starts after leaving.
--
-- Integration (owner of workshop/modScript):
--  * load extension "shadetree_radio900" alongside the other shadetree modules
--  * call shadetree_radio900.update(S,dt) every frame with the workshop state
--    (needs S.centre; S==nil or no S.centre counts as leaving the garage)
--  * bind a key or button to shadetree_radio900.cycle(1) (or -1): off -> blues -> surf
--  * the station is saved to settings/shadetree_radio900_v1.json; M.mode() reads it
--  * stays silent while the workshop's own AM 353 (S.radio) is playing
--  * stops on onClientEndMission / onExtensionUnloaded; M.stop() for manual use
--  * aimed(S), hint(S) and use(S,delta) work the set itself. Save when use returns
--    a third value of true. am(S,dt) replaces the workshop's own AM 353 playback
--  * heard, running, captions and toggleCaptions come from stgListening095
local M={}
local L=require("stgListening095")
local file="settings/shadetree_radio900_v1.json"
local stations={
 {name="KBST 900  /  Barstow Blues",key="b",clips=6,len=2*4*60/92},
 {name="KSRF 900  /  Alder Surf",key="s",clips=8,len=2*4*60/168},
}
-- Saved decor500 volume choices, quiet to loud.
local steps={2,3,1,4}
local levels={"Normal","Background","Low","Loud"}
local mode,live,clip,wait,shop
local tail,amPreset=0,false
M.heard,M.running,M.captions,M.toggleCaptions,M.setCaptions=L.heard,L.running,L.captions,L.toggle,L.set118
local function note(s) require("stgSay193").say(s,4,"shadetree_radio900") end
function M.mode()
 if mode==nil then
  mode=0
  local ok,h=pcall(jsonReadFile,file)
  if ok and type(h)=="table" then
   if stations[h.station] then mode=h.station else amPreset=h.am==true end
  end
 end
 return mode
end
-- Leaving keeps the place in the song; re-entering picks up at the next clip.
local function leave() live,wait=nil,0 end
function M.stop() leave();clip=0 end
M.stop()
local function close() tail=0;M.stop();L.clear();shop=nil end
M.onClientEndMission=close
M.onExtensionUnloaded=close
local function tune(n,am)
 mode,amPreset=n,am==true
 local ok,saved=pcall(jsonWriteFile,file,{station=mode,am=amPreset},true)
 if not ok or saved==false then note("Radio preset could not be saved") end
 M.stop()
end
function M.cycle(d)
 -- One set plays one station. Choosing from the tool menu retunes AM 353.
 if shop and shop.radio then shop.radio=false end
 tune((M.mode()+(d or 1))%(#stations+1))
 local s=stations[mode]
 note(s and s.name or "Radio off")
 return mode,s and s.name
end
local function volume(S)
 return S.data and shadetree_decor500 and shadetree_decor500.volume(S.data) or 1
end
local function audio() return Engine and Engine.Audio and Engine.Audio.playOnce end
function M.station(S)
 if S and S.radio then return "AM 353" end
 return ({"Off","Blues","Surf"})[M.mode()+1]
end
-- Aim tolerance matches the space world700 leaves around the set above the fridge.
function M.aimed(S)
 local jug=S and S.fluids1000
 if jug and (jug.held or jug.pouring) then return false end
 if not S or not S.centre or not S.rot or S.hand or S.carry or S.grip10 or S.orbit or S.coach or S.under and shadetree_direct1000.tied192(S) or S.diagnosis
  or S.spray or S.maintenance or S.measure or S.bench900 or S.computer or S.supplies or S.tools or S.truck700 or S.road or S.test806
  or not (gameplay_walk and gameplay_walk.isWalking() and core_camera and core_camera.getForward) then return false end
 local r=L.place(S)-core_camera.getPosition()
 local f=core_camera.getForward()
 local depth=r:dot(f)
 return depth>.05 and depth<2.25 and (r-f*depth):length()<.21
end
local function setting(S)
 local t=S.data and S.data.business and S.data.business.decor500
 return t and t.stereo160 or 1
end
-- The set on the bench: the dial lights up while it plays, the pointer sits on
-- the station and the volume knob follows the setting.
local spot184={["AM 353"]=.044,Blues=.1025,Surf=.122}
local turn184={[2]=-105,[3]=-35,[1]=35,[4]=105}
function M.draw(S,spawn,move)
 if not S.loft130 or not S.rot then return end
 local on=M.station(S)
 local level=S.data and shadetree_business and setting(S) or 1
 local key=on..level..tostring(S.centre)
 if S.radio184==key and S.objects.radio118 then return end
 S.radio184=key
 local out=S.rot*vec3(1,0,0)
 local base=S.centre+S.rot*vec3(6.47,4.62,.900)
 local function at(x,y,z) return base+S.rot*vec3(y,-x,z) end
 local face=quatFromDir(out,vec3(0,0,1))
 local function put(k,m,p,q) if not S.objects[k] then spawn(k,m) end;move(k,p,q or face) end
 put("radio118","radio184",base)
 put("radioLit118","radioLit184",on=="Off" and base-vec3(0,0,40) or base)
 put("radioNeedle118","radioNeedle184",at(spot184[on] or S.needle184 or .044,-.063,.140))
 S.needle184=spot184[on] or S.needle184
 local a=math.rad(on=="Off" and -135 or turn184[level] or 0)
 put("radioVolume118","radioVolume184",at(.048,-.0585,.066),quatFromDir(out,S.rot*vec3(0,-math.sin(a),0)+vec3(0,0,math.cos(a))))
end
function M.hint(S)
 if not M.aimed(S) then return end
 local s=M.station(S)
 if s=="Off" then return "RADIO","K   Turn on" end
 return "RADIO   /   "..s,"K   Next station   /   Scroll   Volume "..levels[setting(S)]:lower()
end
-- K steps through off, AM 353, Blues and Surf. The wheel sets the saved volume.
function M.use(S,delta)
 if not M.aimed(S) then return false end
 if delta==0 then
  if S.radio then S.radio=false;tune(1)
  elseif M.mode()==0 then tune(0,true);S.radio=true;S.radioWait=0
  else tune((M.mode()+1)%(#stations+1)) end
  local s=stations[M.mode()]
  return true,S.radio and "AM 353   /   Shop shuffle" or s and s.name or "Radio off"
 end
 if M.station(S)=="Off" then return false,"Turn the radio on first" end
 if not S.data or not shadetree_business then return false end
 local old,at=setting(S),1
 for i,v in ipairs(steps) do if v==old then at=i end end
 local new=steps[math.max(1,math.min(#steps,at+(delta>0 and 1 or -1)))]
 if new==old then return true,"Radio volume   /   "..levels[new] end
 local b=shadetree_business.ensure(S.data)
 b.decor500=b.decor500 or {}
 b.decor500.stereo160=new
 return true,"Radio volume   /   "..levels[new],true
end
-- The workshop's two second AM 353 bars, from the same set and volume control.
function M.am(S,dt)
 if not S or not dt then return end
 if S.radioWait then S.radioWait=S.radioWait-dt end
 if tail>.001 or not S.radio or not S.centre or (S.radioWait or 0)>0 then return end
 S.radioBar=(S.radioBar or 0)%6+1
 S.radioWait=2+math.max(-.05,S.radioWait or 0)
 local level=L.level(S)
 if level<=0 or not audio() then return end
 tail=2
 pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_am"..S.radioBar..".wav",
  {volume=.21*level*L.duck()*volume(S)})
end
function M.update(S,dt)
 shop=S
 tail=math.max(0,tail-(dt or 0))
 L.tick(dt)
 local s=stations[M.mode()]
 if S and S.radio==nil and amPreset then S.radio=true end
 if not s or not S or not S.centre or S.radio or not dt or not audio() then
  if live then leave() end
  return
 end
 local level=L.level(S)
 if level<=0 then
  if live then leave() end
  return
 end
 if live~=s then live,wait=s,0 end
 wait=wait-math.min(dt,.25)
 if tail>.001 or wait>.001 then return end
 tail=s.len
 clip=clip%s.clips+1
 wait=s.len+math.max(-.05,wait)
 pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_r900"..s.key..clip..".wav",
  {volume=.23*level*L.duck()*volume(S)})
end
return M
