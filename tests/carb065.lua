local A,C,K,B,T=shadetree_assembly,shadetree_career500,shadetree_stand1000,shadetree_bay1000,shadetree_tools1000
local L,V,R=shadetree_desk500,shadetree_delivery170,shadetree_metering900.rebuild065
for index,key in ipairs({"jetclog","pumptear","pvsplit","wetbowl"}) do
 local d=A.new()
 C.rows(d,4)
 local b=d.business
 b.economy,b.rep500,b.cash=true,42,500
 local c=b.career500
 c.seed=6245616
 local o=c.offers[1]
 o.n,o.cap,o.wear530,o.call060=9,1,true,{key=key,n=9,cust=1,voice=1}
 local function row(action)
  for i,r in ipairs(C.rows(d,4)) do
   if r.action==action then return i end
  end
 end
 assert(C.buy(d,row("Accept job"),4))
 local x=assert(K.project(d))
 local jr=C.bench290(x)
 assert(jr.fix[1]==116+index,jr.fix[1])
 assert(R.symptom(x)==({"starved","pump","valve","seep"})[index])
 local a=shadetree_tune.report(x)
 assert(not a.fault)
 if index==1 then assert(a.lambda>1.1) end
 if index==2 then assert(a.pump<.2) end
 if index==3 then assert(a.idleLambda<.8) end
 local q=quatFromEuler(0,0,.8)
 local S={data=x,primary1000=d,centre=vec3(0,0,0),rot=q,loft130=true,
  rear1000=true,objects={},pos={},standStage="stand",stack800=1,axis180=q}
 S.mount=q*vec3(3.74,4.62,1.18)
 S.bench=q*vec3(4.46,1.06,.90)
 local eye,f=vec3(0,0,0),vec3(0,1,0)
 core_camera={getPosition=function()return eye end,getForward=function()return f end}
 scenetree={findObjectById=function() return {setScale=function()end} end}
 gameplay_walk={isWalking=function()return true end}
 shadetree_spark.sound=function()end
 shadetree_systems.sound=function()end
 B.prepare(x)
 local function checkpoint(label)
  assert(not S.grip10 and A.valid(x),label)
  assert(K.commit(d,x))
  d=reload_save(d)
  assert(A.valid(d) and C.valid(d),label)
  x=assert(K.project(d))
  B.prepare(x)
  S.data,S.primary1000=x,d
 end
 local tray={}
 local function lift(id)
  assert(A.lift(x,id))
  for i=1,15 do
   local free=true
   for _,v in pairs(x.loc) do if v==i then free=false end end
   if free then tray[id]=i;x.loc[id]=i;return end
  end
  error("No bench slot")
 end
 local function fit(id)
  x.loc[id]=-1
  assert(A.fit(x,id))
 end
 for i=1,3 do assert(A.turn(x,0,-1)) end
 for _,id in ipairs({"nut","lid","filter","base"}) do lift(id) end
 local carb=A.installed(x)
 S.pos[carb]=S.mount
 local points={}
 local function paint()
  R.render(S,carb,q,function(k,m) S.objects[k]=m end,function(k,p,r) points[k]=p end,vec3(0,0,-40))
 end
 local function aim(z)
  eye=S.mount+q*vec3(.22,.81,.36)
  f=(z-eye):normalized()
 end
 local function use(delta)
  return B.act(S,delta and "scroll" or "use",delta or 0,function()end)
 end
 local function bolts(delta)
  for i=1,4 do
   for j=1,6 do
    paint()
    aim(points["cbService1bolt"..i.."cb065Screw"])
    local t=assert(R.target(S,eye,f))
    assert(t.kind=="bolt" and t.j==i,t.kind)
    if i==1 and j==1 then
     assert(T.select(x,"combo","1/2"))
     assert(use(delta)==false)
     assert(T.select(x,"combo","3/8"))
    end
    if i==4 and j==1 and delta==-1 then
     aim(S.mount+q*vec3(0,.115,.05))
     local ok,msg=use()
     assert(not ok and msg:match("1"),msg)
     aim(points["cbService1bolt"..i.."cb065Screw"])
    end
    assert(use(delta))
   end
  end
 end
 bolts(-1)
 aim(S.mount+q*vec3(0,.115,.05));assert(use())
 local bowl=assert(S.grip10)
 local v=x.bay1000.items[bowl]
 assert(v.cb065.kind=="bowl")
 assert(shadetree_parts.repair510.owner090(x,v)==x.serial)
 local function setdown(v,xx)
  eye=q*vec3(xx,.1,1.38);f=vec3(0,0,-1)
  assert(use())
  assert(not S.grip10)
  v.sleep=true
 end
 setdown(v,.5)
 checkpoint("Loose bowl")
 v=x.bay1000.items[bowl]
 assert(v.cb065 and R.fault(x))
 local function hand(v)
  for id,t in pairs(x.bay1000.items) do if t==v then S.grip10=id;return end end
  error("missing loose part")
 end
 local k=({"jets","pump","valve","seal"})[index]
 local function point()
  paint()
  if k=="pump" then
   local z=q*vec3(v.x-.029,v.y-.036,v.z+.04)
   eye=z+vec3(0,0,.8);f=vec3(0,0,-1)
  else
   local a=({jets={x.serial%2==0 and .022 or -.022,.072,.037},valve={0,.074,.056},seal={-.060,.066,.05}})[k]
   aim(S.mount+q*vec3(unpack(a)))
  end
 end
 point()
 if index==2 then assert(not use(-1) and not S.grip10) end
 if index==1 then
  local start=shadetree_tune.report(x).lambda
  assert(use(1)==false)
  assert(not use())
  assert(T.select(x,"flat"))
  aim(S.mount+q*vec3(0,.066,.032))
  assert(use(1))
  assert(shadetree_tune.report(x).lambda<start and R.symptom(x)=="starved")
  assert(use(-1))
  point();assert(use(-1));assert(not use());assert(use(-1))
 end
 assert(R.target(S,eye,f).kind==k)
 if index==3 then
  assert(not use() and not use(-1))
  assert(T.select(x,"combo","1"))
  for step=1,6 do point(); assert(use(-1)) end
 end
 assert(use())
 local old=x.bay1000.items[assert(S.grip10)]
 assert(old.cb065.w>43)
 assert(shadetree_parts.repair510.owner090(x,old)==x.serial)
 if index==1 then
  assert(old.cb065.single)
  local function washer(air)
   eye=q*vec3(-6.18,air and 7.281 or 7.58,1.62);f=vec3(0,0,-1)
   return use()
  end
  assert(not washer(true) and old.cb065.w>28)
  assert(washer(false) and old.cb065.w>28)
  assert(not washer(false))
  assert(washer(true) and old.cb065.w==0)
  point();assert(use())
  assert(use(1));assert(use(1));assert(not use(1))
  assert(v.cb065.w>28 and not R.symptom(x))
  assert(T.select(x,"combo","3/8"))
  local function aimLoose(kind)
   local pt=q*vec3(v.x+(kind=="float" and 0 or -.029),v.y+.006-(kind=="float" and 0 or .042),v.z+.04)
   eye=pt+vec3(0,0,.8);f=vec3(0,0,-1)
  end
  hand(v);assert(not washer(false));S.grip10=nil
  local loose={}
  for j,k in ipairs({"float","pump"}) do
   aimLoose(k);assert(use());loose[k]=assert(S.grip10)
   local pic=x.bay1000.items[S.grip10];assert(pic.cb065.kind==k);setdown(pic,j+.5)
  end
  hand(v);assert(washer(false));S.grip10=nil
  checkpoint("Half-clean bowl")
  v=x.bay1000.items[bowl]
  assert(v.cb065.rinsed and v.cb065.w>28)
  hand(v);assert(washer(true));assert(v.cb065.w==0); S.grip10=nil
  for _,k in ipairs({"float","pump"}) do
   S.grip10=loose[k]
   aimLoose(k);assert(use() and v.cb065[k])
  end
 else
  setdown(old,1.1)
  local name=R.rows()[({6,3,4,2})[index]].name
  for _,r in ipairs(L.market(x)) do if r.name==name then assert(L.order(x,r)) end end
  checkpoint("Delivery")
  v=x.bay1000.items[bowl]
  assert(shadetree_clock600.skip(x,V.minutes/60))
  assert(V.update(S))
  local order=assert(x.delivery170.orders[1])
  assert(V.act(S,order.box,"scroll",-1));assert(V.act(S,order.box,"use",0))
  point();assert(use())
  if index==3 then
   assert(T.select(x,"combo","1"))
   for step=1,6 do point();assert(use(1)) end
   assert(T.select(x,"combo","3/8"))
  end
 end
 assert(not S.grip10)
 hand(v);aim(S.mount+q*vec3(0,.081,.05));assert(use());assert(not S.grip10)
 assert(R.fault(x))
 bolts(1)
 assert(not R.fault(x) and not R.symptom(x))
 for _,id in ipairs({"base","filter","lid"}) do fit(id) end
 x.loc.nut=0;x.floor.nut=nil;x.captive1000=nil
 for i=1,3 do assert(A.turn(x,0,1)) end
 checkpoint("Reassembled")
 assert(C.buy(d,assert(row("Deliver")),4))
 assert(A.valid(d) and #d.rack==0)
 for _,loose in pairs(d.bay1000.items) do assert(not (loose.cb065 and loose.cb065.owner090)) end
 print("PASS",key,d.business.cash)
end
do
 local d=A.new()
 shadetree_business.ensure(d)
 d.business.cash=500;d.business.economy=true
 B.prepare(d)
 assert(R.buy(d,1))
 assert(d.business.cash==462)
 local box=d.delivery170.orders[1]
 assert(#box.pieces==5 and A.valid(reload_save(d)))
 local tags={}
 for _,p in ipairs(box.pieces) do
  local r=p.item.cb065
  assert(r and not tags[r.tag])
  tags[r.tag]=true
 end
 -- About 55 km of driving, reachable in an evening or two.
 R.age(d,55000)
 assert(R.symptom(d)=="pump")
 assert(R.symptom(reload_save(d))=="pump")
 print("PASS kit order, five unique parts, shared wear and save")
end
-- Compare hardware centres on the short in-car stack and both end bowls.
do
 for _,k in ipairs({"carb","sport","quad"}) do
  for _,scale in ipairs({.62,1}) do
   local d=A.new()
   local rot=quatFromEuler(.03,.11,-.39)
   d.loc.carb,d.loc.sport,d.loc.quad=-2,-2,-2;d.loc[k]=0
   for _,a in ipairs({"nut","lid","filter","base"}) do d.loc[a]=-2 end
   B.bag120(d)
   local zero=vec3(2,1,1)
   local S={data=d,rear1000=true,axis180=rot,rot=rot,objects={},pos={[k]=zero},stack800=scale,centre=vec3(0,0,0)}
   local points={}
   R.render(S,k,rot,function(a,m) S.objects[a]=m end,function(a,p) points[a]=p end,vec3(0,0,-40))
   for i=1,k=="quad" and 2 or 1 do
    local sign=i==1 and 1 or -1
    local eye=zero+rot*vec3(.082,sign*.64,.34)
    for j=1,4 do
     local p=assert(points["cbService"..i.."bolt"..j.."cb065Screw"])
     local out=(p-zero):dot(rot*vec3(0,sign,0))
     assert(out>(k=="quad" and .125 or .115),"bolt inside bowl")
     assert(math.abs((p-zero):dot(rot*vec3(0,0,1))-(j<=2 and .070 or .030)*scale)<1e-5,"bolt upside down")
     local t=assert(R.target(S,eye,(p-eye):normalized()))
     assert(t.kind=="bolt" and t.i==i and t.j==j)
    end
   end
  end
 end
 print("PASS both sides, three castings, full and in-car heights")
end

-- Legacy pairs in the inventory are kept together once, then split into
-- individual wells on refit. A loose jet must persist through reloading.
do
 local d=A.new()
 B.prepare(d)
 local k=A.installed(d)
 R.seed(d,117,75)
 local h=d.carb065[k]
 h.jets1,h.mate1,h.bowl1=false,nil,false
 assert(R.valid(d))
 local old=B.item120("cb065Blocked","Main jet pair")
 old.cb065={tag="CB32-1",kind="jets",w=75}
 local S={data=d,grip10="p77"}
 d.bay1000.items.p77=old
 assert(R.validItem(old))
 assert(R.use(S,{kind="jets",i=1,j=1},0,old))
 assert(h.jets1==75 and h.mate1==0 and not S.grip10)
 assert(h.thread11==0 and h.thread12==0)
 assert(T.select(d,"flat"))
 assert(R.use(S,{kind="jets",i=1,j=1},1))
 d=reload_save(d);S.data=d;h=d.carb065[k]
 assert(R.valid(d) and h.thread11==1 and h.thread12==0)
 assert(not R.use(S,{kind="jets",i=1,j=1},0))
 assert(R.use(S,{kind="jets",i=1,j=2},0))
 assert(h.jets1==75 and h.mate1==false)
 local v=d.bay1000.items[S.grip10]
 assert(v.cb065.single and v.cb065.w==0)
 assert(R.use(S,{kind="jets",i=1,j=2},0,v));assert(h.mate1==0)
 h.thread12=3;assert(not R.valid(d))
 print("PASS 0.70 loose pairs, independent threads and interrupted refit")
end
do
 local d=A.new();B.prepare(d);shadetree_business.ensure(d)
 d.business.economy=true;d.business.cash=80
 assert(R.buy(d,6))
 local parts=d.delivery170.orders[1].pieces
 assert(d.business.cash==72 and #parts==2)
 assert(parts[1].item.cb065.single and parts[2].item.cb065.single)
 assert(parts[1].item.cb065.tag~=parts[2].item.cb065.tag)
 assert(A.valid(reload_save(d)))
 d.loc.carb,d.loc.sport,d.loc.quad=-2,-2,0
 R.seed(d,117,0)
 local h=d.carb065.quad
 h.mate2=85
 assert(R.flow(d,1)==1 and R.flow(d,2)==.75)
 h.jets2=85;assert(R.flow(d,2)==.5)
 h.jets2,h.mate2=0,false
 assert(R.fault(d):find("jet missing"))
 h.mate2=0;h.thread22=1
 assert(R.fault(d):find("jet loose"))
 print("PASS two individually recoverable freight jets, rear circuit and missing mate")
end

do
 local d=A.new()
 local stock=shadetree_tune.report(d)
 for n=117,120 do R.seed(d,n,80) end
 local faults=R.symptoms(d)
 assert(faults.starved and faults.seep and faults.pump and faults.valve)
 local all=shadetree_tune.report(d)
 assert(all.lambda>stock.lambda and all.idleLambda<stock.idleLambda and all.pump<stock.pump)
 R.seed(d,117,0)
 local partial=shadetree_tune.report(d)
 assert(partial.lambda<all.lambda and partial.lambda>stock.lambda)
 assert(all.idleLambda==partial.idleLambda and all.pump==partial.pump)
 R.seed(d,118,0);R.seed(d,119,0);R.seed(d,120,0)
 local fixed=shadetree_tune.report(d)
 assert(fixed.lambda==stock.lambda and fixed.idleLambda==stock.idleLambda and fixed.pump==stock.pump)
 print("PASS partial repair leaves independent power valve, pump and seam symptoms")
end

-- The wet gasket can be seen before the player takes the filter off.
do
 local d=A.new()
 local k=A.installed(d)
 local q=quatFromEuler(0,0,0)
 local S={data=d,rear1000=true,axis180=q,rot=q,objects={},pos={[k]=vec3(1,1,1)},stack800=1}
 local function check()
  R.render(S,k,q,function(a,m) S.objects[a]=m end,function()end,vec3(0,0,-40))
  return S.cbDraw065.cbService1seepcb065Seep
 end
 assert(A.top(d)>1 and not check())
 R.seed(d,120,78)
 assert(check())
 R.seed(d,120,0)
 assert(not check())
 print("PASS visible seam before disassembly, removed after repair")
end
