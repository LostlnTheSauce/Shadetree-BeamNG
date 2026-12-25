-- Per-rocker readings for a hand-turned engine. Only actual crank bolt
-- detents count. No save state, automated fault lookup or synthetic peak.
local M={}
local V=require("stgWear510")
local function wear(d)
 return d.health and d.health.damage and d.health.damage[73] or 0
end
local function exposed(d,i)
 local b,s,t=d.bottom,d.service,d.top
 local k=i>8 and 2 or 1
 return b and b.crank and t and t.chain and t.cam>0 and t.head[k]>0
  and not s.covers[k] and t.spring[i] and t.valve[i]
  and s.rockers[i] and s.torque[i]==3 and s.rods[i] and s.lifters[i]
end
local function record(S,i)
 local all=S.travel513
 if not all then return end
 local d=S.data
 local r=all[i]
 if not r then return end
 local t=d.top
 if r.engine==d and r.top==t and exposed(d,i) and r.head==t.head[i>8 and 2 or 1]
   and r.cam==t.cam and r.offset==t.offset and r.lash==shadetree_phase260.preload(d,i)
   and r.rocker==(d.performance and d.performance.fitted.rocker)
   and r.push==V.push(d,i) and r.wear==V.lifter(d,i) and r.camWear==wear(d) then return r end
 all[i]=nil
 if not next(all) then S.travel513=nil end
end
-- Detect a removed part even if an identical one is fitted before the next turn.
function M.check(S,i)
 if S.travel513 then record(S,i) end
end
function M.turn(S,before)
 local d=S.data
 local after=d.bottom.angle
 local delta=(after-before+360)%720-360
 local progress
 for i=1,16 do
  local r=record(S,i)
  if exposed(d,i) then
   if not r or r.last~=before then
    local start=shadetree_shortblock.lift(d,i,before)
    r={engine=d,top=d.top,head=d.top.head[i>8 and 2 or 1],cam=d.top.cam,offset=d.top.offset,
     rocker=d.performance and d.performance.fitted.rocker,lash=shadetree_phase260.preload(d,i),
     push=V.push(d,i),wear=V.lifter(d,i),camWear=wear(d),
     lo=start,hi=start,pos=0,left=0,right=0}
    S.travel513=S.travel513 or {}
    S.travel513[i]=r
   end
   -- Backing up and turning the same few degrees again cannot fake a cycle.
   if r.right-r.left<720 then
    r.pos=r.pos+delta
    r.left,r.right=math.min(r.left,r.pos),math.max(r.right,r.pos)
    local drop=shadetree_shortblock.lift(d,i,after)
    r.lo,r.hi=math.min(r.lo,drop),math.max(r.hi,drop)
   end
   r.last=after
   progress=math.min(progress or 720,r.right-r.left)
  end
 end
 if progress then
  return progress>=720 and "Alt I at each rocker" or "Valve travel   "..progress.." / 720°"
 end
end
function M.hint(S,h)
 if not S.inspect105 or h.kind~="service" then return end
 local i=tonumber(h.id:match("^rocker(%d+)$"))
 if not i or i<1 or i>16 or not exposed(S.data,i) then return end
 local r=record(S,i)
 local degrees=r and r.right-r.left or 0
 if degrees<720 then return "Scroll on 3/4 in crank bolt   "..degrees.." / 720°" end
 return string.format("Cyl %d %s   /   Spring travel %.1f mm",math.ceil(i/2),i%2==1 and "intake" or "exhaust",(r.hi-r.lo)*1000)
end
return M
