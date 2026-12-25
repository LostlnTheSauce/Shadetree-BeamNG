"""From Scratch work card for 0.14. Reads the real story 10 save the way
scratch130.py builds it, then checks the first-start card against the story
card, hands-full flips, stock and rebound key labels, the crane grip warning
and that finder130 still recognises the card titles.
No renderer, room collisions or human discovery in this test.
"""
from pathlib import Path
exec(Path("tests/rebuild1100.py").read_text(encoding="utf8").split('vm.execute("""\nshadetree_spark')[0])
src=Path('mod/lua/ge/extensions/shadetree')
for k in "parts120 handling stand battery130 dipstick130 saves800 clock600 controls800 story800 finder130".split():
    vm.globals()["shadetree_"+k]=vm.execute((src/(k+".lua")).read_text(encoding="utf8"))
story=(src/"story800.lua").read_text(encoding="utf8")
# Only the stock help130 tokens are remapped. "Alt + wheel" never was.
assert "Alt + wheel" not in story and "Use Tab to lift" not in story
vm.execute("""
shadetree_spark.sound=function()end
shadetree_systems.sound=function()end
local files={}
function jsonReadFile(p) if files[p] then return reload_save(files[p]) end end
function jsonWriteFile(p,d) files[p]=reload_save(d);return true end
FS={fileExists=function(_,p) return files[p]~=nil end}
local Saves=shadetree_saves800
local id=assert(Saves.create({story=10,name="Guide 140",cash=0}))
assert(Saves.activate(id).story==10)
local d=assert(jsonReadFile(Saves.paths(id)))
local St,ctl=shadetree_story800,shadetree_controls800
local function has(s,x) return type(s)=="string" and s:find(x,1,true)~=nil end
local seen={}
local function card(w,title)
 local g=St.guide(d,w)
 assert(g and g.title and g.objective and g.tip,"empty card")
 if title then assert(g.title==title,"wanted "..title.." got "..g.title.." / "..g.objective) end
 for _,x in ipairs({g.objective,g.tip}) do
  assert(not has(x,"Alt + wheel") and not has(x,"Spanner."),x)
  local out=ctl.help130(x)
  assert(not out:find("\\1",1,true),out)
 end
 seen[#seen+1]=g.title.."  |  "..g.objective
 return g
end

-- First start: the real save, the block upright and bare.
local s,b=d.service,d.bottom
assert(d.business.careerSlot==10 and s.stage=="stand" and s.index==0)
assert(not b.crank and d.top.cam==0 and d.top.head[1]==0)
local intro=St.get(10,"Sam")
assert(intro.title=="From Scratch" and intro.spot=="stand")
local g=card(nil,"Blue engine stand")
-- The story card and the first work card name the same control and result.
for _,x in ipairs({intro.objective,g.objective}) do
 assert(has(x,"silver crossbar") and has(x,"upside down") and has(x,"E"),x)
end
assert(not has(intro.objective,"grip to flip"),intro.objective)
assert(has(intro.tip,"center workbench") and has(intro.tip,"Esc"),intro.tip)
assert(g.objective:find("^Press E"),g.objective)

-- The crossbar refuses full hands, so the card asks to set things down first.
for _,w in ipairs({{carry={kind=3}},{grip10="crate_shortblock_main1"},{hand="ratchet"}}) do
 local h=card(w,"Blue engine stand")
 assert(h.objective:find("^Set down what you are holding") and has(h.objective,"upside down"),h.objective)
end
assert(card({},"Blue engine stand").objective:find("^Press E"))

-- Upside down: carrying the crank is the right next move, not a refusal.
s.index=4
card(nil,"Crankshaft")
assert(card({carry={kind=3}},"Crankshaft").objective:find("^Take the crank"))
b.crank=true
assert(card(nil,"Main caps").objective=="Fit main cap 1 of 5 over the crank journals.")
for i=1,5 do b.main[i]=true end
g=card(nil,"Main bolts")
assert(g.objective=="Tighten bolt 1   /   5/8 in" and g.progress=="0 of 10 secured",g.objective)
assert(has(g.tip,"65 ft-lb") and has(g.tip,"Alt Scroll") and has(g.tip,"Alt N / M"),g.tip)

-- Stock bindings, then a remap, through the same help130 used on the HUD.
core_input_bindings=nil
local stock=ctl.help130(g.tip)
assert(has(stock,"TAB") and has(stock,"ALT WHEEL") and has(stock,"ALT N / ALT M"),stock)
core_input_bindings={getControlForAction=function(k)
 return ({stg800_wheel="shift t",stg111_cycle="shift zaxis",stg1000_nmUp="ctrl m"})[k]
end}
local moved=ctl.help130(g.tip)
assert(has(moved,"SHIFT T") and has(moved,"SHIFT WHEEL") and has(moved,"ALT N / CTRL M") and not has(moved,"ALT WHEEL"),moved)
core_input_bindings=nil
for i=1,10 do b.mainBolt[i]=3 end

-- Mains done: pistons need the block upright again.
assert(has(card(nil,"Blue engine stand").objective,"upright"))
assert(card({carry={kind=4}},"Blue engine stand").objective:find("^Set down"))
s.index=0
g=card(nil,"Piston and rod")
assert(g.objective=="E   Take any assembly. Fit it in any empty bore.",g.objective)
assert(has(g.tip,"PISTONS") and has(g.tip,"center workbench"),g.tip)

-- The crane grip hoists an unfinished engine too. Say what is still missing.
local e=St.equipment130(d,{},9,"Hoist engine from stand")
assert(e.title=="Equipment" and e.objective=="E   Hoist engine from stand")
assert(has(e.tip,"Not ready") and has(e.tip,"Piston and rod"),e.tip)
assert(St.equipment130(d,{},24,"Flip stand 180°").tip:find("silver crossbar"))

-- finder130 still recognises the titles on the first cards.
core_camera={getPosition=function() return vec3(0,0,1.6) end,getForward=function() return vec3(0,1,0) end}
local S={data=d,centre=vec3(0,0,0),rot=quatFromEuler(0,0,0),bottomTargets={mainBolt1=vec3(3.5,4.4,1.1)}}
local function bearing(state,label)
 local x=St.guide(d)
 shadetree_finder130.point(S,x)
 assert(x.bearing and has(x.bearing,label),x.title.." -> "..tostring(x.bearing))
end
local index,crank,main,bolt=s.index,b.crank,b.main[1],b.mainBolt[1]
s.index,b.crank=0,false;bearing(nil,"Stand grip")
s.index,b.crank,b.main[1]=4,true,false;bearing(nil,"Shelf R")
b.main[1],b.mainBolt[1]=true,0;bearing(nil,"Bolt 1")
s.index,b.crank,b.main[1],b.mainBolt[1]=index,crank,main,bolt

-- An unfinished V8 in the car goes back out through the toolbox row.
s.stage="vehicle"
g=card(nil,"Back to the stand")
assert(g.objective:find("^Tab   Choose Lift engine"),g.objective)
assert(ctl.help130(g.objective):find("^TAB   Choose Lift engine"))
for _,x in ipairs(seen) do print(x) end
""")
print("PASS 0.14 From Scratch work card: first start matches story, hands-full flips, stock and rebound keys, crane warning, finder titles")
