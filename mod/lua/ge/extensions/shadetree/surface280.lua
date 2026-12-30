-- Cosmetic history, in running seconds. Condition always comes from the
-- underlying wear record. No wash, swap or inspect operation repairs a part.
local cond180=extensions and require("stgCond180") or dofile("mod/lua/common/stgCond180.lua")
local M={}
local kinds={"cam","head","crank","piston"}
local labels={cam="camshaft",head="cylinder head",crank="crankshaft",piston="piston",pan="oil pan"}
local slots={deck1=true,deck2=true,cam=true,crank=true,pan=true,head1=true,head2=true}
for i=1,8 do slots["piston"..i]=true end
local function validAge(n) return type(n)=="number" and n>=0 and n<=1800 end
function M.valid(d)
 local s=d.surface280
 if s==nil then return true end
 if type(s)~="table" or s.v~=1 or not validAge(s.time) or type(s.parts)~="table" then return false end
 for k,n in pairs(s.parts) do if not slots[k] or not validAge(n) then return false end end
 return true
end
local function state(d)
 if not d.surface280 then d.surface280={v=1,time=0,parts={}} end
 return d.surface280
end
local function age(d,key)
 local s=d.surface280
 return s and (s.parts[key] or s.time) or 0
end
-- A crown that burned lean ran too hot to leave carbon, wherever it lies now.
local function burned097(d,h)
 local burn=extensions and require("stgWear510")
 return burn and burn.pair(d,h):find("097",1,true) and true or false
end
local function washed(d,key)
 local s=d.surface280
 return s and s.parts[key] and s.parts[key]<120
end
function M.run(d,dt,rpm)
 if not d or not d.bottom or not d.service or d.service.stage~="vehicle" then return end
 local s=state(d)
 local step=dt*math.min(3,math.max(1,rpm/2300))
 local before=s.time
 s.time=math.min(1800,before+step)
 local change=math.floor(before/10)~=math.floor(s.time/10)
 for k,n in pairs(s.parts) do
  local now=math.min(1800,n+step)
  if math.floor(n/10)~=math.floor(now/10) then change=true end
  s.parts[k]=now
 end
 return change
end
function M.remove(d,k)
 if not slots[k] then return end
 local clean=washed(d,k)
 if d.surface280 then d.surface280.parts[k]=nil end
 return clean
end
function M.fit(d,k,h)
 if not slots[k] then return end
 if h.clean or (not h.refit and h.unused280) then state(d).parts[k]=0
 elseif d.surface280 then d.surface280.parts[k]=nil end
end
local function peak(list)
 local n=0
 for _,v in ipairs(list or {}) do n=math.max(n,v) end
 return n
end
-- Use the very same sparse FIFO, including the just-removed tail slot,
-- that health.afterPart will consume on refit.
function M.wear(d,h)
 local k=h.k or kinds[h.kind]
 if h.wear then
  local worst=0
  for _,r in ipairs(h.wear) do worst=math.max(worst,peak(r.v)) end
  return worst
 end
 if k=="pan" then
  local a=d.health and d.health.damage or {}
  local high=math.max(a[75] or 0,a[76] or 0)
  for i=25,32 do high=math.max(high,a[i] or 0) end
  return high
 end
 local id=h.id or h.sku
 local stock=(k=="head" or k=="cam") and d.top.stock or d.bottom.stock
 local idx=h.refit and stock[id] or 1
 local list=d.health and d.health.shelf[k..id]
 for _,r in ipairs(list or {}) do if r.at==idx then return peak(r.v) end end
 return 0
end
function M.carbon(d,i,w)
 local key="piston"..i
 if washed(d,key) then return 0 end
 -- A lean burn runs too hot to leave carbon.
 local burn=extensions and require("stgWear510")
 if burn and burn.clean097(d,i) then return 0 end
 return math.max(w,age(d,key)/18)
end
-- Keep cleaned, worn pieces identifiable when they pass through the inventory.
function M.shelf(d,h,mark)
 if not h or not h.kind or not d.health then return end
 local stock=(h.kind<=2 and d.top or d.bottom).stock
 local n=h.refit and stock[h.id] or 1
 for _,r in ipairs(d.health.shelf[kinds[h.kind]..h.id] or {}) do
  if r.at==n then
   if mark then r.washed=true end
   if r.washed then h.clean=true end
   return
  end
 end
end
local function held(S)
 if S.carry and kinds[S.carry.kind] then return kinds[S.carry.kind],S.carry end
 local o=S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 if o and o.minor and o.minor.id=="pan" then return "pan",{k="pan",clean=washed(S.data,"pan")} end
end
local function stained(d,i)
 local key="deck"..i
 if d.top.head[i]>0 or d.top.gasket[i] or washed(d,key) then return false end
 local a=d.health and d.health.damage or {}
 local high=a[77+i] or 0
 for j=i*4-3,i*4 do high=math.max(high,a[j] or 0,a[16+j] or 0) end
 return high>=20 or age(d,key)>=120
end
local function wipe(S,eye,f,apply)
 local d=S.data
 if not S.bare10 or S.hand or S.grip10 or S.carry or not S.mount or not d.service or d.service.stage~="stand" or d.service.index~=0 then return end
 local q=S.engineFrame180 or S.rot
 for i=1,2 do
  if stained(d,i) then
   local side=i==1 and -1 or 1
   local n=q*vec3(side*.707107,0,.707107)
   local v=S.mount+q*vec3(side*.1621,0,-.2169)-eye
   local dot=f:dot(n)
   if dot<-.22 then
    local t=v:dot(n)/dot
    if t>.04 and t<1.75 then
     local delta=f*t-v
     local y=delta:dot(q*vec3(0,1,0))
     local x=delta:dot(q*vec3(side*.707107,0,-.707107))
     -- Only the fire rings. Keep the bore centres free for installing pistons.
     local dy=((y-side*.013)% .137)-.0685
     local rr=x*x+dy*dy
     if math.abs(y)<.282 and rr>.048^2 and rr<.066^2 then
      if not apply then return "Deck   /   Bank "..i,"E   Wipe off gasket residue" end
      state(d).parts["deck"..i]=0;S.visualChange=true
      if shadetree_audio700 then shadetree_audio700.play("wash",.19) end
      return true,"Deck wiped   /   Bank "..i
     end
    end
   end
  end
 end
end
function M.wash(S,eye,f,apply)
 if not S.centre or not S.rot then return end
 local aim=S.centre+S.rot*(S.loft130 and vec3(-6.22,7.48,.95) or vec3(-7.8,-6,.95))
 local v=aim-eye
 local along=v:dot(f)
 if along<=0 or along>2.15 or (v-f*along):length()>.346 then return wipe(S,eye,f,apply) end
 local o=S.grip10 and S.data.bay1000 and S.data.bay1000.items[S.grip10]
 if o and o.cb065 then return shadetree_metering900.rebuild065.wash(S,o,apply,eye,f) end
 local k,h=held(S)
 if not k then
  if not S.hand and not S.grip10 and not S.carry then
   local hint="Bring a head, crank, cam, piston or oil pan"
   if apply then return false,hint end
   return "Parts washer",hint
  end
  return
 end
 local w=M.wear(S.data,h)
 local message=w>=52 and (k=="pan" and "Metal in oil / Check bearings" or "Scoring remains / Inspect wear") or "Surface clean"
 if not apply then return "Parts washer",h.clean and message or "E   Wash "..labels[k] end
 if h.clean then return false,message end
 if k=="pan" then state(S.data).parts.pan=0 else h.clean=true;M.shelf(S.data,h,true) end
 S.visualChange=true
 if shadetree_audio700 then shadetree_audio700.play("wash",.36) end
 return true,"Washed "..labels[k].."   /   "..message
end
function M.position(S,spawn,move)
 local d=S.data
 if not S.pose805 or not d or not d.top or not d.bottom then return end
 local used={}
 local a=d.health and d.health.damage or {}
 local function layer(key,mesh)
  local p=S.pose805[key]
  if not p or not S.objects[key] then return end
  local id="film280_"..key.."_"..mesh
  if not S.objects[id] then spawn(id,mesh,true) end
  if not S.objects[id] then return end
  move(id,vec3(p.x,p.y,p.z),{x=p.a,y=p.b,z=p.c,w=p.w})
  local scale=S.bottomScale and S.bottomScale[key]
  if scale and shadetree_shortblock and shadetree_shortblock.scale then
   shadetree_shortblock.scale(S,id,scale.x,scale.y,scale.z)
  end
  used[id]=true
 end
 local function show(key,k,w,clean,seconds,loose)
  if k=="piston" then
   if loose and not clean then
    if w>=28 or seconds>=504 then layer(key,"deposits1") end
    if w>=58 or seconds>=1044 then layer(key,"deposits2") end
   end
  elseif not clean and (w>=20 or seconds>=120) then
   layer(key,"patina"..k.."film")
   if k=="pan" and w>=52 then layer(key,"patinapanmetal") end
  end
  if k~="pan" and w>=52 then layer(key,"patina"..k.."score") end
 end
 local b,t=d.bottom,d.top
 local function installed(key,k,w,slot)
  slot=slot or k
  show(key,k,w,washed(d,slot),age(d,slot))
 end
 -- The film was made for a straight pan.
 local bentPan=(b.pan180 or 0)>=30
 if b.pan and not bentPan then installed("bt_pan","pan",M.wear(d,{k="pan"})) end
 if b.crank and S.crankModel then installed(S.crankModel,"crank",a[76] or 0) end
 if t.cam and t.cam>0 then installed("top_cam"..(t.cam==1 and "" or t.cam),"cam",a[73] or 0) end
 for i=1,8 do
  if b.piston[i] then installed("bt_piston"..i,"piston",a[8+i] or 0,"piston"..i) end
 end
 for i=1,2 do
  if stained(d,i) then layer("longblock","patinadeck"..i) end
  if t.head[i]>0 then
   local wear=0
   for j=i*4-3,i*4 do wear=math.max(wear,a[32+j] or 0,a[40+j] or 0) end
   installed("top_head"..i.."_"..t.head[i],"head",wear,"head"..i)
  end
 end
 local function loose(key,k,h)
  if labels[k] then show(key,k,M.wear(d,h),h.clean or k=="piston" and burned097(d,h),h.refit and age(d,k) or 0,true) end
 end
 if S.carry then
  local h=S.carry
  local model=h.kind==1 and ("camshaft"..(h.id==1 and "" or h.id)) or h.kind==2 and ("head"..((h.id-6)%3+1)) or h.kind==3 and "crankshaft" or "piston"
  loose("carry_"..model,kinds[h.kind],h)
 end
 if d.bay1000 then
  for id,o in pairs(d.bay1000.items) do
   if o.cargo then loose("part"..id,o.cargo.k,o.cargo)
   elseif o.minor and o.minor.id=="pan" and not bentPan then installed("part"..id,"pan",M.wear(d,{k="pan"})) end
  end
 end
 for id in pairs(S.layers280 or {}) do if not used[id] and S.objects[id] then move(id,S.centre-vec3(0,0,30),S.rot) end end
 S.layers280=used
end
return M
