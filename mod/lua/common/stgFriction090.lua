-- A matched pair is bought and carried together. The two friction pieces
-- and the hardware retained on the backing plate have independent seats.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local function locks(c)
 return c.hardware or (c.retained and "11111" or "00000")
end
local function bit(k,n) return k=="cup" and n+3 or n end
local function secured(c,k,n)
 local mask=locks(c)
 local at=bit(k,n)
 return mask:sub(at,at)=="1"
end
function M.valid(c,rear,fitted)
 if type(c)~="table" or type(c.adjust)~="number" or c.adjust%1~=0 or c.adjust<0 or c.adjust>4 or type(c.retained)~="boolean" then return false end
 if c.hardware~=nil and (not rear or type(c.hardware)~="string" or #c.hardware~=5 or c.hardware:find("[^01]") or c.retained~=(c.hardware=="11111")) then return false end
 if c.friction~=nil and ((c.friction~=1 and c.friction~=2) or not fitted) then return false end
 if rear and (c.friction or not fitted) and locks(c)~="00000" then return false end
 return true
end
function M.problem(c,rear)
 if not c then return end
 if c.friction then return rear and "Shoe out of seat" or "Pad out of seat" end
 if not c.retained then return "Shoe springs or retainers off" end
 if c.adjust~=2 then return c.adjust<2 and "Long travel   /   Adjust to light drag" or "Back off star wheel" end
end
function M.hint(c,k,n)
 if k=="springs" or k=="cup" then
  local item=k=="cup" and "hold-down cup" or n==3 and "lower spring" or "return spring"
  return (secured(c,k,n) and "K   Release " or "K   Fit ")..item
 end
 if k=="adjust" then return "Star wheel   /   Scroll to adjust   /   K   Check drag" end
 if k=="shoe" and locks(c)~="00000" then
  local springs,cups=0,0
  for j=1,3 do if secured(c,"springs",j) then springs=springs+1 end end
  for j=1,2 do if secured(c,"cup",j) then cups=cups+1 end end
  local left={}
  if springs>0 then left[1]=springs..(springs==1 and " spring" or " springs") end
  if cups>0 then left[#left+1]=cups..(cups==1 and " hold-down cup" or " hold-down cups") end
  return "Release "..table.concat(left," and ")
 end
 local item=k=="pad" and (n==1 and "inner pad" or "outer pad") or "shoe"
 if not c.friction then return "K   Release "..item end
 return c.friction==n and "K   Lift out pair" or "K   Fit "..item
end
function M.act(c,k,n,delta)
 if k=="adjust" then
  if not c.retained then return false,"Fit shoes and return springs" end
  if delta==0 then return false,c.adjust<2 and "Excess travel" or c.adjust>2 and "Shoes binding" or "Slight even drag" end
  local nextPos=math.max(0,math.min(4,c.adjust+(delta>0 and 1 or -1)))
  if nextPos==c.adjust then return false,"Adjuster at stop" end
  c.adjust=nextPos
  return true,c.adjust<2 and "Room to move" or c.adjust>2 and "Binding" or "Light drag"
 end
 if delta~=0 then return false,M.hint(c,k,n) end
 if k=="springs" or k=="cup" then
  if c.friction then return false,"Seat both shoes first" end
  local j,mask=bit(k,n),locks(c)
  local kept=secured(c,k,n)
  c.hardware=mask:sub(1,j-1)..(kept and "0" or "1")..mask:sub(j+1)
  c.retained=c.hardware=="11111"
  return true,(k=="cup" and "Hold-down cup" or "Spring")..(kept and " released" or " secured")
 end
 if k=="shoe" and locks(c)~="00000" then return false,M.hint(c,k,n) end
 if not c.friction then c.friction=3-n;return true,"One released   /   Lift the other for the pair" end
 if c.friction~=n then c.friction=nil;return true,(k=="pad" and "Pads" or "Shoes").." seated" end
 -- nil asks the caller to transfer the pair to the player's hand.
end
function M.transfer(c,k,n)
 c.friction=n
 if k=="shoe" then c.adjust=0;c.retained=false;c.hardware=nil end
end
local function model(k,n,wear,grade)
 local kind=grade and grade>1 and grade or ""
 return cond180.pick("br90"..k..n.."N"..kind,wear,"br90"..k..n..(wear>=65 and "W" or wear>=35 and "M" or "N")..kind)
end
function M.loose(k,id,p,q,show,wear,grade)
 for n=1,2 do
  local mesh=model(k,n,wear,grade)
  show("part"..id.."_"..mesh,mesh,p,q)
 end
 return true
end
local function released(c,n)
 return c and c.friction and c.friction~=n
end
-- The sliding gauge rests on the outer pad or the forward shoe.
-- Follow that member when the pair is halfway through a transfer.
function M.edge1500(i,c)
 local dir=i%2==1 and -1 or 1
 if i<=2 then return -.038,-.115+dir*.014-(released(c,2) and .044 or 0),.032 end
 return -.033,.109+(released(c,dir<0 and 1 or 2) and .027 or 0),-.037
end
function M.pads(c,point,place,target,x,wear,grade)
 for n=1,2 do
  local y=-.115-(released(c,n) and .044 or 0)
  place("pad"..n,model("pad",n,wear,grade),point(x,y,.019))
  if target then
   local depth=wear>=65 and .0011 or wear>=35 and .006 or .010
   local face=n==1 and -.026-depth or -.007+depth
   target("pad",point(x+face,y,n==1 and .051 or -.012),.036,nil,n)
  end
 end
end
function M.rear(c,point,place,target,x,dir,rot,wear,grade)
 place("plate","br90plate",point(x,0,0))
 place("star","br90star",point(x,0,-.082),rot*quatFromEuler(0,c.adjust*math.pi/12,0))
 if not wear then target=nil end
 if target then target("adjust",point(x+.009,.006*dir,-.082),.019) end
 for n=1,2 do
  local side=dir*(n==1 and -1 or 1)
  local y=released(c,n) and side*.027 or 0
  if wear then place("shoe"..n,model("shoe",n,wear,grade),point(x,y,0)) end
  local off=secured(c,"cup",n) and 0 or -side*.023
  place("cup"..n,"br90cup"..n,point(x,off,0))
  if target then
   target("shoe",point(x+.01,y+.094*side,-.037),.043,nil,n)
   target("cup",point(x+.016,off+.098*side,0),.021,nil,n)
  end
 end
 for n=1,3 do
  local dz=secured(c,"springs",n) and 0 or (n==3 and -.026 or .022)
  local y=n==3 and 0 or dir*(n==1 and -.046 or .046)
  place("spring"..n,"br90spring"..n,point(x,0,dz))
  if target then target("springs",point(x+.009,y,dz+(n==3 and -.064 or .072)),.023,nil,n) end
 end
end
local limits={shoe=2,pad=2,cup=2,springs=3,adjust=1}
function M.read(id)
 local kind,slot,n=id:match("^f(%a+)([1-4])([1-3])$")
 if kind and limits[kind] and tonumber(n)<=limits[kind] and (kind=="pad")==(tonumber(slot)<=2) then
  return kind,tonumber(slot),tonumber(n)
 end
end
function M.stage(r,i,save)
 local slot=(i<=2 and "pad" or "shoe")..i
 local c=r.friction090 and r.friction090[slot]
 if not c then
  c={adjust=2,retained=i<=2 or r.parts[slot]~=0}
  if save then
   r.friction090=r.friction090 or {}
   r.friction090[slot]=c
  end
 end
 return c
end
function M.validProject(r)
 if r.friction090==nil then return true end
 if type(r.friction090)~="table" then return false end
 for slot,c in pairs(r.friction090) do
  if type(slot)~="string" or not (slot:match("^pad[12]$") or slot:match("^shoe[34]$")) then return false end
  if not M.valid(c,slot:match("^shoe"),r.parts[slot]~=0) then return false end
 end
 return true
end
function M.project(r,kind,i,grade,wear,open,side,relative,place,target)
 local c=M.stage(r,i)
 local function point(x,y,z) return relative(i,x,y,z) end
 local function draw(k,m,p,q) place("brake"..i.."_"..k,m,p,q or side) end
 local function aim(k,p,_,__,n) target("f"..k..i..(n or 1),p) end
 if kind=="pad" then M.pads(c,point,draw,open and aim,-.031,wear,grade)
 else M.rear(c,point,draw,open and aim,-.048,i==3 and -1 or 1,side,wear,grade) end
end
return M
