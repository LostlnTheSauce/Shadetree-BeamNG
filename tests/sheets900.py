"""Dyno sheets: named overlays of roller pulls vs estimated engine, SAE correction, band, shift points, laptop rows and chart."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
vm=LuaRuntime()
vm.execute(Path("tests/running600.py").read_text().split('"""')[3])
for name in ('parts','top','bottom','fleet','shop','market','engineering','tune','dyno','health','assembly','business','accessories','contracts','systems','service','undercar','performance','sheets900'):
    vm.globals()['shadetree_'+name]=vm.execute(Path(f'mod/lua/ge/extensions/shadetree/{name}.lua').read_text(encoding='utf-8-sig'))
vm.execute("""
local A,S=shadetree_assembly,shadetree_sheets900
local function dump(v)
 if type(v)~="table" then return type(v)..":"..tostring(v) end
 local keys={}
 for k in pairs(v) do keys[#keys+1]=k end
 table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
 local out={}
 for _,k in ipairs(keys) do out[#out+1]=tostring(k).."="..dump(v[k]) end
 return "{"..table.concat(out,",").."}"
end
local function near(a,b,e) return math.abs(a-b)<=(e or .01) end
local function pull(peak,date)
 local pts={}
 for x=1500,5000,100 do
  local nm=(380-.00004*(x-3200)^2)*peak
  pts[#pts+1]={rpm=x,nm=nm,hp=nm*x/7120.91}
 end
 local hp,nm=0,0
 for _,p in ipairs(pts) do hp=math.max(hp,p.hp);nm=math.max(nm,p.nm) end
 return {points=pts,peakHP=hp,peakNm=nm,label="Barstow",date=date or "2026-12-19 10:00"}
end
local history={}
shadetree_rollers={history=function() return history end}

-- Real engine stack: a fresh project has no carburetor, so no engine estimate.
local d=A.new()
assert(S.valid(d) and d.sheets900==nil)
local before=dump(d)
local rows=S.rows(d)
assert(#rows==2 and rows[1].action=="Unavailable" and rows[2].action=="Switch")
local c=S.chart(d)
assert(#c.rpm==23 and c.rpm[1]==1000 and c.rpm[23]==6500 and #c.sheets==0 and c.sae==true)
local ok,msg=S.buy(d,1);assert(not ok and msg=="Nothing new to save")
ok,msg=S.buy(d,2);assert(not ok and msg=="Save a sheet first")
assert(not S.buy(d,9) and not S.buy(d,0) and S.record(d)==false)
assert(dump(d)==before,"legacy save untouched")
history[1]=pull(1)
ok,msg=S.buy(d,1)
assert(ok and msg=="Saved Sheet 1   /   Barstow",msg)
local s=d.sheets900.sheets[1]
assert(S.valid(d) and s.shown and (#s.engine==0)==(s.sum.ehp==nil))
assert(S.rows(d)[1].action=="Saved" and not S.buy(d,1))
assert(S.rows(d)[3].spec:find(#s.engine==0 and "no engine estimate" or "hp est%."))

-- Deterministic engine estimate and tune for the comparison.
shadetree_dyno={pull=function()
 local pts,hp={},0
 for i=1,17 do local x=750+i*250;local nm=460;pts[i]={rpm=x,nm=nm,hp=nm*x/7120.91,iat=40};hp=math.max(hp,pts[i].hp) end
 return {points=pts,peakHP=hp}
end}
shadetree_tune={report=function() return {afr=12.6,advance=34,knock=.1} end}
d={spark={timing=10},tune={curve=3000}}
ok=S.record(d,pull(1))
assert(ok)
s=d.sheets900.sheets[1]
local u=s.sum
assert(s.cf==1 and s.atmo.temp==25 and s.atmo.baro==99 and s.atmo.humidity==0,"standard day")
assert(u.hpRPM>=4000 and u.hpRPM<=5000 and u.nmRPM==3200)
assert(u.ehp>u.peakHP and u.loss>0 and u.loss<50,tostring(u.loss))
assert(u.lo<u.hpRPM and u.hi>=u.hpRPM and u.avg<u.peakHP and u.avg>.9*u.peakHP)
assert(#s.shifts==3 and s.gears[1]==2.67)
for g,x in ipairs(s.shifts) do assert(x>=1500 and x<=5000,x) end
assert(s.shifts[3]==4800,"1.33 to 1.00 crossover for the factory four-speed")
local real=pull(1);real.label="#2  Factory 2V  F-0353  /  100%  /  Standard"
local garage={spark={timing=10},tune={curve=3000}}
assert(S.record(garage,real) and S.valid(garage))
assert(#garage.sheets900.sheets[1].name<=48 and garage.sheets900.sheets[1].label==real.label)
assert(not S.record(garage,real))
assert(S.record(d,pull(1))==false,"duplicate pull")

-- Hot, high and humid reads low, so correction raises it.
local hot=pull(.9,"2026-12-19 15:00")
hot.name="Hot afternoon";hot.temp=35;hot.baro=92;hot.humidity=40;hot.gears={3,2}
ok,msg,i=S.record(d,hot)
assert(ok and i==1 and msg=="Saved Hot afternoon")
local h=d.sheets900.sheets[1]
assert(h.cf>1.1 and h.cf<1.2,h.cf)
assert(#h.shifts==1 and h.gears[1]==3)

c=S.chart(d)
assert(#c.sheets==2 and c.sheets[1].name=="Hot afternoon")
local k=c.sheets[1]
for _,key in ipairs({"whp","wtq","ehp","etq","afr","timing"}) do assert(#k[key]==#c.rpm,key) end
assert(k.whp[1]==0 and k.whp[23]==0,"outside the pull")
local j=3 -- 1500 rpm
assert(c.rpm[j]==1500 and near(k.wtq[j],(380-.00004*1700^2)*.9*h.cf,.2))
assert(k.etq[1]==460 and k.etq[#c.rpm]==0 and k.afr[1]==12.6)
assert(k.timing[1]==10 and c.rpm[9]==3000 and k.timing[9]==34 and k.timing[17]==34)
assert(near(k.avg,h.sum.avg*h.cf,.1))
before=dump(d)
assert(dump(S.chart(d))==dump(c) and dump(d)==before,"chart is read-only")

-- Observed figures drop the correction.
rows=S.rows(d)
assert(#rows==6 and rows[2].spec:find("^SAE") and rows[3].name=="Hot afternoon" and rows[5].name=="Delete   /   Hot afternoon")
assert(rows[3].tip:find("12.6 AFR") and rows[3].tip:find("35 C, 92.0 kPa, 40%% RH") and rows[3].tip:find("1%-2 @"))
assert(S.buy(d,2) and d.sheets900.sae==false)
assert(near(S.chart(d).sheets[1].wtq[j],(380-.00004*1700^2)*.9,.2))
assert(S.rows(d)[2].spec:find("^Observed"))

-- Four overlays at most. A new sheet hides the oldest.
for n=1,3 do assert(S.record(d,pull(1+n*.01,"2026-12-20 0"..n..":00"))) end
local shown=0
for _,x in ipairs(d.sheets900.sheets) do if x.shown then shown=shown+1 end end
assert(shown==4 and not d.sheets900.sheets[5].shown and #S.chart(d).sheets==4)
ok,msg=S.buy(d,2+5)
assert(not ok and msg=="Four overlays at most. Hide one first")
assert(S.buy(d,3) and not d.sheets900.sheets[1].shown)
assert(S.buy(d,7) and d.sheets900.sheets[5].shown)

-- Delete asks twice. Any other press disarms.
local n=#d.sheets900.sheets
local row=2+n+1
ok,msg=S.buy(d,row);assert(ok and msg:find("^Press again"))
assert(#d.sheets900.sheets==n)
S.onClientEndMission()
ok,msg=S.buy(d,row);assert(ok and msg:find("^Press again"),"mission switch clears ticket")
assert(S.buy(d,2))
ok,msg=S.buy(d,row);assert(ok and msg:find("^Press again"),"disarmed by another row")
ok,msg=S.buy(d,row);assert(ok and msg:find("^Deleted") and #d.sheets900.sheets==n-1)

-- Rename, binder limit, bad saves and rollback.
assert(S.rename(d,1,"Before headers") and d.sheets900.sheets[1].name=="Before headers")
assert(not S.rename(d,1,"") and not S.rename(d,99,"x"))
for n=1,20 do S.record(d,pull(1+n*.001,"2026-12-21 "..n)) end
assert(#d.sheets900.sheets==12 and S.valid(d))
ok,msg=S.record(d,pull(2,"2027"));assert(not ok and msg:find("^Binder full"))
history[1]=pull(2,"2027")
assert(S.rows(d)[1].action=="Binder full")
assert(not S.record(d,{points={{rpm=1,hp=1,nm=1}},label="x",date="y"}))
local bad={sheets900={sae=true,sheets={{name="x"}}}}
assert(not S.valid(bad) and #S.rows(bad)==0 and #S.chart(bad).sheets==0)
ok,msg=S.buy(bad,1);assert(not ok and msg=="Check garage records")
d.business={cash=25};local identity=d.business
before=dump(d)
shadetree_rollers={history=function() d.sheets900.sheets[1].cf=5;error("boom") end}
ok,msg=S.buy(d,2)
assert(not ok and msg=="Change rolled back" and dump(d)==before and S.valid(d) and d.business==identity,"rolled back")
print("PASS legacy save, real dyno fallback, engine comparison, SAE correction, band, shifts, chart, overlays, armed delete, rename, binder limit and rollback")
""")


