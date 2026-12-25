"""0.32 yard inspection, wrenching on the second stand, proof, direct costs and donor stock."""
from pathlib import Path
exec(Path("tests/career500.py").read_text().split('vm.execute("""')[0])
for module in ("stand1000", "clock600", "machine700"):
    vm.globals()["shadetree_" + module] = vm.execute((source / (module + ".lua")).read_text(encoding="utf8"))

vm.execute("""
local A,B,C,D,H,S,M=shadetree_assembly,shadetree_business,shadetree_career500,shadetree_dyno,shadetree_health,shadetree_stand1000,shadetree_machine700
local d=A.new()
local b=B.ensure(d)
b.cash=4000;b.economy=true
local function row(action)
 for i,r in ipairs(C.rows(d,5)) do if r.action==action then return i,r end end
 error("No action "..action)
end
local function act(action,expect)
 local ok,msg,mode=C.buy(d,(row(action)),5)
 assert(ok==(expect~=false),action.." / "..msg)
 assert(C.valid(d) and A.valid(d))
 return msg,mode
end
local function reload()
 d=reload_save(d)
 b=d.business
 assert(C.valid(d) and A.valid(d))
end
local function buy()
 local prev=#d.rack
 act("Buy pallet")
 assert(#d.rack==prev)
 act("Buy pallet")
 assert(#d.rack==prev+1)
end
local function stand()
 local _,mode=act("Work on engine")
 assert(mode=="work290")
 return assert(S.project(d))
end
local function sweep(x)
 local plot=assert(D.pull(x))
 local p={d=x,source=plot.points,run={points={},peakHP=0,peakNm=0},time=0}
 local res
 repeat res=B.step(p,.23) until res=="save"
 assert(b.runs[1].serial==x.serial)
end
local evidence=act("Read plugs")
local i=assert(tonumber(evidence:match("Cylinder (%d)")))
reload()
assert(act("Read notes")==evidence)
b.cash=10
act("Buy pallet",false)
assert(#d.rack==0)
b.cash=4000
buy()
assert(b.cash==3675)
local x=stand()
assert(C.guide290(x).objective:find("Misses"))
assert(x.core320.evidence==evidence and x.health.damage[56+i]>55)
sweep(x)
local function hand(k)
 if k:match("^plug") then while (A.plugSeat(x,i) or 0)>0 do assert(A.sparkAction(x,k,-1)) end end
 local token=H.beforePart(x,k)
 assert(A.sparkAction(x,k,0))
 H.afterPart(x,token)
end
assert(B.act({tab=17,i=6,d=x},"use",0,nil,function(ok,msg) return ok,msg end))
assert(C.basis320(x)==331 and b.cash==3669)
hand("wire"..i)
hand("plug"..i)
hand("plug"..i)
while A.plugSeat(x,i)<3 do assert(A.sparkAction(x,"plug"..i,1)) end
hand("wire"..i)
assert(x.health.damage[56+i]==0)
assert(C.guide290(x).objective:find("sweep"))
assert(S.commit(d,x))
assert(S.stop(d))
reload()
assert(act("Sell privately",false):find("sweep"))
x=stand()
sweep(x)
assert(C.guide290(x).objective:find("Return to car"))
assert(S.commit(d,x))
reload()
local _,offer=row("Sell privately")
local price=assert(tonumber(offer.spec:match("Buyer %$(%d+)")))
assert(price>331 and price<=710)
act("Sell privately")
assert(#d.rack==1)
local receipt=act("Sell privately")
assert(receipt:find(tostring(price-331)) and #d.rack==0 and b.cash==4000+price-331 and b.rep500==3 and not S.selected(d))
-- A second visit shows a different complaint, and passing discards the test.
act("Cut filter")
act("Pass on pallet")
act("Scope bores")
act("Pass on pallet")
act("Check springs")
buy()
local before,cash=d.bottom.stock[4],b.cash
act("Strip for parts")
assert(d.bottom.stock[4]==before)
act("Strip for parts")
assert(#d.rack==0 and d.bottom.stock[4]==before+1 and b.cash==cash and d.scrap==125)
-- The fifth pallet survives reload. Put a stripped block on this same
-- project and send it to the real machine shop. The order belongs to the
-- stored serial, and follows it through return, reload and selection.
buy()
x=stand()
local e=A.new()
assert(shadetree_fleet.buy(e,1))
local blank=e.rack[1]
for k in pairs(x) do if blank[k]~=nil and k~="serial" and k~="projectName" and k~="paid" then x[k]=blank[k] end end
local function machine(app,name)
 for j,r in ipairs(M.rows(x,app)) do if r.name==name then return assert(M.buy(x,j,app)) end end
 error("Missing machine row "..name)
end
local initial=C.basis320(x)
machine(1,"Hot tank and clean")
assert(C.basis320(x)==initial+95 and M.busy(x))
assert(S.commit(d,x))
assert(S.stop(d))
reload()
assert(not d.machine700 and d.rack[1].machine700.order)
act("Strip for parts")
act("Strip for parts",false)
act("Sell privately",false)
x=stand()
machine(3,"Work order")
assert(x.machine700.block.clean and C.basis320(x)==initial+95)
assert(S.commit(d,x))
reload()
assert(d.rack[1].machine700.block.clean)
d.rack[1].core320.parts=-1
assert(not C.valid(d))
""")
print("PASS yard: pre-buy evidence, plug repair, proof, receipt, donor parts, machining on secondary project, reload")
