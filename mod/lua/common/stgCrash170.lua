-- GE side of the vehicle damage bridge. Decode only on new damage, load
-- and explicit inspection. The driving tick reads the small score table.
local C={}
local impact=extensions and require("shadetreeImpact410") or dofile("mod/lua/common/shadetreeImpact410.lua")
local function decode(v)
 if not jsonDecode or type(v)~="string" then return end
 local ok,t=pcall(jsonDecode,v)
 if ok and type(t)=="table" then return t end
end
local function window(key) return key:match("^barstow_doorglass_")~=nil end
local function legacy(k)
 return k:match("^hub[12]$") or k:match("^rearHub[34]$") or k:match("^shock[12]$") or k=="cooling" or k:match("^part_barstow_engine") or k:match("^part_barstow_oilpan")
   or k:match("^part_barstow_exhaust") or k:match("^part_barstow_fueltank")
   or k:match("^part_barstow_brace_F") or k:match("^part_barstow_taillight") or k:match("^part_barstow_quarterglass")
end
-- Older saves used one cooling bucket for the entire nose. Move the shape
-- and beam records separately, since a broken tie can span several parts.
function C.split(t)
 if not jsonEncode or not jsonDecode then return t end
 local out,changed={},false
 local function put(zone,key,v,shape)
  local rows=out[zone]
  if not rows then rows={shape={}};out[zone]=rows end
  if shape then rows.shape[key]=v else rows[key]=v end
 end
 for k,text in pairs(t) do
  if legacy(k) then
   local rows=decode(text)
   if rows then
    for key,v in pairs(rows) do
     if type(key)=="string" and key~="shape" then
      local owner,a,b=key:match("^([^:]+):[^:/]*/([^:]+):[^:/]*/([^:]+):")
      local dst=owner and owner:match("^barstow_") and legacy("part_"..owner) and impact.zone(owner,{name=a},{name=b})
      if owner=="barstow_radsupport" then dst="support" end
      local corner=tonumber(k:match("^%a+([1-4])$"))
      if owner and corner then dst=impact.link170(owner,{name=a},{name=b},corner) end
      put(dst or k,key,v)
      if dst and dst~=k then changed=true end
     end
    end
    if type(rows.shape)=="table" then
     for key,v in pairs(rows.shape) do
      local owner,n
      if type(key)=="string" then owner,n=key:match("^([^/]+)/(.+)$") end
      local dst=owner and legacy("part_"..owner) and impact.zone(owner,{name=n},{name=n})
      if owner=="barstow_radsupport" then dst="support" end
      put(dst or k,key,v,true)
     end
    end
   end
  end
 end
 if not changed then return t end
 local new={}
 for k,v in pairs(t) do
  if not legacy(k) or not decode(v) then new[k]=v end
 end
 for k,rows in pairs(out) do
  if new[k] then
   local old=decode(new[k])
   if old then
    for key,v in pairs(old) do
     if key=="shape" and type(v)=="table" then
      for node,p in pairs(v) do rows.shape[node]=p end
     elseif key~="shape" then rows[key]=v end
    end
   else return t end
  end
  local key=next(rows)
  if key~="shape" or next(rows,key) then new[k]=jsonEncode(rows) end
 end
 return new
end

-- These are game thresholds for permanent beam deformation, not impact
-- speed. Oil-pan and radiator thresholds follow the Barstow JBeam groups.
local threshold={pan=.005,cooling=.05,support=.035,mounts=.06,transmission=.06,exhaust=.06,tank=.05}
local function score(k,n,maxBend,broken)
 local limit=threshold[k] or .06
 if broken==0 and maxBend<limit then return 0 end
 local amount=math.max(0,maxBend/limit-1)
 return math.min(100,math.floor(15+math.min(58,amount*12)+math.min(20,n*2)+broken*7+.5))
end
-- The live inspector requests the same block for counts and severity.
-- Decode each unique immutable block once. Bound the cache across profiles.
local cache,bytes={},0
function C.clear() cache,bytes={},0 end
function C.read(k,text)
 -- Where the undamaged parts sat is no damage itself.
 if type(text)~="string" or k=="pose" then return end
 local cached=cache[k]
 if cached and cached[1]==text then return cached[2],cached[3],cached[4],cached[5] end
 local t=decode(text)
 if not t then return end
 local n,bent,broken,worst,cross=0,0,0,0,0
 for name,row in pairs(t) do
  if type(name)=="string" and name~="shape" and not window(name) and type(row)=="table" and type(row[2])=="boolean"
    and type(row[3])=="number" and row[3]>=0 and row[3]<1000 then
   if row[2] then broken=broken+1 elseif row[3]>=.001 then bent=bent+1 end
   if row[2] or row[3]>=(threshold[k] or .06) then n=n+1 end
   worst=math.max(worst,row[3])
   if name:match("^barstow_engine_") and name:find("barstow_radsupport/",1,true) then
    cross=math.max(cross,row[2] and 1 or row[3])
   end
  end
 end
 local severity=score(k,n,worst,broken)
 bytes=bytes+#text-(cached and #cached[1] or 0)
 if bytes>6000000 then C.clear();bytes=#text end
 cache[k]={text,severity,broken,bent,cross}
 return severity,broken,bent,cross
end
-- That note is of no use once nothing is bent any more.
function C.trim(t)
 if not t then return end
 for k in pairs(t) do if k~="pose" then return t end end
end
-- Local convention used by the developer overlay, positive x is left.
-- A door's block also carries its window. Metal and glass part ways here.
function C.cracked(text)
 local n=0
 for k,row in pairs(decode(text) or {}) do
  if type(k)=="string" and window(k) and type(row)=="table" and row[2]==true then n=n+1 end
 end
 return n
end
-- Returns the metal without its window, then only the broken window. The
-- pane keeps no shape, so it hangs from whatever frame it is fitted to.
function C.pane(text)
 local t=decode(text)
 if not t then return text,nil end
 local steel,glass={shape={}},{shape={}}
 for k,row in pairs(t) do
  if k=="shape" then
   for node,p in pairs(type(row)=="table" and row or {}) do if not window(node) then steel.shape[node]=p end end
  elseif not window(k) then steel[k]=row
  elseif type(row)=="table" and row[2]==true then glass[k]=row end
 end
 local function pack(rows)
  for k in pairs(rows) do if k~="shape" then return jsonEncode(rows) end end
 end
 return pack(steel),pack(glass)
end
-- Put a window back into the door it is fitted to.
function C.glaze(steel,glass)
 local t,g=decode(steel),decode(glass)
 if not t or not g then return steel or glass end
 for k,row in pairs(g) do if k~="shape" then t[k]=row end end
 return jsonEncode(t)
end
C.names={part_barstow_body="Body shell",frame="Frame rails",support="Radiator support",cooling="Radiator core",pan="Oil pan",
 mounts="Engine mounts",transmission="Gearbox mount",exhaust="Exhaust hangers",tank="Fuel tank",
 fan="Fan shroud",alt="Alternator bracket",battery="Battery tray"}
C.pos={support={0,1.99,.79},cooling={0,1.88,.59},pan={0,1.29,.22},mounts={0,1.32,.42},
 transmission={0,.51,.25},exhaust={.36,-1.9,.30},tank={0,-1.94,.4},frame={0,.8,.33},
 fan={0,1.75,.64},alt={.23,1.61,.73},battery={-.62,1.8,.63},hood={0,1.47,.89},
 trunk={0,-2.12,.91},bumper_F={0,2.18,.44},bumper_R={0,-2.64,.42},grille={0,2.08,.69},
 glass_F={0,.36,1.1},glass_R={0,-1.36,1.1}}
for _,s in ipairs({"L","R"}) do
 local side=s=="L" and 1 or -1
 C.pos["door_"..s]={.92*side,-.17,.77}
 C.pos["doorglass_"..s]={.8*side,-.32,1.09}
 C.pos["fender_"..s]={.83*side,1.38,.84}
 C.pos["brace_F"..s]={.51*side,.94,.88}
 C.pos["taillight_"..s]={.78*side,-2.5,.66}
 C.pos["quarterglass_"..s]={.78*side,-1,1.1}
end
for i=1,4 do
 local h={i%2==1 and .77 or -.77,i<=2 and 1.38 or -1.42,.32}
 for _,k in ipairs({"wheel","hub","rearHub","disc","drum","shock","rearShock","upper","lower","tie","spring","leaf"}) do C.pos[k..i]=h end
end
return C
