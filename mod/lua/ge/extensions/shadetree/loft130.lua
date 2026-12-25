-- Local datum at the parking cross, aligned to the long axis of the freight shed.
-- Existing user-pinned garages keep their original shell and furniture.
local M={}
local offsets={
 office={7.30,16.2}, rollers={-17.96,-7.7}, cell={8.35,12.1},
 counter={5.05,1.63}, chest={.38,-2.4},
 fluid={-7.12,-2.29}, service={-2.83,0}, pick={-1.0,-.22},
 cart={-1.99,0}, diagnostic={2.5,-.98}, blade={-2.1,0},
}
-- The native gantry has just under four metres between its yellow uprights.
-- The hut, clock, trophy mounts and their interaction points share one datum.
M.roomWidth=.70
function M.roomX(x) return -10.68+(x+10.68)*M.roomWidth end
function M.inside(c)
 return c and math.abs(c.x+209.85)<2.6 and math.abs(c.y+28.45)<2.6 and math.abs(c.z-120.9)<1.5
end
function M.old(c)
 return c and math.abs(c.x+318)<3 and math.abs(c.y+115)<3 and math.abs(c.z-119)<2
end
function M.offset(c,k)
 if M.inside(c) then local a=offsets[k];return vec3(a[1],a[2],0) end
 return vec3(0,0,0)
end
-- Prevent a restored walking player spawning inside any permanent worktop.
-- Native warehouse laptop. Rotate the old desk locations onto the side bench.
function M.computer230(x,y,z)
 return 6.46+y-3.60,5.23+1.41-x,z-.028
end
local keepClear={{6.56,6.16,.73,1.75},{5.99,5.90,.47,.47},{-6.11,5.73,.81,1.55},{-6.22,7.48,.66,.76},{.89,6.71,1.63,.66},
 {3.73,6.97,1.47,.61},{-1.85,6.97,1.47,.61},{4.46,-.28,.65,3.52},
 {-4.78,1.475,.90,3.03}}
function M.blocked(x,y,S)
 local sx,sy=3.74,4.62
 if S and shadetree_stand and shadetree_stand.roll070 then sx,sy=shadetree_stand.roll070.coords(S) end
 if math.abs(x-sx)<.74 and math.abs(y-sy)<.83 then return true end
 for _,p in ipairs(keepClear) do
  if math.abs(x-p[1])<p[3] and math.abs(y-p[2])<p[4] then return true end
 end
 return false
end
-- The pickup sits beyond the delivery pallet, in line with the wall
-- between the roll-up doors. Leave both bay exits clear.
function M.pickup400(c,q)
 return c+q*vec3(-2.88,-19.75,.17)
end
function M.dir() return vec3(-.99138,-.13102,0):normalized() end
function M.home()
 local p=vec3(-209.85,-28.45,122.45)
 local h=castRayStatic(p,vec3(0,0,-1),4)
 p.z=h>1.25 and h<1.8 and p.z-h or 120.92
 return p,quatFromDir(M.dir(),vec3(0,0,1))
end
return M
