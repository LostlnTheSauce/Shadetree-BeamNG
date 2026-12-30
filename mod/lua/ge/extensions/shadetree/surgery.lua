-- Detached engine components. All coordinates in metres from the carb pad.
local aim130=extensions and require("stgAim130") or dofile("mod/lua/common/stgAim130.lua")
local M={}
local wear510=extensions and require("stgWear510")
local top513=wear510 and require("stgTop513")
local up=vec3(0,0,1)
local names={"Factory cam","RV cam","Street cam","Street/Strip cam","Competition cam",
 "Factory head","Street head","Competition head","Bare factory head","Bare street head","Bare competition head"}
local drive={
 -- key, mesh, label, origin Y/Z, marker X/Y/Z
 -- The belt mesh is already 40 mm ahead of its origin.
 {"belt","belt","Water pump V-belt",.360,-.21,.07,.400,-.30},
 {"pump","waterPump","Water pump",.36,-.21,0,.418,-.195},
 {"balancer","balancer","Balancer",.36,-.379,-.052,.412,-.379},
 {"cover","timingCover","Timing cover",.314,-.21,-.063,.36,-.238},
 {"seal","timingSeal","Cover gasket",.314,-.21,.082,.322,-.235},
 {"chain","chain","Chain",.334,-.21,-.065,.343,-.302},
 {"camgear","camgear","Cam gear",.334,-.21,.038,.343,-.184},
 {"crankgear","crankgear","Crank gear",.334,-.379,-.024,.346,-.379},
 {"cam","camshaft","Camshaft",.31,-.21,0,.314,-.21}
}
local function selected(t)
 return (shadetree_engineering and shadetree_engineering.nextLabel(t,t.selected) or names[t.selected]).." x"..t.stock[t.selected].."   E at the parts table"
end
function M.position(S,spawn,move,q)
 local d=S.data.service
 local t=S.data.top
 local points,labels,colors={},{},{}
 S.surgeryTargets,S.surgeryLabels,S.surgeryColors=points,labels,colors
 S.solids099=nil
 S.bankSeats130={}
 local hidden=S.bench-up*30
 if (d.stage=="vehicle" and not shadetree_maintenance) or not S.centre or not t then
   for k in pairs(S.topModels or {}) do move(k,hidden,q) end
   S.topModels=nil
   return
 end
 S.topModels=S.topModels or {}
 local function at(x,y,z) return S.mount+q*vec3(x,y,z) end
 local function put(key,model,p,r)
   local k="top_"..key
   if p and not S.objects[k] then spawn(k,model) end
   if S.objects[k] then
     move(k,p or hidden,r or q)
     S.topModels[k]=true
   end
 end
 local active=(S.surgery or S.carry and S.carry.kind<=2) and d.stage~="hoist" and d.index==0
 local engineAt=at
 -- Heads and manifolds can be grabbed anywhere on the casting.
 -- In the car only from above the fender, and never over a bolt behind it.
 local solids=(d.stage=="stand" or d.stage=="vehicle") and {} or nil
 if solids then solids.bay=d.stage=="vehicle" end
 S.solids099=solids
 local function seat(id,p,r,x,y,z,w,l,h,installed)
   local box=aim130.box(p+r*vec3(x,y,z+h*.5),r,w,l,h)
   box.id=id
   S.bankSeats130[id]=box
   if installed and solids then solids[#solids+1]=box end
 end
 local function mark(key,x,y,z,title,present,extra)
   if not active then return end
   points[key]=at(x,y,z)
   labels[key]=title..(present and "   E remove" or "   E fit")..(extra or "")
   colors[key]=present and 3 or 0
 end
 for b=1,2 do
   local s=b==1 and -1 or 1
   local axis=quatFromEuler(0,-s*math.pi/4,0)*q
   at=function(x,y,h) return engineAt(s*.1621,0,-.2169)+axis*vec3(x-s*.225,y,h+.207) end
   local r=b==1 and quatFromEuler(0,0,math.pi)*axis or axis
   local header=b==1 and quatFromEuler(0,0,math.pi)*q or q
   local fitted=t.head[b]>0
   local bank="   Bank "..b
   for variant=1,3 do
     put("head"..b.."_"..variant,"head"..variant,t.head[b]==variant and at(s*.225,0,-.203),r)
   end
   put("gasket"..b,wear510 and wear510.mesh(S,"top_gasket"..b,wear510.gasket(S.data,b)) or "headSeal",t.gasket[b] and at(s*.225,0,-.207),r)
   local label="Header"
   if shadetree_accessories then
     local mesh,name=shadetree_accessories.header(S.data,b)
     label=name
     for _,m in ipairs({"auxIron","auxShort","auxLong"}) do
       put(m..b,b==1 and m.."Left" or m,m==mesh and t.exhaust[b] and engineAt(s*.238,0,-.237),header)
     end
   else
     put("exhaust"..b,"header",t.exhaust[b] and engineAt(s*.238,0,-.237),header)
   end
   if fitted then mark("exhaust"..b,s*.348,.16,-.153,label..bank,t.exhaust[b]) end
   if active or fitted and t.exhaust[b] then
     local mesh=shadetree_accessories and shadetree_accessories.header(S.data,b)
     local x=shadetree_bounds1000 and mesh and shadetree_bounds1000[mesh..(b==1 and "Left" or "")]
     x=x or {x=.0633,y=b==1 and .062 or -.062,z=-.233,w=.1334,l=.634,h=.261}
     seat("exhaust"..b,engineAt(s*.238,0,-.237),header,x.x,x.y,x.z,x.w,x.l,x.h,fitted and t.exhaust[b])
   end
   if not d.covers[b] then
     seat("head"..b,at(s*.225,0,-.203),r,-.0165,0,0,.179,.61,.092,fitted)
     seat("gasket"..b,at(s*.225,0,-.207),r,-.0165,0,0,.179,.61,.004)
   end
   if not d.covers[b] then
     if not fitted then mark("gasket"..b,s*.224,-.12,-.206,"Head gasket"..bank,t.gasket[b]) end
     mark("head"..b,s*.217,.284,-.119,fitted and (shadetree_engineering and shadetree_engineering.installedLabel(t,"head"..b) or names[t.head[b]+5])..bank or "Head"..bank,fitted,
       not fitted and "   "..selected(t) or "")
   end
   local start=(b-1)*8
   for j=1,8 do
     local i=start+j
     local y=(j-4.5)*.068
     local n=t.bolt[i]
     local bolt="bolt"..i
     local inner=j%2==0
     local boltY=(math.floor((j-1)/2)-1.5)*.136
     local seat=at(s*(inner and .177 or .284),boltY,-.111+(3-n)*.004)
     put(bolt,"capBolt1100",fitted and not d.covers[b] and seat,quatFromEuler(0,0,n*1.6)*axis)
     local drop=shadetree_shortblock and shadetree_shortblock.lift(S.data,i,S.angle806) or 0
     local valve="valveInstalled250_"..(b==1 and 9-j or j)
     if wear510 then valve=wear510.mesh(S,"top_valve"..i,wear510.valve(S.data,i,valve)) end
     put("valve"..i,valve,fitted and t.valve[i] and at(s*.253,y,-.108-drop),r)
     if active and fitted and not d.covers[b] then
       points[bolt]=seat+axis*vec3(0,0,.010)
       colors[bolt]=n
       labels[bolt]="Head bolt "..shadetree_top.number117(i).."   "..({0,20,45,65})[n+1].." / 65 ft-lb   Scroll"
       if not d.rockers[i] then
         -- Aim at the retainer, then the exposed stem tip. The spring
         -- register lives at the foot of the stem, clear of the pull target.
         if t.valve[i] then
           local z=t.spring[i] and -.049-drop or -.106
           mark("spring"..i,s*(t.spring[i] and .253 or .267),y,z,"Spring "..i,t.spring[i])
         end
         if not t.spring[i] then
           mark("valve"..i,s*.253,y,t.valve[i] and -.0504-drop or -.108,"Valve "..i,t.valve[i])
         end
       end
     end
   end
 end
 at=engineAt
 -- Split the drive into shallow regions at its actual depths. In particular,
 -- the pump snout projects well past its ears and the timing cover narrows
 -- beside the crank. A single bounding box hides the bolts on these edges.
 if solids then
   local function face(id,x,y,z,w,l,h)
     local box=aim130.box(at(x,y,z),q,w,l,h)
     box.id,box.drive140=id,true
     solids[#solids+1]=box
   end
   if t.pump then
     face("pump",0,.398,-.210,.141,.045,.141)
     face("pump",0,.353,-.222,.302,.036,.079)
   end
   if t.balancer then face("balancer",0,.39,-.379,.14,.060,.14) end
   if t.cover then
     face("cover",0,.337,-.210,.212,.038,.184)
     face("cover",0,.337,-.355,.126,.038,.122)
   end
 end
 -- Only expose the currently accessible drive layers. Offset moves the
 -- physical mark around the Y axis, relative to the fixed crank mark.
 local open=true
 for _,p in ipairs(drive) do
   local key=p[1]
   local on=key=="cam" and t.cam>0 or key~="cam" and t[key]
   local rot=q
   local pos=on and at(0,p[4],p[5])
   local a=S.data.bottom and math.rad(S.angle806 or S.data.bottom.angle) or 0
   -- Detached timing parts follow the stand crank. The in-car accessory
   -- drive uses the vehicle animation phase.
   if S.data.service.stage~="vehicle" then a=-a end
   if shadetree_phase260 and on then
     local dots=shadetree_phase260.profile.dots
     local crank=S.angle806 or S.data.bottom and S.data.bottom.angle or 0
     local shaft=(t.chain and crank or dots)+shadetree_phase260.profile.tooth*t.offset
     if key=="camgear" or key=="cam" then
       rot=quatFromEuler(0,-math.rad(shaft-(key=="camgear" and dots or 0))/2,0)*q
     elseif key=="crankgear" or key=="balancer" then
       rot=quatFromEuler(0,-math.rad(crank-(key=="crankgear" and dots or 0)),0)*q
     end
   elseif key=="camgear" or key=="cam" and on then
     rot=quatFromEuler(0,(t.chain and -math.rad(S.angle806 or S.data.bottom and S.data.bottom.angle or 0)/2 or 0)-t.offset*math.pi/20,0)*q
   elseif key=="crankgear" or key=="balancer" then rot=quatFromEuler(0,a,0)*q end
   if key=="cam" and not on and not shadetree_handling then pos=S.centre+S.rot*vec3(-1.95,-.39,.924);rot=S.rot end
   if key=="cam" and shadetree_handling then
     for i=1,5 do
       local suffix=i==1 and "" or i
       local model=p[2]..suffix
       if wear510 and t.cam==i then model=wear510.mesh(S,"top_"..key..suffix,top513.cam(S.data,i)) end
       put(key..suffix,model,t.cam==i and pos,rot)
     end
   elseif wear510 and (key=="chain" or key=="cam") then
     local model=key=="chain" and top513.chain(S.data) or top513.cam(S.data,t.cam)
     put(key,wear510.mesh(S,"top_"..key,model),pos,rot)
   else put(key,p[2],pos,rot) end
   if open then
     local title=p[3]
     local extra=""
     if key=="cam" then
       if on then title=shadetree_engineering and shadetree_engineering.installedLabel(t,"cam") or names[t.cam] else extra="   "..selected(t) end
     elseif key=="camgear" and on then extra="   Scroll teeth "..t.offset end
     local show=on or key=="cam" or
       key=="camgear" and t.cam>0 or key=="crankgear" and S.data.bottom and S.data.bottom.crank or
       key=="chain" and t.camgear and t.crankgear or key=="seal" and t.chain or
       key=="cover" and t.chain or key=="balancer" and t.cover or
       key=="pump" and t.cover or key=="belt" and t.pump and t.balancer
     if show then mark(key,p[6],p[7],p[8],title,on,extra) end
     if key=="crankgear" then open=not t.camgear
     elseif key=="balancer" then open=not on and not t.pump
     elseif key~="camgear" and key~="pump" then open=not on end
   end
 end
end
function M.target(S,eye,f)
  return shadetree_service.aim(S,eye,f,S.surgeryTargets,.029,S.surgeryColors)
end
function M.label(S,key)
 local bank=tonumber(key:match("^head([12])$"))
 if bank and S.data.top.head[bank]>0 and shadetree_top and shadetree_top.held099 then
  local why=shadetree_top.held099(S.data,bank)
  if why then return "Cylinder head   Bank "..bank.."   /   "..why end
 end
 if shadetree_phase260 then
  local d=S.data
  if key=="camgear" and d.top.camgear then return shadetree_phase260.camLabel(d) end
  if key=="chain" then
   if d.top.chain then return shadetree_phase260.camLabel(d) end
   if d.bottom.angle%360~=shadetree_phase260.profile.dots then return "3/4 in / Turn crank dot up" end
   return d.top.offset==0 and "Dots face / E fit chain" or "Dots off / Scroll on cam gear"
  end
 end
 return S.surgeryLabels[key]
end
function M.draw(S)
 local eye,f=core_camera.getPosition(),core_camera.getForward()
 local key=M.target(S,eye,f)
 local t=S.data.top
 local text=key and M.label(S,key) or "Front drive / banks   Ctrl Shift Z zoom"
 local function line(h,msg)
   debugDrawer:drawTextAdvanced(eye+f*.62+up*h,msg,ColorF(1,.93,.72,1),true,false,ColorI(16,21,25,230))
 end
 -- Project to a plane near the eye so covered and recessed fasteners stay visible.
 for k,p in pairs(S.surgeryTargets or {}) do
   local dir=p-eye
   if dir:length()<2.6 and dir:dot(f)>.05 then
     local v=S.surgeryColors[k]
     local c=ColorF(.19,.74,1,.96)
     if v==3 then c=ColorF(.27,.94,.52,.95)
     elseif v==4 then c=ColorF(1,.72,.09,1)
     elseif v>0 then c=ColorF(1,.35,.16,.95) end
     if k==key then c=ColorF(1,1,.98,1) end
     if k==key then shadetree_service.focus(eye,dir) end
     debugDrawer:drawSphere(eye+dir:normalized()*.5,k==key and .004 or .002,c)
   end
 end
 debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
 if not key then return shadetree_workshop.hint() end
 shadetree_workshop.hint("TOP END",text..(not t.cover and "    /    Timing "..t.offset.." teeth" or ""))
end
return M
