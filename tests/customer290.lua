-- A single fixed approach to the stand and tool tray. No target search.
return function(d,repeatOrder)
 local C,K,A,T,B,D,N=shadetree_career500,shadetree_stand1000,shadetree_assembly,shadetree_tools1000,shadetree_bay1000,shadetree_direct1000,shadetree_diagnosis
 local cash,serial,rack=d.business.cash,d.serial,#d.rack
 local v=assert(C.visit290(d),"Use the driven From Scratch project with the stand free")
 assert(v.stage=="offer" and v.quote>0 and C.rows(d,4)[1].action=="Accept job")
 local ok,msg,swap=C.buy(d,1,4)
 assert(ok and swap=="work290",msg)
 d=reload_save(d)
 assert(A.valid(d) and C.valid(d) and K.valid(d))
 assert(C.visit290(d).stage=="work" and C.rows(d,4)[1].action=="Work on engine")
 local x=assert(K.project(d))
 for app=4,6 do
  assert(#C.rows(x,app)==0 and not C.buy(x,1,app))
 end
 assert(#d.business.career500.jobs==1 and d.business.cash==cash)
 -- Replicate renderer transforms and the real action routing. Only the
 -- room and camera are mocked, using the BeamNG math fixture.
 local oldScene,oldWalk,oldSound,oldCamera=scenetree,gameplay_walk,shadetree_spark.sound,core_camera
 scenetree={findObjectById=function() return {setScale=function()end} end}
 gameplay_walk={isWalking=function()return true end}
 shadetree_spark.sound=function()end
 B.prepare(x)
 local S={data=x,primary1000=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,.7),loft130=true,
          rear1000=true,objects={},pos={},standStage="stand"}
 S.mount=S.rot*vec3(3.74,4.62,1.18)
 S.bench=S.rot*vec3(4.46,1.06,.90)
 local eye,f=vec3(0,0,0),vec3(0,1,0)
 core_camera={getPosition=function()return eye end,getForward=function()return f end}
 local function spawn(k) S.objects[k]=k end
 local function move(k,p,q) assert(S.objects[k] and p.x and q.w,k) end
 local function aim(id)
  assert(D.prepare(S))
  for _,mod in ipairs({shadetree_spark,shadetree_service,shadetree_surgery,shadetree_shortblock,shadetree_maintenance,N}) do
   mod.position(S,spawn,move,S.rot)
  end
  D.finish(S)
  local p=id=="plug" and S.diagnosisTargets.plug or assert(S.sparkTargets[id],id)
  eye=id=="plug" and p+vec3(0,0,.5) or S.mount+S.rot*(id:find("7") and vec3(.8,.08,.42) or vec3(-.8,.24,.42))
  f=(p-eye):normalized()
  if not S.grip10 then
   local h=D.pick(S,eye,f)
   assert(h and h.kind=="spark" and h.id==id,id.." got "..(h and h.id or "none"))
  end
 end
 local function strike(id,delta,expectFailure)
  aim(id)
  local yes,why=B.act(S,delta and "scroll" or "use",delta or 0,function()end)
  if expectFailure then assert(not yes,why) else assert(yes,id.." / "..tostring(why)) end
 end
 local initial=shadetree_story800.guide(x,S)
 assert(not initial.focus and not (initial.title..initial.objective..initial.tip):find("4"))
 assert(not v.complaint:find("4") and not v.detail:find("plug"))
 local mode=x.business.mode
 x.business.mode=2
 local hard=C.guide290(x,S)
 assert(not hard.focus and not (hard.objective..hard.tip):find("plug"))
 x.business.mode=1
 local I=shadetree_instruments700
 local live={stand062=true,id=x.serial,rpm=800,coolantTemp=160}
 local degrees={}
 for i=1,8 do
  degrees[i]=assert(I.port(x,i,live))
  assert(I.read(x,"infrared","tube"..i,live))
 end
 for i=1,8 do if i~=4 then assert(degrees[i]>degrees[4]+45) end end
 assert(A.sparkAction(x,"wire2",0))
 local other=C.guide290(x,S)
 assert(not other.focus and not other.objective:find("4"))
 assert(A.sparkAction(x,"wire2",0))
 strike("wire4")
 assert(C.guide290(x,S).objective==other.objective)
 assert(T.select(x,"combo","1/2"))
 strike("plug4",-1,true)
 assert(A.plugSeat(x,4)==3)
 assert(T.select(x,"spark"))
 for i=1,3 do strike("plug4",-1) end
 strike("plug4")
 assert(not x.spark.plugs[4] and S.grip10 and C.guide290(x,S).focus=="plugLoupe")
 local pointer=C.guide290(x,S)
 shadetree_finder130.point(S,pointer)
 assert(pointer.bearing:find("Plug loupe"))
 aim("plug")
 local title,text=B.hint(S,function()end)
 assert(title=="Plug loupe" and text:find("Black deposits") and text:find("Raw fuel smell"),text)
 strike("plug",nil,true)
 local old=S.grip10
 assert(x.health.damage[60]>55 and C.sponsor510(x))
 eye=S.rot*vec3(4.46,.22,1.5)
 f=vec3(0,0,-1)
 assert(B.act(S,"use",0,function()end))
 assert(not S.grip10 and C.guide290(x,S).objective:find("Parts store"))
 orderPlug510(S,old,true)
 assert(C.guide290(x,S).focus=="plug4")
 assert(A.valid(x) and K.commit(d,x))
 local stored=reload_save(d)
 assert(A.valid(stored) and stored.business.career500.jobs[1].sponsored510 and not C.sponsor510(stored))
 assert(C.rows(stored,4)[1].action=="Work on engine")
 local pickup=C.guide290(K.project(stored))
 assert(pickup.objective:find("Pick up") and pickup.looseKey==S.grip10)
 strike("plug4")
 assert(not S.grip10 and x.health.damage[60]==0 and A.plugSeat(x,4)==0)
 assert(K.commit(d,x))
 d=reload_save(d)
 assert(A.valid(d) and C.rows(d,4)[1].action=="Work on engine")
 assert(C.buy(d,1,4))
 x=K.project(d)
 S.data,S.primary1000=x,d
 assert(T.select(x,"spark"))
 strike("plug4",1)
 strike("plug4",1)
 assert(T.select(x,"torque","5/8 spark",20))
 strike("plug4",1)
 assert(K.commit(d,x))
 assert(C.rows(d,4)[1].action=="Work on engine")
 strike("wire4")
 assert(K.commit(d,x))
 x.business.mode=mode
 assert(C.visit290(d).stage=="ready")
 d=reload_save(d)
 local first=C.rows(d,4)[1]
 assert(first.action=="Deliver",first.action.." / "..first.tip)
 assert(C.buy(d,1,4))
 d=reload_save(d)
 assert(A.valid(d) and C.valid(d) and #d.rack==rack and d.serial==serial and d.service.stage=="vehicle")
 assert(not K.selected(d) and not C.visit290(d))
 assert(d.business.career500.done==1 and d.business.cash==cash+v.quote and d.business.rep500>0)
 assert(C.rows(d,4)[1].action~="Deliver" and d.business.cash==cash+v.quote)
 if repeatOrder then
  -- Reopen the original number 7 misfire as an independent caller.
  -- Rae's sponsored repair now reserves the plug complaint on fresh boards.
  local calls=d.business.career500
  calls.offers={}
  for n=1,1000 do
   local j=C.job(d,n,1,0,false)
   if j.who=="Pastor Gene" and j.fix[1]==63 and j.extra==0 then
    calls.offers[1]={n=n,t=os.time(),k=1,cap=0}
    break
   end
  end
  assert(calls.offers[1])
  local function row(action,name)
   for i,r in ipairs(C.rows(d,4)) do if r.action==action and r.name:find(name,1,true) then return i end end
   error(action.." / "..name.." missing")
  end
  local before=d.business.cash
  local yes,why,branch=C.buy(d,row("Accept job","Pastor Gene"),4)
  assert(yes and branch=="work290",why)
  x=assert(K.project(d))
  S.data,S.primary1000=x,d
  local jr=assert(C.bench290(x))
  local g=C.guide290(x,S)
  assert(not g.focus and not g.objective:find("7") and not g.objective:find("plug"))
  B.prepare(x)
  strike("wire7")
  assert(T.select(x,"spark"))
  for i=1,3 do strike("plug7",-1) end
  strike("plug7")
  aim("plug")
  local title,text=B.hint(S,function()end)
  assert(title=="Plug loupe" and text:find("Black deposits") and text:find("Raw fuel smell"),text)
  local item=S.grip10
  eye=S.rot*vec3(4.46,.22,1.5)
  f=vec3(0,0,-1)
  assert(B.act(S,"use",0,function()end))
  assert(not S.grip10 and x.bay1000.items[item].z>=.89)
  local desk=shadetree_desktop
  orderPlug510(S,item,false)
  assert(x.business.cash==before-6)
  strike("plug7")
  for i=1,3 do strike("plug7",1) end
  strike("wire7")
  assert(x.health.damage[63]==0 and (x.parts.stock.s6 or 0)==0)
  assert(K.commit(d,x))
  d=reload_save(d)
  assert(A.valid(d) and row("Deliver","Pastor Gene"))
  x=K.project(d)
  assert(C.guide290(x).objective:find("Laptop%s*/%s*Work%s*/%s*Deliver")) -- run an optional sweep anyway
  local p={d=x,tab=15,i=1,book=true}
  assert(desk.command(p,"use"))
  assert(p.run,p.message)
  for i=1,100 do if shadetree_business.step(p,.25)=="save" then break end end
  assert(not p.run and #x.business.runs==1)
  assert(C.guide290(x).objective:find("Laptop%s*/%s*Work%s*/%s*Deliver"))
  assert(K.commit(d,x))
  d=reload_save(d)
  assert(A.valid(d))
  assert(C.buy(d,row("Deliver","Pastor Gene"),4))
  assert(A.valid(d) and #d.rack==rack and d.serial==serial and not K.selected(d))
  assert(d.business.career500.done==2 and d.business.cash==before-6+jr.quote)
  print("PASS repeat customer / catalog delivery, optional stand sweep, return / cash",d.business.cash)
 end
 scenetree,gameplay_walk,shadetree_spark.sound,core_camera=oldScene,oldWalk,oldSound,oldCamera
 return d
end
