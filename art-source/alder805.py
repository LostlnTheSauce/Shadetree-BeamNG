"""Original Alder shop props. One static mesh with existing shop materials."""
from pathlib import Path
exec(Path('project700.py').read_text().split('# wash station')[0])
from random import Random
rng=Random(353)
def paint(word,x,y,z,h,k,side=False):
 s=h/5
 for i,l in enumerate(word):
  for j,v in enumerate(glyph[l]):
   for n in range(3):
    if int(v)&(4>>n):
     a=s*(4*i+n-2*len(word)+1.5)
     if side:b(k,x,y+a,z+(2-j)*s,.003,s*1.02,s*1.02)
     else:b(k,x+a,y,z+(2-j)*s,s*1.02,.003,s*1.02)
# Letter, ruled pad, grease pencil, pages and a small pair of shop glasses
b('kraft',1.041,3.533,.932,.184,.26,.006)
b('ivory',1.047,3.526,.936,.175,.245,.002)
b('red',1.047,3.625,.938,.136,.007,.002)
for j in range(13):
 y=3.599-.012*j
 b('denim',1.046,y,.938,.145,.001,.001)
 if j not in [2,8]:
  for n in range(rng.randint(2,5)):
   b('dark',.989+n*.028,y+.004,.939,.014+rng.random()*.011,.002,.001)
pipe('red',[(.994,3.44,.943),(1.07,3.449,.943),(1.051,3.457,.943),(1.08,3.448,.943)],.0016,5)
pipe('paper',[(1.128,3.428,.942),(1.15,3.582,.942)],.005,8)
for j in range(12):
 b('ash',.638,3.662-.015*j,.944,.117-.04*(j%3==2),.002,.001)
for s in [-1,1]:
 for j in range(4):cyl('blue',.011,.944,.945,.805+s*.032,3.64-j*.041,16)
# Back bench shelf and sorted consumables
for x in (.54,1.6):
 b('dark',x,3.847,1.171,.03,.04,.49)
 pipe('chrome',[(x,3.84,1.20),(x,3.68,1.38)],.01,8)
b('walnut',1.07,3.773,1.398,1.15,.20,.041)
b('dark',1.07,3.666,1.396,1.16,.02,.048)
b('glow',1.07,3.697,1.373,.97,.02,.007)
for j in range(3):
 x=.7+j*.364
 b('ivory',x,3.65,1.396,.239,.007,.037)
 paint(['IGNITION','FILTERS','SEALS'][j],x,3.644,1.396,.024,'dark')
 for k in range(3):
  a=x+(k-1)*.102
  if j==0:
   cyl('nickel',.036,1.419,1.581,a,3.758,16)
   cyl(['red','dark','blue'][k],.037,1.434,1.577,a,3.758,16)
   cyl('ivory',.0375,1.48,1.525,a,3.758,16)
   cyl('rubber',.033,1.581,1.61,a,3.758,16)
  else:
   h=rng.choice([.115,.145,.181])
   box(['kraft','oxblood','blue'][(k+j)%3],a,3.764,1.42,.097,.159,h)
   box('ivory',a,3.682,1.44,.076,.006,.045)
   for i in range(4):b('dark',a,3.678,1.447+i*.009,.05-i*.004,.002,.003)
# Cast enamel mug and oily rag
def rag(x,y,z,col):
 def f(i,j):return x+i*.013+.003*sin(j),y+j*.013+.003*cos(i),z+.005*sin(i*1.5+j*.7)+.004*cos(i*.7-j*1.7)+.012
 for i in range(12):
  for j in range(7):
   m='oxblood' if j==1 else col
   tri(m,f(i,j),f(i+1,j),f(i+1,j+1));tri(m,f(i,j),f(i+1,j+1),f(i,j+1))
rag(.48,3.371,.931,'red')
lathe('blue',[(0,.929),(.042,.929),(.044,1.027),(.039,1.027),(.038,.944),(0,.944)],1.69,3.497,28)
cyl('oil',.039,1.009,1.011,1.69,3.497,28)
pipe('blue',[(1.723,3.497,1.015),(1.763,3.497,1.01),(1.764,3.497,.961),(1.724,3.497,.953)],.006,10)
# Two-colour period racing signs on the west wall
def poster(y,z,w,h,text1,text2,base,ink):
 x=-3.063
 b('dark',x,y,z,.046,w+.04,h+.04)
 b('ivory',x+.025,y,z,.012,w,h)
 b(base,x+.034,y,z,.01,w-.042,h-.043)
 paint(text1,x+.045,y,z+h*.32,min(.117,w/len(text1)),ink,True)
 paint(text2,x+.045,y,z-h*.326,min(.087,w/len(text2)),'ivory',True)
 for i in range(19):
  for j in range(2):
   a=w*.045
   b('ivory' if (i+j)%2 else 'rubber',x+.044,y+(i-9)*a,z+h*.14+j*a,.004,a,a)
 for i in [-1,1]:
  b('chrome',x+.044,y+i*w*.41,z+h*.445,.009,.014,.014)
 for i in range(4):
  b(ink,x+.042,y-w*.09+i*.012,z-h*.025+i*.021,.006,w*.29-.015*i,.022)
 b(ink,x+.042,y,z-h*.074,.008,w*.71,h*.084)
 for a in [-1,1]:
  for m,r,t in [('rubber',.051,.049),('ivory',.028,.055),('ash',.017,.06)]:
   def pt(j):return (x+t,y+a*w*.226+cos(j*pi/10)*r,z-h*.117+sin(j*pi/10)*r)
   for j in range(20):tri(m,(x+t,y+a*w*.226,z-h*.117),pt(j),pt(j+1))
glyph["W"]="55575"
poster(-1.73,1.624,.74,.88,'ALDER','DRAGWAY','oxblood','paper')
poster(-.79,1.625,.725,.88,'GAVRIL','353 V8','dark','ember')
# Wrapped cartons and spare stripped four-bore bank, on display over the bench
for j in range(2):
 x=-2.84;y=-2.22+j*.73;h=2.31
 b('dark',x,y,h,.5,.038,.036);b('dark',-3.045,y,h-.154,.049,.038,.32)
 pipe('alloy',[(-3.032,y,h-.28),(-2.628,y,h)],.012)
b('oak',-2.84,-1.86,2.35,.495,1.02,.046)
for j in range(2):
 box('kraft',-2.89,-2.19,2.373+j*.16,.29,.263,.158)
 b('faded',-2.89,-2.19,2.533+j*.16,.294,.048,.004)
 b('ivory',-2.742,-2.19,2.456+j*.16,.004,.15,.063)
 paint(['GAVRIL','RINGS'][j],-2.737,-2.19,2.456+j*.16,.024,'dark',True)
# Spare V8 casting
b('oil',-2.827,-1.696,2.39,.35,.525,.034)
b('scuff',-2.827,-1.696,2.446,.217,.482,.093)
for side in [-1,1]:
 start=len(verts)
 b('oxblood',0,0,.065,.127,.478,.13)
 b('nickel',0,0,.13,.127,.475,.006)
 for j in range(4):
  y=(j-1.5)*.114
  cyl('oil',.044,.133,.134,0,y,22)
  for i in [-1,1]:cyl('dark',.004,.133,.134,.052*i,y,8)
  pipe('brass',[(side*.06,y,.076),(side*.067,y,.076)],.017,14)
 a=side*pi*.22
 R=np.array([[cos(a),0,sin(a)],[0,1,0],[-sin(a),0,cos(a)]])
 verts[start:]=list(np.array(verts[start:])@R.T+[-2.827+side*.065,-1.696,2.469])
 normals[start:]=list(np.array(normals[start:])@R.T)
# Wear is local to the working area, out of the driving lane
for j in range(47):
 x,y=-1.93+rng.uniform(-.5,.5),.79+rng.uniform(-.62,.62)
 r=rng.uniform(.006,.037)
 if j<3:r*=4
 def pt(i):
  a=pi*i/7;rr=r*(1+.18*sin(7*a+.25*j)+.16*cos(5*a))
  return (x+rr*cos(a),y+.76*rr*sin(a),.009+j*.00002)
 for i in range(14):tri('scuff' if j%4 else 'oil',(x,y,pt(i)[2]),pt(i),pt(i+1))
for i in range(6):
 b('ivory',-2.464,-3.47,.195+i*.115,.006,.213,.042)
 paint(['PLIERS','METRIC','SAE','BITS','SOCKETS','DRIVERS'][i],-2.458,-3.47,.195+i*.115,.028,'dark',True)
save('alder805')

