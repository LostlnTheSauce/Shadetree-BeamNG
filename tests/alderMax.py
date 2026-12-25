from pathlib import Path
import json,sys
import sweep121
exec(Path('tests/builds160.py').read_text().split('code=')[0])
g=vm.globals()
g.shadetree_machine700=vm.execute((d/'machine700.lua').read_text())
out=Path('../../outputs/AlderMax')
out.mkdir(exist_ok=True)
assert g.shadetree_dyno.vehicleBase(Path("tests/353m121.txt").read_text().strip())
vm.execute(sweep121.solver.replace('return y.sweep,{ci=', 'road=x; return y.sweep,{ci='))
vm.execute(src+"""
simulate(1,1,3,false,11,true)
local efi=road
simulate(1,1,3,false,6,false)
local four=road
local roots=blower()
function make(kit,cam,head,kind,drive,ratio,box,conv,tire,body)
 local core,err=assemble(kit,cam,head,"quad")
 assert(core,err)
 local x=reload_save((kind==0 or kind==2) and roots or kind==1 and four or efi)
 x.bottom=core.bottom;x.top=core.top
 x.aux=reload_save(kind<=2 and four.aux or efi.aux)
 shadetree_business.ensure(x).economy=false
 for i=3,(kind<=2 and 5 or 4) do assert(shadetree_accessories.action(x,i)) end
 x.aux.fitted.fan=2;x.aux.fitted.pulley=2
 if kind<=2 then x.aux.fitted.pump=2;x.systems=reload_save(roots.systems) end
 x.tune.fuel=3
 local F,Z=shadetree_performance,shadetree_turbo130
 local a=shadetree_coach600.ensure(x)
 if kind==0 or kind==2 then
  local b=x.performance.roots
  if kind==2 then b.owned.s2=true;b.size=2;b.staged=2 end
  b.owned.drive=true;b.owned.quick=true
  b.crank=drive>=3 and 2 or 1;b.upper=drive%2==0 and 2 or 1
  b.lower=b.crank;b.top=b.upper
 elseif kind==1 then
  local p=F.new()
  x.performance=p
  p.kit=true;p.lb=10;p.open=true;p.armed=true;p.jet=drive;p.fuel=drive;p.retard=F.shot[drive]*.04
  for _,k in ipairs(F.items) do p[k]=true end
  assert(F.use(x,"mode",0))
 else
  local s={on={},owned={},psi=drive}
  for _,r in ipairs(Z.items) do
   if not r[7] or r[7]==kind then s.on[r[1]]=true;s.owned[r[1]]=true end
  end
  x.catalog900.turbo=s
  assert(E.adjust(x,"setup"))
 end
 if body~=2 then
  for k in pairs(light) do a.panels[k]=0 end
  for _,k in ipairs({"bumper_F","bumper_R","quarterglass_L","quarterglass_R","taillight_L","taillight_R","glass_R","grille"}) do a.panels[k]=0 end
  if body==0 then a.panels.fender_L=0;a.panels.fender_R=0;a.panels.glass_F=0 end
 else a.panels.hood=0 end
 a.panels.seat_FL=2;a.owned.seat_FL2=true
 if spec then
  local t=x.top.head[1]
  if spec.off then
   x.performance.open=false;x.performance.armed=false
  end
  if spec.cool then
   local a=x.systems
   for _,k in ipairs({"radiator","thermostat","electricFan","fuelFilter"}) do a.paid[k]=true;a.fitted[k]=2;a.staged[k]=2 end
   a.revision=a.revision+4
  end
  if spec.race then
   local p=x.performance or F.new();x.performance=p
   for k,i in pairs({rod=3,spring=3,rocker=spec.rocker or 1,runner=spec.runner or 1,collector=3,gasket=spec.gasket or 1}) do
    if i>1 then p.owned[k..i]=true;p.stage[k]=i;p.fitted[k]=i end
   end
   local cat=x.catalog900 or C.new();x.catalog900=cat
   if spec.carb then cat.carb=spec.carb;cat.stageCarb=spec.carb;cat.owned["c"..spec.carb]=true end
   if spec.intake then cat.intake=spec.intake;cat.stageIntake=spec.intake;cat.owned["i"..spec.intake]=true end
   if spec.jet then x.tune.primary=spec.jet;x.tune.secondary=spec.jet+6 end
  end
  x.machine700={v=1,courier=false,seen={t,t},block={clean=true,inspect=true,test=true,hone=true,over=spec.over or 0,deck=0},
   visit={clean=false,inspect=false,test=false},heads={["t"..t]={mill=0,port=3,valve=true}},cranks={},log={}}
  assert(shadetree_machine700.valid(x))
  x.spark.timing=spec.timing or 10
  if x.performance and x.performance.roots then x.performance.roots.enrich=spec.enrich or 0 end
 end
 local c=shadetree_undercar.ensure(x)
 c.managed=true
 local auto=box>3
 local parts={gearbox=box,converter=auto and conv or 0,diff=3,shaft=3,ratio=ratio,clutch=auto and 0 or 4,pressure=auto and 0 or 2,bearing=auto and 0 or 1,flywheel=auto and 0 or 3,pipes=2,front=4,rear=tire}
 for k,i in pairs(parts) do
  if i>0 then c.owned[k..i]=true;c.staged[k]=i end
  if k~="front" and k~="rear" then c[k]=i end
 end
 if spec and spec.openHeaders then
  c.pipes=0
  a.strip160={sunvisors=true}
 end
 c.wheels={4,4,tire,tire}
 local psi=tire==4 and 16 or 26;c.psi={38,38,psi,psi}
 local r=shadetree_running600.ensure(x)
 r.track={own={traction=true},lock=false,barOff=false,launch=4500,preload=6,valve=0,rearBar=5}
 assert(P.reconcile(x),"reconcile")
 x=reload_save(x)
 for _,k in ipairs({"undercar","running600","performance","coach600","catalog900","motor700","bottom","assembly"}) do
  local m=_G["shadetree_"..k]
  if m.valid then assert(m.valid(k=="bottom" and x.bottom or x),"invalid "..k) end
 end
 assert(A.fault(x)==0,select(3,A.fault(x)))
 assert(not shadetree_undercar.fault(x),shadetree_undercar.fault(x))
 assert(not shadetree_coach600.fault(x),shadetree_coach600.fault(x))
 local q=shadetree_engineering.report(x)
 assert(not q.issue,q.issue)
 local y=assert(D.pull(x))
 return x,y.sweep,D.risk(x),y.calibration
end
""")
def car(kit,cam,head,kind,drive,ratio=355,box=5,conv=2,tire=4,body=0):
 return g.make(kit,cam,head,kind,drive,ratio,box,conv,tire,body)
if __name__=='__main__':
 for k in [(7,6,7,0,4),(7,6,7,88,14),(5,5,6,1,4),(8,5,6,76,14),(4,4,4,1,4)]:
  try:
   x,y,r,c=car(*k)
   print(k,y.peakHP,y.hpRPM,r,c.cr,c.ci)
  except Exception as e:print(str(e)[:160])
