"""A straightedge finds the bow a head really has, and carrying the head does not lose it."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime();G=Path('mod/lua/ge/extensions/shadetree')
vm.execute("package.path='mod/lua/common/?.lua;'..package.path;extensions={};vec3=function(x,y,z) return {x=x,y=y,z=z} end")
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health'):
    vm.globals()['shadetree_'+k]=vm.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
vm.globals()['shadetree_garage290']=vm.execute((G/'garage290.lua').read_text(encoding='utf-8-sig'))
vm.globals()['shadetree_carry1000']=vm.execute((G/'carry1000.lua').read_text(encoding='utf-8-sig'))
vm.execute(r"""
local E=require("stgEdge097")
local function held(bow,tools)
 local o={cargo={k="head",sku=6,wear=bow and {{key="head6",v={},warp097=bow}} or nil}}
 return {grip10="a",inspect105=true,data={business={economy=true,tools350=tools or {basic=true,edge097=true}},bay1000={items={a=o}}}},o
end
-- Without the tool there is nothing to press and nothing is given away.
local S=held(9,{basic=true});assert(E.act(S,"use",0)==nil and E.hint(S)==nil and not S.edge097)
-- Released inspection, another part or another tool puts the bar away.
S=held(9);S.inspect105=nil;assert(E.act(S,"use",0)==nil)
local function thickest(bow,line)
 local S,o=held(bow)
 for n=1,line do assert(E.act(S,"use",0)) end
 local m,best=S.edge097,0
 for i=1,12 do if E.slides(o,m.line,m.blade) then best=tonumber(E.hint(S):match("%.(%d+) blade")) end;E.act(S,"scroll",1) end
 return best
end
assert(thickest(nil,1)==0 and thickest(3,1)==3 and thickest(4,1)==4 and thickest(6.2,1)==6 and thickest(20,1)==15)
assert(thickest(9,4)==2 and thickest(9,2)==8,"bow runs end to end")
local S,o=held(6)
for n=1,4 do assert(E.act(S,"use",0) and S.edge097.line==n) end
assert(E.act(S,"use",0) and not S.edge097)
assert(E.act(S,"scroll",1)==nil,"wheel must turn the head again")
E.act(S,"use",0);local h=E.hint(S);assert(h:find("slides under") and not h:lower():find("warp") and not h:find("heat"),h)
-- Lifted off the shelf, held, set down and put back.
local H,A,C=shadetree_health,shadetree_assembly,shadetree_carry1000
local d=A.new();H.new(d);d.health.warp097={7,0}
for i=1,79 do d.health.damage[i]=0 end
local id=d.top.head[1];local sku=id+5
local t=H.beforePart(d,"head1");d.top.head[1]=0;d.top.stock[sku]=(d.top.stock[sku] or 0)+1;H.afterPart(d,t)
local S={data=d,carry={kind=2,id=sku,refit=true,n=1}}
local token,why=C.stow(S);assert(token,why)
local rec=d.carry1000.items[token.uid] or token
assert(E.bow({cargo=token})==7 or E.bow({cargo=rec})==7,"carried head lost its bow")
assert(C.check(d) and not d.health.shelf["head"..sku])
rec.wear[1].warp097=99;assert(not C.check(d));rec.wear[1].warp097=7;assert(C.check(d))
""")
print('PASS straightedge on four lines, blades, flat and bowed heads, no tool no reading, bow carried')
