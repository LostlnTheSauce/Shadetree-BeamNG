-- Each named project owns an independent pair of workshop files and three
-- complete checkpoint generations. Neither import nor selection mutates the
-- old garage pointer. No manifest is needed to rediscover a save.
local M={}
local selected,elapsed,timer
local max=32
local prefix="settings/shadetree_800_"
local function idOK(id)
 return id=="mp" or type(id)=="string" and id:match("^%d%d$") and tonumber(id)>0 and tonumber(id)<=max
end
function M.paths(id)
 if not idOK(id) then return end
 return prefix..id..".json",prefix..id.."_backup.json"
end
local function generation(id,k)
 return prefix..id.."_cp"..k..".json"
end
local function exists(p)
 return FS:fileExists(p)
end
local function read(p)
 if not exists(p) then return end
 local ok,d=pcall(jsonReadFile,p)
 if ok and type(d)=="table" then return d end
end
local function equal(a,b)
 if type(a)~=type(b) then return false end
 if type(a)=="number" then return math.abs(a-b)<1e-7 end
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local save180=extensions and require("stgSave180")
local function write(p,d)
 if save180 then local done=save180.write(p,d);if done~=nil then return done end end
 local ok,r=pcall(jsonWriteFile,p,d,true)
 return ok and r~=false and equal(read(p),d)
end
local function int(i,a,b)
 return type(i)=="number" and i%1==0 and i>=a and i<=b
end
local function label(s,default)
 if type(s)~="string" then return default end
 s=s:gsub("[%c<>]"," "):gsub("%s+"," "):match("^%s*(.-)%s*$")
 if #s>48 then s=s:sub(1,48):gsub("[\192-\255][\128-\191]*$","") end
 return s~="" and s or default
end
local function point(p)
 if type(p)~="table" then return end
 local v={walking=p.walking==true}
 if p.truck then v.truck=true end
 if p.trailer then v.trailer=true end
 if p.inTruck then v.inTruck=true end
 for _,k in ipairs({"x","y","z","dx","dy","px","py","pz"}) do
  local a=p[k]
  if type(a)=="number" and math.abs(a)<1e5 then v[k]=math.floor(a*1e5+.5)/1e5 end
 end
 if not (v.px and v.py and v.pz) then v.px,v.py,v.pz=nil,nil,nil end
 if v.x and v.y and v.z and v.dx and v.dy and v.dx^2+v.dy^2>.01 then return v end
end
-- A car kept in a friend's garage only comes out when that garage is open.
local function lodge(t)
 if type(t)~="table" or type(t.garage)~="string" or #t.garage>40 or not t.garage:match("^[%x%-]+$") then return end
 return {garage=t.garage,name=label(t.name,"Friend"),from=idOK(t.from) and t.from or nil,
  car=type(t.car)=="string" and #t.car<=40 and t.car:match("^[%x%-]+$") or nil}
end
local function thumbnail(t)
 if type(t)=="string" and t:match("^/screenshots/[%w_%-]+%.jpg$") then return t end
end
local function valid(d,i)
 return shadetree_scenarios.validStory(d,i)
end
-- JSON cannot hold NaN or infinity. A physics glitch on a loose part must
-- not write a file that never verifies over a good generation or backup.
local function finite(v,depth)
 if type(v)=="number" then return v==v and v>-math.huge and v<math.huge end
 if type(v)~="table" then return true end
 if depth>64 then return false end
 for k,x in pairs(v) do
  if not finite(k,depth+1) or not finite(x,depth+1) then return false end
 end
 return true
end
-- Settles a fresh read in place. Never pass a table the workshop holds.
local function settle(d)
 local C=shadetree_scenarios
 if type(d)=="table" and C.settle then C.settle(d) end
 return d
end
local function tab(t) return type(t)=="table" and t or {} end
-- Summary fields only. A surprising body must never break the menu or a checkpoint.
local function fill(a,d)
 local b=tab(d.business)
 local c=tab(b.career700)
 local m=tab(b.motor600)
 a.cash=type(b.cash)=="number" and b.cash or 0
 a.sandbox=a.story==6 or a.story==7 or b.economy==false
 a.vehicles=(c.truck and 0 or 1)+#tab(m.cars)
 for k in pairs(tab(tab(b.tow700).owned)) do if k~="tiltdeck" then a.vehicles=a.vehicles+1 end end
 a.project=label(d.projectName,"Barstow 353")
 a.stage=type(d.service)=="table" and type(d.service.stage)=="string" and d.service.stage or "vehicle"
 local K=shadetree_clock600
 local ok,t=pcall(K.label,d)
 a.time=ok and type(t)=="string" and t or ""
 local okm,n=pcall(K.minutes,d)
 a.day=math.max(1,math.floor((okm and type(n)=="number" and n or 0)/1440)-3)
 a.ok=true
 return a
end
local function headers(id)
 local t={}
 for k=1,3 do
  local g=read(generation(id,k))
  local a=g and g.meta
  if type(a)=="table" and a.id==id and int(a.story,1,10) and int(a.serial,1,1e12)
    and int(a.seconds,0,1e12) and int(a.updated,0,1e12) and (a.serial-1)%3+1==k and valid(g.body,a.story) then
   a.location=point(a.location)
   a.thumbnail=thumbnail(a.thumbnail)
   a.friend=lodge(a.friend)
   a.name=label(a.name,"Garage "..id)
   a.player=label(a.player,"Driver")
   t[#t+1]=g
  end
 end
 table.sort(t,function(a,b)return a.meta.serial>b.meta.serial end)
 return t
end
local function used(id)
 local f,b=M.paths(id)
 return exists(generation(id,1)) or exists(generation(id,2)) or exists(generation(id,3)) or exists(f) or exists(b)
end
-- Best verified state: the workshop file, then its backup, then the head
-- checkpoint. A backup holding an older generation predates the head (saves
-- written before checkpoints mirrored the backup), so the head wins.
local function choose(h,d,e)
 local s=h[1].meta.story
 if valid(d,s) then return d end
 if valid(e,s) then
  if equal(e,h[1].body) then return e end
  for i=2,#h do if equal(e,h[i].body) then return h[1].body end end
  return e
 end
 return h[1].body
end
local function resolve(id)
 if not idOK(id) then return end
 local h=headers(id)
 if not h[1] then return end
 local f,b=M.paths(id)
 local d=choose(h,settle(read(f)),settle(read(b)))
 return fill(h[1].meta,d),d
end
local function safe(id)
 local ok,a,d=pcall(resolve,id)
 if ok then return a,d end
end
function M.list()
 local rows={}
 for i=1,max do
  local id=string.format("%02d",i)
  if used(id) then
   local a=safe(id)
   rows[#rows+1]=a or {id=id,name="Unreadable garage "..id,ok=false,story=1,updated=0,seconds=0}
  end
 end
 table.sort(rows,function(a,b)
  if a.updated==b.updated then return a.id>b.id end
  return a.updated>b.updated
 end)
 return rows
end
function M.last()
 local last=read(prefix.."last.json")
 local head=last and safe(last.id)
 if head and not head.friend then return last.id end
 for _,a in ipairs(M.list()) do if a.ok and not a.friend then return a.id end end
end
-- Friends' cars are kept in the same file as the garage they live in, so a
-- crash or a roll back always moves every car together.
local lodgers
local function commit(a,d,g)
 local path=generation(a.id,(a.serial-1)%3+1)
 return write(path,{meta=fill(a,d),body=d,guests=g and next(g) and g or nil})
end
-- Named developer snapshots are separate from autosaves and the three rewind generations.
-- Restoring always creates a new verified slot. Never swap files under a running world.
local function snapPath(i) return "settings/shadetree_lab151_"..selected.id.."_"..i..".json" end
function M.snapshots151()
 local list={}
 if selected then
  for i=1,24 do
   local p=read(snapPath(i))
   if p and p.body and p.name then list[#list+1]={id=i,name=p.name,date=p.date} end
  end
 end
 return list
end
function M.snapshot151(name)
 if not selected or selected.friend or selected.id=="mp" then return false,"Solo garages only" end
 local d=read(M.paths(selected.id))
 if not valid(d,selected.story) or not finite(d,0) then return false,"Garage failed validation" end
 local first,last=1,23
 if name==false then first,last=24,24 end
 for i=first,last do
  if i==24 or not exists(snapPath(i)) then
   local p={body=d,story=selected.story,name=label(name,"Before developer edits"),date=os.date("%b %d  %H:%M:%S")}
   if not write(snapPath(i),p) then return false,"Snapshot verification failed" end
   return true,"Snapshot saved"
  end
 end
 return false,"23 snapshots used. Archive a snapshot file to free space."
end
function M.fork151(snapshot,name,data,story)
 if not selected or selected.friend or selected.id=="mp" then return false,"Solo garages only" end
 if snapshot then
  if not int(snapshot,1,24) then return false,"Select a snapshot" end
  local p=read(snapPath(snapshot))
  if not p or p.story~=selected.story then return false,"Snapshot unavailable" end
  data,story=p.body,p.story
 elseif not data then data,story=read(M.paths(selected.id)),selected.story end
 if not valid(data,story) or not finite(data,0) then return false,"Invalid build or garage" end
 for i=1,max do
  local id=string.format("%02d",i)
  if not used(id) then
   local a={id=id,name=label(name,"Lab "..id),player=selected.player,story=story,seconds=0,updated=os.time(),serial=1}
   if not commit(a,data) then return false,"Could not verify the new garage" end
   write(M.paths(id),data)
   return true,"Open "..a.name.." (#"..id..") in Load Garage. Current garage unchanged."
  end
 end
 return false,"All 32 garage slots are occupied"
end
function M.create(o)
 if type(o)~="table" or not int(o.story,1,10) then return nil,"Choose a story" end
 local id
 for i=1,max do
  local key=string.format("%02d",i)
  if not used(key) then id=key;break end
 end
 if not id then return nil,"All 32 garage spaces are taken" end
 local C=shadetree_scenarios
 local d
 if o.import then
  d=C.legacy(o.story)
  if not d then return nil,"No valid legacy save to copy" end
  -- Early original garages predate the ledger. Seed only the imported copy.
  if o.story==1 and not d.business then shadetree_business.ensure(d).economy=true end
 else
  d=C.build(o.story)
  if not d then return nil,"Could not prepare this story" end
  if shadetree_fuel210 and shadetree_fuel210.fresh then shadetree_fuel210.fresh(d) end
  if shadetree_learning210 then
   local level=tonumber(o.help) or 2
   if not int(level,1,3) then return nil,"Choose workshop help" end
   shadetree_learning210.set(d,level)
  end
  if o.cash~=nil and d.business.economy then
   if not int(o.cash,0,99999999) then return nil,"Enter whole dollars from 0 to 99,999,999" end
   d.business.cash=o.cash
  end
 end
 if not valid(d,o.story) then return nil,"Check the starting conditions" end
 local a={id=id,name=label(o.name,"Garage "..id),player=label(o.player,"Driver"),story=o.story,
  seconds=0,updated=os.time(),serial=1,imported=o.import==true,friend=lodge(o.friend)}
 local f=M.paths(id)
 if not commit(a,d) then return nil,"Could not verify the new garage" end
 -- The verified checkpoint already owns the garage. Activation rewrites a
 -- missing or partial workshop file from it.
 write(f,d)
 return id
end
function M.activate(id)
 if selected then return nil,"Leave the current garage first" end
 local a,d=safe(id)
 if not a then return nil,"Unable to load garage" end
 local f=M.paths(id)
 local raw=read(f)
 if not equal(raw,d) and not write(f,d) then
  -- Only a crane settle can fail with a good file in place. Put the
  -- hanging engine back rather than leave the workshop file torn.
  if not (valid(raw,a.story) and write(f,raw)) then return nil,"Failed to recover garage" end
 end
 selected,elapsed,timer=a,a.seconds,0
 local head=headers(id)[1]
 lodgers=head and type(head.guests)=="table" and head.guests or {}
 if id~="mp" and not a.friend then write(prefix.."last.json",{id=id}) end
 return selected
end
function M.current() return selected end
-- What the host holds for one friend's car, by the car's own number.
function M.kept(car) local g=lodgers and lodgers[car];return type(g)=="table" and g or nil end
function M.keep(car,row) if selected and lodgers and type(car)=="string" then lodgers[car]=row end end
-- Bring this player's copy level with the one the host saved.
function M.adopt(id,row)
 if selected or type(row)~="table" or type(row.body)~="table" then return false end
 local a,d=safe(id)
 local body=row.body
 if not a or not a.friend or not valid(body,a.story) then return false end
 -- A shared till is not this player's own money.
 if row.till and d.business and body.business then body.business.cash=d.business.cash end
 if equal(body,d) then return true end
 a.serial=a.serial+1;a.updated=os.time()
 if not commit(a,body) then return false end
 local f,b=M.paths(id);write(f,body);write(b,body)
 return true
end
function M.friend(id) local a=safe(id);return a and a.friend end
-- The car this player already keeps in that garage.
function M.lodged(garage)
 for _,a in ipairs(M.list()) do if a.ok and a.friend and a.friend.garage==garage then return a.id end end
end
-- First visit. A copy moves in, and the garage it came from stays as it is.
function M.moveIn(from,friend,player)
 local a,d=safe(from)
 friend=lodge(friend)
 if not a or not friend then return nil,"Pick the garage you are bringing" end
 if a.friend then return nil,"That car lives in "..a.friend.name.."'s garage" end
 local id
 for i=1,max do local key=string.format("%02d",i);if not used(key) then id=key;break end end
 if not id then return nil,"All 32 garage spaces are taken" end
 friend.from=from
 local n={id=id,name=label(friend.name.."'s garage","Friend's garage"),player=label(player,a.player),story=a.story,seconds=a.seconds,updated=os.time(),serial=1,friend=friend}
 if not commit(n,d) then return nil,"Could not verify the copy" end
 write((M.paths(id)),d)
 return id
end
-- A crew guest has no garage of their own open. This slot is a working copy
-- of the host's and is never listed.
function M.guest100(d,story,name,player)
 if selected or not valid(d,story) then return end
 for _,p in ipairs({generation("mp",1),generation("mp",2),generation("mp",3),(M.paths("mp"))}) do if exists(p) then FS:removeFile(p) end end
 local _,b=M.paths("mp");if exists(b) then FS:removeFile(b) end
 local a={id="mp",name=label(name,"Friend's garage"),player=label(player,"Friend"),story=story,seconds=0,updated=os.time(),serial=1}
 if not commit(a,d) then return end
 write((M.paths("mp")),d)
 return "mp"
end
function M.leave() selected,elapsed,timer,lodgers=nil,nil,nil,nil end
function M.tick(dt)
 if not selected or type(dt)~="number" or not (dt>0 and dt<3600) then return false end
 elapsed=elapsed+dt
 timer=timer+dt
 selected.seconds=math.floor(elapsed)
 if timer>=90 then timer=0;return true end
 return false
end
function M.checkpoint(location,image)
 if not selected then return false,"No active garage" end
 local f,b=M.paths(selected.id)
 local d=read(f)
 if not valid(d,selected.story) then return false,"Garage file failed validation" end
 if not finite(d,0) then return false,"Garage file holds an unreadable number" end
 -- A checkpoint never records the engine hanging from the crane.
 settle(d)
 local a={}
 for k,v in pairs(selected) do a[k]=v end
 a.serial=a.serial+1
 a.updated=os.time()
 if location==false then a.location=nil
 else a.location=point(location) or a.location end
 a.rolledFrom=nil
 a.thumbnail=thumbnail(image) or a.thumbnail
 if shadetree_crew100 and shadetree_crew100.lodge110 then shadetree_crew100.lodge110() end
 if not commit(a,d,lodgers) then return false,"Could not verify checkpoint" end
 -- Keep the backup no older than the head. Best effort: a partial backup
 -- fails validation and recovery falls through to the checkpoint.
 local same=save180 and save180.encode(d)
 if same then if save180.bytes(b)~=same then write(b,d) end
 elseif not equal(read(b),d) then write(b,d) end
 for k in pairs(selected) do if a[k]==nil then selected[k]=nil end end
 for k,v in pairs(a) do selected[k]=v end
 timer=0
 return true
end
function M.restore(id)
 if selected then return false,"Leave the current garage first" end
 if not idOK(id) then return false,"Invalid garage" end
 local h=headers(id)
 if not h[1] then return false,"No valid checkpoints" end
 local f,b=M.paths(id)
 local previous=read(b)
 -- Compare settled states so a crane interruption alone is never a rewind.
 local before=choose(h,settle(read(f)),settle(read(b)))
 local source,limit
 -- The head slot records a rewind in place, so it never consumes the
 -- oldest generation. Skip duplicate and superseded states on subsequent
 -- rewinds, including when a new checkpoint follows a rewind.
 for _,g in ipairs(h) do
  local a=g.meta
  if not limit or a.serial<limit then
   if not equal(g.body,before) then source=g;break end
   limit=int(a.rolledFrom,1,a.serial) and a.rolledFrom or a.serial
  end
 end
 if not source then return false,"No earlier distinct checkpoint" end
 local a={}
 for k,v in pairs(source.meta) do a[k]=v end
 a.rolledFrom=int(a.rolledFrom,1,a.serial) and a.rolledFrom or a.serial
 a.serial=h[1].meta.serial
 a.updated=os.time()
 if not write(b,source.body) or not write(f,source.body) or not commit(a,source.body,source.guests) then
  -- If any step failed, return to the state the garage would have loaded.
  -- A corrupt workshop file is replaced by that state, never the rewind.
  if not equal(read(f),before) then write(f,before) end
  if valid(previous,a.story) and not equal(read(b),previous) then write(b,previous) end
  local head=h[1]
  if not equal(read(generation(id,(head.meta.serial-1)%3+1)),head) then commit(head.meta,head.body,head.guests) end
  return false,"Could not verify restored project"
 end
 return true
end
return M
