-- Friends in the garage. Each player owns one record (their garage and car).
-- Everyone else holds a live copy. The owner's game is the only one that
-- writes it to disk and has the last word on every change.
local M={}
local N=extensions and require("stgNet100") or dofile("mod/lua/common/stgNet100.lua")
local Y=extensions and require("stgSync100") or dofile("mod/lua/common/stgSync100.lua")
local PROTO,BUILD=2,"1.2.0"
local PORT=4460
local z=vec3(0,0,1)
local PREFS="settings/shadetree_multiplayer.json"
-- Beside the customer-free dyno, and the north aisle for a third car.
local bays={vec3(0,0,0),vec3(-5.55,-8.95,0),vec3(2.50,19.2,0)}
M.types={garage={name="Shared garage",text="One garage, a car each. Work on your own or lend a hand."},
 crew={name="One car, one crew",text="Everybody works on the host's car."},
 strip={name="Meet at the strip",text="Separate garages. See each other on the road and race."}}
local defaults={type="garage",money="own",parts="shared",cars="open",drive="open",crash="on"}
local allowed={type={garage=true,crew=true,strip=true},money={own=true,shared=true},parts={own=true,shared=true},
 cars={open=true,own=true},drive={open=true,own=true},crash={on=true,off=true}}
local role,me,rules,server,beacon,ears,dial,why
local players,projects={},{}
local lastUi,clock,timers=nil,0,{}
local found={}
local function W() return shadetree_workshop end
local function tell(t) if guihooks then guihooks.trigger("ShadetreeNote800",t) end end
local function clean(s,n,d)
 if type(s)~="string" then return d end
 s=s:gsub("[%c<>&\"'\\]",""):gsub("%s+"," "):match("^%s*(.-)%s*$"):sub(1,n)
 return s~="" and s or d
end
local function num(x,lo,hi) return type(x)=="number" and x==x and x>=lo and x<=hi and x or nil end
local function vec(t) if type(t)=="table" and num(t[1],-1e5,1e5) and num(t[2],-1e5,1e5) and num(t[3],-1e4,1e4) then return vec3(t[1],t[2],t[3]) end end
local function rot(t)
 if type(t)~="table" then return end
 for i=1,4 do if not num(t[i],-1.01,1.01) then return end end
 local q=quat(t[1],t[2],t[3],t[4])
 local n=math.sqrt(q.x*q.x+q.y*q.y+q.z*q.z+q.w*q.w)
 if n<.5 then return end
 return quat(q.x/n,q.y/n,q.z/n,q.w/n)
end
local function r4(x) return math.floor(x*1e4+.5)/1e4 end
local function r5(x) return math.floor(x*1e5+.5)/1e5 end
local function P3(p) return {r4(p.x),r4(p.y),r4(p.z)} end
local function P4(q) return {r5(q.x),r5(q.y),r5(q.z),r5(q.w)} end
local function check(r)
 local out={}
 for k,v in pairs(defaults) do local x=type(r)=="table" and r[k];out[k]=allowed[k][x] and x or v end
 return out
end

local on={}
-- Sending ------------------------------------------------------------------
local function toAll(msg,except)
 msg.from=msg.from or me
 if role=="host" then for id,p in pairs(players) do if p.link and p.ok and id~=except then N.send(p.link,msg) end end
 elseif role=="guest" and players[1] and players[1].link then N.send(players[1].link,msg) end
end
-- To one player. Guests reach each other through the host.
local function to(id,msg)
 msg.from=msg.from or me;msg.to=id
 if role=="host" then local p=players[id];if p and p.link then N.send(p.link,msg) end
 elseif players[1] and players[1].link then N.send(players[1].link,msg) end
end
-- One stopwatch for everybody, the host's. A report then says how old it is, so
-- a car at speed is drawn where it is now instead of several metres back.
local sync110
local function mono() return os.clockhp and os.clockhp() or os.clock() end
local function hostTime() if role=="host" then return mono() end;return sync110 and mono()+sync110.off or nil end
function on.tick(m) if role=="host" and num(m.a,0,1e12) then to(m.from,{t="tock",a=m.a,b=mono()}) end end
function on.tock(m)
 local a,b=num(m.a,0,1e12),num(m.b,0,1e12);if role~="guest" or not a or not b then return end
 local now=mono();local trip=now-a
 if trip<0 or trip>2 then return end
 -- The quickest round trip is the most honest one. Let old ones fade.
 if not sync110 or trip<=sync110.trip+.002 or now-sync110.at>20 then sync110={off=b-(a+now)/2,trip=trip,at=now} end
end
function M.sync110() return sync110 end
function M.on() return role~=nil and rules~=nil end
function M.role() return role end
function M.rules() return rules end
function M.me() return me end
local function live() return M.on() and shadetree_mode800 and shadetree_mode800.active() end
local function name(id) return players[id] and players[id].name or "Player "..tostring(id) end
M.name=name

local scene
-- Projects -----------------------------------------------------------------
-- In a crew everyone works on project 1.
local function mineId() if not M.on() then return end;return rules.type=="crew" and 1 or me end
function M.projectOf(data)
 if type(data)~="table" then return end
 for id,p in pairs(projects) do if p.data==data then return id,p end end
end
local function byCar(id) if id then for k,p in pairs(projects) do if p.car==id then return k,p end end end end
function M.carProject(id) return byCar(id) end
function M.ghost(id)
 local k,p=byCar(id)
 if p and p.spawned then return true end
 return false
end
function M.offset(id)
 if not M.on() or rules.type=="strip" then return end
 local k=byCar(id)
 k=k or mineId()
 local b=k and (M.bay and M.bay[k] or k)
 return b and b>1 and bays[b] or nil
end
function M.home() if M.on() and role=="guest" and rules.type~="strip" then return M.hostHome end end
-- Whose game moves this car: the driver, then its owner, then a helper.
function M.sim(k)
 local first
 for id=1,3 do local p=players[id];if p and p.seat==k then return id end end
 -- A raised car stays with whoever is holding it up.
 for id=1,3 do local p=players[id];if p and p.at==k and p.up then return id end end
 if rules.type~="crew" and players[k] then return k end
 for id=1,3 do local p=players[id];if p and p.at==k then return id end end
 return first or k
end
local function helper(S,test)
 if not live() or not S then return end
 local k=M.projectOf(S.primary1000 or S.data)
 for id=1,3 do local p=players[id];if k and p and id~=me and p.at==k and test(p) then return p end end
end
function M.lifting100(S) local p=helper(S,function(p) return p.up end);return p and p.name end
function M.beneath100(S) local p=helper(S,function(p) return p.low end);return p and p.name end
function M.mine(id)
 if not M.on() then return true end
 local k=byCar(id)
 return not k or M.sim(k)==me
end
function M.watching(id) return live() and not M.mine(id) end
-- The workshop asks for the record of the car it is about to open.
function M.record()
 -- A friend's last edits have to be on disk before this car is read back.
 if M.on() and M.dirty and projects[me] and projects[me].data and W().write100(projects[me].data) then M.dirty=nil end
 local k=M.want or role=="guest" and rules and rules.type=="crew" and 1
 if M.on() and k and projects[k] and projects[k].data and (k~=me or rules.type=="crew" and role=="guest") then return projects[k].data end
end
function M.bind(d)
 if not M.on() or type(d)~="table" then return end
 if role=="guest" and rules.type=="crew" then return end
 local p=projects[me] or {};projects[me]=p
 if p.data==d then return end
 p.data=d
 if p.shadow then M.after(d) end
end
local function sharedMoney() return rules.money=="shared" and rules.type~="crew" end
local function till(d) return d and d.business and type(d.business.cash)=="number" and d.business.cash end
local seq=0
-- The workshop sometimes swaps in a fresh table for the same car. Keep up.
local function track(d)
 local k,p=M.projectOf(d)
 if k then return k,p end
 local _,_,S=scene()
 k=S and not S.primary1000 and S.data==d and byCar(S.id)
 if not k then return end
 projects[k].data=d
 return k,projects[k]
end
-- A copy never reaches the disk. Its changes go to the owner instead.
function M.before(d)
 if not M.on() then return end
 local k,p=track(d)
 if not k or k==me and not (role=="guest" and rules.type=="crew") then return end
 if not p.shadow then return true end
 local ops=Y.diff(p.shadow,d)
 if #ops==0 then return true end
 if rules.cars=="own" and rules.type=="garage" then
  local undo=Y.diff(d,p.shadow);Y.apply(d,undo);return true
 end
 seq=seq+1
 Y.apply(p.shadow,ops);p.rev=(p.rev or 0)+1
 local set={};for _,op in ipairs(ops) do if op[3]~="+" then set[Y.key(op)]=true end end
 p.pending=p.pending or {};p.pending[seq]=set
 to(k,{t="edit",k=k,n=seq,ops=ops})
 return true
end
function M.after(d)
 if not M.on() then return end
 local k,p=track(d)
 if k~=me or not p.shadow then return end
 local ops=Y.diff(p.shadow,d)
 if #ops==0 then return end
 Y.apply(p.shadow,ops);p.rev=(p.rev or 0)+1
 toAll({t="patch",k=k,ops=ops})
 if sharedMoney() then for _,op in ipairs(ops) do if op[3]=="+" then toAll({t="till",d=op[2]}) end end end
end
local function touched(d,ops)
 local w=W();if w and w.touch100 then w.touch100(d,ops) end
end
local function sendRecord(id,k)
 local p=projects[k];if not p or not p.data then return end
 p.shadow=p.shadow or Y.copy(p.data)
 local msg={t="record",k=k,data=p.shadow}
 if id then to(id,msg) else toAll(msg) end
end
function M.record100(d)
 if not M.on() or not d then return end
 if role=="guest" and rules.type=="crew" then return end
 M.bind(d)
 projects[me].shadow=Y.copy(d);projects[me].rev=(projects[me].rev or 0)+1;sendRecord(nil,me)
end

-- One garage, everybody's tools. What any of these cars' owners bought is there to use.
local asking
function M.any(d,test)
 if asking or not M.on() or rules.type~="garage" or not M.projectOf(d) then return false end
 asking=true
 local yes=false
 for _,p in pairs(projects) do if p.data and p.data~=d and p.data.business and test(p.data) then yes=true;break end end
 asking=nil
 return yes
end
-- Holding, taking ------------------------------------------------------------
-- A part in someone's hand is theirs until they set it down.
function M.claimed(d,id)
 if not M.on() or not id then return end
 local k=M.projectOf(d)
 if not k then return end
 for n,p in pairs(players) do if n~=me and p.at==k and p.hold==id then return p.name end end
end
-- New parts are numbered per player, so two people never make the same one.
function M.serial(b)
 if not M.on() or role~="guest" then return end
 local n=(M.nextKey or 0)
 local base=me*100000
 n=math.max(n,base)
 repeat n=n+1 until not b.items["p"..n] 
 M.nextKey=n
 return "p"..n
end

-- Scenery the other games draw -----------------------------------------------
local shapes={}
local function shape(id)
 local s=shapes[id]
 if s==nil then
  local o=scenetree.findObjectById(id)
  s=o and o.getClassName and o:getClassName()=="TSStatic" and o:getField("shapeName",0) or false
  if s=="" then s=false end
  shapes[id]=s
 end
 return s
end
local function shapeOk(s)
 if type(s)~="string" or #s>120 or s:find("%.%.") then return false end
 s=s:gsub("^/","")
 return (s:match("^art/shapes/[%w_/%-%.]+$") or s:match("^vehicles/[%w_/%-%.]+$") or s:match("^levels/[%w_/%-%.]+$")) and (s:match("%.dae$") or s:match("%.cdae$")) and true or false
end
local sent={}
function scene()
 local w=W();if not w or not w.scene100 then return end
 return w.scene100()
end
local function near(a,b,e) return math.abs(a-b)<e end
-- Leads, rods and springs are stretched on the object itself, so ask it.
local function sizeOf(id)
 local o=scenetree.findObjectById(id);local v=o and o:getScale()
 if not v or near(v.x,1,.0004) and near(v.y,1,.0004) and near(v.z,1,.0004) then return end
 return {r4(v.x),r4(v.y),r4(v.z)}
end
local function sameSize(a,b)
 if not a or not b then return a==b end
 return near(a[1],b[1],.002) and near(a[2],b[2],.002) and near(a[3],b[3],.002)
end
local function collect()
 local objects,poses,S=scene()
 local at=S and M.projectOf(S.primary1000 or S.data)
 if at~=M.sentAt then sent={};M.sentAt=at;M.sentFull=true end
 if not at or not objects or rules.type=="strip" then return end
 local set,del,n={},{},0
 M.sizeTurn=((M.sizeTurn or 0)+1)%18
 local seen={}
 for k,id in pairs(objects) do
  local p=poses and poses[k]
  if p and p.id==id and not p.buried then
   local s=shape(id)
   if s then
    seen[k]=true
    local o=sent[k]
    if not o or o.s~=s or not near(o.x,p.x,.0012) or not near(o.y,p.y,.0012) or not near(o.z,p.z,.0012) or
     not near(o.a,p.a,.0009) or not near(o.b,p.b,.0009) or not near(o.c,p.c,.0009) or not near(o.w,p.w,.0009) or M.sizeTurn==0 and not sameSize(o.e,sizeOf(id)) then
     local e=sizeOf(id)
     sent[k]={s=s,x=p.x,y=p.y,z=p.z,a=p.a,b=p.b,c=p.c,w=p.w,e=e}
     set[k]={s,r4(p.x),r4(p.y),r4(p.z),r5(p.a),r5(p.b),r5(p.c),r5(p.w),e}
     n=n+1
    end
   end
  end
 end
 for k in pairs(sent) do if not seen[k] then sent[k]=nil;del[#del+1]=k end end
 if n>0 or #del>0 or M.sentFull then toAll({t="props",k=at,set=set,del=del,full=M.sentFull});M.sentFull=nil end
end
local function drop(g) if g.id then local o=scenetree.findObjectById(g.id);if o then o:delete() end;shapes[g.id]=nil;g.id=nil end end
local function wipe(p) for _,g in pairs(p.props or {}) do drop(g) end;p.props={} end
local covered={}
local function uncover(k)
 local c=covered[k];covered[k]=nil
 local o=c and scenetree.findObjectById(c);if o then o:setHidden(false) end
end
local serial=0
local function show(g,k)
 local o=g.id and scenetree.findObjectById(g.id)
 if not o then
  o=createObject("TSStatic")
  o:setField("shapeName",0,g.s);o:setField("collisionType",0,"None");o:setField("decalType",0,"None")
  serial=serial+1
  o:registerObject("STGMP_"..serial);scenetree.MissionGroup:addObject(o)
  g.id=o:getID();g.fresh=true
  if g.e then o:setScale(vec3(g.e[1],g.e[2],g.e[3])) end
 end
 return o
end
-- What someone else's workshop holds, minus everything this one already draws.
local function refresh()
 local objects,poses,S=scene()
 local at=S and M.projectOf(S.primary1000 or S.data)
 local eye=core_camera.getPosition()
 local home=W().home100 and W().home100()
 local away=rules.type=="strip" or not home or (eye-home):length()>140
 local base={}
 local hide={}
 for id=1,3 do
  local p=players[id]
  if p and id~=me and p.props then
   local together=p.propsAt==at and at~=nil
   -- Two helpers at one car send the same engine. Draw it once.
   for k,g in pairs(p.props) do
    local mine=poses and objects and objects[k] and poses[k]
    if mine and mine.id~=objects[k] then mine=nil end
    if mine and mine.buried then mine=nil end
    local same=mine and near(mine.x,g.x,.02) and near(mine.y,g.y,.02) and near(mine.z,g.z,.02) and near(math.abs(mine.a*g.a+mine.b*g.b+mine.c*g.c+mine.w*g.w),1,.002)
    local held=p.holdKey==k or tostring(k):sub(1,7)=="held106"
    local want=not away and not same
    if want and mine and together then
     want=held or M.sim(at)==id
     if want then hide[k]=objects[k] end
    elseif want and mine and not together then
     -- Shared fixtures that moved a little are still the same fixture.
     want=not near(mine.x,g.x,.15) or not near(mine.y,g.y,.15) or not near(mine.z,g.z,.15) or p.propsAt~=nil and g.s~=shape(mine.id)
    end
    local b=want and base[k]
    if b and near(b.x,g.x,.02) and near(b.y,g.y,.02) and near(b.z,g.z,.02) then want=false end
    if want then base[k]=base[k] or g;local o=show(g,k)
     if g.fresh then g.fresh=nil;o:setPosRot(g.x,g.y,g.z,g.a,g.b,g.c,g.w);g.px,g.py,g.pz=g.x,g.y,g.z;g.q=quat(g.a,g.b,g.c,g.w);g.moving=nil end
    elseif g.id then drop(g) end
   end
  end
 end
 for k,id in pairs(covered) do if hide[k]~=id then uncover(k) end end
 for k,id in pairs(hide) do if not covered[k] then local o=scenetree.findObjectById(id);if o then o:setHidden(true);covered[k]=id end end end
end
local function glide(dt)
 local f=1-math.exp(-dt*14)
 for id,p in pairs(players) do
  if id~=me then for _,g in pairs(p.moving or {}) do
   if g.id and g.px then
    local dx,dy,dz=g.x-g.px,g.y-g.py,g.z-g.pz
    local far=dx*dx+dy*dy+dz*dz
    local q=quat(g.a,g.b,g.c,g.w)
    if far>9 then g.px,g.py,g.pz=g.x,g.y,g.z;g.q=q
    else g.px,g.py,g.pz=g.px+dx*f,g.py+dy*f,g.pz+dz*f;g.q=(g.q or q):nlerp(q,f) end
    local o=scenetree.findObjectById(g.id)
    if o then o:setPosRot(g.px,g.py,g.pz,g.q.x,g.q.y,g.q.z,g.q.w) end
    if far<1e-7 then g.rest=(g.rest or 0)+dt else g.rest=0 end
    if g.rest>.6 then p.moving[g]=nil end
   end
  end end
 end
end

-- Cars -----------------------------------------------------------------------
local function orientation(v) return quatFromDir(v:getDirectionVector(),v:getDirectionVectorUp()) end
-- Set the whole car down somewhere, standing still. Never frame after frame:
-- readings lag a teleport, and correcting twice tears a car apart.
local function place(v,p,q,vel)
 local ref=v:getRefNodeId()
 local d=orientation(v):inversed()*q
 v:setClusterPosRelRot(ref,p.x,p.y,p.z,d.x,d.y,d.z,d.w)
 if vel then v:applyClusterVelocityScaleAdd(ref,0,vel.x,vel.y,vel.z) else v:applyClusterVelocityScaleAdd(ref,0,0,0,0) end
end
local function configOf(v)
 local a=core_vehicle_manager.getVehicleData(v:getID())
 local c=a and a.config;if not c then return end
 return {parts=c.parts,partsTree=c.partsTree,vars=c.vars,paints=c.paints,model="barstow",format=c.format}
end
local function meshes(v)
 local a=core_vehicle_manager.getVehicleData(v:getID())
 local out={}
 for _,b in pairs(a and a.vdata and a.vdata.flexbodies or {}) do
  if type(b.mesh)=="string" and out[b.mesh]==nil then local x=v:getMeshAlpha(b.mesh);if type(x)=="number" then out[b.mesh]=math.floor(x*100+.5)/100 end end
 end
 return out
end
local function carOf(k)
 local p=projects[k]
 if not p then return end
 if k==mineId() and shadetree_mode800 and shadetree_mode800.project901 then
  local v=shadetree_mode800.project901()
  if v then p.car=v:getID();p.spawned=nil end
  return v
 end
 return p.car and scenetree.findObjectById(p.car)
end
M.carOf=carOf
local look={}
local function sendLook(force)
 for k,p in pairs(projects) do
  local v=carOf(k)
  -- The car's looks come from whoever has it open, otherwise from its owner.
  local by=M.sim(k)
  local _,_,S=scene()
  local at=S and M.projectOf(S.primary1000 or S.data)
  if at==k and players[me] then by=me;for id=1,me-1 do if players[id] and players[id].at==k then by=id;break end end
  else for id=1,3 do if players[id] and players[id].at==k then by=id;break end end end
  if v and by==me and v:getJBeamFilename()=="barstow" then
   local c=configOf(v)
   local sig=c and serialize(c.parts or c.partsTree)..serialize(c.vars or {})..serialize(c.paints or {})
   local l=look[k] or {};look[k]=l
   if c and (force or l.sig~=sig) then l.sig=sig;toAll({t="car",k=k,config=c,p=P3(v:getPosition()),q=P4(orientation(v))});l.mask=nil end
   local m=meshes(v);local d,n={},0
   for name,a in pairs(m) do if not l.mask or l.mask[name]~=a then d[name]=a;n=n+1 end end
   if n>0 or force then toAll({t="mask",k=k,m=force and m or d});l.mask=m end
  end
 end
end
-- Friends' cars are solid like any other car, except while one is being set
-- down, is up in the air, or would come to life inside something.
local function clear(v)
 local p,q=v:getPosition(),orientation(v):inversed()
 for i=0,be:getObjectCount()-1 do
  local o=be:getObject(i)
  if o and o:getID()~=v:getID() and o:getActive() and o:getJBeamFilename()~="unicycle" then
   local d=o:getPosition()-p
   if math.abs(d.z)<2.2 and d:length()<9 then
    local a,b=q*d,orientation(o):inversed()*d
    if math.abs(a.x)<2.15 and math.abs(a.y)<5.3 or math.abs(b.x)<2.15 and math.abs(b.y)<5.3 then return false end
   end
  end
 end
 return true
end
-- Nothing close by is still rolling, sliding or being pushed.
local function calm110(v)
 if v:getVelocity():length()>.35 then return false end
 for i=0,be:getObjectCount()-1 do
  local o=be:getObject(i)
  if o and o:getID()~=v:getID() and o:getActive() and o:getJBeamFilename()~="unicycle"
   and (o:getPosition()-v:getPosition()):length()<12 and o:getVelocity():length()>.35 then return false end
 end
 return true
end
local function harden(p,v,on,why)
 on=on or false
 if p.solid==on then return end
 p.why=not on and why or p.why
 p.solid=on;v:queueLuaCommand("if stgGhost100 then stgGhost100.solid("..tostring(on)..") end")
end
-- Cars are about to be moved by hand of god, not driven. Nobody is solid
-- until they are all standing where they belong.
function M.easy110(t)
 M.easyUntil=math.max(M.easyUntil or 0,clock+t)
 for _,p in pairs(projects) do local v=p.spawned and p.car and scenetree.findObjectById(p.car);if v then p.steady=0;harden(p,v,false,"easy") end end
end
-- A reset copy comes back passing through things until it is clear again.
function M.loose110(id) for _,p in pairs(projects) do if p.spawned and p.car==id then if p.solid then p.why="reset" end;p.solid=false;p.steady=0 end end end
local function bodywork(p,k,v,by,float,dt)
 if not p.spawned then return end
 local _,_,S=scene()
 local may=rules.crash=="on" and not M.moving and clock>=(M.easyUntil or 0) and not p.wait and not p.asleep and not float and (by==me or p.state) and not p.stale
  and not (S and (S.id==v:getID() or S.liftBase or S.lifting or S.hoist140))
 if not may then p.steady=0;harden(p,v,false,"may");return end
 if p.solid then return end
 p.steady=(p.steady or 0)+dt
 if p.steady>.35 then p.steady=0;
  -- At speed the report is already behind the car, so compare with where it is by now.
  local s=p.state;local fast=v:getVelocity():length()
  if (by==me or (s.p+s.v*math.min(s.age,.4)-v:getPosition()):length()<1.2+fast*.06) and clear(v) then harden(p,v,true) end end
end
-- Each game crashes its own car against a copy a few hundredths of a second
-- old. If only one of them saw the hit, it tells the other how hard.
local function impacts(p,k,v,dt)
 local mine=carOf(mineId())
 local row=map and map.objects and map.objects[v:getID()]
 local hit=p.solid and mine and row and row.objectCollisions and row.objectCollisions[mine:getID()]==1
 if hit then p.touched=clock end
 -- Traffic or a third car can hit it too.
 if p.solid and row and row.objectCollisions then for _,x in pairs(row.objectCollisions) do if x==1 then p.knocked=clock;break end end end
 local h=p.hit
 if hit and not h and M.sim(mineId())==me then p.hit={t=0,v=vec3(p.before or mine:getVelocity())}
 elseif h then
  h.t=h.t+dt
  if h.t>.22 and not h.sent then h.sent=true
   -- The copy is steered, so read the blow off the real car. The other got the same, reversed.
   local d=h.v-mine:getVelocity()
   if d:length()>.7 then to(M.sim(k),{t="hit",k=k,d=P3(d)}) end
  end
  if h.t>.9 and not hit then p.hit=nil end
 end
 if not hit and mine then p.before=mine:getVelocity() end
end
function M.touched() local t;for _,p in pairs(projects) do if p.touched and (not t or p.touched>t) then t=p.touched end end return t and clock-t or 1e9 end
local function follow(dt)
 for k,p in pairs(projects) do
  local v=carOf(k)
  -- Nothing here holds a friend's raised car up, so take its weight away.
  local by=v and M.sim(k)
  local float=v and by~=me and players[by] and players[by].up and v:getID() or nil
  if v and p.float~=float then
   local _,_,S=scene()
   if float or not (S and S.id==v:getID() and S.liftBase) then v:queueLuaCommand("obj:setGravity("..(float and "0" or tostring(core_environment.getGravity()))..")") end
   p.float=float
  end
  if v and by then bodywork(p,k,v,by,float,dt);impacts(p,k,v,dt) end
  -- With separate garages, a car inside its own shop is nobody else's business.
  if v and p.spawned then
   local home=rules.type=="strip" and p.state and by~=me and W().home100()
   local asleep=home and (p.state.p-home):length()<34 or nil
   if p.asleep~=asleep then p.asleep=asleep;v:setActive(asleep and 0 or 1);p.masked=nil end
  end
  if v and p.state and by~=me and not p.asleep then
   local s=p.state
   s.age=s.age+dt
   p.hush=math.max(0,(p.hush or 0)-dt)
   local target=s.p+s.v*math.min(s.age,.4)
   local at=v:getPosition()
   local off=(target-at):length()
   local cur=orientation(v)
   local dot=math.abs(cur.x*s.q.x+cur.y*s.q.y+cur.z*s.q.z+cur.w*s.q.w)
   local moving=s.v:length()>.08
   local far=5+s.v:length()*.25
   local bumped=p.knocked and clock-p.knocked<1.6
   if p.wait then
   elseif p.solid and p.hush<=0 and (off>far or not moving and not bumped and not (p.led and off>.03 and s.rest<1.5) and (off>.006 or dot<.99999)) then
    -- Never drop a solid car into place. Let go of it first, and never
    -- while something is on its way into it.
    if off>far or off>.12 and s.rest>2 and calm110(v) then harden(p,v,false,"off "..math.floor(off*10)/10);p.steady=-.6;p.hush=off>far and .03 or .12 else p.hush=.35;v:queueLuaCommand("if stgGhost100 then stgGhost100.steer() end") end
   elseif off>far then
    -- A moving car lands already moving. Dropped at a standstill it only falls behind again.
    if p.hush<=0 then p.hush=moving and .1 or .35;p.led=nil;v:queueLuaCommand("if stgGhost100 then stgGhost100.steer() end");place(v,moving and target or s.p,s.q,moving and s.v or nil) end
   elseif moving or p.led and off>.03 and s.rest<1.5 then
    if s.fresh and p.hush<=0 then
     s.fresh=nil;p.led=true
     local d,u=s.q*vec3(0,1,0),s.q*z
     v:queueLuaCommand(string.format("if stgGhost100 then stgGhost100.steer(%.4f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f,%.5f,%.5f,%.3f,%.3f,%.3f,%.3f) end",s.p.x,s.p.y,s.p.z,d.x,d.y,d.z,u.x,u.y,u.z,s.v.x,s.v.y,s.v.z,s.age))
    end
   elseif not p.solid and (off>.006 or dot<.99999) and p.hush<=0 then
    p.hush=.35;p.led=nil;v:queueLuaCommand("if stgGhost100 then stgGhost100.steer() end");place(v,s.p,s.q)
   elseif p.led then p.led=nil;v:queueLuaCommand("if stgGhost100 then stgGhost100.steer() end") end
   s.rest=moving and 0 or s.rest+dt
  end
 end
end
local spawning
-- Rebuilding a friend's car can hand this player its driver's seat. Everyone
-- else would then believe they were driving it. Go straight back.
local kept110
local function backToSeat110(dt)
 local a=kept110;if not a then return end
 a.t=a.t-dt
 if be:getPlayerVehicleID(0)==a.car then
  local old=scenetree.findObjectById(a.seat)
  if old then be:enterVehicle(0,old) end
 end
 if a.t<=0 then kept110=nil end
end
local function ghostCar(k)
 local p=projects[k]
 if k==mineId() or not p.config or p.busy then return end
 local v=p.car and scenetree.findObjectById(p.car)
 if v and not p.stale then return end
 local pos=p.state and p.state.p or vec(p.at0);local q=p.state and p.state.q or rot(p.rot0)
 if not pos or not q then return end
 p.busy=true;spawning=p
 local seat=be:getPlayerVehicleID(0)
 local ok,why=pcall(function()
  if v then
   local _,_,S=scene()
   if S and S.id==p.car then W().leave100() end
   v:setDynDataFieldbyName("autoEnterVehicle",0,"false")
   v:respawn(serialize(p.config))
  else
   v=core_vehicles.spawnNewVehicle("barstow",{config=p.config,pos=pos+z*25,rot=q,autoEnterVehicle=false,removeTraffic=false,canSpawnAnotherVehicleCheck=false})
  end
 end)
 spawning=nil
 p.busy=nil;p.stale=nil
 if not ok then log("E","Shadetree","Friend's car: "..tostring(why)) end
 if v then
  if seat and seat>0 and seat~=v:getID() then kept110={car=v:getID(),seat=seat,t=1.2};backToSeat110(0) end
  p.car=v:getID();p.spawned=true;p.masked=nil;p.asleep=nil
  -- It appears overhead and is set down once it can no longer touch anything.
  p.state=p.state or {p=pos,q=q,v=vec3(0,0,0),age=0,rest=9}
  v.playerUsable=rules.drive=="open"
  v:queueLuaCommand("extensions.load('stgGhost100');if stgGhost100 then stgGhost100.copy() end;electrics.setIgnitionLevel(0);input.event('parkingbrake',1,1)")
  p.solid=false;p.steady=0;p.wait=1.2;p.mend=p.dents and true or nil
 end
end
local function applyMask(k)
 local p=projects[k]
 if not p or not p.mask or k==mineId() then return end
 local v=p.car and scenetree.findObjectById(p.car)
 if not v then return end
 local _,_,S=scene()
 if S and S.id==p.car then p.masked=nil;return end
 if p.masked then return end
 for name,a in pairs(p.mask) do v:setMeshAlpha(a,name,false) end
 p.masked=true
end
function M.dash(id,t)
 local k=byCar(id)
 if not k or type(t)~="table" or not live() or M.sim(k)~=me then return end
 local key=table.concat(t,",",1,7)..","..math.floor((t[8] or 0)/60)..","..(t[9] or 0)..","..(t[10] or 0)
 if M.dashKey==key and (M.dashAge or 0)<1 then return end
 M.dashKey=key;M.dashAge=0
 toAll({t="dash",k=k,d=t})
end

-- People ---------------------------------------------------------------------
local figure="art/shapes/shadetree_grant/stg_crew"
local function body(p,on)
 local b=p.figure
 if not on then
  for _,id in pairs(b or {}) do local o=scenetree.findObjectById(id);if o then o:delete() end end
  p.figure=nil;return
 end
 if b then return b end
 b={};p.figure=b
 if not M.painted and loadJsonMaterialsFile then loadJsonMaterialsFile("/art/shapes/shadetree_grant/crew100.main.materials.json");M.painted=true end
 local tag=("abc"):sub(p.id,p.id)
 for _,k in ipairs({"Body","ArmL","ArmR","LegL","LegR"}) do
  local o=createObject("TSStatic")
  o:setField("shapeName",0,figure..k:sub(1,4):gsub("Arm.","Arm"):gsub("Leg.","Leg").."100"..tag..".dae")
  o:setField("collisionType",0,"None");o:setField("decalType",0,"None")
  serial=serial+1
  o:registerObject("STGCREW_"..serial);scenetree.MissionGroup:addObject(o)
  b[k]=o:getID()
 end
 return b
end
local side=vec3(1,0,0)
local function turn(a) return quatFromAxisAngle(side,a) end
local function people(dt)
 local eye=core_camera.getPosition()
 for id,p in pairs(players) do
  if id~=me and p.p then
   local home=W().home100 and W().home100()
   -- With separate garages the shop is private.
   local private=rules.type=="strip" and home and (p.p-home):length()<34
   p.private=private
   local b=body(p,p.walk and not private and (p.p-eye):length()<400)
   if b then
    p.age=(p.age or 0)+dt
    local want=p.p+(p.v or vec3(0,0,0))*math.min(p.age,.25)
    local before=p.shown
    p.shown=p.shown and (p.shown-want):length()<4 and p.shown+(want-p.shown)*(1-math.exp(-dt*14)) or want
    local gone=before and p.shown-before or vec3(0,0,0);gone.z=0
    local pace=dt>0 and math.min(5,gone:length()/dt) or 0
    p.pace=(p.pace or 0)+(pace-(p.pace or 0))*(1-math.exp(-dt*8))
    p.step=((p.step or 0)+dt*(p.pace>.15 and 2.2+p.pace*2.3 or 0))%(2*math.pi)
    local swing=math.min(.55,p.pace*.26)*math.sin(p.step)
    local q=quatFromDir(vec3(math.sin(p.yaw or 0),math.cos(p.yaw or 0),0),z)
    p.face=p.face and p.face:nlerp(q,1-math.exp(-dt*12)) or q
    local at,face=p.shown,p.face
    local lift=p.hold and 1.15 or 0
    p.reach=(p.reach or 0)+(lift-(p.reach or 0))*(1-math.exp(-dt*9))
    if p.low then
     -- On the creeper: flat on their back, head where their eyes are.
     face=turn(math.pi/2)*p.face
     at=p.shown-face*vec3(0,0,1.62)
     at.z=p.shown.z+.24
     swing=0
    end
    local function set(k,off,a)
     local o=scenetree.findObjectById(b[k])
     if o then local c=at+face*off;local r=turn(a)*face;o:setPosRot(c.x,c.y,c.z,r.x,r.y,r.z,r.w) end
    end
    set("Body",vec3(0,0,0),0)
    set("ArmL",vec3(-.215,-.01,1.395),-swing+p.reach);set("ArmR",vec3(.215,-.01,1.395),swing+p.reach)
    set("LegL",vec3(-.093,0,.935),swing);set("LegR",vec3(.093,0,.935),-swing)
   end
   if not private and shadetree_mode800 and not shadetree_mode800.busy() then
    local seat=not p.walk and p.seat and carOf(p.seat)
    local at=seat and seat:getPosition()+z*1.75 or p.walk and p.shown and p.shown+z*(p.low and .75 or 2.02)
    local d=at and (at-eye):length()
    if at and d>1.1 and d<120 then debugDrawer:drawTextAdvanced(at,String and String(p.name) or p.name,ColorF(1,1,1,.92),true,false,ColorI(12,20,24,165)) end
   end
  end
 end
end

-- Incoming -------------------------------------------------------------------
local function announce(id) local p=players[id];return {id=id,name=p.name} end
local function removeProject(k)
 local p=projects[k];if not p then return end
 local _,_,S=scene()
 if S and p.car and S.id==p.car and k~=mineId() then W().leave100() end
 if p.spawned and p.car then local v=scenetree.findObjectById(p.car)
  if v then if be:getPlayerVehicleID(0)==p.car then gameplay_walk.setWalkingMode(true) end;v:delete() end end
 projects[k]=nil;look[k]=nil
end
-- Hand the garage file the latest state of every friend's car.
local function lodge(id)
 local p,x=players[id],projects[id]
 if role~="host" or not rules or rules.type~="garage" or not p or not p.lodger or not x or not x.data then return end
 local body=Y.copy(x.data)
 if x.dents and shadetree_crash410 and body.vehicle600 and not body.vehicle600.damage420 then shadetree_crash410.keep420(body,Y.copy(x.dents)) end
 if shadetree_assembly.valid(body) then shadetree_saves800.keep(p.lodger,{name=p.name,till=rules.money=="shared" or nil,body=body}) end
end
function M.lodge110() for id=2,3 do lodge(id) end end
function M.fetch(car,fn)
 M.fetching=fn;to(1,{t="kept",car=car})
end
local function gone(id,text)
 local p=players[id];if not p then return end
 lodge(id)
 wipe(p);body(p,false)
 if p.link then N.close(p.link) end
 players[id]=nil
 if rules and rules.type~="crew" then removeProject(id) end
 if text then tell(text) end
 M.push()
end
function on.players(m)
 if role~="guest" or type(m.list)~="table" then return end
 local have={}
 for _,a in ipairs(m.list) do
  local id=num(a.id,1,3)
  if id then have[id]=true
   local p=players[id] or {id=id};players[id]=p;p.name=clean(a.name,24,"Player "..id)
   if id~=me and not p.met then p.met=true;if live() then tell(p.name.." is here") end end
  end
 end
 for id,p in pairs(players) do if not have[id] and id~=me then gone(id,p.name.." left") end end
 M.push()
end
function on.rules(m) if role=="guest" then local t=rules.type;rules=check(m.r);rules.type=t;M.push();tell("The host changed the garage rules") end end
function on.record(m)
 local k=num(m.k,1,3)
 if not k or type(m.data)~="table" or not (shadetree_assembly and shadetree_assembly.valid(m.data)) then log("W","Shadetree","Friend's garage did not check out");return end
 if k==me and not (role=="guest" and rules.type=="crew") then return end
 local p=projects[k] or {};projects[k]=p
 p.shadow=Y.copy(m.data);p.pending={};p.rev=(p.rev or 0)+1
 if p.data then
  -- Same table, new contents: the open workshop keeps working on it.
  for n in pairs(p.data) do p.data[n]=nil end
  for n,v in pairs(m.data) do p.data[n]=v end
  touched(p.data,nil)
 else p.data=m.data end
 M.push()
end
-- An edit from someone working on a car this game owns.
function on.edit(m)
 local k=num(m.k,1,3)
 if k~=me or type(m.ops)~="table" or #m.ops>4000 then return end
 local p=projects[k];if not p or not p.data then return end
 local who=m.from
 if rules.type=="garage" and rules.cars=="own" then to(who,{t="record",k=k,data=p.shadow});return end
 local undo=Y.apply(p.data,m.ops)
 if undo and not shadetree_assembly.valid(p.data) then Y.undo(undo);undo=nil end
 if not undo then
  to(who,{t="record",k=k,data=p.shadow});log("W","Shadetree","Edit from "..name(who).." did not fit and was sent back");return
 end
 Y.apply(p.shadow,m.ops);p.rev=(p.rev or 0)+1
 toAll({t="patch",k=k,ops=m.ops,by=who,n=m.n})
 if sharedMoney() then for _,op in ipairs(m.ops) do if op[3]=="+" then toAll({t="till",d=op[2]}) end end end
 M.dirty=true
 touched(p.data,m.ops)
end
function on.patch(m)
 local k=num(m.k,1,3);local p=k and projects[k]
 if not p or not p.data or not p.shadow or type(m.ops)~="table" or m.from~=k then return end
 if m.by==me then if p.pending then p.pending[m.n]=nil end;return end
 local ops=Y.filter(m.ops,p.pending or {})
 if #ops==0 then return end
 p.rev=(p.rev or 0)+1
 if not Y.apply(p.shadow,ops) or not Y.apply(p.data,ops) then to(k,{t="ask",k=k});return end
 touched(p.data,ops)
end
-- Two people editing the same corner of a record at the same moment can leave
-- one copy a step behind. When a garage goes quiet its owner says what it adds
-- up to, and anyone who gets a different number asks for a fresh copy.
local counts={}
local function count(k,p,done)
 local rev=p.rev or 0
 counts[k]=coroutine.create(function()
  local h=Y.tally(p.shadow,coroutine.yield)
  if projects[k]==p and (p.rev or 0)==rev then done(h) end
 end)
end
function M.settle(dt)
 for k,c in pairs(counts) do
  -- An edit can land halfway through a count. Drop it; the next one is close.
  local ok=coroutine.resume(c)
  if not ok or coroutine.status(c)=="dead" then counts[k]=nil end
 end
 for k,p in pairs(projects) do
  if p.shadow and p.data then
   if p.rev~=p.seenRev then p.seenRev=p.rev;p.still=0 else p.still=(p.still or 0)+dt end
   local owner=k==me and not (role=="guest" and rules.type=="crew")
   if owner and p.still>3 and p.toldRev~=(p.rev or 0) and not counts[k] then
    p.toldRev=p.rev or 0
    count(k,p,function(h) toAll({t="sum",k=k,h=h}) end)
   end
  end
 end
end
function on.sum(m)
 local k,h=num(m.k,1,3),num(m.h,0,1e10);local p=k and projects[k]
 if not p or not h or not p.shadow or m.from~=k or next(p.pending or {}) or p.healed==h then return end
 count(k,p,function(mine)
  if mine==h then return end
  p.healed=h;M.heals=(M.heals or 0)+1
  log("I","Shadetree","Fresh copy of "..name(k).."'s garage")
  -- Anything not sent yet goes first, so the copy comes back with it in.
  M.before(p.data);to(k,{t="ask",k=k})
 end)
end
function on.ask(m) if num(m.k,1,3)==me then sendRecord(m.from,me) end end
function on.till(m)
 if not sharedMoney() or not num(m.d,-1e9,1e9) then return end
 local p=projects[me]
 if till(p and p.data) then
  p.data.business.cash=math.max(0,p.data.business.cash+m.d)
  if p.shadow then p.shadow.business.cash=p.data.business.cash;p.rev=(p.rev or 0)+1;toAll({t="patch",k=me,ops={{{"business","cash"},p.data.business.cash}}}) end
  M.dirty=true
 end
end
function on.car(m)
 local k=num(m.k,1,3)
 if not k or k==mineId() or type(m.config)~="table" then return end
 local p=projects[k] or {};projects[k]=p
 if p.car then p.stale=true end
 p.config=m.config;p.at0=m.p;p.rot0=m.q;p.mask=nil
end
function on.mask(m)
 local p=projects[num(m.k,1,3) or 0];if not p or type(m.m)~="table" then return end
 p.mask=p.mask or {}
 for k,a in pairs(m.m) do if type(k)=="string" and num(a,0,1) then p.mask[k]=a end end
 p.masked=nil
end
function on.go(m)
 local k=num(m.k,1,3);local p=k and projects[k]
 local pos,q,v=vec(m.p),rot(m.q),vec(m.v)
 if not p or not pos or not q then return end
 local at,now=num(m.c,-1e12,1e12),hostTime()
 local late=at and now and math.max(0,math.min(.25,now-at)) or 0
 p.late=late
 local n={p=pos,q=q,v=v or vec3(0,0,0),age=late,rest=p.state and p.state.rest or 0,fresh=true}
 p.state=n
end
function on.kept(m)
 if role=="host" then
  local p=players[m.from];local car=clean(m.car,40)
  if p and p.link and car then p.lodger=car;N.send(p.link,{t="kept",row=shadetree_saves800.kept(car)}) end
 elseif M.fetching and m.from==1 then local f=M.fetching;M.fetching=nil;f(m.row) end
end
-- The other driver's game felt a hit that may have missed here.
function on.hit(m)
 local k=num(m.k,1,3);local p=k and projects[k];local d=vec(m.d)
 if not p or not d or rules.crash~="on" or M.sim(k)~=me then return end
 p.bang={v=d:length()>9 and d*(9/d:length()) or d,t=.3}
end
local function bang(dt)
 for k,p in pairs(projects) do local b=p.bang
  if b then b.t=b.t-dt
   if M.touched()<1.1 then p.bang=nil
   elseif b.t<=0 then p.bang=nil
    local v=carOf(k);if v then M.shoves=(M.shoves or 0)+1;v:queueLuaCommand(string.format("extensions.load('stgGhost100');stgGhost100.shove(%.2f,%.2f,%.2f)",b.v.x,b.v.y,b.v.z)) end
   end
  end
 end
end
-- Bent metal. Whoever had the wheel says what the car looks like now.
local function dents(dt)
 for k,p in pairs(projects) do
  local v=carOf(k);local row=v and map and map.objects and map.objects[v:getID()]
  if row and M.sim(k)==me then
   local far=math.abs((row.damage or 0)-(p.bent or 0))
   if far>40 and v:getVelocity():length()<.4 and not p.asked and shadetree_crash410 then
    p.calm=(p.calm or 0)+dt
    if p.calm>1.4 then
     p.calm=0;p.asked=true;local dmg=row.damage or 0
     shadetree_crash410.request420(v,function(blocks)
      p.asked=nil
      if not blocks or not M.on() or projects[k]~=p then return end
      p.bent=dmg;p.dents=next(blocks) and blocks or nil
      toAll({t="dents",k=k,b=blocks})
     end)
    end
   else p.calm=0 end
  elseif row and p.spawned and p.fix then
   local own=carOf(mineId());local _,_,S=scene()
   if (not own or own:getVelocity():length()<1.5) and v:getVelocity():length()<.6 and not (S and S.id==v:getID()) then
    p.fix=nil
    if p.dents or (row.damage or 0)>40 then p.stale=true end
   end
  end
 end
end
function on.dents(m)
 local k=num(m.k,1,3);local p=k and projects[k]
 if not p or type(m.b)~="table" or not shadetree_crash410 or not shadetree_crash410.valid({vehicle600={damage420=m.b}}) then return end
 local b=next(m.b) and m.b or nil
 if k==mineId() then
  -- A friend bent this car. The dents are real, and they stay.
  local v=carOf(k);if v and b then shadetree_crash410.restore420(v,{vehicle600={damage420=b}}) end
  p.dents=b;return
 end
 p.dents=b;p.fix=true
end
function on.dash(m)
 local k=num(m.k,1,3);local p=k and projects[k];local d=m.d
 local v=p and M.sim(k)~=me and carOf(k)
 if not v or type(d)~="table" then return end
 for i=1,10 do if not num(d[i],-20000,20000) then return end end
 local _,_,S=scene()
 local quiet=S and S.id==v:getID() and S.test806 and true or false
 v:queueLuaCommand(string.format("if not stgGhost100 then extensions.load('stgGhost100') end;if stgGhost100 then stgGhost100.set(%.2f,%.2f,%.3f,%.2f,%.2f,%d,%d,%.0f,%d,%d,%s) end",d[1],d[2],d[3],d[4],d[5],d[6],d[7],d[8],d[9],d[10],tostring(quiet)))
end
function on.pose(m)
 local p=players[m.from];if not p then return end
 p.walk=m.w==true;p.p=vec(m.p) or p.p;p.v=vec(m.v);p.yaw=num(m.y,-7,7) or 0;p.age=0
 p.seat=num(m.s,1,3);p.at=num(m.a,1,3)
 p.up=type(m.u)=="table" and m.u or nil;p.low=m.l==true or nil
 p.hold=type(m.h)=="string" and m.h:sub(1,48) or nil
 p.holdKey=type(m.hk)=="string" and m.hk:sub(1,64) or nil
end
function on.props(m)
 local p=players[m.from];if not p or type(m.set)~="table" then return end
 if m.full or p.propsAt~=m.k then
  -- Leaving a car does not clear the bay. Its parts stay where they lie
  -- until someone opens that car again.
  if p.propsAt and p.propsAt~=m.k then local f=projects[p.propsAt];if f then if f.left then wipe({props=f.left}) end;f.left=p.props;p.props={} end end
  wipe(p);p.moving={}
  p.propsAt=num(m.k,1,3)
  local f=projects[p.propsAt or 0];if f and f.left then wipe({props=f.left});f.left=nil end
 end
 p.props=p.props or {};p.moving=p.moving or {}
 local n=0;for _ in pairs(p.props) do n=n+1 end
 for k,a in pairs(m.set) do
  k=tostring(k):sub(1,64)
  if type(a)=="table" and shapeOk(a[1]) and vec({a[2],a[3],a[4]}) and rot({a[5],a[6],a[7],a[8]}) then
   local g=p.props[k]
   if g and g.s~=a[1] then drop(g);g=nil end
   if not g and n<1800 then g={s=a[1]};p.props[k]=g;n=n+1 end
   if g then
    local e=type(a[9])=="table" and {num(a[9][1],.001,20),num(a[9][2],.001,20),num(a[9][3],.001,20)} or nil
    if e and not (e[1] and e[2] and e[3]) then e=nil end
    if g.id and not sameSize(e,g.e) then local o=scenetree.findObjectById(g.id);if o then o:setScale(e and vec3(e[1],e[2],e[3]) or vec3(1,1,1)) end end
    g.x,g.y,g.z,g.a,g.b,g.c,g.w,g.e=a[2],a[3],a[4],a[5],a[6],a[7],a[8],e
    if g.id then g.rest=0;p.moving[g]=g end
   end
  end
 end
 for _,k in ipairs(type(m.del)=="table" and m.del or {}) do local g=p.props[k];if g then drop(g);p.moving[g]=nil;p.props[k]=nil end end
 M.redraw=true
end
function on.shut(m)
 local p=players[m.from];if not p then return end
 local f=projects[p.propsAt or 0]
 if m.gone then wipe(p) elseif f then if f.left then wipe({props=f.left}) end;f.left=p.props end
 p.props={};p.moving={};p.propsAt=nil;M.redraw=true
end
function on.run(m)
 local w=W();local _,_,S=scene();local k=num(m.k,1,3)
 if S and k and M.projectOf(S.primary1000 or S.data)==k and w.run100 then w.run100(m.what,num(m.id,0,9999)) end
end
function on.say(m) local s=clean(m.s,120);if s then tell(name(m.from)..":  "..s) end end
function on.want(m) if m.k==me then
  local w=W();local p=projects[me]
  local item,why
  if rules.parts=="shared" and p and p.data then item,why=w.give100(p.data,m.id) else why="Parts are not shared here" end
  if item then M.after(p.data);M.dirty=true;touched(p.data,{{{"bay1000"},true}}) end
  to(m.from,{t="here",item=item,why=why})
 end end
function on.here(m)
 M.asking=nil
 if type(m.item)~="table" then tell(clean(m.why,90,"That part stays with its owner"));return end
 local ok,msg=W().take100(m.item)
 if not ok then to(m.from,{t="back",item=m.item});tell(msg or "Hands full") end
end
function on.back(m) local p=projects[me];if p and p.data and type(m.item)=="table" then W().back100(p.data,m.item);M.after(p.data);M.dirty=true;touched(p.data,{{{"bay1000"},true}}) end end
function on.race(m) if shadetree_versus100 then shadetree_versus100.receive(m.from,m) end end
function on.bye(m) gone(m.from,name(m.from).." left") end
function on.beat(m) if role=="guest" and m.from==1 and num(m.m,0,1e10) then shadetree_clock600.follow100(m.m) end end

local function handle(id,m)
 if role=="host" then
  m.from=id
  local dest=num(m.to,1,3)
  if dest and dest~=1 then local p=players[dest];if p and p.link then N.send(p.link,m) end;return end
  if not dest then toAll(m,id) end
 else m.from=num(m.from,1,3) or 1 end
 local f=type(m.t)=="string" and on[m.t]
 if f then
  local ok,e=pcall(f,m)
  if not ok then log("E","Shadetree","Multiplayer "..m.t..": "..tostring(e));M.lastError=m.t..": "..tostring(e) end
 end
end

-- Meeting --------------------------------------------------------------------
local function prefs() local ok,d=pcall(jsonReadFile,PREFS);return type(d)=="table" and d or {} end
M.prefs=prefs
local function remember(t) local d=prefs();for k,v in pairs(t) do d[k]=v end;pcall(jsonWriteFile,PREFS,d,true) end
function M.host(o)
 if role then return false,"Already in a session" end
 o=type(o)=="table" and o or {}
 local d=prefs()
 local port=num(tonumber(o.port),1024,65000) or PORT
 local s,e=N.listen(port,d.bind)
 if not s then return false,"Could not open the garage to friends. "..e end
 server,role,me=s,"host",1
 rules=check(o.rules)
 M.port,M.pass,M.seats=port,clean(o.pass,24,""),num(tonumber(o.seats),2,3) or 3
 players={[1]={id=1,name=clean(o.name,24,"Host")}};projects={}
 -- The garage keeps one identity, so a friend's car stays with it.
 local save=shadetree_saves800 and shadetree_saves800.current and shadetree_saves800.current()
 local all=type(d.garages)=="table" and d.garages or {}
 if save then
  if type(all[save.id])~="string" then all[save.id]=string.format("%x-%x-%x",os.time(),math.random(1,2^30),math.floor(os.clock()*1e6)%2^30) end
  M.garage=all[save.id]
 end
 remember({name=players[1].name,port=port,rules=rules,seats=M.seats,pass=M.pass,garages=all})
 if not d.bind then beacon=N.beacon() end
 local _,data=W().state800()
 local _,_,S=scene()
 if S and S.primary1000 then data=S.primary1000 end
 if data then M.record100(data) end
 M.push();return true
end
function M.join(o)
 if role or dial then return false,"Already connecting" end
 local port=num(tonumber(o.port),1024,65000) or PORT
 local address=clean(o.address,80)
 if not address then return false,"Type your friend's address" end
 local host,p=address:match("^([^:]+):(%d+)$")
 if host then address,port=host,tonumber(p) end
 local d,e=N.dial(address,port)
 if not d then return false,e end
 dial=d;M.asked={name=clean(o.name,24,"Friend"),pass=clean(o.pass,24,""),done=o.done}
 remember({name=M.asked.name,address=address,joinPort=port,joinPass=M.asked.pass})
 why=nil;M.push();return true
end
local function dropAll(text)
 for id=2,3 do lodge(id) end
 local own=role=="guest" and me and projects[me] and projects[me].data
 for id,p in pairs(players) do wipe(p);body(p,false);if p.link then N.close(p.link) end end
 for k,p in pairs(projects) do if p.left then wipe({props=p.left}) end;removeProject(k) end
 for k in pairs(covered) do uncover(k) end
 if server then pcall(function() server:close() end) end
 if beacon then pcall(function() beacon:close() end) end
 if dial then pcall(function() dial.sock:close() end) end
 local was,kind=role,rules and rules.type
 role,me,rules,server,beacon,dial=nil,nil,nil,nil,nil,nil
 players,projects,look,sent={},{},{},{}
 M.want,M.hostHome,M.dirty,M.asked,M.asking,M.sentAt,M.tod,M.bay,M.moving,M.garage,M.fetching=nil
 sync110=nil;M.easyUntil=nil
 -- Mid-job on a friend's car, the workshop still remembers theirs. Hand it back this player's own.
 if own then W().own100(own,shadetree_mode800.project901()) end
 if was=="guest" then M.wallet(false);shadetree_clock600.follow100() end
 if text then tell(text) end
 why=text;M.push()
 if was=="guest" and kind then
  shadetree_mode800.dropped100(kind,text)
 end
end
function M.leave(text)
 if not role and not dial then return end
 toAll({t="bye"})
 for _,p in pairs(players) do if p.link then N.step(p.link,0,function() end) end end
 dropAll(text)
end
-- With one shared till a guest's own cash waits in a side file.
function M.wallet(open,d,cash)
 local save=shadetree_saves800 and shadetree_saves800.current and shadetree_saves800.current()
 if not save then return end
 local path="settings/shadetree_wallet_"..save.id..".json"
 if open then
  if not FS:fileExists(path) then jsonWriteFile(path,{cash=d.business.cash},true) end
  d.business.cash=cash
 elseif FS:fileExists(path) then
  local w=jsonReadFile(path)
  local s,data=W().state800();data=d or s and s.primary1000 or data
  if type(w)=="table" and num(w.cash,0,1e9) and till(data) then
   data.business.cash=w.cash
   if s and s.base1000 and s.base1000.business then s.base1000.business.cash=w.cash end
   if d or W().write100(data) then FS:removeFile(path) end
  end
 end
end
function M.fail(msg) why=msg;M.push() end
function M.guestRecord() local p=projects[1];return p and Y.copy(p.shadow),M.hostStory end
local function hello(l)
 for id=2,M.seats do if not players[id] then
  players[id]={id=id,link=l,name="Friend"};return id end end
end
local function meet(dt)
 if server then
  local l=N.accept(server)
  if l then local id=hello(l)
   if not id then N.send(l,{t="no",why="That garage is full"});N.step(l,0,function() end);N.close(l) end end
 end
 if dial then
  local l,e=N.dialing(dial,dt)
  if l then
   dial=nil;role="guest";players={[1]={id=1,link=l,name="Host"}}
   N.send(l,{t="hello",proto=PROTO,build=BUILD,name=M.asked.name,pass=M.asked.pass})
  elseif e then dial=nil;why=e..". Check the address, and that your friend's garage is open.";local f=M.asked and M.asked.done;M.asked=nil;M.push();if f then f(false,why) end end
 end
end
local function greet(id,m)
 local p=players[id]
 if m.t~="hello" then return end
 local no
 if m.proto~=PROTO or m.build~=BUILD then no="Different versions of Shadetree. The host has "..BUILD.."."
 elseif M.pass~="" and m.pass~=M.pass then no="Wrong password" end
 if not no and not live() then no="The host is still loading. Try again in a moment." end
 if no then N.send(p.link,{t="no",why=no});N.step(p.link,0,function() end);N.close(p.link);players[id]=nil;return end
 p.name=clean(m.name,24,"Friend");p.ok=true
 local home,q,bench=W().home100()
 local d=projects[1] and projects[1].data
 N.send(p.link,{t="yes",id=id,name=players[1].name,rules=rules,bay=M.bay,garage=M.garage,home=home and {P3(home),P4(q),P3(bench)},cash=till(d),story=shadetree_saves800 and shadetree_saves800.current() and shadetree_saves800.current().story})
 local list={};for i in pairs(players) do list[#list+1]=announce(i) end
 toAll({t="players",list=list})
 for k,x in pairs(projects) do if x.data then x.shadow=x.shadow or Y.copy(x.data);N.send(p.link,{t="record",k=k,data=x.shadow,from=k}) end end
 M.fresh=true
 tell(p.name.." joined");M.push()
end
local function welcomed(m)
 if m.t=="no" then local f=M.asked and M.asked.done;local e=clean(m.why,120,"Refused");dropAll();why=e;M.push();if f then f(false,e) end;return end
 if m.t~="yes" then return end
 me=num(m.id,2,3);rules=check(m.rules)
 if type(m.home)=="table" then local a,b,c=vec(m.home[1]),rot(m.home[2]),vec(m.home[3]);if a and b and c then M.hostHome={centre=a,rot=b,bench=c} end end
 if type(m.bay)=="table" then local map,seen={},{};for i=1,3 do local b=num(m.bay[i],1,3);if b and not seen[b] then seen[b]=true;map[i]=b end end;if #map==3 then M.bay=map end end
 M.garage=clean(m.garage,40);M.hostName=clean(m.name,24,"Friend")
 M.hostCash=num(m.cash,0,1e9);M.hostStory=num(m.story,1,10)
 players[me]={id=me,name=M.asked.name};players[1].ok=true
 M.push()
 -- Loading the map stops this game for the better part of a minute.
 toAll({t="busy"})
 if rules.type~="crew" then local f=M.asked.done;M.asked.done=nil;if f then f(true) end end
end
-- The guest's own garage finished loading.
function M.ready(d)
 if not M.on() then return end
 if role=="guest" and rules.type~="crew" then
  if sharedMoney() and M.hostCash and till(d) then
   local p=projects[1] and projects[1].data
   M.wallet(true,d,till(p) or M.hostCash);W().write100(d)
  end
 end
 if not (role=="guest" and rules.type=="crew") then M.record100(d) else
  projects[1].spawned=nil
 end
 M.fresh=true
 toAll({t="need"})
end
function on.need(m)
 M.fresh=true
 local p=players[m.from];if role=="host" and p and p.link then p.link.patience=nil end
end
function on.busy(m) local p=players[m.from];if role=="host" and p and p.link then p.link.patience=240 end end

-- Walking up to a friend's car -------------------------------------------------
local function aimed(eye,f)
 if not live() or rules.type~="garage" or rules.cars~="open" then return end
 local _,_,S=scene();if not S then return end
 local best,far
 for k,p in pairs(projects) do
  local v=p.data and carOf(k)
  if v and v:getID()~=S.id and v:getVelocity():length()<.2 then
   local q=orientation(v):inversed()
   local e=q*(eye-(v:getPosition()));local d=q*f
   -- Ray against a box a little smaller than the body.
   local lo,hi=vec3(-.98,-2.45,-.6),vec3(.98,2.45,.9)
   local a,b=0,3.2
   for _,x in ipairs({"x","y","z"}) do
    if math.abs(d[x])<1e-6 then if e[x]<lo[x] or e[x]>hi[x] then a=1;b=0 end
    else local t1,t2=(lo[x]-e[x])/d[x],(hi[x]-e[x])/d[x];if t1>t2 then t1,t2=t2,t1 end;a=math.max(a,t1);b=math.min(b,t2) end
   end
   if a<=b and (not far or a<far) then best,far=k,a end
  end
 end
 return best
end
M.aimed=aimed
local function homeBay(k) return bays[M.bayOf(k)] end
function M.parked(k)
 local v=carOf(k);local w=W()
 local c,q=w.home100();if not v or not c then return false end
 local p=c+q*(homeBay(k) or vec3(0,0,0))
 local d=v:getPosition()-p
 return math.abs(d.z)<1.4 and vec3(d.x,d.y,0):length()<1.7
end
local function free(S) return not (S.grip10 or S.hand or S.carry or S.spray or S.under or S.lifting or S.liftBase or S.settling or S.test806 or S.chest095 or S.hoist140 or S.coach or S.tools or S.computer or S.measure or S.orbit or S.primary1000) end
M.free=free
function M.hint(eye,f)
 local k=aimed(eye,f)
 if k then
  local own=k==mineId()
  local _,_,S=scene()
  if not M.parked(k) then return own and "YOUR CAR" or name(k):upper().."'S CAR","Park it in its bay to work on it" end
  if not free(S) then return own and "YOUR CAR" or name(k):upper().."'S CAR","Free your hands to work here" end
  return own and "YOUR CAR" or name(k):upper().."'S CAR",own and "K   Work on your car" or "K   Lend a hand"
 end
 local g=M.reach(eye,f)
 if g then return clean(g.label,40,"PART"):upper(),name(g.k).."'s part   /   K   Take it" end
end
function M.act(eye,f)
 local k=aimed(eye,f)
 local _,_,S=scene()
 if k then
  if not free(S) or not M.parked(k) then return false end
  return M.open(k)
 end
 local g=M.reach(eye,f)
 if g and not M.asking then M.asking=clock;to(g.k,{t="want",k=g.k,id=g.id});return true end
end
function M.open(k)
 M.want=k~=me and k or nil
 local ok,msg=W().switch100(carOf(k))
 M.want=nil
 if ok then tell(k==mineId() and "Back on your own car" or "Helping with "..name(k).."'s car") elseif msg then tell(msg) end
 return ok
end
-- A friend's loose part near the middle of the view.
function M.reach(eye,f)
 if not live() or rules.type~="garage" or rules.parts~="shared" then return end
 local _,_,S=scene();if not S or not free(S) then return end
 local at=M.projectOf(S.primary1000 or S.data)
 local c,q=W().home100()
 local best,score
 for k,p in pairs(projects) do
  if k~=at and k~=me and p.data and p.data.bay1000 then
   for id,o in pairs(p.data.bay1000.items or {}) do
    if type(o)=="table" and not o.cargo and not o.haul390 and not M.claimed(p.data,id) then
     local v=c+q*vec3(o.x or 0,o.y or 0,(o.z or 0)+(o.h or .1)*.5)-eye
     local t=v:dot(f)
     if t>.2 and t<2.1 then
      local r=math.max(.07,math.min(.24,math.max(o.w or .1,o.l or .1,o.h or .1)*.45))
      local e=(v-f*t):length()/r
      if e<1 and (not score or e<score) then best,score={k=k,id=id,label=o.label},e end
     end
    end
   end
  end
 end
 return best
end
-- Cranking and shutting off happens in every game at that car.
function M.run(S,what,id)
 if not live() or M.echo then return end
 local k=M.projectOf(S.primary1000 or S.data)
 if k then toAll({t="run",k=k,what=what,id=id}) end
end
-- Trade places so either car can have the lift.
function M.bayOf(k) return M.bay and M.bay[k] or k end
function M.trade(k)
 k=num(k,2,3);if not live() or rules.type~="garage" or not k then return false end
 toAll({t="trade",k=k});on.trade({k=k,from=me});return true
end
function on.trade(m)
 if role~="host" then return end
 local k=num(m.k,2,3)
 if not k or not projects[k] then return end
 local up;for _,p in pairs(players) do if p.up and (p.at==1 or p.at==k) then up=true end end
 for _,n in ipairs({1,k}) do if up or not M.parked(n) then toAll({t="say",s="Both cars have to be parked in their bays to trade"});tell("Both cars have to be parked in their bays to trade");return end end
 local map={};for i=1,3 do map[i]=M.bayOf(i) end
 map[1],map[k]=map[k],map[1]
 toAll({t="bays",map=map});on.bays({map=map})
end
-- Nobody has to ask. Back out, and whoever pulls in has that bay.
local settledFor={}
local function pullIn(dt)
 if role~="host" or rules.type~="garage" then return end
 local c,q=W().home100();if not c then return end
 local function off(k,b) local v=carOf(k);if not v then return 1e9 end
  local d=q:inversed()*(v:getPosition()-c)-bays[b]
  return math.abs(d.z)<1.4 and math.sqrt(d.x*d.x+d.y*d.y) or 1e9 end
 for k in pairs(projects) do
  local v=carOf(k);local mine=M.bayOf(k);local into
  if v and v:getVelocity():length()<.15 then for b=1,3 do if b~=mine and off(k,b)<1.5 then into=b end end end
  local held;if into then for j in pairs(projects) do if j~=k and M.bayOf(j)==into and off(j,into)<4 then held=true end end end
  settledFor[k]=into and not held and (settledFor[k] or 0)+dt or 0
  if settledFor[k]>.8 then
   settledFor[k]=0
   local map={};for i=1,3 do map[i]=M.bayOf(i);if map[i]==into then map[i]=mine end end;map[k]=into
   toAll({t="bays",map=map,drove=k});on.bays({map=map,drove=k});return
  end
 end
end
function on.bays(m)
 if type(m.map)~="table" then return end
 local map,seen={},{}
 for i=1,3 do local b=num(m.map[i],1,3);if not b or seen[b] then return end;seen[b]=true;map[i]=b end
 local old=M.bayOf(me);M.bay=map
 if num(m.drove,1,3) then tell((m.drove==me and "You have " or name(m.drove).." has ")..(map[m.drove]==1 and "the lift" or "bay "..map[m.drove])..(map[me]~=old and m.drove~=me and "   /   Your spot is bay "..map[me] or ""));return end
 M.easy110(6)
 if M.bayOf(me)~=old then M.moving=clock+.3 else tell("Cars traded bays") end
end

-- Clockwork ------------------------------------------------------------------
local function every(k,t,dt) timers[k]=(timers[k] or 0)+dt;if timers[k]>=t then timers[k]=0;return true end end
local function pose()
 local v=be:getPlayerVehicle(0);if not v then return end
 local walk=gameplay_walk.isWalking()
 local f=core_camera.getForward()
 local objects,poses,S=scene()
 local at=S and M.projectOf(S.primary1000 or S.data)
 local seat=not walk and byCar(v:getID()) or nil
 local mePlayer=players[me];mePlayer.seat=seat;mePlayer.at=at;mePlayer.walk=walk
 local hold=S and (S.grip10 or S.hand) or nil
 mePlayer.hold=hold
 local up=S and shadetree_undercar.export100(S) or nil
 mePlayer.up=up
 local low=S and S.posture155 and S.posture155.roll and true or nil
 if S then local p=helper(S,function(p) return p.up end);shadetree_undercar.mirror100(S,p and p.up) end
 local hk=S and S.grip10 and W().holdKey100 and W().holdKey100(S) or nil
 -- Feet on the ground below, wherever the walking camera's own body is.
 local at3=v:getPosition()
 if walk then
  local eye=core_camera.getPosition()
  if low then at3=vec3(eye.x,eye.y,eye.z);local d=castRayStatic(eye,vec3(0,0,-1),2);if d<2 then at3.z=eye.z-d end
  else local top=at3+z*.7;local d=castRayStatic(top,vec3(0,0,-1),4);if d<4 then at3=top-z*d end end
 end
 toAll({t="pose",w=walk,p=P3(at3),v=P3(v:getVelocity()),y=r4(math.atan2(f.x,f.y)),s=seat,a=at,h=hold,hk=hk or S and S.hand or nil,u=up,l=low})
end
local function cars()
 for k,p in pairs(projects) do
  local v=carOf(k)
  if v and M.sim(k)==me then
   local vel=v:getVelocity();local pos=v:getPosition();local q=orientation(v)
   local l=p.told
   p.quietFor=(p.quietFor or 0)+1
   if not l or (l.p-pos):length()>.002 or math.abs(l.q.x*q.x+l.q.y*q.y+l.q.z*q.z+l.q.w*q.w)<.999998 or vel:length()>.06 or p.quietFor>40 then
    p.told={p=vec3(pos),q=q};p.quietFor=0
    toAll({t="go",k=k,p=P3(pos),q=P4(q),v=vel:length()>.05 and P3(vel) or {0,0,0},c=hostTime()})
   end
  end
 end
end
function M.push(force)
 if not guihooks then return end
 local list={}
 for id=1,3 do local p=players[id];if p then list[#list+1]={id=id,name=p.name,me=id==me,ready=p.at~=nil} end end
 local rows={};for _,g in pairs(found) do rows[#rows+1]=g end
 table.sort(rows,function(a,b) return a.address<b.address end)
 M.state={role=role,connecting=dial~=nil or role=="guest" and not rules,rules=rules,players=list,port=M.port,pass=M.pass,address=role=="host" and N.address() or nil,why=why,found=rows,prefs=prefs()}
 guihooks.trigger("ShadetreeCrew100",M.state)
end
function M.browse(on)
 if on and not ears then ears=N.ears(PORT+1);found={} elseif not on and ears then pcall(function() ears:close() end);ears=nil end
 M.push()
end
function M.setRules(r)
 if role~="host" then return false end
 local t=rules.type;rules=check(r);rules.type=t
 remember({rules=rules});toAll({t="rules",r=rules});M.push();return true
end
function M.say(s) s=clean(s,120);if s and M.on() then toAll({t="say",s=s});tell("You:  "..s) end end
local function step(dt)
 clock=clock+dt
 local mode=shadetree_mode800
 if mode and mode.host100 and mode.active() and not role then local o=mode.host100;mode.host100=nil;local ok,e=M.host(o);if not ok then tell(e) end end
 if ears then N.hear(ears,function(m,ip)
   if m.shadetree and type(ip)=="string" then
    found[ip]={address=ip,port=num(m.port,1024,65000) or PORT,name=clean(m.name,24,"Garage"),garage=clean(m.garage,40),type=allowed.type[m.type] and m.type or "garage",here=num(m.here,1,3) or 1,seats=num(m.seats,2,3) or 3,locked=m.locked==true,at=clock}
   end end)
  if every("found",1,dt) then for ip,g in pairs(found) do if clock-g.at>6 then found[ip]=nil end end;M.push() end
 end
 if not role and not dial then return end
 meet(dt)
 if role=="host" then
  for id,p in pairs(players) do if p.link then
   N.step(p.link,dt,function(m) if p.ok then handle(id,m) else greet(id,m) end end)
   if p.link.dead and players[id]==p then
    local left=p.name;local was=p.ok
    p.link=p.link;gone(id,was and left.." lost the connection" or nil)
    local list={};for i in pairs(players) do list[#list+1]=announce(i) end;toAll({t="players",list=list})
   end
  end end
  if beacon and live() and every("beacon",2,dt) then local n=0;for _ in pairs(players) do n=n+1 end
   N.shout(beacon,PORT+1,{shadetree=1,port=M.port,name=players[1].name,type=rules.type,here=n,garage=M.garage,seats=M.seats,locked=M.pass~=""}) end
 elseif role=="guest" then
  local p=players[1]
  if p and p.link then
   N.step(p.link,dt,function(m) if not me then welcomed(m) else
     handle(1,m)
     if m.t=="record" and rules.type=="crew" and M.asked and M.asked.done and projects[1] and projects[1].data then local f=M.asked.done;M.asked.done=nil;f(true) end
    end end)
   if role and p.link.dead then
    local f=M.asked and M.asked.done
    dropAll(rules and rules.type=="strip" and "Your friend's garage closed. Yours stays open." or "The host's garage closed. Your car is saved there.")
    if f then f(false,why) end
    return
   end
  end
 end
 if not M.on() then return end
 if every("beat",3,dt) then
  -- One sky for everybody, set by the host's shop clock.
  local d=projects[1] and projects[1].data
  toAll({t="beat",m=role=="host" and d and live() and shadetree_clock600.minutes(d) or nil})
 end
 if not live() then return end
 W().tick100(dt)
 M.dashAge=(M.dashAge or 0)+dt
 if every("pose",.05,dt) then pose();cars() end
 if every("dash",.1,dt) then for k in pairs(projects) do local v=carOf(k)
   if v and M.sim(k)==me then v:queueLuaCommand("if not stgGhost100 then extensions.load('stgGhost100') end;if stgGhost100 then stgGhost100.ask() end") end end end
 if every("props",.11,dt) then
  collect()
  local objects,_,S=scene()
  if not S and M.opened then M.opened=nil;toAll({t="shut",gone=true}) elseif S then M.opened=true end
 end
 bang(dt)
 if every("dents",.5,dt) then dents(.5) end
 if every("look",.7,dt) then
  if M.fresh then M.fresh=nil;M.sentAt=nil;sendLook(true);for k,p in pairs(projects) do if p.dents and M.sim(k)==me then toAll({t="dents",k=k,b=p.dents}) end end else sendLook(false) end
  for k,p in pairs(projects) do ghostCar(k) end
 end
 if every("draw",.25,dt) or M.redraw then M.redraw=nil;refresh() end
 for k,p in pairs(projects) do if p.wait then p.wait=p.wait-dt;if p.wait<=0 then p.wait=nil;p.masked=nil;if p.mend then p.mend=nil;local v=carOf(k);if v and p.dents then shadetree_crash410.restore420(v,{vehicle600={damage420=p.dents}}) end end end elseif p.spawned then applyMask(k) end end
 if M.moving and clock>=M.moving then
  local ok,msg=W().move100()
  if ok then M.moving=nil;M.easy110(4);tell("Your car is in bay "..M.bayOf(me)) elseif every("moving",3,dt) then tell(msg or "Finish up so the cars can trade bays") end
 end
 if role=="guest" and every("tick",sync110 and 1 or .25,dt) then to(1,{t="tick",a=mono()}) end
 if every("pull",.3,dt) then pullIn(.3) end
 M.settle(dt)
 if M.asking and clock-M.asking>4 then M.asking=nil end
 if M.dirty and every("write",1.5,dt) then
  local p=projects[me]
  if p and p.data and W().write100(p.data) then M.dirty=nil end
 end
end
M.tick100=step
M.handlers,M.send=on,toAll
function M.onUpdate(dt)
 local ok,e=pcall(step,dt)
 if not ok then M.lastError=tostring(e);if every("log",2,dt+.01) then log("E","Shadetree","Multiplayer: "..tostring(e)) end end
end
function M.onPreRender(dt)
 if not live() then return end
 local ok,e=pcall(function() backToSeat110(dt);follow(dt);glide(dt);people(dt) end)
 if not ok then M.lastError=tostring(e) end
end
-- A copy is only ever placed, so there is nothing for the game to rescue.
function M.onInstabilityDetected(id,out)
 local _,p=byCar(id)
 if p and p.spawned and type(out)=="table" then out.instabilityHandled=true;p.masked=nil end
end
function M.onVehicleDestroyed(id)
 for _,p in pairs(projects) do if p.car==id and p.spawned then p.car=nil;p.spawned=nil end end
end
function M.onExtensionUnloaded() M.leave() end
function M.debug() return {role=role,me=me,players=players,projects=projects,rules=rules,error=M.lastError,heals=M.heals} end
return M
