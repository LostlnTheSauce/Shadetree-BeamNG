local T,B,D=shadetree_tools1000,shadetree_bay1000,shadetree_direct1000
local d=S.data
B.prepare(d)
local z=vec3(0,0,1)
r.centers,r.edges,r.strokes,r.refused=0,0,0,0
local lastTarget
local function none(e,f)
 if liveAim then return liveAim(e,f) end
 -- Live camera aligned on the coolant jug also hits the broad slot behind it.
 if lastTarget=="maintenance.coolantJug" then
  assert(d.loc.sport>0)
  return "take","sport",S.bench
 end
end
local function control(k,n)
 local ok,msg=B.act(S,k,n or 1,none)
 assert(ok,msg)
 if k=="nextTool" then S.bare10=nil end
end
local function selectTool(k,size)
 if k=="combo" then control(k)
 else for _=1,#T.items do if T.current(d).tool==k then break end;control("nextTool") end end
 if size then for _=1,9 do if T.current(d).size==size then break end;control("size") end end
 assert(T.current(d).tool==k and (not size or T.current(d).size==size))
end
local function point(kind,id)
 lastTarget=kind.."."..id
 draw()
 local p=assert(S[kind.."Targets"][id],kind.." no target "..id)
 local side=(p-S.mount):dot(S.rot*vec3(1,0,0))>0 and 1 or -1
 -- A slack alternator bolt stands proud of the bracket, so the belt is worked from the nose.
 local front=id:find("auxfan") or id=="auxbelt230" or kind=="surgery" or id:match("^front") or id=="coolant" or id=="petcock" or id=="coolantFill"
 local eye=S.mount+S.rot*(front and vec3(side*.26,.98,.41) or vec3(.73*side,.19,.58))
 -- Approach from the open side of the cart, clear of the adjacent bench.
 if id=="coolantJug" then eye=p+S.rot*vec3(-.33,.8,.66) end
 if id=="pan" then eye=p+S.rot*vec3(-.34,.95,.48) end
 local function probe(hit)
  local h=D.pick(S,eye,(hit-eye):normalized())
  return h and h.kind==kind and h.id==id,h and (h.kind.."."..h.id) or "nil"
 end
 if not S.grip10 then
  local ok,msg=probe(p)
  assert(ok,id.." got "..msg)
  if id:match("^cover[12]$") then
   for _,off in ipairs({-.185,.185}) do
    local body,miss=probe(p+S.rot*vec3(0,off,0))
    assert(body,id.." body picked "..miss)
   end
  end
  r.centers=r.centers+1
  local u=(eye-p):cross(z):normalized()*.004
  for _,off in ipairs({u,-u,z*.004,z*-.004}) do
   local edge,other=probe(p+off)
   if not edge and recordEdge then recordEdge(id,other) else assert(edge,id.." 4mm miss "..other);r.edges=r.edges+1 end
  end
 end
 aim(eye,p)
end
local function use(cmd,delta,reject)
 local prev=T.current(d).label
 local ok,msg=B.act(S,cmd or "use",delta or 0,none)
 assert(prev==T.current(d).label)
 if reject then
  assert(ok==false and tostring(msg):find(reject),"wanted refusal "..reject..", got "..tostring(msg))
  r.refused=r.refused+1
 elseif ok~=true then
  local eye,f=core_camera.getPosition(),core_camera.getForward()
  local k,id=none(eye,f)
  local hit=D.pick(S,eye,f)
  error(tostring(lastTarget).." got "..tostring(ok).." "..tostring(msg).." via "..tostring(k).." "..tostring(id).." direct "..(hit and hit.id or "-"))
 end
 assert(A.valid(d),"invalid after "..tostring(msg))
 return msg
end
local function click(kind,id,reject)
 point(kind,id)
 return use(nil,nil,reject)
end
local function turn(id,dir)
 local from=dir==1 and 0 or 3
 for n=1,6 do
  point("service",id)
  use("scroll",dir)
  assert(D.level1100(S,"service",id)==from+math.floor(n/2)*dir,id)
  r.strokes=r.strokes+1
 end
end
local function place(slot)
 local id=assert(S.grip10)
 local p=S.centre+S.rot*vec3(-2.05,.2+slot*.85,0)
 aim(p+S.rot*vec3(.12,-.36,1.19),p)
 use()
 assert(not S.grip10 and d.bay1000.items[id])
 return id
end
local function take(id)
 local o=d.bay1000.items[id]
 local p=S.centre+S.rot*vec3(o.x,o.y,o.z+o.h/2)
 aim(p+S.rot*vec3(.12,-.36,1.19),p)
 use()
 assert(S.grip10==id)
end
assert(A.fault(d)==0)
for i=1,8 do
 local w,p="wire"..i,"plug"..i
 selectTool("spark")
 point("spark",p);use("scroll",-1,"Release wire")
 click("spark",w)
 assert(d.spark.wires[i]==0)
 draw();assert((S.sparkTargets[w]-S.sparkTargets[p]):length()<.16,"wire left the bank")
 selectTool("combo","5/8")
 point("spark",p);use("scroll",-1,"does not fit")
 assert(A.plugSeat(d,i)==3)
 -- 0.17.0: scroll the plug out with the socket, then lift it by hand.
 selectTool("spark")
 for n=2,0,-1 do point("spark",p);use("scroll",-1);assert(A.plugSeat(d,i)==n) end
 click("spark",p)
 assert(not d.spark.plugs[i] and S.grip10)
 local loose=place(1)
 if i==1 then checkpoint("plugOut") end
 click("spark",w,"Fit plug")
 take(loose)
 -- Hand-start works with any tool selected; seating takes the plug socket.
 selectTool("combo","5/8")
 click("spark",p)
 assert(not S.grip10 and d.spark.plugs[i] and A.plugSeat(d,i)==0)
 point("spark",p);use("scroll",1,"does not fit")
 selectTool("spark")
 for n=1,3 do point("spark",p);use("scroll",1);assert(A.plugSeat(d,i)==n) end
 click("spark",w)
 assert(d.spark.wires[i]==i and A.fault(d)==0)
end
checkpoint("ignition")
selectTool("combo","3/8")
local loose={}
for bank=1,2 do
 local k="cover"..bank
 for i=1,4 do
  if i==4 then
   click("service",k,"Loosen 1 remaining cover bolt")
   S.inspect105=true;click("service",k,"Loosen");S.inspect105=nil
  end
  turn("bolt"..((bank-1)*4+i),-1)
 end
 click("service",k)
 assert(not d.service.covers[bank])
 loose[bank]=place(bank)
 for i=1,8 do
  local id="rocker"..((bank-1)*8+i)
  point("service",id)
  assert(D.level1100(S,"service",id)==3)
 end
end
checkpoint("rockers")
for bank=1,2 do
 take(loose[bank])
 click("service","cover"..bank)
 assert(d.service.covers[bank])
 for i=1,4 do turn("bolt"..((bank-1)*4+i),1) end
end
assert(A.fault(d)==0)
checkpoint("covers")
click("maintenance","petcock","catch basin")
click("maintenance","pan")
click("maintenance","petcock")
assert(d.bottom.coolant==0 and d.bottom.petcockOpen)
click("maintenance","petcock")
assert(not d.bottom.petcockOpen)
click("surgery","belt","Lift off the alternator belt first")
click("service","auxbelt230","Slacken the pivot and adjuster")
selectTool("combo","1/2")
turn("frontAlt1",-1)
click("service","auxbelt230","Slacken the pivot and adjuster")
turn("frontAlt2",-1)
click("service","auxbelt230")
local outer=place(3)
assert(not shadetree_accessories.belted230(d))
-- 0.91 split the drives. The inner pump belt sits behind the fan (docs/Drive091.md).
click("surgery","belt","Unbolt and lift off the fan first")
click("service","auxfan","4 bolts")
selectTool("combo","7/16")
for i=1,4 do turn("fixauxfan"..i,-1) end
click("service","auxfan")
local fan=place(4)
click("surgery","belt")
local belt=place(1)
click("surgery","pump","Disconnect")
click("service","coolant","Check tool")
selectTool("flat")
click("service","coolant")
assert(not d.service.links.coolant)
selectTool("combo","9/16")
for i=1,4 do
 if i==4 then click("surgery","pump","1 bolt") end
 turn("frontPump"..i,-1)
end
click("surgery","pump")
local pump=place(2)
assert(not d.top.pump and A.fault(d)~=0)
checkpoint("pumpOut")
click("maintenance","coolantJug")
if liveAim then wait(.3);shot("jugTaken");wait(.6) end
click("maintenance","coolantFill","water pump")
use("drop")
take(pump)
click("surgery","pump")
assert(d.top.pump)
selectTool("flat")
click("service","coolant")
click("maintenance","coolantJug")
click("maintenance","coolantFill","Tighten water pump bolt")
use("drop")
click("service","coolant")
selectTool("combo","9/16")
for i=1,4 do turn("frontPump"..i,1) end
take(belt)
click("surgery","belt")
assert(d.top.belt)
take(fan)
click("service","auxfan")
selectTool("combo","7/16")
for i=1,4 do turn("fixauxfan"..i,1) end
take(outer)
click("service","auxbelt230")
assert(shadetree_accessories.belted230(d))
assert(A.fault(d)~=0,"slack alternator reads as finished")
selectTool("combo","1/2")
for i=1,2 do turn("frontAlt"..i,1) end
selectTool("flat")
click("service","coolant")
assert(d.service.links.coolant)
click("maintenance","coolantJug")
click("maintenance","coolantFill")
pour(3.5)
assert(d.bottom.coolant==100)
use("drop")
assert(A.fault(d)==0)
checkpoint("refilled")
