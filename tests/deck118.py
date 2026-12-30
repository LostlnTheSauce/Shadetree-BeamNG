"""Head off in the car: pistons show in that bank, and an intake gasket never floats."""
from pathlib import Path
src=Path('tests/shortblock12.py').read_text(encoding='utf-8')
exec(src[:src.index("lua.execute('''\nlocal M,B=")])
for mod in ('fleet','accessories','systems'):
    lua.globals()['shadetree_'+mod]=lua.execute((folder/f'{mod}.lua').read_text(encoding='utf-8'))
lua.execute('''
local M,A,T=shadetree_shortblock,shadetree_assembly,shadetree_top
local d=A.new()
d.service.stage="vehicle"
local q=quatFromEuler(0,0,0)
local S={data=d,centre=vec3(0,0,0),bench=vec3(0,0,0),mount=vec3(0,0,1),objects={}}
scenetree={findObjectById=function() end}
local at={}
local function show()
 at={}
 M.position(S,function(k,m) S.objects[k]=1 end,function(k,p) at[k]=p end,q)
end
local function seen(k) return at["bt_"..k]~=nil and at["bt_"..k].z>-5 end
show();for i=1,8 do assert(not seen("piston"..i)) end
-- Right bank open. Its four pistons and rods show, and no targets do.
d.top.head[2]=0;show()
for i=1,8 do assert(seen("piston"..i)==(i>4) and seen("rod"..i)==(i>4),i) end
assert(not seen("pan") and not seen("flywheel") and next(S.bottomTargets)==nil)
local _,wrist=M.slider(d.bottom,6)
assert((at.bt_piston6-(S.mount+wrist)):length()<1e-6)
d.bottom.piston[6]=false;show();assert(not seen("piston6") and seen("piston7"));d.bottom.piston[6]=true
d.top.head[1]=0;show();for i=1,8 do assert(seen("piston"..i)) end
d.top.head={1,1};show();for i=1,8 do assert(not seen("piston"..i)) end

-- The intake gasket comes off before the head, on that side only.
d=A.new();local n=1;for k in pairs(d.loc) do if k~="oldL" and k~="oldR" and k~="newL" and k~="newR" then d.loc[k]=n;n=n+1 end end
d.loc.oldL,d.loc.oldR,d.loc.newL,d.loc.newR=0,0,11,12
for i=1,16 do d.service.rods[i]=false;d.service.rockers[i]=false;d.top.bolt[i]=0 end
d.top.exhaust={false,false}
assert(T.held099(d,1)=="Intake gasket is still on")
d.loc.oldL=13
assert(T.held099(d,1):find("lead 1"))
for i=1,4 do assert(A.sparkAction(d,"wire"..i,0)) end
assert(T.held099(d,1)==nil and T.held099(d,2)=="Intake gasket is still on")
-- With no head on that side there is nothing to lay a gasket on.
d.top.head[1]=0;d.loc.newL=-1
local ok,why=A.fit(d,"newL");assert(not ok and why=="Fit the head on this side first",why)
d.top.head[1]=1;assert(A.fit(d,"newL"))
-- A save from before this rule: only the stranded one moves to the bench.
d.top.head[1]=0
assert(A.stray118(d) and d.loc.newL>0 and d.loc.oldR==0)
local used={};for k,n in pairs(d.loc) do if n>0 then assert(not used[n],k.." shares slot "..n);used[n]=true end end
assert(not A.stray118(d))
''')
print("PASS pistons in the car with a head off, gasket before head, stranded gasket moved to the bench")
