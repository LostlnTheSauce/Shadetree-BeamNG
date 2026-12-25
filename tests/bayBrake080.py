"""Migrate 0.80 prepaid brake jobs with four native wheel harnesses and JSON reload."""
from pathlib import Path
test = Path("tests/service300.py").read_text()
exec(test[:test.index("vm.execute(fixture.split")])
for k in ['bounds1000','loose1000','bay1000','direct1000']:
 vm.globals()['shadetree_'+k]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{k}.lua').read_text(encoding='utf8'))
vm.execute(fixture.split('vm.execute("""')[1].split('-- Empty bay')[0]+"""
local T=shadetree_tools1000
local W=shadetree_bay1000
d.bay1000={items={},next=1,turned={},equipped={}}
local raised=false
S.bench=vec3(0,1,.86)
shadetree_chassis.jack350={valid=function() return true end,customerSupported=function(s,i) return raised==i end}
function shadetree_chassis.hubs(s)
 if s.id==S.bayCar then return {vec3(1.75,20.7,.42),vec3(3.25,20.7,.42),vec3(1.75,17.7,.42),vec3(3.25,17.7,.42)} end
 return {}
end
for i=1,4 do meshes[#meshes+1]={mesh="wheel_test"..i,pos=vec3(i%2==1 and .75 or -.75,i<=2 and -1.5 or 1.5,0)} end
local function load()
 b.service600=reload_save(b.service600)
 d.bay1000=reload_save(d.bay1000)
 assert(W.valid(d))
 tick()
end
local function work(k,n)
 local ok,msg=use(k,n)
 assert(ok,tostring(msg))
 load()
end
local function nut(k,n,dir)
 tick()
 local target=S.bayLugs080["nut"..n]
 local eye,f=look(target)
 local prior,u=shadetree_undercar.target,S.under
 shadetree_undercar.target=function() return "jack" end
 S.under={}
 local route,pick=shadetree_direct1000.focus240(S,eye,f,function() end)
 shadetree_undercar.target,S.under=prior,u
 assert(route=="panel" and pick==k and S.bayLug080==n,"wrong target "..tostring(route).." "..tostring(pick))
 S.coach={physical=true}
 local ok,msg=C.act(S,eye,f,dir)
 S.coach=nil
 load()
 return ok,msg
end
local function spin(k,dir)
 local order={1,3,5,2,4}
 for index,n in ipairs(order) do
  for pass=1,3 do
   local ok,msg=nut(k,n,dir)
   assert(ok,tostring(msg))
   assert(B.rows(d,1)[3].action~="Refund $72")
   if pass<3 or n~=4 then
    local digits=assert(S.job.lugs080)
    assert(tonumber(digits:sub(n,n))==(dir==1 and pass or 3-pass))
    if pass==3 then
     assert(not nut(k,n,dir),"finished nut changed next one")
     assert(S.job.lugs080==digits)
    end
   end
  end
 end
 assert(not S.job.lugs080)
end
for i,side in ipairs({"FL","FR","RL","RR"}) do
 local k="brake"..side
 b.cash=1000;b.service600=nil
 B.rows(d,1)
 local offer=b.service600.offers[1];offer.tpl=i<=2 and 1 or 8
 assert(B.buy(d,2,1))
 tick()
 local car=cars[S.bayCar]
 for j=1,4 do car.alpha["wheel_test"..j]=1 end
 raised=false
 -- Simulate the already purchased work order recorded by 0.80.
 work(k,0)
 local j=b.service600.job
 j.task,j.phase,j.brake080,j.spent=k,1,true,72
 b.cash=b.cash-j.spent
 load()
 assert(S.job.brake080 and S.job.op.id=="loosen")
 assert(B.rows(d,1)[3].action=="Refund $72")
 j=b.service600.job
 b.cash=2147483647
 assert(B.rows(d,1)[3].action~="Refund $72" and b.cash==2147483647 and j.task==k)
 b.cash=928
 local backup=reload_save(b.service600)
 j.paid=false;j.spent=0;b.economy=false
 assert(B.rows(d,1)[3].action=="Release order" and B.buy(d,3,1))
 assert(b.cash==928 and not j.task and b.service600.job==j)
 b.economy=true;b.service600=reload_save(backup)
 assert(B.buy(d,3,1))
 load()
 assert(b.cash==1000 and not S.job.task and S.job.physical090 and S.job.ticket==j.n)
 assert(b.service600.job.spent==0 and B.valid(d) and B.rows(d,1)[3].action~="Refund $72")
 -- Keep exercising the alternative of continuing an existing procedure.
 b.service600=backup;b.cash=928;load()
 assert(T.select(d,"combo","11/16"))
 assert(not nut(k,1,-1),"wrong socket")
 assert(not S.job.lugs080)
 assert(T.select(d,"combo","3/4"))
 spin(k,-1)
 assert(not use(k,0),"can't lift from floor")
 raised=i
 work(k,0)
 local id=S.grip10
 assert(id and d.bay1000.items[id].ticket080==S.job.ticket)
 assert(car.alpha["wheel_test"..i]==0)
 for j=1,4 do if j~=i then assert(car.alpha["wheel_test"..j]==1) end end
 S.grip10=nil
 while S.job.task and S.job.op.id~="wheelOn" do
  local op=S.job.op
  if op[4] then
   assert(T.select(d,"combo","7/16"))
   assert(not use(k,op[2]),"wrong size")
   assert(T.select(d,op[5] and "torque" or "combo",op[4],op[5]))
  end
  if op.id=="replace" then
   assert(not use(k,0))
   for key,v in pairs(d.bay1000.items) do if v.ticketPart080=="replacement" then S.grip10=key end end
   assert(S.grip10)
  end
  work(k,op[2])
  if op.id=="remove" then assert(d.bay1000.items[S.grip10].ticketPart080=="core");S.grip10=nil end
 end
 assert(not use(k,0),"no wheel")
 S.grip10=id
 local eye,f=look(S.coachTargets[k])
 local ok,msg=shadetree_undercar.automatic060.bay(S,eye,f,"use",0)
 assert(ok,tostring(msg));load()
 assert(not S.grip10 and not d.bay1000.items[id])
 assert(car.alpha["wheel_test"..i]==0)
 assert(T.select(d,"combo","11/16"))
 assert(not nut(k,3,1),"wrong size")
 assert(T.select(d,"combo","3/4"))
 spin(k,1)
 assert(car.alpha["wheel_test"..i]==1)
 assert(not S.job.task and b.service600.job.state[k].step==3 and b.cash==928)
end
print("PASS 120 independent lug turns plus reloads, four customer corners, wheel ownership, unloaded jack, front guides, rear star wheel, wrong size, refill, reload")
""")
