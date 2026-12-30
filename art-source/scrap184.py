"""Scrap pile base and light switches. ../render143/runtime/python.exe scrap184.py
Pile: a worn 4 x 8 ft class steel sheet on three timbers, painted corner marks.
Origin on the shop floor level, the ground outside is about 5 cm lower.
Switches: surface boxes on conduit, back on the wall at y -.05, front faces +Y."""
from pathlib import Path
from math import radians
import random
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
W,L=1.3,2.6
random.seed(184)
# timbers, a little uneven, ends show past the sheet
for i,y in enumerate((-1.08,0,1.08)):
    block('oak',.008*(i-1),y,-.0125,W+.07-.02*i,.135,.115,.007,.006*(i-1))
    for x in (-.5,.5): rod('zinc',(x,y,.0555),(x,y,.0625),.011,8)
block('scuff',0,0,.0525,W,L,.009,.002)
# tread plate: low raised bars, worn bright in the middle where things get dragged
def bars(mat,rows):
    vs=[];fs=[]
    for x,y,a in rows:
        c,q=cos(a),sin(a);n=len(vs)
        for u,v,z in ((-.019,0,.0570),(0,-.0055,.0570),(.019,0,.0570),(0,.0055,.0570),(0,0,.0586)): vs.append((x+u*c-v*q,y+u*q+v*c,z))
        fs+=[(n+k,n+(k+1)%4,n+4) for k in range(4)]
    me=bpy.data.meshes.new('p');me.from_pydata(vs,[],fs);me.update()
    o=bpy.data.objects.new('p',me);bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o;freeze(mat)
bright,dull=[],[]
P=.058
for i in range(int(W/P)):
    for k in range(int(L/P)):
        x,y=-W/2+P*(i+.75),-L/2+P*(k+.75)
        if abs(x)>W/2-.03 or abs(y)>L/2-.03 or (abs(x)>W/2-.21 and abs(y)>L/2-.07) or (abs(x)>W/2-.07 and abs(y)>L/2-.34):continue
        r=(x/.44)**2+(y/1.0)**2+random.uniform(-.45,.45)
        (bright if r<1 else dull).append((x,y,radians(45 if (i+k)%2 else -45)))
bars('satin111',bright);bars('patina',dull)
# rust creeping in from the edges
def rust(x,y,rx,ry,n=22):
    vs=[(x,y,.0572)]
    for k in range(n):
        a=2*pi*k/n;r=random.uniform(.45,1.1)
        vs.append((max(-W/2+.002,min(W/2-.002,x+rx*r*cos(a))),max(-L/2+.002,min(L/2-.002,y+ry*r*sin(a))),.0572))
    me=bpy.data.meshes.new('p');me.from_pydata(vs,[],[(0,1+k,1+(k+1)%n) for k in range(n)]);me.update()
    o=bpy.data.objects.new('p',me);bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o;freeze('rust160')
for x,y,rx,ry in ((-.64,-.45,.07,.30),(.64,.35,.06,.36),(.63,-.62,.05,.17),(-.63,.62,.06,.22),(.1,1.29,.24,.05),(-.12,-1.29,.27,.06)): rust(x,y,rx,ry)
for _ in range(26):
    x,y,a,n=random.uniform(-.4,.4),random.uniform(-.9,.9),random.uniform(-.35,.35),random.uniform(.08,.34)
    block('satin111',x,y,.0572,.0022,n,.0006,0,a)
# painted corners, chipped
for sx in (-1,1):
    for sy in (-1,1):
        cx,cy=sx*(W/2-.035),sy*(L/2-.035)
        block('paint2',cx-sx*.13,cy,.0574,.31,.05,.0014)
        block('paint2',cx,cy-sy*.165,.0574,.05,.28,.0014)
        for _ in range(4):
            block('scuff',cx-sx*random.uniform(0,.27),cy+random.uniform(-.022,.022),.0577,random.uniform(.008,.03),random.uniform(.006,.016),.0014,0,random.uniform(0,3))
            block('scuff',cx+random.uniform(-.022,.022),cy-sy*random.uniform(0,.29),.0577,random.uniform(.006,.016),random.uniform(.008,.03),.0014,0,random.uniform(0,3))
save('scrapPile184')

back=-.05
def text(s,x,z,size,y,mat):
    bpy.ops.object.text_add(location=(x,y,z),rotation=(pi/2,0,pi))
    t=bpy.context.object.data;t.body=s;t.align_x='CENTER';t.align_y='CENTER';t.size=size;t.extrude=.0003;t.resolution_u=3
    t.font=bpy.data.fonts.load('C:/Windows/Fonts/arialbd.ttf',check_existing=True)
    bpy.ops.object.convert(target='MESH');freeze(mat)
def strap(z):
    block('zinc',0,back+.0015,z,.062,.003,.016,.001)
    block('zinc',0,back+.0275,z,.027,.003,.016,.001)
    for s in (-1,1):
        block('zinc',s*.0125,back+.0145,z,.003,.026,.016,.001)
        rod('nickel',(s*.0235,back+.002,z),(s*.0235,back+.0055,z),.0045,8)
def box184(name,label,up,down,top=False):
    w,h,f=.108,.158,.012
    block('zinc',0,(back+f)/2,0,w,f-back,h,.007)
    block('steel807',0,f+.0015,0,w+.006,.004,h+.006,.002)
    fr=f+.0035
    for z in (-.067,.067):
        rod('nickel',(0,fr-.001,z),(0,fr+.0022,z),.0048,14)
        block('dark',0,fr+.0022,z,.0065,.0006,.0011)
    # label plate under the lever
    block('dark',0,fr+.0006,-.043,.098,.0016,.025,.0006)
    text(label,0,-.0432,.0195 if len(label)<8 else .0172,fr+.0016,'ivory')
    # toggle bushing and lettering
    block('dark',0,fr+.0007,.018,.030,.0018,.044,.001)
    rod('nickel',(0,fr,.018),(0,fr+.006,.018),.0105,6)
    rod('nickel',(0,fr+.006,.018),(0,fr+.0085,.018),.0078,20)
    text('ON',0,.0485,.0095,fr+.0002,'dark');text('OFF',0,-.013,.0095,fr+.0002,'dark')
    cy=back+.015
    for s,n in ((1,up),(-1,down)):
        if not n:continue
        rod('nickel',(0,cy,s*h/2),(0,cy,s*(h/2+.007)),.0165,8)
        rod('zinc',(0,cy,s*(h/2+.007)),(0,cy,s*(h/2+.020)),.0137,18)
        rod('zinc',(0,cy,s*(h/2+.01)),(0,cy,s*n),.0107,18)
    if top:
        # conduit body turning into the wall
        rod('zinc',(0,cy,up-.012),(0,cy,up+.006),.0145,18)
        block('alloy',0,back+.0185,up+.045,.036,.037,.085,.008)
        block('zinc',0,back+.0385,up+.045,.032,.003,.074,.001)
        for z in (.014,.076): rod('nickel',(0,back+.039,up+z),(0,back+.042,up+z),.0036,10)
        strap(up-.07)
    save(name)
box184('switchMain184','MAIN',.125,.125)
box184('switchOverhead184','OVERHEAD',.36,.125,True)
box184('switchBench184','BENCH',.125,0)
# bat lever, pivot at the origin, points out +Y
rod('chrome',(0,-.004,0),(0,.006,0),.0042,14)
bpy.ops.mesh.primitive_cone_add(vertices=18,radius1=.0036,radius2=.0056,depth=.026,location=(0,.018,0),rotation=(-pi/2,0,0))
freeze('chrome')
bpy.ops.mesh.primitive_uv_sphere_add(segments=18,ring_count=8,radius=.0057,location=(0,.031,0));freeze('chrome')
save('toggle184')
