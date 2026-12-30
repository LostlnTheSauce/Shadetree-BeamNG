"""1.9.5: later timing is charged once, a mild 353 keeps its boost, engines that swallow more air get more of it."""
from pathlib import Path
import subprocess
s=Path('tests/combinations806.py').read_text(encoding='utf-8')
s=s[:s.index('local FUEL={')]
old=subprocess.run(['git','show','8a81703a:mod/lua/common/stgRoots600.lua'],capture_output=True,text=True,encoding='utf-8',check=True).stdout
exec(s.split('vm.execute("""\nlocal A,B,M')[0])
vm.globals().OLD=old
exec('vm.execute("""\nlocal A,B,M'+s.split('vm.execute("""\nlocal A,B,M')[1]+r'''
local new,was=dofile('mod/lua/common/stgRoots600.lua'),assert(loadstring(OLD))()
local function cfg(size,ratio,ci,cfm,ve,octane) local a={};for i=1,25 do a[i]=0 end
 a[14],a[15],a[16],a[17],a[18],a[19],a[20],a[21],a[22]=size,ratio,ci,ve,cfm,octane or 93,7.2,34,3;return a end
-- The kit as sold on a mild 353: the same boost, pinging and power at every speed.
for _,r in ipairs({32/44,32/38,40/44}) do for rpm=800,6000,200 do for _,th in ipairs({.3,.6,1}) do
 local a=cfg(1,r,353,1300,.82);local x,y=new.solve(a,rpm,th,6,.875,0,0),was.solve(a,rpm,th,6,.875,0,0)
 close(x.psi,y.psi,1e-9);close(x.knock,y.knock,1e-9);close(x.ratio,y.ratio,1e-9)
end end end
-- Real engines, peak boost: 383 with a 177, 496 with an 8-71.
local function top(m,a,last) local p=0;for r=3000,last,250 do p=math.max(p,m.solve(a,r,1,6,.875,0,0).psi) end;return p end
local x=new.solve(cfg(3,7/3,383,950,1.05,140),6400,1,6,.875,0,0).psi;assert(math.abs(x-6.1)<1.5,x)
local a=cfg(2,57/59,496,1500,1,140);x=new.solve(a,6000,1,6,.875,0,0).psi;assert(math.abs(x-6.5)<1.5,x)
assert(was.solve(a,6000,1,6,.875,0,0).psi<2)
-- Boost never jumps: no step between neighbouring speeds.
for size=1,3 do for _,ci in ipairs({327,353,383,408}) do local last;for rpm=2000,6500,50 do
 local p=new.solve(cfg(size,size==3 and 1.9 or 1.05,ci,1500,1),rpm,1,6,.875,0,0).psi
 if last then assert(math.abs(p-last)<.45,size.." "..ci.." "..rpm.." "..p-last) end;last=p end end end
-- Six degrees late costs 3.5 percent once, not twice. Early timing keeps its rule.
local d,r=assemble(1,1,1,'quad')
local function hp(base) d.spark.timing=base;return run(d).peakHP end
d.spark.timing=10;d.tune.mechanical=24
local full=hp(10);local late=1-hp(4)/full
assert(late>.025 and late<.045,"six late costs "..late)
assert(hp(-2)<full*.90 and hp(2)<hp(4) and hp(4)<hp(7),"far too late has to cost more")
print("PASS mild 353 unchanged, big engines fed, late timing charged once: "..string.format("%.1f%%",late*100))
""")''')
