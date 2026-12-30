-- Tray and contents are ordinary loose records. Geometry defines membership,
-- so no hidden inventory needs repairing on a save, undo, or project switch.
local M={id="partsTray140"}
local abs=math.abs
local function foot(v,a)
 local c,s=abs(math.cos(a)),abs(math.sin(a))
 return v.w*c+v.l*s,v.l*c+v.w*s
end
M.foot=foot
function M.ensure(S,b,item,surfaces)
 if not (S.loft130 and S.rear1000 and shadetree_bounds1000 and shadetree_bounds1000[M.id]) or b.items[M.id] then return end
 -- A crowded workshop can have all four shelf levels occupied. Avoid a
 -- full placement search every frame while the player clears some space.
 if S.retryTray140 and S.retryTray140>os.clock() then return end
 local o=item(M.id,"Parts tray")
 o.h=.018 -- ride on the rubber mat, not the tops of the handles
 local L=shadetree_loose1000
 for _,z in ipairs({1.04,.69,1.39,.18}) do
  for _,cx in ipairs({3.73,-1.85}) do
   for _,offset in ipairs({0,-.75,.75}) do
    local ok,_,x,y,top=L.probe(b.items,surfaces(S),o,cx+offset,6.93,z,0,{stack=false})
    if ok and abs(x-cx)<.86 and abs(y-6.97)<.13 and abs(z-top)<.005 then
     L.rest130(o,x,y,top,0)
     b.items[M.id]=o
     S.retryTray140=nil
     return
    end
   end
  end
 end
 S.retryTray140=os.clock()+5
end
function M.fits(tray,v,x,y,yaw)
 local w,l=foot(v,yaw or 0)
 return abs(x-tray.x)+w*.5<=.256 and abs(y-tray.y)+l*.5<=.15 and v.h<=.18
end
function M.on(tray,v)
 return tray and v~=tray and abs(v.z-tray.z-tray.h)<.005 and M.fits(tray,v,v.x,v.y,v.yaw)
end
-- Anything over the tray, including a part on the rim or a second layer.
function M.over(tray,v)
 if v==tray or v.haul390 or v.z<tray.z+tray.h-.005 or v.z>=tray.z+.23 then return false end
 local w,l=foot(v,v.yaw or 0)
 return abs(v.x-tray.x)<(w+tray.w)*.5-.002 and abs(v.y-tray.y)<(l+tray.l)*.5-.002
end
-- Nearest clear place on the mat at the player's own angle. Returns x,y or
-- nil,reason. The grid is fixed because the preview asks on every frame.
function M.spot(tray,v,items,surfaces,x,y,yaw)
 if v.h>.18 then return nil,"Too tall for the parts tray" end
 local w,l=foot(v,yaw)
 local mx,my=.256-w*.5-.000001,.15-l*.5-.000001
 if mx<0 or my<0 then
  local turns=v.w<.512 and v.l<.3 or v.l<.512 and v.w<.3
  return nil,turns and "Too long at this angle   /   Scroll   Turn" or "Too big for the parts tray"
 end
 local mat,solid=tray.z+tray.h,{}
 local function add(o)
  -- A thin gasket still counts. It would lift the next part off the mat.
  if o~=v and o~=tray and not o.haul390 and o.z<mat+math.max(v.h,.02)-.01 and o.z+o.h>mat+.0005 then
   local a,b=foot(o,o.yaw or 0)
   solid[#solid+1]={o.x,o.y,(w+a)*.5+.001,(l+b)*.5+.001}
  end
 end
 for _,o in pairs(items) do add(o) end
 for _,o in ipairs(surfaces) do add(o) end
 local function clear(px,py)
  for _,s in ipairs(solid) do
   if abs(px-s[1])<s[3] and abs(py-s[2])<s[4] then return false end
  end
  return true
 end
 local ax=math.max(tray.x-mx,math.min(tray.x+mx,x))
 local ay=math.max(tray.y-my,math.min(tray.y+my,y))
 if clear(ax,ay) then return ax,ay end
 local best,bx,by
 for i=-6,6 do
  for j=-4,4 do
   local px,py=tray.x+mx*i/6,tray.y+my*j/4
   local d=(px-ax)^2+(py-ay)^2
   if (not best or d<best) and clear(px,py) then best,bx,by=d,px,py end
  end
 end
 if best then return bx,by end
 return nil,"No room on the tray at this angle   /   Scroll   Turn"
end
function M.load(items,S)
 local tray=items[M.id]
 local load,n,h={},0,.076
 local block,busy
 for id,v in pairs(items) do
  if M.over(tray,v) then
   local crew=S and shadetree_crew100 and shadetree_crew100.claimed(S.data,id)
   if crew or not M.on(tray,v) or v.box170 or v.press080 or v.dock130 or v.chest095 or not v.sleep then
    -- Name the top piece. An old stack comes apart from there.
    if not block or v.z>block.z then block,busy=v,crew end
   else
    n,h=n+1,math.max(h,v.h+tray.h)
    load[id]=v
   end
  end
 end
 if block then
  local name=block.label or "the loose part"
  return nil,busy and "Crew is using "..name or "Clear "..name.." off the tray first"
 end
 return load,n,h
end
function M.hint(items,S,held)
 local load,n=M.load(items,S)
 if not load then return "Parts tray",n..(held and "   /   G   Return" or "") end
 local title="Parts tray   /   "..(n==0 and "Empty" or n..(n==1 and " part" or " parts"))
 return title,held and "E   Set down   /   G   Return" or "E   Carry tray   /   Set small parts on the mat"
end
function M.plan(S,items,surfaces,x,y,z)
 local tray=items[M.id]
 local load,n,h=M.load(items,S)
 if load then
  local other={}
  for id,v in pairs(items) do if v~=tray and not load[id] then other[id]=v end end
  local probe={w=tray.w,l=tray.l,h=h}
  local ok,kind,px,py,top=shadetree_loose1000.probe(other,surfaces,probe,x,y,z,0,{stack=false})
  if ok and top<1.65 and abs(z-top)<.04 then
   -- Both handles must be supported by a bench, shelf, or the floor.
   local supported=top<.005
   for _,u in ipairs(surfaces) do
    if abs(u.z+u.h-top)<.004 and abs(u.x-px)<=(u.w-.52)*.5 and abs(u.y-py)<=(u.l-.30)*.5 then supported=true;break end
   end
   if supported then return tray,true,kind,px,py,top,0 end
  end
 end
 return tray,false,"blocked",x,y,z,0
end
function M.put(S,x,y,z)
 local items=S.data.bay1000.items
 local tray=items[M.id]
 local load,reason=M.load(items,S)
 if not load then return false,reason end
 local rest=shadetree_loose1000.rest130
 for _,v in pairs(load) do rest(v,x+(v.x-tray.x),y+(v.y-tray.y),z+tray.h,v.yaw) end
 rest(tray,x,y,z,0)
 S.grip10,S.wake10,S.dirtyBench1000=nil,true,true
 if shadetree_foley805 then shadetree_foley805.event(S,z<.28 and "floor" or "bench") end
 return true,"Tray set down"
end
return M
