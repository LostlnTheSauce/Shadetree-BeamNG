"""1.1.1: nothing in another player's garage can become markup or a command."""
from lupa.lua51 import LuaRuntime
rt=LuaRuntime(unpack_returned_tuples=True)
Y=rt.eval('dofile("mod/lua/common/stgSync100.lua")')
for s in ('1,true,-2.5e-3,nil,"0.1,2,3",nan,"",353','{}'.replace('{}','0'),'"a","b"'):assert Y.plain(s),s
for s in ('1);os.execute("calc")--','1,os.execute"calc"','"a"..x','1,"open','[[x]]','{a=1}','1,f{}','"a\\",evil,"b"','1\n2','x','1,"a"x"b"'):assert not Y.plain(s),s
t=rt.eval('{name="<img src=x onerror=boom()>",n=3,ok=true,parts={"Valve springs (2)","Rear / Steel & whitewall","Project #1   /   $775 @ 5%"},["<b>"]={1,2}}')
w=Y.wash(t)
assert '<' not in w['name'] and '=' not in w['name'] and w['n']==3 and w['ok'] is True
assert [w['parts'][i] for i in (1,2,3)]==[t['parts'][i] for i in (1,2,3)] and w['b>'][2]==2
# Both players still agree on the record after cleaning, so it is not sent again and again.
assert Y.tally(t)==Y.tally(w)
deep=rt.eval('(function() local a={};local b=a;for i=1,500 do b.x={};b=b.x end;return a end)()');Y.wash(deep)
# Network layer: a frame arrives cleaned.
N=rt.eval('dofile("mod/lua/common/stgNet100.lua")')
rt.execute('got={}');rt.globals().N=N
rt.execute('''N.codec(function() return "x" end,function() return {t="say",s="<script>;=hi"} end)
local sent=false
local l=N.link({settimeout=function() end,setoption=function() end,send=function(_,s) return #s end,
 receive=function() if sent then return nil,"timeout","" end;sent=true;return nil,"timeout","00000001x" end})
N.step(l,.1,function(m) got=m end)''')
assert rt.eval('got.s')=='scripthi' or rt.eval('got.s')=='script>hi',rt.eval('got.s')
# Every place that joins record text into a car command asks first.
s=open('mod/lua/ge/extensions/shadetree/workshop.lua',encoding='utf-8').read()
i=s.index('M.plain111(set111,power,tune)');assert 0<s.index('stgCarb.set("..set111')-i<900 and s.find('stgPerformance.apply("%s"')>i
print('PASS wire111')
