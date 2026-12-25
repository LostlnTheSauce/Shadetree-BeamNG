from alderMax import *
import itertools
l=[]
for (kit,head,cam),(kind,drive) in itertools.product(itertools.product([4,5,7,8],[5,6,7],[4,5,6]),[(0,4),(2,4),(2,3),(76,10),(76,12),(88,11),(88,13),(62,10),(1,4)]):
 try:
  g.spec=vm.table_from(dict(race=True,runner=3,over=30,carb=7 if kind<3 else 11,intake=5 if kind==1 else None,timing=7 if kind!=1 else 10,enrich=3))
  x,y,r,c=car(kit,cam,head,kind,drive)
  band=[p.hp for i,p in y.points.items() if 4000<=p.rpm<=5750]
  l.append([round(sum(band)/len(band)),round(y.peakNm),round(y.peakHP),kit,cam,head,kind,drive])
 except Exception as e:
  if not l:print(str(e)[:110])
for k in [0,2,1,76,88,62]: print(k,[a for a in sorted(l,reverse=True) if a[6]==k][:3])
