-- 1.9.2: what the suspension does when the wheels hang. Frame ends stay on the
-- frame, wheel ends follow the hub, whatever is between them turns or slides.
-- Car axes from the hub: x outboard, y forward, z up.
local M={}
local ground=.44 -- engine datum above the hubs at ride height
local function clamp(a,b,c) return math.max(b,math.min(c,a)) end
-- How far this hub hangs below its place at ride height.
function M.drop(S,hub)
 local v=S.data and S.data.service
 if not S.rear1000 or not S.id or not v then return 0 end
 local m,q=S.mount,S.rot
 if v.stage~="vehicle" then
  if not S.carBay181 then return 0 end
  m,q=S.carBay181.mount,S.carBay181.q
 end
 if not m or not q then return 0 end
 local up=q*vec3(0,0,1)
 local h=(m-hub):dot(up)-ground
 -- A mount this far off belongs to something else.
 return h>-.3 and h<.4 and clamp(h,-.06,.2) or 0
end
-- Turns direction a onto b.
function M.arc(a,b)
 local x=vec3(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
 if x:length()<.00005 then return end
 x=x:normalized()
 return quatFromDir(a:normalized(),x):inversed()*quatFromDir(b:normalized(),x)
end
-- One stiff piece: its hub end p stays, its frame end f rises by h.
function M.link(p,f,up,h)
 local q=M.arc(f-p,f+up*h-p)
 return function(point,rot)
  if not q then return point,rot end
  return p+q*(point-p),rot and rot*q
 end
end
-- Leaf spring: eye heights from the axle, and which of the bent halves fits.
local rest={F=-.127,R=-.044}
local first={F=-.15,R=-.05}
function M.leaf(drop,side) return rest[side]+drop end
function M.bend(drop,side)
 local d=M.leaf(drop,side)
 local n=clamp(math.floor((d-first[side])/.05+.5),0,4)
 return n,d-first[side]-n*.05
end
-- Height the spring itself gains at y, the eyes being .635 out.
function M.bow(drop,y) return M.leaf(drop,y>0 and "F" or "R")*math.min(1,math.abs(y)/.635)^2 end
return M
