"""353 long water pump and its weep deposits, modelled in Blender. Millimetres in, metres out.
    ../render143/runtime/python.exe pump150.py [--stand]
Run after cooling210.py and workshop140.py, which write older versions of these
two files. --stand skips the vehicle bake. Bounds and previews are separate.
Reference: Edelbrock 8811 satin long pump. Scroll housing, ribbed cast arms.
The belt plane, hub face, four bolts, both hose registers and the weep hole
stay on the existing datum. Local X is across, Y is forward, Z is up."""
from pathlib import Path
tools=Path('battery120.py').read_text()
exec(tools[:tools.index('new={')]+tools[tools.index("source=Path('models.py')"):tools.index('def post(')])
Z=(0,0,0)
LIMIT=11900
cast='satin111'
LO,HI=np.array([-178,-46,-139.]),np.array([162,48,80.])

# Distance field for the casting. Smooth unions give every joint a fillet.
def smin(a,b,k):
 h=np.maximum(k-abs(a-b),0)/k
 return np.minimum(a,b)-h*h*k/4
def smax(a,b,k):return -smin(-a,-b,k)
def cut(d,tool,k=.8):return smax(d,-tool,k)
def rod(p,a,b,r,s):
 a,b=np.array(a,float),np.array(b,float);d=b-a
 t=np.clip(((p-a)@d)/(d@d),0,1)
 return np.linalg.norm(p-a-t[...,None]*d,axis=-1)-r-(s-r)*t
def corner(u,v,e):
 u,v=u+e,v+e
 return np.minimum(np.maximum(u,v),0)+np.hypot(np.maximum(u,0),np.maximum(v,0))-e
def drum(p,x,z,y0,y1,r,e=1.4):
 return corner(np.hypot(p[...,0]-x,p[...,2]-z)-r,abs(p[...,1]-(y0+y1)/2)-(y1-y0)/2,e)
def rib(p,points,w,deep=18):
 """Raised web along (x,z,top) points."""
 d=np.full(p.shape[:-1],1e3)
 for a,b in zip(points,points[1:]):
  a,b=np.array(a,float),np.array(b,float);e=(b-a)[:2]
  q=p[...,[0,2]]-a[:2]
  t=np.clip((q@e)/(e@e),0,1)
  side=np.linalg.norm(q-t[...,None]*e,axis=-1)-w
  top=a[2]+(b[2]-a[2])*t
  d=np.minimum(d,corner(side,abs(p[...,1]-top+deep/2)-deep/2,1.1))
 return d
def casting(p):
 x,y,z=p[...,0],p[...,1],p[...,2]
 r=np.hypot(x,z)
 # Scroll grows round to the suction side. The inlet covers its tongue.
 turn=((np.arctan2(z,x)+2.6)%(2*pi))/(2*pi)
 R=46+9*turn
 d=corner(r-R,abs(y-3)-9,4)
 d=smin(d,np.hypot(r-R+11,y-7)-8-4.4*turn,5)
 d=smin(d,drum(p,0,0,4,29,26,3),7)
 d=smin(d,drum(p,0,0,20,36,20,1.5),3)
 for i in range(6):
  a=i*pi/3+pi/6
  d=smin(d,rib(p,[(17*cos(a),17*sin(a),31),(43*cos(a),43*sin(a),18)],2.2),3)
 for s in (-1,1):
  arm=np.full(r.shape,1e3)
  for h in (4,-20):
   for a,b,u,v in [((s*44,4,h*.7),(s*98,2,h),13,13),((s*98,2,h),(s*138,-17,-12),13,19)]:
    arm=smin(arm,rod(p,a,b,u,v),8)
  d=smin(d,arm,9)
  # Feed port and the two bolt columns are one end casting.
  end=drum(p,s*138,-12,-46,-14,24,1.5)
  for h in (20,-44):end=smin(end,drum(p,s*138,h,-46,10,15,1.5),8)
  d=smin(d,end,8)
  d=smin(d,rib(p,[(s*58,5,17.5),(s*92,10,20.5),(s*126,18,6.5)],2.5),4)
 d=smin(d,rib(p,[(58,-17,17.5),(92,-26,20.5),(126,-40,6.5)],2.5),4)
 d=smin(d,rib(p,[(60,-6,17),(90,-8,20),(130,-11,5)],2.2),4)
 # Suction pipe. A gusset ties it to the lower left bolt column.
 pipe=rod(p,(-40,5,-16),(-66,5,-37),14,14)
 for a,b,u,v in [((-66,5,-37),(-122,4,-84),14,17),((-122,4,-84),(-157,-4,-113),17,19),((-157,-4,-113),(-157,-2,-118),19,19)]:
  pipe=smin(pipe,rod(p,a,b,u,v),4)
 pipe=smin(pipe,drum(p,-157,-118,-8,13,20.3),3)
 d=smin(d,pipe,8)
 d=smin(d,rib(p,[(-122,-76,15),(-137,-58,5)],3),5)
 # Bypass branch runs outside the pulley, then turns back into a flat elbow.
 by=smin(rod(p,(94,2,0),(111,14,2),12,12),rod(p,(111,14,2),(112,35,3),12,11),5)
 by=smin(by,rib(p,[(112,3,48),(109,37,48)],11,5.4),4)
 by=smin(by,drum(p,109,37,42.6,48,16,1.2),2)
 d=smin(d,by,7)
 # Weep boss with a short apron where the coolant tracks down.
 d=smin(d,drum(p,-98,-18,0,19,11),4)
 d=smin(d,rib(p,[(-97.5,-22,16.2),(-98.5,-42,16.2)],8.5),4)
 # Flat back over the timing cover, relief behind the pulley, machined seats.
 t=np.clip(-z/169,0,1)
 cover=np.hypot(x,z+169*t)-101+40*t
 d=cut(d,np.maximum(cover,y+2.2),1.5)
 d=cut(d,np.maximum(np.maximum(r-82.5,19.6-y),60-r),1.5)
 d=cut(d,np.maximum(np.hypot(x+98,z+18)-10.8,19-y))
 d=cut(d,np.maximum(np.hypot(x+98,z+18)-5.2,8-y),.5)
 d=cut(d,np.maximum(np.hypot(x+157,z+118)-14.6,4.4-y),.5)
 for s in (-1,1):
  d=cut(d,np.maximum(np.hypot(x-s*138,z+12)-14.4,y+22),.5)
  for h in (20,-44):
   q=np.hypot(x-s*138,z-h)
   d=cut(d,np.maximum(q-13.6,9.8-y),.5)
   d=cut(d,q-5.6,.4)
 for i,v in enumerate((x,y,z)):d=np.maximum(d,np.maximum(LO[i]-v,v-HI[i]))
 return d
def slope(p,e=.25):
 g=np.stack([casting(p+np.eye(3)[i]*e)-casting(p-np.eye(3)[i]*e) for i in range(3)],-1)
 return g/np.maximum(np.linalg.norm(g,axis=-1,keepdims=True),1e-9)

def nets(lo,hi,h):
 """Surface nets. One vertex per crossed cell, pulled onto the surface."""
 ax=[np.arange(a,b+h,h) for a,b in zip(lo,hi)]
 F=np.stack([casting(np.stack(np.meshgrid([x],ax[1],ax[2],indexing='ij'),-1))[0] for x in ax[0]])
 n=np.array(F.shape)-1
 total=np.zeros((*n,3));count=np.zeros(n)
 for a in range(3):
  b,c=(a+1)%3,(a+2)%3
  for j in (0,1):
   for k in (0,1):
    s=[slice(None)]*3;s[b]=slice(j,j+n[b]);s[c]=slice(k,k+n[c])
    s[a]=slice(0,-1);u=F[tuple(s)]
    s[a]=slice(1,None);v=F[tuple(s)]
    hit=(u<0)!=(v<0)
    w=np.where(hit,u/np.where(hit,u-v,1),0)
    total[...,a]+=w;total[...,b]+=j*hit;total[...,c]+=k*hit;count+=hit
 live=count>0
 ids=np.full(n,-1);ids[live]=np.arange(live.sum())
 v=np.array(lo)+h*(np.argwhere(live)+total[live]/count[live][:,None])
 quads=[]
 for a in range(3):
  b,c=(a+1)%3,(a+2)%3
  s=[slice(None)]*3;s[a]=slice(0,-1);u=F[tuple(s)]<0
  s[a]=slice(1,None);w=F[tuple(s)]<0
  at=np.argwhere(u!=w)
  at=at[(at[:,b]>0)&(at[:,c]>0)&(at[:,b]<n[b])&(at[:,c]<n[c])]
  q=[]
  for j,k in [(1,1),(0,1),(0,0),(1,0)]:
   g=at.copy();g[:,b]-=j;g[:,c]-=k;q.append(ids[tuple(g.T)])
  q=np.stack(q,1);out_=u[tuple(at.T)]
  q[~out_]=q[~out_][:,::-1];quads.append(q)
 for _ in range(3):
  v-=slope(v)*np.clip(casting(v),-h/2,h/2)[:,None]
 return v,np.concatenate(quads)
def shell(budget):
 v,q=nets(LO-5,HI+5,1.6)
 assert (q>=0).all()
 mesh=bpy.data.meshes.new('pump150');mesh.from_pydata(v.tolist(),[],q.tolist())
 obj=bpy.data.objects.new('pump150',mesh);bpy.context.collection.objects.link(obj)
 mod=obj.modifiers.new('light','DECIMATE');mod.ratio=budget/(2*len(q))
 low=bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
 bm=bmesh.new();bm.from_mesh(low);bmesh.ops.triangulate(bm,faces=list(bm.faces))
 p=np.array([[l.vert.co[:] for l in f.loops] for f in bm.faces if f.calc_area()>1e-5]);bm.free()
 bpy.data.objects.remove(obj,do_unlink=True)
 # The shared DAE writer rounds positions to seven significant figures.
 # Reject any sliver the conversion would flatten at the inlet fillet.
 rounded=np.array([float(f'{x*.001:.7g}') for x in p.flat]).reshape(p.shape)
 a,b,c=rounded.transpose(1,0,2)
 p=p[np.linalg.norm(np.cross(b-a,c-a),axis=1)>1e-12]
 # Sample each normal just inside its own face so machined edges stay crisp.
 face=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);face/=np.linalg.norm(face,axis=1)[:,None]
 d=p.mean(1)[:,None]-p
 near=p+d*np.minimum(.5/np.maximum(np.linalg.norm(d,axis=-1,keepdims=True),1e-6),.6)
 n=slope(near);flat=np.repeat(face[:,None],3,1)
 n=np.where((n*flat).sum(-1,keepdims=True)<.4,flat,n)
 add(cast,p,n)

# Machined pieces. Every profile is a closed (radius, y) loop.
def turned(k,x,z,profile,n=24,angle=38):
 bm=bmesh.new()
 rings=[[bm.verts.new((x+r*cos(2*pi*i/n),y,z+r*sin(2*pi*i/n))) for i in range(n)] for r,y in profile]
 for j,a in enumerate(rings):
  if profile[j][0]==profile[j-1][0]==0:continue
  b=rings[j-1]
  for i in range(n):bm.faces.new((a[i-1],a[i],b[i],b[i-1]))
 bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=1e-4)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 take(bm,k,Z,angle)
def disc(k,x,z,r,y,n=20):turned(k,x,z,[(0,y-.5),(r,y-.5),(r,y),(0,y)],n)
def washer(k,x,z,r0,r1,y0,y1,n=18):turned(k,x,z,[(r0,y0),(r1,y0),(r1,y1),(r0,y1)],n)
def quad(k,p,n):
 p,n=np.array(p,float),np.array(n,float)
 n/=np.linalg.norm(n,axis=1)[:,None]
 for i in [(0,1,2),(0,2,3)]:
  a,b=p[list(i)],n[list(i)]
  if np.cross(a[1]-a[0],a[2]-a[0])@b.sum(0)<0:a,b=a[::-1],b[::-1]
  add(k,[a],[b])

def pulley():
 # Rolled steel shell, open at the back. Belt runs from Y 34.8 to 45.3.
 turned('steel807',0,0,[(62,22),(63,21),(78,21),(80,22.6),(80,29),(79,31.6),(66.5,34),(65,35),
  (65,45),(66.5,46),(79,48.4),(80,50),(80,54),(78,56),(61,56),(59,53),(57.5,49),(57.5,44),(60,43),(62,40)],56)
 turned('phosphate',0,0,[(59.5,54),(61,56.4),(60,57),(58,56)],40)
 # Four lightening holes, drilled right through the web and chamfered.
 R0,R1,C=27,58.5,43
 def edge(t):
  a,b=0,90
  for _ in range(36):
   m=(a+b)/2;u,v=C+m*cos(t),m*sin(t)
   if R0<np.hypot(u,v)<R1 and abs(np.arctan2(v,u))<=pi/4:a=m
   else:b=m
  return a
 far,close=[np.arctan2(R*sin(pi/4),R*cos(pi/4)-C) for R in (R1,R0)]
 half=[*np.linspace(0,far,9),*np.linspace(far,close,4)[1:],*np.linspace(close,pi,4)[1:]]
 dirs=half+[-t for t in half[-2:0:-1]]
 for j in range(4):
  a=(j+.5)*pi/2
  def at(t,r,y):
   u,v=C+r*cos(t),r*sin(t)
   return (u*cos(a)-v*sin(a),y,u*sin(a)+v*cos(a))
  def wall(t,y):return (-cos(t+a),y,-sin(t+a))
  for t,u in zip(dirs,dirs[1:]+dirs[:1]):
   for y,r,s in [(49,9.2,1),(44,8.5,-1)]:
    quad('steel807',[at(t,r,y),at(u,r,y),at(u,edge(u),y),at(t,edge(t),y)],[(0,s,0)]*4)
   for r,y,q,h,s in [(9.2,49,8.5,48.3,1),(8.5,48.3,8.5,44,0)]:
    quad('zinc',[at(t,r,y),at(u,r,y),at(u,q,h),at(t,q,h)],[wall(t,s),wall(u,s),wall(u,s),wall(t,s)])
 # Forged hub, bored for the bearing shaft, with four hex bolts.
 turned('alloy',0,0,[(8.4,37.5),(22,37.5),(24,40),(29,43),(29,49),(26,55),(25,57),(9.2,57),(8.4,56.2)],28)
 turned('zinc',0,0,[(0,35),(7.2,35),(7.2,57.2),(6.3,58),(2.2,58),(0,56.2)],18)
 for i in range(4):
  x,z=16*cos(i*pi/2),16*sin(i*pi/2)
  turned('phosphate',x,z,[(0,56.6),(5.4,56.6),(5.4,58),(0,58)],14)
  turned('zinc',x,z,[(0,57.8),(4.8,57.8),(4.8,61.2),(4,62),(0,62)],6)

def fittings():
 for x in (-138,138):
  for z in (20,-44):washer('steel807',x,z,5.4,13,9.4,10.8,16)
  washer('agedIron',x,-12,14.8,21.5,-47.5,-45.5,24)
  disc('dark',x,-12,14.8,-22,18)
 # Lower hose spigot. Rolled bead, open mouth.
 turned('zinc',-157,-118,[(14,4.6),(17,4.6),(17,12),(21,12),(21,15.4),(20.4,16),(17,16),(17,43),
  (18.45,44),(18.45,46.4),(17,48),(14.4,48),(14,47.4)],28)
 disc('dark',-157,-118,14.7,5.2)
 turned('zinc',109,37,[(8,16),(10.6,16),(11,16.5),(11,18),(12,18.7),(12,21.3),(11,22),(11,43.2),(8,43.2)],24)
 disc('dark',109,37,8.4,41.5,18)
 # Weep hole bushing around an open bore.
 washer('steel807',-98,-18,4.6,5.6,18.4,19.5,20)
 disc('dark',-98,-18,5.3,8.8,16)
 # Rear cover sits flush, just ahead of the timing cover.
 turned('steel807',0,0,[(0,-3.4),(45,-3.4),(46,-2.8),(46,-1.6),(0,-1.6)],36)
 for i in range(8):
  a=(i+.5)*pi/4
  turned('zinc',41*cos(a),41*sin(a),[(0,-3.8),(2.6,-3.8),(3.2,-3.3),(0,-3.3)],8)

def total():return sum(len(p) for _,p,_ in soup)
def pump():
 pulley();fittings()
 shell(LIMIT-total())
 p=np.concatenate([q for _,q,_ in soup]).reshape(-1,3)
 n=np.concatenate([q for _,_,q in soup]).reshape(-1,3)
 lo,hi=p.min(0),p.max(0)
 print('pump bounds',lo.round(1),hi.round(1),'triangles',total())
 assert total()<=12000,total()
 assert np.isfinite(n).all() and (abs(np.linalg.norm(n,axis=1)-1)<.01).all()
 assert (lo>=[-178.6,-48,-139.6]).all() and (hi<=[162.6,62.3,80.6]).all()
 emit('waterPump')

def vent():
 """Crust round the lip and a track down the apron, laid on the real casting."""
 step=.73
 xs,zs=np.arange(-109,-87,step),np.arange(-47,-7,step)
 ys=np.arange(25,-4,-.25)
 X,D=np.meshgrid(xs,zs,indexing='ij')
 grid=np.stack([np.broadcast_to(X[...,None],(*X.shape,len(ys))),np.broadcast_to(ys,(*X.shape,len(ys))),np.broadcast_to(D[...,None],(*X.shape,len(ys)))],-1)
 inside=casting(grid)<0
 Y=np.where(inside.any(-1),ys[inside.argmax(-1)],-99.)
 for _ in range(3):Y-=np.where(Y>-90,np.clip(casting(np.stack([X,Y,D],-1)),-.3,.3),0)
 lip=np.hypot(X+98,D+18)
 t=np.clip((-23-D)/19,0,1)
 mid=-98-t+1.3*np.sin(t*5)*t
 def grain(s,seed):return np.array([[noise.noise(V((x*s,z*s,seed))) for z in zs] for x in xs])
 g,fine=grain(.33,1.5),grain(.9,7.5)
 track=1-abs(X-mid)/(3.4+2.4*np.sin(t*pi)+1.2*t)+.5*g
 track=np.where((D<-22)&(D>-43.5+2*g),track,-1)
 crust=1-abs(lip-6.6)/(1.7+1.5*np.clip((-15-D)/9,0,1))+.6*g
 m=np.maximum(track,crust)
 H=np.where(m>0,.3+.85*np.clip(m,0,1)**.7*(.75+.6*fine),-.35)
 wet=(abs(X-mid)<1.35+.4*g)&(D<-23.4)&(D>-43)
 H=np.where(wet,np.maximum(H,.55)+.25*(1-abs(X-mid)/1.8),H)
 P=np.stack([X,Y+H,D],-1)
 # Cut material boundaries inside the grid triangles. Interpolate shared
 # normals and positions at the contour so the close-up shows a rounded
 # liquid trail and a broken chalky rim without square color steps.
 N=np.cross(np.gradient(P,axis=1),np.gradient(P,axis=0))
 N/=np.maximum(np.linalg.norm(N,axis=-1,keepdims=True),1e-9)
 N=np.where(N[...,1:2]<0,-N,N)
 liquid=np.minimum.reduce([1.35+.4*g-abs(X-mid),-23.4-D,D+43])
 skin=np.minimum(m,lip-5.75)
 salt=m+.8*fine-.52
 data=np.concatenate([P,N,skin[...,None],liquid[...,None],salt[...,None]],axis=2)
 def split(poly,field):
  pos,neg=[],[]
  for a,b in zip(poly[-1:]+poly[:-1],poly):
   if (a[field]>0)!=(b[field]>0):
    t=a[field]/(a[field]-b[field])
    c=a+(b-a)*t
    pos.append(c);neg.append(c)
   (pos if b[field]>0 else neg).append(b)
  return pos,neg
 bms=set()
 def patch(k,poly):
  for i in range(1,len(poly)-1):
   points=np.array([poly[0],poly[i],poly[i+1]])
   v,n=points[:,:3],points[:,3:6]
   if np.linalg.norm(np.cross(v[1]-v[0],v[2]-v[0]))<1e-4:continue
   n/=np.linalg.norm(n,axis=1)[:,None]
   add(k,[v],[n]);bms.add(k)
 for i in range(len(xs)-1):
  for j in range(len(zs)-1):
   c=[(i,j),(i,j+1),(i+1,j+1),(i+1,j)]
   if max(skin[q] for q in c)<=0:continue
   h=[Y[q] for q in c]
   if min(h)<-90 or max(h)-min(h)>3.2:continue
   for ix in ((0,1,2),(0,2,3)):
    deposit,_=split([data[c[q]] for q in ix],6)
    stream,crust=split(deposit,7)
    chalk,stain=split(crust,8)
    patch('coolant057',stream)
    patch('ivory',chalk)
    patch('patina',stain)
 # The falling drop starts at this bead.
 bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=1.7)
 bm.transform(Matrix.Diagonal((1,.8,1.25,1)));take(bm,'coolant057',(-99,17,-42),70)
 p=np.concatenate([q for _,q,_ in soup]).reshape(-1,3)
 print('vent bounds',p.min(0).round(1),p.max(0).round(1),'triangles',total())
 assert {'patina','ivory','coolant057'}<=set(bms) and 300<total()<4000
 emit('cool550Vent')

def bake():
 """Mounted pump and its four bolts only. Same frame as cooling210.py."""
 text=Path('native1100.py').read_text()
 code=text[:text.index("for name in ('iron'")]
 run="""source=chr(10).join(line for line in source.splitlines() if not line.startswith("(out/'sg4.main.materials.json')"))
keep="if name.lower().endswith(('filter'"
assert keep in source
# Weld on position and normal, or the pulley loses its machined edges.
source=source.replace(keep,"if name=='waterPump' or name.lower().endswith(('filter'")
exec(source,ns)"""
 assert code.count('exec(source,ns)')==1
 env={'__name__':'bake'}
 exec(code.replace('exec(source,ns)',run),env)
 env['add']('waterPump','waterPump',0,.36,-.21)
 lua=Path('mod/lua/ge/extensions/shadetree/front1100.lua').read_text()
 points=lua.split('pump={stem=')[1].split('points={{')[1].split('}}')[0].split('},{')
 assert len(points)==4
 for point in points:env['add']('waterPump','hex105',*map(float,point.split(',')))
 env['ns']['emit']()

if __name__=='__main__':
 pump()
 vent()
 if '--stand' not in sys.argv:bake()
