"""0.11.0 Daily Driver 2V-to-4V swap, interrupted by real save and restore round trips.

File 05 is created by scenarios.prepare and every accepted action is saved through
workshop.lua's own persist and reopened through its loadRecord, with an in-memory JSON filesystem.
bay1000.act drives every turn, placement, pickup, drop and fit. Lifts, bench takes and
fittings mirror the workshop act branches. Tools are chosen with tools1000.select only.
Breaches of the 0.11.0 rule that interacting, retired recommendation or inspecting never equips a tool
print as PENDING lines and fail the run after the save checks. Run with lupa from the
project root."""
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
quatFromDir=quatFromEuler
function castRayStatic() return 4 end
core_camera={getPosition=function() return eye end,getForward=function() return f end}
function look(p) eye=p+vec3(0,-.44,.86);f=(p-eye):normalized() end
""")
for name in "top bottom fleet shop business assembly tools1000 loose1000 bounds1000 fixtures1000 minors1000 heads1000 pistons1000 carry1000 bundle1000 direct1000 bay1000 wrench105 scenarios".split():
    vm.globals()["shadetree_"+name]=vm.execute(Path('mod/lua/ge/extensions/shadetree',name+'.lua').read_text(encoding='utf-8-sig'))
# The private record loader and writer, sharing one set of path upvalues.
workshop=Path('mod/lua/ge/extensions/shadetree/workshop.lua').read_text(encoding='utf-8-sig')
vm.globals().workshop1100=vm.execute(workshop.rsplit("return M",1)[0]+"return {load=loadRecord,persist=persist}")
vm.execute("""
local A,B,T,W,SC=shadetree_assembly,shadetree_bay1000,shadetree_tools1000,shadetree_wrench105,shadetree_scenarios
local load,persist=workshop1100.load,workshop1100.persist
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
pending={}
local function contract(ok,msg) if not ok then pending[#pending+1]=msg end end

-- Disk. Every write and every read is a separate JSON round trip.
files={}
function jsonWriteFile(p,d) files[p]=reload_save(d);return true end
function jsonReadFile(p) if files[p]~=nil then return reload_save(files[p]) end end
FS={fileExists=function(_,p) return files[p]~=nil end}
guihooks={trigger=function() end}
shadetree_installed={model=function(_,_,m) return m end}
shadetree_spark={sound=function() end}

-- Session --------------------------------------------------------------------
local s
-- workshop begin(): loadRecord, a fresh session, bay prepare, then any part in hand.
local function open(label)
 local d,msg=load()
 assert(d and msg==nil,label..": "..tostring(msg))
 s={data=d,centre=vec3(0,0,0),bench=vec3(2,1,.9),mount=vec3(0,1,1),rot=Q,pos={},objects={},rear1000=true}
 B.prepare(d)
 for _,k in ipairs(A.parts) do if d.loc[k]==-1 then s.hand=k end end
 return d
end
-- workshop save(): reconcile the bay, then persist validates, writes and reads back.
local function save(label)
 B.reconcile(s)
 assert(persist(s.data),label..": persist refused the save")
end
local function act(cmd,delta,a,k)
 return B.act(s,cmd,delta,function() return a,k,s.mount end)
end
-- sandbox1000: an accepted bay action is saved at once.
local function step(label,cmd,delta,a,k)
 local ok,msg=act(cmd,delta,a,k)
 assert(ok==true,label..": "..tostring(msg))
 save(label)
 return msg
end
-- workshop act, a=="lift": the rules decide, then the part is in hand.
local function lift(k)
 local ok,why=A.lift(s.data,k)
 if ok then s.data.loc[k]=-1;s.hand=k;save("lift "..k) end
 return ok,why
end
-- a=="take": a part from its bench square.
local function take(k)
 assert(s.data.loc[k]>0,k.." is not on the bench")
 s.data.loc[k]=-1;s.hand=k;save("take "..k)
end
-- a=="link": the curved line redirects fuel to the pump end while it is off.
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
local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function place(x,label)
 look(vec3(x,5,0))
 step(label,"use",0)
 assert(not s.hand and not s.grip10,label..": still held")
end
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
local function level(a,k)
 local d=s.data
 if a=="rail" then return d.rail[k] elseif a=="bolt" then return d.bolts[k] end
 return d.wing
end
-- Scroll until the fastener reaches target. Returns the number of accepted scrolls.
local function turn(a,k,delta,target)
 look(s.mount)
 local n=0
 while level(a,k)~=target do
  n=n+1;assert(n<=12,fmt("%s %s stuck at %d",a,tostring(k),level(a,k)))
  step(fmt("%s %s",a,tostring(k)),"scroll",delta,a,k)
 end
 return n
end
-- A wrong fit leaves the hardware, the save and the selected tool unchanged.
local function refused(label,a,k,delta)
 look(s.mount)
 local before,lv,c=copy(s.data),level(a,k),T.current(s.data)
 local first
 for i=1,6 do
  local ok,msg=act("scroll",delta,a,k)
  assert(not ok,label..": turned with "..c.label)
  first=first or msg
 end
 assert(level(a,k)==lv and same(before,s.data),label..": changed "..tostring(diff(before,s.data,"save")))
 local now=T.current(s.data)
 assert(now.tool==c.tool and now.size==c.size and now.torque==c.torque,label..": tool changed to "..now.label)
 assert(T.progress(s.data,a,k)==0,label..": partial progress")
 return tostring(first)
end
-- 0.11.0: interacting, retired recommendation and inspecting never equip a tool. Hardware never moves.
local function untouched(label,cmd,a,k)
 look(s.mount)
 local d=s.data
 local before,c=copy(d),T.current(d)
 act(cmd,0,a,k)
 local now=T.current(d)
 contract(now.tool==c.tool and now.size==c.size and now.torque==c.torque,
  fmt("%s: %s on %s %s equipped %s",label,cmd,a,tostring(k),now.label))
 d.business.tools1000=copy(before.business.tools1000)
 assert(same(before,d),label..": "..cmd.." changed "..tostring(diff(before,d,"save")))
end

-- 1. File 05 Daily Driver, created and opened the way the picker does it ---------
assert(SC.open())
assert(SC.prepare(5,function(p,d) jsonWriteFile(p,d);return A.valid(jsonReadFile(p)) end))
SC.close()
assert(SC.select(5))
local file,backup=SC.paths()
assert(files[file] and not files[backup])
local d=open("first open")
assert(d.projectName=="Daily Driver" and d.business.careerSlot==5 and d.business.economy and d.business.cash==900)
assert(A.installed(d)=="carb" and A.manifold(d)=="iron" and d.loc.oldL==0 and d.loc.oldR==0)
assert(d.loc.dual>0 and d.loc.quad>0 and d.loc.newL>0 and d.loc.newR>0,"4V parts on the bench")
assert(d.links.fuel and d.links.throttle and d.links.vacuum and d.links.pump)
assert(A.fault(d)==0 and d.business.tools1000==nil)
-- The player picks the tool. Nothing in this file calls recommend.
assert(T.select(d,"combo","9/16"));save("select combo 9/16")

-- 2. Air cleaner, set down piece by piece, linkage off ---------------------------
assert(turn("lift","nut",-1,0)==3)
assert(T.current(d).size=="9/16","the wing nut is turned by hand")
look(s.mount);step("lift lid","use",0,"lift","nut")
assert(s.hand=="lid" and d.captive1000 and d.loc.nut==-2)
place(-2,"set lid down")
assert(lift("filter"));place(-1.4,"set filter down")
assert(lift("base"));place(-.8,"set base down")
assert(A.top(d)==1 and d.loc.lid==-2 and d.loc.filter==-2 and d.loc.base==-2)
link("fuel");link("throttle")
assert(not d.links.fuel and not d.links.throttle and d.links.vacuum and d.links.pump)

-- 3. Wrong wrench on the carb nuts ------------------------------------------------
local msg=refused("9/16 on carb nut","bolt",1,-1)
assert(msg:find("does not fit",1,true) and not msg:find("1/2",1,true),msg)
untouched("9/16 at the carb","use","bolt",1)
untouched("9/16 at the carb","recommend","bolt",1)
assert(W.press(s,"inspect",true) and s.inspect105)
refused("9/16 with inspection held","bolt",2,-1)
untouched("9/16 with inspection held","use","bolt",2)
W.press(s,"inspect",false)
assert(T.select(d,"flat","flat"));save("select flat")
refused("screwdriver on carb nut","bolt",1,-1)
assert(T.select(d,"combo","1/2"));save("select combo 1/2")
assert(turn("bolt",1,-1,0)==6 and turn("bolt",2,-1,0)==6)
look(s.mount)
msg=step("half a stop on nut 3","scroll",-1,"bolt",3)
assert(d.bolts[3]==3 and T.progress(d,"bolt",3)==1 and msg:find("tick 1 / 2",1,true),msg)
local ok,why=lift("carb")
assert(not ok and why=="Disconnect vacuum" and d.loc.carb==0,tostring(why))
-- Pick the lid back up and drop it. The save lands while it is still falling.
local lidId=find("lid")
grab(lidId)
look(vec3(-2,5,.6));step("drop lid","drop",0)
assert(not s.grip10 and not d.bay1000.items[lidId].sleep and d.bay1000.items[lidId].z>.3,"lid in the air")
print("ok   carb exposed, wrong wrenches refused, mid-job state saved")

-- 4. Damaged saves recover the previous file or stay untouched ----------------------
local saved=copy(d)
assert(same(saved,jsonReadFile(file)),"disk differs from the session")
do
 local good,prev=copy(files[file]),copy(files[backup])
 files[file].business.tools1000.tool="impact"
 local r,status=load()
 assert(r and status=="Recovered backup" and same(r,prev),"unowned tool: "..tostring(status))
 files[backup].bay1000.items[lidId].source="carb"
 local before,beforeBak=copy(files[file]),copy(files[backup])
 r,status=load()
 assert(r==nil and status=="Invalid workshop save / preserved on disk",tostring(status))
 assert(same(files[file],before) and same(files[backup],beforeBak),"a rejected save was overwritten")
 files[file],files[backup]=good,prev
end

-- 5. Restore 1: loose parts, captive wing nut, links, nuts and tool ------------------
local old=d
d=open("restore 1")
assert(d~=old and same(saved,d),"restore 1 changed "..tostring(diff(saved,d,"save")))
assert(not s.hand and not s.grip10)
assert(d.wing==0 and d.captive1000 and d.loc.nut==-2)
assert(d.loc.lid==-2 and d.loc.filter==-2 and d.loc.base==-2 and d.loc.carb==0)
assert(count(d.bay1000.items)==3)
for _,k in ipairs({"lid","filter","base"}) do
 local id,v=find(k)
 assert(v and v.source==k and B.hidden(d,k),k.." lost its bay item")
 local w=saved.bay1000.items[id]
 assert(v.x==w.x and v.y==w.y and v.z==w.z and v.yaw==w.yaw,k.." moved")
end
assert(B.hidden(d,"nut"),"the captive wing nut rides with the lid")
assert(not d.links.fuel and not d.links.throttle and d.links.vacuum and d.links.pump)
assert(d.bolts[1]==0 and d.bolts[2]==0 and d.bolts[3]==3 and d.bolts[4]==3)
local c=T.current(d)
assert(c.tool=="combo" and c.size=="1/2","tool "..c.label)
assert(T.progress(d,"bolt",3)==0,"partial ticks never reach the save")
for i=1,200 do B.step(s,.016) end
local lid=d.bay1000.items[lidId]
assert(lid.sleep and lid.z<.01,"restored lid finishes its fall")
save("lid settled")
look(s.mount)
msg=step("nut 3 after restore","scroll",-1,"bolt",3)
assert(d.bolts[3]==3 and msg:find("tick 1 / 2",1,true),msg)
step("nut 3 second tick","scroll",-1,"bolt",3)
assert(d.bolts[3]==2)
assert(turn("bolt",3,-1,0)==4)
link("vacuum")
ok,why=lift("carb")
assert(not ok and why:find("1 carb nut still tight",1,true) and d.loc.carb==0,tostring(why))
assert(turn("bolt",4,-1,0)==6)
assert(lift("carb"));place(-.2,"set 2V carb down")
assert(A.effect(d)==-1 and A.top(d)==0)
print("ok   restore 1: placed parts, captive nut, links, nuts and tool intact, partial tick dropped")

-- 6. Intake bolts with the wrong wrench, then the ratchet ---------------------------
local cash=d.business.cash
assert(T.buy(d,5));save("buy ratchet")
assert(d.business.cash==cash-89 and d.business.tools1000.owned.ratchet and #d.business.journal==1)
assert(T.select(d,"ratchet","1/2"));save("select ratchet 1/2")
msg=refused("1/2 ratchet on intake bolt","rail",1,-1)
assert(msg:find("does not fit",1,true) and not msg:find("9/16",1,true),msg)
untouched("1/2 ratchet at the intake","use","rail",1)
untouched("1/2 ratchet at the intake","recommend","rail",1)
assert(W.press(s,"inspect",true) and s.inspect105)
refused("1/2 ratchet with inspection held","rail",5,-1)
untouched("1/2 ratchet with inspection held","use","rail",5)
W.press(s,"inspect",false)
assert(T.current(d).tool=="ratchet" and T.current(d).size=="1/2","1/2 ratchet stays selected")
assert(T.select(d,"torque","9/16"));save("select torque 9/16")
refused("torque wrench loosening","rail",1,-1)
assert(T.select(d,"ratchet","9/16"));save("select ratchet 9/16")
for i=1,6 do assert(turn("rail",i,-1,0)==3,"rail "..i) end
look(s.mount);step("rail 7 one stop","scroll",-1,"rail",7)
assert(d.rail[7]==2 and d.rail[8]==3)
ok,why=lift("iron")
assert(not ok and why=="2 intake bolts still tight" and d.loc.iron==0,tostring(why))
local carbId=find("carb")
grab(carbId)

-- 7. Restore 2: purchase, selection, rails and a part that was in the hand ------------
saved=copy(d)
d=open("restore 2")
assert(same(saved,d),"restore 2 changed "..tostring(diff(saved,d,"save")))
assert(not s.grip10 and not s.hand,"a gripped item is not carried across a restore")
local carb=d.bay1000.items[carbId]
assert(carb and carb.source=="carb" and d.loc.carb==-2)
assert(carb.x==saved.bay1000.items[carbId].x and carb.y==saved.bay1000.items[carbId].y and carb.z==saved.bay1000.items[carbId].z)
assert(d.business.cash==cash-89 and d.business.tools1000.owned.ratchet and #d.business.journal==1)
c=T.current(d)
assert(c.tool=="ratchet" and c.size=="9/16","tool "..c.label)
for i=1,6 do assert(d.rail[i]==0) end
assert(d.rail[7]==2 and d.rail[8]==3)
assert(not d.links.fuel and not d.links.throttle and not d.links.vacuum and d.links.pump)
ok,why=lift("iron")
assert(not ok and why=="2 intake bolts still tight",tostring(why))
assert(turn("rail",7,-1,0)==2 and turn("rail",8,-1,0)==3)
assert(lift("iron") and s.hand=="iron")

-- 8. Restore 3 with the iron manifold in hand --------------------------------------
saved=copy(d)
d=open("restore 3")
assert(same(saved,d) and d.loc.iron==-1 and s.hand=="iron","the manifold returns to the hand")
place(.4,"set iron intake down")
assert(not A.manifold(d) and d.loc.iron==-2)
assert(lift("oldL"));place(1.0,"set old gasket A down")
assert(lift("oldR"));place(1.6,"set old gasket B down")
take("newL");seat("seat fresh gasket A")
take("newR");seat("seat fresh gasket B")
assert(d.loc.newL==0 and d.loc.newR==0)
take("dual");seat("seat 4V intake")
assert(A.manifold(d)=="dual" and A.mount(d)=="353-4V")
-- Centre outward. Bolt 8 is missed on purpose.
for _,i in ipairs({4,5,3,6,2,7,1}) do assert(turn("rail",i,1,3)==3,"rail "..i) end
assert(d.rail[8]==0)
take("quad");seat("seat four-barrel")
assert(A.installed(d)=="quad")
assert(T.select(d,"ratchet","1/2"));save("select ratchet 1/2")
for i=1,3 do assert(turn("bolt",i,1,3)==3,"nut "..i) end
assert(turn("bolt",4,1,2)==2)
link("fuel");link("throttle");link("vacuum")
assert(d.links.fuel and d.links.throttle and d.links.vacuum and d.links.pump)

-- 9. Missed carb nut blocks the base, then the stack goes back on ------------------
local baseId=find("base")
grab(baseId)
look(s.mount)
ok,why=act("use",0)
assert(not ok and why=="Tighten all four carb nuts first" and s.grip10==baseId and d.loc.base==-2,tostring(why))
place(-.8,"base back down")
assert(turn("bolt",4,1,3)==1)
grab(baseId);seat("seat base")
assert(d.loc.base==0 and d.bay1000.items[baseId]==nil and d.bay1000.equipped.base==baseId)
local filterId=find("filter")
grab(filterId);seat("seat filter")
grab(lidId);seat("seat lid")
assert(d.loc.lid==0 and d.loc.nut==0 and not d.captive1000 and d.wing==0)
assert(turn("lift","nut",1,3)==3)

-- 10. The missed intake bolt shows at start, then the engine runs -------------------
local value,blocked,reason=A.fault(d)
assert(reason=="Loose intake bolts: 1",tostring(reason))
assert(T.next(d,1))
assert(turn("rail",8,1,3)==3)
assert(T.next(d,-1));save("restore 1/2 ratchet")
value,blocked,reason=A.fault(d)
assert(value==0 and blocked==false and reason==nil,tostring(reason))
assert(A.testFault(d)==nil)
local loose,profile=A.effect(d)
assert(loose==0 and profile=="quad")
saved=copy(d)
d=open("restore after the swap")
assert(same(saved,d),"final restore changed "..tostring(diff(saved,d,"save")))
value,blocked,reason=A.fault(d)
assert(value==0 and blocked==false and reason==nil,tostring(reason))
assert(A.installed(d)=="quad" and A.manifold(d)=="dual" and A.describe(d,"quad"):find("Performance 4V",1,true))
assert(d.loc.carb==-2 and d.loc.iron==-2 and d.loc.oldL==-2 and d.loc.oldR==-2)
assert(count(d.bay1000.items)==4)
for _,k in ipairs({"carb","iron","oldL","oldR"}) do local _,v=find(k);assert(v and v.source==k,k) end
assert(d.bay1000.equipped.base==baseId and d.bay1000.equipped.filter==filterId and d.bay1000.equipped.lid==lidId)
c=T.current(d)
assert(c.tool=="ratchet" and c.size=="1/2" and not s.hand)
for i=1,8 do assert(d.rail[i]==3) end
for i=1,4 do assert(d.bolts[i]==3) end
print("ok   restores 2 and 3, gaskets, 4V intake and carb, missed fasteners caught, engine ready after reload")
""")
issues=[vm.globals().pending[i] for i in range(1,len(vm.globals().pending)+1)]
for s in issues:
    print("PENDING",s)
assert not issues,f"{len(issues)} tool selection changes on interact, retired recommendation or inspect"
print("PASS Daily Driver 2V-to-4V swap across four save restores: loose parts, captive nut, links, fasteners, tools, wrong wrenches, missed fasteners and a clean start")
