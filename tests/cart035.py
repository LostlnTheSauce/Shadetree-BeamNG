"""Rolling cart and fixed table share one inventory. Run at project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import ast
lua=LuaRuntime()
# Reuse the simulated camera, table and complete teardown from handling13.
calls=[node.value.args[0].value for node in ast.parse(Path("tests/handling13.py").read_text()).body
       if isinstance(node,ast.Expr) and isinstance(node.value,ast.Call) and isinstance(node.value.args[0],ast.Constant)]
lua.execute(calls[0])
for mod in ("service","surgery","top","bottom","shortblock","handling","shop"):
    lua.globals()["shadetree_"+mod]=lua.execute(Path("mod/lua/ge/extensions/shadetree",mod+".lua").read_text())
lua.execute(calls[1].split("assert(B.buy")[0]+"""
function quatFromDir(f)
 if f.x~=1 then return S.rot end
 return setmetatable({},{__mul=function(_,p) return vec3(p.y,-p.x,p.z) end})
end
S.data.loc.ratchet=6
local function cart(i,delta,expected)
 scene()
 eye=S.cartParked and vec3(-1.86,3,1.55) or vec3(-1.92,1.58,1.55)
 f=(S.cartTargets[i]-eye):normalized()
 assert(M.cartHit(S,eye,f),i)
 assert(M.draw(S))
 local ok,msg=M.act(S,eye,f,delta or 0)
 assert(ok==(expected~=false),tostring(i)..' '..tostring(msg))
 scene()
end
cart('handle');assert(S.cartParked)
cart('handle');assert(not S.cartParked)
cart(1);assert(S.carry.kind==1);cart('handle',0,false);use(1)
cart(2);assert(S.carry.kind==2);cart(2)
cart(3);assert(S.carry.kind==3);use('crank')
for i=1,5 do assert(B.act(S.data,'main'..i,0)) end
for i=1,10 do b.mainBolt[i]=3 end
for i=1,8 do
 cart(4);assert(S.carry.kind==4 and b.stock[7]==9-i)
 use('piston'..i);assert(b.stock[7]==8-i and b.stock[5]==8-i)
end
cart(4,0,false)
cart('ratchet');assert(S.hand=='ratchet' and S.data.loc.ratchet==-1 and not S.shortblock)
cart('ratchet');assert(not S.hand and S.data.loc.ratchet==6)
cart('ratchet');S.data.loc.lid=6;cart('ratchet');assert(S.data.loc.ratchet==1)
-- Named garages: no bench ratchet to see, aim at or pick up.
S.rear1000=true;local rx=S.cartTargets.ratchet;scene()
assert(not S.cartTargets.ratchet)
f=(rx-eye):normalized();local ok=M.act(S,eye,f,0);assert(S.hand~='ratchet' and S.data.loc.ratchet==1)
print('PASS cart docking / tool storage / shared stock / eight individual installations')
""")
