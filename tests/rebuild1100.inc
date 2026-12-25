-- Scripted parts bench. IDs come from the job sheet, never automatic matching.
local B,T,D=shadetree_bay1000,shadetree_tools1000,shadetree_direct1000
local d=S.data
B.prepare(d)
r.parts,r.strokes,r.clicks,r.rejected,r.changes=0,0,0,0,0
local function check(name)
 assert(A.valid(d),name.." save invalid")
 checkpoint(name);d=S.data
end
local function control(cmd,delta)
 local ok,msg=B.act(S,cmd,delta or 1)
 assert(ok,cmd.." "..tostring(msg))
 r.changes=r.changes+1
end
local function fit(kind,id)
 if (kind=="service" and not id:find("%d")) then
  assert(B.fitting1100(S,kind,id))
 end
 local ok,msg=D.act(S,{kind=kind,id=id},nil,nil,0)
 assert(ok,kind.." "..id.." "..tostring(msg))
 r.parts=r.parts+1
end
local function set(tool,size,nm)
 if tool=="spark" or tool=="flat" then for n=1,#T.items do if T.current(d).tool==tool then break end;control("nextTool") end else control(tool) end
 for n=1,9 do
  if T.current(d).size==size then break end
  local was=T.current(d).torque
  control("size")
  assert(T.current(d).torque==was)
 end
 if nm then
  for n=1,#T.settings do
   if T.current(d).torque==nm then break end
   control("adjustTorque")
   assert(T.current(d).size==size)
  end
 end
 local c=T.current(d)
 assert(c.tool==tool and c.size==size and c.torque==nm,tool.." "..c.label)
end
local function level(kind,id)
 if kind=="wing" then return d.wing end
 if kind=="bolt" then return d.bolts[id] end
 if kind=="rail" then return d.rail[id] end
 if kind=="spark" then return A.plugSeat(d,tonumber(id:match("%d+"))) end
 if id:match("^front") then return shadetree_front1100.level(d,id) end
 local key,index=id:match("^(%a+)(%d+)$")
 local owner=kind=="surgery" and d.top or kind=="shortblock" and d.bottom or d.service
 if key=="bell" then return A.bell230(d.service,tonumber(index)) end
 if owner==d.service then key=({mount="mounts",bolt="bolts",rocker="torque"})[key] end
 return owner[key][tonumber(index)]
end
local function stroke(kind,id,reject)
 if wait then wait(.085) end
 local n=assert(level(kind,id),id)
 local simulate=probe and probe(S,kind,id,n)
 local prev=T.current(d).label
 local ok,msg
 if simulate then ok,msg=B.act(S,"scroll",1,function()end)
 else ok,msg=B.turn1100(S,{kind=kind,id=id,level=n,pos=S.mount},1) end
 local after=level(kind,id)
 assert(T.current(d).label==prev,"implicit tool change")
 if reject then
  assert(not ok and n==after,"allowed wrong tool or setting "..id)
  r.rejected=r.rejected+1
 else
  assert(ok,kind.." "..id.." "..tostring(msg))
  r.strokes=r.strokes+1
  if T.current(d).tool=="torque" and after==3 then r.clicks=r.clicks+1 end
 end
 return after
end
local function row(kind,prefix,count,size,nm,order)
 local function key(i) return prefix and prefix..(order and order[i] or i) or i end
 set("combo",size)
 for i=1,count do
  local id=key(i)
  assert(level(kind,id)==0,"not loose "..id)
  for j=1,(nm and 4 or 6) do
   assert(stroke(kind,id)==math.floor(j/2),"spanner "..id)
  end
 end
 if nm then
  stroke(kind,key(1),true)
  set("torque",size,nm)
  control("adjustTorque",1);stroke(kind,key(1),true);control("adjustTorque",-1)
  for i=1,count do assert(stroke(kind,key(i))==3) end
 end
end
local function many(kind,prefix,n)
 for i=1,n do fit(kind,prefix..i) end
end
assert(not d.bottom.crank and not d.bottom.pan and d.top.cam==0 and d.top.head[1]==0 and d.top.head[2]==0)
assert(d.service.stage=="stand" and not S.inspect105)
control("combo")
check("bare")
flip()
fit("shortblock","crank")
many("shortblock","main",5)
stroke("shortblock","mainBolt1",true)
control("hands");stroke("shortblock","mainBolt1",true)
row("shortblock","mainBolt",10,"5/8",90)
check("mains")
flip();many("shortblock","piston",8)
check("pistons")
flip();many("shortblock","rodCap",8)
row("shortblock","rodBolt",16,"1/2",45)
check("rods")
for _,k in ipairs({"rearSeal","flywheel","frontSeal","filter","pump","pickup","panSeal","pan"}) do fit("shortblock",k) end
row("shortblock","panBolt",8,"3/8")
check("pan")
flip()
fit("shortblock","oil")
assert(not shadetree_bottom.fault(d.bottom))
d.top.selected=1
for _,k in ipairs({"cam","crankgear","camgear","chain","seal","cover"}) do fit("surgery",k) end
assert(not D.act(S,{kind="surgery",id="balancer"},nil,nil,0))
check("cover")
row("service","frontTiming",8,"7/16")
fit("surgery","balancer")
fit("surgery","pump")
assert(not D.act(S,{kind="surgery",id="belt"},nil,nil,0))
row("service","frontPump",4,"9/16")
fit("surgery","belt")
check("timing")
d.top.selected=9
for bank=1,2 do
 fit("surgery","gasket"..bank);fit("surgery","head"..bank)
 local order={}
 for i,x in ipairs({4,5,3,6,2,7,1,8}) do order[i]=x+8*(bank-1) end
 set("torque","5/8",90)
 for _,x in ipairs(order) do
  local k="bolt"..x
  for n=1,3 do assert(stroke("surgery",k)==n) end
 end
 for i=8*bank-7,8*bank do fit("surgery","valve"..i);fit("surgery","spring"..i) end
 fit("surgery","exhaust"..bank)
end
check("heads")
for i=1,16 do
 fit("service","lifter"..i);fit("service","rod"..i);fit("service","rocker"..i)
end
row("service","rocker",16,"5/8")
check("rockers")
many("service","cover",2)
row("service","bolt",8,"3/8")
for _,k in ipairs({"auxstarter","auxpump","auxalt"}) do fit("service",k) end
row("service","frontAlt",2,"1/2")
fit("service","auxpulley");fit("service","auxfan")
for _,k in ipairs({"coil","dist","rotor","cap"}) do fit("spark",k) end
for i=1,8 do fit("spark","plug"..i);assert(d.spark.plugs[i] and A.plugSeat(d,i)==0) end
set("spark","5/8 spark")
for i=1,8 do
 for stop=1,3 do stroke("spark","plug"..i) end
 assert(A.plugSeat(d,i)==3)
end
many("spark","wire",8)
check("long")
local function seat(k)
 assert(d.loc[k]>0,"missing loose "..k)
 d.loc[k]=-1
 assert(A.fit(d,k))
 r.parts=r.parts+1
end
seat("newL");seat("newR");seat("iron")
row("rail",nil,8,"9/16")
seat("carb")
row("bolt",nil,4,"1/2")
assert(A.connect(d,"vacuum"));assert(A.connect(d,"throttle"))
seat("base");seat("filter");seat("lid")
assert(d.captive1000);d.loc.nut=0;d.floor.nut=nil;d.captive1000=nil
control("hands")
for i=1,3 do assert(stroke("wing","nut")==i) end
fit("shortblock","coolant")
assert(d.bottom.oil==5 and d.bottom.coolant==100)
check("built")
local run,why=shadetree_dyno.pull(d)
assert(run,why);r.hp=run.peakHP
install()
row("service","mount",2,"5/8")
assert(not B.fitting1100(S,"service","coolant"));set("flat","flat");fit("service","coolant")
set("flat","flat");fit("service","harness")
row("service","bell",6,"9/16")
assert(not B.fitting1100(S,"service","fuel"));set("combo","5/8")
if not d.links.pump then assert(A.connect(d,"pump")) end
assert(B.fitting1100(S,"service","fuel"));assert(A.connect(d,"fuel"))
check("installed")
local fault,_,reason=A.fault(d)
assert(fault==0,reason)
assert(r.clicks==42 and r.rejected>=6)
r.fault=fault


