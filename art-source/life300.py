"""0.3 workshop accents, in metres. Build only these props and original sound effects."""
from pathlib import Path
import math, random, struct, wave
source=Path(__file__).with_name('models.py').read_text()
exec(source.split("(out/'main.materials.json')")[0]+source[source.index('verts=[]'):source.index("box('alloy',0,0,0,.205")])

def face(x,y,z,fn,*args):
    # Convert z-axis lathed parts into rear-wall mounts.
    i=len(verts)
    fn(*args)
    for j in range(i,len(verts)):
        a,b,c=verts[j]
        verts[j]=(a+x,y-c,b+z)
        a,b,c=normals[j]
        normals[j]=(a,-c,b)

def needle(k,a,r,w,h,x,y,z):
    i=len(verts)
    box(k,0,0,r,w,.005,h)
    for stream,origin in ((verts,(x,y,z)),(normals,(0,0,0))):
        for j in range(i,len(stream)):
            u,v,w=stream[j]
            stream[j]=(u*cos(a)+w*sin(a)+origin[0],v+origin[1],w*cos(a)-u*sin(a)+origin[2])

# Cream enamel station clock with rolled lip and red sweep.
face(0,0,0,cyl,'rubber',.324,-.103,-.027)
face(0,0,0,cyl,'ivory',.314,-.033,-.019)
face(0,0,0,ring,'red',.299,.327,-.054,.012)
face(0,0,0,ring,'nickel',.292,.300,-.029,.009)
for i in range(60):
    major=i%5==0
    needle('oxblood' if i%15==0 else 'dark',i*pi/30,.253 if major else .271,.017 if major else .005,.058 if major else .021,0,-.014,0)
face(0,0,0,cyl,'chrome',.023,.012,.022,0,0,20)
face(0,0,0,cyl,'red',.015,.022,.026,0,0,20)
save('shopClock')
for name,length,width,y,k in [('Hour',.161,.028,-.008,'dark'),('Minute',.24,.019,0,'dark'),('Second',.28,.006,.008,'red')]:
    box(k,0,-y,(length-.057)*.5,width,.005,length+.057)
    if k=='red':face(0,-y,-.05,cyl,k,.014,0,.003,0,0,16)
    save('shop'+name)

# Hand-painted tin sign with a rising sun and twin checkers.
start=len(verts)
x,y,z=.138,4.435,1.813
box('dark',x,y,z,1.89,.064,.70)
box('ivory',x,y-.037,z,1.854,.012,.666)
box('denim',x,y-.045,z,1.824,.008,.632)
for side in [-1,1]:
    for h in [-1,1]:
        face(x+side*.9,y-.05,z+h*.302,cyl,'chrome',.009,0,.006,0,0,8)
    for i in range(8):
        for j in range(4):
            if (i+j)%2==0:box('ivory',x+side*(.443+i*.057),y-.054,z+(.5*j-.75)*.114,.057,.005,.057)
    for j,k in enumerate(['red','ember','paper']):
        box(k,x+side*.66,y-.054,z-.161-j*.04,.489,.006,.04)
face(x,y-.055,z,cyl,'dark',.305,0,.008)
face(x,y-.066,z,ring,'paper',.268,.284,0,.007)
for i in range(7):
    for j,bits in enumerate([[17,17,17,17,17,10,4],[14,17,17,14,17,17,14]]):
        for col in range(5):
            if bits[i]&(16>>col):box("ivory" if j==0 else "paper",x+(col-5+j*6)*.035,y-.072,z+(3-i)*.042,.035,.009,.042)

for i in range(start,len(verts)):
    a,b,c=verts[i]
    verts[i]=(x+.78*(a-x),b,z+.78*(c-z))
    a,b,c=normals[i]
    v=np.array([a,b*.78,c])
    normals[i]=v/np.linalg.norm(v)
for u in (-.4,.66):box('dark',u,4.506,z,.055,.143,.45)
box('dark',.178,4.461,2.665,.139,.176,.159)

# AM/FM portable on the upper shelf. Perforated grille, amber dial and aerial.
x,y,z=-1.315,4.112,1.890
for s in (-1,1):
    box('rubber',x+s*.163,y,z+.009,.039,.112,.018)
    box('chrome',x+s*.18,y,z+.255,.011,.02,.097)
box('rubber',x,y,z+.303,.373,.022,.022)
box('walnut',x,y,z+.126,.461,.159,.222)
box('alloy',x,y-.081,z+.126,.448,.011,.210)
box('dark',x,y-.089,z+.126,.433,.009,.197)
for i in range(16):
    box('nickel',x-.095,y-.096,z+.044+i*.011,.209,.006,.004)
box('brass',x+.11,y-.096,z+.179,.166,.006,.044)
for i in range(18):
    box('ivory',x+.034+i*.009,y-.101,z+.186,.003,.004,.017 if i%3==0 else .010)
box('red',x+.076,y-.105,z+.179,.005,.004,.042)
for u in [.064,.154]:
    face(x+u,y-.093,z+.091,cyl,'nickel',.036,0,.022,0,0,20)
    face(x+u,y-.093,z+.091,cyl,'dark',.030,.022,.029,0,0,20)
    box('ivory',x+u,y-.124,z+.112,.003,.004,.014)
needle('chrome',-.61,.222,.005,.444,x-.212,y,z+.23)

# A row of service binders and a fluted grease tin.
for i,col in enumerate(['oxblood','blue','blue','red','denim','dark']):
    x=-2.405+i*.049
    box(col,x,4.176,1.46,.048,.30,.30)
    box('faded',x,4.024,1.513,.037,.006,.093)
    for h in [1.53,1.51,1.504]:box('dark',x,4.02,h,.026,.003,.003)
    face(x,4.024,1.356,cyl,'chrome',.010,0,.009,0,0,12)
    face(x,4.024,1.356,cyl,'dark',.008,.009,.011,0,0,12)
cyl('denim',.084,1.89,2.005,-.984,4.241,24)
for h,col in [(1.88,'chrome'),(1.91,'paper'),(1.98,'paper'),(2.005,'chrome')]:
    cyl(col,.087,h,h+.01,-.984,4.241,24)
save('workshopLife')

# Short phase-coherent exhaust events, an intake chirp, and hot vapor.
def sound(name,duration,events):
    rnd=random.Random(name)
    rate=44100
    pcm=[0.] * int(duration*rate)
    for delay,level,freq,tau,attack,air in events:
        slow=fast=0.
        for i in range(round(delay*rate),len(pcm)):
            t=i/rate-delay
            hiss=rnd.uniform(-1,1)
            fast+=(hiss-fast)*(.22 if freq<500 else .93)
            slow+=(hiss-slow)*(.014 if freq<500 else .25)
            phase=math.tau*freq*(.65*t+.011*(1-math.exp(-t/.016)))
            env=level*min(1,max(0,t)/attack)*math.exp(-t/tau)*min(1,(len(pcm)-i)/420)
            pcm[i]+=env*((1-air)*(math.sin(phase)+.45*math.sin(2.1*phase))+air*(fast-slow))
    gain=23500/max(map(abs,pcm))
    with wave.open(str(out/('stg_'+name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE',''))
        f.writeframes(struct.pack('<%dh'%len(pcm),*(round(x*gain) for x in pcm)))

sound('burble',.40,[(0,1,126,.038,.001,.75),(.093,.41,91,.055,.003,.51),(.171,.53,108,.03,.001,.77)])
sound('spit',.23,[(0,.71,480,.019,.0006,.59),(.02,.74,1020,.044,.01,.93)])
sound('vent',.77,[(0,1,1510,.31,.063,.995),(.183,.48,3200,.17,.092,.987)])
sound('skip',.28,[(0,.85,81,.048,.003,.75),(.041,.54,185,.017,.001,.6)])
