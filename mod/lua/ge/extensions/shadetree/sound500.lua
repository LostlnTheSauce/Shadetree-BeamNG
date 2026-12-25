-- GE one-shot cues only. Engine audio and throttle remain native BeamNG.
local M={}
local gains={panel=.28,carton=.29,sand=.19,slip=.17,bang=.44,lift=.26,air=.29,spray=.19,exhaust=.14,relief130=.19}
function M.play(k,volume,pitch)
 if not gains[k] or not Engine or not Engine.Audio or not Engine.Audio.playOnce then return false end
 local level=math.max(0,math.min(.72,tonumber(volume) or gains[k]))
 local rate=math.max(.62,math.min(1.65,tonumber(pitch) or 1))
 return pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5"..k..".wav",{volume=level,pitch=rate})
end
return M
