"""First-person right hand, 1.6.0. Work glove with a dipped palm, strap and a rolled
shirt cuff. Replaces glove() from hand106 on every held tool, the tools stay as they are.
Z along the handle, -Y toward the eye, palm on +X."""
exec(open('kit160.py').read())
import subprocess
SRC=Path('hand106.py').read_text()
OLD={}
def old_glove(r):
    if r not in OLD:
        env={'__file__':'hand106.py'};exec(SRC[:SRC.index('# Offset open jaw')],env);env['glove'](r)
        p=np.asarray(env['verts'])*1000
        OLD[r]={tuple(np.round(q.mean(0),1)) for i in env['faces'].values() for q in p[np.asarray(i)].reshape(-1,3,3)}
    return OLD[r]
def original(key):
    """The 1.5.2 mesh, so running this twice is safe."""
    s=subprocess.run(['git','show','4ca5100:'+str((SHOP/f'stg_{key}.dae').as_posix())],capture_output=True,text=True,check=True).stdout
    folder=Path(__import__('tempfile').mkdtemp());(folder/f'stg_{key}.dae').write_text(s)
    return read(key,folder)
def tool(key):
    parts=original(key);best=None
    for r in (9,14,17):
        g=old_glove(r);out=[];cut=0
        for m,p,n in parts:
            hit=np.array([tuple(np.round(q,1)) in g for q in p.mean(1)],bool) if len(p) else np.zeros(0,bool);cut+=hit.sum()
            if (~hit).any():out.append((m,p[~hit],n[~hit]))
        if not best or cut>best[0]:best=(cut,r,out)
    total=sum(len(p) for m,p,n in parts);print(key,'glove radius',best[1],'removed',best[0],'of',total,'glove had',len(old_glove(best[1])))
    assert best[0]>.95*len(old_glove(best[1])),key
    return best[1],best[2]
def hand(r):
    # Fingers wrap by arc length, so a fat grip leaves them less closed.
    tips=[]
    def around_grip(z,R,a):return V((R*cos(a),R*sin(a),z))
    fingers=[(17,98,8.7),(-1.5,103,9.0),(-20,98,8.7),(-37,82,7.7)]
    def flesh():
        for j,(z,l,f) in enumerate(fingers):
            R=r+f*.93;a0=radians(28);span=min(l/R,radians(262));P=[];Q=[]
            # joints sit proud of the pads between them
            for t,w in ((0,1.12),(.18,1.0),(.36,1.10),(.52,.95),(.67,1.04),(.83,.93),(1,.86)):
                a=a0+span*t;k=1+.045*(w-1)/.1
                P.append(around_grip(z-3.5*t+(1.2 if j==0 else -.8*(j==3)),R*k,a));Q.append(f*w)
            limb(P,Q);tips.append(P[-1])
            knuckle=P[0]
            limb([knuckle,(r+15,r*.45+3,z*.72-10),(r+22,1,-52)],[f*1.12,f*1.28,f*1.35],flat=1)
        # heel of the hand, thumb muscle, thumb
        limb([(r+16,2,2),(r+20,0,-26),(r+23,-1,-56)],[13,15.5,15])
        limb([(r+22,-6,-50),(r+15,-r*.55-9,-24),(r+5,-r-10,-2)],[13.5,14.5,11.5])
        limb([(r+7,-r-9,-6),(r-3,-r-11.5,14),(-r*.35,-r-10.5,27),(-r*.8-4,-r-8,35)],[11.4,10.0,10.2,8.0])
        # wrist
        limb([(r+22,0,-50),(r+27,-5,-68),(r+33,-13,-88)],[17,17.5,19])
    def skin(c,n):
        # Dipped rubber on palm and fingertips, knit fabric on the back of the hand.
        x,y,z=c;rad=hypot(x,y)
        if (V((x,y,z))-V((r+30,-9,-80))).length<17+6 and z<-62:return 'glove160'
        inward=-(n.x*x+n.y*y)/max(rad,1)
        a=atan2(y,x)%tau
        if inward>-.15:return 'grip160'
        if y<-r*.2 and x<r+2 :return 'grip160'
        return 'glove160'
    casting('glove160',flesh,voxel=1.25,soft=5,tris=9000,paint=skin)
    # Thumbnail side seam and finger seams read as stitching at arm's length
    axis=(V((r+33,-13,-88))-V((r+25,-3,-62))).normalized()
    w=V((r+28,-6.5,-72))
    turn('cuff160',w,[(-7,19.2),(-6,20.6),(6,21.2),(7,20),(7,17),(-7,17)],axis,28,True)
    u,v=basis(axis);f=V((-.25,-1,.1));f=(f-axis*f.dot(axis)).normalized();g=axis.cross(f)
    q=w+f*20.4
    loft('grip160',[[q+axis*(s*5.2)+g*t+f*(.2+h) for s,t in ((-1,-13),(1,-13),(1,11),(-1,11))] for h in (-1.5,1.3)])
    loft('ember',[[q+axis*(s*2.2)+g*t+f*(1.6+h) for s,t in ((-1,-8),(1,-8),(1,-1),(-1,-1))] for h in (-.5,.3)])
    # Shirt sleeve: folds gather toward the wrist, turned cuff at the end
    base=w+axis*8;elbow=axis.lerp(V((.33,-.55,-.77)),.75).normalized()
    c=[];rad=[]
    for i in range(15):
        t=i/14;d=axis.lerp(elbow,min(1,t*1.6)).normalized();c.append(base+d*(t*118))
        rad.append(23+9*t+(1.3*sin(i*2.1)+.8*sin(i*3.7+1))*(1 if i>2 else .2))
    rings=circular(c,rad,30);rng=random.Random(4)
    for i,row in enumerate(rings):
        for k,p in enumerate(row):
            a=tau*k/30;row[k]=c[i]+(p-c[i])*(1+.032*sin(3*a+i*.9)+.022*sin(5*a-i*1.3))
    inner=[[c[0]+(p-c[0])*.86 for p in rings[0]],[c[1]+(p-c[1])*.80 for p in rings[1]]]
    loft('sleeve160',inner[::-1]+rings+[[c[-1]+(p-c[-1])*.5 for p in rings[-1]]])
    turn('sleeve160',c[1],[(-9,24.3),(-8,25.7),(8,27.2),(9,26),(9,23),(-9,22.4)],(c[2]-c[0]).normalized(),30,True)
    for s in (-6.4,6.2):turn('stitch160',c[1],[(s-.3,25.4+s*.09),(s-.3,26.4+s*.09),(s+.3,26.4+s*.09),(s+.3,25.4+s*.09)],(c[2]-c[0]).normalized(),30,True)
for key in sys.argv[1:] or ('combo','ratchet','torque','cordless','impact','phillips','flat','spark'):
    r,rest=tool('held106'+key);hand(r);export('held106'+key,road=False,join=keep(rest))
