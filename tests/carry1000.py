"""Portable bench parts: carried parts and tray hand items become unique ground records without duplicating or losing stock, orders or wear."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('top','bottom','health','handling700','carry1000'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local T,B,Hh,HV,C=shadetree_top,shadetree_bottom,shadetree_health,shadetree_handling700,shadetree_carry1000
local function new()
 return {top=T.new(),bottom=B.new(),service={stage="stand",index=0,lifters={},rods={},rockers={},covers={false,false},links={}},loc={iron=1,dual=1}}
end
local function copy(v)
 if type(v)~="table" then return v end
 local o={}
 for k,w in pairs(v) do o[k]=copy(w) end
 return o
end
local function same(a,b)
 if type(a)~="table" or type(b)~="table" then return a==b end
 for k,v in pairs(a) do if not same(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local function ok(d)
 assert(T.valid(d.top),"top");assert(B.valid(d.bottom),"bottom")
 assert(Hh.valid(d.health),"health");assert(HV.valid(d),"cargo");assert(C.check(d),"carry1000")
end
local function snap(d) return copy({d.top.stock,d.top.orders,d.bottom.stock,d.health and d.health.shelf}) end
local function v12(x) local a={} for i=1,12 do a[i]=x end return a end

-- Legacy saves and empty hands.
assert(C.check({}) and not C.check({carry1000=1}) and not C.valid(nil) and C.model({})==nil)
local d=new()
local S={data=d}
local tok,why=C.stow(S)
assert(tok==nil and why=="Nothing in hand" and d.carry1000==nil)

-- Head on the parts table: the front unit, an unslotted order and its wear.
d.top.stock[6]=3
d.top.orders={{sku=6,at="rack"},{sku=6,at="rack",slot=2,blueprint={motor700=2}},{sku=1,at="cam"}}
Hh.new(d,1,100)
d.health.shelf.head6={{at=1,v=v12(1)},{at=2,v=v12(2)},{at=3,v=v12(3)}}
ok(d)
local before=snap(d)
S.carry={kind=2,id=6,n=1,angle=.5}
tok=assert(C.stow(S))
assert(not S.carry and C.valid(tok) and tok.uid=="p1" and d.top.stock[6]==2)
assert(#d.top.orders==2 and d.top.orders[1].slot==1 and d.top.orders[1].blueprint)
assert(tok.order.i==1 and tok.order.u.blueprint==nil and tok.wear[1].v[1]==1)
assert(d.health.shelf.head6[1].at==1 and d.health.shelf.head6[1].v[1]==2 and #d.health.shelf.head6==2)
assert(C.model(tok)=="head1" and C.label(tok)=="Factory head" and C.live(d,tok))
ok(d)
-- The token is a copy. Editing it cannot change the record.
tok.order.i=99
assert(d.carry1000.items.p1.order.i==1)
assert(C.take(S,tok))
assert(S.carry.kind==2 and S.carry.id==6 and S.carry.n==1 and S.carry.angle==.5 and not S.carry.refit)
assert(same(snap(d),before),"head round trip")
assert(not next(d.carry1000.items) and d.carry1000.seq==1)
ok(d)
-- No second pickup from the same token.
S.carry=nil
local done,msg=C.take(S,tok)
assert(not done and msg:find("Not a part"),msg)
assert(same(snap(d),before))

-- A removed head is the rear unit. With an exact blueprint order it keeps the card.
d.top.orders[2].slot=3
ok(d)
before=snap(d)
shadetree_engineering={cardLabel=function(b) return "Card "..b.motor700 end}
S.carry={kind=2,id=6,refit=true}
tok=assert(C.stow(S))
assert(tok.order.u.blueprint.motor700==2 and C.label(tok)=="Card 2" and tok.wear[1].v[1]==3)
assert(d.top.orders[1].slot==nil and #d.top.orders==2)
ok(d)
assert(C.take(S,tok) and S.carry.refit)
assert(same(snap(d),before),"refit round trip")
assert(d.top.orders[2].slot==3)
shadetree_engineering=nil
S.carry=nil

-- Hands full, another project, tampered token.
S.carry={kind=2,id=6}
tok=assert(C.stow(S))
S.carry={kind=2,id=7}
done,msg=C.take(S,tok);assert(not done and msg:find("Hands full"))
S.carry=nil
local other={data=new()}
assert(not C.take(other,tok) and not other.carry)
local fake=copy(tok);fake.sku=7
-- The order and head6 wear still name SKU 6, so the token is malformed.
assert(tok.order and tok.wear and not C.valid(fake) and not C.take(S,fake))
-- A well-formed forgery still does not match the stored record.
fake.order,fake.wear=nil,nil
done,msg=C.take(S,fake)
assert(C.valid(fake) and not done and msg:find("Not a part"),msg)
assert(d.carry1000.items[tok.uid] and not S.carry)
assert(C.take(S,tok));S.carry=nil
assert(same(snap(d),before))

-- Camshaft through the real strip, stow, pickup and refit with wear.
d=new();S={data=d}
Hh.new(d,7,40)
local function part(k,refit)
 local t=Hh.beforePart(d,k)
 if refit then d.top.refit=true end
 local done,msg=T.act(d,k,0)
 d.top.refit=nil
 assert(done,msg)
 Hh.afterPart(d,t,refit)
end
for _,k in ipairs({"belt","pump","balancer","cover","seal","chain","camgear","crankgear","cam"}) do part(k) end
local wear=d.health.shelf.cam1[1].v[1]
assert(d.top.stock[1]==1 and d.health.damage[73]==0 and wear>0)
S.carry={kind=1,id=1,refit=true}
tok=assert(C.stow(S))
assert(d.top.stock[1]==0 and d.health.shelf.cam1==nil and C.model(tok)=="camshaft" and C.label(tok)=="Factory cam")
ok(d)
d.top.selected=3
assert(C.take(S,tok))
assert(d.top.stock[1]==1 and d.top.selected==1 and S.surgery and not S.shortblock)
ok(d)
part("cam",true)
assert(d.health.damage[73]==wear and d.top.stock[1]==0 and d.top.cam==1)
S.carry=nil

-- Piston and rod leave as a pair and the kit count follows.
assert(B.buy(d,1))
assert(d.bottom.stock[1]==1 and d.bottom.stock[5]==8 and d.bottom.stock[7]==8)
d.health.shelf.piston7={{at=1,v={5,6}}}
d.health.shelf.rod5={{at=1,v={9}}}
ok(d)
before=snap(d)
S.carry={kind=4,id=7,n=3}
tok=assert(C.stow(S))
assert(tok.rod==5 and tok.n==3 and #tok.wear==2 and d.bottom.stock[7]==7 and d.bottom.stock[5]==7 and d.bottom.stock[1]==0)
local a,b=C.model(tok);assert(a=="piston" and b=="conrod")
assert(C.label(tok)=="353 dish pistons + Factory rods")
ok(d)
d.bottom.wantPiston=8
assert(C.take(S,tok))
assert(same(snap(d),before),"piston round trip")
assert(S.carry.rod==5 and S.carry.n==3 and d.bottom.wantPiston==7 and S.shortblock)
ok(d)
S.carry=nil
-- Nothing on the shelf stays in hand.
S.carry={kind=4,id=8,rod=5}
tok,why=C.stow(S)
assert(tok==nil and why:find("no longer") and S.carry.id==8)
S.carry={kind=3,id=3}
tok=assert(C.stow(S))
assert(d.bottom.stock[3]==0 and d.bottom.stock[1]==0 and C.model(tok)=="crankshaft")
ok(d)
assert(C.take(S,tok) and d.bottom.stock[3]==1 and d.bottom.stock[1]==1)
S.carry=nil
ok(d)

-- Timing parts and the pan leave the tray hand slot.
d.cargo700={on=true,auto=false,items={{k="chain",slot=0,clean=true}}}
ok(d)
tok=assert(C.stow(S))
assert(#d.cargo700.items==0 and tok.k=="chain" and tok.clean and C.model(tok)=="chain" and C.label(tok)=="Timing chain")
assert(C.live(d,tok))
ok(d)
assert(C.take(S,tok))
assert(d.cargo700.items[1].k=="chain" and d.cargo700.items[1].slot==0 and d.cargo700.items[1].clean)
ok(d)
-- A record that no longer stands for a unit is dropped, never duplicated.
tok=assert(C.stow(S))
local chain
for i,s in ipairs(HV.slots) do if s.k=="chain" then chain=i;break end end
d.cargo700.items={{k="chain",slot=chain}}
assert(not C.live(d,tok))
done,msg=C.take(S,tok)
assert(not done and msg:find("already"),msg)
assert(#d.cargo700.items==1 and d.carry1000.items[tok.uid]==nil)
ok(d)
-- Trays off keep the record until they are back on.
d.cargo700.items={{k="camgear",slot=0}}
tok=assert(C.stow(S))
d.cargo700.on=false
done,msg=C.take(S,tok);assert(not done and msg:find("Turn on"))
assert(d.carry1000.items[tok.uid])
d.cargo700.on=true
assert(C.take(S,tok) and d.cargo700.items[1].slot==0)
ok(d)

-- Save checks.
assert(C.check({carry1000={seq=0,items={p1={uid="p1",k="pan"}}}})==false)
assert(C.check({carry1000={seq=1,items={p1={uid="p1",k="pan"}}}}))
assert(not C.check({carry1000={seq=1,items={p1={uid="p1",k="pan",sku=1}}}}))
assert(not C.check({carry1000={seq=2,items={p2={uid="p1",k="cam",sku=1}}}}))
assert(not C.check({carry1000={seq=1,items={p1={uid="p1",k="cam",sku=1,wear={{key="cam1",v={1,2}}}}}}}))
assert(not C.check({carry1000={seq=1,items={p1={uid="p1",k="piston",sku=7}}}}))
""")
print("carry1000 ok")
