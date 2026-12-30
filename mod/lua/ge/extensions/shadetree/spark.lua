-- Ignition service. Anchors are vehicle-local metres, referenced to the carb pad.
local M={}
local z=vec3(0,0,1)
local rack={coil=-.30,dist=-.10,rotor=.10,cap=.30}
local function cart(S)
  return S.bench+S.rot*vec3(.05,1.70,0)
end
local function pocket(S,k)
  local i=tonumber(k:match("%d+"))
  return cart(S)+S.rot*(i and vec3(-.35+.10*(i-1),k:sub(1,4)=="plug" and -.20 or .20,k:sub(1,4)=="plug" and .018 or .015) or vec3(rack[k],.02,.009))
end
M.pocket=pocket
-- Plugs that exist as loose bay items, by cylinder. The bay draws those.
function M.loosePlugs(d)
  local out={}
  local b=type(d)=="table" and d.bay1000
  for bank=1,2 do
    local head=d.heads1000 and d.heads1000["bench"..bank]
    for j,n in ipairs(head and head.seats140 or {}) do
      if n>=0 then out[(bank-1)*4+j]=true end
    end
  end
  for i=1,8 do if b and d.parts and d.parts.empty510 and d.parts.empty510["spark:plug"..i] then out[i]=true end end
  for _,o in pairs(b and b.items or {}) do
    local m=o.minor
    local i=m and m.kind=="spark" and tonumber(m.id:match("^plug(%d)$"))
    if i then out[i]=true end
  end
  return out
end
local function put(S,spawn,move,k,model,p,q)
  if not S.objects[k] then spawn(k,model) end
  move(k,p,q)
end
function M.stored(S,d,spawn,move)
  put(S,spawn,move,"organizer",S.loft130 and "ignition171" or nil,cart(S),S.rot)
  for k in pairs(rack) do
    if not d.spark[k] then put(S,spawn,move,k,k,pocket(S,k),S.rot) end
  end
  local loose=M.loosePlugs(d)
  for i=1,8 do
    local k="plug"..i
    if not d.spark.plugs[i] and not loose[i] then put(S,spawn,move,k,"plug",pocket(S,k),S.rot) end
    k="wire"..i
    if d.spark.wires[i]==0 then put(S,spawn,move,k,"boot",pocket(S,k),S.rot) end
  end
end
-- Both banks use the same casting, turned end-for-end on Bank 1.
-- Keep the ceramic body and chamber-side tip on that casting in all poses.
function M.headPlugs140(head,bank,p,q,key,show)
 if not (head and head.seats140) then return end
 local axis=quatFromEuler(0,-math.rad(36),0)*q
 for j,level in ipairs(head.seats140) do
  if level>=0 then
   local c=bank==1 and 5-j or j
   local y=(c-2.5)*.137
   local lift=(3-level)*.004
   local base=p+q*vec3(.068,y+(c<=2 and .034 or -.034),.053)
   show(key.."Plug"..j,"plug",base+axis*z*lift,axis)
   show(key.."Tip"..j,"plugTip250",p+q*vec3(.030,y+.013,lift),q)
  end
 end
end
local function segment(S,spawn,move,k,a,b)
  local dir=b-a
  if not S.objects[k] then
    spawn(k,"lead")
    S.lengths=S.lengths or {}
  end
  local n=dir:length()
  if not S.lengths[k] or math.abs(n-S.lengths[k])>.0001 then
    scenetree.findObjectById(S.objects[k]):setScale(vec3(1,n,1))
    S.lengths[k]=n
  end
  move(k,a,quatFromDir(dir:normalized()))
end
function M.position(S,spawn,move,q)
  local s=S.data.spark
  local function at(x,y,h) return S.mount+q*vec3(x,y,h) end
  local base=at(0,-.315,-.118)
  local up=q*z
  -- Seat the rotor on the cap register at -12 mm. The shaft ends inside it.
  local mount={dist=base,cap=base+up*.105,rotor=base+up*.1055,coil=at(.235,-.32,-.097)}
  -- Shaft, register and coil bracket move with the engine, including on the stand.
  local function support(k,on)
    if on or S.objects[k] then put(S,spawn,move,k,k,on and S.mount or S.bench-z*20,q) end
  end
  local f=S.data.aux and S.data.aux.fitted or {}
  support("alt155",(f.alt or 0)>0)
  support("sump155",S.data.bottom and S.data.bottom.pan)
  support("collar180",s.dist)
  support("coilFoot150",s.coil)
  support("coilLatch180",s.coil)
  support("coilLead180",s.coil and s.cap)
  local loc=S.data.loc or {}
  local roots=S.data.performance and S.data.performance.roots
  support("web155iron",loc.iron==0)
  support("web155dual",loc.dual==0 and not (roots and roots.base))
  support("seat150iron",loc.iron==0)
  support("seat150dual",loc.dual==0 and not (roots and roots.base))
  local twist=quatFromEuler(0,0,(s.timing-10)*math.pi/(shadetree_phase260 and -360 or 180))*q
  local targets={}
  S.sparkTargets=targets
  S.ignitionTray140={}
  put(S,spawn,move,"organizer",S.loft130 and "ignition171" or nil,cart(S),S.rot)
  for k in pairs(rack) do
    local p=s[k] and mount[k] or pocket(S,k)
    local rotation=s[k] and (k=="coil" and q or twist) or S.rot
    if k=="rotor" and s.rotor and shadetree_phase260 then
      rotation=quatFromEuler(0,0,math.rad(shadetree_phase260.rotor(S.data,S.angle806)))*q
    elseif k=="rotor" and s.rotor and S.transfer and S.data.bottom and S.data.top.chain then
      rotation=quatFromEuler(0,0,math.rad(S.data.bottom.angle/2+S.data.top.offset*9))*rotation
    end
    put(S,spawn,move,k,k,p,rotation)
    S.pos[k]=p
    if not s[k] then S.ignitionTray140[k]=p+z*.03 end
    -- Only the outermost distributor layer can be serviced.
    if k=="coil" or k=="cap" and s.dist or k=="rotor" and s.dist and not s.cap or k=="dist" and not s.rotor and not s.cap then
      targets[k]=mount[k]+up*(k=="rotor" and .012 or .041)
    end
  end
  -- 1.8.6: two spring clips hinged on the housing hook over the cap's ears.
  -- They turn with the housing and hang outward once flicked off.
  local clips=s.clips186
  local function hung(k,model,p,r)
    if p or S.objects[k] then put(S,spawn,move,k,model,p or S.bench-z*20,r or q) end
  end
  hung("capPosts186","capPosts186",s.dist and s.cap and mount.cap,twist)
  for i=1,2 do
    local side=i==1 and 1 or -1
    local shut=s.cap and not (clips and clips[i]==0)
    local hinge=base+twist*vec3(0,side*.0545,.0845)
    hung("capLatch186_"..i,"capLatch186",s.dist and hinge,quatFromEuler(0,shut and 0 or -1.08,0)*quatFromEuler(0,0,-side*math.pi/2)*twist)
    if s.dist and s.cap then targets["clip"..i]=hinge+twist*(shut and vec3(0,side*.004,.026) or vec3(0,side*.026,.014)) end
  end
  local mounted=S.transfer or S.centre and shadetree_maintenance
  local function plugAxis(i)
    return mounted and quatFromEuler(0,(i<=4 and 1 or -1)*math.rad(81),0)*q or q
  end
  local hidden=S.bench-z*15
  local loose=M.loosePlugs(S.data)
  local function plugY(i)
    local n=(i-1)%4
    -- Stagger towards the middle, clearing the exhaust tube and its bolts.
    return (n-1.5)*.137+(mounted and (n<2 and .034 or -.034) or 0)
  end
  for i=1,8 do
    local k="plug"..i
    local p=at(i<=4 and -.322 or .322,plugY(i),-.175)
    if mounted then p=at(i<=4 and -.307 or .307,plugY(i),-.212) end
    local head=S.data.top and S.data.top.head[i<=4 and 1 or 2]~=0
    local boss="plugBoss"..i
    if mounted and head then put(S,spawn,move,boss,"plugBoss180",p,plugAxis(i))
    elseif S.objects[boss] then move(boss,hidden,q) end
    -- A plug stands proud of its seat until torqued; the empty hole shows.
    local seat=shadetree_assembly.plugSeat(S.data,i)
    local rise=plugAxis(i)*z*((3-(seat or 3))*.004)
    -- Chamber-side nose is local to the staggered deck. Hide it with
    -- the plug, and retract the tip as the threads back out.
    local tip="plugTip"..i
    if mounted and head and seat then
      local sign=i<=4 and -1 or 1
      local axis=quatFromEuler(0,-sign*math.pi/4,0)*q
      local y=((i-1)%4-1.5)*.137+sign*.013
      local origin=at(sign*.1621,y,-.2169)+axis*vec3(sign*.030,0,.004+(3-seat)*.004)
      put(S,spawn,move,tip,"plugTip250",origin,axis)
    elseif S.objects[tip] then move(tip,hidden,q) end
    targets[k]=p+plugAxis(i)*z*(seat and .035 or .002)+rise
    S.pos[k]=seat and p+rise or pocket(S,k)
    if not seat and loose[i] then put(S,spawn,move,k,"plug",hidden,q)
    else put(S,spawn,move,k,"plug",S.pos[k],seat and plugAxis(i) or S.rot) end
    local open=not seat and head
    if open then put(S,spawn,move,"hole"..i,"plugHole",p,plugAxis(i))
    elseif S.objects["hole"..i] then move("hole"..i,hidden,q) end
  end
  if S.centre then
    -- The four-way separator sits just behind the rear plug. Three
    -- leads run parallel through the second separator on each bank.
    for _,side in ipairs({-1,1}) do
      local rear,forward=false,false
      for i,n in ipairs(s.wires) do
        local socket=n
        if n==0 and S.rear1000 and s.cap and S.data.top and S.data.top.head[i<=4 and 1 or 2]~=0 then socket=i end
        if socket>0 and (socket<=4 and -1 or 1)==side then
          rear=true
          if (socket-1)%4>0 then forward=true end
        end
      end
      local function comb(count,x,y,show)
        local key="comb111_"..side.."_"..count
        if show then put(S,spawn,move,key,"loomClip111_"..count,at(side*x,y,-.062),q)
        elseif S.objects[key] then move(key,hidden,q) end
      end
      comb(4,.3995,-.265,rear)
      comb(3,.406,-.138,forward)
    end
  end
  for i,n in ipairs(s.wires) do
    -- Keep a pulled lead on the cap, with its boot parked clear of the spark
    -- plug. The organizer still collects loose wires on a stripped engine.
    local parked=n==0 and S.rear1000 and S.centre and s.cap and S.data.top and S.data.top.head[i<=4 and 1 or 2]~=0
    if parked then n=i end
    local k="wire"..i
    local axis=plugAxis(n==0 and i or n)
    -- The ceramic ends at +65 mm. The boot skirt starts at +23, enclosing
    -- the exposed ceramic. Keep freed boots above and aft of the sockets.
    local socket=n==0 and i or n
    local seat=targets["plug"..socket]+axis*z*((mounted and .047 or .064)-(s.plugs[socket] and .035 or .002))
    local offset=parked and q*vec3(n<=4 and -.051 or .051,-.052,.068)
    if offset then seat=seat+offset end
    local terminal=seat+axis*z*(mounted and .032 or 0)
    local theta=shadetree_phase260 and shadetree_phase260.tower(i) or (i-1)*math.pi/4
    local a=mount.cap+twist*vec3(.04*math.cos(theta),.04*math.sin(theta),.062)
    local b=terminal+up*.133
    if n==0 then
      a=pocket(S,k);b=a+S.rot*vec3(0,.05,.012)
    end
    local bend=n==0 and b+S.rot*vec3(.025,0,0) or (a+b)*.5+up*.032
    -- On the stand, clip the loom along each bank, clear of the taller covers.
    local tail=terminal
    if (S.transfer or S.centre and shadetree_maintenance) and n~=0 then
      local side=n<=4 and -1 or 1
      local j=(n-1)%4
      local y=(j-1.5)*.137
      bend=at(side*(.275+j*.012),-.328,.019+j*.009)
      b=at(side*(.356+j*.011),y-.045,-.061+j*.008)
      tail=terminal+q*vec3(side*.010,0,.006)
      segment(S,spawn,move,k.."d",tail,terminal)
    elseif S.objects[k.."d"] then move(k.."d",hidden,q) end
    local tip=n==0 and a+z*.02 or tail
    if n~=0 and S.centre then
      -- Cubic bends keep the cap, wire separators and plug boot as fixed anchors.
      local side=n<=4 and -1 or 1
      local j=(n-1)%4
      local y=(j-1.5)*.137
      local mid=at(side*(.302+j*.009),-.345-j*.012,.012+j*.007)
      local x=side*(.380+j*.013)
      local comb=at(x,-.265,-.062)
      local takeoff=at(x,y+(j<2 and -.037 or -.090),-.062)
      put(S,spawn,move,k.."tower","tower111",a,q)
      a=a+up*.012
      local prev=a
      local function span(start,c1,c2,last,offset,steps)
        for ix=1,steps do
          local t=ix/steps
          local u=1-t
          local p=start*(u*u*u)+c1*(3*u*u*t)+c2*(3*u*t*t)+last*(t*t*t)
          local index=offset+ix
          local id=index==1 and "a" or index==2 and "b" or index==3 and "c" or "arc"..(index-3)
          segment(S,spawn,move,k..id,prev,p)
          prev=p
        end
      end
      span(a,a+up*(.049+j*.006),at(side*.205,-.373-j*.012,.061+j*.008),mid,0,5)
      span(mid,mid+q*vec3(side*.054,.008,-.026),comb+q*vec3(0,-.055,.003),comb,5,4)
      segment(S,spawn,move,k.."arc7",comb,takeoff)
      prev=takeoff
      span(takeoff,takeoff+q*vec3(side*.014,.057,-.011),tip+q*vec3(side*.052,0,.007),tip,10,6)
    else
      if S.objects[k.."tower"] then move(k.."tower",hidden,q) end
      for j=1,13 do local id=k.."arc"..j;if S.objects[id] then move(id,hidden,q) end end
      segment(S,spawn,move,k.."a",a,bend)
      segment(S,spawn,move,k.."b",bend,b)
      segment(S,spawn,move,k.."c",b,tip)
    end
    S.pos[k]=n==0 and a or seat
    put(S,spawn,move,k,"boot",S.pos[k],n==0 and S.rot or axis)
    if s.cap then
      targets[k]=mounted and n~=0 and terminal or S.pos[k]+up*.086
      if n==0 then targets[k]=targets[k]+q*vec3(i<=4 and -.065 or .065,0,0) end
    end
  end
  -- The lead routing above also uses the parked socket coordinates. Do not
  -- leave phantom plug targets over bare decks once the leads are placed.
  if mounted and S.data.top then
    for i=1,8 do
      if S.data.top.head[i<=4 and 1 or 2]==0 and not s.plugs[i] then targets["plug"..i]=nil end
    end
  end
  S.socketAxis807=nil
  local wrench=hidden
  if S.ignition and not S.timingLight and gameplay_walk.isWalking() then
    local id=M.target(S,core_camera.getPosition(),core_camera.getForward())
    if id and id:sub(1,4)=="plug" then
      local n=tonumber(id:sub(5))
      local free=true
      for _,plug in ipairs(s.wires) do if plug==n then free=false end end
      if free then S.socketAxis807=plugAxis(n);wrench=targets[id]-S.socketAxis807*z*.021 end
    end
  end
  put(S,spawn,move,"deepSocket",nil,wrench,S.socketAxis807 or q)
  local p,r=hidden,q
  if S.timingLight and gameplay_walk.isWalking() then
    local f=core_camera.getForward()
    p=core_camera.getPosition()+f*.48+f:cross(z):normalized()*.16-z*.142
    r=quatFromDir(f)
  end
  put(S,spawn,move,"strobe",nil,p,r)
end
function M.target(S,eye,f)
  if S.timingLight then return "timing",0 end
  return shadetree_service.aim(S,eye,f,S.sparkTargets,.049)
end
function M.label(S,k)
  local s=S.data.spark
  local i=tonumber(k:match("%d+"))
  if k=="timing" then
    local efi=shadetree_efi120 and shadetree_efi120.initial(S.data)
    if efi then return efi.." deg BTDC   /   EFI base" end
    return s.timing.." deg BTDC   /   "..(not S.rear1000 and "Scroll to adjust" or s.loose180 and "Scroll on distributor" or "Clamp locked")
  end
  if k=="rotor" and s.rotor and shadetree_phase260 then return shadetree_phase260.indexLabel(S.data) end
  if k:sub(1,4)=="clip" then
    return "Cap clip   E "..(s.clips186 and s.clips186[i]==0 and "snap over the cap" or "flick off")
  end
  if k:sub(1,4)=="wire" then
    local n=s.wires[i]
    return "Lead "..i..(n==0 and "   E attach" or " to plug "..n.."   E release").."   /   Scroll to route"
  end
  if i then
    local seat=shadetree_assembly.plugSeat(S.data,i)
    if not seat then return "Plug "..i.." hole   /   bring the loose plug" end
    return "Plug "..i.."   "..seat.."/3"..(seat==0 and "   E lift out" or "").."   /   plug socket"
  end
  local name=({dist="Distributor",cap="Cap",rotor="Rotor",coil="Coil"})[k]
  local on=i and s.plugs[i] or s[k]
  return name..(on and "   E remove" or "   E fit")..(i and "   /   plug socket" or "")
end
function M.sound(k)
  if not Engine or not Engine.Audio then return end
  local ok=pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..k..".wav")
  return ok
end
function M.draw(S,v,dt)
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local id=M.target(S,eye,f)
  local text=id and M.label(S,id) or "Ignition   E use   Ctrl Shift L light   Ctrl Shift I exit"
  if S.timingLight then
    S.sample=S.sample-dt
    if S.live062 then S.rpm=S.live062.packet.rpm
    elseif S.sample<=0 then
      S.sample=.12
      v:queueLuaCommand([[local e=powertrain.getDevice("mainEngine")
        if e then obj:queueGameEngineLua("shadetree_workshop.rpm("..obj:getID()..","..math.floor(e.outputAV1*9.5493)..")") end]])
    end
    local dead=shadetree_assembly.sparkStatus(S.data)
    local firing=S.rpm and S.rpm>420 and dead<8
    local pulse,timed=true,true
    if firing and shadetree_firstfire270 and shadetree_firstfire270.spark then
      pulse,timed=shadetree_firstfire270.spark(S.data,1,S.live062~=nil)
    end
    local right=f:cross(z):normalized()
    local p=eye+f*.58+z*.035
    for n=-10,30,2 do
      local a=p+right*((n-10)*.005)
      debugDrawer:drawSphere(a,n%10==0 and .003 or .0015,ColorF(.76,.80,.83,.9))
    end
    if firing and pulse and not timed then
      text="Cylinder 1 flashes off scale   /   Trace its lead to the cap"
    elseif firing and pulse then
      local efi=shadetree_efi120 and shadetree_efi120.initial(S.data)
      local base=efi or S.data.spark.timing
      if S.data.spark.loose180 and not efi then
       S.strobe310=((S.strobe310 or 0)+dt*16)%(2*math.pi)
       base=math.max(-10,math.min(30,base+math.sin(S.strobe310)*1.2))
      end
      debugDrawer:drawSphere(p+right*((base-10)*.005),.005,ColorF(1,.38,.07,1))
      text=S.rpm.." rpm   "..text
    else text="No pulse   Start engine / check spark at plug 1   "..text end
  else
    for k,p in pairs(S.sparkTargets) do
      local c=k==id and ColorF(.25,1,.54,1) or k:sub(1,4)=="wire" and ColorF(.15,.7,1,.91) or ColorF(1,.64,.12,.96)
      local dir=p-eye
      if dir:length()<2.6 and dir:dot(f)>.05 and (not (k:match("^plug%d") or k:match("^wire%d")) or shadetree_service.clearPlug180(S,eye,p)) then
        if k==id then shadetree_service.focus(eye,dir) end
        debugDrawer:drawSphere(eye+dir:normalized()*.50,k==id and .0048 or .0027,c)
      end
    end
  end
  debugDrawer:drawSphere(eye+f*.48,.0016,ColorF(1,.92,.67,1))
  shadetree_workshop.hint("IGNITION",text)
end
return M
