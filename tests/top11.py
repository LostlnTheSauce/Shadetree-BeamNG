"""Isolated top-end sequencing, inventory and corruption regression."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

lua=LuaRuntime()
lua.globals().T=lua.execute(Path("mod/lua/ge/extensions/shadetree/top.lua").read_text())
lua.execute("""
local function repeat16(x)
 local list={}
 for i=1,16 do list[i]=x end
 return list
end
local t=T.new()
local s={index=0,stage="stand",covers={true,true},rockers=repeat16(true),rods=repeat16(true),lifters=repeat16(true)}
local d={top=t,service=s,loc={iron=0,dual=8},bottom={crank=true}}
local n=0
local function copy(a)
 if type(a)~="table" then return a end
 local result={}
 for k,v in pairs(a) do result[k]=copy(v) end
 return result
end
local function same(a,b)
 if type(a)~="table" then return a==b end
 for k,v in pairs(a) do assert(same(v,b[k]),k) end
 for k in pairs(b) do assert(a[k]~=nil) end
 return true
end
local function act(k,delta,expect)
 local before=copy(d)
 local ok,msg=T.act(d,k,delta or 0)
 assert(ok==(expect~=false),tostring(k).." "..msg)
 assert(type(msg)=="string" and T.valid(t))
 if not ok then assert(same(before,d)) end
 n=n+1
end
assert(T.valid(t) and not T.fault(t))
for k,v in pairs(t) do
 local broken=copy(t)
 broken[k]=nil
 assert(not T.valid(broken) and T.fault(broken))
 if type(v)=="table" then
   for i=1,#v do
     local bad=copy(t)
     bad[k][i]="bad"
     assert(not T.valid(bad))
   end
   broken[k]=copy(v);broken[k][0]=1
   assert(not T.valid(broken))
 end
end
for _,key in ipairs({"bolt17","bolt00","bolt","gasket3","stock2","valve17","head0",false}) do act(key,0,false) end
act("belt",2,false)
s.stage="vehicle";act("belt",0,false)
s.stage="stand";s.index=1;act("belt",0,false);s.index=0
local front={"belt","pump","balancer","cover","seal","chain","camgear","crankgear","cam"}
for cam=1,5 do
 s.lifters=repeat16(true)
 act("camgear",1,false)
 for j=1,#front do
   local k=front[j]
   if j==2 then
     act("balancer");assert(t.pump and not t.balancer)
     act("cover",0,false)
     act("balancer")
   elseif j<7 then act(front[j+1],0,false) end
   if j==9 then
     act("cam",0,false)
     s.lifters=repeat16(false)
   end
   act(k)
   assert(T.fault(t))
 end
 assert(t.stock[cam==1 and 1 or cam-1]>0)
 t.selected=9;act("cam",0,false)
 t.selected=cam
 if cam~=1 then act("cam",0,false);t.stock[cam]=1 end
 act("cam")
 assert(t.cam==cam and t.stock[cam]==0)
 act("chain",0,false);act("crankgear");act("camgear")
 for offset=-2,2 do
   while t.offset~=offset do act("camgear",t.offset<offset and 1 or -1) end
   if math.abs(offset)==2 then act("camgear",offset/2,false) end
   for j=6,1,-1 do act(front[j]) end
   assert((T.fault(t)~=nil)==(math.abs(offset)==2))
   for j=1,6 do act(front[j]) end
 end
 act("camgear",-1);act("camgear",-1)
 for j=6,1,-1 do act(front[j]) end
 assert(not T.fault(t))
end
for b=1,2 do
 local base=8*(b-1)
 local key="head"..b
 act("exhaust"..b);act(key,0,false)
 s.covers[b]=false
 act("gasket"..b,0,false)
 act("spring"..(base+1),0,false)
 for i=base+1,base+8 do
   for j=1,3 do act("bolt"..i,-1) end
   act("bolt"..i,-1,false)
 end
 d.loc.iron=0;act(key,0,false);d.loc.iron=8;act(key,0,false)
 for i=base+1,base+8 do s.rockers[i],s.rods[i]=false,false end
 act("spring"..(base+1));act(key,0,false);act("spring"..(base+1))
 act(key);assert(t.stock[6]==b)
 act("gasket"..b);t.selected=6;act(key);assert(not t.gasket[b])
 act("gasket"..b,0,false);act(key);act("gasket"..b)
 t.selected=10;if b==1 then act(key,0,false) else assert(t.stock[10]==1) end
 t.stock[10]=1;act(key);assert(t.head[b]==2 and t.stock[10]==0)
 for i=base+1,base+8 do
   act("spring"..i,0,false);act("valve"..i);act("spring"..i);act("valve"..i,0,false)
 end
 for i=base+1,base+8 do act("spring"..i);act("valve"..i) end
 act(key);assert(t.stock[10]==1)
 t.selected=8;t.stock[8]=1;act(key)
 assert(t.head[b]==3 and t.stock[8]==0)
 -- Any bolt turns first. Only pulling an end down before the middle pinches it.
 for _=1,2 do act("bolt"..(base+2),1) end
 assert(t.skew230 and t.skew230[b]==1)
 for _=1,2 do act("bolt"..(base+2),-1) end
 assert(t.skew230[b]==0)
 for i=base+1,base+8 do act("bolt"..i,1) end
 for pass=1,2 do for _,j in ipairs({5,4,3,6,7,2,8,1}) do act("bolt"..(base+j),1) end end
 assert(not T.nextBolt(t,b) and t.skew230[b]==0,"three passes from the middle are right")
 for i=base+1,base+8 do for _=1,3 do act("bolt"..i,-1) end end
 for _,j in ipairs({4,5,3,6,2,7,1,8}) do
   local i=base+j
   assert(T.nextBolt(t,b)==i)
   for _=1,3 do act("bolt"..i,1) end
   act("bolt"..i,1,false)
 end
 assert(not T.nextBolt(t,b) and t.skew230[b]==0)
 assert(T.fault(t));act("exhaust"..b);assert(not T.fault(t))
end
print("PASS "..n.." top-end actions including both banks, cam swaps, marks, torque, bare kits and blocked actions")
""")
