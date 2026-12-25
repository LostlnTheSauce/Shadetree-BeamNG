"""Physical yard plug checks with the workshop ray, desktop and stand recorder."""
from pathlib import Path

exec(Path("tests/rebuild1100.py").read_text().split('vm.execute("""\nshadetree_spark')[0])
vm.execute('package.path="mod/lua/common/?.lua;"..package.path')
for name in "phase260 firstfire270 surface280 probe270 performance diagnosis instruments700 parts120 handling career500 stand1000 learning210 story800 desktop lab130 finder130 catalog900 delivery170 desk500 undercar running600 trackheat900 motor700 clock600 machine700".split():
    if vm.globals()["shadetree_"+name] is None:
        vm.globals()["shadetree_"+name]=vm.execute(Path("mod/lua/ge/extensions/shadetree",name+".lua").read_text(encoding="utf8"),name=name)
vm.globals().orderPlug510=vm.execute(Path("tests/plug510.lua").read_text(encoding="utf8"),name="plug510")
vm.execute("""
local C,K,A,T,B,D,N=shadetree_career500,shadetree_stand1000,shadetree_assembly,shadetree_tools1000,shadetree_bay1000,shadetree_direct1000,shadetree_diagnosis
scenetree={findObjectById=function() return {setScale=function()end} end}
gameplay_walk={isWalking=function()return true end}
shadetree_spark.sound=function()end
local seen,n={},0
for seed=1,1000 do
 local d=A.new()
 local b=shadetree_business.ensure(d)
 b.careerSlot,b.economy,b.cash=10,true,800
 d.meters806=100
 local function act(action)
  for i,r in ipairs(C.rows(d,5)) do
   if r.action==action then
    local ok,msg=C.buy(d,i,5)
    assert(ok,msg)
    return msg
   end
  end
  error("No row for "..action)
 end
 C.rows(d,5)
 b.career500.seed=seed
 local i=assert(tonumber(act("Read plugs"):match("Cylinder (%d+)")))
 if not seen[i] then
  seen[i]=true
  n=n+1
  act("Buy pallet")
  act("Buy pallet")
  act("Work on engine")
  d=reload_save(d)
  local x=assert(K.project(d))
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
   eye=id=="plug" and p+vec3(0,0,.5) or S.mount+S.rot*vec3(i>4 and .8 or -.8,.08+.16*((i-1)%4-2),.42)
   f=(p-eye):normalized()
   if not S.grip10 then
    local h=D.pick(S,eye,f)
    assert(h and h.kind=="spark" and h.id==id,id.." got "..(h and h.id or "none"))
   end
  end
  local function strike(id,delta)
   aim(id)
   local yes,why=B.act(S,delta and "scroll" or "use",delta or 0,function()end)
   assert(yes,id.." / "..tostring(why))
  end
  strike("wire"..i)
  assert(T.select(x,"spark"))
  for j=1,3 do strike("plug"..i,-1) end
  strike("plug"..i)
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
  assert(x.business.cash==469)
  strike("plug"..i)
  for j=1,3 do strike("plug"..i,1) end
  strike("wire"..i)
  assert(x.health.damage[56+i]==0 and (x.parts.stock.s6 or 0)==0)
  assert(K.commit(d,x))
  d=reload_save(d)
  x=assert(K.project(d))
  local p={d=x,tab=15,i=1,book=true}
  assert(desk.command(p,"use"))
  assert(p.run,p.message)
  for j=1,100 do if shadetree_business.step(p,.25)=="save" then break end end
  assert(not p.run and #x.business.runs==1)
  assert(C.guide290(x).objective:find("Return to car"))
  assert(K.commit(d,x))
  K.stop(d)
  d=reload_save(d)
  act("Sell privately")
  act("Sell privately")
  assert(A.valid(d) and #d.rack==0 and d.business.cash>800 and d.business.cash<=1179)
  print("Pallet   /   cylinder",i,"cash profit",d.business.cash-800)
 end
 if n==8 then break end
end
assert(n==8)
""")
print("PASS yard stand ray targeting, plug loupe, paid replacement, recorded sweep, reload and private sale across all 8 plugs")
