-- Learning the Ropes. The play state decides what to suggest. No purchases,
-- applications, controls or race entries depend on finishing a lesson.
local M={}
local fmt=string.format
local levels={"Apprentice","Shadetree","Experienced"}
local grades={"Regular 87","Premium 93","Race 100","E85"}
local function tab(x) return type(x)=="table" and x or {} end
local function number(x) return type(x)=="number" and x==x and x or 0 end
local function int(x,n) return type(x)=="number" and x>=1 and x<=n and x%1==0 end
local function ledger(d) return tab(d.business) end
local function state(d) return tab(ledger(d).learning210) end
local function edit(d)
 local b=d.business or (shadetree_business and shadetree_business.ensure(d))
 if not b then return end
 b.learning210=b.learning210 or {}
 return b.learning210
end
function M.level(d)
 local b=ledger(d)
 return int(b.mode,3) and b.mode or b.careerSlot==10 and 1 or 2
end
function M.set(d,i)
 if not int(i,3) then return false,"Choose a help level" end
 if not edit(d) then return false,"Open a project" end
 d.business.mode=i
 return true,levels[i]
end
local flags={knock=true,heat=true,duty=true,lean=true}
function M.valid(d)
 local l=ledger(d).learning210
 if l==nil then return true end
 if type(l)~="table" then return false end
 for k,v in pairs(l) do
  if k=="fired" then
   if not int(v,1e12) then return false end
  elseif k=="read" then
   if type(v)~="table" then return false end
   for id,x in pairs(v) do
    if type(id)~="string" or not id:match("^m%d%d?$") or x~=true then return false end
   end
  elseif not flags[k] or v~=true then return false end
 end
 return true
end

-- Hold off on advice until a condition lasts across several live packets.
-- Keep sub-second counters out of the save and discard them on engine swaps.
local active,serial,timers
function M.observe(d,r,dt)
 if not d.business or not int(d.serial,1e12) or type(r)~="table" then return false end
 if active~=d or serial~=d.serial then active,serial,timers=d,d.serial,{} end
 local rpm=number(r.rpm)
 if rpm<500 or tab(d.service).stage~="vehicle" then timers={};return false end
 dt=math.min(.25,math.max(0,number(dt)))
 local l=state(d)
 local changed=false
 local function sustain(k,on,time,value)
  value=value or true
  if l[k]==value then return end
  timers[k]=on and (timers[k] or 0)+dt or 0
  if timers[k]>=time then
   l=edit(d)
   l[k]=value
   changed=true
  end
 end
 local kit,ecu=tab(r.kit),tab(r.efi130)
 sustain("fired",true,1,serial)
 sustain("heat",number(r.coolantTemp)>=230,1.5)
 sustain("knock",rpm>=2500 and number(kit.knock)>.25,.5)
 sustain("duty",rpm>=3000 and number(ecu.duty)>=94,.75)
 -- Avoid diagnosing fuel cut on a closed throttle as starvation.
 sustain("lean",rpm>=3000 and number(ecu.duty)>=70 and number(ecu.target)>0 and
   number((number(kit.hp)>0 and kit.lambda) or ecu.lambda or kit.lambda)>ecu.target+.08,.75)
 return changed
end
function M.onClientEndMission() active,serial,timers=nil,nil,nil end

-- Read-only snapshot. A red light and an aborted pass never set a time target.
local function context(d)
 local c={}
 local b,s,p=ledger(d),state(d),tab(d.performance)
 local runs=tab(tab(b.racing500).runs)
 c.slot=b.careerSlot
 if shadetree_friday220 then
  c.friday=shadetree_friday220.card(d)
  c.review=shadetree_friday220.review(d)
  if c.friday then c.best=c.friday.best end
 end
 c.efi=tab(d.catalog900).carb==11 and tab(d.loc).quad==0
 c.turbo=shadetree_turbo130 and shadetree_turbo130.size(d)>0
 c.power=c.turbo or number(tab(p.roots).size)>0 or p.plate
 c.quad=tab(d.loc).quad==0
 c.fired=s.fired~=nil and s.fired==d.serial or number(d.meters806)>0
 c.driven=number(d.meters806)>=100
 c.dyno=next(tab(b.runs))~=nil or number(tab(b.dyno290).pulls)>0
 c.inCar=tab(d.service).stage=="vehicle"
 c.track=next(tab(tab(tab(d.vehicle600).running).track))~=nil
 c.wes=shadetree_racing and shadetree_racing.talk and shadetree_racing.talk(d) or nil
 if shadetree_race120 then
  local cap=shadetree_race120.capability(d)
  c.track=c.track or cap.transbrake==true or cap.twoStep==true or cap.lineLock==true
 end
 c.ordered=next(tab(tab(d.delivery170).orders))~=nil
 c.run=runs[1]
 for _,r in ipairs(runs) do
  if r.kind=="drag" and r.valid and number(r.elapsed)>0 then
   c.best=math.min(c.best or r.elapsed,r.elapsed)
   c.last=c.last or r
  end
 end
 if c.best then
  for _,goal in ipairs({16,15.1,14.5,13.8,12.9,12.2,11.4,10.5,10,9,8}) do
   if c.best>=goal then c.target=goal;break end
  end
  c.target=c.target or math.max(.001,c.best-.05)
 end
 for k in pairs(flags) do c[k]=s[k] end
 local counts={}
 for _,q in ipairs(tab(tab(c.last).samples)) do
  local function count(key,test)
   if not test then return end
   counts[key]=(counts[key] or 0)+1
   if counts[key]>=2 then c[key]=true end
  end
  if number(q.throttle)>.85 and number(q.rpm)>3000 then
   count("heat",number(q.coolantTemp)>=230)
   count("knock",number(q.knock)>25)
   count("lean",number(q.lambda)>number(q.target or .88)+.08)
   count("duty",number(q.duty)>=94)
   count("gearing",number(q.distance)>350 and number(q.rpm)>=number(tab(d.tune).limit or 6500)-125)
  end
  count("spin",number(q.distance)>=0 and number(q.distance)<=18.288 and number(q.throttle)>.35 and
    number(q.gear)>0 and number(q.slip)>=8)
 end
 return c
end

local function grade(d)
 return grades[tab(ledger(d).fuel210).grade] or grades[tab(d.tune).fuel] or grades[1]
end
-- Shared by the final Apprentice card and the laptop. Stop showing it
-- after a short drive. Keep existing workshop jobs and faults in front.
function M.handoff(d)
 local b=ledger(d)
 if tab(d.service).stage~="vehicle" or number(d.meters806)>=100 or next(tab(tab(b.racing500).runs)) then return end
 local tank=b.fuel210
 if tank and number(tank.liters)<.01 then
  return {title="Empty tank",objective="Open Fuel on the laptop.",tip="Check jug stock before trying to start the V8."}
 end
 if state(d).fired~=d.serial and number(d.meters806)==0 then
  return {title="First fire",objective="Tab   Work on car   /   Test start",tip="Watch oil pressure. Stop the V8 if the oil light stays on."}
 end
 return {title="First drive",objective="Take the Barstow around the block.",tip=grade(d).." in the tank. Open Fuel on the laptop to compare grades."}
end

local function nextStep(d,c,w)
 -- Reuse the physical work card, including any missed connection. Never
 -- render a separate hard-coded sequence that drifts from the actual car.
 local g=shadetree_story800 and shadetree_story800.guide(d,w)
 if g and g.title~="Ready to run" then return g.title,g.objective,g.tip end
 if not c.inCar then
  if c.slot==10 and not tab(d.bottom).crank then
   return "Blue engine stand","Press E on the silver crossbar to flip the block upside down.","Your stock parts are already in the shop."
  end
  return "At the stand","Check the engine before fitting it to the car.","The service manual is beside the laptop."
 end
 local handoff=M.handoff(d)
 if handoff then return handoff.title,handoff.objective,handoff.tip end
 if not c.best then
  if c.run and c.run.kind=="drag" then
   return "Back to the tree","Try another pass at Alder.","Stage slowly, hold both beams, then wait for green. A foul gives you no baseline."
  elseif c.run and c.run.kind=="lap" then
   return "Track day","Compare your lap splits in Run book.","Keep one setup and work on a single corner."
  end
  return "First timeslip","Drive to Alder for a free Test & tune pass.","Stop in your lane before the beams. Choose Free pass, stage slowly and wait for green."
 end
 local tip="Compare the first 60 ft and trap speed in Run book. Change one thing at a time."
 if c.spin then tip="The tires spun early. Try less throttle off the line before buying parts."
 elseif c.gearing then tip="Close to the limiter at the stripe. Compare rear gears in Gear calculator."
 elseif not c.quad and not c.power then tip="Try the matching 4V intake and carb together. Compare your next slip with your baseline."
 elseif not c.dyno then tip="Open Shop equipment on the laptop for the rollers. Check where power falls off before choosing shift points." end
 if c.review then tip=c.review.free end
 if c.friday and c.friday.next then
  local n=c.friday.next
  if n.id=="quicker" or n.id=="win" or n.id=="backed" then
   return n.label,n.detail,n.id=="quicker" and tip or (n.id=="win" and "Try the free exhibition under Races on the laptop. Reaction time counts." or "Choose a different driver under Races on the laptop. Check the entry fee.")
  end
 end
 return "Chasing a time",fmt("Try for under %.3f s at Alder. Your best is %.3f s.",c.target,c.best),tip
end

-- Fixed IDs belong to lessons, never to list positions. Show at most one
-- new suggestion per visit until read. Older notes stay in the inbox.
local function letters(d,c)
 local read=tab(state(d).read)
 local out={}
 local fresh
 local function note(id,from,subject,body,app,show)
  local seen=read["m"..id]==true
  if not seen and (fresh or not show) then return end
  local msg={id=id,from=from,subject=subject,body=body,app=app,read=seen}
  if seen then out[#out+1]=msg else fresh=msg end
 end
 local mike="Mike · Alder Speed Shop"
 local vic="Uncle Vic"
 local wes="Wes · Alder"
 local jo="Jo · Parts counter"
 note(1,vic,"Everything’s in the shop","The crankshaft goes in with the block upside down on the blue stand. It’s on the left bench beside the orange charger. I left you an illustrated manual beside your laptop. Save your money for later.",64,c.slot==10 and not tab(d.bottom).crank and not c.inCar)
 note(2,mike,"Give it a chance to cool","Past 230 on the gauge is hard on head gaskets. Shut it off and let it cool before the next run.",64,c.heat)
 note(4,jo,"Running out of injector","Injector duty reached 94%. Check fuel pressure against boost before adding power. On E85 you’ll use more injector capacity for the same air.",61,c.duty)
 note(6,jo,"Before your first drive","Regular 87 is a good start for a stock 353. Premium 93 and Race 100 give you more knock margin. E85 needs its own tune and more flow. Check the fuel page before changing grades.",63,c.fired and not c.driven and not c.run)
 note(7,wes,"Meet me at Alder","Come down to the strip. Stop short of the beams and choose Free pass. Stage slowly, wait for green and bring me the slip. We’ll see where to start.",3,c.driven and not c.run)
 note(15,jo,"Local backing","Two different drivers beaten. The shop put $200 in your account. Check Jobs & business when you want paying work between events.",6,c.friday and c.friday.count==6)
 note(16,wes,"Bring that car back","You took a tenth off your first slip. Come line up beside me in the free Alder exhibition. This time the tree matters.",3,c.friday and c.friday.next and c.friday.next.id=="win")
 note(8,wes,"What did the tires do?","Wheel speed ran ahead of road speed in the first 60 feet. Try rolling into the throttle. If it still spins, look at rear tires before spending money on the engine.",22,c.spin)
 note(9,wes,"Out of gear?","You were near the rev limit at the finish. Look at the gear chart. A taller rear gear drops engine speed at the same road speed.",9,c.gearing)
 note(17,wes,c.wes and c.wes.win and "Do that again" or "Any time you want it",c.wes and c.wes.text.." Other lane is yours whenever you want it. Free, like always." or "",3,c.wes)
 note(10,wes,"Want the other lane?","Stop before the beams and choose Race Wes. Entry is free. Your reaction counts at the stripe.",3,c.best and c.best>=14.5)
 note(11,jo,"A matching pair","A four-barrel needs a matching manifold. Check the parts bench for the aluminum 4V intake and carb before you order anything. Save a baseline slip first.",58,c.best and not c.spin and not c.gearing and not c.quad and not c.power)
 note(12,mike,"Find the top of the curve","Find the rollers in Shop equipment and see where the V8 makes power. Compare that with the RPM after each shift on your slip. A bigger cam can move the useful range up.",62,c.best and c.quad and not c.dyno)
 note(13,wes,"Try a dial-in","Pick Local bracket under Races on the laptop and set your dial near a time you can repeat. Get there first without running quicker than your dial. Check the entry fee before staging.",3,c.best and c.best<14.5)
 note(14,mike,"Start with less boost","Set a lower first-gear limit in Track setup if you have a boost controller. Leave later gears at the gate setting. Compare 60 ft and trap speed before changing anything else.",51,c.turbo and c.best)
 if fresh then table.insert(out,1,fresh) end
 return out,fresh and 1 or 0
end
function M.read(d,id)
 if not int(id,99) then return false,"Choose a note" end
 local list=letters(d,context(d))
 for _,m in ipairs(list) do
  if m.id==id then
   local l=edit(d)
   if not l then return false,"Open a project" end
   l.read=l.read or {}
   l.read["m"..id]=true
   return true,"Note filed"
  end
 end
 return false,"No such note"
end
-- The second stand engine shares the car's business, while save800 writes a
-- separate last-good snapshot. Mirror only the help settings and read flags.
local function copy(t)
 if type(t)~="table" then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
function M.saveChoice(d,w,action,n,save)
 local live=d and d.business
 local base=w and w.base1000 and w.base1000.business
 if not live or (w and w.base1000 and not base) then return false,"Open a project" end
 local oldMode,oldState=live.mode,copy(live.learning210)
 local change=action=="help210" and M.set or M.read
 local ok,msg=change(d,n)
 if not ok then return false,msg end
 local baseMode,baseState
 if base then
  baseMode,baseState=base.mode,base.learning210
  base.mode,base.learning210=live.mode,copy(live.learning210)
 end
 if save() then return true,msg end
 live.mode,live.learning210=oldMode,oldState
 if base then base.mode,base.learning210=baseMode,baseState end
 return false,"Could not save workshop help"
end
function M.payload(d,w)
 local c=context(d)
 local level=M.level(d)
 local chapter,objective,tip=nextStep(d,c,w)
 local keys=shadetree_controls800
 if keys and keys.labels and keys.help130 then
  local labels=keys.labels()
  objective,tip=keys.help130(objective,labels),keys.help130(tip,labels)
 end
 local apps={}
 local function app(yes,id) if yes then apps[#apps+1]=id end end
 app(c.ordered,170)
 app(c.fired or c.driven or c.run or tab(ledger(d).fuel210).liters==0,63)
 app(c.driven or c.run,3)
 app(c.run,8)
 app(c.best or c.dyno,62)
 app(c.efi,61)
 app(c.power or c.track or c.spin,51)
 app(c.gearing,9)
 app(c.dyno,47)
 app(c.dyno and not c.efi,13)
 local msgs,unread=letters(d,c)
 if level==3 then
  chapter,objective,tip="Open workshop","Choose your next project.",""
  if unread>0 then table.remove(msgs,1);unread=0 end
 end
 return {garage290=shadetree_garage290 and shadetree_garage290.view(d),friday=c.friday,review=c.review,level=level,name=levels[level],chapter=chapter,objective=objective,tip=tip,
  fuel=grade(d),apps=apps,messages=msgs,unread=unread,best=c.best,target=c.target}
end
return M
