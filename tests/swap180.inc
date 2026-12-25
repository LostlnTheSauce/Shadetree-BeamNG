local M={}
local r={}
local function stage(k) r.stage=k;jsonWriteFile("bay_controls.json",r,true) end
local function wait(n)coroutine.yield(n)end
local function shot(k)
 stage(k)
 require("screenshot").createScreenshotTracked({filename="screenshots/"..k,writeJPG=true,superSampling=1})
 for i=1,40 do wait(.29);if FS:fileExists("screenshots/"..k..".jpg") then break end end
 wait(.35)
end
local function main()
 if shadetree_scale160 then
  local old=shadetree_scale160.receive
  shadetree_scale160.receive=function(id,t) old(id,t);if t.occupied then r.occupiedGauge=t else r.gauge=t end end
 end
 stage("start")
 settings.setValue("fpsLimitBackgroundEnabled",false)
 wait(15)
 local m=assert(shadetree_mode800)
 assert(m.menu(),"no menu")
 wait(.8);m.action("load",{id="02"})
 for i=1,200 do
  stage(m.status())
  if m.active() or i>5 and m.status()=="menu" then break end
  wait(1)
 end
 wait(1);shot("entry")
 assert(m.active(),"no game")
 m.action("resume")
 wait(2)
 wait(.3);shot("first")
 local W=shadetree_workshop
 local S=assert(W.input800(),"no workshop")
 local d=S.data
 assert(d.business.careerSlot==10 and d.service.stage=="vehicle" and d.loc.iron==0 and d.loc.carb==0,"wrong save")
 S.inspect105=nil;S.inspect806=nil
 S.guide155=nil
 local U=shadetree_undercar
 local v=scenetree.findObjectById(S.id)
 r.hubs={}
 for i,h in ipairs(shadetree_chassis.hubs(S)) do r.hubs[i]=tostring(S.rot:inversed()*(h-S.centre)) end
 v:queueLuaCommand([[local n=0;for _,node in pairs(v.data.nodes) do n=n+obj:getNodeMass(node.cid) end
 local a={kg=n};for _,w in pairs(wheels.wheels)do a[w.name]=w.downForce end
 obj:queueGameEngineLua("jsonWriteFile('scale-test.json',"..serialize(a)..",true)")]])
 wait(1);r.scale=jsonReadFile("scale-test.json")
 local c,q=S.centre,S.rot
 commands.setFreeCamera();wait(1.4)
 local function aim(p,b)
  local dir=(b-p):normalized()
  local t=quatFromDir(dir)
  core_camera.setPosRot(0,p.x,p.y,p.z,t.x,t.y,t.z,t.w)
  wait(.17)
 end
 local function at(x,y,h)return c+q*vec3(x,y,h)end
 local function view(k,x,y,h,a,b,z)
  aim(at(x,y,h),at(a,b,z))
  shot(k)
 end
 local C,T,A=shadetree_controls800,shadetree_tools1000,shadetree_assembly
 local function point(x,y,z)return S.mount+q*vec3(x,y,z) end
 local function press(k,v)
  C.input(k,v or 1);if k~="cycle" then C.input(k,0) end
  wait(.12)
 end
 local function use() press("use") end
 local function tool(size)
  if not size then press("hands");return end
  press("combo")
  for i=1,9 do if T.current(d).size==size then return end;press("bigger") end
  error("size "..size)
 end
 local function center(k)
  local pos=assert(S.pos[k],k)
  local sign=(pos-S.mount):dot(q*vec3(1,0,0))>0 and 1 or -1
  aim(point(.71*sign,.13,.59),pos+vec3(0,0,.009))
 end
 local function check(ok,k)
  stage(k)
  if not ok then shot("problem");error(k.." / "..tostring(S.notice).." / "..tostring(S.hand).." / "..tostring(S.grip10)) end
 end
 local saved={}
 local function lay(id,y)
  local p=at(-2.05,y,0)
  aim(p+q*vec3(.17,-.39,1.40),p);use()
  for key,o in pairs(d.bay1000.items) do if o.source==id then saved[id]=key end end
  check(saved[id] and not S.hand and not S.grip10,"lay "..id)
 end
 local function get(id)
  local o=d.bay1000.items[saved[id]]
  local p=at(o.x,o.y,o.z+o.h*.5)
  aim(p+q*vec3(.17,-.39,1.26),p);use()
  check(S.grip10==saved[id],"take "..id)
 end
 local function links(on)
  for _,k in ipairs({"fuel","throttle","vacuum"}) do
   tool(k=="fuel" and "5/8" or nil)
   aim(point(.6,k=="fuel" and .24 or -.20,.44),S.pos[k]+vec3(0,0,.010))
   if not on then shot(k) elseif k=="fuel" then shot("reconnect") end
   use();check(d.links[k]==on,"link "..k)
  end
 end
 local function turns(k,n,sign)
  local levels=k=="bolt" and d.bolts or d.rail
  tool(k=="bolt" and "1/2" or "9/16")
  for i=1,n do
   for j=1,8 do
    if levels[i]==(sign==1 and 3 or 0) then break end
    center(k..i);press("cycle",sign)
   end
   check(levels[i]==(sign==1 and 3 or 0),k..i.." level "..levels[i])
   if i==n-1 then shot(k.."last"..(sign<0 and "Off" or "On")) end
  end
 end
 local function wing(dir)
  for i=1,3 do center("nut");press("cycle",dir) end
  check(d.wing==(dir==1 and 3 or 0),"wing")
 end
 local function swap()
  if not W.raisedHood180(v) then
   local f=v:getDirectionVector():normalized()
   local nose=v:getPosition()+f*2.32+v:getDirectionVectorUp()*.82
   aim(nose+f*.88+vec3(0,0,.48),nose)
   assert(W.releaseHood901(v),"grille");wait(4)
  end
  r.raised=W.raisedHood180(v);assert(r.raised,"hood still down")
  tool();wing(-1);center("nut");use();check(S.hand=="lid","lid")
  lay("lid",1.70)
  for i,k in ipairs({"filter","base"}) do
   aim(point(-.7,.24,.65),S.pos[k]+vec3(0,0,.012));use()
   check(S.hand==k,"lift "..k);lay(k,1.70-i*.51)
  end
  aim(point(.65,.24,.42),point(0,0,.04));shot("stock2V")
  tool("9/16")
  for i,view in ipairs({{-.38,-.04,.34},{-.31,-.16,.39},{-.50,.12,.33},{-.40,-.20,.27}}) do
   aim(point(unpack(view)),S.adjust180.clamp)
   shot("holdDown"..i)
  end
  tool()
  local ran,problem=pcall(function()
   assert(W.run806(806),"start")
   wait(6)
   assert(S.test806 and not S.test806.start,"failed to start")
   for i=1,14 do if T.current(d).tool=="flat" then break end;press("nextTool") end
   for _,id in ipairs({"mixL","mixR","idle"}) do
    aim(point(id=="mixL" and -.32 or .32,.112,.18),S.adjust180[id])
    shot(id.."Near")
   end
   local original=(d.tune and d.tune.idle) or 0
   aim(point(.57,.12,.32),assert(S.adjust180.idle))
   shot("running")
   for i=1,4 do press("cycle",1) end
   wait(2);shot("runningUp")
   assert(d.tune.idle==original+100,"rpm did not change")
   for i=1,4 do press("cycle",-1) end
   assert(d.tune.idle==original,"idle did not reset")
   r.running=true
  end)
  if not ran then r.runError=tostring(problem) end
  W.stop806();wait(3);tool()
  links(false);turns("bolt",4,-1);tool()
  for _,x in ipairs({-.6,.65,-.4}) do
   aim(point(x,.24,.47),point(0,0,.066))
   if x==-.6 then shot("lift2V") end
   use();if S.hand or S.grip10 or d.loc.carb~=0 then break end
  end
  check(S.hand=="carb","carb");lay("carb",.12)
  turns("rail",8,-1);tool()
  aim(point(-.7,.24,.65),point(0,0,-.04));use();check(S.hand=="iron","iron");lay("iron",-.42)
  for _,id in ipairs({"dual","quad"}) do
   local p=S.pos[id]
   aim(p+q*vec3(-.74,.04,.61),p+vec3(0,0,.025));use()
   check(S.hand==id or S.grip10,"take "..id)
   aim(point(.74,.17,.49),S.mount);use()
   check(d.loc[id]==0,"seat "..id)
   turns(id=="dual" and "rail" or "bolt",id=="dual" and 8 or 4,1);tool()
  end
  links(true);tool()
  for i=1,14 do if T.current(d).tool=="flat" and not S.bare10 then break end;press("nextTool") end
  for _,id in ipairs({"mixL","mixR","idle"}) do
   aim(point(id=="mixL" and -.33 or .33,.119,.182),S.adjust180[id])
   shot(id.."Quad")
  end
  tool()
  aim(point(.65,.24,.42),point(0,0,.04));shot("shop4V")
  for _,id in ipairs({"base","filter","lid"}) do
   get(id);aim(point(-.7,.24,.65),point(0,0,.112));use();check(d.loc[id]==0,id)
  end
  wing(1);assert(W.save800())
  local t=jsonReadFile(shadetree_scenarios.paths())
  assert(A.valid(t) and A.installed(t)=="quad" and A.fault(t)==0)
  r.swap=true
 end
 local ok,err=pcall(swap)
 if not ok then r.swapError=tostring(err) end
 local x=jsonReadFile("settings/checkpointB.json")
 for i=1,6 do
  local cfg=deepcopy(x)
  for _,k in ipairs({"nut","lid","filter","base"}) do cfg.loc[k]=({nut=1,lid=3,filter=4,base=5})[k] end
  cfg.wing=0
  local c=shadetree_catalog900.new()
  c.intake=i;c.stageIntake=i
  if i>1 then c.owned["i"..i]=true end
  if i==2 or i==4 then c.carb=2;c.stageCarb=2;c.owned.c2=true end
  cfg.catalog900=c;assert(A.valid(cfg),i)
  S.data=cfg;S.visualChange=true;S.hand=nil;S.grip10=nil
  press("hands");wait(.28)
  aim(point(.61,.51,.47),point(0,.01,.002));shot("inlet"..i)
  aim(point(-.57,-.20,.45),point(0,0,.025));shot("back"..i)
 end
 aim(point(.86,.32,.47),point(.55,.397,.02));shot("junction")
 r.variants=6
 assert(r.running and r.swap,r.runError or r.swapError or "incomplete")
 r.done=true;stage("done")
end

local co=coroutine.create(main)
local delay=0
function M.onUpdate(real,sim)
 if r.done or r.error then return end
 r.sim=(r.sim or 0)+(sim or 0);delay=delay-real
 if delay>0 then return end
 local ok,msg=coroutine.resume(co)
 if not ok then r.error=tostring(msg);stage("error");return end
 delay=msg or .01
end
return M
