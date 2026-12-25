"""Multiplayer pieces that need no game: record diffs, message framing and the paired tree."""
import json,random,copy,sys
from pathlib import Path
from lupa.lua51 import LuaRuntime
rt=LuaRuntime(unpack_returned_tuples=True)
load=lambda n:rt.execute(Path(n).read_text(encoding='utf-8'))
Y=load('mod/lua/common/stgSync100.lua');rt.globals().Y=Y
rt.execute('''
function same(a,b) if type(a)~=type(b) then return false end if type(a)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end for k in pairs(b) do if a[k]==nil then return false end end return true end
math.randomseed(7)
local function tree(d) local t={};for i=1,math.random(0,5) do local k=math.random()<.4 and i or "k"..math.random(1,9);t[k]=d>0 and math.random()<.5 and tree(d-1) or math.random(1,4) end return t end
local function mutate(t) for k,v in pairs(Y.copy(t)) do local r=math.random();if r<.12 then t[k]=nil elseif r<.3 then t[k]=tree(2) elseif type(v)=="table" then mutate(t[k]) end end if math.random()<.3 then t["n"..math.random(1,5)]=tree(1) end end
for n=1,4000 do
 local a={r=tree(4),s=tree(2)};local b=Y.copy(a);mutate(b.r);mutate(b.s);assert(same(a,Y.copy(a)))
 local ops=Y.diff(a,b);local c=Y.copy(a);local undo=Y.apply(c,ops)
 assert(undo,"apply "..n);assert(same(c,b),"diff "..n)
 Y.undo(undo);assert(same(c,a),"undo "..n)
 if same(a,b) then assert(#ops==0) end
 -- The total agrees between equal records however they were filled, and only then.
 local back={};local ks={};for k in pairs(b) do table.insert(ks,1,k) end;for _,k in ipairs(ks) do back[k]=Y.copy(b[k]) end
 assert(Y.tally(back)==Y.tally(b),"tally");if #ops>0 then local w=Y.copy(a);w.r.zz=n;assert(Y.tally(w)~=Y.tally(a),"tally blind") end
end
-- Money moves as an amount, so two purchases at once both count.
local d={business={cash=100}};local x,y=Y.copy(d),Y.copy(d);x.business.cash=70;y.business.cash=90
local p,q=Y.diff(d,x),Y.diff(d,y);Y.apply(d,p);Y.apply(d,q);assert(d.business.cash==60,"cash "..d.business.cash)
''')
rt.execute('''
function vec3() return {} end
notes={};guihooks={trigger=function(_,t) notes[#notes+1]=t end}
''')
src=Path('mod/lua/ge/extensions/shadetree/versus100.lua').read_text(encoding='utf-8')
rt.globals().SRC=src
rt.execute('''
wires={};who=1
local function side(id)
 local env=setmetatable({},{__index=_G})
 env.shadetree_crew100={on=function() return true end,rules=function() return {type="garage"} end,me=function() return id end,name=function(n) return n==1 and "Driver" or "Wes" end,
  send=function(m) wires[#wires+1]={to=3-id,m=m,at=now+.045} end}
 local f=loadstring(SRC);setfenv(f,env);return f()
end
now=0
local A,B=side(1),side(2)
local cars={{v=A,lane="Left",stage=2,arm=2.4,t=0,off=0},{v=B,lane="Right",stage=6.5,arm=6.8,t=0,off=0}}
for i=1,60*30 do
 local dt=1/60;now=now+dt
 for k=#wires,1,-1 do if wires[k].at<=now then local w=table.remove(wires,k);cars[w.to].v.receive(3-w.to,w.m) end end
 for n,c in ipairs(cars) do
  c.v.onUpdate(0,dt)
  if not c.green then
   local staged=now>c.stage;c.v.lane(c.lane)
   if now>c.arm then
    c.off=c.off-dt;if c.off<=0 then c.t=c.t+dt end
    local count=c.t-2.5-math.max(0,c.off)
    if count>=0 then c.green=now else
     if count> -1.4 and not c.amber then c.amber=now end
     c.off=math.max(0,c.off)+c.v.hold({},c.lane,staged,count,dt)
    end
   end
  end
 end
end
assert(cars[1].green and cars[2].green,"no green")
gap=math.abs(cars[1].green-cars[2].green);assert(gap<.07,"greens apart "..gap);assert(cars[1].green>6.8+2.4,"did not wait")
assert(cars[1].green-cars[1].amber>1.3)
A.finish({state="results",rt=.12,quarter=14.2,quarterSpeed=98});B.finish({state="results",rt=.05,quarter=14.24,quarterSpeed=97})
for _,w in ipairs(wires) do cars[w.to].v.receive(3-w.to,w.m) end
assert(A.last and B.last and A.last.who==-1 and B.last.who==1,"holeshot")
assert(A.judge({foul=true},{rt=1,et=1})==-1)
''')
print('greens apart',round(rt.globals().gap,4),'|',list(rt.globals().notes.values())[0]);print('PASS crew100')
