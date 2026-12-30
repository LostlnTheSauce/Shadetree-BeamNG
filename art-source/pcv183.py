"""PCV valve and hose, 1.8.3. Engine frame, millimetres, -Y is the firewall.
The valve sits in the driver side cover between two cover bolts. Its hose loops
behind the carburetor to a fitting on the back wall of the intake plenum, which
both intakes share, so a carb spacer or swap never leaves the hose hanging.
../render143/runtime/python.exe pcv183.py    safe to run again"""
import sys
exec(open('kit160.py').read())
N_=V((-1,0,1)).normalized();IN=V((1,0,1)).normalized()
seat=V((-230.7,-92,-148.3))+N_*100+IN*26
def draw(n=16,k=28):
    # grommet, valve body, crimp ring and a moulded elbow
    turn('rubber',seat-N_*4,[(0,11),(3,14.5),(6.5,14.5),(8,11.5),(8,9)],N_,k)
    turn('nickel',seat,[(2,9),(18,9),(19.5,10.4),(23,10.4),(24.5,8.6),(30,8.6),(31,5)],N_,k)
    top=seat+N_*28
    hose=[top-N_*6,top+N_*8,top+N_*19+IN*5+V((0,-3,0)),V((-262,-112,26)),V((-222,-134,30)),V((-168,-156,12)),V((-112,-168,-10)),V((-62,-164,-28)),V((-30,-142,-41)),V((-22,-116,-46)),V((-22,-101,-46))]
    def smooth(p,n=7 if n>10 else 4):
        P=[p[0]*2-p[1]]+p+[p[-1]*2-p[-2]];o=[]
        for i in range(1,len(P)-2):
            a,b,c,d=P[i-1:i+3]
            for k in range(n):
                t=k/n;o.append(.5*((b*2)+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(b*3-a-c*3+d)*t**3))
        return o+[p[-1]]
    line=smooth(hose);loft('rubber',circular(line,[8.6]*len(line),n))
    def clamp(p,q):
        """Wire spring clamp with its two ears."""
        q=V(q).normalized();u,v=basis(q);turn('nickel',p-q*3,[(0,8.7),(0,10),(6,10),(6,8.7)],q,k)
        for s in(-3,3):pin('nickel',p+v*9+u*s,p+v*15+u*s*1.5,1.2,8)
    clamp(line[9],line[10]-line[8]);clamp(line[-4],line[-3]-line[-5])
    # brass fitting screwed into the plenum
    BACKY=V((0,-1,0))
    turn('brass',V((-22,-84,-46)),[(0,8),(10,8),(10,6),(24,6),(26,5)],BACKY,k)
    turn('brass',V((-22,-88,-46)),[(0,.1),(0,11),(5,11),(5,6)],BACKY,6)
def made(*a):
    global bm
    got=[];draw(*a);export('pcv183',False,False,join=lambda p,n,g:(got.append((p,n,g)),(p,n,g))[1]);return got[0]
write('pcv400',*made(),False,True)
# The driven copy shares the engine but faces the other way, with fewer sides.
p,n,g=made(9,12)
write('feed',p*[-1,-1,1]+[0,-1.2,.75],n*[-1,-1,1],g,True,False)
