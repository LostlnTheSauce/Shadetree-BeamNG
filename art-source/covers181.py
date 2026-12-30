"""Hollow valve covers. The shell gets an inner wall and an open lip, and the slab gasket goes:
the gasket is its own part (cool550CoverSeal) and is drawn only while there is one.
../render143/runtime/python.exe covers181.py     then cond180_front.py fronts, cond180.py --strict
Safe to run again: a cover that is already hollow is left alone."""
import sys
sys.argv=[sys.argv[0]]
exec(open('cond180_front.py').read().split("if __name__=='__main__':")[0])
T=2.9
def ring(a,b,z,r,n=7):
    out=[]
    for cx,cy,t in ((a-r,b-r,0),(r-a,b-r,1),(r-a,r-b,2),(a-r,r-b,3)):
        for i in range(n+1):
            q=(t+i/n)*pi/2;out.append((cx+r*cos(q),cy+r*sin(q),z))
    return np.array(out)
def shell(h,paint_):
    prof=[(67,293,8,22),(66,290,13,24),(64,288,h-23,24),(63,287,h-15,23),(60,284,h-8,21),(55,279,h-3,19),(48,272,h,16)]
    inner=[(a-T,b-T,z,r-T) for a,b,z,r in prof[1:-1]]+[(47,271,h-T,15.5)];inner[-2]=(54,278,h-3-T*.7,18.4)
    foot=[(64.3,288.3,0,22.5)]
    lip=[(70.7,297.7,0,18.2),(71.5,298.5,1.2,19),(71.5,298.5,6.6,19),(70.5,297.5,8,18)]
    seq=inner[::-1]+foot+lip+prof;k=len(inner)
    R=[ring(*x) for x in seq];n=len(R[0]);tri=[];mat=[]
    def cap(r,up,m):
        c=r.mean(0)
        for i in range(n):
            a,b=r[i],r[(i+1)%n];tri.append((c,a,b) if up else (c,b,a));mat.append(m)
    cap(R[0],False,'satin111')
    for j,(p,q) in enumerate(zip(R,R[1:])):
        for i in range(n):
            i2=(i+1)%n;m='satin111' if j<k else paint_
            tri.extend(((p[i],p[i2],q[i2]),(p[i],q[i2],q[i])));mat.extend((m,m))
    cap(R[-1],True,paint_)
    P=np.array(tri);v=np.einsum('ij,ij->i',P[:,0],np.cross(P[:,1],P[:,2])).sum()/6
    assert v>0,'inside out'
    return P,mat
def clear(s,h):
    """Ribs and bolt bosses stop inside the metal instead of poking into the hollow."""
    prof=[(67,293,8,22),(66,290,13,24),(64,288,h-23,24),(63,287,h-15,23),(60,284,h-8,21),(55,279,h-3,19),(48,272,h,16)]
    p=s.P.reshape(-1,3);roof=np.full(len(p),-1e3)
    for (a,b,z,r),(a2,b2,z2,r2) in zip(prof,prof[1:]):
        for t in np.linspace(0,1,9):
            A,B,Z,R=(u+(v-u)*t for u,v in ((a,a2),(b,b2),(z,z2),(r,r2)));A-=.8;B-=.8
            qx=np.maximum(np.abs(p[:,0])-(A-R),0);qy=np.maximum(np.abs(p[:,1])-(B-R),0)
            roof=np.where(np.hypot(qx,qy)<=R,np.maximum(roof,Z-.8),roof)
    q=p.copy();low=p[:,2]<roof;q[low,2]=roof[low];s.P=q.reshape(-1,3,3)
    s.take(~low.reshape(-1,3).all(1))
    e=np.linalg.norm(np.cross(s.P[:,1]-s.P[:,0],s.P[:,2]-s.P[:,0]),axis=1)>1e-3;s.take(e);facet(s,np.arange(len(s.P)),.78)
keys=['cover','coverChrome','coverChromeOpp','clubCover5','clubCover6']+[f'cover{t}P{c}{o}' for t in ('','S1','S4') for c in range(1,7) for o in ('','Opp')]
for key in keys:
    s=grab(key)
    if 'satin111' in s.names:print(key,'already hollow');continue
    c=comps(s);gone=np.zeros(len(s.M),bool);h=m=None
    for i in np.unique(c):
        j=c==i;p=s.P[j].reshape(-1,3);size=np.ptp(p,axis=0);name=s.names[s.M[j][0]]
        if name=='epdm' and size[1]>560 and p[:,2].max()<2:gone|=j
        elif size[1]>590 and p[:,2].max()<9:gone|=j
        elif size[1]>570 and size[2]>60:gone|=j;h=p[:,2].max();m=name
    assert m and gone.sum()>600,key
    s.take(~gone);clear(s,h);at=len(s.P);P,mats=shell(h,m)
    ids=np.array([s.id(x) for x in mats]);s.add(P,np.zeros_like(P),ids);facet(s,np.arange(at,len(s.P)),.78)
    save(key,0,s)
