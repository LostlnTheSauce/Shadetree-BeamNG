"""A head comes off however many valves are still in it, and says what holds it."""
import sys,json
from pathlib import Path
from lupa.lua51 import LuaRuntime
src=lambda n:(Path("mod/lua/ge/extensions/shadetree")/(n+".lua")).read_text(encoding="utf-8-sig")
lua=LuaRuntime();g=lua.globals()
g.shadetree_heads1000=lua.execute(src("heads1000"));g.T=lua.execute(src("top"))
lua.execute("""
local H=shadetree_heads1000
local function fill(n,x) local a={} for i=1,n do a[i]=x end return a end
local function stand()
 return {top=T.new(),loc={iron=1,dual=1},service={stage="stand",index=0,rods=fill(16,false),rockers=fill(16,false),
  lifters=fill(16,false),covers={false,false},links={}},owned={quad={jet=2}},bottom={stroke=3.51,rod=5.7,crank=true},spark={timing=10},
  parts={empty510={}}}
end
local function free(d,b) for i=b*8-7,b*8 do d.top.bolt[i]=0 end d.top.exhaust[b]=false end
local d=stand()
d.loc.iron=0;assert(T.held099(d,1):find("Intake"));d.loc.iron=1
assert(T.held099(d,1):find("Exhaust"));d.top.exhaust[1]=false
d.service.rods[4]=true;assert(T.held099(d,1):find("pushrods"));d.service.rods[4]=false
assert(T.held099(d,1)=="8 head bolts still in",T.held099(d,1))
free(d,1);d.top.bolt[3]=2;assert(T.held099(d,1)=="1 head bolt still in")
d.top.bolt[3]=0;assert(T.held099(d,1)==nil)
for _,n in ipairs({0,3,8}) do
 d=stand();free(d,1)
 local before=0;for _,x in pairs(d.top.stock) do before=before+x end
 for i=1,n do
  d.top.spring[i],d.top.valve[i]=false,false
  d.parts.empty510["surgery:valve"..i],d.parts.empty510["surgery:spring"..i]=true,true
 end
 local ok,msg=T.act(d,"head1",0)
 assert(ok and d.top.head[1]==0,n.." "..tostring(msg))
 local after=0;for _,x in pairs(d.top.stock) do after=after+x end
 assert(after==before+1)
 -- A complete replacement brings its own valves.
 if n==8 then
  d.top.selected=6;d.top.stock[6]=1;d.heads1000=nil
  ok,msg=T.act(d,"head1",0)
  assert(ok and d.top.head[1]>0,msg)
  assert(d.top.valve[1] and next(d.parts.empty510)==nil)
 end
end
""")
print("PASS heads lift whole, half stripped and bare")
