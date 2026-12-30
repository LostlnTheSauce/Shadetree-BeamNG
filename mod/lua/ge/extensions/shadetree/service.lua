-- Local service anchors use the carb pad as origin. Targets keep their
-- installation coordinates while removed parts go into numbered tray slots.
local M={}
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local wear510=extensions and require("stgWear510")
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local top513=wear510 and require("stgTop513")
local travel=wear510 and require("stgTravel513")
M.travel513=travel and travel.hint
M.turn513=travel and travel.turn
local mount180=extensions and require("stgMount180") or dofile("mod/lua/common/stgMount180.lua")
local up=vec3(0,0,1)
-- Match valve241.py. Dimensions in metres, measured ball centre to ball centre.
local rodLength=.216414408
local rockerCup=vec3(-.025,0,-.007)
local names={harness="Harness plug",gearbox="Bellhousing bolt",fuel="Fuel union"}
-- Clamp and plug screw in each pose. The rear flange has six independent bolts.
local links={
 harness={"loomPlug150",vec3(-.281,-.347,.008),vec3(-.281,-.347,-.023)},

}
local torque={mount=60,bolt=12,rocker=24}
local titles={mount="Mount",bolt="Cover bolt",cover="Valve cover",rocker="Rocker",rod="Pushrod",lifter="Lifter"}
local lists={mount="mounts",bolt="bolts",cover="covers",rocker="rockers",rod="rods",lifter="lifters"}

-- The vehicle reports valve float relative to the actual cam and spring
-- combination. A momentary shift overshoot is recoverable. A sustained
-- excursion can buckle the rod under the weakest spring. Stay deterministic
-- across restarts and leave the neighboring cylinder alone.
local exposure=setmetatable({},{__mode="k"})
function M.stress530(d,rpm,dt)
 local s=d.service
 if not s or s.stage~="vehicle" or rpm<3500 or not d.performance or not shadetree_performance or not shadetree_performance.status then
  exposure[d]=nil
  return
 end
 local float=shadetree_performance.status(d).float or 0
 local x=math.min(1,(float-.56)/.44)
 if x<=0 then exposure[d]=nil;return end
 local dose=(exposure[d] or 0)+dt*x*x
 exposure[d]=dose
 if dose<3.5-1e-9 then return end
 local r=shadetree_parts and shadetree_parts.repair510
 if not r or not r.setPush then return end
 exposure[d]=nil
 local at,worst=nil,-1
 for i=1,16 do
  if s.rods[i] and s.rockers[i] and r.pushWear(d,i)<=43 then
   local score=r.springWear(d,i)+r.pushWear(d,i)*.5
   if score>worst then at,worst=i,score end
  end
 end
 if not at then return end
 r.setPush(d,at,math.min(98,67+worst*.3))
 return true
end
function M.position(S,spawn,move,q)
  local d=S.data.service
  -- The car may be parked at an angle. S.rot is the room frame.
  S.engineFrame180=q
  local targets={}
  S.serviceTargets=targets
  S.coverFaces141={}
  S.tray140={}
  local bell={}
  S.bell099=bell
  -- Valvetrain seats that cannot take a part yet. Hint only, never a target.
  local blocked={}
  S.svcBlocked=blocked
  local hidden=S.bench-up*30
  local function place(key,model,p,r)
    local k="svc_"..key
    if not S.objects[k] then spawn(k,model) end
    move(k,p,r)
  end
  local function at(x,y,h) return S.mount+q*vec3(x,y,h) end
  local vehicle=d.stage=="vehicle"
  local stand=d.stage=="stand" or vehicle and shadetree_maintenance~=nil
  local tray=S.centre and S.centre+S.rot*(vec3(-1.95,-.69,.89)+(shadetree_loft130 and shadetree_loft130.offset(S.centre,"service") or vec3(0,0,0)))
  if tray then
    local deployed=S.loft130 or S.transfer or S.service or S.surgery or S.shortblock
    if not S.loft130 and (deployed or S.objects.svc_tray) then place("tray","serviceTray",deployed and tray or hidden,S.rot) end
  end
  -- The short bypass connects the pump to the intake crossover below
  -- the thermostat. Its cuffs travel with the engine, including on the stand.
  local loc=S.data.loc
  local manifold=loc and (loc.iron==0 or loc.dual==0)
  if manifold and S.data.top.pump then
    place("bypass1501","bypass1501",S.mount,q)
  else
    if S.objects.svc_bypass1501 then move("svc_bypass1501",hidden,q) end
  end
  if shadetree_systems and shadetree_systems.neck142 and shadetree_parts120 and shadetree_parts120.hardware then
    local sy=S.data.systems
    local seat=manifold and (not sy or sy.fitted.thermostat>0) and at(0,.182,-.057)
    shadetree_parts120.hardware(S,shadetree_systems.neck142,seat,q,place,hidden)
  end
  if shadetree_systems and shadetree_systems.tank183 and shadetree_parts120 and shadetree_parts120.hardware then
    -- The stays belong to the car, so an engine rocking on its mounts leaves them still.
    local sy,cm,cq=S.data.systems,S.mount,q
    if shadetree_motion806 and shadetree_motion806.rest then cm,cq=shadetree_motion806.rest(S,q) end
    local seat=vehicle and (not sy or sy.fitted.radiator>0) and cm+cq*vec3(0,.65,-.313)
    for i,x in ipairs({-.332,.332}) do
      if seat then place("stay183"..i,"bayStay090",seat+cq*vec3(x,0,.21),cq)
      elseif S.objects["svc_stay183"..i] then move("svc_stay183"..i,hidden,q) end
    end
    shadetree_parts120.hardware(S,shadetree_systems.tank183,seat,seat and cq or q,place,hidden)
  end
  local belled=vehicle and shadetree_assembly.belled186(S.data)
  -- The new housing has its own ears. A thin plate stays on the block.
  if vehicle then place("blockPlate186","blockPlate186",at(0,-.303,-.376),quatFromEuler(-math.pi/2,0,0)*q)
  elseif S.objects.svc_blockPlate186 then move("svc_blockPlate186",hidden,q) end
  for i=1,6 do
    local k="bell"..i
    if belled then
      local n=shadetree_assembly.bell230(d,i)
      local j=(i-1)%3+1
      -- Ears of u5bell1. Aim at the moving hex.
      local x=({.202,.175,.110})[j]*(i<=3 and -1 or 1)
      local z=({-.428,-.490,-.546})[j]
      if i==4 then x,z=.212,-.448 end
      local seat=at(x,-.321-(3-n)*.006,z)
      local axis=quatFromEuler(-math.pi/2,0,0)*q
      place(k,"bellBolt142",seat,quatFromEuler(0,0,n*1.7)*axis)
      -- The creeper reaches these without any engine work mode.
      bell[k]=seat+q*vec3(0,-.015,0)
      if S.service then targets[k]=bell[k] end
    elseif S.objects["svc_"..k] then move("svc_"..k,hidden,q) end
  end
  if vehicle and S.service then
    for k,off in pairs(links) do
      local on=d.links[k]
      targets[k]=S.mount+q*off[on and 3 or 2]
      for n=0,1 do
        local key=off[1]..n
        if on==(n==1) or S.objects["svc_"..key] then
          place(key,key,on==(n==1) and S.mount or hidden,q)
        end
      end
    end
    if S.pos and S.pos.fuel then targets.fuel=S.pos.fuel end
    for i=1,2 do
      local k="mount"..i
      local seat=at(i==1 and -.39 or .39,.06,-.21+(3-d.mounts[i])*.004)
      if mount180.off(S.data,i) then seat=hidden else targets[k]=seat+q*vec3(0,0,.010) end
      place(k,"capBolt1100",seat,quatFromEuler(0,0,d.mounts[i]*1.7)*q)
    end
    S.svcFittings=true
  elseif S.svcFittings then
    for _,k in ipairs({"mount1","mount2","bell1500","bell1501","loomPlug1500","loomPlug1501" }) do if S.objects["svc_"..k] then move("svc_"..k,hidden,q) end end
    S.svcFittings=nil
  end
  if (vehicle and not stand) or not tray then
    if S.svcModels then
      for k in pairs(S.svcModels) do move("svc_"..k,hidden,q) end
      S.svcModels=nil
    end
    return
  end
  -- The engine leaves its mounts behind on the frame. With a second engine on
  -- the stand the car still draws its own.
  mount180.position(S,q,place,at,hidden,S.service and targets,
    vehicle and S.service or not vehicle and not S.primary1000 and S.data.vehicle600~=nil and S.carBay181~=nil)
  S.svcModels=S.svcModels or {}
  local function part(k,model,p,r)
    S.svcModels[k]=true
    place(k,model,p,r)
  end
  if shadetree_accessories then shadetree_accessories.position(S,q,part,at,hidden) end
  if shadetree_phase260 and S.data.bottom then
    local y,extra=shadetree_phase260.turnSeat(S.data)
    if targets.auxpulley and not S.grip10 then targets.auxpulley=at(.055,.446,-.360) end
    local on=S.data.bottom.crank and extra
    if on or S.objects.svc_turn260 then
      local angle=S.angle806 or S.data.bottom.angle
      part("turn260","turn260",on and at(0,y,-.379) or hidden,quatFromEuler(0,-math.rad(angle),0)*q)
    end
    local loose=shadetree_front1100 and shadetree_front1100.centre186(S.data)
    if vehicle and stand and S.service and S.data.bottom.crank and not S.grip10 and (loose or 3)==3 then
      targets.turn260=at(0,y+.010,-.379)
    end
  end
  if shadetree_front1100 then shadetree_front1100.position(S,q,part,at,hidden) end
  if shadetree_turbo130 then
    shadetree_turbo130.position120(S,q,part,at,hidden)
    if shadetree_parts120 then shadetree_parts120.efiHardware(S,q,part,hidden,"turbo130") end
  end
  if shadetree_street120 then
    shadetree_street120.position120(S,q,part,at,hidden)
    if shadetree_parts120 then shadetree_parts120.efiHardware(S,q,part,hidden,"street120") end
  end
  if shadetree_efi120 then
    shadetree_efi120.position120(S,q,part,at,hidden)
    if shadetree_parts120 then shadetree_parts120.efiHardware(S,q,part,hidden) end
  end
  for bank=1,2 do
    local sign=bank==1 and -1 or 1
    local bankAxis=quatFromEuler(0,-sign*math.pi/4,0)*q
    local origin=at(sign*.1621,0,-.2169)
    local function at(x,y,h) return origin+bankAxis*vec3(x-sign*.225,y,h+.207) end
    local fitted=d.covers[bank]
    -- Factory and tall shells have pressed seats at +52 mm on both copies.
    local style=S.data.finish and S.data.finish.style or 1
    local seatX=(style==1 or style==4) and .052 or .055
    local seatZ=style==1 and .100 or style==4 and .127 or .102
    local cover=fitted and at(sign*.225,0,-.110) or tray+S.rot*vec3(sign*.50,0,.008)
    local axis=fitted and (bank==1 and quatFromEuler(0,0,math.pi)*bankAxis or bankAxis) or S.rot
    part("cover"..bank,"cover",cover,axis)
    if fitted and stand and S.service and S.rear1000 then
      -- Inset the shell past its rounded edges (covers1100.py). Use the
      -- displayed axes so bank, cover height and stand tilt stay in sync.
      local box=aim130.box(cover+axis*vec3(0,0,seatZ*.5),axis,.125,.57,seatZ-.004)
      box.id="cover"..bank
      S.coverFaces141[#S.coverFaces141+1]=box
    end
    if not fitted then S.tray140["cover"..bank]=cover+up*.056 end
    if wear510 and wear510.tin080 then
      local grime=wear510.tin080(S.data,bank)
      local shell=S.visuals and S.visuals["svc_cover"..bank]
      if shell and cond180.known(shell[2]) then grime=nil end
      local key="tin080"..bank
      if grime then
        part(key,wear510.mesh(S,"svc_"..key,grime),cover,axis)
      elseif S.objects["svc_"..key] then move("svc_"..key,hidden,axis) end
    end
    if stand and S.service and (not S.data.top or S.data.top.head[bank]~=0) then
      -- Aim anywhere down a fitted shell. Keep the empty lip clear of the
      -- rocker row, but allow the loose shell to seat over the bank centre.
      local body=S.rear1000 and (fitted or S.grip10)
      targets["cover"..bank]=at(sign*.225,body and 0 or .281,body and seatZ-.110 or -.014)
    end
    for j=0,3 do
      local i=(bank-1)*4+j+1
      local key="bolt"..i
      local y=j<2 and -.145 or .145
      local p=cover+axis*vec3(j%2==0 and -seatX or seatX,y,seatZ+(3-d.bolts[i])*.003)
      part(key,"lidBolt1100",p,quatFromEuler(0,0,d.bolts[i]*1.7)*axis)
      if fitted and stand and S.service then targets[key]=p+axis*vec3(0,0,.007) end
    end
    for j=1,8 do
      local i=(bank-1)*8+j
      local y=(j-4.5)*.068
      local drop,cam,transmitted=0,0,nil
      if S.data.bottom and shadetree_shortblock then drop,cam,transmitted=shadetree_shortblock.lift(S.data,i,S.angle806) end
      if S.travel513 and travel then travel.check(S,i) end
      -- The tappet foot rides a 17 mm base circle. The 53 mm body slides in
      -- the fixed cast boss, leaving 7 mm exposed with the valve closed.
      local liftAxis=bankAxis*up
      local centre=S.mount+q*vec3(0,y+sign*.014,-.210)
      local socket=centre+liftAxis*.063
      local rest=centre+liftAxis*.070
      local cup=rest+liftAxis*(transmitted or cam)
      local function small(k,p,turn,slot)
        local fittedPart=d[lists[k]][i]
        local id=k..i
        local stock=S.data.parts
        local spare=stock and stock.tray142 and stock.tray142[id]
        local empty=stock and stock.empty510 and stock.empty510["service:"..id]
        local pocket=(spare or not fittedPart and not empty) and tray+S.rot*vec3(sign*slot,(j-4.5)*.105,.008)
        local pos=fittedPart and p or not spare and pocket or hidden
        local model=k=="rod" and "push150" or k
        if k=="rod" and wear510 then
          model=wear510.mesh(S,"svc_rod"..i,wear510.push(S.data,i)>43 and "pushBent530" or model)
        elseif k=="lifter" and wear510 then
          model=wear510.mesh(S,"svc_lifter"..i,wear510.worn(model,wear510.lifter(S.data,i)))
        end
        part(id,model,pos,fittedPart and turn or S.rot)
        -- Only a pocket whose matching seat was filled by a different
        -- part needs a second mesh. Reuse it until the player picks it up.
        local key="stock142"..id
        if spare then
          local stockMesh=k=="rod" and (spare.w>43 and "pushBent530" or "push150") or wear510 and wear510.worn(k,spare.w) or k
          part(key,stockMesh,pocket,S.rot)
        elseif S.svcModels[key] then move("svc_"..key,hidden,S.rot);S.svcModels[key]=nil end
        if pocket then S.tray140[id]=pocket+up*(k=="rod" and .085 or .027) end
      end
      -- A 38 mm valve arm and 25 mm pushrod arm meet the existing axes.
      -- Turn about the trunnion. Reverse the fork on the opposite bank.
      local installed=d.rockers[i]
      local pivot=at(sign*.215,y,-.041)
      local base=bank==1 and quatFromEuler(0,0,math.pi)*bankAxis or bankAxis
      local turn=drop>0 and quatFromEuler(0,-math.asin(math.min(1,drop/.038)),0)*base or base
      -- The sleeve is fixed in the head halfway across the pushrod sweep.
      -- Follow the moving rocker cup rather than hinging the rod on the rim.
      local guide=at(sign*.162601937,y+sign*.004541343,-.1075)
      local normal=(pivot+base*rockerCup-rest):normalized()
      local lateral=q*vec3(1,0,0)
      local guideAxis=quatFromDir(normal:cross(lateral):normalized(),normal)
      local bowed=installed and d.rods[i] and wear510 and wear510.push(S.data,i)>43
      local stroke=(drop>0 or bowed) and (pivot+turn*rockerCup-cup)
      local shaft=stroke and stroke:normalized() or normal
      local rodAxis=stroke and quatFromDir(shaft:cross(lateral):normalized(),shaft) or guideAxis
      local arms=S.data.parts and S.data.parts.arms142
      local pocket=arms and arms[i] or i
      local cradle=installed and pivot or tray+S.rot*vec3(pocket<=8 and -.328 or .328,((pocket-1)%8-3.5)*.105,.019)
      part("rocker"..i,"rockerWork1100",cradle,installed and turn or S.rot)
      if not installed then S.tray140["rocker"..i]=cradle+up*.01 end
      if shadetree_phase260 then
        local n=shadetree_phase260.preload(S.data,i)
        local screw=pivot+turn*vec3(-.025,0,-n*.00045)
        local id="lash"..i
        part(id,"adjust260",installed and screw or hidden,quatFromEuler(0,0,n*math.pi/3)*turn)
        if installed and stand and S.service and not fitted and d.torque[i]==3 then
          targets[id]=screw+turn*vec3(0,0,.010)
        end
      end
      small("rod",cup,rodAxis,.20)
      -- As the bow takes up motion, its projected length shortens. Keep
      -- the upper ball seated against the moving cup, including lash.
      if bowed and shadetree_shortblock and shadetree_shortblock.pushLength530 then
        shadetree_shortblock.pushLength530(S,i,stroke:length())
      end
      -- The shell follows a worn cam nose. Only the cup loses plunger travel.
      local shell=top513 and top513.lift(S.data,i,cam) or cam
      small("lifter",rest+liftAxis*(shell-.053),bankAxis,.088)
      local top=S.data.top
      local spring=not top or top.head[bank]~=0 and top.spring[i]
      local head=not top or top.head[bank]~=0
      -- Fixed lifter bore and pushrod guide on the rod axis. Empty seats show
      -- a dark hole in a bright ring, so the lifter -> guide -> cup route reads.
      part("seat"..i,"liftSeat150",socket,bankAxis)
      part("guide"..i,"rodGuide150",head and guide or hidden,guideAxis)
      part("post"..i,"post1100",head and not fitted and at(sign*.215,y,-.117) or hidden,base)
      local coil=wear510 and wear510.mesh(S,"svc_spring"..i,top513.spring(S.data,i)) or "spring"
      part("spring"..i,coil,spring and at(sign*.253,y,-.108) or hidden,bankAxis)
      if S.data.bottom and shadetree_shortblock then shadetree_shortblock.spring(S,i,drop) end
      -- Rocker fasteners stay with the removed arm.
      local axisNut=installed and bankAxis or S.rot
      local nut=cradle+axisNut*vec3(0,0,.008+(3-d.torque[i])*.003)
      part("pivot"..i,"lockNut1100",fitted and installed and hidden or nut,quatFromEuler(0,0,d.torque[i]*1.7)*axisNut)
      if stand and S.service and not fitted then
        if d.rods[i] and spring then targets["rocker"..i]=installed and nut+bankAxis*vec3(0,0,.0125) or pivot end
        -- A fitted rod is held by its top. An empty one aims at the guide.
        local rodAt=d.rods[i] and cup+shaft*rodLength or guide+normal*.0014
        if not installed and d.lifters[i] and head then targets["rod"..i]=rodAt end
        if not d.rods[i] and (not top or top.cam~=0 or d.lifters[i]) then targets["lifter"..i]=d.lifters[i] and cup or socket end
        -- Seats that are visible but not ready explain the missing step.
        if not d.lifters[i] and top and top.cam==0 then
          blocked["lifter"..i]={socket,"Lifter "..i.."   fit the cam first"}
        end
        if head and not d.rods[i] and not d.lifters[i] then
          blocked["rod"..i]={guide+normal*.0014,"Pushrod "..i.."   fit lifter "..i.." first"}
        end
        if head and not installed and not (d.rods[i] and spring) then
          blocked["rocker"..i]={pivot,"Rocker "..i..(d.rods[i] and "   fit valve spring "..i.." first" or "   fit pushrod "..i.." first")}
        end
      end
    end
  end
end

-- Score the projected direction, so a nearby fastener cannot mask a better
-- aligned recessed hole. Retain the original close-up radius and wall check.
local sockets={"^cam$","^head%d$","^crank$","^piston%d$"}
-- BeamNG's static ray misses the driving car and the workshop props. Check
-- the sightline in the same frame as the fitted parts (including a rolled stand).
local function sight180(S,eye,p,bank)
  if not S.mount or not S.rot or not S.centre then return true end
  local vehicle=S.data.service and S.data.service.stage=="vehicle" and not S.transfer
  local q=S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
  local across=q*vec3(1,0,0)
  local e,t=eye-S.mount,p-S.mount
  local x,u=e:dot(across),t:dot(across)
  -- No selecting the opposite bank through the block.
  if bank and math.abs(u)>.001 and x*u<0 then return false end
  if not vehicle or math.abs(x)<.678 or math.abs(u)>=.678 then return true end
  local a=S.data.vehicle600
  if a and a.panels and a.panels[x<0 and "fender_L" or "fender_R"]==0 then return true end
  -- Inner edge at fe15..18 relative to the V8 airb node minus .130 m.
  local lip=e+(t-e)*(((x<0 and -.678 or .678)-x)/(u-x))
  local y=lip:dot(q*vec3(0,1,0))
  return y<-.46 or y>.57 or lip:dot(q*up)>.157-.033*math.max(0,y)
end
function M.clearPlug180(S,eye,p) return sight180(S,eye,p,true) end
function M.clearFender180(S,eye,p) return not aim130.hidden186(S,eye,p) and sight180(S,eye,p,false) end

-- Clip one interval of the ray to a slab. A nearly parallel sightline is
-- either entirely clear of the slab or inside it for the whole interval.
local function clip180(a,b,x,d,lo,hi)
  if a>b then return a,b end
  if math.abs(d)<1e-7 then
    if x<lo or x>hi then return 1,0 end
    return a,b
  end
  local l,h=(lo-x)/d,(hi-x)/d
  if l>h then l,h=h,l end
  return math.max(a,l),math.min(b,h)
end
-- The actual air cleaner silhouette, from the bottom plate to the
-- current top. A side view can still reach a fuel union below the plate.
function M.cleaner141(S,eye,f,limit)
  local d=S.data
  local p=S.pos and S.pos.base
  if not (p and d.loc and d.loc.base==0 and S.rear1000) or S.twin900 then return end
  local axis=(S.engineFrame180 or S.rot)*up
  local scale=S.stack800 or 1
  local v=eye-p
  local a,c=v:dot(axis),f:dot(axis)
  local h=d.loc.lid==0 and .086 or d.loc.filter==0 and .066 or .013
  local lo,hi=clip180(.025,limit,a,c,-.004,h*scale+.005)
  if lo>hi then return end
  local u,w=v-axis*a,f-axis*c
  local speed=w:dot(w)
  local t=-u:dot(w)/math.max(speed,1e-10)
  local closest=u+w*t
  local span=(.173*scale+.005)^2-closest:dot(closest)
  if span<0 then return end
  if speed<1e-10 then return lo end
  local half=math.sqrt(span/speed)
  if math.max(lo,t-half)<=math.min(hi,t+half) then return math.max(lo,t-half) end
end
-- Dynamic car panels are absent from castRayStatic. Test the closed hood in
-- the engine frame, leaving access below the panel and to the grille itself.
function M.throughHood180(S,eye,f)
  if S.hood180~="closed" or S.transfer or S.coach or S.under or S.truck700 or S.spray or not S.mount then return false end
  local q=S.engineFrame180 or S.axis180 or S.rot
  local u=q*up
  local e=eye-S.mount
  local h,c=e:dot(u),f:dot(u)
  if h<.095 or c>=0 then return false end
  local x,y=q*vec3(1,0,0),q*vec3(0,1,0)
  local a,b=clip180(0,2.6,h,c,.095,.215)
  a,b=clip180(a,b,e:dot(x),f:dot(x),-.69,.69)
  a,b=clip180(a,b,e:dot(y),f:dot(y),-.49,.85)
  return a<=b
end
function M.clearIntake180(S,eye,f,p)
  if not S.mount or not S.rot or not S.centre then return true end
  if not M.clearFender180(S,eye,p) then return false end
  local d,q=S.data,S.engineFrame180 or S.transfer and S.transfer.rot or S.rot
  local e=eye-S.mount
  local depth=(p-eye):dot(f)-.01
  local right,front,u=q*vec3(1,0,0),q*vec3(0,1,0),q*up
  local x,y,h=e:dot(right),e:dot(front),e:dot(u)
  local a,b,c=f:dot(right),f:dot(front),f:dot(u)
  -- A ray through the air horn must not reach a far-side intake bolt.
  -- Use the fitted origin so spacers, raised decks and stand rotation follow it.
  local body=shadetree_assembly.installed(d)
  local origin=body and S.pos and S.pos[body]
  if origin and not S.twin900 then
    local delta=origin-S.mount
    local l,r=clip180(0,depth,h-delta:dot(u),c,.001,.106*(S.stack800 or 1))
    l,r=clip180(l,r,x-delta:dot(right),a,-.055,.055)
    l,r=clip180(l,r,y-delta:dot(front),b,-.051,.051)
    if l<=r then return false end
  end
  -- Coil can, model base z=-.097. Test the actual aim ray, not the
  -- generously sized grab region of the manifold behind it.
  if d.spark and d.spark.coil then
    local l,r=clip180(0,depth,h,c,-.097,.023)
    local xx,yy=x-.235,y+.32
    local t=math.max(l,math.min(r,-(xx*a+yy*b)/math.max(a*a+b*b,1e-9)))
    if l<=r and (xx+a*t)^2+(yy+b*t)^2<.041^2 then return false end
  end
  local covers=d.service and d.service.covers
  if covers then
    local zmax=d.finish and d.finish.style==4 and .122 or .098
    for i=1,2 do
      if covers[i] then
        local s=i==1 and -1 or 1
        -- Bank axes at 45 degrees. Inset slightly to clear rolled edges.
        local xx,zz=s*x-.2307,h+.1483
        local l,r=clip180(0,depth,y,b,-.284,.284)
        l,r=clip180(l,r,(xx-zz)*.7071,(s*a-c)*.7071,-.059,.059)
        l,r=clip180(l,r,(xx+zz)*.7071,(s*a+c)*.7071,.002,zmax)
        if l<=r then return false end
      end
    end
  end
  return true
end

-- Position tables also describe empty mounts for the carried-part pickers.
-- Leave those intact, but never enter vacant seats into normal aim scoring.
-- In particular zero turns on a captive bolt is not an empty seat.
local function occupied(S,kind,k,colors)
  local d=S.data
  if not kind or not S.rear1000 or not d.bay1000 then return true end
  if shadetree_minors1000 and shadetree_minors1000.unsupplied152(d,kind,k) then return true end
  if kind=="shortblock" or kind=="surgery" then
    if colors and colors[k]==0 and not k:match("[Bb]olt%d+$") and k~="oil" and k~="coolant" then return false end
  elseif kind=="service" then
    if k:match("^aux") and shadetree_accessories and shadetree_accessories.state then return shadetree_accessories.state(d,k) end
    if k:match("^rubber") then return not mount180.off(d,tonumber(k:sub(-1))) end
    if k:match("^street") and shadetree_street120 then
      for _,r in ipairs(shadetree_street120.parts120(d)) do if r.id==k then return r.installed end end
    end
  elseif kind=="maintenance" then
    if k=="drain" and not d.bottom.pan or k=="filter" and not d.bottom.filter then return false end
    if d.systems and d.systems.fitted and d.systems.fitted[k]==0 then
      return k=="fuelFilter" and d.systems.element
    end
  end
  if shadetree_minors1000 then
    local part=shadetree_minors1000.part(d,kind,k)
    if part then return part.on end
  end
  return true
end
function M.aim(S,eye,f,targets,radius,colors,limit,skipFills,allow)
  limit=limit or math.min(2.6,castRayStatic(eye,f,3)+.065)
  local pattern=S.carry and sockets[S.carry.kind]
  local key,best,error,direct,depth
  local face,faceDepth,faceAngle
  local plain,plainScore,plainAngle,body
  local kind=targets==S.serviceTargets and "service" or targets==S.surgeryTargets and "surgery"
    or targets==S.bottomTargets and "shortblock" or targets==S.sparkTargets and "spark"
    or targets and targets==S.bell099 and "service" or targets and targets==S.maintenanceTargets and "maintenance"
    or colors and colors==S.bottomColors and "shortblock"
  local cleaner=kind=="service" and targets and targets.fuel and M.cleaner141(S,eye,f,limit)
  local tools=shadetree_tools1000
  -- Chassis bolts share the wrench help, not the engine's access checks.
  local under=targets and targets==S.underTargets and S.under and not S.under.hand
  local gear=kind or under and "under"
  local size=gear and S.rear1000 and not (S.bare10 or S.hand or S.carry or S.grip10)
    and tools and tools.current and tools.spec and gameplay_walk and gameplay_walk.isWalking()
    and tools.current(S.data).size
  for k,p in pairs(targets or {}) do
    -- A fitted piston is still an aim target. Let the fit check explain
    -- an occupied bore instead of selecting an empty one behind it.
    if not (skipFills and (k=="oil" or k=="coolant"))
       and not (k=="fuel" and cleaner and (p-eye):dot(f)>cleaner+.006)
       and (not pattern or (colors and (colors[k]==0 or S.carry.kind==4) and k:match(pattern))) then
      local v=p-eye
      if kind=="service" and S.rear1000 and S.rot and (k=="cover1" or k=="cover2")
        and S.data.service.covers and S.data.service.covers[k=="cover1" and 1 or 2] then
        local axis=(S.engineFrame180 or S.rot)*vec3(0,1,0)
        local lateral=axis-f*axis:dot(f)
        local norm=lateral:dot(lateral)
        if norm>.001 then
          local dy=math.max(-.245,math.min(.245,-v:dot(lateral)/norm))
          v=v+axis*dy
        end
      end
      local t=v:dot(f)
      if t>.05 and t<=limit then
        local r=(v-f*t):length()
        local near=(k=="turn" or k=="turn260") and .020 or k:match("^lash%d+$") and .012
          or kind=="service" and k:match("^front") and .025
          or kind=="service" and k:match("^fixthermostat") and .022
          or kind=="maintenance" and k=="thermostat" and .036
          or kind=="service" and k:match("^bolt%d$") and S.rear1000 and .026
          or kind=="maintenance" and k=="coolantFill" and S.data.service.stage=="stand" and .017
        if r<(near or math.max(radius<.05 and radius+.005 or radius,t*(pattern and .035 or .026)))
          and (pattern or occupied(S,kind,k,colors))
          and (not kind or aim130.access(S,kind,k,eye,p))
          and not (kind=="maintenance" and k=="coolantFill" and S.data.service.stage=="stand"
            and (shadetree_dipstick130 or aim130.engineBetween(S,eye,f,t)))
          and (not ((kind=="spark" or targets==S.diagnosisTargets) and (k:match("^plug%d") or k:match("^wire%d"))) or M.clearPlug180(S,eye,p))
          and (not allow or allow(k,r/t)) then
          local angle=r/t
          local score=angle
          local spec=size and tools.spec(gear,k)
          -- Judge a chassis part without any wrench help first, so a bolt
          -- beside it never makes the part harder to take.
          if size and not kind then
            local raw=angle*(S.hold and S.hold.key==k and .84 or 1)
            if r<.0035 then raw=angle*.18 end
            if not plain or raw<plainScore or raw==plainScore and k<plain then
              plain,plainScore,plainAngle,body=k,raw,angle,not spec
            end
          end
          -- Give open slots and the next torque-sequence bolt a modest edge
          -- over completed work. Direct aim always wins, even for removal.
          if colors and colors[k]~=3 then
            -- Prioritize the requested fastener and the next operation on each valve.
            local nextUp=colors[k]==4 or (colors[k]==0 and k:match("^spring%d"))
            score=angle*(nextUp and .31 or .55)
          end
          if k:match("^lifter%d") and not S.data.service.lifters[tonumber(k:sub(7))] then score=angle*.8 end
          -- Matching tools help only on the edge. Never move the centre
          -- of a correctly aimed pick to a neighbouring fastener.
          if size then
            if spec and spec.size==size then
              score=score*.74
              -- A little drift after turning is OK, but a direct hit always wins.
              local last=S.stroke106
              if last and last.kind==gear and last.id==k and r>.005 and r<.023 then score=score*.35 end
              -- A shallow look down the cap row can put the projected
              -- centre of the next cap behind the near bolt's flat.
              if kind and r<.005 and (not faceDepth or t<faceDepth) then
                face,faceDepth,faceAngle=k,t,angle
              end
            end
          end
          -- A near-side cover hex remains usable up to the edge of the
          -- pressed rib. The broad shell and distant belt must not take
          -- the next scroll while the tool is still over the same boss.
          if size=="3/8" and kind=="service" and k:match("^bolt%d$") and r<.020 then score=score*.52 end
          if S.hold and S.hold.key==k then score=score*.84 end
          if kind or spec then score=score*aim130.weight(S,gear,k,r) end
          if r<.0035 then score=angle*.18 end
          if k==face and r<.005 then score=angle*.12 end
          -- Down the bore the empty guide sits just in front of its fitted
          -- lifter. Offer the next step, the pushrod, before pulling the lifter.
          local rods=kind=="service" and S.data and S.data.service and S.data.service.rods
          if kind=="service" and rods and k:match("^rod%d") and not rods[tonumber(k:sub(4))] then score=score*.65 end
          if not best or score<best or score==best and k<key then
            key,best,error,direct,depth=k,score,angle,r<.0035 or k==face and r<.005,t
          end
        end
      end
    end
  end
  if face and face~=key and faceDepth+.02<depth and error>1e-6 then
    return face,faceAngle,faceAngle*.18,true
  end
  if body then return plain,plainAngle,plainScore end
  return key,error,best,direct
end

-- Amber brackets remain legible over both pale metal and dark recesses.
function M.focus(eye,dir)
  local n=dir:normalized()
  local r=vec3(n.y,-n.x,0)
  if r:length()<.001 then r=vec3(1,0,0) else r=r:normalized() end
  local p=eye+n*.49
  for _,sign in ipairs({-1,1}) do
    debugDrawer:drawSphere(p+r*(sign*.008),.0022,ColorF(.12,.07,.03,1))
    debugDrawer:drawSphere(p+r*(sign*.008)-n*.002,.0016,ColorF(1,.65,.17,1))
  end
end

function M.target(S,eye,f)
  return M.aim(S,eye,f,S.serviceTargets,S.data.service.stage=="vehicle" and .083 or .033)
end

local function state(S,k)
  if k=="turn260" then return true,"efi","Crank" end
  if k:match("^lash%d+$") then return true,"efi","Preload" end
  local d=S.data.service
  if shadetree_parts120 and k:match("^fix") then
    local spec=shadetree_parts120.spec(k)
    return shadetree_parts120.level(S.data,k),"fix",spec.label,spec.torque
  end
  if shadetree_parts120 and (k:match("^efi") or k:match("^turbo") or k:match("^street") or k:match("^rubber") or k:match("^track")) then return true,"efi",shadetree_parts120.label(S.data,"service",k) or k end
  if shadetree_front1100 and k:match("^front") then return shadetree_front1100.label(S.data,k) end
  if k:match("^aux") then return shadetree_accessories.state(S.data,k) end
  local j=tonumber(k:match("^bell([1-6])$"))
  if j then return shadetree_assembly.bell230(d,j),"bell","Bellhousing bolt "..j,50 end
  if k=="fuel" then return S.data.links.fuel,nil,names[k] end
  if names[k] then return d.links[k],nil,names[k] end
  local kind,index=k:match("^(%a+)(%d+)$")
  local i=tonumber(index)
  local value=d[lists[kind]][i]
  local title=titles[kind].." "..index
  if kind=="rocker" and value then value=d.torque[i] end
  return value,kind,title
end
function M.label(S,k)
  if k=="turn260" and shadetree_phase260 then return shadetree_phase260.turnLabel(S.data) end
  if shadetree_phase260 and k:match("^lash%d+$") then return shadetree_phase260.lashLabel(S.data,tonumber(k:sub(5))) end
  if shadetree_parts120 and (k:match("^efi") or k:match("^turbo") or k:match("^street") or k:match("^aux") or k:match("^rubber") or k:match("^track")) then return shadetree_parts120.label(S.data,"service",k) or k end
  local value,kind,title=state(S,k)
  if k=="gearbox" then return title..(value and "   E release" or "   E secure") end
  if names[k] then return title..(value and "   E disconnect" or "   E connect") end
  if type(value)=="number" then
    return title.."   "..value.."/3   Scroll"..(kind=="rocker" and value==0 and "   E lift" or "")
  end
  if kind=="cover" and value and S.rear1000 then
    local first=k=="cover1" and 1 or 5
    local count=0
    for i=first,first+3 do if S.data.service.bolts[i]~=0 then count=count+1 end end
    return title..(count==0 and "   E lift off" or "   "..count.." bolt"..(count==1 and "" or "s").." still attached")
  end
  if kind=="lifter" or kind=="rod" or kind=="rocker" then
    -- Same names as the work card and the fit message. Point at the next part.
    local i=k:match("%d+$")
    local after=kind=="lifter" and "   then pushrod "..i or kind=="rod" and "   then rocker "..i or ""
    return title..(value and "   K remove" or "   K fit"..after)
  end
  return title..(value and "   K remove" or "   K fit")
end
-- Nearest visible seat that is not ready, for the prompt when no target is aimed.
function M.blocked(S,eye,f)
  local seats={}
  for k,v in pairs(S.svcBlocked or {}) do seats[k]=v[1] end
  local k=next(seats) and M.aim(S,eye,f,seats,.033)
  return k and S.svcBlocked[k][2],k
end
function M.draw(S)
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local active=M.target(S,eye,f)
  local d=S.data.service
  local text="Covers, rockers & accessories    /    Ctrl Shift E hoist"
  if d.stage=="stand" then text="Stand "..(d.index*45).." deg   K at red handle to turn   Alt T tools" end
  if d.stage=="hoist" then text="On crane   Ctrl Shift E to stand"
  elseif active then text=M.label(S,active)
  elseif d.stage=="stand" and S.service then text=M.blocked(S,eye,f) or text end
  for k,p in pairs(S.serviceTargets or {}) do
    local dir=p-eye
    if dir:length()<2.6 and dir:dot(f)>.05 then
      local value=state(S,k)
      local color=ColorF(.15,.75,1,.95)
      if value==true or value==3 then color=ColorF(.27,.94,.52,.92)
      elseif value==1 or value==2 then color=ColorF(1,.58,.12,.98) end
      if k==active then color=ColorF(1,.92,.50,1) end
      if k==active then M.focus(eye,dir) end
      if k==active or dir:dot(f)>.978*dir:length() or not shadetree_mode800 or not shadetree_mode800.active() then
        debugDrawer:drawSphere(eye+dir:normalized()*.5,k==active and .0045 or .00175,color)
      end
    end
  end
  debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
  if not active and d.stage~="hoist" then return shadetree_workshop.hint() end
 shadetree_workshop.hint("SERVICE",text)
end
return M
