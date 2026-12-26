-- Shared listening rules: where the shop radio sits, how it fades, when it
-- gives way to an engine, and optional captions for mechanical sounds.
-- A caption describes the sound that played. It never names a part or a fault.
local M={}
local file="settings/shadetree_listening095_v1.json"
local min,max=math.min,math.max
local now,busy=0,0
local captions,shown,sent
local active={}
local words={
 rod="deep, heavy knock",lash="light, quick tick",skip="skipping beat",
 squeal="long, high squeal",chirp="short, high chirps",
 hiss="steady hiss",flange="sharp puffing",flutter="rapid metallic flutter",
 vent="loud rushing hiss",spit="sharp spit",
 labour="slow, laboured cranking",skip270="uneven cranking",cool="slow, soft pings"
}
local alias={tick="lash",rocker="lash",vacuum="hiss"}
-- Fixed order keeps the line steady when several sounds overlap.
local order={"rod","lash","skip","squeal","chirp","hiss","flange","flutter","vent","spit","labour","skip270","cool"}

-- The garage set stands on the bench beside the laptop.
function M.place(S)
 if not S or not S.centre then return end
 if not S.rot then return S.centre,14 end
 if S.loft130 then return S.centre+S.rot*vec3(6.50,4.62,1.02),22 end
 local p=vec3(-1.315,4.01,2.02)
 if shadetree_loft130 then p=p+shadetree_loft130.offset(S.centre,"counter") end
 return S.centre+S.rot*p,14
end
function M.falloff(dist,range)
 return max(0,1-dist/range)/(1+dist*.05)
end
function M.level(S)
 local p,range=M.place(S)
 if not p or not core_camera or not core_camera.getPosition then return 0 end
 return M.falloff((p-core_camera.getPosition()):length(),range)
end
-- Any engine close enough to listen to lowers the next phrase, sound or not.
-- Reacting to faults alone would give the diagnosis away.
function M.running() busy=now+1.5 end
function M.duck() return now<busy and .4 or 1 end

function M.captions()
 if captions==nil then
  captions=true
  local ok,h=pcall(jsonReadFile,file)
  if ok and type(h)=="table" and h.captions==false then captions=false end
 end
 return captions
end
function M.clear() active={};shown,sent=nil,nil end
function M.toggle()
 captions=not M.captions()
 pcall(jsonWriteFile,file,{captions=captions},true)
 M.clear()
 if ui_message then ui_message(captions and "Sound captions on" or "Sound captions off",3,"shadetree_captions095") end
 return captions
end
function M.set118(on)
 on=on==true
 if M.captions()~=on then M.toggle() end
 return on
end
local function show()
 local out={}
 for _,k in ipairs(order) do
  local h=active[k]
  if h and #out<3 then out[#out+1]=(h.faint and "Faint " or "")..words[k] end
 end
 local text=table.concat(out,"   /   ")
 if text=="" then shown=nil;return end
 if text==shown and now-sent<2 then return end
 shown,sent=text,now
 if ui_message then ui_message("Sound   /   "..text,3,"shadetree_captions095") end
end
-- level is 1 beside the source and falls with distance, like the cue itself.
function M.heard(key,level)
 key=alias[key] or key
 if not words[key] or not M.captions() then return false end
 level=tonumber(level) or 1
 if level<.05 then return false end
 local h=active[key] or {}
 h.faint=level<(h.faint and .4 or .3)
 h.ends=now+2
 active[key]=h
 show()
 return true
end
function M.tick(dt)
 if not dt or dt<=0 then return end
 now=now+min(dt,.25)
 local gone
 for k,h in pairs(active) do
  if h.ends<=now then active[k]=nil;gone=true end
 end
 if gone then show() end
end
return M
