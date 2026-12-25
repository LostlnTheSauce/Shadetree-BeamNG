"""Stress the real shop, business and assembly Lua through long simulated workshop use.
Covers held parts, partial fastener progress, save/restore validity, inventory ledgers
and cash abuse. Run at project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
lua=LuaRuntime()
for mod in ('bottom','fleet','top','shop','assembly','business'):
    lua.globals()['shadetree_'+mod]=lua.execute(Path('mod/lua/ge/extensions/shadetree',mod+'.lua').read_text(encoding='utf8'))
lua.execute("""
local A,S,Bt,Biz=shadetree_assembly,shadetree_shop,shadetree_bottom,shadetree_business
local function copy(t)
 if type(t)~="table" then return t end
 local u={};for k,v in pairs(t) do u[k]=copy(v) end;return u
end
-- A save is a deep copy. It must validate without touching the live record.
local function restores(d) return A.valid(copy(d)) end
local function broken(d,fn) local x=copy(d);fn(x);return not A.valid(x) end
notes={}
local old=A.new()
old.schema=7;old.top=nil;old.delivery=nil
local d=A.fromV7(old)
assert(d and A.valid(d) and d.service.stage=="vehicle")

-- 1. Carb stack teardown with held parts and partly turned fasteners
assert(not A.lift(d,"nut"),"wing nut still tight")
assert(A.turn(d,0,-1) and A.turn(d,0,-1) and d.wing==1 and restores(d))
assert(not A.lift(d,"nut"))
assert(A.turn(d,0,-1) and A.turn(d,0,-1) and d.wing==0,"wing clamps at zero")
assert(A.lift(d,"nut") and d.loc.nut==-1 and A.valid(d))
assert(not A.lift(d,"lid"),"hands full")
assert(broken(d,function(x) x.loc.lid=-1 end),"two held parts")
d.loc.nut=1
assert(A.lift(d,"lid"));d.loc.lid=3
assert(A.lift(d,"filter"));d.loc.filter=4
assert(not A.lift(d,"carb"),"base above carb")
assert(A.lift(d,"base"));d.loc.base=5
assert(A.valid(d))
d.loc.lid=-1;assert(not A.fit(d,"lid"),"stack order");d.loc.lid=3
assert(not A.fit(d,"lid"),"part not in hand")
d.loc.lid=-2;d.floor.lid={1.2,-.4,0};assert(restores(d))
assert(broken(d,function(x) x.floor.lid={9,0,0} end))
assert(broken(d,function(x) x.floor.lid=nil end))
d.loc.lid=3;d.floor.lid=nil
d.loc.ratchet=-1;d.socket=1
assert(not A.turn(d,1,-1),"wrong socket")
d.socket=2
for i=1,4 do assert(A.turn(d,i,-1)) end
for _,bad in ipairs({{5,-1},{1,0},{1,2},{-1,1},{1.5,1}}) do assert(not A.turn(d,bad[1],bad[2])) end
assert(A.all(d,2) and restores(d))
local saved=copy(d)
assert(broken(saved,function(x) x.bolts[1]=2.5 end))
assert(broken(saved,function(x) x.bolts[5]=0 end))
assert(broken(saved,function(x) x.wing=-1 end))
assert(broken(saved,function(x) x.socket=0 end))
assert(broken(saved,function(x) x.loc.ratchet=0 end))
assert(broken(saved,function(x) x.loc.nut=4 end),"duplicate table slot")
assert(broken(saved,function(x) x.loc.ghost=12 end))
assert(broken(saved,function(x) x.delivery=12 end))
assert(broken(saved,function(x) x.distance=.3 end))
assert(A.turn(d,1,-1) and A.turn(d,2,-1) and A.turn(d,2,-1) and A.turn(d,2,-1))
assert(d.bolts[2]==0 and d.bolts[1]==1)
assert(not A.lift(d,"carb"),"ratchet in hand / links on")
d.loc.ratchet=2
assert(not A.lift(d,"carb"),"links still connected")
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(d,k) and not d.links[k]) end
assert(not A.lift(d,"carb"),"two nuts still on")
d.loc.ratchet=-1
for _,i in ipairs({1,3,3,3,4,4,4,4}) do assert(A.turn(d,i,-1)) end
assert(A.all(d,0))
assert(not A.lift(d,"carb"),"ratchet still held")
d.loc.ratchet=2
assert(A.lift(d,"carb"));d.loc.carb=6
assert(A.valid(d) and not A.installed(d))
assert(not A.connect(d,"throttle"),"no carb")
d.loc.quad=-1
assert(not A.fit(d,"quad"),"4V on 2V manifold")
assert(restores(d));d.loc.quad=9
d.loc.sport=-1;assert(A.fit(d,"sport") and A.installed(d)=="sport")

-- Resume nut torque across several save/restore cycles
local r=copy(d)
r.loc.ratchet=-1
for pass=1,2 do
 for i=1,4 do assert(A.turn(r,i,1)) end
 assert(restores(r));r=copy(r)
end
r.loc.ratchet=2;r.loc.base=-1
assert(not A.fit(r,"base"),"nuts not tight")
r.loc.base=5;r.loc.ratchet=-1
for i=4,1,-1 do assert(A.turn(r,i,1) and A.turn(r,i,1)) end
assert(A.all(r,3));r.loc.ratchet=2
for _,id in ipairs({"base","filter","lid"}) do r.loc[id]=-1;assert(A.fit(r,id),id) end
assert(not A.turn(r,0,1),"no wing nut yet")
r.loc.nut=-1;assert(A.fit(r,"nut"))
for n=1,5 do assert(A.turn(r,0,1)) end
assert(r.wing==3)
for _,k in ipairs({"fuel","throttle","vacuum"}) do assert(A.connect(r,k) and r.links[k]) end
local loose,profile=A.effect(r)
assert(loose==0 and profile=="street" and A.valid(r))
d=r

-- 2. Parcel and counter abuse
local t=d.top
assert(S.buy(d,3,false) and d.delivery==3)
for n=1,25 do assert(not S.buy(d,4,false)) end
assert(d.delivery==3 and A.valid(d))
assert(S.buy(d,4,true) and A.valid(d))
assert(S.open(d) and not S.open(d) and t.stock[3]==1 and t.stock[4]==1 and A.valid(d))
for _,i in ipairs({0,12,-1,1.5,"1"}) do assert(not S.buy(d,i,true)) end
t.stock[1]=998
assert(S.buy(d,1,true) and t.stock[1]==999)
assert(not S.buy(d,1,true) and not S.buy(d,1,false) and t.stock[1]==999 and d.delivery==0)
assert(#t.orders==3 and A.valid(d))

-- 3. Cash purchases
local b=Biz.ensure(d);b.economy=true;b.cash=100
local low="Insufficient cash. Earn money or sell a project."
local function items(_,tab)
 local rows={}
 for i,v in ipairs(tab==1 and S.list or Bt.products) do rows[i]={name=v[1],price=v[2]} end
 return rows
end
local called=0
local function command(p) called=called+1;local ok=S.buy(p.d,p.i,true);return ok,ok end
local function res(ok,msg,changed) return ok,msg,changed end
local p={d=d,tab=1,i=2}
assert(not Biz.route(p,"use",0,command,items) and p.message==low and called==0 and t.stock[2]==0)
b.cash=169*3+50
local wins=0
for n=1,40 do if Biz.route(p,"use",0,command,items) then wins=wins+1 end end
assert(wins==3 and b.cash==50 and t.stock[2]==3 and #b.journal<=40 and A.valid(d))
for n=1,15 do Biz.route(p,"cart",0,command,items) end
assert(#b.cart==12 and p.message=="Cart full" and A.valid(d))
b.cash=12*169-1
local q={d=d,tab=13,i=1}
for n=1,20 do local ok,msg=Biz.act(q,"use",0,nil,res);assert(not ok and msg==low) end
assert(b.cash==12*169-1 and #b.cart==12 and not d.parcel and A.valid(d))
q.i=2;assert(Biz.act(q,"use",0,nil,res) and #b.cart==11 and q.i==1)
assert(Biz.act(q,"use",0,nil,res) and b.cash==168 and #d.parcel==11 and #b.cart==0 and d.eta)
assert(A.valid(d) and restores(d))
Biz.route(p,"cart",0,command,items)
local ok,msg=Biz.act(q,"use",0,nil,res)
assert(not ok and msg=="Open your delivery first" and b.cash==168)
assert(not S.buy(copy(d),5,false),"parcel collision")
assert(Biz.open(d) and not d.parcel and not d.eta and d.top.stock[2]==14 and not Biz.open(d) and A.valid(d))
b.cart={{tab=1,i=1}};b.cash=5000
ok,msg=Biz.act(q,"use",0,nil,res)
assert(not ok and msg=="Shelf full" and b.cash==5000 and not d.parcel and #b.cart==1)
b.cart={}
ok,msg=Biz.act(q,"use",0,nil,res);assert(not ok and msg=="Cart empty")
local function shelf() local n=0;for _,v in ipairs(d.bottom.stock) do n=n+v end;return n end
local before=shelf()
b.cart={{tab=2,i=1}}
assert(Biz.act(q,"use",0,nil,res) and b.cash==5000-Bt.products[1][2])
assert(Biz.open(d) and shelf()>before and A.valid(d))
b.economy=false;b.cash=0
b.cart={{tab=1,i=6}}
assert(Biz.act(q,"use",0,nil,res) and b.cash==0 and Biz.open(d) and A.valid(d))
assert(broken(d,function(x) x.business.cash=-1 end))
assert(broken(d,function(x) x.business.cash=1.5 end))
assert(broken(d,function(x) x.business.cart[13]={tab=1,i=1} end))
assert(broken(d,function(x) x.business.cart={{tab=1,i=12}} end))
assert(broken(d,function(x) x.parcel={{tab=1,i=1}};x.delivery=2 end))

-- 4. Long session: deterministic mixed shop use with save/restore every 25 steps
b.economy=true;b.cash=20000
local seed=805
local function roll(n) seed=(seed*1103515245+12345)%2147483648;return seed%n+1 end
local counts={0,0,0,0,0,0,0}
for step=1,600 do
 b=d.business
 local cash,top,bot=b.cash,copy(d.top.stock),copy(d.bottom.stock)
 local op=roll(7)
 local ok
 if op==1 then
  p.d,p.tab,p.i=d,1,roll(11)
  local price=S.list[p.i][2]
  ok=Biz.route(p,"use",0,command,items)
  assert(b.cash==cash-(ok and price or 0))
  if ok then assert(d.top.stock[p.i]==top[p.i]+1) end
 elseif op==2 and not d.parcel then
  local pending=d.delivery~=0
  ok=S.buy(d,roll(11),false)
  assert(not (pending and ok) and (not ok or d.delivery~=0) and b.cash==cash)
 elseif op==3 then
  ok=S.open(d) or Biz.open(d)
 elseif op==4 then
  p.d,p.tab=d,roll(2);p.i=roll(p.tab==1 and 11 or #Bt.products)
  local room=#b.cart<12
  ok=Biz.route(p,"cart",0,command,items)
  assert(not ok==not room and b.cash==cash)
 elseif op==5 then
  q.d,q.i=d,1
  local sum=0
  for _,v in ipairs(b.cart) do sum=sum+(v.tab==1 and S.list or Bt.products)[v.i][2] end
  ok=Biz.act(q,"use",0,nil,res)
  assert(b.cash==cash-(ok and sum or 0))
  if ok then assert(d.parcel and #b.cart==0) end
 elseif op==6 and #b.cart>0 then
  q.d,q.i=d,1+roll(#b.cart)
  ok=Biz.act(q,"use",0,nil,res)
 elseif op==7 then
  b.cash=math.min(2147483647,b.cash+roll(400))
 end
 if ok then counts[op]=counts[op]+1 end
 assert(b.cash>=0 and not (d.parcel and d.delivery~=0))
 for i=1,11 do assert(d.top.stock[i]>=top[i]) end
 for i=1,#Bt.products do assert(d.bottom.stock[i]>=bot[i]) end
 assert(A.valid(d),"step "..step.." op "..op)
 if step%25==0 then
  d=copy(d);assert(A.valid(d));q.d,p.d=d,d
 end
end
for op=1,6 do assert(counts[op]>0,"op "..op.." never succeeded") end
""")
for n in lua.globals().notes.values():
    print('NOTE',n)
print('PASS held parts, partial nut/wing torque across restores, stack order, parcel and counter abuse, cash limits, 600-step session')
