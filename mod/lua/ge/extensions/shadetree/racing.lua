-- Alder race nights and West Coast track days. All money, slips and PBs belong
-- to the active workshop record. Never create a second copy of its save path.
-- Optional West Coast companions, both skipped when not loaded:
--  circuit900   begin on arm, launch per lap, tick/draw per frame while timing,
--               gate on each ordered gate, lap after the racing500 slip saves,
--               hud inside the lap payload, stop (day log) on cancel. It owns
--               business.circuit900 and persists it itself; racing500 and its
--               b900 bracket ticket are never rebuilt here.
--  trackheat900 tick every circuit frame with lateral g measured from the
--               car's own velocity change, plus fresh probe rpm and brake.
--               Its record rides along with each lap save. Live slosh is reset
--               on arm and cancel so no stale starvation outlives a session.
local M={}
local ctx={}
local active,display,objects=nil,nil,{}
local fmt,min,max,abs=string.format,math.min,math.max,math.abs
local events={
 {"Test & tune",0,0},
 {"Local bracket",60,180},
 {"Jimmy",40,95,16.8},{"Earl",70,165,15.5},{"Travis",120,300,14.2},
 {"Danny",200,500,13.1},{"Rick",350,900,11.9},{"Local legend",600,1600,10.5},
 {"West Coast Short",0,0,nil,"016-Short"},{"West Coast Long",0,0,nil,"013-Long"}
}
-- Row IDs 11-15 remain dial controls so existing desk actions keep working.
events[16]={"Friday lights",125,340}
events[17]={"Coast Cup  /  Short",75,325,nil,"016-Short"}
events[18]={"Coast Cup  /  Long",115,490,nil,"013-Long"}
events[19]={"Alder exhibition",0,0}
-- Goals are scouting estimates. The finish and reaction are always measured
-- from the spawned car's front axle, never awarded from the card.
local rivals={
 [19]={"Wes","353a_sport",15.0,0,1,"Factory 353. I drive it to work on Monday."},
 [20]={"Jimmy","353m_sport",14.5,.17,1,"This old four-speed still has a few passes left."},
 [21]={"Dale","423a_sport",13.8,.07,1,"I leave on the last bulb. Better bring a good light."},
 [22]={"Ray","kingsnake",12.9,.09,.84,"Bring your best small block against my blown 423."},
 [23]={"Tanya","lancehead",12.2,.04,1,"No boost. Just a four-barrel and good tires."},
 [24]={"Hank","custom",11.4,.03,.74,"I give it everything once the tires bite."},
 [25]={"Eddie","drag",10.5,0,.65,"You made the feature. See you at the big end."}
}
events[20]={"Budget brawl",45,180}
events[21]={"Street tire",75,265}
events[22]={"Small block",110,385}
events[23]={"All motor",170,610}
events[24]={"Power adder",240,850}
events[25]={"Weekend invitational",420,1450}
local rival098=extensions and require("stgRival098") or dofile("mod/lua/common/stgRival098.lua")
local extra={16,17,18,19,20,21,22,23,24,25}
local tread150=extensions and require("stgTread150") or dofile("mod/lua/common/stgTread150.lua")
local function compound(d,i)
 local c=d.business and d.business.car500
 local packet=shadetree_running600 and shadetree_running600.packet and shadetree_running600.packet(d)
 return packet and packet.compound[i] or c and c.wheels[i] or 1
end
local function turboSize(d)
 return shadetree_turbo130 and shadetree_turbo130.size and shadetree_turbo130.size(d) or 0
end
function M.class(d,i)
 local perf=d.performance or {}
 local blown=turboSize(d)>0 or perf.roots and (perf.roots.size or 0)>0
 local boosted=blown or perf.plate
 local b=d.bottom or {}
 local cubes=math.pi*2*(b.bore or 4)^2*(b.stroke or 3.51)
 if i==20 then
  local upgrades=0
  for _,n in pairs(perf.fitted or {}) do if n>1 then upgrades=upgrades+1 end end
  return not boosted and cubes<=360 and upgrades<=2,fmt("360 ci max, no power adders, up to two Performance upgrades. Yours  %.1f ci / %d upgrades",cubes,upgrades)
 elseif i==21 then
  local ok=true
  for n=1,4 do local k=compound(d,n);if k<1 or k>3 then ok=false end end
  return ok,"Street, rally or sport rubber at all four corners. No drag or race tires."
 elseif i==22 then
  return cubes<=360,fmt("Up to 360 ci, any induction. Your displacement  %.1f ci",cubes)
 elseif i==23 then
  return not boosted,"Naturally aspirated. Remove the turbo, blower and wet plate."
 elseif i==24 then
  return not not (blown or perf.plate and perf.bottle and perf.lb and perf.lb>0),"Bring a turbo, a blower or a wet plate with a charged bottle."
 elseif i==25 then
  local weekend=shadetree_clock600 and shadetree_clock600.day(d)>=6
  local wins={}
  for _,pass in ipairs(d.business and d.business.racing500 and d.business.racing500.runs or {}) do
   if pass.physical and pass.valid and pass.win and pass.opponent then wins[pass.opponent]=true end
  end
  local count=0
  for _ in pairs(wins) do count=count+1 end
  return not d.business.economy or weekend and count>=2,fmt("Sat / Sun. Beat two different live drivers in your last 24 runs (%d/2). Open anytime in sandbox.",min(2,count))
 end
 return true
end
local launchSteps={0,1800,2200,2600,3000,3400,3800,4200,4600}
local shiftSteps={0,4000,4500,5000,5500,6000,6500,7000,7500}
local function rpmText(v) return (v or 0)>0 and v.." rpm" or "Off" end
local function step(steps,current,dir)
 for j,val in ipairs(steps) do if val==(current or 0) then return steps[(j-1+dir)%#steps+1] end end
end
local club={"Mara","Luis","Jules","Rocco","Ivy","Wes","Kit"}
local targets={
 ["016-Short"]={88.483,94.126,100.725,107.503,115.206,123.695,135.308},
 ["013-Long"]={139.371,147.907,158.463,167.526,176.954,189.242,207.329}
}
local function rank(course,t)
 if not t then return nil end
 for i,v in ipairs(targets[course]) do if t<v then return i end end
 return #club+1
end
local function friday(d)
 local c=shadetree_clock600
 return c and c.day(d)==5 and c.hour(d)>=18 and c.hour(d)<24
end
local function time(t)
 return fmt("%d:%06.3f",math.floor(t/60),t%60)
end
local boothXYZ={-195,-190,118.93}
local function point(p) return vec3(p[1],p[2],p[3]) end
local function number(x,a,b)
 return type(x)=="number" and x>=a and x<=b
end
local function round(x,n) local f=10^(n or 3);return math.floor(x*f+.5)/f end
local function state(d)
 local b=shadetree_business.ensure(d)
 if not b.racing500 then b.racing500={mode=1,dial=16.8,runs={},best={},entries=0} end
 return b.racing500,b
end
-- Alder challenge cards. Practice and the six paid live classes have their
-- own sponsors. Exhibition, pace cars and bracket tickets keep their purses.
local targets130={
 {"fifteen","First fifteen","Test & tune under 16.000 s",75},
 {"bite","Off the line","Test & tune to 60 ft in under 2.000 s",125},
 {"street","On street tires","Test & tune under 14.000 s on street rubber",200},
 {"air","All motor","Test & tune under 12.000 s without power adders",350},
 {"ten","Ten second club","Test & tune under 11.000 s",550},
 {"duel","Run it back","Beat a live class rival after losing your previous meeting",175},
 {"pair","Weekend contender","Beat two different live class rivals",225},
 {"sweep","Clear the board","Beat all six paid live class rivals",750}
}
local function record130(r)
 return r.alder130 or {earned={},drivers={}}
end
-- The exhibition is a free series. The opponent keeps his name, so he
-- never counts toward multiple distinct wins or the six paid classes.
local function wesBook(r)
 local old=record130(r).wes
 if old then return old end
 -- Migrate the visible history only. A claimed sponsor prize proves a win
 -- even after an old exhibition has fallen out of the last 24 passes.
 local w,l=0,0
 for _,t in ipairs(r.runs) do
  if t.valid and t.physical and not t.ticket and t.opponent=="Wes" and t.reason~="Dead heat" then
   if t.win then w=w+1 else l=l+1 end
  end
 end
 return {w=max(w,r.exhibition and 1 or 0),l=l}
end
local function wesCar(s)
 if s.w>=2 then return {"Wes","kingsnake",12.9,.04,.84,"Found a Kingsnake. You'll hear it when I lift."},"Kingsnake" end
 if s.w==1 then return {"Wes","423a_sport",13.8,.07,1,"You got my 353. Let's see how you do against a 423."},"423 Sport" end
 if s.l>0 then return {"Wes","353a_sport",15,0,1,"Try to beat my light. Your reaction counts at the stripe."},"353 Sport" end
 return rivals[19],"353 Sport"
end
local function beaten098(r)
 local drivers=record130(r).drivers
 return function(i)
  if i==19 then return wesBook(r).w>0 end
  local t=drivers[rivals[i][1]]
  return t~=nil and t.w>0
 end
end
-- Wes remembers the last time you lined up.
function M.talk(d)
 if type(d)~="table" or not d.business then return end
 local ok,x=pcall(function() local r=state(d);return rival098.talk(r.runs,wesBook(r)) end)
 return ok and x or nil
end
-- The one local to beat right now.
function M.rival098(d)
 if not d.business then return end
 local r=state(d)
 local x=rival098.next(d,beaten098(r),rivals,events,M.class)
 if x.id then
  local t=x.id==19 and wesBook(r) or record130(r).drivers[x.name]
  x.w,x.l=t and t.w or 0,t and t.l or 0
  local said=x.id==19 and M.talk(d)
  if said then x.line=said.text end
 end
 return x
end
-- The laptop's list of locals and events. Row numbers match M.rows.
function M.board184(d)
 if type(d)~="table" or not d.business then return end
 local r,b=state(d)
 local wins=beaten098(r)
 local up=M.rival098(d)
 local list=M.rows(d)
 local out={ladder={},events={},dial=r.dial,launch=r.launch,shift=r.shift,mode=r.mode}
 for _,i in ipairs(rival098.order) do
  local o=rivals[i]
  local ready,rule=M.class(d,i)
  local t=i==19 and wesBook(r) or record130(r).drivers[o[1]]
  local cash=b.economy
  out.ladder[#out.ladder+1]={i=i,name=o[1],car=rival098.cars[i],target=o[3],line=o[6],w=t and t.w or 0,l=t and t.l or 0,
   won=wins(i) or nil,next=up and up.id==i or nil,ready=ready and true or nil,rule=rule,fee=cash and events[i][2] or 0,
   purse=cash and events[i][3] or 0,prize=up and up.id==i and up.prize or nil,picked=list[i] and list[i].action=="Selected" or nil}
 end
 for i,row in ipairs(list) do
  if i<=10 or i>=16 and i<=18 then out.events[#out.events+1]={i=i,name=row.name:gsub("^• ",""),spec=row.spec,tip=row.tip,lines=row.lines,action=row.action}
  elseif i>=30 then
   out.program=out.program or {}
   out.program[#out.program+1]={i=i,name=row.name,spec=row.spec,tip=row.tip,lines=row.lines,action=row.action}
  end
 end
 for _,v in ipairs(r.runs) do
  local n=v.kind=="drag" and v.valid and (v.quarter or v.elapsed)
  if number(n,.001,90) and (not out.best or n<out.best) then out.best=n end
 end
 return out
end
local function valid130(r)
 if type(r)~="table" or type(r.earned)~="table" or type(r.drivers)~="table" then return false end
 if r.wes~=nil then
  if type(r.wes)~="table" then return false end
  for _,v in ipairs({"w","l"}) do
   if not number(r.wes[v],0,1e8) or r.wes[v]%1~=0 then return false end
  end
 end
 for k,date in pairs(r.earned) do
  local found=false
  for _,g in ipairs(targets130) do if g[1]==k then found=true end end
  if not found or type(date)~="string" or #date>32 then return false end
 end
 for k,t in pairs(r.drivers) do
  local found=false
  for i=20,25 do if rivals[i][1]==k then found=true end end
  if not found or type(t)~="table" or not number(t.w,0,1e8) or not number(t.l,0,1e8)
   or type(t.won)~="boolean" or not number(t.best,0,90) then return false end
 end
 local pin=r.pin
 return pin==nil or type(pin)=="table" and pin.kind=="drag" and pin.valid==true and number(pin.elapsed,.001,90)
  and number(pin.mph,0,600) and type(pin.build)=="string" and type(pin.date)=="string" and pin.samples==nil
end
function M.awards130(d)
 local r,b=state(d)
 local earned=record130(r).earned
 local ret={}
 for i,g in ipairs(targets130) do
  local date=earned[g[1]]
  ret[i]={name=g[2],goal=g[3],reward=b.economy and g[4] or 0,earned=date~=nil,date=date}
 end
 return ret
end
function M.pinned130(d) return record130(state(d)).pin end
function M.pin130(d,index)
 if not number(index,0,24) or index%1~=0 then return false,"Choose a time slip" end
 local r=state(d)
 local book=record130(r)
 local pin
 if index>0 then
  local t=r.runs[index]
  if not t or t.kind~="drag" or not t.valid or not number(t.elapsed,.001,90) or not number(t.mph,0,600)
   or type(t.date)~="string" then return false,"Choose a clean Alder pass" end
  pin={}
  for _,k in ipairs({"kind","date","event","build","elapsed","mph","lane","rt","feet60","ft330","eighth","eighthSpeed",
    "ft1000","quarter","quarterSpeed","lineMph","mph60","finishGear","valid","result","opponent","win","pb","personalBest","buildId","kg","whp","pullDate"}) do pin[k]=t[k] end
 end
 r.alder130={earned=book.earned,drivers=book.drivers,wes=book.wes,pin=pin}
 return true,pin and "Slip pinned in the garage" or "Slip taken down"
end
local function setup130(d)
 local c=d.business.car500
 local h=d.bottom or {}
 local turbo=turboSize(d)
 local boost=turbo>0 and fmt("%d mm turbo",turbo) or d.performance and d.performance.roots and (d.performance.roots.size or 0)>0 and "Roots" or "NA"
 if d.performance and d.performance.plate then boost=boost=="NA" and "Wet plate" or boost.." + wet plate" end
 local a,b=tread150(3,compound(d,3)),tread150(4,compound(d,4))
 local cold=a and b and a.psi==b.psi and a.psi or nil
 local ok,x=pcall(function() return shadetree_catalog900.spec(d) end)
 local cam=d.top and d.top.cam
 local label=cam and cam>0 and shadetree_shop and shadetree_shop.name(cam)
 local has,custom=pcall(function() return shadetree_engineering.report(d) end)
 if has and custom and custom.custom then label=custom.camName end
 local name=ok and x and x.carb or nil
 if boost~="NA" then name=(name and name.." · " or "")..boost end
 return {rearCold=cold,rearLeft=c and c.psi and c.psi[3],rearRight=c and c.psi and c.psi[4],
  induction=name,cfm=ok and x and x.cfm or nil,
  ci=round(math.pi*2*(h.bore or 4)^2*(h.stroke or 3.51),1),boost=boost,street=M.class(d,21),
  ratio=fmt("%.2f",(c and c.ratio or 283)*.01),cam=label,camId=cam}
end
-- Tie each note to a recorded observation. Never guess a shift RPM or slip
-- value from missing probes, or treat reaction time as part of ET.
local function review130(row,prev)
 local tips={}
 local count,peak,first,seen=0,0,nil,false
 local lastGear,shift
 local lean,saturated,knock,hot=0,0,0,0
 for _,q in ipairs(row.samples) do
  if q.throttle>.85 and q.rpm>3000 then
   if q.coolantTemp and q.coolantTemp>=230 then hot=hot+1 end
   if q.duty and q.duty>=94 then saturated=saturated+1 end
   if q.lambda and q.lambda>(q.target or .88)+.08 then lean=lean+1 end
   if q.knock and q.knock>25 then knock=knock+1 end
  end
  if q.t>=0 and q.distance>=0 and q.distance<=18.288 and q.gear>0 and q.throttle>.35 then
   seen=true
   peak=max(peak,q.slip)
   if q.slip>=8 then count=count+1 end
  end
  if q.gear>0 and q.rpm>0 then
   if not first and q.distance<=3 then first=q.rpm end
   if lastGear and q.gear==lastGear.gear+1 and q.t-lastGear.t<=1 and lastGear.rpm-q.rpm>=600 and not shift then
    shift=fmt("The %d–%d shift took the engine from %.0f to %.0f rpm. Compare that range with your dyno curve.",lastGear.gear,q.gear,lastGear.rpm,q.rpm)
   end
   lastGear=q
  end
 end
 if hot>=2 then tips[#tips+1]="Coolant reached 230°F under load. Let it cool and check airflow before repeating the run." end
 if knock>=2 then tips[#tips+1]="Knock under load. Check spark advance, fuel and charge temperature before another pass." end
 if lean>=2 then tips[#tips+1]="Lean under load. Check the mixture trace and fuel pressure before raising boost." end
 if saturated>=2 then tips[#tips+1]="Injectors exceeded 93% duty under load. Compare rail pressure with boost before adding fuel." end
 if first then row.launchRPM=round(first,0) end
 if seen then row.launchSlip=peak end
 local rear=row.setup130
 if rear and rear.rearCold and rear.rearLeft and rear.rearRight and
    max(abs(rear.rearLeft-rear.rearCold),abs(rear.rearRight-rear.rearCold))>=rear.rearCold*.25 then
  tips[#tips+1]=fmt("Rear settings were %d / %d psi. Compare the 60 ft with the same tires set to their %d psi cold baseline.",rear.rearLeft,rear.rearRight,rear.rearCold)
 end
 if count>=2 then
  tips[#tips+1]=fmt("The rear tires spun up to %.0f mph faster than the car in the first 60 ft. Ease into the gas off the line.",peak)
 elseif row.rearTemp and row.launchHeat=="Cool" then
  tips[#tips+1]=fmt("The rears staged cool at %.0f °C. Try a short burnout and compare the 60 ft.",row.rearTemp)
 elseif row.launchHeat=="Hot" then
  tips[#tips+1]="The tires were hot at staging. Let them cool before the next pass."
 end
 for _,old in ipairs(prev.runs) do
  if old.kind=="drag" and old.valid and old.buildId==row.buildId and number(old.feet60,.001,90) and row.feet60 then
   local delta=row.feet60-old.feet60
   if abs(delta)>=.02 then tips[#tips+1]=fmt("60 ft was %.3f s %s than the last clean pass on this setup.",abs(delta),delta>0 and "slower" or "quicker") end
   break
  end
 end
 if shift then tips[#tips+1]=shift end
 if row.rt and row.rt>.35 then
  tips[#tips+1]=fmt("Reaction took %.3f s. It counts in a race but does not change your ET.",row.rt)
 elseif #tips==0 and row.feet60 then
  tips[1]=fmt("60 ft took %.3f s. Change one launch setting and compare this split.",row.feet60)
 end
 return tips
end
local function settle130(a,row,r,prev)
 row.setup130=setup130(a.d)
 row.personalBest=row.pb or false
 if not row.valid then return end
 row.advice=review130(row,prev)
 -- Chasing a time: say how far off it was.
 if a.mode==1 or a.mode>=19 and a.mode<=25 and not row.win then
  row.gap098=rival098.gap(row,M.rival098(a.d))
 end
 local old=record130(prev)
 local earned,drivers={},{}
 for k,v in pairs(old.earned) do earned[k]=v end
 for k,v in pairs(old.drivers) do drivers[k]=v end
 r.alder130={earned=earned,drivers=drivers,wes=old.wes,pin=old.pin}
 local yes={}
 if a.mode==1 and not row.ticket then
  yes.fifteen=row.elapsed<16
  yes.bite=row.feet60 and row.feet60<2
  yes.street=row.setup130.street and row.elapsed<14
  yes.air=row.setup130.boost=="NA" and row.elapsed<12
  yes.ten=row.elapsed<11
 elseif row.physical and not row.ticket and a.mode==19 and row.opponent=="Wes" then
  local prevScore=wesBook(prev)
  local score={w=prevScore.w+(row.win and 1 or 0),l=prevScore.l+((row.win or row.reason=="Dead heat") and 0 or 1)}
  r.alder130.wes=score
  local _,nextCar=wesCar(score)
  row.rivalRecord=fmt("You %d – %d Wes",score.w,score.l)
  row.nextCar=nextCar
 elseif row.physical and not row.ticket and a.mode>=20 and a.mode<=25 and row.opponent then
  local last=drivers[row.opponent]
  yes.duel=last and not last.won and row.win
  local rec={w=(last and last.w or 0)+(row.win and 1 or 0),l=(last and last.l or 0)+(row.win and 0 or 1),
   best=min(last and last.best or 90,row.elapsed),won=not not row.win}
  drivers[row.opponent]=rec
  row.rivalRecord=fmt("You %d – %d %s",rec.w,rec.l,row.opponent)
  local n=0
  for _,t in pairs(drivers) do if t.w>0 then n=n+1 end end
  yes.pair=n>=2;yes.sweep=n==6
 end
 local milestones,bonus={},0
 for _,g in ipairs(targets130) do
  if yes[g[1]] and not earned[g[1]] then
   earned[g[1]]=row.date
   milestones[#milestones+1]=g[2]
   if a.d.business.economy then bonus=bonus+g[4] end
  end
 end
 if #milestones>0 then
  row.milestones=milestones
  row.award130=bonus
  row.payout=row.payout+bonus
 end
end
function M.valid(r)
 if r==nil then return true end
 if type(r)~="table" or not number(r.mode,1,25) or not events[r.mode] or not number(r.dial,7,30)
    or not number(r.entries,0,1e9) or type(r.runs)~="table" or #r.runs>24 or type(r.best)~="table" then return false end
 if r.alder130~=nil and not valid130(r.alder130) then return false end
 if r.cups~=nil then
  if type(r.cups)~="table" then return false end
  for course,t in pairs(r.cups) do if not targets[course] or not number(t,.001,1800) then return false end end
 end
 if not step(launchSteps,r.launch,1) or not step(shiftSteps,r.shift,1) or r.launch==false or r.shift==false then return false end
 if r.exhibition~=nil and type(r.exhibition)~="boolean" then return false end
 if r.b900~=nil and not (shadetree_bracket900 and shadetree_bracket900.valid(r.b900) or not shadetree_bracket900 and type(r.b900)=="table") then return false end
 for _,v in pairs(r.best) do if type(v)~="table" or not number(v.elapsed,0,1e5) then return false end end
 for _,v in ipairs(r.runs) do
  if type(v)~="table" or not number(v.elapsed,0,1e5) or type(v.samples)~="table" or #v.samples>240
    or type(v.build)~="string" or type(v.result)~="string" or (v.kind~="drag" and v.kind~="lap") then return false end
 end
 return true
end
function M.history(d) return state(d).runs end
function M.board(d,course)
 local r=state(d)
 local lines={}
 if not targets[course] then return lines end
 local best=r.cups and r.cups[course]
 local place=rank(course,best)
 for i=1,#club+(place and 1 or 0) do
  local j=place and i>place and i-1 or i
  lines[i]={name=i==place and "You" or club[j],elapsed=i==place and best or targets[course][j],player=i==place}
 end
 return lines
end
function M.compare(d)
 local runs=M.history(d)
 for i=2,#runs do if runs[1].course==runs[i].course then return runs[1],runs[i] end end
 return runs[1]
end
local function key(d,build,course)
 -- Condition and remaining fluids must never split two otherwise identical builds.
 local parts={course,d.serial or 0,(build:gsub("%d+%%","")),d.bottom and d.bottom.bore or 0,d.bottom and d.bottom.stroke or 0}
 local function add(t)
  if type(t)~="table" then parts[#parts+1]=tostring(t);return end
  local keys={};for k in pairs(t) do keys[#keys+1]=k end
  table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
  for _,k in ipairs(keys) do parts[#parts+1]=k;add(t[k]) end
 end
 add(d.tune);add(d.systems and d.systems.fitted);add(d.performance and d.performance.fitted)
 local top=d.top
 if top and (top.cam~=1 or top.offset~=0 or top.head and (top.head[1]~=1 or top.head[2]~=1)) then
  add("heads");add(top.head);add(top.cam);add(top.offset)
 end
 if d.aux and d.aux.fitted then
  for _,name in ipairs({"left","right","pump","fan"}) do
   if (d.aux.fitted[name] or 1)~=1 then add(name);add(d.aux.fitted[name]) end
  end
 end
 if d.performance and d.performance.plate then
  add("plate");add(d.performance.jet);add(d.performance.fuel);add(d.performance.retard)
  if d.performance.twin196 then add("two");add(d.performance.jet2 or 1);add(d.performance.fuel2 or 1) end
  local n=d.performance.n120
  if d.performance.auto then add("WOT") end
  if n and n.prog then add("ramp");add(n.start);add(n.ramp) end
  if n and n.safety then add("safety") end
 end
 local induction=d.catalog900
 if induction and (induction.carb~=1 or induction.intake~=1) then
  add("induction");add(induction.carb);add(induction.intake)
  if induction.carb==11 and induction.efi then
   for _,k in ipairs({"ci","cam","pressure","timing","fuel","spark"}) do add(induction.efi[k]) end
   local on=induction.efi.on or {}
   if on.efiRacePump then add("race pump") end
   if on.efiRacePack then add("race injectors") end
  end
 end
 if turboSize(d)>0 then
  add("turbo");add(turboSize(d));add(shadetree_turbo130.target and shadetree_turbo130.target(d))
 end
 local boost=d.performance and d.performance.roots
 if boost and boost.size>0 then
  add("Roots")
  for _,k in ipairs({"size","crank","upper","tension","enrich","second","scoop"}) do add(boost[k]) end
 end
 local running=d.vehicle600 and d.vehicle600.running
 if running then
  if running.track then
   local track={}
   for k,v in pairs(running.track) do
    if k~="fit186" and (v~=0 or not (k:match("^up%d$") or k:match("^cap%d$"))) then track[k]=v end
   end
   add("Track");add(track)
  end
  local stock=shadetree_running600 and shadetree_running600.new()
  for _,group in ipairs({"parts","align"}) do
   local delta={}
   for k,val in pairs(running[group] or {}) do
    if not stock or (stock[group] or {})[k]~=val then delta[k]=val end
   end
   if next(delta) then add(group);add(delta) end
  end
  local car=d.business.car500
  if car and car.wheels and running.fit then
   for i,wheel in ipairs(car.wheels) do
    local compound=running.fit["t"..i..wheel] or 1
    if compound~=1 then add("compound"..i);add(compound) end
   end
  end
 end
 for _,k in ipairs({"deck","dish","forged","balanced","crankId","rodId","pistonId"}) do add(d.bottom and d.bottom[k]) end
 for _,order in ipairs(d.top and d.top.orders or {}) do
  if order.at=="cam" or order.at=="head1" or order.at=="head2" then add(order.at);add(order.blueprint) end
 end
 local car=d.business.car500 or (shadetree_undercar and shadetree_undercar.new())
 if car then
  for _,k in ipairs({"gearbox","clutch","pressure","flywheel","converter","diff","ratio","wheels","psi"}) do add(car[k]) end
 end
 if d.heads1000 then
  for _,n in ipairs({"pack1","pack2","rocker1","rocker2"}) do if d.heads1000[n] then add(n);add(d.heads1000[n]) end end
 end
 if car and (car.pipes or 1)~=1 then add("exhaust");add(car.pipes) end
 local panels=d.vehicle600 and d.vehicle600.panels
 if panels then
  add("panels");add(panels)
  local trim=d.vehicle600.strip160
  if trim and next(trim) then add("trim");add(trim) end
 end
 if car and (car.shaft or 1)~=1 then add("shaft");add(car.shaft) end
 if d.heads1000 and (d.heads1000.perf1 or d.heads1000.perf2) then add("springs");add(d.heads1000.perf1);add(d.heads1000.perf2) end
 local x=0
 local id=table.concat(parts,"/")
 for i=1,#id do x=(x*131+id:byte(i))%2147483647 end
 return "pb"..x
end
function M.fingerprint160(d,build)
 if d and d.business and type(build)=="string" then return key(d,build,"Alder") end
end
local function form(r,driver)
 if driver=="Wes" then
  local score=wesBook(r)
  local _,car=wesCar(score)
  return fmt("You %d – %d Wes   /   %s   /   %s",score.w,score.l,car,score.w>=2 and "Run it back for free." or "Win to face his next car.")
 end
 local career=record130(r).drivers[driver]
 if career then
  return fmt("You %d – %d %s   /   Best %.3f s   /   %s",career.w,career.l,driver,career.best,career.won and "Defend your win" or (record130(r).earned.duel and "Rematch" or "Win the rematch for a badge"))
 end
 local wins,losses,best=0,0
 for _,v in ipairs(r.runs) do
  if v.physical and v.valid and v.opponent==driver then
   if v.win then wins=wins+1 else losses=losses+1 end
   if number(v.otherET,0,90) then best=min(best or 1e5,v.otherET) end
  end
 end
 if not best then return "First meeting   /   No recent slips" end
 return fmt("Last 24 slips   /   You %d – %d %s   /   Their best %.3f s",wins,losses,driver,best)
end
function M.rows(d)
 local r,b=state(d)
 local t={}
 local function row(name,spec,tip,action,lines)
  t[#t+1]={name=name,spec=spec,tip=tip,action=action,mesh="longblock",lines=lines}
 end
 local picked=r.b900 and r.b900.pick and shadetree_bracket900 and true
 local function selected(i) return i==r.mode and not picked end
 for i=1,10 do
  local e=events[i]
  local race=i==2 and fmt("Bracket   /   %.2f s dial",r.dial) or e[4] and fmt("Heads-up   /   %.1f s",e[4]) or e[5] and "Open track day" or "Free passes"
  local fee=e[2]==0 and "Free entry" or b.economy and fmt("$%d entry   /   $%d purse",e[2],e[3]) or "Sandbox   /   no cash"
  local lines=e[5] and {"West Coast USA   /   raceway","Cross the start heading west. Follow numbered gates in order.","Sectors, brake fade and lap records stay with your build.","Keep driving for consecutive laps. Ctrl Shift J ends the session."} or
   {"West Coast USA   /   Alder drag strip","Either lane. Warm the tires behind the tree, then roll up slowly.","Hold both beams and wait for green. React fast, keep it straight.","Take the right exit to the return road. Stop by Timing for your slip."}
  local tip=i==2 and "Closest to your dial without running under wins on a handicap tree. Reaction counts. Set your dial above the list." or
   e[4] and "First to the stripe wins. Race a non-contact pace car on the other lane." or
   e[5] and "The stopwatch starts at the line. Missed gates, four wheels on loose ground or a wrong-way crossing invalidate the lap. A reset ends the session." or
   "Free runs. Break 16 seconds, then chase the 60 ft, street tire and all motor challenges."
  if e[2]>0 and b.economy then lines[#lines+1]="Entry charged at the tree. A red light, reset or withdrawal forfeits it." end
  row((selected(i) and "• " or "")..e[1],race.."   ·   "..fee,tip,selected(i) and "Selected" or "Select event",lines)
 end
 for _,v in ipairs({-.5,-.05,.05,.5,0}) do
  row(v==0 and "Dial from last pass" or fmt("Dial   %+.2f s",v),fmt("Bracket   /   %.2f s",r.dial),
    "Pick a realistic quarter-mile time. The slower car gets a head start. Both break out? Smaller error wins.","Set dial")
 end
 for _,i in ipairs(extra) do
  local e=events[i]
  local title=(selected(i) and "• " or "")..e[1]
  local action=selected(i) and "Selected" or "Select event"
  local fee=b.economy and fmt("$%d entry  /  $%d purse",e[2],e[3]) or "Sandbox"
  if i==16 then
   row(title,(friday(d) and "Open now" or "Fri 18:00–24:00").."   ·   "..fee,
     "Alder bracket under the lights. Lock in your dial here, then arm at the strip on Friday evening.",action,
     {fmt("Your dial   %.2f s  /  Adjust with the dial controls.",r.dial),
      "Westline Fuel pays an extra $80 for a clean pass within 0.050 s over your dial.",
      "Slower car gets the head start. A red light forfeits your entry. Running under your dial is a breakout."})
  elseif i>=20 then
   local o=rivals[i]
   local ready,rule=M.class(d,i)
   row(title,(ready and "Eligible" or "Locked").."   ·   "..fee,o[1].."   /   "..o[3].." s target   /   "..o[6],action,
    {rule,form(r,o[1]),"Live Barstow. Leave on the green at the tree and keep the other lane clear.",
     "Your entry is charged at staging. A red light, reset or withdrawal forfeits it."})
  elseif i==19 then
   row(title,"Live AI  /  Free entry","Take either lane at Alder. A second Barstow will stage beside you. Stay straight, the cars can collide.",action,
    {form(r,"Wes"),"Launch on the green at the strip's tree. Both front axles are timed.",
     "Arm before staging. Leave the opposite lane empty, including the shutdown area.",
     r.exhibition and "Harbor Speed first-win prize claimed." or "Harbor Speed pays $175 on your first win against the AI."})
  else
   local lines={"Best of two flying laps. The first crossing charges entry. Resetting or withdrawing forfeits it.",
     "A missed gate or four wheels on loose ground voids that lap. Your other lap still counts.",
     "Westline Fuel pays $60 for two clean laps. Podium pays a purse of 100%, 65% or 40%.",
     "CLUB BENCHMARKS   /   Your best qualifying session vs local targets"}
   for n,v in ipairs(M.board(d,e[5])) do lines[#lines+1]=fmt("%02d   %s    /    %s",n,v.name,time(v.elapsed)) end
   row(title,(i==17 and "2.58 km" or "4.36 km").."   ·   "..fee,"Qualifying at West Coast raceway. Cross start heading west and follow the gates. The top three take home prize money.",action,lines)
  end
 end
 for _,dir in ipairs({"−","+"}) do
  row("Launch limiter   "..dir,rpmText(r.launch),"Optional two-step. Hold the clutch while staged. The temporary limit clears at green or if you back out.","Adjust")
 end
 for _,dir in ipairs({"−","+"}) do
  row("Shift lamp   "..dir,rpmText(r.shift),"Aim for the amber band. Shift on red. This light is a cue only and leaves the engine redline alone.","Adjust")
 end
 -- Rows 30+ are the live bracket program. IDs 1-29 never move.
 if shadetree_bracket900 then
  local build=ctx.d==d and ctx.build and key(d,ctx.build,"Alder")
  for _,v in ipairs(shadetree_bracket900.rows(r.b900,r.dial,r.runs,b.economy,build)) do row(v.name,v.spec,v.tip,v.action,v.lines) end
 end
 return t
end
function M.callout340(d,index)
 if active then return false,"Clear the active timer first." end
 local r,b=state(d)
 local B=shadetree_bracket900
 if r.b900 and r.b900.pending then return false,"A staged race is still open. Settle it under Races first." end
 local x={}
 for k,v in pairs(r.b900 or B.new()) do x[k]=v end
 x.grudge={rival=index,stake=1}
 local ok,msg,n=B.buy(x,2,{runs=r.runs,dial=r.dial,economy=b.economy,cash=b.cash})
 if not ok then return false,msg end
 r.b900=n
 ctx.intent290=nil
 return true,"Grudge selected. At Alder press Ctrl Shift J twice to confirm the $50 entry."
end
function M.buy(d,i)
 if active then return false,"Clear the active timer first." end
 if not number(i,1,29+(shadetree_bracket900 and shadetree_bracket900.count or 0)) or i%1~=0 then return false,"Unknown event." end
 local r,b=state(d)
 if i>=30 then
  local ok,msg,n,dial=shadetree_bracket900.buy(r.b900,i-29,{runs=r.runs,dial=r.dial,economy=b.economy,cash=b.cash,
   build=ctx.d==d and ctx.build and key(d,ctx.build,"Alder")})
  if not ok then return false,msg end
  r.b900=n
  if n and i<=35 then
   ctx.intent290={d=d,pick=n.pick}
   local plan=shadetree_bracket900.plan(n,r.dial,r.runs,b.economy)
   if plan and b.economy and plan.fee>0 then msg=msg..fmt("  /  $%d at staging",plan.fee) end
  end
  if dial then r.dial=dial end
  return true,msg
 end
 if i>=26 then
  local k=i<28 and "launch" or "shift"
  r[k]=step(k=="launch" and launchSteps or shiftSteps,r[k],i%2==0 and -1 or 1)
  return true,(k=="launch" and "Launch limiter   " or "Shift lamp   ")..rpmText(r[k])
 end
 if events[i] then
  if b.economy and b.cash<events[i][2] then return false,"Not enough for entry." end
  r.mode=i
  ctx.intent290={d=d,mode=i}
  if r.b900 and r.b900.pick then
   local n={};for k,v in pairs(r.b900) do n[k]=v end
   n.pick=nil;r.b900=n
  end
 else
  local n=({-.5,-.05,.05,.5,0})[i-10]
  if not n then return false,"Unknown event." end
  local dial=r.dial+n
  if n==0 then
   dial=nil
   for _,row in ipairs(r.runs) do if row.kind=="drag" and row.valid then dial=row.elapsed;break end end
   if not dial then return false,"No clean passes yet." end
  end
  if r.b900 and r.b900.pick and shadetree_bracket900 then
   r.dial=max(7,min(30,round(dial,2)))
   return true,fmt("Bracket dial   %.2f s   •   Close shop, Ctrl Shift J to arm",r.dial)
  end
  r.mode,r.dial=r.mode==16 and 16 or 2,max(7,min(30,round(dial,2)))
  ctx.intent290={d=d,mode=r.mode}
 end
 if r.mode==16 and not friday(d) then return true,fmt("Friday 18:00–24:00   /   %.2f s dial   /   Time skip at desk",r.dial) end
 local cost=b.economy and events[r.mode][2]>0 and not events[r.mode][5] and fmt("  /  $%d at staging",events[r.mode][2]) or ""
 return true,events[r.mode][1]..cost..((r.mode==2 or r.mode==16) and fmt("   /   %.2f s",r.dial) or "").."   •   Close shop, Ctrl Shift J to arm"
end
-- Compare reaction plus elapsed time relative to each driver's own green.
-- If both are under their dial, whichever ran less under wins.
function M.judge(et,rt,dial,otherET,otherRT,otherDial)
 local us,them=round(et-(dial or 0)),round(otherET-(otherDial or 0))
 local margin=round(them+otherRT-us-rt)
 if us<0 or them<0 then
  if us<0 and them<0 then
   if us~=them then return us>them,"Double breakout",round(us-them) end
  elseif us<0 then return false,"Breakout",us
  else return true,"Rival broke out",-them end
 end
 return margin>0,margin==0 and "Dead heat" or "At the stripe",margin
end
function M.bind(d,id,blocked,persist,build,reading)
 ctx.d,ctx.id,ctx.busy,ctx.persist,ctx.build,ctx.reading=d,id,blocked,persist,build,reading
end
local function emit(p)
 display=p
 guihooks.trigger("ShadetreeRace500",p or false)
end
-- The result card reaches down over the map.
function M.card119()
 return type(display)=="table" and display.kind=="drag" and (display.result or display.waiting) and true or false
end
local function remove(k)
 if not objects[k] then return end
 local obj=scenetree.findObjectById(objects[k])
 if obj then obj:delete() end
 objects[k]=nil
end
local function move(k,p,dir,mesh)
 if not createObject then return end
 local o=objects[k] and scenetree.findObjectById(objects[k])
 if not o then
  (extensions and require("stgPaint180") or dofile("mod/lua/common/stgPaint180.lua")).load()
  o=createObject("TSStatic")
  o:setField("shapeName",0,"art/shapes/shadetree_grant/stg_"..(mesh or k)..".dae")
  o:setField("collisionType",0,"None");o:setField("decalType",0,"None")
  o:registerObject("STG500_"..k);scenetree.MissionGroup:addObject(o)
  objects[k]=o:getID()
 end
 local q=quatFromDir(dir,vec3(0,0,1))
 o:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
end
-- Optional live lane uses only a vehicle created by this session. Never claim
-- an existing vehicle, move traffic or override the player's input.
local function rival(a)
 if not (a and a.liveId) then return end
 local car=scenetree.findObjectById(a.liveId)
 if car and car:getField("name","")==a.liveName then return car end
end
local function releaseRival(a)
 local car=rival(a)
 if not car then return end
 a.liveId=nil;a.retired=true
 if car:getID()==be:getPlayerVehicleID(0) then
  car:queueLuaCommand("ai.setMode('disabled');input.event('throttle',0,1);input.event('brake',0,1);input.event('steering',0,1)")
 else car:delete() end
end
local function clearLane(a,lane)
 if not activeVehiclesIterator then return true end
 for _,car in activeVehiclesIterator() do
  if car:getID()~=a.id and car:getID()~=a.liveId then
   local p=car:getPosition()-lane.origin
   if abs(p.z)<3 and abs(p:dot(lane.right))<3.5 and p:dot(lane.f)>-12 and p:dot(lane.f)<745 then return false end
  end
 end
 return true
end
local function stageRival(a,lane)
 if not clearLane(a,lane) then return nil,"Opposite lane occupied" end
 if not core_vehicles or not core_vehicles.spawnNewVehicle then return nil,"Live AI unavailable" end
 a.liveName="STG600_Lane_"..a.id
 local ok,car=pcall(core_vehicles.spawnNewVehicle,"barstow",{
  pos=lane.origin-lane.f*1.4+vec3(0,0,.25),rot=quatFromDir(lane.f,vec3(0,0,1)),autoEnterVehicle=false,
  config="vehicles/barstow/"..a.driver[2]..".pc",vehicleName=a.liveName,cling=true})
 if not ok or not car then return nil,"AI slot unavailable" end
 a.liveId,a.opposite=car:getID(),lane
 -- Arcade interprets a held service brake at rest as a reverse request.
 -- Hold neutral and the parking brake until the paired launch signal.
 car:queueLuaCommand("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('throttle',0,1);input.event('brake',0,1);input.event('parkingbrake',1,1);electrics.setIgnitionLevel(3)")
 return car
end
-- A tiny lane-following driver uses only BeamNG control inputs. The stock
-- navigation AI's traction strategy can either crawl or oversteer off the pad.
-- A speed-dependent look-ahead lets the suspension settle after each correction.
function M.driver(x,angle,speed,elapsed,finished)
 local look=7+speed*.43
 local yaw=math.rad(angle)
 local steer=(2+.012*speed)*math.atan(5.8*(-x-look*math.sin(yaw))/(look*look))
 steer=max(-.26,min(.26,steer))
 local throttle=min(1,.55+speed*.045,max(0,elapsed*2+.25))
 if abs(x)>1.25 or abs(angle)>5 then throttle=min(throttle,.35) end
 if finished then return steer,0,speed<.6 and 1 or .6 end
 return steer,throttle,0
end
local function commandRival(a,car,x,angle,speed,clock,finished)
 if a.nextInput and clock<a.nextInput and not finished then return end
 a.nextInput=clock+.04
 if finished and speed<1.5 then
  car:queueLuaCommand("controller.mainController.setGearboxMode('realistic');controller.mainController.shiftToGearIndex(0);input.event('throttle',0,1);input.event('brake',0,1);input.event('parkingbrake',1,1)")
  a.parked=true
  return
 end
 -- Its foot goes down on its own green, not yours.
 local steering,throttle,brake=M.driver(x,angle,speed,clock-(a.other.delay or 0),finished)
 -- Roll high-power cars in until they hook up.
 throttle=min(throttle,a.driver[5]+speed*.015)
 car:queueLuaCommand(fmt("input.event('steering',%.5f,FILTER_DIRECT);input.event('throttle',%.4f,FILTER_DIRECT);input.event('brake',%.4f,FILTER_DIRECT)",steering,throttle,brake))
end
local function launchRival(a,car)
 car:queueLuaCommand("ai.setMode('disabled');controller.mainController.setGearboxMode('arcade');electrics.setIgnitionLevel(2);input.event('brake',0,1);input.event('parkingbrake',0,1);input.event('throttle',.25,1)")
 a.launched=true
end
local function liveLane(a,s,o)
 local car=rival(a)
 if a.liveId and not car then a.dnf="Opponent lost";return end
 if not car then
  if not s.y or s.y< -36 or s.y>1 or abs(s.panel.dx or 99)>3 then return end
  if abs(s.panel.angle or 99)>15 then return end
  local reason
  car,reason=stageRival(a,o)
  if not car then a.dnf=reason;return end
 end
 if o~=a.opposite then a.dnf="Lanes changed";return end
 if a.dnf or a.retired or a.parked then return end
 local clock=s.clock or -1
 -- Bracket handicap: the rival's own green is offset by the dial difference.
 -- Its reaction and elapsed time are measured from that green, like yours.
 local delay=a.other.delay or 0
 if a.other.et then
  if (a.shutdown or 0)>8 then return end
  if a.nextInput and clock<a.nextInput then return end
  local _,dx,_,angle,speed=shadetree_strip.axle(car,o)
  if dx then commandRival(a,car,dx,angle,speed,clock,true) end
  return
 end
 if not a.launched then
  if not s.lane or clock<delay+a.driver[4] then return end
  local _,dx,y,angle=shadetree_strip.axle(car,o)
  if not y or abs(y)>1 or abs(dx)>1 or abs(angle)>8 then a.dnf="AI staging interrupted";return end
  a.beam,a.lastY,a.lastT=y+.178,y,clock
  if not clearLane(a,o) then a.dnf="Opposite lane occupied";return end
  launchRival(a,car)
  return
 end
 local _,x,y,angle,speed=shadetree_strip.axle(car,o)
 if not y then return end
 if abs(x)>3.95 or y< -4 then
  if log then log("W","ShadetreeLane",fmt("lane deviation x %.2f, y %.2f at %.3f",x,y,clock)) end
  a.dnf="AI out of lane";return
 end
 if not a.beam then
  a.beam=y+.178
  a.lastY,a.lastT=y,clock
 end
 local function crossing(at)
  if a.lastY<at and y>=at then return round(a.lastT+(clock-a.lastT)*(at-a.lastY)/(y-a.lastY)) end
 end
 a.leave=a.leave or crossing(a.beam)
 if a.leave then a.other.rt=round(a.leave-delay) end
 -- The other half of the slip: the same beams your lane is timed at.
 if a.leave then
  local got=a.other.splits183 or {}
  a.other.splits183=got
  for k,m in pairs({feet60=18.288,ft330=100.584,eighth=201.168,ft1000=304.8}) do
   local at=not got[k] and crossing(a.beam+m)
   if at then got[k]=round(at-a.leave);if k=="eighth" then got.eighthSpeed=round(speed/.44704,2) end end
  end
  a.trap183=a.trap183 or crossing(a.beam+402.336-20.1168)
 end
 local finish=crossing(a.beam+402.336)
 if finish and a.leave then
  local trap=a.trap183 and finish>a.trap183 and 20.1168/(finish-a.trap183)
  a.other.et=round(finish-a.leave);a.other.mph=round((trap or speed)/.44704,2)
 end
 commandRival(a,car,x,angle,speed,clock,a.other.et~=nil)
 a.lastY,a.lastT=y,clock
 a.gap=round(y-a.beam-(s.panel.distance or 0),1)
 if clock>35+max(0,delay) or not a.leave and clock>8+max(0,delay) then a.dnf="AI did not finish" end
end
-- Borrow only an unused native limiter. Never cancel another controller's
-- launch strategy or alter the normal engine redline.
local function limit(a,on)
 if not a or not a.launch or a.launch==0 or (not not a.limited)==on then return end
 local car=be:getPlayerVehicle(0)
 if not car or car:getID()~=a.id then car=scenetree and scenetree.findObjectById(a.id) end
 if not car then return end
 car:queueLuaCommand(fmt([[
local e=powertrain.getDevice("mainEngine")
if e and e.setTempRevLimiter and e.resetTempRevLimiter then
 if %s then
  if not e.isTempRevLimiterActive then
   e.stgTwoStep=%d*math.pi/30
   e:setTempRevLimiter(e.stgTwoStep)
  end
 else
  if e.stgTwoStep and e.tempRevLimiterAV==e.stgTwoStep then e:resetTempRevLimiter() end
  e.stgTwoStep=nil
 end
end]],tostring(on),a.launch))
 a.limited=on
end
function M.cancel()
 ctx.pit290=nil
 local ending=active
 active=nil
 limit(ending,false)
 if ending and ending.gates then
  if ending.c900 and shadetree_circuit900 then
   -- Log the track day only into the record that is still bound and idle.
   local own=ending.d==ctx.d and ending.id==ctx.id and not ctx.busy and ctx.persist
   local card=shadetree_circuit900.stop(own and ending.d or nil,own or nil)
   if card then
    require("stgSay193").say(fmt("Track day   /   %d laps, %d clean   /   best %s",card.laps,card.clean,shadetree_circuit900.time(card.best)),6,"stgStrip")
   end
  end
  if shadetree_trackheat900 then shadetree_trackheat900.reset() end
 end
 releaseRival(ending)
 remove("tower900");remove("leftTower130")
 remove("paddock700");remove("pit130");remove("burnout130")
 remove("raceGhost");remove("timing500");remove("westline600")
 if display then emit(nil) end
end
function M.enabled() return active~=nil end
-- Extra amber time on the player's tree when a slower-dialed rival must leave first.
function M.lead() return active and active.lead or 0 end
function M.liveTree() return active and active.physical or false end
function M.status() return display end
local function transaction(a,r,row,fee,refund)
 if a.d~=ctx.d or a.id~=ctx.id or ctx.busy then return false end
 local b=a.d.business
 local cash,rep,journal,old=b.cash,b.rep500,b.journal,b.racing500
 local amount=b.economy and (refund or row and row.payout or -fee) or 0
 if cash+amount<0 or cash+amount>2147483647 then return false end
 b.racing500=r
 if amount~=0 then
  b.cash=cash+amount
  local j={{name=a.event[1]..(refund and " refund" or row and " purse" or " entry"),spec=fmt("%+d USD   /   %s",amount,a.gates and "West Coast" or "Alder"),tip=os.date("%b %d   %H:%M").."   ·   $"..b.cash.." on account"}}
  for i=1,min(39,#journal) do j[i+1]=journal[i] end
  b.journal=j
 end
 if row and row.win and b.economy and (a.mode~=19 or row.bonus) then b.rep500=(rep or 0)+min(10,a.mode) end
 -- A first win over each local takes the part they put up, in this same save.
 local undo098
 if row and row.win and row.physical and not row.ticket and b.economy and a.mode>=19 and a.mode<=25
  and not beaten098(old or {earned={},drivers={},runs={}})(a.mode) then
  undo098=rival098.hold(a.d)
  row.prize098=rival098.pay(a.d,a.mode) or nil
 end
 local friday=b.friday220
 if row and shadetree_friday220 then shadetree_friday220.advance(a.d,row) end
 local prior=b.speed340
 local brief=row and shadetree_speedshop340 and shadetree_speedshop340.result(a.d,row)
 if brief then row.result=row.result.."   /   "..brief end
 local ok,saved=pcall(ctx.persist,a.d)
 if ok and saved then return true end
 if undo098 then undo098() end
 b.speed340=prior
 b.friday220=friday
 b.cash,b.rep500,b.journal,b.racing500=cash,rep,journal,old
 return false
end
-- Capture plain values at the pass, independent of later workshop changes.
local function snapshot(d,c)
 local p=d.performance or {}
 local r=d.vehicle600 and d.vehicle600.running
 local t=r and r.track or {}
 local e=d.catalog900 or {}
 local s={Axle=c.ratio and fmt("%.2f",c.ratio/100),Converter=c.converter,Transmission=c.gearbox,
  ["Rear psi"]=c.psi[3],["Front psi"]=c.psi[1],["Rear wheel"]=c.wheels[3],
  ["Shift rpm"]=(t.shift or 0)>0 and 3500+t.shift or "Auto",
  ["Launch rpm"]=t.own and t.own.twoStep and t.launch or "Off",
  Cam=d.top and d.top.cam,Intake=e.intake,Induction=e.carb==11 and "EFI" or e.carb,
  Radiator=d.systems and d.systems.fitted and d.systems.fitted.radiator}
 local ok,x=pcall(function() return shadetree_catalog900.spec(d) end)
 if ok and x then s.Intake=x.intakeName;s.Induction=x.carb end
 local valid,eng=pcall(function() return shadetree_engineering.report(d) end)
 if valid and eng then s.Cam=eng.camName;s.Heads=eng.headName end
 if d.bottom and d.bottom.bore and d.bottom.stroke then s.Displacement=fmt("%.1f ci",math.pi*2*d.bottom.bore^2*d.bottom.stroke) end
 if d.spark then s["Base timing"]=d.spark.timing end
 if d.tune then s["Advance"]=d.tune.mechanical;s["Rev limit"]=d.tune.limit end
 if r and r.fit then s["Rear tire"]=r.fit["t3"..c.wheels[3]] or 1 end
 for _,item in ipairs(shadetree_undercar and shadetree_undercar.items or {}) do
  if item.k=="converter" and item.id==c.converter then s.Converter=item.name end
  if item.k=="gearbox" and item.id==c.gearbox then s.Transmission=item.name end
  if item.k=="rear" and item.id==c.wheels[3] then s["Rear wheel"]=item.name end
 end
 if e.carb==11 and e.efi then
  local on=e.efi.on or {}
  s["Rail target"]=e.efi.pressure
  if e.efi.fuel then s["WOT target"]=e.efi.fuel[3] end
  s.Pump=on.efiRacePump and "Race" or "Street"
  s.Injectors=on.efiRacePack and "Race" or "Street"
 end
 if turboSize(d)>0 then
  s.Turbo=turboSize(d).." mm"
  s.Gate=shadetree_turbo130.target(d).." psi"
  for i=1,4 do local n=t["cap"..i] or 0;if n>0 then s["Gear "..i.." cap"]=(3+n).." psi" end end
 end
 for i=1,3 do local n=t["up"..i] or 0;if n>0 then s[i.."–"..(i+1).." rpm"]=3500+n end end
 if p.roots and p.roots.size>0 then s.Blower=({"6-71","8-71","177"})[p.roots.size];s.Pulleys=p.roots.crank.."/"..p.roots.upper end
 if p.plate then
  local n=p.n120
  local jet={50,75,100,150}
  s.Nitrous=(p.armed and "Armed" or "Off").." · "..jet[p.jet].."/"..jet[p.fuel]
  if p.twin196 and p.roots and p.roots.size>0 and p.roots.size~=3 then s.Nitrous=s.Nitrous.." + "..jet[p.jet2 or 1].."/"..jet[p.fuel2 or 1] end
  s.Retard=p.retard
  s.Activation=p.auto and "WOT" or "Button"
  if n and n.prog then s.Ramp=fmt("%d%% / %.1f s",10*n.start,n.ramp/10) end
 end
 return s
end
local function save(a,row)
 local prev=state(a.d)
 local r={alder130=prev.alder130,mode=prev.mode,dial=prev.dial,entries=prev.entries,best=prev.best,runs={row},cups=prev.cups,exhibition=prev.exhibition,shift=prev.shift,launch=prev.launch,b900=a.nextB900 or prev.b900}
 if row.qualifying and row.qualTime and (not prev.cups or not prev.cups[a.course] or row.qualTime<prev.cups[a.course]) then
  r.cups={};for k,v in pairs(prev.cups or {}) do r.cups[k]=v end
  r.cups[a.course]=row.qualTime
 end
 if a.mode==19 and row.win and a.d.business.economy then r.exhibition=true end
 row.date,row.build,row.course,row.buildId=os.date("%Y-%m-%d %H:%M:%S"),a.build,a.course,a.key
 row.event,row.samples=a.event[1],a.samples
 row.kg,row.whp,row.pullDate=a.kg,a.whp,a.pullDate
 row.launch160,row.shift160=a.launch,a.shift
 local c=a.d.business.car500
 if c then
  row.spec2000=snapshot(a.d,c)
  row.setup={gearbox=c.gearbox,diff=c.diff,ratio=c.ratio,front=c.wheels[1],rear=c.wheels[3],frontPsi=c.psi[1],rearPsi=c.psi[3]}
  local blower=a.d.performance and a.d.performance.roots
  if blower and blower.size>0 then
   row.setup.blower=blower.size;row.setup.crank=blower.crank;row.setup.upper=blower.upper
  end
 end
 row.elapsed=round(row.elapsed)
 local pb=r.best[a.key]
 row.previous=pb and pb.elapsed
 if row.valid and (not pb or row.elapsed<pb.elapsed) then
  row.pb=true
  r.best={};for k,v in pairs(prev.best) do r.best[k]=v end
  r.best[a.key]={elapsed=row.elapsed,splits=row.splits}
 end
 if row.kind=="drag" then settle130(a,row,r,prev) end
 for i=1,min(#prev.runs,23) do
  local old=prev.runs[i]
  if i>=6 and #old.samples>0 then
   local small={};for k,v in pairs(old) do if k~="samples" then small[k]=v end end
   small.samples={};old=small
  end
  r.runs[i+1]=old
 end
 return transaction(a,r,row,0)
end
-- Request native wheel telemetry only while a timing session is open. This does
-- not replace the braking or tire model. Invalid telemetry never enters JSON.
local probe=[[
local e=electrics.values
local temp,eff,spin,off=0,1,0,0
local materials=particles and particles.getMaterialsParticlesTable and particles.getMaterialsParticlesTable() or {}
local loose={GRASS=true,GRAVEL=true,DIRT=true,DIRT_DUSTY=true,SAND=true,MUD=true}
for _,w in pairs(wheels.wheels) do
 local mat=materials[w.contactMaterialID1==4 and w.contactMaterialID2 or w.contactMaterialID1]
 if mat and loose[mat.name] then off=off+1 end
 temp=math.max(temp,w.brakeSurfaceTemperature or 0)
 eff=math.min(eff,w.brakeThermalEfficiency or 1)
 if w.isPropulsed then spin=math.max(spin,math.abs(w.angularVelocity or 0)*(w.radius or 0)) end
end
obj:queueGameEngineLua(string.format("if shadetree_racing then shadetree_racing.telemetry(%d,%.1f,%.2f,%.1f,%.2f,%d,%.1f,%d,%.2f) end",obj:getID(),temp,100*(1-eff),spin/.44704,e.throttle or 0,e.gearIndex or 0,e.rpm or 0,off,e.brake or 0))
]]
function M.telemetry(id,temp,fade,spin,throttle,gear,rpm,off,pedal)
 if not active or active.id~=id then return end
 if number(temp,-100,5000) and number(fade,0,110) and number(spin,0,3000) and number(throttle,0,2) and number(gear,-2,20) and number(rpm,0,50000) then
  active.tele={off=off or 0,brake=temp,fade=fade,spin=spin,throttle=throttle,gear=gear,rpm=rpm,pedal=number(pedal,0,1) and pedal or 0}
  active.teleAge=0
 end
end
local function sample(a,t,mph,distance,force)
 local e=a.tele or {}
 local h=ctx.reading or {}
 local s={t=round(t),mph=round(mph,1),distance=round(distance,2),slip=round(max(0,(e.spin or 0)-mph),1),
  brake=e.brake or 0,fade=e.fade or 0,gear=e.gear or 0,throttle=e.throttle or 0,rpm=e.rpm or h.rpm or 0,
  oilTemp=h.oilTemp or 0,coolantTemp=h.coolantTemp or 0,psi=h.psi or 0,wear=h.wear or 0}
 a.live=s
 if t<0 then return end
 local list=a.samples
 local last=list[#list]
 local gap=a.interval or .15
 if not a.gates and not a.interval then gap=distance<18.288 and .055 or .115 end
 if not force and last and t<last.t+gap and last.gear==s.gear then return end
 -- Copy measured values only at acquisition time. Missing EFI data must
 -- not quietly substitute carb feed pressure or the bottle pressure.
 local kit=h.kit or {}
 local injected=a.d.catalog900 and a.d.catalog900.carb==11 and a.d.loc and a.d.loc.quad==0
 local ecu=injected and shadetree_efi120 and shadetree_efi120.reading130 and shadetree_efi120.reading130(a.d)
 local fuel=h.fuelPsi
 if injected then fuel=ecu and ecu.psi end
 if ecu and number(ecu.duty,0,100) then s.duty=round(ecu.duty,1) end
 if ecu and number(ecu.target,.5,2) then s.target=round(ecu.target,3) end
 if kit.lambda and number(kit.knock,0,1) then s.knock=round(100*kit.knock,1) end
 if a.d.performance and a.d.performance.plate and kit.lambda and number(kit.hp,0,500) then s.shot=round(kit.hp,1) end
 -- ECU measures the injected mixture. Active wet enrichment changes
 -- the final mixture downstream of that reading.
 local mix=(s.shot and s.shot>0 and kit.lambda) or (ecu and ecu.lambda) or kit.lambda
 if number(fuel,0,150) then s.fuelPsi=round(fuel,2) end
 if number(mix,.1,3) then s.lambda=round(mix,3) end
 local turbo=turboSize(a.d)>0 and shadetree_turbo130.reading and shadetree_turbo130.reading(a.d)
 local charge=turbo or kit.roots and kit.lambda and kit
 if charge and number(charge.iat,-100,2000) then
  local boost=turbo and turbo.psi or kit.boost
  if number(boost,0,150) then s.boost=round(boost,2);s.iat=round(charge.iat,1) end
 end
 if ecu and s.fuelPsi and s.boost then s.differential=round(s.fuelPsi-s.boost,1) end
 if #list>=240 then
  local small={}
  for i=1,#list,2 do small[#small+1]=list[i] end
  a.interval=(a.interval or .15)*2
  a.samples=small;list=small
 end
 if force and last and last.t==s.t then list[#list]=s else list[#list+1]=s end
 a.peak=max(a.peak or 0,s.mph)
end
local function vector(v,to)
 local delta=to-v:getPosition()
 local forward=v:getDirectionVector()
 return round(delta:length(),1),round(math.atan2(delta.x*forward.y-delta.y*forward.x,delta:dot(forward))*180/math.pi,1)
end
local function marker(pos,name)
 if debugDrawer then
  debugDrawer:drawTextAdvanced(pos+vec3(0,0,2.7),name,ColorF(1,.83,.56,1),true,false,ColorI(10,23,29,210))
 end
end
local function course(id)
 local data=jsonReadFile("gameplay/missions/west_coast_usa/timeTrial/"..id.."/race.race.json")
 if not data or not data.pathnodes or not data.segments then return end
 local gates,nodes,links={},{},{}
 for _,n in ipairs(data.pathnodes) do nodes[n.oldId]=n end
 for _,s in ipairs(data.segments) do links[s.from]=s.to end
 local k=data.startNode
 for i=1,#data.pathnodes do
  local n=nodes[k]
  if not n or not n.normal or not n.pos then return end
  gates[i]={pos=point(n.pos),normal=point(n.normal),radius=n.radius or 10}
  k=links[k]
 end
 if #gates>3 and k==data.startNode then return gates end
end
-- The numbered gates alone can point across the infield. Resolve the real
-- map centerline for the tiny track diagram and a look-ahead steering arrow.
-- Missing/changed geometry falls back to gate-only navigation.
local roadCache={}
local function line600(course)
 if not readFile or not jsonDecode then return end
 local text=readFile("levels/west_coast_usa/main/MissionGroup/AIWaypointsGroup/items.level.json")
 if not text then return end
 local outer,inner
 for line in text:gmatch("[^\r\n]+") do
  if line:find("064a5d03-61d1-4ed7-9136-905b40928f01",1,true) then outer=jsonDecode(line).nodes end
  if line:find("508f2c7b-019c-4ec0-a76b-65395579e560",1,true) then inner=jsonDecode(line).nodes end
 end
 if not outer or not inner or #outer~=170 or #inner~=84 then return end
 local path={}
 local function add(nodes,i,j)
  for k=i,j do path[#path+1]=point(nodes[k]) end
 end
 if course=="016-Short" then add(outer,1,7);add(inner,1,84);add(outer,127,169)
 else add(outer,1,169) end
 local x1,x2,y1,y2=1e6,-1e6,1e6,-1e6
 for _,p in ipairs(path) do x1=min(x1,p.x);x2=max(x2,p.x);y1=min(y1,p.y);y2=max(y2,p.y) end
 local scale=min(130/(x2-x1),96/(y2-y1))
 local function project(p)
  return round((p.x-(x1+x2)*.5)*scale+70,1),round(((y1+y2)*.5-p.y)*scale+53,1)
 end
 local points={}
 for i,p in ipairs(path) do points[i]=fmt("%.1f,%.1f",project(p)) end
 return {points=table.concat(points," "),project=project,path=path}
end
local function diagram(v,road,gate)
 if not road then return end
 local pos=v:getPosition()
 local path=road.path
 local x,y=road.project(pos)
 local gx,gy=road.project(gate.pos)
 local mark={points=road.points,x=x,y=y,gx=gx,gy=gy}
 local best,index,p=18
 for i,start in ipairs(path) do
  if abs(start.x-pos.x)+abs(start.y-pos.y)<245 then
   local leg=path[i%#path+1]-start
   local projection=start+leg*min(1,max(0,(pos-start):dot(leg)/max(.001,leg:dot(leg))))
   local d=(projection-pos):length()
   if d<best then best,index,p=d,i,projection end
  end
 end
 if not index then return mark end
 local ahead=15+v:getVelocity():length()*.9
 for i=index,index+8 do
  local endPoint=path[i%#path+1]
  local leg=endPoint-p
  local span=leg:length()
  if span>ahead then
   local _,heading=vector(v,p+leg*(ahead/span))
   return mark,heading
  end
  ahead=ahead-span;p=endPoint
 end
 return mark
end
local function start(v,r,plan)
 local e=events[r.mode]
 local route=not plan and e[5] or "Alder"
 local a={id=ctx.id,d=ctx.d,build=ctx.build,mode=r.mode,event=e,course=route,samples={},refresh=1}
 a.launch,a.shift=r.launch or 0,r.shift or 0
 a.key=key(ctx.d,ctx.build,route)
 a.pb=r.best[a.key]
 if shadetree_scale160 then shadetree_scale160.request(v,a) end
 if route=="Alder" and shadetree_rollers and shadetree_rollers.history then
  for _,pull in ipairs(shadetree_rollers.history()) do
   if pull.setup160==a.key then a.whp=pull.peakHP;a.pullDate=pull.date;break end
  end
 end
 if plan then
  -- Live bracket program heat. The ticket is unique and settles exactly once.
  a.event,a.mode,a.b900,a.ticket={plan.title,plan.fee,plan.purse},plan.rep,plan,r.b900.seq+1
  a.physical,a.driver,a.lead=true,plan.driver,plan.lead
  a.us=plan.bracket and r.dial or nil
  a.other={name=plan.rival,dial=plan.dial,delay=plan.delay}
 elseif e[5] then
  a.gates=course(route)
  if not roadCache[route] then
   local ok,road=pcall(line600,route)
   if ok and road then roadCache[route]=road end
  end
  a.road=roadCache[route]
  if not a.gates then return nil,"Track layout unavailable." end
  a.previous=v:getPosition()
  a.laps,a.next,a.timer=0,1,0
  a.qual=r.mode==17 or r.mode==18
  a.c900=shadetree_circuit900 and shadetree_circuit900.begin(ctx.d,route,#a.gates,ctx.build) or nil
  if shadetree_trackheat900 then shadetree_trackheat900.reset() end
 elseif rivals[r.mode] then
  a.physical=true
  a.driver=r.mode==19 and wesCar(wesBook(r)) or rivals[r.mode]
  a.other={name=a.driver[1],delay=0}
 elseif r.mode~=1 then
  local bracket=r.mode==2 or r.mode==16
  local skill=bracket and (r.mode==16 and 4 or 2) or r.mode-2
  local dial=bracket and max(6.8,r.dial-round(.4+math.random()*.8,2)) or nil
  a.us=bracket and r.dial or nil
  a.other={name=dial and ({"Mara","Wes","Lenny","Sal"})[1+((r.entries or 0)%4)] or e[1],dial=dial,
   delay=dial and round(r.dial-dial) or 0,rt=round(.055+math.random()*(.36-.045*skill)),
   et=round((dial or e[4])+(math.random()-.30)*(.26-.027*skill))}
 end
 return a
end
-- The same scenery that surrounds an armed heat should lead you to the
-- starting line. Only our own noncolliding meshes are placed on approach.
local function dressAlder(right)
 if not objects.paddock700 then
  local f=vec3(.81,.586,0)
  move("paddock700",vec3(-194.82896,-150.52667,119.38419)-vec3(f.y,-f.x,0)*8+f*14,f)
  move("timing500",point(boothXYZ),vec3(-1,0,0))
 end
 if right and not objects.pit130 then
  move("pit130",right.origin+right.right*14-right.f*31-vec3(0,0,.091),right.f)
  move("burnout130",right.origin,right.f)
 end
end
-- Once you've beaten Wes, one eligible local can call you out in person.
-- A loss keeps the same rival on deck. Class rules are checked again at arm
-- and check-in. No cash or rep changes hands for just visiting the lanes.
local function callout(d,r,b)
 if wesBook(r).w==0 then return end
 local wins=record130(r).drivers
 for i=20,25 do
  local name,entry=rivals[i][1],events[i]
  if (not wins[name] or wins[name].w==0) and (not b.economy or b.cash>=entry[2]) and M.class(d,i) then
   return {id=i,name=name,fee=b.economy and entry[2] or 0,purse=b.economy and entry[3] or 0}
  end
 end
end
-- Let a returning car try another heat without dismissing the slip
-- first. Never interrupt a ticket, a qualification or a run awaiting the AI.
function M.visit290(v,right,where)
 if active and not (active.finished and active.s) then return end
 if not right or not ctx.d or ctx.id~=v:getID() or ctx.busy or not ctx.build then
  if not active and objects.paddock700 then M.cancel() end
  return
 end
 dressAlder(right)
 ctx.pit290=right
 if not where then return end
 local r,b=state(ctx.d)
 if r.b900 and r.b900.pending then return {where=where,pending=true} end
 local score=wesBook(r)
 local _,car=wesCar(score)
 local latest
 for _,row in ipairs(r.runs) do
  if row.valid and row.kind=="drag" then latest=row;break end
 end
 local note=latest and fmt("Last pass  %.3f s  ·  %.1f mph",latest.elapsed,latest.mph) or
  "Start solo. Creep into both beams, hold still and leave on green."
 local selected
 if r.b900 and r.b900.pick then
  local plan=shadetree_bracket900 and shadetree_bracket900.plan(r.b900,r.dial,r.runs,b.economy)
  selected=plan and (plan.title..(b.economy and fmt("  ·  $%d",plan.fee) or "")) or "Bracket program"
 elseif not events[r.mode][5] and r.mode~=1 and r.mode~=19 then
  selected=events[r.mode][1]..(b.economy and fmt("  ·  $%d",events[r.mode][2]) or "")
 end
 local seen=score.w+score.l>0
 local challenge=callout(ctx.d,r,b)
 local g=M.rival098(ctx.d)
 local goal=g and g.id and not g.rule and fmt("To beat  %s  ·  %.1f s%s",g.name,g.target,g.prize and "  ·  "..g.prize or "") or nil
 return {where=where,goal=goal,night=friday(ctx.d),note=note,car=car,selected=not active and selected or nil,challenge=challenge,
  record=seen and fmt("You %d – %d Wes",score.w,score.l) or nil,talk=(M.talk(ctx.d) or {}).text,
  bonus=b.economy and not r.exhibition and 175 or nil}
end
local function printSlip(v,r)
 if (v:getPosition()-point(boothXYZ)):length()>10 or v:getVelocity():length()>1 then return false end
 for _,row in ipairs(r.runs) do
  if row.kind=="drag" then
   local slip={kind="slip"}
   for k,val in pairs(row) do if k~="samples" and k~="kind" then slip[k]=val end end
   move("timing500",point(boothXYZ),vec3(-1,0,0))
   active={id=ctx.id,d=ctx.d,slip=true}
   emit(slip)
   return true
  end
 end
 return false
end
function M.toggle(v,quick)
 if active then M.cancel();return true end
 if not ctx.d or ctx.id~=v:getID() then return false end -- preserve legacy solo timer
 local r,b=state(ctx.d)
 if ctx.busy or not ctx.build then require("stgSay193").say("Close shop and install a running build first.",4,"stgStrip");return true end
 if quick then
  -- A walk-up pass never changes the laptop selection or consumes its ticket.
  if r.b900 and r.b900.pending then return true end
  if quick~=1 and quick~=19 then
   local c=callout(ctx.d,r,b)
   if not c or quick~=c.id then return true end
  end
  local single={}
  for k,value in pairs(r) do single[k]=value end
  single.mode,single.b900=quick,nil
  r=single
 elseif printSlip(v,r) then return true end
 local plan
 if shadetree_bracket900 and r.b900 then
  -- A heat left staged by a reset or withdrawal is settled as a loss first.
  if r.b900.pending then
   local nextState={}
   for k,val in pairs(r) do nextState[k]=val end
   local n,note=shadetree_bracket900.forfeit(r.b900)
   nextState.b900=n
   if not transaction({d=ctx.d,id=ctx.id,event={"Bracket"}},nextState,nil,0) then require("stgSay193").say("Bracket record not saved.",4,"stgStrip");return true end
   require("stgSay193").say(note,5,"stgStrip")
   r=state(ctx.d)
  end
  if r.b900.pick then
   local why
   plan,why=shadetree_bracket900.plan(r.b900,r.dial,r.runs,b.economy)
   if not plan then require("stgSay193").say(why,5,"stgStrip");return true end
   if b.economy and b.cash<plan.fee then require("stgSay193").say("Entry exceeds cash on hand. Pick Test & tune.",4,"stgStrip");return true end
  end
 end
 if not plan then
  if b.economy and b.cash<events[r.mode][2] then require("stgSay193").say("Entry exceeds cash on hand. Pick Test & tune.",4,"stgStrip");return true end
  if r.mode==16 and not friday(ctx.d) then
   require("stgSay193").say("Friday lights opens Fri 18:00. Pick Local bracket for anytime racing.",5,"stgStrip");return true
  end
  local ok,rule=M.class(ctx.d,r.mode)
  if not ok then require("stgSay193").say(rule,6,"stgStrip");return true end
 end
 -- Selecting a paid race at the laptop authorizes one entry only. A saved
 -- selection, repeat or reset must be confirmed before the timer can arm.
 local fee=plan and plan.fee or events[r.mode][2]
 if not quick and b.economy and fee>0 and (plan or not events[r.mode][5]) then
  local pick=plan and r.b900.pick
  local intent=ctx.intent290
  local fresh=intent and intent.d==ctx.d and (pick and intent.pick==pick or not pick and intent.mode==r.mode)
  if not fresh or intent.untilTime and os.time()>intent.untilTime then
   ctx.intent290={d=ctx.d,pick=pick,mode=not pick and r.mode or nil,untilTime=os.time()+8}
   require("stgSay193").say(fmt("%s  /  $%d at staging. Press Ctrl Shift J again within 8 s to enter, or choose Free pass at the line.",plan and plan.title or events[r.mode][1],fee),8,"stgStrip")
   return true
  end
 end
 local a,msg=start(v,r,plan)
 if not a then require("stgSay193").say(msg,4,"stgStrip");return true end
 active=a
 ctx.intent290=nil
 if a.gates then
  if a.qual then move("westline600",a.gates[1].pos,vec3(-1,0,0)) end
  return true
 end
 dressAlder()
 return false -- let strip.lua arm its real timing beams
end
function M.checkin(a)
 if a.paid then return true end
 local r,b=state(a.d)
 if not a.b900 and not M.class(a.d,a.mode) then return false end
 local fee=a.event[2]
 -- Bracket program heats always save a pending ticket at staging, even when free.
 if fee>0 and b.economy or a.b900 then
  local paying=fee>0 and b.economy
  local nextState={alder130=r.alder130,mode=r.mode,dial=r.dial,best=r.best,runs=r.runs,entries=r.entries+(paying and 1 or 0),cups=r.cups,exhibition=r.exhibition,shift=r.shift,launch=r.launch,b900=r.b900}
  if a.b900 then nextState.b900=shadetree_bracket900.stage(r.b900,a) end
  if not transaction(a,nextState,nil,paying and fee or 0) then return false end
  if paying then a.entry=fee end
 end
 a.paid=true
 return true
end
-- Loss of an opponent or its lane is a technical stoppage. Return only the
-- actual entry. A player foul, manual cancellation or reset still forfeits it.
local function stopHeat(a)
 local refund=a.entry and a.entry>0 and a.entry
 if not a.paid or not refund and not a.b900 or a.unstaged then return end
 local prev=state(a.d)
 local nextState={}
 for k,v in pairs(prev) do nextState[k]=v end
 if refund then nextState.entries=max(0,prev.entries-1) end
 if a.b900 then nextState.b900=shadetree_bracket900.unstage(prev.b900,a) end
 if transaction(a,nextState,nil,0,refund or nil) then
  a.paid,a.unstaged=false,true
  if refund then a.dnf=a.dnf.."  /  Entry refunded" end
 else
  a.dnf=a.dnf..(refund and "  /  Refund save failed" or "  /  Heat not saved")
 end
end
local function finishDrag(a,p)
 local o=a.other
 local t={kind="drag",elapsed=p.quarter or p.elapsed or 0,mph=p.quarterSpeed or p.mph or 0,valid=p.state=="results",
  lane=p.lane,opponent=o and o.name,dial=a.us,otherDial=o and o.dial,otherRT=o and o.rt,otherET=o and o.et,
  entry=a.d.business.economy and a.paid and a.event[2] or 0,payout=0}
 for _,k in ipairs({"rt","feet60","feet60Speed","ft330","ft330Speed","eighth","eighthSpeed","ft1000","ft1000Speed","quarter","quarterSpeed","lineMph","mph60"}) do t[k]=p[k] and round(p[k]) end
 local last=a.samples and a.samples[#a.samples]
 if t.valid and last and number(last.gear,1,8) then t.finishGear=last.gear end
 if not t.valid then t.result=(p.message or "Foul"):match("^(.-)%s*/") or "Foul"
 elseif not o then t.result="Time trial"
 elseif a.dnf then stopHeat(a);t.entry=a.paid and t.entry or 0;t.result=a.dnf;t.valid=false
 else
  local win,reason,margin=M.judge(t.quarter,t.rt,a.us,o.et,o.rt,o.dial)
  t.win,t.reason,t.margin=win,reason,margin
  t.result=reason=="Dead heat" and reason or (win and "Win" or "Loss").."  /  "..reason
  if win and a.d.business.economy then t.payout=a.event[3] end
 end
 t.launch,t.shift,t.burnTime,t.rearTemp=a.launch,a.shift,round(a.burnTime or 0,1),a.startTemp
 t.launchHeat=a.startHeat
 if a.physical then t.physical=true;t.otherMPH=o.mph;t.otherSplits=t.valid and o.splits183 or nil end
 if a.mode==16 and t.valid and t.quarter>=a.us and round(t.quarter-a.us)<=.05 and a.d.business.economy then
  t.sponsor="Westline Fuel";t.bonus=80;t.payout=t.payout+t.bonus
 elseif a.mode==19 and t.win and not state(a.d).exhibition and a.d.business.economy then
  t.sponsor="Harbor Speed";t.bonus=175;t.payout=t.payout+t.bonus
 end
 -- The ticket settles inside the same save as the slip, so it can never pay twice.
 if a.b900 and not a.unstaged and not a.nextB900 then
  local n,pay,note=shadetree_bracket900.settle(state(a.d).b900,a,t,a.d.business.economy)
  a.nextB900,t.payout,t.ticket,t.bracket=n,pay,a.ticket,a.b900.kind
  t.result=t.result.."  /  "..note
 end
 if not save(a,t) then
  t.result="Save failed";t.payout=0;t.nextCar=nil
  t.bonus,t.milestones,t.award130,t.rivalRecord,t.pb,t.personalBest,t.prize098=nil,nil,nil,nil,nil,nil,nil
 end
 a.finished=t
end
local function pace(a,s,lanes)
 local other=a.other
 if not other or abs(s.y or 500)>800 then return end
 local lane=s.lane or (lanes[1].name==s.panel.lane and lanes[1] or lanes[2])
 local o=lane==lanes[1] and lanes[2] or lanes[1]
 if a.physical then return liveLane(a,s,o) end
 local t=max(0,(s.clock or -1.5)-other.delay-other.rt)
 local d=402.336*(min(t/other.et,1)^1.62)
 if t>other.et then
  local v=402.336*1.62/other.et
  local f=min(t-other.et,v/7)
  d=d+v*f-3.5*f*f
 end
 a.gap=round(d-(s.panel.distance or 0),1)
 if s.y and s.y>-45 then move("raceGhost",o.origin+o.f*(d-1.4),o.f) end
end
function M.drag(s,lanes,dt)
 local a=active
 if not a or a.gates or a.slip or a.id~=s.id or a.finished then return end
 if ctx.d~=a.d or ctx.id~=a.id or ctx.busy then M.cancel();return end
 local p=s.panel
 local endRun=p.state=="results" or p.state=="foul"
 if s.lane and not a.paid and not M.checkin(a) then
  p.state,p.message,p.light="foul","Entry not saved   /   Ctrl Shift J to clear",5
  M.cancel();return
 end
 a.s=s;a.lanes=lanes
 limit(a,(p.state=="stage" or p.state=="countdown") and p.light~=4)
 if p.state~="foul" then pace(a,s,lanes) end
 sample(a,p.rt and p.elapsed or -1,p.mph or 0,p.distance or 0,endRun)
 a.burn=p.state=="approach" and p.dy and p.dy>=-35 and p.dy<-3 and abs(p.dx)<3 and abs(p.angle)<18
 local roll=ctx.reading and ctx.reading.rolling
 local tires=roll and roll.temp
 if tires and number(tires[3],-100,400) and number(tires[4],-100,400) then
  a.rear=round((tires[3]+tires[4])*.5,1)
  if not p.rt then a.startTemp=a.rear end
  if not a.window then
   a.window={tread150(3,compound(a.d,3)) or tread150(3,1),tread150(4,compound(a.d,4)) or tread150(4,1)}
  end
  a.heat=(tires[3]<a.window[1].lo or tires[4]<a.window[2].lo) and "Cool" or "Ready"
  if tires[3]>a.window[1].hi or tires[4]>a.window[2].hi then a.heat="Hot" end
 end
 if not p.rt then a.startHeat=a.heat end
 if a.burn and a.live.slip>12 then a.burnTime=(a.burnTime or 0)+dt end
 if endRun then
  if not a.paid then M.cancel()
  elseif a.physical and p.state=="results" and not a.other.et and not a.dnf then a.waiting=true
  else finishDrag(a,p) end
 elseif a.dnf then
  stopHeat(a)
  p.state,p.light,p.message="foul",5,a.dnf.."   /   Ctrl Shift J to clear"
  M.cancel()
 end
end
-- A moving segment intersects a timing gate on a plane through the native
-- pathnode. Interpolate the crossing instead of quantizing to render frames.
local function intersect(g,p,q)
 local d0=(p-g.pos):dot(g.normal)
 local d1=(q-g.pos):dot(g.normal)
 if (d0<0)==(d1<0) then return end
 local f=d0/(d0-d1)
 local miss=(p+(q-p)*f-g.pos):length()
 if miss<=g.radius then return f,d1>d0 end
end
local function launchLap(a,t,dist)
 a.started=true
 a.timer,a.distance,a.next,a.splits,a.sectorStart=t,dist,2,{},0
 a.invalid,a.peak,a.samples,a.interval,a.offTime=nil,0,{},1,0
 if a.c900 then shadetree_circuit900.launch() end
end
local function completeLap(a,at)
 local valid=not a.invalid and #a.splits==2
 if valid then a.splits[3]=round(at-a.sectorStart) end
 local row={kind="lap",elapsed=at,mph=a.peak,splits=a.splits,valid=valid,payout=0,result=valid and "Clean lap" or a.invalid or "Missed gate"}
 if a.qual and a.laps<2 then
  row.attempt=a.laps+1
  row.entry=a.laps==0 and a.d.business.economy and a.event[2] or 0
  if valid then
   a.clean=(a.clean or 0)+1
   a.qualTime=min(a.qualTime or math.huge,round(at))
  end
  a.rank=rank(a.course,a.qualTime)
  if row.attempt==2 then
   row.qualifying,row.qualTime,row.rank=true,a.qualTime,a.rank
   row.win=a.rank==1
   row.result=a.rank and ("Qualified P"..a.rank.." of 8") or "No qualifying time"
   local share=({1,.65,.40})[a.rank] or 0
   if a.d.business.economy then
    row.payout=math.floor(a.event[3]*share)
    if a.clean==2 then row.sponsor="Westline Fuel";row.bonus=60;row.payout=row.payout+60 end
   end
  end
 end
 local saved=save(a,row)
 if not saved then row.result="Save failed";row.pb=false;row.payout=0;row.bonus=nil
 elseif row.pb then a.pb={elapsed=row.elapsed,splits=row.splits} end
 -- Time attack records only a lap whose slip committed; its own save follows.
 -- An unsaved lap is left open and discarded by the next launch or stop.
 if saved and a.c900 then shadetree_circuit900.lap(a.d,row,ctx.persist) end
 if row.qualifying then a.final={rank=a.rank,result=row.result,elapsed=a.qualTime,payout=row.payout,bonus=row.bonus,sponsor=row.sponsor} end
 a.last={elapsed=row.elapsed,valid=valid,result=row.result,pb=row.pb,splits=row.splits}
 a.laps=a.laps+1
end
function M.stepLap(a,dt,pos,speed)
 local prev=a.previous
 local traveled=(pos-prev):length()
 a.previous=pos
 if dt<=0 then return end
 if dt>.6 or traveled>max(1.5,dt*(max(speed,a.speed or speed)+7)+.6) then
  if a.started then a.invalid="Lap interrupted";a.timer=a.timer+dt end
  a.speed=speed
  return
 end
 a.speed=speed
 if a.started then
  a.offTime=(a.tele and a.tele.off==4 and speed>3) and ((a.offTime or 0)+dt) or 0
  if a.offTime>.35 then a.invalid=a.invalid or "Four wheels off" end
 end
 for i,g in ipairs(a.gates) do
  local fraction,forward=intersect(g,prev,pos)
  if fraction then
   local at=a.timer+dt*fraction
   if not forward then
    if a.started then a.invalid="Wrong direction" end
   elseif i==1 then
    if a.started then
     if a.next~=1 then a.invalid=a.invalid or "Missed gate" end
     sample(a,at,speed/.44704,a.distance+traveled*fraction,true)
     completeLap(a,at)
    end
    if a.qual and not a.paid and not M.checkin(a) then
     a.final={result="Entry not saved",payout=0};return
    end
    if a.final then a.timer=at;return end
    launchLap(a,dt*(1-fraction),traveled*(1-fraction))
    sample(a,0,speed/.44704,0,true)
    return
   elseif a.started then
    if i~=a.next then a.invalid=a.invalid or "Missed gate" end
    a.next=i%#a.gates+1
    if a.c900 then shadetree_circuit900.gate(i,at) end
    if i==1+math.floor(#a.gates/3) or i==1+math.floor(2*#a.gates/3) then
     if #a.splits<2 then a.splits[#a.splits+1]=round(at-a.sectorStart);a.sectorStart=at end
    end
   end
  end
 end
 if a.started then
  a.timer,a.distance=a.timer+dt,a.distance+traveled
  if a.timer>1800 then a.started=nil;a.next=1;a.timer=0;a.invalid="Lap timeout" end
 end
 sample(a,a.started and a.timer or -1,speed/.44704,a.distance or 0)
end
-- Lateral g from the change of the car's own velocity across the frame,
-- projected on its flat right vector. Long frames or a reset/teleport jump
-- drop the reading to zero instead of feeding a spike or a stale corner.
local function lateral(a,v,dt)
 local vel=v:getVelocity()
 local prev=a.gv
 a.gv=vel
 if not prev or dt>.2 or (vel-prev):length()>dt*60+2 then a.lat=0;return 0 end
 local f=v:getDirectionVector()
 local h=math.sqrt(f.x*f.x+f.y*f.y)
 if h<.1 then return a.lat or 0 end
 local g=((vel.x-prev.x)*f.y-(vel.y-prev.y)*f.x)/h/dt/9.81
 a.lat=(a.lat or 0)+(max(-5,min(5,g))-(a.lat or 0))*min(1,dt/.15)
 return a.lat
end
local function oil(a,v,dt)
 if not shadetree_trackheat900 then return end
 local g=lateral(a,v,dt)
 a.teleAge=(a.teleAge or 99)+dt
 local e=a.teleAge<.5 and a.tele or {}
 local rpm=e.rpm or ctx.reading and ctx.reading.rpm or 0
 shadetree_trackheat900.tick(a.d,dt,g,rpm,e.pedal or 0,v:getVelocity():length())
end
local function circuit(a,v,dt)
 if not a.final then M.stepLap(a,dt,v:getPosition(),v:getVelocity():length()) end
 oil(a,v,dt)
 local timing=a.c900 and a.started and not a.final
 if timing then
  shadetree_circuit900.tick(v:getPosition(),a.timer)
  shadetree_circuit900.draw(v:getPosition())
 end
 local gate=a.gates[a.next]
 local range,bearing=vector(v,gate.pos)
 local label=a.next==1 and "START / FINISH" or "GATE "..a.next
 if not a.final and range<500 then
  marker(gate.pos,label)
  if debugDrawer and range<180 then
   local right=vec3(gate.normal.y,-gate.normal.x,0)
   for i=-1,1,2 do
    local p=gate.pos+right*(i*gate.radius)
    debugDrawer:drawCylinder(p,p+vec3(0,0,2.3),.08,ColorF(.2,.96,.73,.8))
   end
  end
 end
 if a.refresh>=.09 then
  local map,heading=diagram(v,a.road,gate)
  emit({kind="lap",map=map,name=a.event[1],laps=a.laps,started=a.started,t=a.timer,next=a.next,count=#a.gates,label=not a.final and label or nil,
    qual=a.qual,rank=a.rank,qualTime=a.qualTime,final=a.final,target=a.qual and targets[a.course][3] or nil,
    range=range,bearing=heading or bearing,invalid=a.invalid,best=a.pb and a.pb.elapsed,last=a.last,live=a.live,splits=a.splits,
    circuit=a.c900 and shadetree_circuit900.hud(a.started and a.splits or nil) or nil})
  a.refresh=0
 end
end
-- A drive-through pit lane on the right apron. No forced repairs,
-- teleporting or extra buttons. Returning here after a pass recalls the slip.
local function pit130(a,v)
 local right=a.lanes[1].name=="Right" and a.lanes[1] or a.lanes[2]
 local rel=v:getPosition()-right.origin
 local x,y=rel:dot(right.right)-14,rel:dot(right.f)+31
 if abs(x)>2 or abs(y)>3.4 or abs(rel.z)>2 or v:getVelocity():length()>1 then return end
 local rec=state(a.d)
 local best=rec.best[a.key]
 local p={best=best and best.elapsed}
 for _,row in ipairs(rec.runs) do
  if row.valid and row.kind=="drag" then
   p.last,p.mph,p.sixty,p.tip=row.elapsed,row.mph,row.feet60,row.advice and row.advice[1]
   break
  end
 end
 for _,card in ipairs(M.awards130(a.d)) do
  if not card.earned then p.goal,p.reward=card.goal,card.reward;break end
 end
 return p
end
local function strip(a,v,dt)
 if shadetree_timing900 then shadetree_timing900.show(a,v,move) end
 local s=a.s
 if not s then return end
 if a.waiting then
  s.clock=s.clock+dt
  pace(a,s,a.lanes)
  if a.other.et or a.dnf or s.clock>36+max(0,a.other.delay or 0) then
   if not a.other.et then a.dnf=a.dnf or "AI did not finish" end
   a.waiting=nil;finishDrag(a,s.panel)
  end
 end
 local row=a.finished
 if row and a.physical and a.liveId and (not row.valid or (a.shutdown or 0)>9) then releaseRival(a) end
 local endRun=row and row.valid
 local label,pos
 if row then
  if endRun then
   a.shutdown=(a.shutdown or 0)+dt
   if a.shutdown<10 and not a.retired then s.clock=s.clock+dt;pace(a,s,a.lanes) else remove("raceGhost") end
   local right=a.lanes[1].name=="Right" and a.lanes[1] or a.lanes[2]
   local r=v:getPosition()-right.origin
   local x,y=r:dot(right.right),r:dot(right.f)
   -- Breaks in the painted-out wall are 593–614 m and 777–807 m
   -- from the right staging beam. The last exit turns around the far end.
   if y>360 and x<8 and y<614 and not a.exited then
    label,pos="Right exit",vec3(305,189,119.39)
   elseif y>360 and x<8 and y<807 and not a.exited then
    label,pos="Right exit",vec3(457,299,119.39)
   elseif y>=807 and x<8 and not a.exited then
    label,pos="Right exit",vec3(608,409,119.39)
   else
    a.exited=true
    label,pos="Return road",point(boothXYZ)
    if (pos-v:getPosition()):length()<45 then label="Timing booth" end
    local pit=right.origin+right.right*14-right.f*31
    if (pit-v:getPosition()):length()<9 then label,pos="Alder pits",pit end
   end
  end
 elseif not s.lane and s.panel.dy and (abs(s.panel.dy)>45 or abs(s.panel.dx)>8) then
  label,pos="Alder staging",a.lanes[1].origin
 end
 if pos then marker(pos,label) end
 if a.refresh>=.09 then
  local o=a.other
  local p={kind="drag",name=a.event[1],physical=a.physical,waiting=a.waiting,rivalId=a.liveId,aiRT=o and a.physical and o.rt or nil,aiET=o and a.physical and o.et or nil,dial=a.us,otherDial=o and o.dial,other=o and o.name,gap=a.gap,
   rpm=a.live and a.live.rpm,gear=a.live and a.live.gear,launch=a.limited and a.launch or nil,shift=a.shift,
   rear=a.rear,heat=a.heat,target=a.driver and a.driver[3],quote=a.driver and a.driver[6],
   burn=a.burn,burnTime=a.burnTime,slip=a.live and a.live.slip,phase=s.panel.state,quiet=s.panel.quiet,fee=a.d.business.economy and a.event[2] or 0}
  p.pit=pit130(a,v)
  if not row and not s.lane and s.panel.dy and abs(s.panel.dy)<36 and abs(s.panel.dx)<4 then
   p.align={x=s.panel.dx,y=s.panel.dy,yaw=s.panel.angle,pre=s.panel.pre,staged=s.panel.staged}
  end
  if not row and s.panel.state=="running" then
   p.sixty,p.eighth=s.panel.feet60,s.panel.eighth
  end
  a.slow183=a.slow183 or v:getVelocity():length()<=6.7056
  p.slow=a.slow183
  if a.waiting then p.quarter,p.quarterSpeed=s.panel.quarter,s.panel.quarterSpeed end
  if row then
   p.result,p.payout,p.margin=row.result,row.payout,row.margin
   p.valid,p.win,p.reason,p.lane,p.build=row.valid,row.win,row.reason,row.lane,row.build
   for _,k in ipairs({"feet60","ft330","eighth","eighthSpeed","ft1000","quarterSpeed","mph60","otherMPH","otherSplits"}) do p[k]=row[k] end
   p.best183=not row.personalBest and a.pb and number(a.pb.elapsed,.001,90) and a.pb.elapsed or nil
   p.unsaved=type(s.panel.message)=="string" and s.panel.message:find("not saved",1,true) and true or nil
   p.otherET,p.otherRT=row.otherET,row.otherRT
   p.nextCar,p.rt,p.quarter=row.nextCar,row.rt,row.quarter
   p.bonus,p.sponsor=row.bonus,row.sponsor
   p.milestones,p.award130,p.rivalRecord,p.personalBest=row.milestones,row.award130,row.rivalRecord,row.personalBest
   p.prize098,p.gap098=row.prize098,row.gap098
   if row.opponent=="Wes" and not row.ticket then p.talk=(M.talk(a.d) or {}).text end
   p.advice=v:getVelocity():length()<=6.7056 and row.advice or nil
  end
  if pos then
   p.label=label;p.range,p.bearing=vector(v,pos)
   p.collect=label=="Timing booth" and p.range<=10 and v:getVelocity():length()<=1
  end
  emit(p);a.refresh=0
 end
end
function M.onUpdate(_,dt)
 local a=active
 if not a then
  if ctx.pit290 and objects.pit130 and shadetree_timing900 and shadetree_timing900.pit290 then
   shadetree_timing900.pit290(ctx.pit290,be:getPlayerVehicle(0),ctx.d)
  end
  return
 end
 local v=be:getPlayerVehicle(0)
 if not v or a.id~=v:getID() or ctx.busy or a.d~=ctx.d or a.id~=ctx.id then M.cancel();return end
 if a.slip or dt<=0 then return end
 a.poll=(a.poll or 0)-dt
 if a.poll<=0 then v:queueLuaCommand(probe);a.poll=not a.gates and .045 or .12 end
 a.refresh=a.refresh+dt
 if a.gates then circuit(a,v,dt) else strip(a,v,dt) end
end
function M.collect()
 if not active or not display or not display.collect then return false end
 local v=be:getPlayerVehicle(0)
 if not v or active.id~=v:getID() or ctx.busy or active.d~=ctx.d then return false end
 local ending=active
 if not printSlip(v,state(ending.d)) then return false end
 releaseRival(ending)
 return true
end
function M.onVehicleResetted(id) if active and active.id==id then M.cancel() end end
M.onVehicleDestroyed=M.onVehicleResetted
function M.onClientEndMission() M.cancel();ctx={};roadCache={} end
M.onExtensionUnloaded=M.onClientEndMission
return M





