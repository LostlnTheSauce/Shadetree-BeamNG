-- Runs once when a stopped project arrives. A panel mount breaking alone
-- cannot condemn the rails. Ignore support beams, hydros and soft restraints.
local M={}
local function rail(node)
 local name=node.name or ""
 return name:match("^s%d+[lr]*$") or name:match("^b%d+[lr]*$") or name:match("^fs%d+[lr]*$")
end
local function zone(part,a,b)
 if part=="stg120_race_F" or part=="stg120_race_R" then return "bumper_"..part:sub(-1) end
 if part=="barstow_subframe_F" or part=="barstow_body" then
  if rail(a) and rail(b) then return "frame" end
  return
 end
 local key=part:match("^barstow_(.+)")
 if key then
  if key=="tubularbumper_F" then return "bumper_F" end
  if key:match("^hood") then return "hood" end
  if key:match("^trunk") then return "trunk" end
  if key:match("^grille") then return "grille" end
  local body=key:match("^(fender_[LR])") or key:match("^(bumper_[FR])") or key:match("^(door_[LR])") or key:match("^(glass_[FR])")
  if body then return body end
  if key:match("^doorglass_") then return "door_"..key:sub(-1) end
  if key:match("^innerfender_F") then return "fender_"..key:sub(-1) end
  if key:match("^radiator") or key=="radsupport" then return "cooling" end
 end
 if part:find("suspension") or part:find("shock") or part:find("steering") or part:find("spring") or part:find("wheel") or part:find("tire") or part:find("brake") or part:find("_leaf_") then
  local x=a.pos.x+b.pos.x
  if math.abs(x)<.12 then return end
  local i=(a.pos.y+b.pos.y<0 and 0 or 2)+(x>0 and 1 or 2)
  if part:find("shock") or part:find("spring") then return (i<3 and "shock" or "rearShock")..i end
  if part:find("brake") then return (i<3 and "disc" or "drum")..i end
  return (i<3 and "hub" or "rearHub")..i
 end
end
M.zone=zone
function M.read(data,car)
 local hits={}
 for _,beam in pairs(data.beams) do
  if beam.cid and beam.beamType~=7 and beam.beamType~=6 and beam.beamType~=1 then
   local broken=car:beamIsBroken(beam.cid)
   local bend=math.abs(car:getBeamDeformation(beam.cid) or 0)
   if broken or bend>.06 then
    local a,b=data.nodes[beam.id1],data.nodes[beam.id2]
    local part=(data.activeParts or {})[beam.partPath] or beam.partOrigin or ""
    local k=a and b and type(part)=="string" and zone(part,a,b)
    if k then hits[k]=(hits[k] or 0)+(broken and 2 or 1) end
   end
  end
 end
 return hits
end
function M.send(token)
 local hits=M.read(v.data,obj)
 obj:queueGameEngineLua("if shadetree_crash410 then shadetree_crash410.receive("..obj:getId()..","..token..","..serialize(hits)..") end")
end
return M
