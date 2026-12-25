"""Scrap bin prices, tossing, cashing in; clipboard lists and notes. Real physics module."""
from pathlib import Path
import json,sys
from lupa.lua51 import LuaRuntime
L=LuaRuntime(unpack_returned_tuples=True)
L.execute('''
local mt={};mt.__index=mt
function vec3(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
mt.__add=function(a,b) return vec3(a.x+b.x,a.y+b.y,a.z+b.z) end
mt.__sub=function(a,b) return vec3(a.x-b.x,a.y-b.y,a.z-b.z) end
mt.dot=function(a,b) return a.x*b.x+a.y*b.y+a.z*b.z end
rot=setmetatable({},{__mul=function(_,v) return v end})
function check(n,f) local ok,e=pcall(f);print((ok and "ok   " or "FAIL ")..n..(ok and "" or "  "..tostring(e)));if not ok then bad=true end end
''')
load=lambda p:L.execute(Path(p).read_text(encoding='utf-8-sig'))
G=L.globals()
G.B=load('mod/lua/common/stgBin100.lua')
G.shadetree_loose1000=load('mod/lua/ge/extensions/shadetree/loose1000.lua')
G.R=load('mod/lua/common/stgRepair510.lua')
L.execute('''
shadetree_parts={repair510=R}
shadetree_business={ensure=function(d) return d.business end}
shadetree_bay1000={key170=function(b) local k="p"..b.next;b.next=b.next+1;return k end}
taken=nil
shadetree_carry1000={stow=function(S) local c=S.carry;S.carry=nil;return c end,take=function(S,c) S.carry=c;taken=true;return true end,model=function(c) return c.k end,label=function(c) return c.k end}
function part(t) local o={model="x",label="Part",x=2,y=0,z=0,yaw=0,w=.1,l=.1,h=.1,sleep=true,material="metal"};for k,v in pairs(t) do o[k]=v end return o end
function shop(items) return {loft130=true,centre=vec3(0,0,0),rot=rot,data={business={cash=100,economy=true,journal={}},bay1000={next=100,items=items or {}},carry1000={items={}}}} end
front={vec3(-3.2,-2.55,1.5),(function() local a=vec3(-1.13,0,-1.05);local n=math.sqrt(a:dot(a));return vec3(a.x/n,a.y/n,a.z/n) end)()}
above={vec3(-3.9,-2.55,1.7),(function() local a=vec3(-.85,0,-1.4);local n=math.sqrt(a:dot(a));return vec3(a.x/n,a.y/n,a.z/n) end)()}
function item(m,l) return part({model=m,label=l,w=.3,l=.5,h=.2}) end
function settle(S,sec) local list={};B.supports(S,function(x,y,z,w,l,h,m) list[#list+1]={x=x,y=y,z=z,w=w,l=l,h=h,material=m} end);for i=1,sec*30 do shadetree_loose1000.step(S.data.bay1000.items,list,1/30) end end
''')
L.execute('''
check("prices ignore condition",function()
 local d=shop().data
 local a=B.value(d,part{repair510={sku=8,tag=1,w=0,used=true}});local b=B.value(d,part{repair510={sku=8,tag=1,w=100,used=true}})
 assert(a and a==b and a>0)
 for _,k in ipairs{"cam","head","crank","piston"} do assert(B.value(d,part{cargo={k=k,uid="p1",sku=2}})>0,k) end
 for _,k in ipairs{"chain","camgear","crankgear","pan"} do assert(not B.value(d,part{cargo={k=k,uid="p1"}}),k) end
 for _,t in ipairs{{part090={kind="hub",owner=3}},{ticketPart080=true},{box170=1},{drive240="axle"},{run500=1},{wheel2302=1},{trim090={}},{sku120="x"},{source="carb"},{bundle={}},{at060=1},{minor=1},{}} do
  local v,why=B.value(d,part(t));assert(not v and #why>0 and #why<60)
 end
end)
check("toss, lie inside, lift out",function()
 local S=shop{a=part{key="carb",label="Carb",w=.25,l=.3,h=.15},b=part{repair510={sku=10,used=true},w=.2,l=.35,h=.1}}
 for _,id in ipairs{"a","b"} do S.grip10=id;local n,t=B.hint(S,front[1],front[2]);assert(t:find("Toss"),t);assert(B.act(S,"use",0,front[1],front[2],item)==true);assert(not S.grip10) end
 settle(S,3);for id,o in pairs(S.data.bay1000.items) do assert(B.inside(o) and o.z<.4 and o.sleep,id.." "..o.x.." "..o.y.." "..o.z) end
 assert(#B.contents(S)==2 and S.data.business.cash==100)
 assert(B.act(S,"use",0,above[1],above[2],item)==nil,"open top must leave picking to the parts")
 S.data.bay1000.items.a.x=2;assert(#B.contents(S)==1)
end)
check("heavy part goes in, one the engine needs comes back to the hands",function()
 local S=shop();S.carry={k="crank",uid="u1"};assert(B.act(S,"use",0,front[1],front[2],item));settle(S,3);assert(#B.contents(S)==1 and not S.carry)
 taken=nil;S.carry={k="pan",uid="u2"};local ok,why=B.act(S,"use",0,front[1],front[2],item);assert(ok==false and taken and S.carry and #why>0,why);assert(#B.contents(S)==1)
end)
check("cash in asks twice and pays once",function()
 local S=shop{a=part{key="carb"},b=part{cargo={k="crank",uid="u1"}},c=part{label="Customer hub",part090={kind="hub",owner=2}}}
 S.data.carry1000.items.u1={}
 for _,o in pairs(S.data.bay1000.items) do o.x,o.y,o.z=B.bin.x,B.bin.y,B.bin.floor end
 local ok,m=B.act(S,"use",0,front[1],front[2],item);assert(ok and m:find("again") and S.data.business.cash==100,m)
 ok,m=B.act(S,"use",0,front[1],front[2],item);assert(ok and S.data.business.cash==120,m)
 local it=S.data.bay1000.items;assert(not it.a and not it.b and it.c and not S.data.carry1000.items.u1)
 assert(#S.data.business.journal==1);ok,m=B.act(S,"use",0,front[1],front[2],item);assert(ok==false and S.data.business.cash==120,m)
end)
check("adding a part resets the second press",function()
 local S=shop{a=part{key="carb"}};local a=S.data.bay1000.items.a;a.x,a.y,a.z=B.bin.x,B.bin.y,B.bin.floor
 B.cash(S);local c=part{key="carb"};c.x,c.y,c.z=B.bin.x,B.bin.y+.3,B.bin.floor;S.data.bay1000.items.z=c;B.cash(S);assert(S.data.business.cash==100);B.cash(S);assert(S.data.business.cash==112)
end)
check("fills up, never overflows",function()
 local S=shop();local n=0
 for i=1,60 do S.data.bay1000.items["k"..i]=part{key="carb",w=.3,l=.4,h=.2};S.grip10="k"..i;local ok,m=B.toss(S,item);if not ok then assert(m:find("full"),m);assert(S.grip10=="k"..i);break end;S.grip10=nil;settle(S,1);n=n+1 end
 assert(n>=6 and n<60,n);settle(S,3);S.data.bay1000.items["k"..(n+1)]=nil;assert(#B.contents(S)==n)
end)
check("other garage and sandbox",function()
 local S=shop{a=part{key="carb"}};S.loft130=nil;S.grip10="a";assert(B.act(S,"use",0,front[1],front[2],item)==nil and B.hint(S,front[1],front[2])==nil)
 S=shop{a=part{key="carb"}};S.data.business.economy=false;local a=S.data.bay1000.items.a;a.x,a.y,a.z=B.bin.x,B.bin.y,B.bin.floor;B.cash(S);B.cash(S);assert(S.data.business.cash==100 and not S.data.bay1000.items.a)
end)
check("clearing the spot runs once",function()
 local S=shop{a=part{}};local a=S.data.bay1000.items.a;a.x,a.y=B.bin.x,B.bin.y
 local n=0;local function rec(b,o) n=n+1;o.x=3 return true end;B.clear(S,rec);a.x=B.bin.x;B.clear(S,rec);assert(n==1 and S.data.bay1000.bin100)
end)
check("notes",function()
 local d={business={}};assert(B.note(d,"call Wes\\r\\nx") and d.business.board100.t=="call Wes\\nx" and not B.note(d,"call Wes\\nx"))
 B.note(d,string.rep("a",399).."\\195\\169");assert(#d.business.board100.t==399);B.note(d,"");assert(d.business.board100==nil)
end)
check("readings",function()
 local t={};for i=1,8 do t[i]={k="compression:plug"..i,n="Compression",s="Dry "..(140+i).." psi / wet 160",w="Day 3"} end;t[9]={k="fuel:rail",n="Fuel pressure",s="6 psi   /   idle",w="Day 2"}
 local r=B.readings{health={log096=t},business={racing500={runs={{kind="drag",valid=true,elapsed=15.234,mph=91.4}}}}}
 assert(r[1][2]=="141  142  143  144" and r[2][2]=="145  146  147  148" and r[3][2]=="6 psi, idle" and r[4][2]:find("15.234"))
 assert(#B.readings{}==0)
end)
if bad then error("failed") end
''')
if len(sys.argv)>1:
    conv=lambda v:L.table_from({(int(k) if isinstance(k,str) and k.isdigit() else k):conv(x) for k,x in v.items()}) if isinstance(v,dict) else L.table_from([conv(x) for x in v]) if isinstance(v,list) else v
    for s in ('15','16'):
        d=conv(json.loads(next(Path(sys.argv[1]).rglob(f'shadetree_800_{s}.json')).read_text(encoding='utf-8')))
        S=L.table_from(dict(loft130=True,centre=L.eval('vec3(0,0,0)'),rot=G.rot,data=d))
        p=G.B.payload(d,S)
        print('slot',s,p.title,'| off',len(p.off),'+',p.more,'| readings',len(p.readings),'| all lines are label+place:',all(len(p.off[i+1])==2 for i in range(len(p.off))))
        n=ok=0
        for o in d.bay1000['items'].values():
            n+=1;v=G.B.value(d,o);ok+=not isinstance(v,tuple)
        print('  loose',n,'accepted',ok)
if len(sys.argv)>1:print([tuple(x.values()) for x in p.off.values()])
