"""Scrap pile prices, tossing, stacking, the scrap man; clipboard lists and notes. Real physics module."""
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
function aimAt(ex,ey,ez,x,y,z) local a=vec3(x-ex,y-ey,z-ez);local n=math.sqrt(a:dot(a));return {vec3(ex,ey,ez),vec3(a.x/n,a.y/n,a.z/n)} end
front=aimAt(B.pile.x+1.9,B.pile.y,1.65,B.pile.x,B.pile.y,.05)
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
function put(S,id,o) o.x,o.y,o.z=2,0,0;S.data.bay1000.items[id]=o;S.grip10=id;return B.act(S,"use",0,front[1],front[2],item) end
function overlaps(S)
 local a,n={},0
 local function f(v) local c,q=math.abs(math.cos(v.yaw)),math.abs(math.sin(v.yaw));return v.w*c+v.l*q,v.w*q+v.l*c end
 for _,o in pairs(S.data.bay1000.items) do if B.inside(o) then a[#a+1]=o end end
 for i=1,#a do for j=i+1,#a do
  local p,q=a[i],a[j];local w,l=f(p);local u,m=f(q)
  if math.abs(p.x-q.x)<(w+u)/2-.02 and math.abs(p.y-q.y)<(l+m)/2-.02 and p.z<q.z+q.h-.02 and q.z<p.z+p.h-.02 then n=n+1 end
 end end
 return n
end
check("toss, lie on the pile, take back",function()
 local S=shop{}
 local a,b=part{key="carb",label="Carb",w=.25,l=.3,h=.15},part{repair510={sku=10,used=true},w=.2,l=.35,h=.1}
 S.data.bay1000.items.a=a;S.grip10="a";local n,t=B.hint(S,front[1],front[2]);assert(t=="E   Toss on the scrap pile",t)
 assert(put(S,"a",a));assert(put(S,"b",b));assert(not S.grip10)
 settle(S,3);for id,o in pairs(S.data.bay1000.items) do assert(B.inside(o) and o.z>=.055 and o.z<.4 and o.sleep,id.." "..o.x.." "..o.y.." "..o.z) end
 assert(#B.contents(S)==2 and S.data.business.cash==100)
 assert(B.act(S,"use",0,front[1],front[2],item)==nil,"empty hands leave picking to the parts")
 local n,t=B.hint(S,front[1],front[2]);assert(n:find("lb") and not (n..t):find("%$") and t:find("phone"),n..t)
 a.x=2;assert(#B.contents(S)==1)
end)
check("heavy part goes on, one the engine needs comes back to the hands",function()
 local S=shop();S.carry={k="crank",uid="u1"};assert(B.act(S,"use",0,front[1],front[2],item));settle(S,3);assert(#B.contents(S)==1 and not S.carry)
 taken=nil;S.carry={k="pan",uid="u2"};local ok,why=B.act(S,"use",0,front[1],front[2],item);assert(ok==false and taken and S.carry and #why>0,why);assert(#B.contents(S)==1)
end)
check("anything goes, long or many, and it still looks like a pile",function()
 local S=shop()
 for i=1,60 do
  local o=part{key="carb",w=.15+(i*7%5)*.1,l=.15+(i*3%7)*.12,h=.08+(i%4)*.05}
  if i%15==0 then o=part{key="iron",w=.3,l=3.1,h=.2} end
  local ok,why=put(S,"k"..i,o);assert(ok==true,i.." "..tostring(why))
  settle(S,1.2)
 end
 settle(S,3)
 local ids=B.contents(S);assert(#ids==60,#ids)
 local top=0;for id,o in pairs(S.data.bay1000.items) do assert(o.sleep,id.." awake");top=math.max(top,o.z+o.h) end
 local n=overlaps(S);print("     60 parts, top "..string.format("%.2f",top).." m, overlapping pairs "..n)
 assert(n==0 and top<2.6)
 -- Pulling one out from the bottom brings the rest down, onto something.
 local low;for id,o in pairs(S.data.bay1000.items) do if o.z<.07 and (not low or id<low) then low=id end end
 S.data.bay1000.items[low]=nil;B.settle(S)
 assert(overlaps(S)==0);for id,o in pairs(S.data.bay1000.items) do assert(o.sleep and o.z>=.055) end
 assert(not B.settle(S),"settles once")
end)
check("the scrap man pays once and leaves what is not his",function()
 local S=shop{a=part{key="carb"},b=part{cargo={k="crank",uid="u1"}},c=part{label="Customer hub",part090={kind="hub",owner=2}},h=part{key="carb"}}
 S.data.carry1000.items.u1={}
 local i=0;for _,o in pairs(S.data.bay1000.items) do o.x,o.y,o.z=B.pile.x,B.pile.y+i*.3,B.pile.h;i=i+1 end
 S.grip10="h"
 local q=B.quote(S.data);assert(q.n==3 and q.stay==1 and #q.names==3)
 local ok,m=B.haul(S);assert(ok and S.data.business.cash==120 and m:find("lb") and m:find("+$20",1,true),m)
 local it=S.data.bay1000.items;assert(not it.a and not it.b and it.c and it.h and not S.data.carry1000.items.u1)
 assert(#S.data.business.journal==1)
 S.grip10=nil;it.h=nil;ok,m=B.haul(S);assert(ok==false and S.data.business.cash==120,m)
end)
check("a loaded head and a parts tray are not scrap",function()
 local S=shop()
 S.data.heads1000={bench1={seats140={3,3,3,3}}}
 assert(not B.value(S.data,part{cargo={k="head",refit=true,n=1,sku=6}}))
 assert(B.value(S.data,part{cargo={k="head",sku=6}})==12)
 assert(not B.value(S.data,part{model="partsTray140"}))
end)
check("other garage and sandbox",function()
 local S=shop{a=part{key="carb"}};S.loft130=nil;S.grip10="a";assert(B.act(S,"use",0,front[1],front[2],item)==nil and B.hint(S,front[1],front[2])==nil)
 S=shop{a=part{key="carb"}};S.data.business.economy=false;assert(put(S,"a",S.data.bay1000.items.a));assert(B.haul(S));assert(S.data.business.cash==100 and not S.data.bay1000.items.a)
end)
check("an old bin moves out to the pile once, nothing else does",function()
 local S=shop{a=part{key="carb",x=-4.7,y=-2.5,z=.11},b=part{key="iron",w=.5,l=.7,h=.25,x=-4.9,y=-2.4,z=.26},
  under=part{x=-4.7,y=-2.5,z=0},floor=part{x=-3,y=-2.5,z=0},hand=part{x=-4.7,y=-2.5,z=.3}}
 S.data.bay1000.bin100=true;S.grip10="hand"
 B.clear(S);local it=S.data.bay1000.items
 for _,k in ipairs{"a","b"} do assert(B.inside(it[k]) and it[k].sleep and it[k].rx==it[k].x,k) end
 assert(overlaps(S)==0 and #B.contents(S)==2 and it.under.x==-4.7 and it.floor.x==-3 and it.hand.x==-4.7)
 it.floor.x,it.floor.z=-4.7,.2;B.clear(S);assert(it.floor.x==-4.7,"only once")
 S=shop{a=part{key="carb",x=-4.7,y=-2.5,z=.11}};B.clear(S);assert(S.data.bay1000.items.a.x==-4.7 and S.data.bay1000.pile184)
end)
check("a set only counts when all of it is there",function()
 local all={a=true,b=true}
 shadetree_running600={scrap184=function(d,o,take,on)
  if on then for k in pairs(all) do if not on(k) then return nil,"Bring the rest of the set" end end end
  if take then for k in pairs(all) do d.bay1000.items[k]=nil end end
  return 5 end}
 local S=shop{a=part{run500="hub1",drive240="run_hub1"},b=part{run500="hub2",drive240="run_hub1"}}
 assert(put(S,"a",S.data.bay1000.items.a));assert(#B.contents(S)==0 and select(6,B.contents(S))==1)
 local _,t=B.hint(S,front[1],front[2]);assert(t:find("rest of the set"),t);assert(B.haul(S)==false)
 assert(put(S,"b",S.data.bay1000.items.b));assert(B.haul(S) and S.data.business.cash==110 and not next(S.data.bay1000.items))
 shadetree_running600=nil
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
