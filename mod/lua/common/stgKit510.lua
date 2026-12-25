-- Service kits stay in the player's hand until the carrier is exposed.
-- Rings belong to one piston even if it goes back into another bore.
-- The five main bearings are a matched set and stay with the block.
local K={}
local function head(d,id)
 local unit=d.bay1000.items[id]
 local t=unit and unit.cargo
 if t and t.k=="head" and t.n and t.sku<=8 and d.carry1000 then
  local rec=d.carry1000.items[t.uid]
  if rec and rec.k=="head" and rec.sku==t.sku and rec.n==t.n then return rec,t,unit end
 end
end
local function socket(rec,i,spring)
 local n=(rec.n-1)*8+i
 local k=spring and 3 or i%2==1 and 1 or 2
 return (spring and "s" or "v")..i,3*math.floor((i-1)/2)+k,
  spring and 5 or k+2,n,24+k*8+math.ceil(n/2)
end
local names={[3]="intake valve",[4]="exhaust valve",[5]="spring"}
-- The two faces have different spacing. Use the actual retainer and
-- chamber centres, mirroring bank A just like the installed casting.
local function seat(S,id,rec,eye,f)
 local pose=S.pose805 and S.pose805["part"..id]
 if not pose then return end
 local q=quat(pose.a,pose.b,pose.c,pose.w)
 local p=vec3(pose.x,pose.y,pose.z)
 local normal=q*vec3(0,0,1)
 local front=(eye-p):dot(normal)
 local spring=front>.155
 if not spring and front>=0 then return end
 if (spring and 1 or -1)*normal:dot(f)>-.13 then return end
 local best,score=nil,spring and .032 or .025
 for i=1,8 do
  local j=rec.n==1 and 9-i or i
  local pt
  if spring then pt=vec3(.028,(j-4.5)*.068,.153)
  else pt=vec3(.002,(math.ceil(j/2)-2.5)*.137+.013+(j%2==1 and -.0215 or .0215),.008) end
  local pos=p+q*pt
  local v=pos-eye
  local t=v:dot(f)
  local error=(v-f*t):length()
  if t>.02 and t<2.1 and error<score then
   local key,offset,sku,index,slot=socket(rec,i,spring)
   local open=rec.open510 or {}
   local label=names[sku].." "..index
   local blocked=not spring and not open["s"..i] and "Remove spring "..index.." on the other side"
    or spring and open["v"..i] and "Seat valve "..index.." on the other side"
   best={kind="kit",id="head",uid=rec.uid,part=id,pos=pos,slot=i,spring=spring,
     label=blocked or (open[key] and "Fit " or "Hold Alt I + E   Pull ")..label,blocked=blocked}
   score=error
  end
 end
 return best
end
function K.pullTarget(S,eye,f)
 if not S.data.carry1000 or not next(S.data.carry1000.items) or not S.data.bay1000 then return end
 local id=shadetree_bay1000.looseAt240(S,eye,f)
 local rec=head(S.data,id)
 if rec then return seat(S,id,rec,eye,f) end
end
function K.headTarget(S,o,eye,f)
 local h=K.pullTarget(S,eye,f)
 if not h or h.blocked then return end
 local rec=head(S.data,h.part)
 local key,_,sku,index=socket(rec,h.slot,h.spring)
 if sku~=o.repair510.sku or not (rec.open510 and rec.open510[key]) then return end
 h.label=names[sku].." "..index
 return h
end
local function headWear(rec)
 local key="head"..rec.sku
 rec.wear=rec.wear or {}
 for _,r in ipairs(rec.wear) do if r.key==key then return r end end
 local r={key=key,v={0,0,0,0,0,0,0,0,0,0,0,0}}
 rec.wear[#rec.wear+1]=r
 return r
end
local function changeHead(S,h,o)
 local d=S.data
 local rec,token,body=head(d,h.part)
 if not rec or rec.uid~=h.uid or h.slot<1 or h.slot>8 then return false,"Choose a loose head" end
 local i=h.slot
 local key,offset,sku,n,slot=socket(rec,i,h.spring)
 local open=rec.open510 or {}
 if not h.spring and not open["s"..i] then return false,"Pull spring "..n.." first" end
 if h.spring and open["v"..i] then return false,"Seat valve "..n.." first" end
 if o then
  if not open[key] or o.repair510.sku~=sku then return false,"Choose a matching empty seat" end
 elseif open[key] or S.grip10 or S.hand or S.carry then return false,"Use empty hands on a fitted part" end
 local health=d.health or shadetree_health.new(d)
 d.parts=d.parts or {next=1,stock={},used={},selected={},tags={}}
 local pair=d.parts.lift510 or {}
 local r=headWear(rec)
 local tags=r.tags or {}
 local serial=tags["p"..offset] or string.format("%d-O%02d",d.serial or 0,slot)
 local function spring(j)
  local old=pair["s"..j]
  if old then return old.tag,math.min(100,old.w+math.max(0,r.v[offset]-old.base)) end
  return serial..(j%2==1 and "A" or "B"),r.v[offset]
 end
 local label=names[sku].." "..n
 if o then
  local item=o.repair510
  if h.spring then
   local mate=n%2==1 and n+1 or n-1
   local tag,w=spring(mate)
   local worst=math.max(item.w,w)
   pair["s"..n]={tag=item.tag,w=item.w,base=worst}
   pair["s"..mate]={tag=tag,w=w,base=worst}
   d.parts.lift510=pair
   r.v[offset]=worst
  else
   tags["p"..offset]=item.tag
   r.tags=tags
   r.v[offset]=item.w
  end
  open[key]=nil
  d.bay1000.items[S.grip10]=nil
  S.grip10=nil
 else
  local B=shadetree_bay1000
  local part=B.item120(h.spring and "spring" or "valve",label)
  local w=r.v[offset]
  if h.spring then serial,w=spring(n) end
  part.repair510={sku=sku,w=w,tag=serial,index=n,slot=slot}
  part.x,part.y,part.z=body.x,body.y,body.z+body.h
  S.grip10=B.key170(d.bay1000)
  d.bay1000.items[S.grip10]=part
  open[key]=true
 end
 rec.open510=next(open) and open or nil
 token.open510,token.wear=rec.open510,rec.wear
 health.rev=health.rev%2147483646+1
 S.dirtyBench1000=true;S.visualChange=true;S.wake10=true
 return true,(o and "Fitted " or "Removed ")..label
end
function K.pull(S,h) return changeHead(S,h) end
local function loosePiston(d,id)
 local unit=d.bay1000.items[id]
 local token=unit and unit.cargo
 if token and token.k=="piston" and d.carry1000 then
  local rec=d.carry1000.items[token.uid]
  if rec and rec.k=="piston" and rec.sku==token.sku and rec.rod==token.rod then return rec,token,unit end
 end
end
local function exposed(d)
 local b=d.bottom
 if not b or d.service.stage~="stand" or b.crank or b.pan or b.panSeal or b.pump then return false end
 for i=1,5 do if b.main[i] then return false end end
 for i=1,8 do if b.piston[i] then return false end end
 return true
end
function K.target(S,o,eye,f)
 local d=S.data
 local sku=o.repair510.sku
 if sku==1 or sku==24 or sku==25 then
  local id=shadetree_bay1000.looseAt240(S,eye,f)
  local rec,_,unit=loosePiston(d,id)
  if not rec or id==S.grip10 then return end
  local p=S.pose805 and S.pose805["part"..id]
  local pos=p and vec3(p.x,p.y,p.z) or S.centre+S.rot*vec3(unit.x,unit.y,unit.z+unit.h-.025)
  if (eye-pos):length()>2.25 then return end
  if sku~=1 then
   return {kind="kit",id="beam",uid=rec.uid,part=id,pos=pos,label="connecting rod on this piston"}
  end
  return {kind="kit",id="ring",uid=rec.uid,part=id,pos=pos,label="Ring pack on this piston"}
 end
 if sku~=9 or not exposed(d) or not S.saddles510 then return end
 local best,score=nil,.079
 for i,point in ipairs(S.saddles510) do
  local v=point-eye
  local depth=v:dot(f)
  local err=(v-f*depth):length()
  if depth>.02 and depth<2.25 and err<score then
   best,score={kind="kit",id="mains",pos=point,label="Main bearings in all five saddles"},err
  end
 end
 return best
end
local function ring(rec,r)
 local key="piston"..rec.sku
 rec.wear=rec.wear or {}
 local row
 for _,v in ipairs(rec.wear) do if v.key==key then row=v;break end end
 if not row then
  row={key=key,v={0,0}}
  rec.wear[#rec.wear+1]=row
 end
 -- Leave skirt wear, rod bearings and their own serials untouched.
 row.v[1]=r.w
 row.tags=row.tags or {}
 row.tags.p1=r.tag
end
function K.fit(S,o,h)
 local d,r=S.data,o.repair510
 if not r or d.bay1000.items[S.grip10]~=o or not h then return false,"Pick up the kit first" end
 if h.id=="head" then return changeHead(S,h,o) end
 if (r.sku==24 or r.sku==25) and h.id=="beam" then
  local rec,token=loosePiston(d,h.part)
  if not rec or rec.uid~=h.uid then return false,"Set the piston down first" end
  if rec.rod~=r.sku-19 then return false,rec.rod==5 and "Match the 5.700 in factory rod" or "Match the 6.000 in H-beam" end
  local health=d.health or shadetree_health.new(d)
  local key="rod"..rec.rod
  local row
  rec.wear=rec.wear or {}
  for _,v in ipairs(rec.wear) do if v.key==key then row=v;break end end
  if not row then row={key=key,v={0,0}};rec.wear[#rec.wear+1]=row end
  row.tags=row.tags or {}
  -- The shell and crown stay with the assembly. Return the actual takeoff
  -- to the same hand, so it can be inspected, set down or refitted.
  local old=row.tags.p2 or ("Rod-"..tostring(d.serial).."-"..rec.uid)
  local oldw=row.v[2] or 0
  row.tags.p2,row.v[2]=r.tag,r.w
  token.wear=rec.wear
  r.tag,r.w,r.used,r.refund090=old,oldw,true,nil
  o.label=rec.rod==5 and "Factory connecting rod (5.700)" or "Long H-beam connecting rod (6.000)"
  health.rev=health.rev%2147483646+1
  S.dirtyBench1000=true;S.visualChange=true
  return true,"Rod swapped   /   Old rod in hand"
 end
 if r.sku==1 and h.id=="ring" then
  local rec,token=loosePiston(d,h.part)
  if not rec or rec.uid~=h.uid then return false,"Set the piston down before fitting rings" end
  -- The bay placement has a copy, the carry ledger owns the refit.
  ring(rec,r)
  if token~=rec then ring(token,r) end
 elseif r.sku==9 and h.id=="mains" and exposed(d) then
  local health=d.health or shadetree_health.new(d)
  health.damage[75]=r.w
  if r.how097 or health.how097 then health.how097=health.how097 or {};health.how097.s75=r.how097 end
  d.parts=d.parts or {next=1,stock={},used={},selected={},tags={}}
  d.parts.tags.p75=r.tag
 else return false,"Expose the matching part first" end
 local health=d.health or shadetree_health.new(d)
 health.rev=health.rev%2147483646+1
 d.bay1000.items[S.grip10]=nil
 S.grip10=nil;S.dirtyBench1000=true;S.visualChange=true
 return true,r.sku==1 and "Rings fitted   /   Refit this piston" or "Main bearings seated   /   Refit the crank"
end
return K
