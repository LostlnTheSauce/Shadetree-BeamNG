-- A panel mount breaking alone
-- cannot condemn the rails. Ignore support beams, hydros and soft restraints.
local M={}
local function rail(node)
 local name=node.name or ""
 return name:match("^s%d+[lr]*$") or name:match("^b%d+[lr]*$") or name:match("^fs%d+[lr]*$")
end
-- Classify the link by its actual knuckle and chassis nodes. The two
-- front control arms and steering share the Barstow suspension JBeam.
local function link(part,a,b,i)
 if part:find("spring") and i<3 then return "spring"..i end
 if part:find("_leaf_") and i>=3 then return "leaf"..i end
 if part:find("steering") and i<3 then return "tie"..i end
 if part=="barstow_suspension_F" and i<3 then
  local h,l=a.name or "",b.name or ""
  if not h:match("^fh") or h:match("^fh4") then h,l=l,h end
  if h:match("^fh[14]") and l:match("^fx[12]") or h:match("^fh1") and l:match("^fh4") then return "lower"..i end
  if h:match("^fh2") and l:match("^fx[34]") then return "upper"..i end
 end
end
M.link170=link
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
  if key=="radsupport" then return "support" end
  if key:match("^radiator") then return "cooling" end
  if key:match("^oilpan") then return "pan" end
  if key:match("^enginemounts") then
   return ((a.name or ""):match("^tra") or (b.name or ""):match("^tra")) and "transmission" or "mounts"
  end
  -- These are front cross-ties, not bent crankshaft beams. Their
  -- permanent shortening belongs to the core support during a pull.
  if key:match("^engine_") and ((a.name or ""):match("^ra%d") or (b.name or ""):match("^ra%d")) then return "support" end
  if key:match("^exhaust") then return "exhaust" end
  if key:match("^fueltank") then return "tank" end
  if key:match("^brace_F[LR]") then return key:sub(1,8) end
  if key:match("^taillight_[LR]") then return key:sub(1,11) end
  if key:match("^quarterglass_[LR]") then return key:sub(1,14) end
 end
 if part:match("wheel[^/]*_[FR]$") or part:match("^wheel_") or part:match("^steelwheel_") or part:match("^tire_") or part:match("^gavril_hubcap") then
  return "wheel"..((a.pos.y+b.pos.y<0 and 0 or 2)+(a.pos.x+b.pos.x>0 and 1 or 2))
 end
 if part:find("suspension") or part:find("shock") or part:find("steering") or part:find("spring") or part:find("wheel") or part:find("tire") or part:find("brake") or part:find("_leaf_") then
  local x=a.pos.x+b.pos.x
  if math.abs(x)<.12 then return end
  local i=(a.pos.y+b.pos.y<0 and 0 or 2)+(x>0 and 1 or 2)
  local hardware=link(part,a,b,i)
  if hardware then return hardware end
  if part:find("shock") or part:find("spring") then return (i<3 and "shock" or "rearShock")..i end
  if part:find("brake") then return (i<3 and "disc" or "drum")..i end
  return (i<3 and "hub" or "rearHub")..i
 end
end
M.zone=zone
-- The game reports no deformation for the beams of a wheel, however bent it
-- is. Their rest length does change, so keep what it was while straight.
local straight,whose
function M.straight180(data,car)
 if whose==data then return end
 whose,straight=data,{}
 -- Rims only. A tire gives and takes a small set without being damaged.
 local tread={}
 for _,w in pairs(data.wheels or {}) do
  for _,n in pairs(w.treadNodes or {}) do tread[n]=true end
 end
 for _,b in pairs(data.beams) do
  if b.wheelID and b.cid and not tread[b.id1] and not tread[b.id2] and (b.beamType==nil or b.beamType==0 or b.beamType==4) then
   local n=car:getBeamRestLength(b.cid)
   if type(n)=="number" and n>.03 and n<3 then straight[b.cid]=n end
  end
 end
end
-- Fitting a mount to bent metal changes its length, and the game counts that
-- as deformation. true until the car has settled, then the amount to ignore.
M.eased={}
-- Beams a rebuild broke. They are no more the driver's doing than the rest.
M.ours={}
function M.bend(car,id)
 local eased=M.eased[id]
 if eased==true then return 0 end
 local n=math.max(0,math.abs(car:getBeamDeformation(id) or 0)-(eased or 0))
 local was=straight and straight[id]
 if was and n<.001 then
  -- Against 20 cm at least: a hair on a very short beam is not a bent rim.
  n=math.abs((car:getBeamRestLength(id) or was)-was)/math.max(was,.2)
  if n<.01 then n=0 end
 end
 return n
end
-- One number that moves when any wheel takes a new set.
function M.wheels180(car)
 local n=0
 for id in pairs(straight or {}) do n=n+math.floor(M.bend(car,id)*200) end
 return n
end
function M.read(data,car)
 local hits={}
 M.straight180(data,car)
 for _,beam in pairs(data.beams) do
  if beam.cid and beam.beamType~=7 and beam.beamType~=6 and beam.beamType~=1 then
   local broken=car:beamIsBroken(beam.cid) and not M.ours[beam.cid]
   local bend=M.bend(car,beam.cid)
   -- A rim folds over a few long beams, so a few percent is a real bend.
   local rim=straight and straight[beam.cid]
   if broken or bend>(rim and .02 or .06) then
    local a,b=data.nodes[beam.id1],data.nodes[beam.id2]
    local part=(data.activeParts or {})[beam.partPath] or beam.partOrigin or ""
    local k=a and b and type(part)=="string" and zone(part,a,b)
    -- A broken window is not a bent door.
    if k and part:match("^barstow_doorglass_") then k="doorglass_"..part:sub(-1) end
    if k then hits[k]=(hits[k] or 0)+(broken and 2 or rim and math.max(1,math.floor(bend/.03)) or 1) end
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
