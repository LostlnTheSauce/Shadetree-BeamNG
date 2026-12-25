"""Machinist's straightedge and feeler gauge set, modeled from scratch. Metres in the head's frame, the
gasket face is z=0 looking down, the bar runs along Y. A 24 in bar stands on edge, as in
https://autorestorer.com/articles/checking_for_warped_heads_and_decks-1912"""
from pathlib import Path
exec(Path('wear510.py').read_text(encoding='utf8').split('def valve(')[0])
def loft(m,section,axis0,axis1,at):
    """Extrude a convex outline between two positions. at(u,v,t) gives mm."""
    n=len(section)
    a=[at(u,v,axis0) for u,v in section];b=[at(u,v,axis1) for u,v in section]
    def face(*q):
        c=np.mean(a+b,axis=0);k=np.cross(np.subtract(q[1],q[0]),np.subtract(q[2],q[0]))
        q=q if k@(np.mean(q,axis=0)-c)>0 else q[::-1]
        for i in range(1,len(q)-1):tri(m,*(np.array([q[0],q[i],q[i+1]])*.001))
    for i in range(n):face(a[i],a[(i+1)%n],b[(i+1)%n],b[i])
    face(*a);face(*b)
bar=[(-1,0),(1,0),(3.2,-5),(3.2,-34),(2.2,-36),(-2.2,-36),(-3.2,-34),(-3.2,-5)]
loft('steel807',bar,-305,305,lambda u,v,t:(u,t,v))
for s in (-1,1):loft('phosphate',[(s*3.2,-12),(s*3.35,-12),(s*3.35,-13),(s*3.2,-13)],-290,290,lambda u,v,t:(u,t,v))
for y in (-292,292):loft('nickel',[(-3.6,-18),(3.6,-18),(3.6,-26),(-3.6,-26)],y-4,y+4,lambda u,v,t:(u,t,v))
save('edge097')
# Blades fan out of a slim case. The one in use reaches forward under the bar.
def blade(m,ang,lo,hi,z,w=6.2,thick=.32):
    c,s=cos(ang),sin(ang)
    out=[(lo,-w),(hi-4,-w),(hi,-w+4),(hi,w-4),(hi-4,w),(lo,w)]
    loft(m,out,z,z-thick,lambda u,v,t:(100-(u*c-v*s),u*s+v*c,t))
blade('nickel',0,0,100,0)
for i,a in enumerate((.42,.56,.70,.84)):blade('steel807' if i%2 else 'plated',a,0,88,-.7-.5*i)
for z in (-.45,-3.2):
    loft('phosphate',[(-6,-8),(92,-8),(96,-4),(96,4),(92,8),(-6,8),(-9,4),(-9,-4)],z,z-1.1,lambda u,v,t:(100+u,v,t))
loft('zinc',[(4*cos(i*pi/6),4*sin(i*pi/6)) for i in range(12)],-.1,-5,lambda u,v,t:(100+u,v,t))
save('feeler097')
