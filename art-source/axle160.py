"""Axle, wear films, fluid jugs and battery cables, 1.6.0 second pass. Millimetres.
film() grows dirt from the surface of the part it sits on, so it follows the metal."""
exec(open('parts160.py').read().split('@part')[0])
from mathutils import noise
import subprocess,tempfile
_was=Path(tempfile.mkdtemp())
def before(key):
    """The 1.5.2 shape, so a second run does not work on its own output."""
    f=_was/f'stg_{key}.dae'
    if not f.exists():f.write_bytes(subprocess.check_output(['git','show',f'4d9e191:mod/art/shapes/shadetree_grant/stg_{key}.dae']))
    return read(key,_was)
def grain(p,s=6.,seed=0.):return noise.fractal(V(p)/s+V((seed,seed*1.7,-seed)),1.,2.,3)
def skin(keys,size,test=lambda c:True):
    """Welded, evenly subdivided surface of existing meshes."""
    b=bmesh.new()
    for k in keys:
        for _,p,_n in before(k):
            for t in p:
                if test(t.mean(0)):b.faces.new([b.verts.new(q) for q in t])
    bmesh.ops.remove_doubles(b,verts=list(b.verts),dist=.02)
    for _ in range(7):
        long=[e for e in b.edges if e.calc_length()>size]
        if not long:break
        bmesh.ops.subdivide_edges(b,edges=long,cuts=1);bmesh.ops.triangulate(b,faces=list(b.faces))
    b.normal_update();return b
def film(b,mat,field,thick=.5,rise=.6,paint=None):
    """Keep where field>0, trimmed on the zero line so the edge is smooth. Middles stand proud."""
    val={v:field(v.co) for v in b.verts};made={}
    def at(v):
        if v not in made:made[v]=bm.verts.new(v.co+v.normal*(thick*.35+rise*min(1,val[v])))
        return made[v]
    def edge(u,w):
        k=frozenset((u,w))
        if k not in made:
            t=val[u]/(val[u]-val[w]);made[k]=bm.verts.new(u.co.lerp(w.co,t)+u.normal.lerp(w.normal,t)*.06)
        return made[k]
    for f in b.faces:
        V3=list(f.verts);out_=[]
        for i,v in enumerate(V3):
            w=V3[(i+1)%len(V3)]
            if val[v]>0:out_.append(at(v))
            if (val[v]>0)!=(val[w]>0):out_.append(edge(v,w))
        if len(out_)<3:continue
        k=(paint(f.calc_center_median()) if paint else None) or mat
        if k not in materials:materials.append(k)
        try:bm.faces.new(out_).material_index=materials.index(k)
        except ValueError:pass

@part
def carrier():
    for kind,mat in ((1,'dark'),(2,'blue'),(3,'red')):
        def shell():
            turn('x',(0,0,0),[(-158,44),(-150,47),(-128,52),(-116,78),(-98,112),(-70,136),(-30,146),(20,147),(58,140),(76,131),(80,133),(94,133)],Z,72)
            for s in (-1,1):turn('x',(0,0,-3),[(110,62),(138,57),(146,55),(149,64),(164,64)],X*s,48)
            for a in (.5,1.1,2.04,2.64,3.64,4.24,5.18,5.78):
                rows=[polar(56,a,-132),polar(118,a,-94),polar(142,a,-50),polar(139,a,40),polar(128,a,74)]
                limb(rows,[7,8,8,8,6],'x',10)
        def hollow():
            turn('x',(0,0,0),[(-104,46),(-88,84),(-54,112),(-10,120),(40,116),(80,104),(120,104)],Z,64)
            for a in around(10,.5):pin('x',polar(119,a,70),polar(119,a,110),4.6,14)
            block('x',0,0,109,320,320,30,0)
        def rim():
            turn('aluminium111',(0,0,0),[(90,103.6),(94.6,104.6),(95.2,105.6),(95.2,131.6),(94.6,132.8),(90,133.4)],Z,80,True)
            for a in around(10,.5):turn('dark',polar(119,a,95.2),[(0,5),(.15,4.9)],Z,18)
        casting(mat,shell,hollow,voxel=2.6,soft=5,tris=20000,paint=lambda c,n:'aluminium111' if n.z>.97 and c.z>92 else 'phosphate' if hypot(c.x,c.y)<125 and c.z>-107 and n.x*c.x+n.y*c.y+n.z*(c.z+10)<0 else None)
        rim()
        for s in (-1,1):
            turn('steel807',(s*164,0,-3),[(0,24),(0,63),(3.4,62.4),(3.4,24)],X*s,48,True)
            for a in around(4,.5):hexbolt((s*167,50*cos(a),-3+50*sin(a)),X*s,11,3.4,'zinc',False,False)
        turn('zinc',(0,0,-158),[(0,30),(-1,26)],Z,40) if False else None
        turn('brass',(86,-118,-20),[(0,1)],Z,6) if False else None
        export(f'u5carrier120{kind}',road=False)
        # the piece in hand: the same case with its differential in the saddle
        casting(mat,shell,hollow,voxel=2.6,soft=5,tris=20000,paint=lambda c,n:'aluminium111' if n.z>.97 and c.z>92 else 'phosphate' if hypot(c.x,c.y)<125 and c.z>-107 and n.x*c.x+n.y*c.y+n.z*(c.z+10)<0 else None)
        rim()
        for s in (-1,1):
            turn('steel807',(s*164,0,-3),[(0,24),(0,63),(-10,62),(-10,24)],-X*s,48,True)
        def case():
            turn('x',(0,0,36),[(-62,24),(-50,30),(-44,52),(-30,60),(26,60),(38,52),(46,30),(62,24)],X,48)
        def windows():
            if kind==3:
                for a in around(6):pin('x',(-10,60*cos(a),36+60*sin(a)),(6,60*cos(a),36+60*sin(a)),6,14)
            else:block('x',-2,0,36,44,200,52,8);block('x',-2,0,80,44,56,40,8)
        casting('iron111',case,windows,voxel=1.6,soft=4,tris=5200)
        turn('steel807',(0,0,36),[(-44,56),(-44,84),(-31,84),(-31,56)],X,64,True)
        for a in around(10):hexbolt((-31,71*cos(a),36+71*sin(a)),X,12,6,'phosphate',False,False)
        for s in (-1,1):
            turn('steel807',(s*50,0,36),[(0,25),(0,38),(16,38),(16,25)],X*s,48,True)
            prism('iron111',[(-52,20),(52,20),(52,40),(41,62),(22,79),(0,84),(-22,79),(-41,62),(-52,40)],s*51,s*65,'x',2)
            for y in (-46,46):hexbolt((s*58,y,42),Z,15,9)
        if kind!=3:
            pin('steel807',(-2,0,6),(-2,0,92),8.4,20)
            for s in (-1,1):turn('steel807',(-2+s*8,0,36),[(0,26),(5,25),(12,17)],X*s,22)
            if kind==2:
                for y in (-13,13):spring=[V((-20+36*i/60,y+4*cos(i*.9),62+4*sin(i*.9))) for i in range(61)];loft('zinc',circular(spring,[1.1]*61,6))
        export(f'u5diff{kind}',road=False)

@part
def ratio():
    teeth={273:41,283:34,308:37,323:42,337:37,355:39,373:41,390:39,410:41,430:43,456:41,488:39,513:41}
    for n,count in teeth.items():
        # blank, spiral bevel teeth on the pinion side (-Z), ten bolts on the flange side
        turn('steel807',(0,0,0),[(13,84),(14,86),(14,116),(12,119),(4,123),(0,121),(-6,96),(-6,84)],Z,84,True)
        for i in range(count):
            a=tau*i/count;w=tau/count;rows=[]
            for r,t,z0,z1 in ((92,.21,-4.5,-9),(101,.22,-3,-11),(111,.23,-1,-10.5),(121.6,.23,2.5,-6.4)):
                s=a+(r-92)*.0105
                rows.append([polar(r,s-w*t*1.35,z0+2),polar(r,s+w*t*1.35,z0+2),polar(r+.6,s+w*t*.6,z1),polar(r+.6,s-w*t*.6,z1)])
            loft('satin111',rows)
        def flange():
            turn('x',(0,0,0),[(-32,36),(-30,40),(-14,41),(-10,60),(-5,80),(14,83),(18,82),(20,70),(24,52),(31,50)],Z,60)
        # differential side flange with its bearing journal, bored through
        turn('iron111',(0,0,0),[(-32,52),(-32,66),(-30,68),(-12,69),(-8,83),(13.6,84),(18,82),(19,72),(22,69),(30,68),(31,66),(31,52)],Z,64,True)
        turn('steel807',(0,0,0),[(-31,68),(-31,71),(-17,71),(-17,68)],Z,64,True)
        for a in around(10):hexbolt(polar(99,a,13.4) if False else polar(76,a,17.8),Z,11,5.4,'phosphate',False)
        k=len(bm.verts);letters(f'{n//100}.{n%100:02d}',0,0,0,7,'dark',False,.4,26,.02);bm.verts.ensure_lookup_table()
        for v in bm.verts[k:]:v.co=V((v.co.x,v.co.z-101,-v.co.y+14.1))
        export(f'u5ratio{n}',road=False)

@part
def element():
    # Used fuel filter elements. Same pleat count and window as the fresh one.
    for key,level in (('wear513FilterDirty',.35),('wear513FilterBlocked',1.1)):
        n=48;R=34;P=[]
        for j in range(R):
            z=-36.4+31.6*j/(R-1);P.append([polar((29.6 if i%2 else 26.4)+.25*grain((i,j,0),5),tau*i/(2*n),z) for i in range(2*n)])
        G=[[bm.verts.new(p) for p in row] for row in P]
        for m in ('kraft','walnut','grime160'):
            if m not in materials:materials.append(m)
        for j in range(R-1):
            for i in range(2*n):
                q=[G[j][i],G[j][(i+1)%(2*n)],G[j+1][(i+1)%(2*n)],G[j+1][i]];c=sum((v.co for v in q),V((0,0,0)))/4
                # silt settles low and in the valleys, stains wick up from it
                d=level+.34*grain((atan2(c.y,c.x)*9,c.z*.5,0),6,3)+.16*noise.noise(V((i*.9,j*.35,1)))-(c.z+36)/34
                bm.faces.new(q).material_index=materials.index('kraft' if d<-.10 else 'walnut' if d<.05 else 'grime160')
        for z0,z1 in ((-38,-35.6),(-5.6,-3)):turn('zinc',(0,0,0),[(z0,12),(z0,29.4),(z0+.5,30),(z1-.5,30),(z1,29.4),(z1,12)],Z,60,True)
        turn('kraft',(0,0,0),[(-36,23),(-36,24),(-5,24),(-5,23)],Z,40,True)
        export(key,road=False)

@part
def shocks():
    # Dust ring and oil runs at the shaft seal, taken from the damper's own skin.
    for c in ('FL','FR','RL','RR'):
        base=f'gear1500{c}1'
        P=np.concatenate([p.reshape(-1,3) for _,p,_n in read(base)]);o=P.mean(0);w,U=np.linalg.eigh(np.cov((P-o).T));d=V(U[:,2]);d=d if d.z<0 else -d
        t=(P-o)@np.array(d);top,end=t.min(),t.max();O=V(o)+d*top;L=end-top;u,v=basis(d)
        def polar_of(p):q=V(p)-O;return q.dot(d),atan2(q.dot(v),q.dot(u))
        b=skin([base],6)
        film(b,'grime160',lambda p:(lambda h,a:min(.9,.62-abs(h-L*.2)/(L*.17)+.9*grain(p,7,2)))(*polar_of(p)),.3,.35)
        export(f'gear1500{c}Dust',road=False)
        random.seed(ord(c[0])*7+ord(c[1]));runs=[(random.uniform(-pi,pi),random.uniform(.16,.34),random.uniform(.45,.98)*L) for _ in range(7)]
        def wet(p):
            h,a=polar_of(p);best=.55-abs(h-L*.17)/(L*.12)+.7*grain(p,8,4)
            for a0,w0,l in runs:
                da=abs((a-a0-.045*sin(h*.13+a0*3)+pi)%tau-pi)
                if h>L*.1:best=max(best,min(1-da/(w0*(1-.35*h/l)),(l-h)/6))
            return best
        b2=skin([base],5);film(b2,'wetoil160',wet,.35,.75)
        export(f'gear1500{c}Oil',road=False);b.free();b2.free()

@part
def crusts():
    """Lumpy deposits where plain wedges stood."""
    for key in [f'r80aged{k}{q}' for k in ('lower','upper','tie') for q in 'LR']:
        b=skin([key],2.6);film(b,'rust160',lambda p:.22+.8*grain(p,6,len(key)),.2,.9,lambda c:'grime160' if grain(c,4,9)>.22 else None);b.free();export(key,road=False)
    for key,mat,size in (('cool550Scale','scale160',1.2),('r80grease1','grime160',1.3),('r80grease2','grease160',1.3)):
        parts=before(key);old=bmesh.new();by={}
        for m,p,_ in parts:by.setdefault({'patina':'rust160','agedIron':'grime160','oil':'grease160','512_wet':'grease160','faded':'scale160','ivory':'scale160','walnut':'rust160','grain':'rust160'}.get(m,mat),[]).append(p)
        for m,ps in by.items():
            T=np.concatenate(ps);area=np.linalg.norm(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]),axis=1);area/=area.sum();rng=np.random.default_rng(len(T))
            N=int(min(260,max(40,len(T)*1.3)))
            def lumps():
                for i in rng.choice(len(T),N,p=area):
                    r=rng.dirichlet((1,1,1));q=r@T[i];s=size*rng.uniform(.5,1.25);ball(q,(s,s*rng.uniform(.7,1.2),s*rng.uniform(.6,1)),'x',5)
            casting(m,lumps,None,voxel=size*.42,soft=2,tris=2000)
        export(key,road=False)

def rings_of(p,n):
    k=max(1,round(len(p)/(2*n)));c=[]
    for q in np.array_split(p,k):
        ev=q[::2];
        if not c:c.append(ev[:,0].mean(0))
        c.append(ev[:,1].mean(0))
    return [V(x) for x in c]
@part
def cables():
    # Same end points and clamps, bent the way stranded cable bends.
    for key,mat,n,r,native_ in (('m4ground','rubber',12,7.6,1),('free130ground','rubber',12,7.6,0),('rearOn160ground','rubber',12,7.6,0),('rearFree160ground','rubber',12,7.6,0),('rearOn160positive','red',12,7.6,0),('rearFree160positive','red',12,7.6,0),('pcv400','rubber',10,9.4,0)):
        parts=before(key);kept=[];path_=None
        for m,p,nn in parts:
            if m==mat:
                cut=len(p) if mat=='rubber' else len(p)-284
                c=rings_of(p[:cut],n);r0=np.linalg.norm(p[0,0]-np.array(c[0]));path_=c
                if cut<len(p):kept.append((m,p[cut:],nn[cut:]))
            else:kept.append((m,p,nn))
        pts=[path_[0],path_[0].lerp(path_[1],.18)]+path_[1:-1]+[path_[-1].lerp(path_[-2],.18),path_[-1]]
        tube(mat,pts,r0,18,4)
        if key!='pcv400':
            # crimped ring terminal at the loose end
            e,q=path_[-1],(path_[-1]-path_[-2]).normalized();turn('leadDull120' if any(m=='leadDull120' for m,_,_ in kept) else 'nickel',e-q*13,[(0,r0+.3),(1,r0+1.4),(16,r0+1.4),(17,r0*.7)],q,20)
        k=keep(kept)
        def j(P,N,G,key=key,native_=native_):
            P,N,G=k(P,N,G)
            if native_ and native_of(key):write(key,P,N,G,True,False)
            return P,N,G
        export(key,road=False,join=j)

def bottle(body,cap_,neck,rows,neckat,handle,label_,key):
    loft(body,[rect(x,0,z,w,d,r,7) for x,z,w,d,r in rows]);x,z0,z1,r=neckat
    turn(neck,(x,0,z0),[(-6,r+2),(0,r),(z1-z0,r)],Z,36)
    for i in range(2):turn(neck,(x,0,z0+5+i*5),[(0,r),(1,r+1.2),(2.4,r+1.2),(3,r)],Z,36)
    turn(cap_,(x,0,z1-3),[(0,r+5),(1.4,r+6),(20,r+5.4),(23,r+3),(24,.1)],Z,48)
    for a in around(30):pin(cap_,V((x,0,z1-1))+polar(r+5.7,a),V((x,0,z1+15))+polar(r+5.3,a),1,6)
    limb(handle,[13,12.4,12,12,12.4,13][:len(handle)] if len(handle)<=6 else [12.4]*len(handle),body,18,1)
    label_();export(key,road=False)
@part
def jugs():
    def graduations(x):
        for s in (-1,1):
            for i in range(8):block('ivory',s*x,-6 if i%2 else 0,42+i*15,.8,10 if i%2 else 22,1.3,.1)
    rows=[(0,0,136,86,18),(0,3,150,100,22),(0,8,158,108,24),(0,30,160,110,24),(0,148,160,110,24),(0,160,158,108,26),(-3,176,146,98,30),(-10,192,118,80,30),(-22,204,84,60,26),(-34,211,58,50,24)]
    han=[(6,0,192),(8,0,232),(22,0,254),(46,0,254),(66,0,236),(69,0,190),(66,0,158)]
    for key,body,capm,word,sub,band,grade in (('m4oilJug130','epdm','oilGold130','OIL','10W-30','ember','oilGold130'),('m4coolantJug130','blue','ivory','COOLANT','50/50 PREMIX','teal807','ivory')):
        def lab():
            for s in (-1,1):
                y=s*55.4;block('ivory',0,y,91,127,1.6,118,.6);block('phosphate',0,s*56.2,80,121,1.2,72,.4);block(band,0,s*56.4,129,121,1.4,20,.4)
                letters(word,0,s*56.8,88,34 if word=='OIL' else 21,grade,s>0,1.2,106,.03);letters(sub,0,s*56.8,56,12,'ivory',s>0,1,100,.01);letters('SHADETREE',0,s*57.1,129,11,'ivory',s>0,1,100,.02)
            graduations(80.2)
        bottle(body,capm,'epdm' if body!='epdm' else 'phosphate',rows,(-52,208,243,18),han,lab,key)
    rows=[(0,0,146,74,16),(0,3,160,86,20),(0,8,168,94,22),(0,196,169,95,22),(0,210,166,92,26),(-4,226,150,82,30),(-14,240,116,66,28),(-30,250,76,54,25)]
    def lab():
        for s in (-1,1):
            block('ivory',0,s*47.4,120,124,1.4,136,.5);block('dark',0,s*48,166,118,1.2,38,.4);letters('ATF',0,s*48.5,166,24,'ivory',s>0,1.1,100,.03)
            letters('AUTOMATIC',0,s*48,132,11,'dark',s>0,.9,106,.01);letters('TRANSMISSION FLUID',0,s*48,116,8,'dark',s>0,.9,106,.01)
            for q,l in enumerate((96,104,88,100)):block('ash',(l-104)/2*(-s if s>0 else 1),s*48.1,96-q*9,l,.7,2,.1)
    bottle('red','dark','red',rows,(-45,250,266,16),[(2,0,236),(4,0,264),(20,0,276),(46,0,276),(66,0,262),(71,0,224),(68,0,204)],lab,'at060ATF')
