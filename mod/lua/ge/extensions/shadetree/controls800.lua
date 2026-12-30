-- Shadetree session controls. Never rewrite native bindings or clear another mod's blocks.
local M={}
local maps,filters={},{}
local wheel
-- Hand feel: held keys, press debounce and a settle window after menus or busy work
-- so a click or scroll that closed one thing never lands on the next job.
local held,pressed,last={}, {}, {}
local now,settle,opened,scrolled,gated=0,-1,-1,-1,false
local PRESS,SETTLE,REOPEN,STEP=.12,.25,.15,.04
local defaults={launch="ctrl shift f8",phone="shift p",keys="f1",pause="escape",use="e",store="g",wheel="tab",tight="button0",loose="button1",cycle="zaxis",
 look="alt g",leanQuick="q",sizeWheel="alt zaxis",
 -- 1000 shortcuts sit on alt: bare H, C, T, R, X and brackets belong to horn, camera, chat, reset and sim speed.
 lean="alt j",inspect="alt i",bigger="alt rbracket",smaller="alt lbracket",hands="alt h",combo="alt c",torque="alt v",nextTool="alt r",nmDown="alt n",nmUp="alt m",drop="alt x"}
local names={button0="LMB",button1="RMB",zaxis="SCROLL",escape="ESC",lbracket="[",rbracket="]"}
-- 1000 shortcuts route to the workshop sandbox as {cmd,delta}.
-- Tool and dial keys emit discrete down events. Keep the longer guard
-- on irreversible actions such as dropping a carried part.
local repeatable111={bigger=true,smaller=true,nmUp=true,nmDown=true,nextTool=true}
local shortcuts={lean=true,inspect=true,bigger={"size",1},smaller={"size",-1},hands={"hands",1},combo={"combo",1},
 torque={"torque",1},nextTool={"nextTool",1},nmDown={"adjustTorque",-1},nmUp={"adjustTorque",1},drop={"drop",1}}
local function action(k)
 if k=="sizeWheel" then return "stg111_cycle" end
 return (shortcuts[k] and "stg1000_" or "stg800_")..k
end
function M.label(k)
 local v=core_input_bindings and core_input_bindings.getControlForAction(action(k)) or defaults[k] or k
 local t={}
 for w in v:gmatch("%S+") do t[#t+1]=names[w] or w:upper() end
 return table.concat(t," ")
end
function M.labels()
 local t={}
 for k in pairs(defaults) do t[k]=M.label(k) end
 return t
end
-- Substitution is single-pass, so rebound keys never translate twice.
function M.help130(text,keys)
 if type(text)~="string" then return text end
 keys=keys or M.labels()
 local replacements={}
 local function key(id,default)
  replacements[#replacements+1]=keys[id] or default
  return "\1"..#replacements.."\1"
 end
 local aliases={["Shift P"]="phone",["Alt J"]="lean",["Alt I"]="inspect",["Alt C"]="combo",["Alt G"]="look",
  ["Alt R"]="nextTool",["Alt V"]="torque",["Alt Scroll"]="sizeWheel",["Alt H"]="hands",["Alt X"]="drop"}
 text=text:gsub("Alt N / M",function() return key("nmDown","Alt N").." / "..key("nmUp","Alt M") end)
 for token,id in pairs(aliases) do
  text=text:gsub("%f[%a]"..token.."%f[%A]",function() return key(id,token) end)
 end
 local labels={E="use",K="use",U="loose",RMB="loose",O="tight",LMB="tight",Tab="wheel",Esc="pause"}
 text=text:gsub("%f[%a](%a+)%f[%A]",function(token)
  if labels[token] then return key(labels[token],token) end
 end)
 return (text:gsub("\1(%d+)\1",function(i) return replacements[tonumber(i)] end))
end
local blocked={
 Session={"toggleMenues","toggle_help"},
 Lean140={"toggleShifterMode"},
 Text099={"toggleUi"},
 Look140={"triggerAction0"},
 Foot={"switch_next_vehicle","toggle_minimap","toggleRadialMenuMulti"},
 Career={"vehicle_selector","parts_selector","vehicledebugMenu","dropPlayerAtCamera","dropPlayerAtCameraNoReset",
  "recover_vehicle","recover_vehicle_alt","recover_to_last_road","reload_vehicle","reload_all_vehicles","loadHome",
  "saveHome","reset_all_physics","reset_physics","toggleRadialMenuSandbox","toggleRadialMenuFavorites",
  "toggleRadialMenuMulti","toggleRadialMenuPlayerVehicle","toggleBigMap","editorToggle","objectEditorToggle","editorSafeModeToggle"},
 Overlay={"stg353_socket","stg353_reach","stg353_workmenu","stg353_use","stg353_tighten","stg353_loosen","stg353_pick","stg353_zoom",
  "stg353_catalog","stg353_manual","stg353_lift","stg353_orbit","stg353_wheel","toggleWalkingMode",
  "triggerAction0","triggerAction1","triggerAction2","toggleRadialMenuMulti","switch_next_vehicle","switch_previous_vehicle"}
}
-- A popped map or closed session may swallow the native key up, so release here.
local function release(k)
 local was=held[k];held[k]=nil
 local W=shadetree_workshop
 if not was or not W then return end
 if k=="use" then W.releaseUse() else W.stop(k=="tight" and 1 or -1) end
end
local function map(key,on)
 local name="STG"..key.."ActionMap"
 local am=scenetree.findObject(name)
 if not am then maps[key]=nil;return end
 if on then
  if not maps[key] or not am.enabled then am:push();maps[key]=true end
 elseif maps[key] then
  am:pop();maps[key]=nil
  if key=="Hands" and shadetree_workshop then shadetree_workshop.stop();shadetree_workshop.releaseUse() end
 end
end
local function block(key,on)
 local F=core_input_actionFilter
 if not F then return end
 if (filters[key]==true)==on then
  -- A vehicle switch or reload may have invalidated the native filter.
  if not on or not F.getBlockedActions then return end
  local list=F.getBlockedActions()[0]
  if list and list[blocked[key][1]] then return end
 end
 local group="shadetree800_"..key
 if on then F.setGroup(group,blocked[key]) end
 filters[key]=on or nil
 F.addAction(0,group,on)
end
-- 0.99: every key on one screen, as the player has them bound right now. It
-- takes no input, so a key can be tried while its line is in view.
local sheet099
local function closeKeys()
 if sheet099 then sheet099=nil;guihooks.trigger("ShadetreeKeys099",false) end
end
local function keyLabel(id,fallback)
 local v=core_input_bindings and core_input_bindings.getControlForAction and core_input_bindings.getControlForAction(id)
 if type(v)~="string" or v=="" then v=fallback end
 if not v then return "Not set" end
 local t={}
 for w in v:gmatch("%S+") do t[#t+1]=names[w] or w:upper() end
 return table.concat(t," ")
end
function M.keySheet099(where)
 local L=M.label
 return {where=where,close=L("keys"),groups={
  {id="foot",name="Your hands",rows={
   {L("use"),"Pick up, fit, set down, open"},
   {L("cycle"),"Turn a bolt. Down loosens, up tightens"},
   {L("cycle"),"Rotate the part you are holding"},
   {L("store"),"Drop the part or put the tool away"},
   {L("drop"),"Drop what you are holding"},
   {L("inspect"),"Hold to inspect. Scroll turns the part"},
   {L("tight"),"Inspecting   /   Spin, tilt, zoom"},
   {L("loose"),"Inspecting   /   Compare with loose part"},
   {L("hands"),"Empty hands"}}},
  {id="foot",name="Tools",rows={
   {L("wheel"),"Toolbox: tools, sizes, jobs, lights"},
   {L("sizeWheel"),"Bigger or smaller socket"},
   {L("nextTool"),"Next tool you own"},
   {L("combo"),"Wrench"},
   {L("torque"),"Torque wrench"},
   {L("nmDown").."  /  "..L("nmUp"),"Torque setting down or up"}}},
  {id="foot",name="Getting around",rows={
   {L("leanQuick"),"Lean over the engine, or stand back"},
   {L("look"),"Look around without holding the mouse"},
   {keyLabel("toggleWalkingMode","f"),"Get in or out of the car"},
   {"W A S D","Roll, when you are on the creeper"},
   {L("pause"),"Off the creeper, back, or pause"}}},
  {id="car",name="In the car",rows={
   {keyLabel("stg151_console","ctrl shift f10"),"Developer console (solo)"},
   {keyLabel("stg353_gauges","ctrl shift x"),"Engine gauges on or off"},
   {keyLabel("stg353_timer","ctrl shift j"),"Quarter-mile timer, stopped"},
   {keyLabel("stg353_rollers","alt k"),"Chassis dyno, parked on the rollers"},
   {keyLabel("stg353_spray","alt b"),"Hold for nitrous, if fitted"},
   {keyLabel("stg700_assist","alt y"),"Call the flatbed, press twice"}}},
  {id="any",name="Any time",rows={
   {L("keys"),"This list"},
   {L("phone"),"Phone: map, messages, tow, bank"},
   {L("pause"),"Pause, save or quit"}}}
 }}
end
local function showKeys(mode)
 if sheet099 then closeKeys();return true end
 if not mode or mode.busy() then return false end
 sheet099=gameplay_walk and gameplay_walk.isWalking() and "foot" or "car"
 guihooks.trigger("ShadetreeKeys099",M.keySheet099(sheet099))
 return true
end
local function clearWheel()
 if not wheel then return end
 wheel=nil;settle=now+SETTLE
 guihooks.trigger("ShadetreeWheel800",false)
end
-- Reopen the radial on the last tool picked for the same kind of work.
local function recall(w)
 local id=last[w.mode or "bench"]
 if not id or (w.selection or 1)~=1 then return end
 for i,row in ipairs(w.rows) do if row.id==id then w.selection=i;return end end
end
local function state()
 local mode=shadetree_mode800
 if not mode or not mode.active() then return end
 return mode
end
local function walking()
 return gameplay_walk and gameplay_walk.isWalking() or false
end
-- Request native relative camera input, never a synthetic RMB press (loosen).
-- Only release a lock we acquired. Never recapture after the OS unlocks it.
local lookCanvas,mouseLocked
local light140,mouseUse140,mouseStore140
local function bound(k)
 if core_input_bindings and core_input_bindings.getControlForAction then
  return core_input_bindings.getControlForAction(k)
 end
end
-- The headlamp standing and on the creeper. Under the car the work is close
-- enough for the standing lamp to bleach zinc bolt heads. No ray cast: the
-- lamp keeps a fixed offset and never reacts to what the player looks at.
local LAMP={ahead=.26,up=.065,power="2.6"}
local CLOSE={ahead=.09,up=.02,power="1.5"}
local close150,blend150=false,0
local function lampOff()
 if light140 then
  local o=scenetree.findObjectById(light140)
  if o and o:getName()=="STG353_headlamp140" then o:delete() end
  light140=nil
 end
end
local function lightStep()
 if not light140 then return end
 local o=scenetree.findObjectById(light140)
 if not o or o:getName()~="STG353_headlamp140" then light140=nil;return end
 local ahead=LAMP.ahead+(CLOSE.ahead-LAMP.ahead)*blend150
 local up=LAMP.up+(CLOSE.up-LAMP.up)*blend150
 o:setPosition(core_camera.getPosition()+core_camera.getForward()*ahead+vec3(0,0,up))
end
-- The offset follows the creeper camera down. Brightness is written once per
-- change. Tracked with the lamp off too, so it switches on right for the pose.
local function lampPosture(on,dt)
 local step=math.min(tonumber(dt) or 0,.05)*4
 blend150=on and math.min(1,blend150+step) or math.max(0,blend150-step)
 if on==close150 then return end
 close150=on
 local o=light140 and scenetree.findObjectById(light140)
 if o and o:getName()=="STG353_headlamp140" then o:setField("brightness",0,(on and CLOSE or LAMP).power) end
end
local function switchLamp()
 if light140 then lampOff();return true end
 local o=createObject("PointLight")
 if not o then return false end
 o:registerObject("STG353_headlamp140")
 scenetree.MissionGroup:addObject(o)
 light140=o:getID()
 o:setField("brightness",0,(close150 and CLOSE or LAMP).power)
 o:setField("radius",0,"2.35")
 o:setField("color",0,"0.92 0.97 1 1")
 o:setField("castShadows",0,"0")
 lightStep()
 return true
end
local function stopLook()
 local canvas=lookCanvas
 if not canvas then return end
 lookCanvas=nil
 if mouseUse140 then release("use") end
 mouseUse140,mouseStore140=nil,nil
 canvas.showCursor()
end
M.lamp151=switchLamp
function M.onMouseLocked(locked)
 mouseLocked=locked
 if not locked then stopLook() end
end
local function canLook(s,panel)
 if panel or wheel or not core_camera or core_camera.getActiveCamName(0)=="free" then return false end
 return not (s and (s.tools or s.computer or s.supplies or s.orbit or s.measure or s.bench900 or s.diagnosis and not s.diagnosis.physical or s.inspect806 or s.spray or s.transfer and not s.rear1000))
end
local function toggleLook(mode,quiet)
 if lookCanvas then stopLook();return true end
 if not mode or mode.busy() or not walking() or not shadetree_workshop or mouseLocked then return false end
 if not canLook(shadetree_workshop.input800()) then return false end
 local canvas=require("client/canvas")
 if not canvas or not canvas.hideCursor or not canvas.showCursor then return false end
 lookCanvas=canvas
 canvas.hideCursor()
 if lookCanvas and not quiet then
  local hints=bound("stg800_tight")=="button0" and bound("stg800_loose")=="button1" and "LMB   Interact     RMB   Put away     " or ""
  require("stgSay193").say("Mouse look     "..hints..M.label("pause").."   Release",3,"stgLook")
 end
 return lookCanvas~=nil
end
local function background()
 return Engine and Engine.isProgramFocused and Engine.isProgramFocused()==false
end
local function refresh(off,dt)
 now=now+(tonumber(dt) or 0)
 local mode=not off and state()
 if not mode then lampOff();close150,blend150=false,0;stopLook();release("use");release("tight");release("loose");gated=false end
 if not mode and not next(maps) and not next(filters) and not wheel then return end
 local W=shadetree_workshop
 local s,panel
 if mode and W then s,panel=W.input800() end
 local session=not not mode
 local busy=session and (mode.busy()==true or (shadetree_dev151 and shadetree_dev151.opened()==true) or false)
 local foot=session and walking() and not busy
 if sheet099 and (not session or busy or (walking() and "foot" or "car")~=sheet099) then closeKeys() end
 if wheel and (not s or wheel~=s.tools or not foot) then
  if s and wheel==s.tools then W.cancel800() end
  clearWheel()
 end
 local menu=not not (panel or (s and (s.tools or s.computer or s.supplies)))
 -- Alt-Tab can swallow native key-up events without closing the workshop.
 -- Keep the session and equipment, release only momentary inputs and look.
 local unfocused=foot and background()
 local free=foot and not menu and not unfocused
 if unfocused then
  if s and s.inspect105 and shadetree_wrench105 then shadetree_wrench105.press(s,"inspect",false) end
  if wheel and wheel.picker and wheel.picker.view140 then
   wheel.picker.view140.look=false
   wheel.picker.view140.inspect=false
  end
 end
 if s and not walking() and s.posture155 and shadetree_posture155 then
  -- The old unicycle camera may never update again after getting in.
  shadetree_posture155.release(s)
 end
 if lookCanvas and (not free or not canLook(s,panel)) then stopLook() end
 if light140 and (not session or not walking() or not s) then lampOff() end
 lampPosture(not not (s and s.posture155 and s.posture155.roll),dt)
 local lifting=not not (s and s.hoist140)
 local gate=busy or wheel~=nil or menu or lifting
 if gated and not gate then settle=now+SETTLE end
 gated=session and gate
 if shadetree_wrench105 and (not foot or menu or not s or lifting) then shadetree_wrench105.release(s) end
 if not (free and s) or lifting then mouseUse140,mouseStore140=nil,nil;release("use");release("tight");release("loose") end
 block("Session",session)
 block("Career",session and not mode.sandbox())
 block("Foot",foot)
 -- Alt U hides every label, next to the U that turns a wrench. It can only
 -- bring them back here.
 block("Text099",foot and s~=nil and not (ui_visibility and ui_visibility.getCef and not ui_visibility.getCef()))
 -- Never swallow a custom shifter or trigger control. This guard applies only
 -- when both actions still share their original key in a walking workshop.
 block("Lean140",free and s~=nil and bound("stg800_leanQuick")=="q" and bound("toggleShifterMode")=="q")
 block("Look140",lookCanvas~=nil and free and s~=nil and bound("stg800_tight")=="button0" and bound("triggerAction0")=="button0")
 block("Overlay",busy or wheel~=nil or lifting)
 map("Session",session)
 map("Foot",foot)
 map("Hands",free and (s~=nil or (shadetree_fuel210 and shadetree_fuel210.selecting() or false)))
 local roll=free and s and s.posture155 and s.posture155.roll
 if maps.Creeper and not roll and shadetree_posture155 then shadetree_posture155.key160() end
 map("Creeper",roll~=nil and roll~=false)
end
-- A walking camera or a vehicle trigger can consume the mouse binding.
-- Only recover a fresh, unmodified default RMB press aimed at a fastener.
local right901,recovered901
-- The walking camera can consume zaxis. Check once, after action dispatch.
-- A native event owns the entire frame, including bursts of multiple notches.
local wheelSent=false
local function sizeWheel(W,s,z)
 if s and s.inspect105 and (s.hand or s.grip10 or s.carry or s.crank060) and not s.computer and not s.supplies and W.sandbox1000 then
  return W.sandbox1000("scroll",z>0 and 1 or -1)==true
 end
 if not s or s.bare10 or s.hand or s.grip10 or s.carry or s.computer or s.supplies or not W.sandbox1000 then return false end
 return W.sandbox1000("size",z>0 and 1 or -1)==true
end
function M.onPreRender()
 lightStep()
 local sent=wheelSent
 wheelSent=false
 if sent or not maps.Hands or wheel or now<settle or background() or not ui_imgui or not core_input_bindings then return end
 local io=ui_imgui.GetIO()
 local z=tonumber(io.MouseWheel) or 0
 if z==0 or io.WantCaptureMouse or io.WantTextInput or io.KeyShift or io.KeyCtrl or io.KeySuper then return end
 local mode=state()
 if not mode or mode.busy() or not walking() then return end
 local W=shadetree_workshop
 if not W or not W.sandbox1000 then return end
 local s,panel=W.input800()
 if panel or s and (s.tools or s.computer or s.supplies) then return end
 local actionName=io.KeyAlt and "stg111_cycle" or "stg800_cycle"
 local expected=io.KeyAlt and "alt zaxis" or "zaxis"
 if core_input_bindings.getControlForAction(actionName)~=expected then return end
 if not io.KeyAlt and W.fuelInput210 and shadetree_fuel210 and shadetree_fuel210.selecting() and W.fuelInput210("cycle",z) then return end
 if not s then return end
 if s.hoist140 and shadetree_gantry140 and not io.KeyAlt then return shadetree_gantry140.control350(s,"cycle",z) end
 if gated then return end
 if io.KeyAlt then return sizeWheel(W,s,z) end
 -- Re-pick at the current camera ray even before the next HUD frame.
 -- wheelFallback accepts real hardware only, never a lift, a store or a buy.
 if s.contact111=="card" or s.diagnosis or s.bench900 then return end
 W.sandbox1000("wheelFallback",z>0 and 1 or -1)
end
function M.onUpdate(dt)
 refresh(false,dt)
 local im=ui_imgui
 if not maps.Hands or not im or not im.IsMouseDown then right901=nil;recovered901=nil;return end
 local down=im.IsMouseDown(1)
 local edge=right901==false and down
 right901=down
 if not down then
  if recovered901 then release("loose");recovered901=nil end
  return
 end
 if lookCanvas or not edge or held.loose or held.tight or held.use or wheel or gated or now<settle or not core_input_bindings then return end
 local io=im.GetIO()
 if io.WantCaptureMouse or io.KeyShift or io.KeyCtrl or io.KeyAlt or io.KeySuper then return end
 if core_input_bindings.getControlForAction("stg800_loose")~="button1" then return end
 local W=shadetree_workshop
 if W and W.fastener901 and W.fastener901() then
  M.input("loose",1);recovered901=held.loose
 end
end
function M.onClientEndMission() refresh(true);mouseLocked=nil;wheelSent=false end
M.onExtensionUnloaded=M.onClientEndMission
function M.status()
 local enabled,bindings={},{}
 for key in pairs(maps) do
  local am=scenetree.findObject("STG"..key.."ActionMap")
  enabled[key]=am and am.enabled or false
 end
 if core_input_bindings then
  for k in pairs(defaults) do bindings[k]=core_input_bindings.getControlForAction(action(k)) or false end
 end
 return {maps=maps,filters=filters,wheel=wheel~=nil,labels=M.labels(),enabled=enabled,bindings=bindings,
  held=held,settling=now<settle,look=lookCanvas~=nil,light=light140~=nil}
end
-- Saving only the open toolbox state avoids recapturing after a map change,
-- another overlay or a focus loss during ordinary walking.
local function resumeView(view,s)
 if not view or not s or not walking() or s.tools or s.computer or s.supplies or background() then return end
 local W=shadetree_workshop
 local session,panel=W.input800()
 local mode=state()
 if s~=session or panel or not mode or mode.busy() then return end
 if shadetree_wrench105 then
  if view.lean and not s.lean105 then shadetree_wrench105.press(s,"lean",true) end
  if view.inspect then shadetree_wrench105.press(s,"inspect",true) end
 end
 if view.look and not lookCanvas then toggleLook(mode,true) end
end
function M.choose(id)
 if not wheel or not state() then return false end
 local W=shadetree_workshop
 local s=W.input800()
 local same=s and s.tools==wheel
 local view=wheel.picker and wheel.picker.view140
 local ctx=wheel.mode or "bench"
 clearWheel()
 if not same then return false end
 if not id or id==0 then
  local ok=W.cancel800()
  if ok then resumeView(view,s) end
  return ok
 end
 last[ctx]=tonumber(id)
 return W.choose(tonumber(id))
end
-- Accept only indices from the open toolbox. The tool catalog rechecks
-- ownership and size, and never purchases anything through this path.
function M.pick(kind,tool,size,setting)
 local mode=state()
 local W=shadetree_workshop
 if not mode or mode.busy() or not walking() or not W or not wheel or not wheel.picker then return false end
 local s,panel=W.input800()
 if not s or panel or s.tools~=wheel then return false end
 if kind==1 then
  local item
  for _,t in ipairs(wheel.picker.items) do if t.id==tool then item=t end end
  if not item or not item.sizes[size] or item.torque and not wheel.picker.settings[setting] then return false end
 elseif kind~=2 and kind~=3 and kind~=4 and kind~=5 and kind~=6 and kind~=7 and kind~=11 and kind~=13 then return false end
 local view=wheel.picker.view140
 clearWheel()
 W.cancel800()
 local ok
 if kind==1 then ok=W.sandbox1000("equip112",{tool=tool,size=size,setting=setting})
 elseif kind==2 then ok=W.sandbox1000("hands",1)
 elseif kind==7 then ok=switchLamp()
 elseif kind==13 then shadetree_radio900.cycle(1);ok=true
 elseif kind==11 then
  local msg
  local P=shadetree_posture155
  if P then
   if view then view.lean=false end
   if s.lean105 then shadetree_wrench105.press(s,"lean",false) end
   ok,msg=P.unstick(s)
  end
  if msg then require("stgSay193").say(msg,2,"stgView155") end
 else
  W.returnProbe()
  if kind==6 then return true end
  if kind==3 then
   if view and view.look then view.look=false;ok=true else ok=toggleLook(mode) end
  elseif kind==4 then
   if view and view.lean then
    view.lean=false
    if shadetree_wrench105 then shadetree_wrench105.press(s,"lean",false) end
    ok=true
   else ok=M.input("lean",1) end
  else
   if view and view.inspect then view.inspect=false;ok=M.input("inspect",0)
   else ok=M.input("inspect",1) end
   if s.inspect105 then require("stgSay193").say("Inspection on   /   "..M.label("pause").." to return",3,"stgInspect") end
  end
 end
 resumeView(view,s)
 return ok
end
-- Alt may remain down after toggling lean or while inspecting. The legacy Alt-click
-- shortcuts must not pick up a part or open a menu mid-turn.
function M.viewMouse111(key,value)
 if not state() or not shadetree_workshop then return false end
 local s=shadetree_workshop.input800()
 if not (s and (s.lean105 or s.inspect105)) and not (value==0 and held[key]) then return false end
 M.input(key,value)
 return true
end
local function press(key)
 held[key]=true;pressed[key]=now
end
function M.input(key,value)
 if shadetree_dev151 and shadetree_dev151.opened() then
  if key=="pause" and value~=0 then shadetree_dev151.close() end
  return true
 end
 if value~=0 and background() then return false end
 if key=="cycle" or key=="sizeWheel" then
  value=tonumber(value) or 0
  if value==0 then return false end
  -- If the base axis also fires under Alt, let only the modified binding
  -- (or its raw-wheel recovery) handle it. Never turn the fastener here.
  if key=="cycle" and ui_imgui and ui_imgui.GetIO and ui_imgui.GetIO().KeyAlt then return false end
  wheelSent=true
 end
 local mode=state()
 if key=="look" then return value~=0 and toggleLook(mode) end
 local looking=lookCanvas~=nil
 if value~=0 and lookCanvas and (key=="pause" or key=="phone") then
  stopLook()
  if key=="pause" then return true end
 end
 if key=="leanQuick" then key="lean" end
 if key=="lean" or key=="inspect" then
  local W=shadetree_workshop
  if not W or not shadetree_wrench105 then return false end
  local s,panel=W.input800()
  if key=="lean" then
   if value==0 then return false end
   if s and s.lean105 then shadetree_wrench105.press(s,key,false);return true end
  elseif value==0 then return shadetree_wrench105.press(s,key,false) end
  if mode and walking() and not mode.busy() and s and not s.hoist140 and not panel and not wheel then
   local ok=shadetree_wrench105.press(s,key,true)
   if not ok and key=="lean" then
    local rolling=s.posture155 and s.posture155.roll
    require("stgSay193").say(rolling and "Exit the creeper before leaning over the engine" or "Step closer to the engine on its stand or in the car",2,"stgLean")
   end
   return ok
  end
  return false
 end
 if key=="launch" then
  if not mode and shadetree_mode800 and (getMissionFilename() or "")=="" then return shadetree_mode800.menu() end
  return false
 end
 if not mode then held[key]=nil;return false end
 if key=="keys" then return value~=0 and showKeys(mode) end
 if key=="pause" and value~=0 and sheet099 then closeKeys();return true end
 local W=shadetree_workshop
 if value~=0 and (key=="tight" or key=="loose") and not (wheel or gated or mode.busy()) and now>=settle and walking() then
  local s,panel=W.input800()
  if s and s.inspect105 and not (panel or s.tools or s.computer or s.supplies or s.hoist140) and shadetree_bay1000 and shadetree_bay1000.inspect140 then
   if held[key] or now-(pressed[key] or -1)<PRESS then return false end
   if shadetree_bay1000.inspect140.click(s,key) then press(key);return true end
  end
 end
 -- In hands-free look, click to handle parts. Rebound buttons, legacy
 -- controls and the normal cursor camera retain their original actions.
 if key=="tight" and value==0 and mouseUse140 then
  mouseUse140=nil
  return M.input("use",0)
 elseif key=="loose" and value==0 and mouseStore140 then
  mouseStore140=nil
  return
 elseif looking and value~=0 and (key=="tight" or key=="loose") then
  if wheel or gated or now<settle or mode.busy() or not walking() then return false end
  local s,panel=W.input800()
  if not s or panel or s.tools or s.computer or s.supplies or s.hoist140 then return false end
  if key=="tight" and bound("stg800_tight")=="button0" then
   if held.use or mouseUse140 then return false end
   mouseUse140=true
   return M.input("use",1)
  elseif key=="loose" and bound("stg800_loose")=="button1" then
   if mouseStore140 or held.use then return false end
   mouseStore140=true
   return M.input("store",1)
  end
 end
 local hand=key=="use" or key=="tight" or key=="loose"
 if value==0 then
  held[key]=nil
  if key=="use" then W.releaseUse()
  elseif key=="tight" or key=="loose" then W.stop(key=="tight" and 1 or -1) end
  return
 end
 -- Key chatter: a second down without an up, or a bounce right after the last press.
 if hand and (held[key] or now-(pressed[key] or -1)<PRESS) then return false end
 if wheel then
  if key=="wheel" and now-opened<REOPEN then return true end
  if key=="wheel" or key=="pause" or key=="store" then return M.choose(0) end
  return false
 end
 local s,panel=W.input800()
 if (key=="pause" or key=="store") and s and s.posture155 and s.posture155.roll then
  if key=="store" and (s.grip10 or s.under and s.under.hand) then return W.action(0) end
  shadetree_posture155.release(s);return true
 end
 if key=="pause" then
  if not mode.busy() and W.cancel800() then return true end
  local s=W.input800()
  if s and s.posture155 and shadetree_posture155 then shadetree_posture155.release(s);return true end
  if s and (s.inspect105 or s.lean105) and shadetree_wrench105 then shadetree_wrench105.release(s);return true end
  return mode.pause()
 end
 if mode.busy() then return false end
 if s and s.hoist140 then
  if not walking() or not shadetree_gantry140 then return false end
  if key=="use" then press(key) end
  return shadetree_gantry140.control350(s,key,value)
 end
 if key=="phone" then
  if panel or (s and s.tools) then return false end
  return mode.phone()
 end
 if not walking() or panel or (s and s.tools) then return false end
 local cmd=shortcuts[key]
 if (hand or cmd or key=="cycle" or key=="sizeWheel") and now<settle then return false end
 if W.fuelInput210 and (key=="store" or key=="use" or key=="cycle") and W.fuelInput210(key,value) then
  if key=="use" then press(key) end
  return true
 end
 if shadetree_fuel210 and shadetree_fuel210.held() then return false end
 if shadetree_world700 and shadetree_world700.input400 and (key=="sizeWheel" or key=="cycle" or key=="store" or key=="wheel" or key=="combo") then
  if shadetree_world700.input400(s,W,key,value) then return true end
 end
 if key=="sizeWheel" then return sizeWheel(W,s,value) end
 if cmd then
  if now-(pressed[key] or -1)<(repeatable111[key] and .024 or PRESS) or not W.sandbox1000 then return false end
  pressed[key]=now
  return W.sandbox1000(cmd[1],cmd[2])==true
 end
 if key=="wheel" then
  local w=W.wheel800()
  if type(w)=="table" and w.rows and (#w.rows>0 or w.picker) then
   if w.picker then
    w.picker.view140={chassis=not not s.under,look=looking,lean=not not s.lean105,inspect=not not s.inspect105,light=light140~=nil,zoom=s.zoom155 or 32,low=s.posture155 and s.posture155.kind,radio=shadetree_radio900 and shadetree_radio900.mode() or 0,port=s.port155 or 3}
   end
   if lookCanvas then stopLook() end
   recall(w)
   wheel=w;opened=now
   guihooks.trigger("ShadetreeWheel800",w)
   return true
  end
  return false
 elseif key=="store" then
  if s and s.grip10 and W.sandbox1000 then return W.sandbox1000("drop",1) end
  -- An empty-handed click puts the equipped wrench away. Held parts,
  -- diagnostic tools and dedicated service modes keep their own return path.
  if s and s.rear1000 and not s.bare10 and W.sandbox1000 and
    not (s.hand or s.carry or s.fluids1000 and s.fluids1000.held or s.under and shadetree_direct1000.tied192(s) or s.coach or s.maintenance or
      s.service or s.surgery or s.shortblock or s.ignition or s.timingLight or s.diagnosis or s.spray or s.measure or s.orbit) and
    W.sandbox1000("hands",1) then return true end
  return W.putAway800()
 elseif key=="use" then
  if not s and mode.project901 and W.releaseHood901 and W.releaseHood901(mode.project901()) then return true end
  press(key)
  if s and (s.crank060 or s.tripod070 or s.roll070) then return W.action(0) end
  if s and (s.transfer or s.loft130) and shadetree_stand and shadetree_stand.handle130 then
   local id,_,putBack=shadetree_stand.handle130(s,core_camera.getPosition(),core_camera.getForward())
   if id==24 then return W.flip() end
   if id==9 then
    s.return130=putBack
    local ok=W.lift()
    s.return130=nil
    return ok
   end
  end
  return W.action(0)
 elseif key=="cycle" then
  -- A wheel rest reports zero: not a notch, and it must not restart the burst window.
  local d=tonumber(value) or 0
  if d==0 then return false end
  -- Sandbox first and unthrottled: every notch of a fast spin tightens, loosens or rotates what is held.
  if W.sandbox1000 and W.sandbox1000("scroll",d>0 and 1 or -1)==true then scrolled=now;return true end
  -- Legacy stepping mid-turn or in a fast burst would land on a different fastener.
  if s and s.hold or now-scrolled<STEP then return false end
  scrolled=now
  return W.wheel(value)
 elseif hand then press(key);return W.start(key=="tight" and 1 or -1) end
end
return M
