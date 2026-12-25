"""0.11.1 careless player on the Daily Driver file, across fresh session reloads.

The harness is restore1100's: File 05 comes from scenarios.prepare, every accepted action
is written through workshop.lua's own persist and every session is reopened through its
loadRecord, each read and write a separate JSON round trip. bay1000.act drives turns, pickups,
placements, drops and fits; lifts, bench takes and fittings mirror the workshop act branches.
A walk away, workspace exit or drive-off is a session dropped without a save, then reopened.

Abuse covered: wrong assembly order, a part carried across an exit, a gripped part at exit,
a carb dropped at the engine that lands under the car and its Recover row, scattered and
stacked parts, an unhooked hose kept across a reload, one nut left loose, starts with the
build incomplete, tool, size, direction and hands switched halfway through a wrench stop, and
an item check after every reload so nothing is lost or duplicated.

GAP lines are behaviour found in this run or by reading the code that a player could trip on.
LIVE lines need a person in game. Neither fails the run. Run with lupa from the project root."""
import json
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
def plain(t):
    if not hasattr(t,"items"):return t
    items=dict(t.items())
    if items and set(items)==set(range(1,len(items)+1)):return [plain(items[i+1]) for i in range(len(items))]
    return {k:plain(v) for k,v in items.items()}
# The same trip a save takes through jsonWriteFile and jsonReadFile.
vm.globals().reload_save=lambda t:vm.table_from(json.loads(json.dumps(plain(t),allow_nan=False)),recursive=True)
vm.execute("""
local V={};V.__index=V
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},V) end
V.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
V.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
V.__mul=function(a,b) return vec3(a.x*b,a.y*b,a.z*b) end
function V:dot(b) return self.x*b.x+self.y*b.y+self.z*b.z end
function V:cross(b) return vec3(self.y*b.z-self.z*b.y,self.z*b.x-self.x*b.z,self.x*b.y-self.y*b.x) end
function V:length() return math.sqrt(self:dot(self)) end
function V:normalized() return self*(1/self:length()) end
Q=setmetatable({},{__mul=function(a,b) return b end})
function quatFromEuler() return Q end
function castRayStatic() return 4 end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
function look(p) eye=p+vec3(0,-.44,.86);f=(p-eye):normalized() end
""")
for name in "top bottom fleet shop business assembly tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000 wrench105 scenarios".split():
    vm.globals()["shadetree_"+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf-8-sig'))
# The private record loader and writer, sharing one set of path upvalues.
workshop=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf-8-sig')
vm.globals().workshop1111=vm.execute(workshop.rsplit("return M",1)[0]+"return {load=loadRecord,persist=persist}")
vm.execute("""
local A,B,T,L,SC=shadetree_assembly,shadetree_bay1000,shadetree_tools1000,shadetree_loose1000,shadetree_scenarios
local load,persist=workshop1111.load,workshop1111.persist
local fmt=string.format
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
local function diff(a,b,p)
 if type(a)~=type(b) then return p end
 if type(a)~="table" then if a~=b then return p end;return end
 for k,v in pairs(a) do local q=diff(v,b[k],p.."."..tostring(k));if q then return q end end
 for k in pairs(b) do if a[k]==nil then return p.."."..tostring(k) end end
 return nil
end
local function same(a,b) return diff(a,b,"")==nil end
gaps,live,notes={},{},{}
local function gap(msg) gaps[#gaps+1]=msg end
local function verify(msg) live[#live+1]=msg end
local function note(msg) notes[#notes+1]=msg end

files={}
function jsonWriteFile(p,d) files[p]=reload_save(d);return true end
function jsonReadFile(p) if files[p]~=nil then return reload_save(files[p]) end end
FS={fileExists=function(_,p) return files[p]~=nil end}
guihooks={trigger=function() end}
shadetree_installed={model=function(_,_,m) return m end}
shadetree_spark={sound=function() end}

-- Session --------------------------------------------------------------------
local s
local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
-- Nothing is lost or doubled: one hand at most, every floor part visible once.
local function inventory(label)
 local d=s.data
 local items=d.bay1000 and d.bay1000.items or {}
 local by={}
 for id,v in pairs(items) do
  assert(L.valid(v),label..": bay item "..id.." is malformed")
  assert(v.x>=-3.25 and v.x<=5.9 and v.y>=-4.4 and v.y<=7.45 and v.z>=-.001,fmt("%s: %s at %.2f %.2f %.2f is outside the bay",label,id,v.x,v.y,v.z))
  if v.source then
   assert(not by[v.source],label..": two bay items stand for "..v.source)
   by[v.source]=id
   assert(d.loc[v.source]==-2,label..": bay item "..id.." stands for a part that is not on the floor")
  end
 end
 local held=0
 for _,k in ipairs(A.parts) do
  local n=d.loc[k]
  if n==-1 then
   held=held+1
   assert(s.hand==k,label..": "..k.." is in hand in the save but the session holds "..tostring(s.hand))
  elseif n==-2 then
   assert(B.hidden(d,k),label..": "..k.." is on the floor with no item to pick up")
  end
 end
 assert(held<=1,label..": "..held.." parts in hand")
 assert(not s.grip10 or items[s.grip10],label..": gripped item missing")
end
-- workshop begin(): loadRecord, a fresh session, bay prepare, then any part in hand.
local function open(label)
 local d,msg=load()
 assert(d and msg==nil,label..": "..tostring(msg))
 s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={},objects={},rear1000=true}
 B.prepare(d);B.rows(d) -- lazy bay inventory is normally opened by the render pass
 for _,k in ipairs(A.parts) do if d.loc[k]==-1 then s.hand=k end end
 inventory(label)
 return d
end
-- Walk away, exit or drive off: the session is dropped with no further save.
local function reopen(label)
 local saved=copy(s.data)
 local d=open(label)
 assert(same(saved,d),label..": reload changed "..tostring(diff(saved,d,"save")))
 return d
end
local function save(label)
 B.reconcile(s)
 assert(persist(s.data),label..": persist refused the save")
end
local function act(cmd,delta,a,k)
 return B.act(s,cmd,delta,function() return a,k,s.mount end)
end
local function step(label,cmd,delta,a,k)
 local ok,msg=act(cmd,delta,a,k)
 assert(ok==true,label..": "..tostring(msg))
 save(label)
 return msg
end
local function lift(k)
 local ok,why=A.lift(s.data,k)
 if ok then s.data.loc[k]=-1;s.hand=k;save("lift "..k) end
 return ok,why
end
local function take(k)
 assert(s.data.loc[k]>0,k.." is not on the bench")
 s.data.loc[k]=-1;s.hand=k;save("take "..k)
end
-- The curved line redirects fuel to the pump end while it is off. The union takes 5/8.
local function link(k)
 local d=s.data
 if not d.links.pump then assert(k~="pump");if k=="fuel" then k="pump" end end
 local tool=T.current(d)
 if k=="fuel" then
  assert(not B.fitting1100(s,"service","fuel"))
  assert(T.select(d,tool.tool,"5/8"))
  assert(B.fitting1100(s,"service","fuel"))
 end
 local ok,why=A.connect(d,k)
 if k=="fuel" then assert(T.select(d,tool.tool,tool.size)) end
 assert(ok,"link "..k..": "..tostring(why))
 save("link "..k)
end
local function find(key)
 for id,v in pairs(s.data.bay1000.items) do if v.key==key then return id,v end end
end
local function placeAt(p,label)
 look(p)
 step(label,"use",0)
 assert(not s.hand and not s.grip10,label..": still held")
end
local function place(x,label) placeAt(vec3(x,5,0),label) end
local function grab(id)
 local v=s.data.bay1000.items[id]
 look(vec3(v.x,v.y,v.z+v.h*.5))
 step("pick up "..id,"use",0)
 assert(s.grip10==id,"gripped "..tostring(s.grip10).." not "..id)
end
local function seat(label)
 look(s.mount)
 step(label,"use",0)
 assert(not s.hand and not s.grip10,label..": still held")
end
-- A refused fit leaves the part in hand and the save untouched.
local function misfit(label,want)
 look(s.mount)
 local before,grip,hand=copy(s.data),s.grip10,s.hand
 local ok,why=act("use",0)
 assert(not ok and why==want,label..": "..tostring(why))
 assert(s.grip10==grip and s.hand==hand,label..": hand changed")
 assert(same(before,s.data),label..": changed "..tostring(diff(before,s.data,"save")))
end
local function level(a,k)
 local d=s.data
 if a=="rail" then return d.rail[k] elseif a=="bolt" then return d.bolts[k] end
 return d.wing
end
local function turn(a,k,delta,target)
 look(s.mount)
 local n=0
 while level(a,k)~=target do
  n=n+1;assert(n<=12,fmt("%s %s stuck at %d",a,tostring(k),level(a,k)))
  step(fmt("%s %s",a,tostring(k)),"scroll",delta,a,k)
 end
 return n
end
local function refused(label,a,k,delta)
 look(s.mount)
 local before,lv=copy(s.data),level(a,k)
 for i=1,6 do
  local ok=act("scroll",delta,a,k)
  assert(not ok,label..": turned")
 end
 assert(level(a,k)==lv and same(before,s.data),label..": changed "..tostring(diff(before,s.data,"save")))
 assert(T.progress(s.data,a,k)==0,label..": partial progress")
end
-- Falling items land; every settled frame is saved as the workshop tick does.
local function settle(label)
 for i=1,400 do if B.step(s,.016) then save(label) end end
 for id,v in pairs(s.data.bay1000.items) do assert(v.sleep,label..": "..id.." still moving") end
end
local function fault(label,want,value,blocked)
 local v,b,why=A.fault(s.data)
 assert(why==want and v==value and b==blocked,fmt("%s: fault %s %s %s",label,tostring(v),tostring(b),tostring(why)))
end
-- The garage computer's Recover row for one bay item.
local function recover(id)
 for i,r in ipairs(B.rows(s.data)) do
  if r.id==id then
   local ok,msg=B.buy(s.data,i)
   assert(ok and msg=="Returned to stock area",id..": "..tostring(msg))
   save("recover "..id)
   return
  end
 end
 error(id.." has no Recover row")
end

-- 1. File 05, wrong order before anything is loose --------------------------------
assert(SC.open())
assert(SC.prepare(5,function(p,d) jsonWriteFile(p,d);return A.valid(jsonReadFile(p)) end))
SC.close()
assert(SC.select(5))
local d=open("first open")
assert(d.projectName=="Rough Runner" and d.business.cash==900)
-- Since 0.98 file 05 can arrive with its vacuum hose off. Nothing else may be wrong on top.
if not d.links.vacuum then
 fault("hose the last owner left off","Vacuum leak",1,false)
 link("vacuum")
end
fault("sorted starter car",nil,0,false)
local start,owned=copy(d.loc),copy(d.owned)
local ok,why=lift("carb")
assert(not ok and why=="Remove the part above first" and d.loc.carb==0,tostring(why))
ok,why=lift("iron")
assert(not ok and why=="Remove the part above first" and d.loc.iron==0,tostring(why))
ok,why=lift("filter")
assert(not ok and why=="Remove the part above first",tostring(why))
-- The four-barrel straight from the bench onto a dressed engine.
take("quad")
misfit("4V carb onto the air cleaner","Check assembly order")
assert(d.loc.quad==-1)
-- Walk away holding it.
d=reopen("exit with the 4V carb in hand")
assert(s.hand=="quad" and d.loc.quad==-1,"the 4V carb returns to the hand")
place(1.2,"set 4V carb on the floor")
local quadId=find("quad")
assert(quadId and d.loc.quad==-2)
print("ok   wrong order refused, carried part survives an exit")

-- 2. Air cleaner off carelessly, lid carried out of the session ---------------------
assert(T.select(d,"combo","9/16"));save("select combo 9/16")
assert(turn("lift","nut",-1,0)==3)
look(s.mount);step("lift lid","use",0,"lift","nut")
assert(s.hand=="lid" and d.captive1000 and d.loc.nut==-2)
ok,why=lift("filter")
assert(not ok and why=="Free your hands first" and d.loc.filter==0,tostring(why))
d=reopen("exit with the lid in hand")
assert(s.hand=="lid" and d.loc.lid==-1 and d.captive1000 and B.hidden(d,"nut"),"lid and captive nut return to the hand")
-- Dropped, not placed.
look(vec3(-2,5,.6));step("drop lid","drop",0)
settle("lid lands")
local lidId,lid=find("lid")
assert(lid and lid.z<.01 and B.hidden(d,"nut"))
assert(lift("filter"))
placeAt(vec3(2,1,.9),"filter on the bench")
local filterId,filter=find("filter")
assert(filter and math.abs(filter.z-.9)<.01,"filter rests on the bench")
assert(lift("base"))
placeAt(vec3(lid.x,lid.y,lid.z+lid.h),"base on top of the lid")
local baseId,base=find("base")
assert(base and math.abs(base.z-lid.h)<.002 and math.abs(base.x-lid.x)<.001 and math.abs(base.y-lid.y)<.001,"base stacked on the lid")
assert(count(d.bay1000.items)==4)
link("fuel");link("throttle")
assert(not d.links.fuel and not d.links.throttle and d.links.vacuum)
print("ok   lid dropped, filter on the bench, base stacked on the lid")

-- 3. Tools switched halfway through a stop ------------------------------------------
assert(T.select(d,"combo","1/2"));save("select combo 1/2")
look(s.mount)
local msg=step("half stroke nut 1","scroll",-1,"bolt",1)
assert(d.bolts[1]==3 and T.progress(d,"bolt",1)==1 and msg:find("tick 1 / 2",1,true),msg)
assert(T.select(d,"flat","flat"));save("screwdriver mid stroke")
assert(T.progress(d,"bolt",1)==0,"a new tool starts the stop over")
refused("screwdriver on a half-turned nut","bolt",1,-1)
assert(T.select(d,"combo","1/2"));save("back to the 1/2 spanner")
msg=step("nut 1 again","scroll",-1,"bolt",1)
assert(d.bolts[1]==3 and msg:find("tick 1 / 2",1,true),"half stroke carried across a tool swap: "..msg)
assert(T.next(d,1) and T.current(d).size=="9/16" and T.next(d,-1) and T.current(d).size=="1/2");save("size flick")
assert(T.progress(d,"bolt",1)==0,"a size change starts the stop over")
msg=step("nut 1 after size flick","scroll",-1,"bolt",1)
assert(d.bolts[1]==3 and msg:find("tick 1 / 2",1,true),msg)
-- Tightening a full nut is refused and leaves the half stroke alone.
ok=act("scroll",1,"bolt",1)
assert(not ok and d.bolts[1]==3 and T.progress(d,"bolt",1)==1)
msg=step("nut 1 completes","scroll",-1,"bolt",1)
assert(d.bolts[1]==2 and msg:find("stop 2 / 3",1,true),msg)
-- Alternating directions never adds up to a stop.
step("nut 1 tighten tick","scroll",1,"bolt",1)
step("nut 1 loosen tick","scroll",-1,"bolt",1)
assert(d.bolts[1]==2,"alternating half strokes moved the nut")
step("nut 1 loosen again","scroll",-1,"bolt",1)
assert(d.bolts[1]==1)
-- Empty hands halfway, then the same spanner.
step("nut 1 half","scroll",-1,"bolt",1)
step("empty hands","hands",0)
ok,why=act("scroll",-1,"bolt",1)
assert(not ok and why:find("Empty hands",1,true) and d.bolts[1]==1,tostring(why))
step("same spanner back","combo",0)
assert(T.current(d).tool=="combo" and T.current(d).size=="1/2")
step("nut 1 after hands","scroll",-1,"bolt",1)
assert(d.bolts[1]==0 or d.bolts[1]==1 and T.progress(d,"bolt",1)==1,"hands round trip moved the nut "..d.bolts[1])
note(d.bolts[1]==0 and "A half stroke survives Hands and back to the same spanner; one more scroll completed the stop"
 or "Hands and back to the same spanner restarted the stop")
turn("bolt",1,-1,0)
-- Half a stroke, then walk away.
step("nut 2 half","scroll",-1,"bolt",2)
assert(T.progress(d,"bolt",2)==1)
d=reopen("exit mid stroke")
assert(d.bolts[2]==3 and T.progress(d,"bolt",2)==0,"partial ticks never reach the save")
assert(T.current(d).tool=="combo" and T.current(d).size=="1/2")
assert(turn("bolt",2,-1,0)==6 and turn("bolt",3,-1,0)==6 and turn("bolt",4,-1,0)==6)
print("ok   tool, size, direction, hands and exit halfway through a stop")

-- 4. Hose left on, then the carb dropped at the engine ------------------------------
ok,why=lift("carb")
assert(not ok and why=="Disconnect vacuum" and d.loc.carb==0,tostring(why))
link("vacuum")
d=reopen("exit with all three hoses off")
assert(not d.links.fuel and not d.links.throttle and not d.links.vacuum and d.links.pump)
assert(lift("carb") and s.hand=="carb")
look(vec3(8,0,0))
local before=copy(d)
ok,why=act("drop",0)
assert(not ok and why=="Aim at a clear surface inside the bay" and s.hand=="carb" and same(before,d),tostring(why))
-- Alt X while looking at the open intake.
look(s.mount);step("drop carb at the engine","drop",0)
local carbId,carb=find("carb")
assert(carb and not carb.sleep and carb.z>.9 and d.loc.carb==-2 and not s.hand)
d=reopen("drive off while the carb falls")
carb=d.bay1000.items[carbId]
assert(carb and not carb.sleep and carb.z>.9,"carb resumes its fall")
settle("carb lands")
carb=d.bay1000.items[carbId]
local dx,dy=carb.x-s.mount.x,carb.y-s.mount.y
assert(carb.z<.01 and math.sqrt(dx*dx+dy*dy)<.2,fmt("carb at %.2f %.2f %.2f",carb.x,carb.y,carb.z))
gap(fmt("Dropped at the engine, the carb falls through the intake and engine to the floor %.2f m from the point under the mount. bay1000 supports have no car, engine or intake box.",math.sqrt(dx*dx+dy*dy)))
verify("Carb on the floor under the engine: is it visible and can it be picked up past the body? bay1000 ray uses castRayStatic, which does not see vehicles.")
fault("carb off","Carb missing",-1,false)
recover(carbId)
carb=d.bay1000.items[carbId]
assert(carb.sleep and carb.z>.5 and carb.y>6.5,fmt("carb recovered to %.2f %.2f %.2f",carb.x,carb.y,carb.z))
d=reopen("reload after recovery")
assert(d.bay1000.items[carbId].source=="carb" and d.loc.carb==-2)
print("ok   hoses off across reload, carb dropped under the car and recovered to the shelves")

-- 5. Reassembly in the wrong order ---------------------------------------------------
grab(baseId)
misfit("base with no carb","Check assembly order")
local rest=copy(d.bay1000.items[baseId])
d=reopen("exit gripping the base")
assert(not s.grip10,"a gripped item is not carried across an exit")
local b=d.bay1000.items[baseId]
assert(b and b.x==rest.x and b.y==rest.y and b.z==rest.z,"base stays on the lid")
grab(quadId)
misfit("4V carb on the 2V intake","Incompatible intake flange")
place(1.2,"4V carb back down")
grab(carbId);seat("seat 2V carb from the shelf")
assert(A.installed(d)=="carb" and d.bay1000.items[carbId]==nil and d.bay1000.equipped.carb==carbId)
for i=1,3 do assert(turn("bolt",i,1,3)==6,"nut "..i) end
assert(turn("bolt",4,1,2)==4)
grab(baseId)
misfit("base over a loose nut","Tighten all four carb nuts first")
place(-.6,"base down")
print("ok   base, 4V carb and loose nut refused, 2V carb back from the shelf")

-- 6. Starting an unfinished build ----------------------------------------------------
fault("no hoses","No fuel supply",-1,true)
link("fuel");link("throttle")
fault("vacuum off","Vacuum leak",2,false)
d=reopen("exit with vacuum off and one nut loose")
fault("vacuum still off after reload","Vacuum leak",2,false)
link("vacuum")
fault("one nut loose","Loose nuts: 1",1,false)
link("throttle")
fault("linkage off","Linkage off / idle only",1,true)
link("throttle")
assert(turn("bolt",4,1,3)==2)
local value,blocked,reason=A.fault(d)
assert(value==0 and blocked==false and reason==nil,tostring(reason))
assert(A.top(d)==1)
gap("A.fault reports a clean start with the base, filter and lid off. No start check covers the air cleaner stack or the wing nut.")
print("ok   no fuel, vacuum leak, loose nut and linkage off each reported before a clean start")

-- 7. Air cleaner back, lid first ------------------------------------------------------
grab(lidId)
misfit("lid before base and filter","Check assembly order")
place(-2.4,"lid down")
grab(baseId);seat("seat base")
grab(filterId);seat("seat filter from the bench")
grab(lidId);seat("seat lid")
assert(d.loc.lid==0 and d.loc.nut==0 and not d.captive1000 and d.wing==0)
assert(turn("lift","nut",1,3)==3)
value,blocked,reason=A.fault(d)
assert(value==0 and blocked==false and reason==nil,tostring(reason))

-- 8. Nothing lost --------------------------------------------------------------------
d=reopen("final reload")
for k,n in pairs(start) do
 local want=k=="quad" and -2 or n
 assert(d.loc[k]==want,fmt("%s at %d, started at %d",k,d.loc[k],n))
end
assert(same(d.owned,owned),"part records changed "..tostring(diff(owned,d.owned,"owned")))
assert(d.business.cash==900,"cash "..tostring(d.business.cash))
assert(count(d.bay1000.items)==1 and d.bay1000.items[quadId].source=="quad")
assert(d.bay1000.equipped.carb==carbId and d.bay1000.equipped.base==baseId and d.bay1000.equipped.filter==filterId and d.bay1000.equipped.lid==lidId)
for i=1,4 do assert(d.bolts[i]==3) end
for i=1,8 do assert(d.rail[i]==3) end
assert(d.links.fuel and d.links.throttle and d.links.vacuum and d.links.pump)
value,blocked,reason=A.fault(d)
assert(value==0 and blocked==false and reason==nil,tostring(reason))
print("ok   every part on the engine, bench or floor once, records and cash intact, clean start after reload")

-- Read from workshop.lua and bay1000.lua, not exercised by this harness.
gap("A gripped item is session only and returns to where it was picked up after an exit. A stock part from a lift or take stays in hand across the exit (loc -1).")
verify("Hood released at the grille, then drive off. The latch state lives in the vehicle couplers, nothing in workshop.lua relatches it, and the tick closes the bay above 0.8 m/s.")
verify("Pull the bottom item of a stack, then exit. The top item falls into the gripped item's recorded footprint, so by the code both can be saved overlapping.")
verify("Carry a head or cam (S.carry) and walk off. By the carry1000 rules the unit is already back in shelf stock, so it should reappear on the rack, not on the floor.")
""")
g=vm.globals()
for name,tag in (("notes","NOTE"),("gaps","GAP"),("live","LIVE")):
    t=g[name]
    for i in range(1,len(t)+1):
        print(tag,t[i])
print("PASS Daily Driver careless player across nine reloads: wrong order, carried and gripped parts at exit, carb dropped under the car and recovered, scattered parts, hoses, loose nut, incomplete starts, half strokes and no lost items")
