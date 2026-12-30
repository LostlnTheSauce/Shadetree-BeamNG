-- Every material file the shop models need, loaded once per level.
-- The game drops them when a level closes, so the workshop calls forget() then.
-- The game does not read art/shapes files on its own. A file missing here
-- shows its models in orange, so tests/paint180.py compares this list with
-- the folder.
local M={}
M.folder="art/shapes/shadetree_grant/"
M.files={"main","cell130","paper140","paper155","battery120","weather180","cond180chassis","cond180elec","crew100","charger184","body186"}
local done=false
function M.load()
 if done or not loadJsonMaterialsFile then return end
 for _,name in ipairs(M.files) do
  loadJsonMaterialsFile(M.folder..(name=="main" and "" or name..".").."main.materials.json")
 end
 done=true
end
function M.forget() done=false end
return M
