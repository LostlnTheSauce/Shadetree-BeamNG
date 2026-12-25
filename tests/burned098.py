"""After a hard lean pull the car must feel, sound and measure hurt on the burned cylinder only."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
L=LuaRuntime();L.execute('package.path="mod/lua/common/?.lua;"..package.path')
G=Path('mod/lua/ge/extensions/shadetree')
for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance','pulse806'):
    L.globals()['shadetree_'+k]=L.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
L.execute(r"""
local H,A=shadetree_health,shadetree_assembly
-- Piston wear and its lean share after the real 9 second pull in the 0.97 drive test.
local crown={28.8,28.3,27.9,27.5,41.3,28.5,53,27.7}
local function car(seven,lean)
 local d=A.new();H.new(d);for i=1,79 do d.health.damage[i]=0 end
 d.health.how097=lean and {} or nil
 for i=1,8 do local w=i==7 and seven or seven>0 and crown[i]*seven/53 or 0;d.health.damage[8+i]=w;if lean and w>0 then d.health.how097["s"..(8+i)]=w end end
 return d
end
local function look(name,d)
 local s,p,x,y=H.symptoms(d),shadetree_pulse806.profile(d),H.diagnostic(d,7),H.diagnostic(d,6)
 print(string.format("%-14s power %.3f  smoke %.2f  skip %.2f  no.7 %d psi %d%% (%s)  no.6 %d psi",name,H.factor(d),s.blue,p.misfire,x.psi,x.percent,x.source,y.psi))
 return {f=H.factor(d),s=s.blue,m=p.misfire,x=x,y=y}
end
local a,b,c,w=look("healthy",car(0)),look("one pull",car(53,true)),look("kept going",car(80,true)),look("plain wear",car(53))
local e=look("early",car(26,true));assert(e.m>.03 and e.m<b.m and e.x.psi<e.y.psi-4 and e.s>0,"no early sign")
assert(select(2,H.plug512(car(26,true),7))=="Baked plug")
assert(a.f==1 and a.s==0 and a.m==0)
assert(b.f<.97 and b.s>.3 and b.m>a.m+.2 and b.x.psi<b.y.psi*.75 and b.x.source=="Oil filler","still too easy to miss")
assert(c.f<b.f and c.s>b.s and c.x.psi<b.x.psi,"must get worse")
assert(w.x.psi>b.x.psi+20 and b.y.psi>140,"only the burned cylinder")
""")
print('PASS burned cylinder is felt, seen, heard and measured')
