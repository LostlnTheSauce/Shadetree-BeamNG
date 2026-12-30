from pathlib import Path
exec(Path("tests/visual510.py").read_text().split('\nvm.execute("""')[0])
vm.execute("""
local V=require('stgWear510')
local K=require('stgKit510')
local L=require('stgLoad052')
local H=shadetree_health
local B=shadetree_bay1000
local F=shadetree_carry1000
local function pull(nm,limit,n)
 local a={}
 for i=1,79 do a[i]=0 end
 local t={damage=a,rating=limit}
 for i=1,n do L.step(t,{combustionTorque=nm},.01,5000,0,0) end
 return a[25],t.dose056 or 0
end
local cruise=pull(95,550,1000)
local race=pull(515,550,1000)
local stock,dose=pull(960,550,1000)
local forged,safe=pull(960,1120,1000)
assert(cruise<race and race<stock and forged<race and dose>10 and dose<25 and safe==0)
print("10s added bearing wear, cruise, stock WOT, overload, uprated",cruise,race,stock,forged)
for _,rod in ipairs({5,6}) do
 local d=shadetree_assembly.new()
 local h=H.new(d)
 B.prepare(d)
 local S={data=d,objects={}}
 local b=d.bottom
 local stock=b.stock
 b.rodId=rod;b.rod=rod==5 and 5.7 or 6
 local function shift(i,delta)
  local t=H.beforePart(d,"piston"..i)
  stock[rod]=stock[rod]+delta;stock[b.pistonId]=stock[b.pistonId]+delta
  b.piston[i]=delta<0
  H.afterPart(d,t,true)
 end
 local norm=H.diagnostic(d,3)
 local _,_,high=shadetree_shortblock.slider(b,3,405)
 assert(H.setBend056(d,3,86))
 local bad=H.diagnostic(d,3)
 local _,_,low=shadetree_shortblock.slider(b,3,405)
 assert(math.abs(high-low-.003)<1e-7 and bad.psi<norm.psi-20 and bad.percent==norm.percent)
 h.damage[27]=52;h.damage[11]=62
 shift(3,1)
 assert(H.bend056(d,3)==0 and H.valid(h))
 S.carry={kind=4,id=b.pistonId,rod=rod,refit=true,n=3}
 local token=assert(F.stow(S))
 assert(F.check(d))
 local _,_,beam=V.pair(d,token)
 assert(beam:find("Bent056") or beam:find("_c[34]$"),beam)
 local items=d.bay1000.items
 local o=B.item120("piston","Piston")
 o.cargo=token
 items.p1=o
 local unit=B.item120(rod==5 and "conrod" or "conrod600","replacement")
 unit.repair510={sku=rod+19,w=0,tag="new"}
 items.k1=unit;S.grip10="k1"
 local target={id="beam",uid=token.uid,part="p1"}
 unit.repair510.sku=rod==5 and 25 or 24
 assert(not K.fit(S,unit,target))
 unit.repair510.sku=rod+19
 assert(K.fit(S,unit,target))
 assert(unit.repair510.w==86 and token.wear[2].v[2]==0 and F.check(d))
 assert(K.fit(S,unit,target))
 assert(unit.repair510.w==0 and token.wear[2].v[2]==86)
 assert(K.fit(S,unit,target))
 S.grip10=nil
 assert(F.take(S,token))
 shift(6,-1)
 assert(H.valid(h) and H.bend056(d,6)==0 and h.damage[30]==52 and h.damage[14]==62)
end
print("PASS 5.7 and 6.0 rod bend independent from shells, TDC height, pressure versus leak-down, mixed seats, takeoff, incorrect fit, refit")
""")
