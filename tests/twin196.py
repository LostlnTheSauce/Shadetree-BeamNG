"""1.9.6: the nitrous kit on a 6-71 and an 8-71. One plate alone is refused, the second kit comes in its own box,
two stacks under two carburetors, tubes, jets per plate, heights, what is in the way, loose tubes, saves."""
from pathlib import Path
src=Path('tests/nitrous186.py').read_text(encoding='utf-8')
exec(src[:src.index('vm.execute("""\n-- FROM THE BOX')])
vm.execute("""
for size=1,2 do
 car()
 local r=K.newRoots();r.owned["s"..size]=true;r.owned.large=true;r.staged,r.size,r.base,r.adapter=size,size,true,true;d.performance.roots=r
 d.catalog900.owned.i7=true;d.catalog900.intake,d.catalog900.stageIntake=7,7
 round("blower "..size)
 assert(W.block(d,"plate",true):find("One plate only"),W.block(d,"plate",true))
 -- Buying it once, in its own box.
 local n,row for i,x in ipairs(X.rows(d)) do if x.name=="Second wet plate" then n,row=i,x end end
 assert(n and row.price==389)
 local cash=d.business.cash;assert(X.buy(d,n));assert(d.business.cash==cash-389 or not d.business.economy)
 cash=d.business.cash;X.buy(d,n);assert(d.business.cash==cash,"paid twice")
 B.reconcile(S)
 local o for _,x in ipairs(d.delivery170.orders) do if x.title=="Second wet plate" then o=x end end
 assert(o and #o.pieces==6,"no box of its own");round("ordered second")
 for _,x in ipairs(d.delivery170.orders) do x.at=0 end;Z.update(S)
 while d.delivery170.orders[1] do assert(Z.take(S,d.delivery170.orders[1].box));S.grip10=nil end
 round("second kit")
 local p=d.performance
 for k,v in pairs({studsR="p5studsB196",lowR="p5gasketC196",plateR="p5plateB196",topR="p5gasketD196",blueR="p5tubeBlue196",redR="p5tubeRed196"}) do sku[k]=v;assert(item(key(k)),k) end
 return_=nil
 local list=W.list
 -- front stack with the solenoids, rear stack with the tubes
 local was=spots
 function spots(k)
  if W.addons[k] or k=="cradle" or k=="bottle" or k=="switch" then return was(k) end
  local out={}
  for _,y in ipairs({.12,-.116}) do local l=vec3(0,y,.185);for _,v in ipairs({{-.95,.15,.72},{.95,.15,.72},{.12,1.2,.68},{-.42,.66,.72},{.42,.66,.72},{-.62,-.45,.70},{.62,-.45,.70},{-.8,0,.35},{.8,0,.35},{-.7,-.35,.45},{.7,-.35,.45}}) do out[#out+1]=S.mount+l+vec3(v[1],v[2],v[3]) end end
  return out
 end
 function rear(k) local want=k
  S.grip10=key(k);position();local box=assert(W.seatBox(S,W.frames(S),k),k)
  for _,e in ipairs(spots(k)) do at(e,box.origin);local q,w=P.target(S,item(S.grip10),eye,f);if q and not w then break end end
  local ok,msg=use();assert(ok and W.on(d.performance,k),k.." "..tostring(msg));round(k) end
 for _,k in ipairs({"studs","low","plate","top","blue","red"}) do put(k);if W.bolts(p,k) then snug(k) end end
 p=d.performance
 assert(W.block(d,"blueR",true):find("second plate"))
 for _,k in ipairs({"studsR","lowR","plateR","topR"}) do rear(k) end
 p=d.performance;local a,b=W.shots(p);assert(a==50 and b==50)
 rear("blueR");rear("redR");snug("blueR");snug("redR")
 p=d.performance;a,b=W.shots(p);assert(a==100 and b==100)
 assert(math.abs(W.rise(d)-.0157)<1e-6 and math.abs(W.riseFront(d)-.0157)<1e-6)
 put("cradle");snug("cradle");put("bottle");assert(roll("bottle",1));snug("bottle")
 put("line");assert(e("coupling230"));snug("line");put("feedT");snug("feedT")
 put("switch");snug("switch");put("harness")
 for _,k in ipairs({"wireP","wireS","wireT"}) do assert(e(k)) end
 round("two plates finished");p=d.performance
 assert(next(p.wet186)==nil and K.valid(d) and P.valid(d))
 position()
 for _,m in ipairs({"p5lineTwin196","p5feedTTwin196","p5loomTwin196","p5plateB196","p5tubeBlue196","p5tubeRed196"}) do assert(S.objects[m],m) end
 assert(math.abs(moved.p5plate.y-S.mount.y-.120)<1e-3 and math.abs(moved.p5plateB196.y-S.mount.y+.116)<1e-3)
 -- jets under each of the four tube nuts
 wrench("fixblueR2",0);nut("fixblueR2");assert(B.act(S,"use",0,aim));p=d.performance;assert(p.jet2==2);wrench("fixblueR2",3)
 a,b=W.shots(p);assert(a==125 and b==100);p.jet2=nil
 p.jet,p.fuel,p.jet2,p.fuel2=4,4,4,4;assert(K.valid(d));a,b=W.shots(p);assert(a==300 and b==300)
 assert(K.packet(d):match(",1,300,300,"),K.packet(d))
 p.jet2,p.fuel2=5,1;assert(not K.valid(d));p.jet2=1.5;assert(not K.valid(d));p.jet,p.fuel,p.jet2,p.fuel2=1,1,nil,nil;assert(K.valid(d))
 -- a loose tube costs its own half, not both
 local function effect(id) d.bay1000.stops120={[id]=0};local _,fuel,gas=W.effect(d);d.bay1000.stops120=nil;return fuel,gas end
 local _,f0,g0=W.effect(d);assert(f0==100 and g0==100)
 local ff,gg=effect("fixblueR1");assert(ff==100 and gg>70 and gg<85,gg);ff,gg=effect("fixredR2");assert(gg==100 and ff>70 and ff<85)
 ff,gg=effect("fixred2");assert(ff>65 and ff<80)
 -- in the way
 assert(not P.act(S,"performance","plateR",0) and not P.act(S,"performance","plate",0) and not P.act(S,"performance","blue",0))
 assert(not P.act(S,"performance","r6adapter",0),"carb plate came out from under two wet plates")
 -- Both carburetors on: the lines and scoop reach at the new height.
 r=d.performance.roots;r.second=true;d.loc.quad=0;round("carbs");r=d.performance.roots;p=d.performance
 local BB=K.blower186
 assert(BB.block(d,"rail",true)==nil,BB.block(d,"rail",true));r.rail=true;assert(BB.block(d,"scoop",true)==nil);r.scoop=true;round("dressed");r=d.performance.roots;p=d.performance
 local v=BB.visible(S,S.rot);assert(v.r6Rail196 and not v.r6Rail and math.abs(v.r6Front[1].z-S.mount.z-.0157)<1e-5 and math.abs(v.r6Scoop[1].z-S.mount.z-.0157)<1e-5)
 local z=BB.bolts(r,"rail",nil,W.riseFront(d));assert(z[1][3]==.170 and math.abs(z[3][3]-.2727)<1e-6)
 assert(W.rough(d)==0);note_=p.wet186
 p.wet186={lowR=true};assert(W.rough(d)==2);p.wet186={}
 assert(W.block(d,"plate",false):find("carburetor") and W.block(d,"plateR",false):find("carburetor"))
 -- One plate under one carb only: uneven.
 r.rail,r.scoop=false,false;p.wet186={plateR=true,topR=true,lowR=true,blueR=true,redR=true}
 assert(K.valid(d));assert(BB.block(d,"rail",true):find("higher") and BB.block(d,"scoop",true):find("higher"))
 a,b=W.shots(p);assert(a==50 and b==50)
 p.wet186={studsR=true};assert(W.seatCarb(d):find("short"));p.wet186={}
 -- saves
 local function bad(t,why) local keep=p.wet186;p.wet186=t;assert(not K.valid(d),"accepted "..why);p.wet186=keep;assert(K.valid(d)) end
 bad({plateR=true},"tubes without plate");bad(nil,"no record");bad({blueR=1},"number")
 p.twin196=nil;assert(not K.valid(d));p.twin196=true
 -- and back off
 r.second=false;d.loc.quad=9;round("strip")
 local s=W.second
 slacken("blueR");slacken("redR");away("blueR","redR","topR","plateR","lowR","studsR")
 for _,x in ipairs(s) do assert(item(key(x[1])),"lost "..x[1]) end
 p=d.performance;a,b=W.shots(p);assert(a==50)
 spots=was
 print("PASS",size==1 and "6-71" or "8-71")
end
-- The kit for one carburetor, and the 177, are what they were.
car();assert(not d.performance.twin196);assert(W.block(d,"plateR",true):find("one carburetor"));local a,b=W.shots(d.performance);assert(a==50 and b==50)
print("PASS nitrous under two carburetors")
""")
