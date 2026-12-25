from alderMax import *
import itertools,csv
s=[]
for (kit,cam,head),(kind,drive) in itertools.product(itertools.product([7,5,8,4,3,6],[3,4,5,6],[4,5,6,7]),[(88,14),(76,14),(62,14),(1,4),(0,4),(0,3)]):
 try:
  x,y,r,c=car(kit,cam,head,kind,drive)
  band=[p.hp for i,p in y.points.items() if 3250<=p.rpm<=5500]
  s.append([kit,cam,head,kind,drive,round(y.peakHP,1),y.hpRPM,round(sum(band)/len(band),1),round(c.cr,2),r])
 except Exception as e:
  if not s:print(str(e)[:85])
s.sort(key=lambda row:-row[7])
with (out/'engines.csv').open('w',newline='') as f:
 w=csv.writer(f); w.writerow(['kit','cam','head','adder 0=Roots 1=wet (off) else mm','drive or jet index or psi','peak HP','peak rpm','mean HP 3250-5500','CR','risk']);w.writerows(s)
for k in [88,76,62,1,0]:print(k,[x for x in s if x[3]==k][:3])
print(len(s))
