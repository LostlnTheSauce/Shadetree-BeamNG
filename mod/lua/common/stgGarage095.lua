-- 0.95 garage fixtures: two lighting circuits beside the main switch, and a
-- rolling tool chest whose drawers hold the real loose parts. No state lives
-- here. Saves use d.garage.lights095, d.garage.chest095 and item.chest095.
local M={}
local R=extensions and require("stgRoll070") or dofile("mod/lua/common/stgRoll070.lua")
local folder="/art/shapes/shadetree_grant/stg_"
M.roll095,M.drawer095=2080,2081 -- drawers 1 to 6 follow in order
M.overhead095,M.bench095=2090,2091

-- Half footprint, and the drawer fronts that stand proud of the case.
local W,L,H,FRONT=.24,.52,1.24,.281
local DRAWERS,SLIDE,TIME=6,.44,.4
-- Drawer mesh: tray floor and underside from the drawer centre. ROOM is the
-- tallest part that clears the drawer above.
local TRAY={x=.018,w=.42,l=.929,top=-.030,base=-.0525}
local ROOM=.088
-- Shut in parts keep their ordinary record, asleep out of everyone's reach.
-- Inside the limits of loose1000 and hidden by move() in workshop.lua.
local FAR={160,160,-4.9}
local REACH,HAND,STEP,SPEED=2.2,1.65,.045,3.6

local function num(v) return type(v)=="number" and v==v and v>-math.huge and v<math.huge end
local function garage(S) return S and S.data and S.data.garage end
local function room(S)
 S.data.garage=S.data.garage or {level=0,light=1,tripod=0}
 return S.data.garage
end
local function items(S) return S.data and S.data.bay1000 and S.data.bay1000.items or {} end

-- Lighting circuits. Switch 904 remains the main switch over both.
local circuits={
 overhead={"tasklight","worklight","entrylight","west155","north155","stand805","bin100","wall100","rear100"},
 bench={"benchlight","cabinet130","buildLamp","strip130","shelf130"},
}
local owner={}
for k,list in pairs(circuits) do for _,name in ipairs(list) do owner[name]=k end end
local plates={{id=M.overhead095,k="overhead",title="OVERHEAD LIGHTS"},{id=M.bench095,k="bench",title="BENCH LIGHTS"}}
local function isOff(S,k)
 local g=garage(S)
 return g~=nil and type(g.lights095)=="table" and g.lights095[k]==true
end
-- Called as each lamp is made. The full level is kept for switching back on.
function M.dark(S,name,level)
 local k=owner[name]
 if not k then return false end
 S.levels095=S.levels095 or {};S.levels095[name]=level
 return isOff(S,k)
end
local function lampObject(S,name)
 local id=S.objects and S.objects[name]
 return id and scenetree.findObjectById(id)
end
-- bay.place writes four lamps directly. Put the switched off ones out again.
function M.apply(S)
 local dark=S.data and S.data.business and S.data.business.dark900
 for name in pairs(S.levels095 or {}) do
  local o=(dark or isOff(S,owner[name])) and lampObject(S,name)
  if o then o:setField("brightness",0,"0") end
 end
end
-- The light strips follow the overhead circuit through their own tick.
function M.strips(S)
 if not isOff(S,"overhead") then return S end
 S.strips095=S.strips095 or setmetatable({data={business={dark900=true}}},{__index=S})
 return S.strips095
end
local function plateAt(S,i)
 if S.loft130 then return 4.19,-3.59,i==1 and 1.73 or 1.23,-3.52 end
 return i==1 and 3.10 or 3.34,-4.335,1.643,-4.263
end
-- A bat lever on each box, up for on. Its own mesh, so only it moves.
local LEAN=.42
local mover
function M.levers184(S)
 if not S.loft130 or not S.objects or not mover then return end
 local main=S.data and S.data.business and S.data.business.dark900
 for i,p in ipairs({{"toggle184_0",1.48,main},{"toggle184_1",1.73,isOff(S,"overhead")},{"toggle184_2",1.23,isOff(S,"bench")}}) do
  if S.objects[p[1]] then
   local n=math.sin(p[3] and -LEAN or LEAN)
   local c=math.cos(LEAN)
   mover(p[1],S.centre+S.rot*vec3(4.19,-3.59+.021,p[2]+.018),quatFromDir(S.rot*vec3(0,c,n),S.rot*vec3(0,-n,c)))
  end
 end
end
function M.plate(S,hit)
 for i,p in ipairs(plates) do
  local x,_,h,face=plateAt(S,i)
  if hit(x,face,h,.085) then
   if S.data.business and S.data.business.dark900 then return p.id,p.title,"Main switch is off" end
   return p.id,p.title,isOff(S,p.k) and "Switch on" or "Switch off"
  end
 end
end
function M.switch(S,id,save)
 local k=id==M.overhead095 and "overhead" or id==M.bench095 and "bench"
 if not k then return false end
 if S.data.business and S.data.business.dark900 then return false,"Turn on the main work light switch first" end
 local g=room(S)
 local old=g.lights095
 local off=not isOff(S,k)
 local flags={overhead=isOff(S,"overhead") or nil,bench=isOff(S,"bench") or nil}
 flags[k]=off or nil
 g.lights095=next(flags) and flags or nil
 if save and not save() then g.lights095=old;return false,"Garage save failed   /   Lights unchanged" end
 local dim=shadetree_decor500 and shadetree_decor500.dimmer(S.data) or 1
 S.switched900=S.switched900 or {}
 for _,name in ipairs(circuits[k]) do
  local level=S.levels095 and S.levels095[name]
  if level then
   S.switched900[name]=off and 0 or level
   local o=lampObject(S,name)
   if o then o:setField("brightness",0,tostring(off and 0 or level*dim)) end
  end
 end
 M.levers184(S)
 return true
end

-- Quarter turns only, so the straight boxes of the loose part solver match.
local function quarter(t) return quatFromEuler(0,0,t*math.pi*.5) end
local function half(t) if t%2==0 then return W,L end;return L,W end
local function level(n) return .105+n*.115 end
local function ease(t) return t*t*(3-2*t) end
local function pose(S) return S and (S.chest095 or S.spot095) end
local function outward(p,x,y)
 local v=quarter(p.t)*vec3(x,y,0)
 return p.x+v.x,p.y+v.y
end
local function inward(p,x,y)
 local v=quarter(p.t):inversed()*vec3(x-p.x,y-p.y,0)
 return v.x,v.y
end
local function at(S,p,x,y,h)
 local gx,gy=outward(p,x,y)
 return S.centre+S.rot*vec3(gx,gy,h or 0)
end

-- Only the room and furniture that never moves decide whether a saved spot is
-- usable, so clutter cannot send the chest home.
local layouts={
 loft={room={-5.6,5.9,-6.65,7.45},
  spots={{5.55,3.9,2},{5.55,-4.6,2},{-3.2,5.0,0},{3.0,-5.0,2}},
  fixed={{4.46,-.28,.5,3.37,"Right bench in the way"},{.89,6.71,1.405,.44,"Back bench in the way"},
   {-4.78,1.475,.6,2.725,"Left bench in the way"},{-4.92,-4.92,.43,1,"Low bench in the way"},
   {-1.85,6.97,1.18,.305,"Shelves in the way"},{3.73,6.97,1.18,.305,"Shelves in the way"}}},
 bay={room={-3.25,5.9,-4.4,7.45},
  spots={{5.3,-3.2,2},{5.3,5.2,2},{3.2,-3.4,2}},
  fixed={{1.10,3.6,.66,.325,"Counter in the way"},{.89,6.71,1.405,.44,"Back bench in the way"},
   {4.48,-.65,.365,.855,"Bench in the way"},{2.34,2.34,.33,.235,"Tool stand in the way"},
   {-2.35,-1.72,.675,.34,"Bench in the way"},{-1.95,-.69,.65,.445,"Bench in the way"},
   {-1.85,6.97,1.18,.305,"Shelves in the way"},{3.73,6.97,1.18,.305,"Shelves in the way"}}},
}
local function layout(S) return S.loft130 and layouts.loft or layouts.bay end
local function floorOK(S,x,y,t)
 if not num(x) or not num(y) then return false end
 local hx,hy=half(t)
 local l=layout(S)
 local r=l.room
 if x-hx<r[1] or x+hx>r[2] or y-hy<r[3] or y+hy>r[4] then return false,"Wall in the way" end
 if math.abs(x)<1.03+hx and math.abs(y)<2.62+hy then return false,"Keep the marked car bay clear" end
 for _,p in ipairs(l.fixed) do
  if math.abs(x-p[1])<p[3]+hx and math.abs(y-p[2])<p[4]+hy then return false,p[5] end
 end
 if not S.loft130 and S.bench then
  local b=S.rot:inversed()*(S.bench-S.centre)
  if math.abs(x-b.x)<.46+hx and math.abs(y-b.y)<.7+hy then return false,"Bench in the way" end
 end
 return true
end
-- The chest may cross the car's way in, but not stay there.
local function parkOK(S,x,y,t)
 local ok,why=floorOK(S,x,y,t)
 if not ok then return false,why end
 local hx=half(t)
 if math.abs(x)<1.15+hx and y<0 then return false,"Leave the car's way in clear" end
 return true
end
function M.valid(c)
 if type(c)~="table" or not num(c.x) or not num(c.y) or math.abs(c.x)>40 or math.abs(c.y)>40 then return false end
 if not num(c.t) or c.t%1~=0 or c.t<0 or c.t>3 or c.loft~=nil and c.loft~=true then return false end
 return c.open==nil or num(c.open) and c.open%1==0 and c.open>=1 and c.open<=DRAWERS
end
local function usable(S,c)
 return M.valid(c) and (c.loft==true)==(S.loft130 and true or false) and parkOK(S,c.x,c.y,c.t)
end
local function openDrawer(S)
 local g=garage(S)
 return g and M.valid(g.chest095) and g.chest095.open or nil
end
-- Drawer in motion or standing open, and how far out it is.
local function extended(S)
 local r=S.drawer095
 if r then return r.n,SLIDE*ease(r.t) end
 local n=openDrawer(S)
 return n,n and SLIDE or 0
end

-- Things that stop a rolling chest. Gathered once, like the engine stand.
local function obstacles(S)
 local t={}
 local d=S.data
 if not d then return t end
 local T,g=shadetree_tripod070,d.garage
 if T and g and num(g.tripod) and g.tripod>0 then
  local x,y,a=T.pose(S,g,shadetree_bay and shadetree_bay.sites070 and shadetree_bay.sites070[g.tripod])
  if x then
   local m=shadetree_bounds1000 and shadetree_bounds1000.workTripod or {w=.626,l=.839}
   local cx,cy=T.centre(x,y,a)
   R.box(t,"Move the work light first",cx,cy,m.w,m.l,a)
  end
 end
 for _,v in pairs(items(S)) do
  if type(v)=="table" and not v.haul390 and not v.chest095 and v.z and v.z<.24 then R.box(t,"Clear loose parts from the floor",v.x,v.y,v.w,v.l,v.yaw) end
 end
 local spots=d.business and d.business.spots350
 for k,p in pairs(type(spots)=="table" and spots or {}) do
  local m=(k=="oilJug" or k=="coolantJug") and "m4"..k.."130" or "p5"..(k:gsub("_b$",""))
  m=shadetree_bounds1000 and shadetree_bounds1000[m]
  if m and type(p)=="table" and p[3] and p[3]<.24 then R.box(t,"Move the equipment on the floor first",p[1],p[2],m.w,m.l,p[4]) end
 end
 R.equipment(S,t)
 if S.loft130 and S.rear1000 then
  local x,y=R.coords(S)
  R.box(t,"Engine stand in the way",x,y,.9,1.22)
 end
 if S.loft130 then
  R.box(t,"Crane pendant in the way",2.73,3.89,.24,.24)
  for i=1,3 do
   if d.rack and d.rack[i] then R.box(t,"Stored engine in the way",-5.28,-4.584+i*.86,.75,.948) end
  end
 end
 if S.transfer and S.mount then
  local m=S.rot:inversed()*(S.mount-S.centre)
  R.box(t,"Engine in the way",m.x,m.y,.6,.75)
 end
 if S.bench and shadetree_bay1000 and shadetree_bay1000.supports340 then
  for _,v in ipairs(shadetree_bay1000.supports340(S)) do
   if v.z<1.3 then R.box(t,"Shop furniture in the way",v.x,v.y,v.w,v.l) end
  end
 end
 return t
end
local function footprint(x,y,t)
 local hx,hy=half(t)
 return {x=x,y=y,hx=hx,hy=hy,ux=1,uy=0}
end
-- How far the case pokes through the real shell, measured from its middle.
local function wall(S,x,y,t)
 if not castRayStatic then return 0 end
 local hx,hy=half(t)
 local from=S.centre+S.rot*vec3(x,y,.35)
 local deep=0
 for i=-1,1 do for j=-1,1 do
  if i~=0 or j~=0 then
   local v=S.rot*vec3(i*hx,j*hy,0)
   local n=v:length()
   deep=math.max(deep,n-(castRayStatic(from,v*(1/n),n) or n))
  end
 end end
 return deep>.01 and deep or 0
end
-- Moving deeper into something is refused, moving out never is.
local function blocked(S,r,x,y,t)
 local ok,why=floorOK(S,x,y,t)
 if not ok then return why end
 local old,new=footprint(r.x,r.y,r.t),footprint(x,y,t)
 for _,p in ipairs(r.near) do
  local deep=R.depth(new,p)
  if deep>0 and deep>R.depth(old,p)+1e-6 then return p.name end
 end
 local deep=wall(S,x,y,t)
 if deep>0 and deep>r.wall+1e-6 then return "Wall in the way" end
 return nil,deep
end
-- First spot that is free of clutter, else the first the room allows. There is
-- always an answer, because the parts in the drawers need somewhere to be.
local function choose(S)
 local near=obstacles(S)
 local fallback
 local spots=layout(S).spots
 for _,s in ipairs(spots) do
  if parkOK(S,s[1],s[2],s[3]) then
   local p={x=s[1],y=s[2],t=s[3]}
   fallback=fallback or p
   local clear=wall(S,p.x,p.y,p.t)==0
   for _,o in ipairs(near) do if R.depth(footprint(p.x,p.y,p.t),o)>0 then clear=false;break end end
   if clear then return p end
  end
 end
 return fallback or {x=spots[1][1],y=spots[1][2],t=spots[1][3]}
end

-- Parts. A tag gives the drawer and the spot in it; the item stays the same.
local function parked(o) return o.z<-4 and math.abs(o.x-FAR[1])<.01 and math.abs(o.y-FAR[2])<.01 end
local function rest(o,x,y,z)
 o.x,o.y,o.z=x,y,z
 o.rx,o.ry,o.rz=x,y,z
 o.vx,o.vy,o.vz,o.sleep,o.still,o.guard=0,0,0,true,0,nil
end
local function stow(o) rest(o,FAR[1],FAR[2],FAR[3]) end
-- For move() in workshop.lua: true for any mesh of a shut in part.
function M.stored(S,p)
 return p.z<S.centre.z-3 and (S.centre+S.rot*vec3(FAR[1],FAR[2],FAR[3])-p):length()<5
end
local function lay(S,o,out)
 local p,t=pose(S),o.chest095
 local x,y=outward(p,t.x+out,t.y)
 rest(o,x,y,level(t.n)+TRAY.top+t.z)
 o.yaw=(t.a+p.t*math.pi*.5)%(2*math.pi)
end
local function goodTag(t)
 return type(t)=="table" and num(t.x) and num(t.y) and num(t.z) and num(t.a) and num(t.n) and t.n%1==0 and t.n>=1 and t.n<=DRAWERS
  and math.abs(t.x)<1 and math.abs(t.y)<1 and t.z>=0 and t.z<1
end
local function tagged(S,n)
 local out={}
 for id,o in pairs(items(S)) do if goodTag(o.chest095) and o.chest095.n==n then out[id]=o end end
 return out
end
-- Everything resting on the open tray, whole or in part.
local function onTray(S,n)
 local p=pose(S)
 local top,cx=level(n)+TRAY.top,TRAY.x+SLIDE
 local out={}
 for id,o in pairs(items(S)) do
  if not o.haul390 and id~=S.grip10 and o.z>top-.012 and o.z<top+.3 then
   local x,y=inward(p,o.x,o.y)
   local a=(o.yaw or 0)-p.t*math.pi*.5
   local c,s=math.abs(math.cos(a)),math.abs(math.sin(a))
   local ex,ey=(c*o.w+s*o.l)*.5,(s*o.w+c*o.l)*.5
   if math.abs(x-cx)<TRAY.w*.5+ex-.002 and math.abs(y)<TRAY.l*.5+ey-.002 then
    out[id]={o=o,tag={n=n,x=x-SLIDE,y=y,z=math.max(0,o.z-top),a=a},
     fits=math.abs(x-cx)+ex<=TRAY.w*.5+.012 and math.abs(y)+ey<=TRAY.l*.5+.012,
     low=o.z+o.h-top<=ROOM,
     plain=not (o.wheel2302 or o.box170 or o.press080 or o.service080 or o.dock130)}
   end
  end
 end
 return out
end
-- Before every save: tag what lies in the open drawer and forget parts that
-- were taken out, or recovered from the laptop. A moving drawer keeps its tags.
function M.sync(S)
 if not S or not S.data or not S.objects or not S.objects.chest095 or S.drawer095 or not pose(S) then return end
 local n=openDrawer(S)
 if S.drawerInventory095 and S.drawerInventory095~=items(S) then
  M.restore095(S)
 end
 local tray=n and onTray(S,n) or {}
 for id,o in pairs(items(S)) do
  if tray[id] then o.chest095=tray[id].tag
  elseif o.chest095 and not parked(o) then o.chest095=nil end
 end
end
-- After loading, or changing engine project, put every tagged part where the
-- drawers now are. A damaged tag gives its part back to the shelves.
function M.restore095(S)
 -- Rack and stand swaps can combine local parts with transferred spares.
 -- Keep a separate occupied rectangle list per drawer, even if shut.
 local n=openDrawer(S)
 local busy,ids={},{}
 S.drawerInventory095=items(S)
 for id,o in pairs(items(S)) do if o.chest095 then ids[#ids+1]=id end end
 table.sort(ids,function(a,b)return tostring(a)<tostring(b) end)
 for _,id in ipairs(ids) do
  local o=items(S)[id]
  if o.chest095~=nil and id~=S.grip10 then
   if not goodTag(o.chest095) then
    if not parked(o) or shadetree_bay1000 and shadetree_bay1000.recover120(S.data.bay1000,o,id) then o.chest095=nil end
   else
    local tag=o.chest095
    local slots=busy[tag.n] or {}
    busy[tag.n]=slots
    local function fits(x,y)
     local c,s=math.abs(math.cos(tag.a)),math.abs(math.sin(tag.a))
     if math.abs(x-TRAY.x)+(c*o.w+s*o.l)*.5>TRAY.w*.5+.012 or math.abs(y)+(s*o.w+c*o.l)*.5>TRAY.l*.5+.012 then return false end
     local t={}
     R.box(t,"part",x,y,o.w,o.l,tag.a)
     for _,v in ipairs(slots) do if R.depth(v,t[1])>.001 then return false end end
     slots[#slots+1]=t[1]
     tag.x,tag.y=x,y
     return true
    end
    local free=fits(tag.x,tag.y)
    if not free then
     for i=-8,8 do
      for j=-3,3 do if fits(TRAY.x+j*.05,i*.05) then free=true;break end end
      if free then break end
     end
    end
    if not free and shadetree_bay1000.recover120(S.data.bay1000,o,id) then
     o.chest095=nil
     S.notice170="Drawer full   /   The rest is on the spare parts shelves"
    elseif tag.n==n then lay(S,o,SLIDE)
    else stow(o) end
   end
  end
 end
end
local function contents(S,n)
 local names={}
 for _,o in pairs(tagged(S,n)) do names[#names+1]=tostring(o.label or o.model) end
 if #names==0 then return "Empty" end
 table.sort(names)
 local text=table.concat(names,", ",1,math.min(2,#names))
 return #names>2 and text.." +"..(#names-2) or text
end

local function show(S,move)
 local p=pose(S)
 if not p or not S.objects.chest095 then return end
 local q=S.rot*quarter(p.t)
 move("chest095",at(S,p,0,0),q)
 local n,out=extended(S)
 -- One battery strip over the active drawer. No shadow pass or per-frame
 -- updates when the tray is stationary. Power is independent of wall circuits.
 local lamp=S.objects.trayLight095 and scenetree.findObjectById(S.objects.trayLight095)
 if lamp then
  if n then lamp:setPosition(at(S,p,.36,0,level(n)+.196)) end
  lamp:setField("brightness",0,tostring(n and .64*out/SLIDE or 0))
 end
 for i=1,DRAWERS do move("chest095_"..i,at(S,p,i==n and out or 0,0,level(i)),q) end
end
-- New art is used as soon as it is in the folder. See docs/Garage095.md.
local function art(new,old) return FS and FS:fileExists(folder..new..".dae") and new or old end
-- After bay.place, in an open workshop and in the parked scene.
function M.place(S,spawn,move,lamp)
 if not S or not S.centre or not S.rot then return end
 for i=1,2 do
  local k="switch095_"..i
  if not S.objects[k] then spawn(k,S.loft130 and (i==1 and "switchOverhead184" or "switchBench184") or "switch900",true) end
  local x,y,h=plateAt(S,i)
  move(k,S.centre+S.rot*vec3(x,y,h),S.rot)
 end
 mover=move
 if S.loft130 then
  for i=0,2 do if not S.objects["toggle184_"..i] then spawn("toggle184_"..i,"toggle184",true) end end
  M.levers184(S)
 end
 M.sync(S)
 if not S.chest095 then
  local g=garage(S)
  local c=g and g.chest095
  if usable(S,c) then S.spot095={x=c.x,y=c.y,t=c.t}
  else
   S.spot095=choose(S)
   -- The parked scene only shows the spot. An open workshop owns the save.
   if S.id and S.data then
    local p=S.spot095
    room(S).chest095={x=p.x,y=p.y,t=p.t,loft=S.loft130 and true or nil}
   end
  end
 end
 if not S.objects.chest095 then
  spawn("chest095",art("toolChest095","case140"),true)
  for i=1,DRAWERS do spawn("chest095_"..i,art("partsDrawer095","drawer140_"..i),true) end
 end
 if lamp and not S.objects.trayLight095 then
  lamp("trayLight095",S.centre,.86,0,".87 .94 1 1")
 end
 if S.data and not S.drawer095 then M.restore095(S) end
 show(S,move)
 S.surfaces10=nil
 M.apply(S)
 if S.strips170 and S.data and shadetree_furniture140 then shadetree_furniture140.tick(M.strips(S),0,move) end
end
-- The chest top and rear shelf backing have different contact heights.
function M.supports(S,box)
 if not S or not S.objects or not S.objects.chest095 or S.chest095 or not S.spot095 then return end
 local p=S.spot095
 local hx,hy=half(p.t)
 box(p.x,p.y,0,hx*2-.006,hy*2-.004,.898,"metal")
 local backX,backY=outward(p,-.19,0)
 local deep,wide=.11,1.025
 if p.t%2==1 then deep,wide=wide,deep end
 box(backX,backY,.898,deep,wide,.338,"metal")
 local n,out=extended(S)
 if n then
  local x,y=outward(p,TRAY.x+out,0)
  local w,l=TRAY.w,TRAY.l
  if p.t%2==1 then w,l=l,w end
  box(x,y,level(n)+TRAY.base,w,l,TRAY.top-TRAY.base,"metal")
 end
end

-- Entry distance of a ray into a box in chest space, and whether it came in
-- through the drawer side.
local function enter(e,d,x0,x1,y,z0,z1)
 local lo,hi,front=0,REACH,false
 for i,v in ipairs({{e.x,d.x,x0,x1},{e.y,d.y,-y,y},{e.z,d.z,z0,z1}}) do
  if math.abs(v[2])<1e-9 then
   if v[1]<v[3] or v[1]>v[4] then return end
  else
   local a,b=(v[3]-v[1])/v[2],(v[4]-v[1])/v[2]
   if a>b then a,b=b,a end
   if a>lo then lo,front=a,i==1 and v[2]<0 end
   hi=math.min(hi,b)
   if hi<lo then return end
  end
 end
 if lo>.05 then return lo,front end
end
-- The fourth result lets a loose part in the drawer win over the drawer.
function M.station(S,eye,f)
 if not S or not S.centre or not S.objects or not S.objects.chest095 or S.chest095 or S.drawer095 or not S.spot095 then return end
 local p=S.spot095
 local q=(S.rot*quarter(p.t)):inversed()
 local e,d=q*(eye-at(S,p,0,0)),q*f
 local n=openDrawer(S)
 local t,front=enter(e,d,-W,FRONT,L,.05,H)
 local drawer
 if t and front then
  local i=math.floor((e.z+d.z*t-.1625)/.115)+1
  if i>=1 and i<=DRAWERS then drawer=i end
 end
 if n then
  local u=enter(e,d,FRONT,FRONT+SLIDE,.479,level(n)-.0525,level(n)+.0525)
  if u and (not t or u<=t+1e-6) then t,drawer=u,n end
 end
 if not t or castRayStatic and (castRayStatic(eye,f,t) or t)<t-.1 then return end
 if drawer==n and n then return M.drawer095+n-1,"DRAWER "..n,"Close",true end
 if drawer then return M.drawer095+drawer-1,"DRAWER "..drawer,"Open   /   "..contents(S,drawer),true end
 return M.roll095,"TOOL CHEST",n and "Close drawer "..n or "Roll",true
end

local function busy(S)
 local m=S.fluids1000
 return S.hand or S.carry or S.grip10 or S.lifting or S.spray or S.measure or S.orbit or S.tripod070 or S.roll070
  or S.under and S.under.hand or S.coach and S.coach.held or m and (m.held or m.pouring)
end
-- A drawer needs its full travel, at its own height.
local function jammed(S,n)
 local p=S.spot095
 local x,y=outward(p,FRONT+SLIDE*.5,0)
 local hx,hy=SLIDE*.5,.479
 if p.t%2==1 then hx,hy=hy,hx end
 local r=layout(S).room
 if x-hx<r[1] or x+hx>r[2] or y-hy<r[3] or y+hy>r[4] then return "the wall" end
 local me={x=x,y=y,hx=hx,hy=hy,ux=1,uy=0}
 local z0,z1=level(n)-.0525,level(n)+.0525
 local t={}
 if z0<.21 then R.equipment(S,t) end
 for k,pt in pairs(S.data.business and S.data.business.spots350 or {}) do
  local m=shadetree_bounds1000 and shadetree_bounds1000[(k=="oilJug" or k=="coolantJug") and "m4"..k.."130" or "p5"..(k:gsub("_b$",""))]
  if type(pt)=="table" and m and pt[3] and pt[3]<z1 and pt[3]+m.h>z0 then R.box(t,"equipment",pt[1],pt[2],m.w,m.l,pt[4]) end
 end
 R.box(t,"the car",0,0,1.9,5.1)
 if S.loft130 and S.rear1000 then
  local sx,sy=R.coords(S)
  R.box(t,"the engine stand",sx,sy,.9,1.22)
 end
 for _,v in pairs(items(S)) do
  if not v.haul390 and v.z<z1 and v.z+v.h>z0 then R.box(t,tostring(v.label or "a loose part"),v.x,v.y,v.w,v.l,v.yaw) end
 end
 for _,v in ipairs(shadetree_bay1000 and shadetree_bay1000.supports340 and shadetree_bay1000.supports340(S) or {}) do
  if v.z<z1 and v.z+v.h>z0 then R.box(t,"shop furniture",v.x,v.y,v.w,v.l) end
 end
 for _,o in ipairs(t) do if R.depth(me,o)>0 then return o.name end end
 if castRayStatic then
  local dir=S.rot*quarter(p.t)*vec3(1,0,0)
  for i=-1,1 do
   if (castRayStatic(at(S,p,FRONT,i*.45,level(n)),dir,SLIDE) or SLIDE)<SLIDE-.02 then return "the wall" end
  end
 end
end
local function moved(S)
 S.surfaces10,S.rest410=nil,nil
end
local function cue(S) if shadetree_foley805 then shadetree_foley805.event(S,"drawer") end end
local function pull(S,n,save)
 local why=jammed(S,n)
 if why then return false,"No room to open   /   Clear "..why end
 local c=S.data.garage.chest095
 local parts=tagged(S,n)
 c.open=n
 S.drawer095={n=n,t=0,dir=1,parts=parts}
 for _,o in pairs(parts) do lay(S,o,0) end
 if save and not save() then
  c.open,S.drawer095=nil,nil
  for _,o in pairs(parts) do stow(o) end
  moved(S)
  return false,"Garage save failed   /   Drawer left shut"
 end
 moved(S);cue(S)
 return true
end
-- Every part must sit inside the tray and under the drawer above. The save
-- keeps the drawer open until it is fully shut.
local function push(S,n,after)
 local tray=onTray(S,n)
 for _,v in pairs(tray) do
  local name=tostring(v.o.label or "Part")
  if not v.plain then return false,name.."   /   Does not belong in a drawer" end
  if not v.low then return false,name.."   /   Too tall for this drawer" end
  if not v.fits then return false,name.."   /   Hangs over the edge" end
 end
 local parts={}
 for id,v in pairs(tray) do v.o.chest095=v.tag;parts[id]=v.o end
 S.drawer095={n=n,t=1,dir=-1,parts=parts,after=after}
 moved(S);cue(S)
 return true
end
function M.slide(S,dt,move,save)
 local r=S.drawer095
 if not r then return end
 r.t=math.max(0,math.min(1,r.t+r.dir*math.max(0,dt or 0)/TIME))
 -- A part taken mid travel leaves the drawer. Its record rests on the spot
 -- where the open tray holds it.
 local grabbed=S.grip10 and r.parts[S.grip10]
 if grabbed then lay(S,grabbed,SLIDE);r.parts[S.grip10]=nil end
 for _,o in pairs(r.parts) do lay(S,o,SLIDE*ease(r.t)) end
 moved(S)
 local message
 if r.dir>0 and r.t==1 then S.drawer095=nil
 elseif r.dir<0 and r.t==0 then
  local c=S.data.garage.chest095
  S.drawer095,c.open=nil,nil
  for _,o in pairs(r.parts) do stow(o) end
  if save and not save() then
   c.open=r.n
   for _,o in pairs(r.parts) do lay(S,o,SLIDE) end
   message="Garage save failed   /   Drawer left open"
  elseif r.after then
   local _,why=pull(S,r.after,save)
   message=why
  end
  moved(S)
 end
 show(S,move)
 return message
end

local function begin(S,eye)
 if S.under and shadetree_direct1000.tied192(S) then return false,"Finish the job under your car first" end
 local p=S.spot095
 local o=S.rot:inversed()*(eye-S.centre)
 local r={x=p.x,y=p.y,t=p.t,dx=p.x-o.x,dy=p.y-o.y}
 -- In hand first, so the surfaces are gathered without the chest itself.
 S.chest095=r;moved(S)
 r.near,r.wall=obstacles(S),wall(S,p.x,p.y,p.t)
 return true,"Tool chest in hand   /   K   Park   /   Scroll   Turn"
end
function M.use(S,id,eye,save)
 if not S or not S.data or not S.spot095 or S.chest095 or S.drawer095 then return false end
 if busy(S) then return false,"Hands full   /   set the part down first" end
 local n=openDrawer(S)
 if id==M.roll095 then
  if n then return push(S,n) end
  for id,o in pairs(items(S)) do
   if id~=S.grip10 and not o.haul390 and o.z>.88 and o.z<1.26 then
    local x,y=inward(S.spot095,o.x,o.y)
    if math.abs(x)<W+.01 and math.abs(y)<L+.01 then return false,"Clear the top before rolling" end
   end
  end
  return begin(S,eye)
 end
 local i=id-M.drawer095+1
 if i<1 or i>DRAWERS or i%1~=0 then return false end
 if n then return push(S,n,i~=n and i or nil) end
 return pull(S,i,save)
end

local function outline(S,r,ok)
 if not debugDrawer or not debugDrawer.drawLine then return end
 local c={}
 for i,v in ipairs({{-W,-L},{FRONT,-L},{FRONT,L},{-W,L}}) do c[i]=at(S,r,v[1],v[2],.004) end
 local line=ok and ColorF(.54,.85,1,.32) or ColorF(1,.2,.14,.75)
 for i=1,4 do debugDrawer:drawLine(c[i],c[i%4+1],line) end
end
local function shift(S,r,x,y)
 if math.abs(x-r.x)+math.abs(y-r.y)<1e-5 then return false end
 local why,deep=blocked(S,r,x,y,r.t)
 if why then return false,why end
 r.x,r.y,r.wall=x,y,deep
 return true
end
function M.turn(S,delta)
 local r=S and S.chest095
 if not r then return false end
 local t=(r.t+(delta>0 and 1 or -1))%4
 local why,deep=blocked(S,r,r.x,r.y,t)
 if why then return false,"No room to turn   /   "..why end
 r.t,r.wall=t,deep
 return true
end
local function keep(S,r,save)
 local g=room(S)
 local old,spot=g.chest095,S.spot095
 g.chest095={x=r.x,y=r.y,t=r.t,loft=S.loft130 and true or nil}
 S.spot095={x=r.x,y=r.y,t=r.t}
 if save and not save() then g.chest095,S.spot095=old,spot;return false end
 return true
end
function M.park(S,save)
 local r=S and S.chest095
 if not r then return false end
 local ok,why=parkOK(S,r.x,r.y,r.t)
 if not ok then return false,why end
 if not keep(S,r,save) then return false,"Couldn't save. Tool chest still in hand." end
 S.chest095=nil;moved(S)
 if shadetree_foley805 then shadetree_foley805.event(S,"floor") end
 return true,"Tool chest parked"
end
function M.cancel(S,move)
 if not S or not S.chest095 then return false end
 S.chest095=nil;moved(S)
 if move then show(S,move) end
 return true
end
-- Every frame in hand. It follows the player and slides along what it meets.
function M.roll(S,move,eye,dt,save)
 local r=S.chest095
 if not r then return end
 local o=S.rot:inversed()*(eye-S.centre)
 local dx,dy=o.x+r.dx-r.x,o.y+r.dy-r.y
 local length=math.sqrt(dx*dx+dy*dy)
 if length>HAND then
  -- Stays where the player let go, unless the car needs that floor.
  if M.park(S,save) then show(S,move);return "Tool chest released here" end
  M.cancel(S,move)
  return "Tool chest returned to its last spot"
 end
 local issue
 if length>.001 then
  local go=math.min(length,math.min(dt or 0,.05)*SPEED)
  local n=math.max(1,math.ceil(go/STEP))
  local sx,sy=dx/length*go/n,dy/length*go/n
  for _=1,n do
   local ok,why=shift(S,r,r.x+sx,r.y+sy)
   if not ok then
    issue=why or issue
    ok=shift(S,r,r.x+sx,r.y) or shift(S,r,r.x,r.y+sy)
   end
   if not ok then break end
  end
 end
 show(S,move)
 local ok,why=parkOK(S,r.x,r.y,r.t)
 outline(S,r,ok)
 if not ok then return why.."   /   Esc   Put back" end
 return (issue or "Walk to roll").."   /   K   Park   /   Scroll   Turn   /   Esc   Put back"
end
return M
