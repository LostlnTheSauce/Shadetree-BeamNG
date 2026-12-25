"""Every wear source at once, car to garage: what you drove it with is what the parts show."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
G=Path('mod/lua/ge/extensions/shadetree')
def drive(lam,oil,temp,sec,spark=0,fast=True):
    L=LuaRuntime();L.execute('package.path="mod/lua/common/?.lua;"..package.path')
    for k in ('top','bottom','fleet','shop','assembly','dyno','tune','parts','health','systems','engineering','performance'):
        L.globals()['shadetree_'+k]=L.execute((G/(k+'.lua')).read_text(encoding='utf-8-sig'))
    for k in ('stgSmoke','stgCarb'):L.globals()[k]=L.execute(Path(f'mod/lua/vehicle/extensions/{k}.lua').read_text(encoding='utf-8-sig'))
    L.globals().arg=L.table_from([lam,oil,temp,sec,spark,fast])
    return L,L.execute("""
local lam,oil,temp,sec,spark,fast=unpack(arg)
local H,A,P,B=shadetree_health,shadetree_assembly,shadetree_performance,shadetree_systems
local e={idleAV=68,idleAVOverwrite=0,outputAV1=5000/9.5493,ignitionCutTime=0,combustionTorque=330,starterTorque=200,
 thermals={oilTemperature=temp,coolantTemperature=temp},engineMiscSounds={}}
function e:cutIgnition(n) self.ignitionCutTime=n end
powertrain={getDevice=function()return e end}
electrics={values={throttle_input=1,throttle=1,oiltemp=temp,watertemp=temp,ignitionLevel=2}}
stgPerformance={tuning=function()return {idle=0,idleLambda=.963,pump=1,vacuum=10,lambda=lam,limit=6500,knock=spark} end}
local d=A.new();d.systems=B.new();H.new(d);for i=1,79 do d.health.damage[i]=0 end
d.performance=d.performance or P.new and P.new() or nil
shadetree_workshop={vitals=function(...) local x={...};if x[10] and x[10]~="" then H.receive(d,x[10]) end end,
 signal806=function(id,x,serial,rev,dose,...) H.blame097(d,rev,...) end}
obj=setmetatable({getID=function()return 5 end,queueGameEngineLua=function(_,s) assert(loadstring(s))() end},{__index=function() return function() end end})
local raw=function(x) return assert(loadstring("return "..x))() end
stgCarb.set(0,false,1,0,d.serial or 1,oil,100,0,0,raw(H.pack(d)),raw(B.packet(d)),fast and raw(P.packet(d)) or nil)
for i=1,sec*50 do e.ignitionCutTime=0;stgCarb.updateGFX(.02) end
local a,o=d.health.damage,d.health.how097 or {}
local crown,shell,hot=true,true,a[78]>5 and H.marked097(d,78)
for i=1,8 do crown=crown and H.marked097(d,8+i);shell=shell and H.marked097(d,24+i) end
local bow=d.health.warp097 and d.health.warp097[1] or 0
return string.format("%.0f %.0f %.0f %.0f %s %s %s %.1f %s",a[15],a[9],a[25],a[78],tostring(crown),tostring(shell),tostring(hot),bow,table.concat({H.plug512(d,7)}," ",2,2))""")
def show(name,*a,**k):
    r=drive(*a,**k)[1];print(name,r);x=r.split(' ',8)
    return dict(p7=int(x[0]),p1=int(x[1]),shell=int(x[2]),gasket=int(x[3]),lean=x[4]=='true',dry=x[5]=='true',hot=x[6]=='true',bow=float(x[7]),plug=x[8])
if __name__=='__main__':
    r=show('healthy',.87,5,90,20);assert r['p7']<5 and not(r['lean'] or r['dry'] or r['hot'])
    r=show('lean',1.16,5,90,24);assert r['p7']>43 and r['lean'] and not r['dry'] and r['plug']=='White plug',r
    # Pace, for an engine without boost: a warning, a noticeable pass, then a ruined piston.
    r=show('9 s lean',1.16,5,90,9);assert 15<r['p7']<28 and r['lean'] is False and r['p1']<r['p7'],r
    r=show('one lean pass',1.16,5,90,15);assert 30<r['p7']<=46,r
    r=show('three lean passes',1.16,5,90,46);assert r['p7']>=85,r
    r=show('two lean passes',1.16,5,90,31);assert 60<r['p7']<85 and r['plug']=='White plug',r
    r=show('lean, plain engine',1.16,5,90,70,fast=False);assert r['p7']>43 and r['lean'] and not r['dry'],r
    # Same wrecked piston from too much timing: no melted crown, no white plug.
    r=show('spark knock',.87,5,90,25,spark=.9);assert r['p7']>43 and not r['lean'] and r['plug']!='White plug',r
    r=show('low oil',.87,1.2,90,60);assert r['shell']>43 and r['dry'] and not r['lean'],r
    r=show('overheated',.87,5,132,30);assert r['gasket']>43 and 2<r['bow']<12 and r['hot'] and not r['lean'],r
    r=show('a little warm',.87,5,112,60);assert r['gasket']<5 and not r['hot'] and r['bow']==0,r
    print('PASS driven causes match the parts')
