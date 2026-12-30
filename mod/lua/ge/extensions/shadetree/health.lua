-- Project wear uses percentage points lost, not remaining. The same packet
-- layout is decoded in stgCarb. Shelf entries are sparse, FIFO by SKU.
local M={}
local min,max,floor=math.min,math.max,math.floor
local function clip(x) return min(1,max(0,x)) end
local function loss(x) return clip((x-28)/72) end
local function int(n,u) return type(n)=="number" and n>=0 and n<=u and n%1==0 end
-- 1..8 rings, then pistons, bore walls, rod bearings, intake seats,
-- exhaust seats, springs, plugs, lifters. 73 cam, 74 chain, 75 mains,
-- 76 crank, 77 oil pump, 78 and 79 left and right gaskets.
local N=79
local function fresh(seed,condition)
 local h={rev=1,damage={},shelf={}}
 local v=math.max(1,floor(seed or 1)%2147483647)
 for i=1,N do
  v=v*16807%2147483647
  h.damage[i]=min(100,max(0,floor((100-(condition or 100))*(.72+.56*v/2147483647)+.5)))
 end
 return h
end
local clean=fresh()
local function data(d) return (d.health or clean).damage end
function M.new(d,seed,condition)
 d.health=fresh(seed,condition)
 return d.health
end
local function ensure(d) return d.health or M.new(d) end
local function bump(h) h.rev=h.rev%2147483646+1 end
local function list(t,n)
 if type(t)~="table" or #t~=n then return false end
 for i=1,n do if type(t[i])~="number" or not (t[i]>=0 and t[i]<=100) then return false end end
 for i in pairs(t) do if not int(i,n) or i==0 then return false end end
 return true
end
-- One independent beam per bore. The legacy 79 fields still track the
-- bearing shells, so replacing a shell cannot straighten the beam.
function M.bend056(d,i)
 local b=d.bottom
 return b and b.bend056 and b.bend056[i] or 0
end
function M.setBend056(d,i,w)
 local b=d.bottom
 if not b or not int(i,8) or i==0 or type(w)~="number" or not (w>=0 and w<=100) then return false end
 if w==0 and not b.bend056 then return true end
 b.bend056=b.bend056 or {0,0,0,0,0,0,0,0}
 b.bend056[i]=w
 return true
end
function M.overload056(d,dose)
 if type(dose)~="number" or not (dose>0 and dose<=15) then return false end
 -- Concentrate the overload on the weakest surviving rod first. Break
 -- ties by engine serial so one cylinder is not always the answer.
 local chosen,weak
 for n=0,7 do
  local i=((d.serial or 1)+n)%8+1
  local w=M.bend056(d,i)
  if d.bottom.piston[i] and w<100 and (not weak or w>weak) then chosen,weak=i,w end
 end
 if not chosen then return false end
 -- A beam that gives way does it with one heavy thud from the block.
 if weak<=43 and weak+dose>43 and Engine and Engine.Audio then
  pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5bang.wav",{volume=.46,pitch=.62})
 end
 return M.setBend056(d,chosen,min(100,weak+dose))
end
-- Beside its wear, a shell, crown or gasket keeps how much of it came from
-- the one thing that marks it for good: 25-32, 75 and 76 a dry oil film,
-- 9-16 a lean burn, 78 and 79 an overheated deck. Sparse, never above the wear.
local how097={}
for i=1,8 do how097[24+i]={1,1,i};how097[8+i]={2,1,i} end
how097[75],how097[76],how097[78],how097[79]={1,2/3},{1,1.1/3},{3,1},{3,1}
function M.blame097(d,rev,...)
 local h=d.health
 if not h or h.rev~=rev then return false end
 local dose,any={...},false
 dose[4]=dose[4] or 0
 for n=1,4 do
  local v=dose[n]
  if type(v)~="number" or v~=v or v<0 or v>25 then return false end
  any=any or v>0
 end
 local how=h.how097
 if how then
  for k,v in pairs(how) do
   local w=h.damage[tonumber(k:sub(2))]
   if v>w then how[k]=w>0 and w or nil end
  end
 end
 if not any then return false end
 -- Heat also pulls the heads out of flat, in thousandths of an inch. That
 -- stays with the casting. Alloy moves half again as far as iron.
 if dose[3]>0 and d.top and d.top.head then
  local w=h.warp097 or {0,0}
  for b=1,2 do
   local k=d.top.head[b]
   if k>0 then w[b]=min(20,w[b]+dose[3]*(k==1 and .12 or .18)*(b==1 and 1 or .8)) end
  end
  h.warp097=w
 end
 how=how or {}
 for k,r in pairs(how097) do
  local add=dose[r[1]]*r[2]*(r[3] and .85+(r[3]*7%9)*.04 or 1)
  -- Hard detonation on a lean mixture falls on 7 and 5 first, as in stgCarb.
  if r[1]==2 then add=add+dose[4]*(r[3]==7 and 1.7 or r[3]==5 and 1.25 or .81) end
  local total=min(h.damage[k],(how["s"..k] or 0)+add)
  if total>0 then how["s"..k]=total end
 end
 h.how097=next(how) and how or nil
 return h.how097~=nil
end
-- Did this cause do most of the harm? Old wear has no record and says nothing.
function M.marked097(d,i)
 local h=d.health
 local v=h and h.how097 and h.how097["s"..i] or 0
 return v>=20 and v>=.5*h.damage[i]
end
local function bent(d,i) return M.bend056(d,i)>43 and 1 or 0 end
local sizes={cam=1,head=12,crank=1,piston=2,rod=1}
function M.validWarp097(n) return type(n)=="number" and n>=0 and n<=20 end
function M.validHow097(t,slots)
 if t==nil then return true end
 if type(t)~="table" then return false end
 for k,v in pairs(t) do
  if type(k)~="string" or type(v)~="number" or not (v>=0 and v<=100) then return false end
  local n=tonumber(k:match("^s(%d+)$"))
  if not n or not (slots and n>=1 and n<=slots or not slots and how097[n]) then return false end
 end
 return true
end
function M.valid(h)
 if h==nil then return true end
 if type(h)~="table" or h.felt099~=nil and (type(h.felt099)~="table" or shadetree_start155 and not shadetree_start155.valid099(h.felt099)) or h.road0991~=nil and shadetree_start155 and not shadetree_start155.validRoad(h.road0991) or h.log096~=nil and type(h.log096)~="table" or not M.validHow097(h.how097) or h.warp097~=nil and not (type(h.warp097)=="table" and #h.warp097==2 and M.validWarp097(h.warp097[1]) and M.validWarp097(h.warp097[2])) or not int(h.rev,2147483646) or h.rev==0 or not list(h.damage,N) or type(h.shelf)~="table" then return false end
 for k,q in pairs(h.shelf) do
  local name=type(k)=="string" and k:match("^(%a+)%d+$")
  if not sizes[name] or type(q)~="table" or #q==0 then return false end
  local last=0
  for i,r in ipairs(q) do
   if type(r)~="table" or not int(r.at,2147483647) or r.at<=last or not (list(r.v,sizes[name]) or name=="rod" and list(r.v,2)) then return false end
   if r.washed~=nil and type(r.washed)~="boolean" then return false end
   if not M.validHow097(r.how097,sizes[name]) then return false end
   if r.warp097~=nil and not (name=="head" and M.validWarp097(r.warp097)) then return false end
   if r.tags~=nil then
    if type(r.tags)~="table" then return false end
    for key,tag in pairs(r.tags) do
     if type(key)~="string" or not key:match("^p%d+$") or type(tag)~="string" or #tag>40 then return false end
    end
   end
   last=r.at
  end
  for i in pairs(q) do if not int(i,#q) or i==0 then return false end end
 end
 return true
end
function M.seedFault(d,fault,cylinder,severity)
 local i=max(1,min(8,floor(cylinder or 1)))
 local at=({rings=i,bearing=24+i,gasket=i<=4 and 78 or 79,cam=73,plug=56+i,spring=48+i,pump=77})[fault]
 if not at then return fault=="healthy" end
 local h=ensure(d)
 h.damage[at]=max(h.damage[at],min(100,severity or 70))
 bump(h)
 return true
end
-- bottom.wear is clearance the running engine has opened up across the whole
-- lower end. Every fitted shell carries that share until it comes out. Opening
-- a joint moves the share onto the part itself, so new shells really cure it,
-- old shells going back in do not, and a seized or starved crank stays scored.
-- fold096 keeps the share already moved per joint, plus the worst seen so
-- stripping an engine never makes it look healthier than its parts.
local joints096={m=true,peak=true}
for i=1,8 do joints096["r"..i]=true end
function M.validFold096(f)
 if f==nil then return true end
 if type(f)~="table" then return false end
 for k,n in pairs(f) do if not joints096[k] or type(n)~="number" or not (n>=0 and n<=100) then return false end end
 return true
end
-- Unfolded share still sitting in the mains (no index) or one rod.
function M.shell096(d,i)
 local b=d.bottom
 local w=b and b.wear or 0
 if w<=0 then return 0 end
 return max(0,w-(b.fold096 and b.fold096[i and "r"..i or "m"] or 0))
end
function M.open096(d,kind,i)
 local b=d.bottom
 if not b or (b.wear or 0)<=0 then return end
 local h=ensure(d)
 local a,f=h.damage,b.fold096 or {}
 f.peak=max(f.peak or 0,b.wear)
 if kind=="rodCap" then
  a[24+i]=max(a[24+i],M.shell096(d,i))
  f["r"..i]=b.wear
 else
  local share=M.shell096(d)
  -- Past 75 the shells are through and the journals score out of spec. Below
  -- that the crank only polishes, so nothing knocks that cannot be measured.
  a[75],a[76]=max(a[75],share),max(a[76],share<75 and share*.3 or 57+(share-75)*.8)
  f.m=b.wear
 end
 local left=b.crank and max(0,b.wear-(f.m or 0)) or 0
 for n=1,8 do if b.rodCap[n] then left=max(left,b.wear-(f["r"..n] or 0)) end end
 local drop=b.wear-left
 b.wear=left
 for k in pairs(joints096) do
  if k~="peak" and f[k] then f[k]=f[k]>drop and f[k]-drop or nil end
 end
 b.fold096=f
 bump(h)
end
-- The machine shop zeroes the running clearance outside the engine.
local function folded(d)
 local b=d.bottom
 local f=b and b.fold096
 if not f then return 0 end
 local a=data(d)
 -- A lightly marked crank still measures good, so only a scored one counts.
 local worst=max(a[75],a[76]>43 and a[76] or 0)
 for i=25,32 do worst=max(worst,a[i]) end
 return min(f.peak or 0,worst)
end
-- Pushrod deformation costs valve opening, but the valve still seats.
-- A leak-down may therefore look good even on a weak cylinder.
function M.pushLoss530(d,i)
 local rows=d.service and d.service.push530
 if not rows then return 0 end
 local worst=0
 for n=i and i*2-1 or 1,i and i*2 or 16 do
  local r=rows["r"..n]
  if r and r.w>43 then worst=max(worst,r.w) end
 end
 return loss(worst)
end
function M.condition(d)
 local a,total,worst=data(d),0,0
 for _,v in ipairs(a) do total=total+v;worst=max(worst,v) end
 return floor(100.5-max(.65*total/N+.35*worst,d.bottom.wear,folded(d),29*M.pushLoss530(d)))
end
local function peak(a,offset)
 local value=0
 for i=1,8 do value=max(value,a[offset+i]) end
 return value
end
local function gasket(a,i) return loss(a[i<=4 and 78 or 79]) end
-- A crown burned at the edge no longer backs up its rings. The cylinder goes
-- soft before the edge visibly melts, and leaks badly as the melt runs down.
local function burn098(d,i)
 local w=data(d)[8+i]
 if w<20 or not M.marked097(d,8+i) then return 0 end
 return .04+.12*clip((w-20)/23)+.5*clip((w-43)/42)
end
M.burn098=burn098
local function leaks(a,i,d)
 local b=i<=4 and 1 or 2
 local t=d and d.top
 local open=t and t.gasket and t.gasket[b]==false and t.head and t.head[b]>0
 return loss(a[i])*.44+loss(a[8+i])*.27+loss(a[16+i])*.21+(d and burn098(d,i) or 0),
   loss(a[32+i])*.55,loss(a[40+i])*.54,open and 1 or gasket(a,i)*.40
end
-- A loose plug keeps its measured wear and the oil film from the cylinder
-- it left. The loupe, engine tests and mesh projection read the same face.
function M.plug512(d,i,wear,oil)
 local a=data(d)
 wear=wear or (i and a[56+i]) or 0
 if oil==nil then oil=i~=nil and leaks(a,i)>.17 end
 -- Only the eroded electrode is cut back. A deposit can spoil the
 -- spark without increasing metal-to-metal clearance.
 -- Crown metal thrown at the tip of a cylinder that burned lean.
 -- Before that the porcelain just bakes white.
 if i and a[8+i]>=20 and M.marked097(d,8+i) then return "plugClear512",a[8+i]>43 and "White plug" or "Baked plug",.035,oil end
 if wear>55 then return "plugCarbon512","Fouled plug",.035,oil end
 if oil then return "plugOil512","Oily plug",.035,oil end
 if wear>28 then return "plugWorn512","Worn plug",.048,oil end
 return "plugClear512","Clear plug",.035,oil
end
-- Return just what the lens reveals. Keep the internal labels stable
-- for mesh selection, prior saves and condition checks.
local tips512={["Fouled plug"]="Black deposits",["Oily plug"]="Wet, glossy tip",
 ["Worn plug"]="Rounded electrode",["Clear plug"]="Dry, pale tip",["White plug"]="Chalk white, grey metal specks",["Baked plug"]="Chalk white porcelain"}
function M.tip512(face) return tips512[face] or face end
function M.loosePlug512(d,o)
 if o.part090 and o.part090.kind=="plug" then return M.plug512(d,nil,o.part090.wear,false) end
 local r=o.repair510
 if r and r.sku==6 then
  local i=r.index
  -- For pre-0.51.2 takeoffs infer oil only if the original seat matches.
  if r.oil512==nil and i and data(d)[56+i]~=r.w then i=nil end
  return M.plug512(d,i,r.w,r.oil512)
 end
 local m=o.minor
 local i=m and m.kind=="spark" and tonumber(m.id:match("^plug([1-8])$"))
 if i then return M.plug512(d,i) end
end
function M.factor(d)
 local a,miss=data(d),0
 for i=1,8 do
  local r,u,v,g=leaks(a,i,d)
  miss=miss+min(1,.49*M.pushLoss530(d,i)+.31*bent(d,i)+(r+u+v+g)*.82+loss(a[56+i])*.86+loss(a[64+i])*.18)
 end
 return max(.50,1-.88*miss/8-.18*loss(a[73])-.06*loss(a[74]))
end
-- Workshop details and diagnostics, presentation only. No save mutations.
local hands={"shopHour","shopMinute","shopSecond"}
local function dial(c,q) return c+q*vec3(.178,4.289,2.665) end
local function angles(d)
 if d and shadetree_clock600 then
  local m=shadetree_clock600.minutes(d)
  return {math.pi*(m%720)/360,math.pi*(m%60)/30,math.pi*2*(shadetree_clock600.fraction805 and shadetree_clock600.fraction805() or 0)}
 end
 local t=os and os.date and os.date("*t")
 if not t then return {0,0,0} end
 local minute=t.min+t.sec/60
 return {math.pi*(t.hour%12+minute/60)/6,math.pi*minute/30,math.pi*t.sec/30}
end
local function rotateHand(q,a)
 return quatFromDir(q*vec3(0,1,0),q*vec3(math.sin(a),0,math.cos(a)))
end
function M.decor(centre,rot,spawn,move)
 spawn("workshopLife");move("workshopLife",centre,rot)
 local p=dial(centre,rot)
 spawn("shopClock");move("shopClock",p,rot)
 for i,a in ipairs(angles()) do
  spawn(hands[i]);move(hands[i],p,rotateHand(rot,a))
 end
end
local clockWait=0
function M.clock(objects,centre,rot,dt,d)
 if shadetree_audio700 then shadetree_audio700.garage(centre,rot,dt) end
 if not objects.shopClock then return end
 clockWait=clockWait-(dt or 0)
 if clockWait>0 then return end
 clockWait=.25
 local p=dial(centre,rot)
 for i,a in ipairs(angles(d)) do
  local obj=scenetree.findObjectById(objects[hands[i]])
  if obj then
   local q=rotateHand(rot,a)
   obj:setPosRot(p.x,p.y,p.z,q.x,q.y,q.z,q.w)
  end
 end
end

-- Loose fastener consequences, stepped once a second from the vitals. The
-- vehicle VM owns fluids, gasket ageing and the packet revision, so those
-- are restored and only the new lifter and seat creep persist here. Throttle
-- arrives just after each vitals call, so the previous reading carries it.
local cons={dt=0}
local function consequences(d,rpm)
 local C=shadetree_consequences1000
 if not C or type(d)~="table" then return end
 if cons.d~=d then cons={d=d,dt=0} end
 local load=cons.vitals and tonumber(cons.vitals.throttle806) or 0
 cons.vitals=shadetree_workshop and shadetree_workshop.lastVitals and shadetree_workshop.lastVitals()
 cons.dt=cons.dt+.125
 if rpm>=450 and cons.dt<1 then return end
 local dt=min(cons.dt,2)
 cons.dt=0
 local h,b=d.health,type(d.bottom)=="table" and d.bottom or {}
 local a=h and h.damage
 local rev,g1,g2,oil,coolant=h and h.rev,a and a[78],a and a[79],b.oil,b.coolant
 local seep=d.consequences1000 and d.consequences1000.seep
 C.tick(d,dt,rpm,clip(load==load and load or 0))
 if a then a[78],a[79],h.rev=g1,g2,rev end
 b.oil,b.coolant=oil,coolant
 local c=d.consequences1000
 if c then
  c.seep=seep
  if not next(c) then d.consequences1000=nil end
 end
end
-- Vitals arrive eight times a second. Use brief transitions for intermittent
-- cues rather than generating a continuous loop over BeamNG's motor audio.
local function fires(d,i)
 if shadetree_phase260 then return shadetree_phase260.fires(d,i) end
 return d.spark.wires[i]==i and d.spark.plugs[i]
end
local ear={}
function M.listen(id,d,rpm,psi,oilF,coolF,S)
 local fire=shadetree_firstfire270 and shadetree_firstfire270.reading(d)
 if fire and not fire.running then rpm=math.min(449,rpm) end
 consequences(d,rpm)
 local liveTune=rpm>=450 and shadetree_tune and shadetree_tune.report(d) or {}
 if shadetree_foley805 then shadetree_foley805.motor(id,rpm,oilF,coolF) end
 local voice806=shadetree_audio806 and shadetree_pulse806 and shadetree_pulse806.profile(d)
 local cue700=shadetree_audio700 and shadetree_audio700.motor(id,d,rpm,psi,oilF,coolF,liveTune,voice806)
 if voice806 then shadetree_audio806.motor(id,d,rpm,psi,oilF,coolF,voice806,cue700) end
 if rpm<450 then ear={};return end
 if ear.id~=id or ear.d~=d then ear={id=id,d=d,rpm=rpm,wait=0,count=0} end
 local last=ear.rpm
 ear.rpm=rpm
 ear.count=ear.count+1
 ear.hot=clip(((coolF or 190)-230)/30)
 local tune=liveTune
 ear.tune=tune
 local idle=tune.idleLambda or .96
 local mix=tune.lambda or .875
 local surge=last>2200 and rpm<last-295
 local stumble=last<1550 and rpm>last+180
 local skip=loss(peak(data(d),56))
 -- A short beam loses a little of one stroke on every cycle.
 for i=1,8 do if bent(d,i)>0 then skip=max(skip,.34);break end end
 if d.spark then
  for i=1,8 do
   if not fires(d,i) then skip=1;break end
  end
 end
 ear.puff=surge and clip((.82-mix)*6+skip*.35) or (ear.puff or 0)*.58
 -- Mismatched pistons and rods shake with the square of rpm. The dash tin
 -- picks it up well before the bearings suffer.
 local shake=M.shake096(d,rpm)
 ear.buzz=(ear.buzz or 0)-1
 if shake>.04 and ear.buzz<=0 and Engine and Engine.Audio then
  ear.buzz=3
  pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_s5bay805tin.wav",{volume=.05+.2*shake,pitch=.7+.45*clip(rpm/6000)})
 end
 ear.wait=ear.wait-1
 if ear.wait>0 then return end
 local function play(name,volume,pitch,ticks)
  ear.wait=ticks
  if Engine and Engine.Audio then
   pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..name..".wav",
    {volume=volume,pitch=pitch})
  end
  return name
 end
 if ear.hot>.22 and (d.bottom.coolant or 0)>0 then
  return play("vent",.11+.18*ear.hot,.88+.16*ear.hot,13)
 elseif surge and (mix<.79 or skip>.34) then
  return play("burble",.18+.13*ear.puff,.88+clip(rpm/6200)*.26,5)
 elseif stumble and (idle>1.13 or mix>1.03 or (d.links and not d.links.vacuum)) then
  return play("spit",.25,1.02,6)
 elseif skip>.29 and rpm<2400 and not (shadetree_motion806 and shadetree_motion806.voiced380 and shadetree_motion806.voiced380(S)) then
  return play("skip",.12+.12*skip,.82+clip(rpm/3000)*.49,4+(ear.count%3))
 end
end
-- Rotating group balance. The bench scale reads grams, the block shakes.
local function uneven(d)
 return shadetree_dyno and shadetree_dyno.risk and d.bottom and d.bottom.crank and floor(shadetree_dyno.risk(d)/4)%2==1 or false
end
-- The scale on the bench weighs the parts, not how they are bolted on.
function M.spread096(d)
 local n=(d.serial or 1)*16807%2147483647
 if not uneven(d) then return .4+n%11*.1 end
 return 9+n%150*.1
end
function M.shake096(d,rpm)
 if rpm<=1900 or not uneven(d) then return 0 end
 return clip((rpm-1900)/3600)^1.4*(.7+M.spread096(d)/80)
end
-- Where fluid gets out right now. Rate 0..1 and the seam it leaves from. Aged
-- seals and hoses bead long before the level matters.
local oilSeams={{"frontSeal","front"},{"seal","front"},{"rearSeal","rear"},{"panSeal","pan"},{"cover1","coverL"},{"cover2","coverR"}}
local waterSeams={{"upperHose","upper"},{"radiator","radiator"},{"lowerHose","lower"},{"pump","pump"}}
local function bead(w) return w>43 and clip(.24+.76*(w-43)/57) or 0 end
function M.leaks096(d)
 local out={oil=0,oilAt="pan",water=0,waterAt="radiator"}
 local b,t,s=d.bottom or {},d.top or {},d.systems
 local cool=shadetree_systems and shadetree_systems.cool550
 local function at(kind,w,where) if w>out[kind] then out[kind],out[kind.."At"]=w,where end end
 if (b.oil or 0)>0 then
  local covers=d.service and d.service.covers or {}
  for _,x in ipairs(oilSeams) do
   local k=x[1]
   local cover=tonumber(k:match("^cover(%d)$"))
   local on=cover and covers[cover] or k=="seal" and t.seal and t.cover or not cover and b[k]
   if on and cool then at("oil",cover and not cool.seated141(d,k) and 1 or bead(cool.wear(d,k)),x[2]) end
  end
  if b.pan and b.drainTurns096 then at("oil",(3-b.drainTurns096)*.4,"pan") end
  if b.crank and b.frontSeal==false or t.cover and t.seal==false then at("oil",1,"front") end
  if b.crank and b.rearSeal==false then at("oil",1,"rear") end
 end
 if (b.coolant or 0)>0 then
  if cool and s then
   for _,x in ipairs(waterSeams) do
    local k=x[1]
    local on=k=="pump" and t.pump or k=="radiator" and s.fitted.radiator>0 or s.links[k]
    if on then
     at("water",bead(cool.wear(d,k)),x[2])
     local c=cool.clamp(s,k)
     if s.links[k] and (c==1 or c==2) then at("water",c==1 and .8 or .4,x[2]) end
    end
   end
  end
  if shadetree_assembly and shadetree_assembly.holds118 then
   local _,_,rate,where=shadetree_assembly.holds118(d)
   if rate>0 then at("water",clip(.2+rate*.5),where) end
  end
  -- An unevenly pulled down head sweats at the deck seam while the gasket
  -- can still be saved.
  for i=1,2 do
   local skew=t.skew230 and t.skew230[i] or 0
   if skew>24 then at("water",.2+.45*clip(skew/960),i==1 and "deckL" or "deckR") end
  end
 end
 return out
end
function M.symptoms(d)
 local a,b=data(d),d.bottom
 local active=ear.d==d
 local tune=active and ear.tune or (shadetree_tune and shadetree_tune.report(d)) or {}
 ear.tune=nil
 local mix=tune.lambda or 1
 if active then
  local idle=clip((1500-ear.rpm)/570)
  mix=mix*(1-idle)+(tune.idleLambda or .96)*idle
 end
 local blue=clip(.92*loss(peak(a,0))+.46*loss(peak(a,16))+.4*loss(peak(a,8)))
 for i=1,8 do blue=max(blue,1.5*burn098(d,i)) end
 blue=clip(blue)
 local loose=0
 if shadetree_instruments700 then
  for i=1,8 do
   if shadetree_instruments700.loose(d,i) then loose=loose+2^(i-1) end
  end
 end
 if active and shadetree_performance and d.performance then
  local p=shadetree_performance.status(d)
  if p.lambda and p.lambda>0 and (p.boost>1 or p.hp>0) then mix=p.lambda end
 end
 local out={blue=blue,loose=loose,white=loss(max(a[78],a[79])),black=max(clip((.82-mix)*6),active and ear.puff or 0),
   steam=max(clip((40-b.coolant)/40),active and ear.hot or 0),drip=b.oil>0 and ((not b.frontSeal or not b.rearSeal or (d.top and d.top.cover and d.top.seal==false)) and 1 or (d.service and d.service.covers and (not d.service.covers[1] or not d.service.covers[2])) and .35 or 0) or 0,blowby=blue}
 local weep=M.leaks096(d)
 out.drip=max(out.drip,weep.oil)
 -- Graduated consequences share causes with white and drip, so take the
 -- stronger cue. Tick, rough, knock and reason are optional extras.
 local e=shadetree_consequences1000 and shadetree_consequences1000.effects(d)
 if e then
  out.white,out.drip=max(out.white,e.smoke),max(out.drip,e.leak)
  out.blue=max(out.blue,e.oil186 or 0)
  out.tick,out.rough,out.knock,out.reason=e.tick,e.rough,e.knock,e.reason
 end
 return out
end
local function indices(kind,i)
 if kind=="head" then
  local out={}
  for j=i*4-3,i*4 do for k=32,48,8 do out[#out+1]=k+j end end
  return out
 end
 if kind=="piston" then return {i,i+8} end
 if kind=="rod" then return {24+i} end
 return {kind=="crank" and 76 or 73}
end
local function push(h,key,at,values,tags,how,bow)
 bow=bow and bow>0 and bow or nil
 local any=tags and next(tags) or bow
 for _,v in ipairs(values) do if v>0 then any=true end end
 if not any then return end
 local q=h.shelf[key] or {}
 q[#q+1]={at=at,v=values,tags=tags and next(tags) and tags or nil,how097=how and next(how) and how or nil,warp097=bow}
 h.shelf[key]=q
end
local function pop(h,key,rear)
 local q=h.shelf[key]
 if not q then return {} end
 if rear then
  local v=q[#q].at==rear and table.remove(q) or {}
  if #q==0 then h.shelf[key]=nil end
  return v.v or {},v.tags,v.how097,v.warp097
 end
 local v=q[1].at==1 and table.remove(q,1) or {}
 if #q==0 then h.shelf[key]=nil else for _,r in ipairs(q) do r.at=r.at-1 end end
 return v.v or {},v.tags,v.how097,v.warp097
end
function M.beforePart(d,key)
 local name,n=key:match("^(%a+)(%d*)$")
 local fit=shadetree_parts and shadetree_parts.before(d,name,tonumber(n) or 1)
 if not sizes[name] then return fit and {fit=fit} end
 local s=name=="cam" or name=="head"
 local stock=s and d.top.stock or d.bottom.stock
 local token={fit=fit,kind=name,i=tonumber(n) or 1,stock={}}
 for j,v in ipairs(stock) do token.stock[j]=v end
 return token
end
local function skuType(k,j)
 if k=="piston" then
  if j==5 or j==6 then return "rod" elseif (j>=7 and j<=11 or j>=14) then return k end
 elseif k=="crank" then if j==3 or j==4 or j==12 or j==13 then return k end
 else return k end
end
function M.afterPart(d,t,refit)
 if not t then return end
 local h=ensure(d)
 if not t.kind then return shadetree_parts.after(d,h,t.fit) end
 local stock=(t.kind=="cam" or t.kind=="head") and d.top.stock or d.bottom.stock
 for j,n in ipairs(stock) do
  local kind=skuType(t.kind,j)
  if kind and n~=t.stock[j] then
   local slots=indices(kind,t.i)
   if n>t.stock[j] then
    local v,tags,how={},{},{}
    for i,k in ipairs(slots) do
     if h.how097 then how["s"..i],h.how097["s"..k]=h.how097["s"..k],nil end
     v[i]=h.damage[k];h.damage[k]=0
     if d.parts then
      tags["p"..i]=d.parts.tags["p"..k]
      d.parts.tags["p"..k]=nil
     end
    end
    if kind=="rod" then v[2]=M.bend056(d,t.i);M.setBend056(d,t.i,0) end
    local bow
    if kind=="head" and h.warp097 then bow=h.warp097[t.i];h.warp097[t.i]=0 end
    push(h,kind..j,n,v,tags,how,bow)
   else
    local v,tags,how,bow=pop(h,kind..j,refit and t.stock[j])
    if not refit and shadetree_firstfire270 and (kind=="cam" or kind=="piston") and not next(v) then
     shadetree_firstfire270.fresh(d)
    end
    if kind=="rod" then M.setBend056(d,t.i,v[2] or 0) end
    if kind=="head" and (bow or h.warp097) then h.warp097=h.warp097 or {0,0};h.warp097[t.i]=bow or 0 end
    for i,k in ipairs(slots) do
     h.damage[k]=v[i] or 0
     local mark=how and how["s"..i]
     if mark or h.how097 then h.how097=h.how097 or {};h.how097["s"..k]=mark end
     if d.parts then d.parts.tags["p"..k]=tags and tags["p"..i] or nil end
    end
   end
   bump(h)
  end
 end
 if t.fit then return shadetree_parts.after(d,h,t.fit) end
end
function M.salvage(d,item)
 local h=ensure(d)
 local old=item.health or clean
 local function store(kind,j,index)
  local v,tags,how={},{},{}
  for i,k in ipairs(indices(kind,index)) do
   v[i]=old.damage[k]
   how["s"..i]=old.how097 and old.how097["s"..k]
   if item.parts then tags["p"..i]=item.parts.tags["p"..k] end
  end
  if kind=="rod" then v[2]=M.bend056(item,index) end
  return {key=kind..j,v=v,tags=tags,how=how,bow=kind=="head" and old.warp097 and old.warp097[index] or nil}
 end
 local installed,counts={},{}
 local function add(kind,j,i)
  local k=kind..j
  installed[#installed+1]=store(kind,j,i)
  counts[k]=(counts[k] or 0)+1
 end
 local t,b=item.top,item.bottom
 if t.cam>0 then add("cam",t.cam) end
 for i,id in ipairs(t.head) do
  if id>0 then
   local full=true
   for j=i*8-7,i*8 do if not t.spring[j] then full=false end end
   add("head",id+(full and 5 or 8),i)
  end
 end
 if b.wear<100 then
  if b.crank then add("crank",b.crankId) end
  for i,on in ipairs(b.piston) do if on then add("piston",b.pistonId,i);add("rod",b.rodId,i) end end
 end
 local function stock(k)
  local top=k:match("^cam") or k:match("^head")
  local j=tonumber(k:match("%d+$"))
  return (top and d.top or d.bottom).stock[j],(top and t or b).stock[j]
 end
 for k,q in pairs(old.shelf) do
  local total,spares=stock(k)
  if total then
   for _,r in ipairs(q) do if r.at<=spares then push(h,k,total-spares-(counts[k] or 0)+r.at,r.v,r.tags,r.how097,r.warp097) end end
  end
 end
 for _,r in ipairs(installed) do
  local k=r.key
  counts[k]=counts[k]-1
  push(h,k,stock(k)-counts[k],r.v,r.tags,r.how,r.bow)
 end
 bump(h)
end
-- Packet fields are decimal only, no code or project names cross VMs.
function M.pack(d)
 local h=d.health or clean
 local v={h.rev}
 for _,w in ipairs(h.damage) do v[#v+1]=floor(w*1000+.5) end
 return string.format("%q",table.concat(v,","))
end
local clips={"rod","tick","ping","slap","hiss","chain"}
function M.receive(d,packet)
 if type(packet)~="string" or #packet>730 or not packet:match("^%d[%d,]*$") then return false end
 local h=d.health or clean
 local fold,running=d.bottom and d.bottom.fold096,d.bottom and d.bottom.wear or 0
 if fold then for k,n in pairs(fold) do if k~="peak" and n>running then fold[k]=running>0 and running or nil end end end
 local fields={}
 for token in packet:gmatch("%d+") do fields[#fields+1]=tonumber(token) end
 if fields[1]~=h.rev then return false end
 local fire
 if #fields~=N+4 then
  fire=shadetree_firstfire270 and shadetree_firstfire270.decode(d,fields,N+4)
  if not fire then return false end
 end
 local changed=false
 for i=1,N do
  local n=fields[i+1]
  if n>100000 then return false end
  if n>h.damage[i]*1000+.5 then changed=true end
 end
 if changed then
  h=ensure(d)
  for i=1,N do h.damage[i]=max(h.damage[i],fields[i+1]*.001) end
 end
 local id,volume,pitch=fields[N+2],fields[N+3],fields[N+4]
 if id>0 and shadetree_start155 and shadetree_start155.hear099 then shadetree_start155.hear099(d,id) end
 if clips[id] and Engine and Engine.Audio then
  pcall(Engine.Audio.playOnce,"AudioGui","/art/shapes/shadetree_grant/stg_"..clips[id]..".wav",
    {volume=min(.63,volume*.01),pitch=min(2,max(.55,pitch*.01))})
 end
 if fire and shadetree_firstfire270.receive(d,fire) then changed=true end
 return changed
end
local function worst(a,j)
 local i=1
 for k=2,8 do if a[j+k]>a[j+i] then i=k end end
 return i
end
local function diagnostic(d,i,ratio270,phase270)
 local a=data(d)
 local r,u,v,g=leaks(a,i,d)
 local side=i<=4 and 1 or 2
 -- Uneven clamping starts to show in a leak-down test while there is
 -- still time to back off and redo that bank. Permanent damage remains
 -- attached to the gasket even after correcting the torque sequence.
 local skew=d.top.skew230 and d.top.skew230[side] or 0
 if skew>0 then g=max(g,.035+.125*min(1,skew/960)) end
 local total=.028+i%3*.004+r+u+v+g
 local leak=min(.97,total)
 local m=max(r,u,v,g)
 local source=m==0 and "Quiet" or m==r and "Oil filler" or m==v and "Tailpipe" or m==u and "Carburetor" or "Radiator bubbles"
 local issue=m==0 and "Even seal" or m==r and "Rings or bore" or m==u and "Intake valve" or m==v and "Exhaust valve" or "Head gasket"
 local ratio=ratio270 or shadetree_dyno and shadetree_dyno.spec(d).cr or 8.56
 local base=158+14*(ratio-8.56)-((d.top.cam or 1)-1)*5
 -- Cylinder pressure on a custom build follows the trapped charge and
 -- the chamber on this particular bank, even with mixed castings.
 if shadetree_motor700 and shadetree_tune and shadetree_engineering and d.top.orders then
  local p=shadetree_tune.report(d)
  if p.ready and p.cr>1 then
   local chamber=shadetree_engineering.chamber
   local v=p.ci*16.387064/8
   local volume=v/(p.cr-1)+chamber(d,side)-chamber(d)
   base=158+17*(1+v/volume*p.effective/d.bottom.stroke-7.48)
  end
 end
 -- A simulated wet check can temporarily seal the rings and some
 -- wall scoring. It cannot cure a cracked piston or leaking valve.
 local wetGain=0
 if a[i+8]<85 then
  local gain=max(0,leak-total+.34*loss(a[i])+.09*loss(a[i+16]))
  wetGain=.91*gain*base
 end
 local pressure=base*(1-.24*M.pushLoss530(d,i))*(1-.27*bent(d,i))*(1-.91*leak+.03-.21*loss(a[i+64])-.12*loss(a[73]))
 local sealed=d.top.valve[i*2-1] and d.top.valve[i*2] and d.top.spring[i*2-1] and d.top.spring[i*2] and d.service.lifters[i*2-1] and d.service.lifters[i*2] and d.top.cam>0 and d.top.head[side]>0 and d.bottom.piston[i] and d.bottom.crank and d.top.chain
 local phase=phase270 or (shadetree_phase260 and shadetree_phase260.state(d))
 if phase and phase.pressure then
  local seal=phase.pressure[i] or 1
  pressure=pressure*seal
  wetGain=wetGain*seal
  if seal<.83 and m<.10 then issue="Check valve motion and timing" end
  -- Cam offset changes trapped charge. Only a valve actually held off its
  -- seat should report extra leak-down or a hiss at an open port.
  if phase.tight>0 and shadetree_phase260 then
   for k=i*2-1,i*2 do
    local load=shadetree_phase260.preload(d,k)
    if load>0 and d.service.rockers[k] then
     local path=load==2 and .84 or .32
     leak=1-(1-leak)*(1-path)
     if path>m then
      m=path;source=k%2==0 and "Tailpipe" or "Carburetor"
      issue=k%2==0 and "Exhaust rocker too tight" or "Intake rocker too tight"
     end
    end
   end
  end
 end
 if bent(d,i)>0 and m<.10 then issue="Compare piston height at TDC" end
 if a[i+8]>=85 then issue="Cracked piston" end
 if a[i+48]>40 and m<.10 then issue="Weak spring" end
 if a[i+56]>45 and m<.10 then issue="Weak spark" end
 if a[i+24]>44 and m<.10 then issue="Check rod bearing" end
 if sealed and not d.top.gasket[side] then
  -- No trapped charge on this bank, even after a wet test. Keep the
  -- loose gasket's real wear intact instead of seeding a permanent fault.
  pressure,wetGain=0,0
  source=(d.bottom.coolant or 0)>0 and "Radiator bubbles" or "Air at deck seam"
 end
 local _,plug,gap=M.plug512(d,i,a[i+56],r>.17)
 return {psi=sealed and floor(max(0,pressure)+.5),wet=sealed and floor(max(0,pressure+wetGain)+.5),
  percent=floor(leak*100+.5),source=source,issue=issue,
  plug=plug,plugGap512=gap,
  bore=a[i+8]>=85 and "Cracked crown" or a[i+16]>55 and "Scored wall" or g>.16 and (d.top.gasket[side] or (d.bottom.coolant or 0)>0) and "Steam washed" or r>.17 and "Oil film" or "Crosshatch visible"}
end
M.diagnostic=diagnostic
-- Cold estimates use the stock bearing catalogue's dimensions. Like the
-- hot pressure model, the worse of the crank and shell sets the floor.
function M.clearance310(d,i,shell)
 local a=data(d)
 local journal=.8*a[76]
 local effective=max(shell or max(a[i and i+24 or 75],M.shell096(d,i)),journal)
 local inches=i and .0018+.000041*effective or .002+.000037*effective
 return inches,effective<=44,journal>44
end
local fmt=string.format
local function row(name,spec,tip,mesh,lines)
 return {name=name,spec=spec,tip=tip,mesh=mesh,lines=lines}
end
-- The laptop keeps what the player measured by hand and nothing else. The
-- log rides with the engine. A repeat of the same test replaces its old line.
local LOG096=40
local function validLog(t)
 if t==nil then return true end
 if type(t)~="table" or #t>LOG096 then return false end
 for i,r in pairs(t) do
  if not int(i,#t) or i==0 or type(r)~="table" then return false end
  for _,k in ipairs({"k","n","s","w"}) do if type(r[k])~="string" or #r[k]>160 then return false end end
 end
 return true
end
function M.record096(d,tool,point,name,msg)
 if type(d)~="table" or type(msg)~="string" or type(tool)~="string" then return false end
 local h=ensure(d)
 if not validLog(h.log096) then h.log096=nil end
 local t=h.log096 or {}
 local key=(tool..":"..tostring(point)):sub(1,60)
 for i=#t,1,-1 do if t[i].k==key then table.remove(t,i) end end
 local when=shadetree_clock600 and shadetree_clock600.label and d.business and shadetree_clock600.label(d)
 table.insert(t,1,{k=key,n=tostring(name or tool):sub(1,60),s=msg:sub(1,160),w=type(when)=="string" and when:sub(1,40) or ""})
 while #t>LOG096 do table.remove(t) end
 h.log096=t
 return true
end
function M.rows(d)
 local t=d.health and validLog(d.health.log096) and d.health.log096 or {}
 local rows,seen={},{}
 for _,r in ipairs(t) do
  local at=seen[r.n]
  if not at then
   at=row(r.n,r.s,"Your own readings, newest first. Test again after a repair to compare.","longblock",{})
   at.action="Refresh"
   seen[r.n]=at;rows[#rows+1]=at
  end
  at.lines[#at.lines+1]=(r.w~="" and r.w.."   /   " or "")..r.s
 end
 if #rows==0 then
  rows[1]=row("No readings yet","Nothing measured on this engine","Take a tool from the diagnostic tray and test the engine. What you measure is written down here.","longblock",{"No readings yet"})
  rows[1].action="Refresh"
 end
 return rows
end
return M
