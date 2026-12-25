"""Road smells build up, are written down, and age out. Wes talks only about the slip."""
from pathlib import Path
h=Path('tests/fair096_fuel.py').read_text(encoding='utf8')
exec(h[:h.index('case("loose plug"')].replace("'phase260',","'phase260','chassis',"))
L.globals()['V']=L.execute(Path('mod/lua/common/stgRival098.lua').read_text(encoding='utf-8-sig'))
case("smells build up","""
local leak={water=0,oil=0,waterAt="upper",oilAt="rear"}
H.leaks096=function() return leak end
local cool=190
d=car();said={}
local function go(sec) for i=1,sec*8 do if N.step(9,d,800,40,195,cool,.125) then end end end
go(60);assert(#said==0 and not N.felt099(d),said[1])
leak.water=.3;go(20);assert(said[1]=="Faint sweet smell" and #said==1,said[1]);go(400);assert(#said==1,"faint one nags")
leak.water=.8;go(20);assert(said[2]=="Strong sweet smell" and #said==2);go(250);assert(#said==3)
assert(N.felt099(d):find("Sweet smell"));for _,x in ipairs(said) do plain(x) end
assert(H.valid(d.health))
leak.water=0;leak.oil=.6;leak.oilAt="pan";local n=#said;go(60);assert(#said==n,"a pan drip lands on the ground")
leak.oilAt="coverL";go(20);assert(said[#said]=="Strong smell of burnt oil")
leak.oil=0;cool=229;go(20);assert(said[#said]:find("hot smell"),said[#said]);cool=190
-- Fixed: gone after ten minutes or so of driving, not before.
go(300);assert(N.felt099(d));go(500);assert(not N.felt099(d),N.felt099(d))
-- A cold engine has nothing to smell.
d=car();said={};leak.water=.9;for i=1,400 do N.step(9,d,800,40,90,90,.125) end;assert(#said==0,said[1])
""")
case("chassis symptoms reach the notebook","""
d=car();N.step(9,d,800,40,190,190,.125)
N.road(d,"brakeHot");N.road(d,"chirp")
assert(N.step(9,d,800,40,190,190,.125) and N.changed099,"not saved")
assert(N.felt099(d)=="Hot brake smell.",N.felt099(d))
d.health.road0991.later="x";assert(not H.valid(d.health));d.health.road0991.later=3;assert(H.valid(d.health) and N.felt099(d))
""")
case("Wes","""
local function race(t) local r={opponent="Wes",physical=true,valid=true,win=false,rt=.4,quarter=17,otherET=15,otherRT=.2,result="Loss"};for k,v in pairs(t) do r[k]=v end return r end
local seen={}
local function say(runs,score) local x=V.talk(runs,score);if x then print(" "..x.text);assert(#x.text<150);for _,w in ipairs({"filter","plug","piston","timing","carb","gasket","lean"}) do assert(not x.text:lower():find(w)) end end return x and x.text end
assert(not V.talk({},nil) and not V.talk({race({opponent="Jimmy"})}) and not V.talk({race({ticket=1})}))
assert(say({race({quarter=18})}):find("hot dog"))
assert(say({race({quarter=16.4})}):find("1.4 back"));assert(say({race({quarter=15.5})}):find("0.50 back"));assert(say({race({quarter=15.1})}):find("sweat"))
assert(say({race({quarter=16.2}),race({quarter=17})}):find("0.8 quicker"));assert(say({race({quarter=17.5}),race({quarter=17})}):find("0.5 slower"))
assert(say({race({quarter=14.9})}):find("still lost"));assert(say({race({rt=2.1})}):find("2.1 seconds"))
assert(say({race({win=true,quarter=14.5})},{w=1,l=2}):find("423"));assert(say({race({win=true,quarter=15.2})},{w=2,l=2}):find("Kingsnake"))
assert(say({race({win=true,quarter=12})},{w=3,l=2}):find("3.0 seconds"));assert(say({race({win=true,quarter=14.9})},{w=4,l=0}):find("rounding"))
assert(say({race({valid=false,result="Red light"})}):find("before the tree"));assert(not V.talk({race({valid=false,result="Wrong lane"})}))
""")
case("driver smells it in chase view, a distant bystander does not","""
local find=scenetree.findObjectById
local far=setmetatable({},{__sub=function() return {length=function() return 9 end} end})
scenetree.findObjectById=function() return {getPosition=function() return far end} end
H.leaks096=function() return {water=.9,oil=0} end
local keep=be
be={getPlayerVehicleID=function() return 9 end};d=car();said={}
for i=1,300 do N.step(9,d,800,40,195,190,.125) end;assert(said[1]=="Strong sweet smell",said[1])
be={getPlayerVehicleID=function() return 3 end};d=car();said={}
for i=1,300 do N.step(9,d,800,40,195,190,.125) end;assert(#said==0,said[1])
be=keep;scenetree.findObjectById=find
""")
