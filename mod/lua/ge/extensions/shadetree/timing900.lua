-- The player's side of the timing system at Alder. Use the actual lane vectors.
local M={}
local segments={"abcdef","bc","abdeg","abcdg","bcfg","acdfg","acdefg","abc","abcdefg","abcdfg"}
local strokes={a={0,2,1,2},b={1,2,1,1},c={1,1,1,0},d={1,0,0,0},e={0,0,0,1},f={0,1,0,2},g={0,1,1,1}}
local function led(p,right,z,value,color,scale)
 scale=scale or 1
 local x=2.02-#value*.51
 for j=1,#value do
  local n=tonumber(value:sub(j,j))
  local b=p+right*(x*scale)+vec3(0,0,z-.349*scale)
  if n then
   for c in segments[n+1]:gmatch(".") do
    local a=strokes[c]
    local function pt(i) return b+right*(a[i]*.326*scale)+vec3(0,0,a[i+1]*.342*scale) end
    debugDrawer:drawCylinder(pt(1),pt(3),.034*scale,color)
   end
   x=x+.556
  else debugDrawer:drawSphere(b,.052*scale,color);x=x+.122 end
 end
end
-- The canopy's small board recalls the last clean quarter, independent of
-- the current event. Draw only the visible end while the car is nearby.
function M.pit290(r,v,d)
 if not debugDrawer or not createObject or not r or not d or not v then return end
 local origin=r.origin+r.right*14-r.f*31-vec3(0,0,.091)
 local rel=v:getPosition()-origin
 if rel:length()>65 then return end
 local side=rel:dot(r.f)>0 and 1 or -1
 local book=d.business and d.business.racing500
 local t=0
 for _,row in ipairs(book and book.runs or {}) do
  if row.valid and row.kind=="drag" and type(row.elapsed)=="number" then t=row.elapsed;break end
 end
 local face=origin+r.f*(3.254*side)
 led(face,r.right*(-side),3.296,string.format("%06.3f",math.min(99.999,t)),ColorF(1,.57,.12,1),.425)
end
function M.show(a,v,move)
 local s=a.s
 if not s or not a.lanes or not a.lanes[1] or not a.lanes[2] or not debugDrawer or not createObject then return end
 local r=a.lanes[1].name=="Right" and a.lanes[1] or a.lanes[2]
 local p=s.panel
 local y=(v:getPosition()-r.origin):dot(r.f)
 if not a.tower then
  a.tower=r.origin+r.right*7.8+r.f*465
  move("pit130",r.origin+r.right*14-r.f*31-vec3(0,0,.091),r.f)
  move("burnout130",r.origin,r.f)
  a.leftTower=r.origin-r.right*16.5+r.f*465
  move("tower900",a.tower,r.f)
  move("leftTower130",a.leftTower,r.f,"tower900")
 end
 M.pit290(r,v,a.d)
 if y>295 and y<480 then
  local mine=p.lane=="Right" and a.tower or a.leftTower
  if p.state~="foul" then
   local origin=mine-r.f*.268
   led(origin,r.right,4.066,string.format("%.3f",math.min(99.999,p.quarter or p.elapsed or 0)),ColorF(1,.52,.05,1))
   led(origin,r.right,3.032,string.format("%.1f",p.quarterSpeed or p.mph or 0),ColorF(.55,1,.76,1))
  end
  -- Pace-car ETs are known at staging. Never reveal those as live readings.
  local other=a.physical and a.other
  if other and other.et and other.mph and not a.dnf then
   local rival=(p.lane=="Right" and a.leftTower or a.tower)-r.f*.268
   led(rival,r.right,4.066,string.format("%.3f",math.min(99.999,other.et)),ColorF(1,.52,.05,1))
   led(rival,r.right,3.032,string.format("%.1f",other.mph),ColorF(.55,1,.76,1))
  end
 end
end
return M
