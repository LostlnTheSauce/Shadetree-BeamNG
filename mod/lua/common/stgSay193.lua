-- 1.9.3: the one message box. The bottom panel answers what the player aims at,
-- everything else goes through here. A later message with the same key replaces
-- the earlier one, so a gauge or a sound never fills the box by itself.
-- Messages say what the player notices, never the cause or the fix.
local M={}
-- mode800.lua sets M.ready when the mod loads. Without it BeamNG shows the text.
function M.say(text,seconds,key)
 if type(text)~="string" or text=="" then return false end
 if guihooks and guihooks.trigger and M.ready then
  guihooks.trigger("ShadetreeNote800",{text=text,time=seconds or 4,key=key})
 elseif ui_message then ui_message(text,seconds or 4,key) end
 return true
end
return M
