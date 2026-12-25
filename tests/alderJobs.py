from alderMax import *
def job(n,name,kit,cam,head,kind,drive,ratio=355,box=5,conv=2,tire=4,body=0,**kw):
 g.spec=vm.table_from(kw) if kw.get("port") else None
 x,y,r,c=car(kit,cam,head,kind,drive,ratio,box,conv,tire,body)
 data={'label':name,'car':sweep121.plain(x),'build':[kit,cam,head,kind,drive,ratio,box,conv,tire,body],**kw}
 dest=out/'jobs';dest.mkdir(exist_ok=True)
 (dest/f'max{n}.json').write_text(json.dumps(data))
 print(n,name,round(y.peakHP),r)
if __name__=='__main__':
 job(1,'Wet408',5,5,6,1,4,355,photo=True)
 job(2,'Turbo408',7,6,7,88,14,323,photo=True)
 job(3,'Roots408',5,5,5,0,4,355)
 job(4,'Turbo383',4,6,7,76,14,323)
