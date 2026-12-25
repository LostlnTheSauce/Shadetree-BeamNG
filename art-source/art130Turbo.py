"""Original single-turbo conversion, millimetres relative to throttle base."""
from pathlib import Path
import math
exec(Path('art120.py').read_text().split("cast('steel807',-57")[0])
mounts={}
def emitTurbo(key,x,y,z):
 mounts[key]=[x*.001,y*.001,z*.001]
 verts[:]=(np.array(verts)-np.array(mounts[key])).tolist()
 save(key)
def flange(x,y,z,dy,dx):
 cast('steel807',x,y,z-10,dx*2+22,dy,10)
 for side in [-1,1]:
  C('zinc',11,z-1,z+1,x+dx*side,y)
  C('phosphate',5,z,z+1.4,x+dx*side,y)
# Cross-under collector and high-mount flange with spring-loaded bypass.
for i,s in enumerate([-1,1],1):
 # Each end begins on the exhaust flange and terminates on the same forward collector.
 for j,(x,y,z) in enumerate([(305,-379,-407),(348,-312,-417),(376,-509,-502)],1):
  T('agedIron',27,[(x*s,y,z),(x*s,y-64,z),(s*258,y-64,z),(s*258,-164,-407)],16,3)
  pin('steel807',35,(x*s,y,z),(x*s,y-11,z),20)
  emitTurbo(f'turboElbow{i}x{j}',0,0,0)
for s in [-1,1]:
 T('agedIron',27,[(s*258,-164,-407),(s*258,146,-407),(s*258,406,-519),(0,406,-519)],14,3)
 pin('steel807',32,(s*258,-170,-407),(s*258,-142,-407),16)
T('agedIron',34,[(-258,122,-407),(-260,185,-407),(-355,185,-373),(-355,185,-92)],16,3)
T('agedIron',21,[(-355,185,-197),(-441,168,-172),(-445,180,-118)],14,2)
for r,a,b,k in [(29,-135,-111,'steel807'),(36,-111,-102,'zinc'),(33,-102,-84,'oxide'),(24,-84,-76,'oxide'),(8,-76,-66,'plated')]:C(k,r,a,b,-445,180,24)
flange(-355,113,-90,39,56)
cast('steel807',-355,185,-103,155,82,13)
cast('agedIron',-355,153,-102,73,84,12)
emitTurbo('turboHot130',-355,185,-90)
def radialY(a,b,c,func):
 first=len(verts);func()
 for arr,off in [(verts,np.array([a,b,c])*.001),(normals,np.zeros(3))]:
  arr[first:]=(np.array(arr[first:])@np.array([[1,0,0],[0,0,-1],[0,1,0]])+off).tolist()
def volute(mat,x,y,z,r,h):
 path=[]
 for i in range(33):
  t=2*pi*i/32
  path.append((x+r*math.cos(t),y,z+r*math.sin(t)))
 T(mat,h,path,13)
for mm in [62,76,88]:
 x=-355;z=1;r=mm/2
 flange(x,185,-78,81,65)
 cast('agedIron',x,185,-85,70,51,50)
 pin('phosphate',40,(x,185,z),(x,274,z),28)
 volute('agedIron',x,185,z,57,26)
 pin('agedIron',61,(x,154,z),(x,206,z),32)
 pin('zinc',48,(x,208,z),(x,216,z),30)
 pin('steel807',47,(x,249,z),(x,262,z),30)
 volute('steel807',x,284,z,34+r*.75,25)
 pin('steel807',36+r*.63,(x,262,z),(x,307,z),36)
 radialY(x,307,z,lambda:L('nickel',0,0,[(r,0),(r+2,20),(r+8,34),(r+14,33),(r+14,28),(r+8,26),(r+8,16),(r+20,0)],40))
 pin('phosphate',r+1,(x,308,z),(x,310,z),32)
 for i,t in enumerate(around(14)):
  def blade(a,n,h):return np.array([x+n*cos(a),h,z+n*sin(a)])*.001
  pts=[blade(t,7,331),blade(t+.33,8,312),blade(t+.83,r-1,312),blade(t+.4,r-4,316)]
  for j in [1,2]:
   tri('nickel',pts[0],pts[j],pts[j+1]);tri('nickel',pts[0],pts[j+1],pts[j])
 pin('plated',8,(x,308,z),(x,333,z),6)
 for t in around(8):
  pin('phosphate',4,(x+(r+13)*cos(t),306,z+(r+13)*sin(t)),(x+(r+13)*cos(t),312,z+(r+13)*sin(t)),6)
 T('steel807',29,[(x,284,69),(-300,284,75),(-265,270,84)],20,1)
 cast('phosphate',-355,245,38,56,21,6)
 for i in range(3):cast('plated',-372+13*i,245,44,6,12,2)
 emitTurbo('turbo'+str(mm)+'130',x,239,z)
T('epdm',6,[(-355,232,35),(-355,232,57),(-284,234,22),(-239,247,-88),(-176,241,-205)],9,2)
T('phosphate',11,[(-355,235,-32),(-361,256,-176),(-230,257,-423),(-138,208,-516)],12,2)
for h in [44,-47]:C('plated',12,h-9,h+9,-355,232,6)
emitTurbo('turboDrain130',-284,234,22)
T('steel807',39,[(-355,153,1),(-355,88,1),(-355,59,-41),(-405,25,-263),(-455,-53,-377),(-468,-342,-431)],20,2)
for y in [142,152]:pin('zinc',44,(-355,y,1),(-355,y+5,1),24)
emitTurbo('turboDump130',-355,59,-41)
# Charge elbow and finned cooler cover. The small central bore clears the lid stud.
C('phosphate',76,119,131,n=28)
cast('steel807',0,0,128,194,161,60,17)
for i in range(-5,6):cast('nickel',i*15,0,187,7,137,6,2)
cast('oxide',0,0,192,131,29,5)
C('plated',8,195,208,n=6)
for x in [-84,84]:
 for y in [-64,64]:hexhead(x,y,188,5)
T('steel807',31,[(-265,270,84),(-214,248,102),(-153,178,114),(-87,70,154),(-62,52,151)],18,2)
for a,b in [((-282,277,80),(-236,258,95)),((-116,119,136),(-94,84,148))]:
 pin('epdm',35,a,b,20)
 for k in [.15,.85]:
  q=np.array(a);u=np.array(b)-q
  pin('nickel',36,q+(k-.055)*u,q+(k+.055)*u,20)
emitTurbo('turboCool130',0,0,120)
for r,a,b,k in [(20,132,151,'phosphate'),(30,151,158,'zinc'),(26,158,178,'oxide'),(17,178,185,'oxide'),(7,185,192,'plated')]:
 C(k,r,a,b,-153,178,22)
pin('phosphate',14,(-155,178,145),(-197,178,145),18)
emitTurbo('turboValve130',-153,178,149)
cast('epdm',-416,7,29,68,72,36,5)
cast('steel807',-416,7,64,59,61,4)
cast('teal807',-416,20,68,48,22,2)
for i in [-1,1]:C('oxide',7,68,73,-416+i*12,-7)
T('epdm',4,[(-416,36,52),(-460,60,32),(-467,173,-37),(-445,180,-66)],9,2)
emitTurbo('turboDial130',-416,7,58)
Path('mounts130Turbo.json').write_text(json.dumps(mounts,indent=2))

