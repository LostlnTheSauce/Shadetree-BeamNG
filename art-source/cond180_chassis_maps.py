"""Surfaces for the 1.8.0 chassis variants. Paint and metal keep their colour, rust stays a minor, brown note.
python cond180_chassis_maps.py   (needs PIL, run with the normal python)

c180<paint><state>  paint: rust (bare grey), iron, black, blue, ember; state: A light, B more rust, O oil film.
The five paints share roughness and normal maps. Metals and rubber have one map set each, tints are factors."""
import json
import numpy as np
import surface160 as s
N=s.N;noise=s.noise
def step(x,a,b):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return np.asarray(a,float)*(1-t[...,None])+np.asarray(b,float)*t[...,None]
one=np.ones((N,N,3))
big=noise(181,2,6);mid=noise(182,6,20);fine=noise(183,20,70);grit=noise(184,60,170)
b=big*.55+mid*.60+fine*.38+.10*grit
def runs(a,n=5):return a[:,(np.arange(N)*n)%N]*.75+a*.45
film=runs(noise(191,1,3),3)*.9+runs(noise(192,2,6),2)*.45+.06*fine
RUST=mix(mix(one*(.066,.041,.026),(.098,.056,.031),step(mid*.6+fine*.6,-.2,1.3)),(.036,.024,.017),step(-mid*.5+big*.5-fine*.3,.4,1.3))*(1+.08*grit)[...,None]
DIRT=np.array((.088,.077,.062));OIL=np.array((.014,.010,.006))
def cover(share,soft):e=np.quantile(b,1-share);return step(b,e-soft,e+soft)
PAINT=dict(rust=(.086,.092,.087),iron=(.146,.139,.132),black=(.040,.053,.060),blue=(.035,.170,.330),denim=(.115,.262,.366),ember=(.58,.068,.015))   # as the new material looks on screen
METAL=dict(rust=.38,iron=.25,black=.32,blue=.32,denim=.06,ember=.30)
kA,kB=cover(.12,.50),cover(.21,.60);dirt=step(big*.7-mid*.3+.1*grit,-.9,1.7);wetk=.40+.30*step(film,-1.9,1.6)
def painted(c,state,soft=1.):
    base=one*c*(1+.04*mid+.03*grit)[...,None]
    if state=='O':
        x=mix(base,RUST,kA*.7*soft);return mix(x*(1-.2*step(film,-2.2,-.8))[...,None],OIL+x*.30,wetk)
    k=kA if state=='A' else kB;halo=step(b,np.quantile(b,.60),np.quantile(b,.92))*(1-k)
    return mix(mix(mix(base,DIRT,dirt*.25),RUST,halo*.16),RUST,k*soft*(.72 if state=='A' else .78))
SHARED={'A':(.60+.30*kA+.08*dirt,.35*grit+.7*fine*kA+.5*kA,.03),'B':(.60+.30*kB+.08*dirt,.35*grit+.8*fine*kB+.6*kB,.035),'O':((.62+.25*kA)*(1-wetk)*.55+.22*wetk,.4*grit*(1-wetk)+.5*film*.3,.025)}
lines=noise(194,90,200)*.6+noise(195,24,90)*.4
MET={}   # colour, roughness, height, height scale, metal
fr=cover(.06,.18);MET['plate']=(mix(mix(one*(.40,.41,.40)*(1+.04*grit)[...,None],(.30,.30,.29),step(big+.4*mid,-.8,1.4)*.6),RUST,fr*.75),.50+.12*step(big,-1,1)+.3*fr,.25*grit+.5*fr,.025,.55)
pit=step(noise(196,40,110)+.35*mid,1.15,1.6);film2=step(big*.8+mid*.3,-1.1,1.6)
MET['alloy']=(mix(mix(one*(.43,.44,.43)*(1+.05*lines)[...,None],(.17,.155,.135),film2*.55),(.10,.095,.09),pit*.7),.50+.22*film2+.2*pit,.3*lines-1.4*pit,.03,.55)
var=step(big*.7+mid*.45,-.9,1.5)
MET['gear']=(mix(one*(.36,.365,.36)*(1+.10*lines)[...,None],(.095,.075,.052),var*.72),.30+.18*var+.06*lines,.5*lines,.03,.75)
MET['burnt']=(mix(one*(.105,.096,.086)*(1+.05*grit)[...,None],(.030,.022,.016),step(big*.7+mid*.4+.3*runs(mid),-1.1,1.1)*.85),.42-.14*var,.35*grit+.3*fine,.03,.30)
MET['score']=(mix(one*(.42,.43,.43)*(1+.14*lines)[...,None],(.20,.185,.165),step(mid*.6+big*.5,-.2,1.6)*.5),.36+.12*step(mid,-1,1),.8*lines,.03,.72)
MET['greased']=(mix(one*(.115,.082,.050),(.080,.052,.027),step(film,-1.9,1.6)),.42-.12*step(film,-1.9,1.6),.5*film,.04,.20)
line=step(.045-np.abs(noise(185,8,26)),0,.035)*step(big+.6*mid,-.4,.6);chalk=step(big*.6+mid*.4,-.9,1.3)
MET['crack']=(mix(mix(one*(.030,.031,.032)*(1+.08*grit)[...,None],(.042,.042,.042),chalk*.45),(.010,.010,.010),line*.8),.90-.04*chalk,.3*grit-1.8*line,.05,.0)
x=np.arange(N)*2*np.pi/N;cord=np.sin(x*40)[None]*np.ones((N,1));ply=np.sin(x*10)[:,None]*np.ones((1,N))
MET['cord']=(one*(.125,.104,.076)*(1+.34*cord+.10*ply+.06*grit)[...,None],.90+.03*grit,1.6*cord+.3*ply+.4*grit,.05,.0)
# material: map set, tint, metal factor (None: its own), roughness factor
MORE=dict(straw=('score',(1.,.945,.85),None,1.),heat=('score',(.76,.82,.92),None,1.),chrome=('alloy',(1.45,1.5,1.55),.75,.62),ply=('cord',(.50,.52,.56),None,1.))
SRGB=lambda x:np.where(x<.0031308,12.92*x,1.055*np.clip(x,1e-9,1)**(1/2.4)-.055)
def write(n,c=None,r=None,h=None,k=0):
    f=s.ART/f'srf160_c180{n}'
    if c is not None:s.dds(np.clip(SRGB(np.clip(c,0,1)),0,1),f.with_name(f.name+'.color.dds'))
    if r is not None:s.dds(np.clip(r,.04,1),f.with_name(f.name+'.data.dds'));s.dds(s.normal(h,k*2)*.5+.5,f.with_name(f.name+'.normal.dds'),True)
if __name__=='__main__':
    for f in s.ART.glob('srf160_c180*.dds'):f.unlink()
    m={}
    def material(n,colour,data,metal,tint=(1,1,1),rough=1.):
        w=s.WEB+'srf160_c180';key='stg_c180'+n
        m[key]=dict(name=key,mapTo=key,**{'class':'Material','version':1.5},Stages=[dict(baseColorFactor=[*tint,1],metallicFactor=metal,roughnessFactor=rough,baseColorMap=w+colour+'.color.png',roughnessMap=w+data+'.data.png',normalMap=w+data+'.normal.png'),{},{},{}])
    for st,(r,h,k) in SHARED.items():
        write(st,None,r,h,k)
        for pn,c in PAINT.items():write(pn+st,painted(c,st,.6 if pn=='denim' else 1.));material(pn+st,pn+st,st,METAL[pn])
    for n,(c,r,h,k,metal) in MET.items():
        write(n,c,r,h,k)
        if n!='alloy':material(n,n,n,metal)   # that one only serves the hubcap's chrome
    for n,(src,tint,metal,rough) in MORE.items():material(n,src,src,MET[src][4] if metal is None else metal,tint,rough)
    (s.ART/'cond180chassis.main.materials.json').write_text(json.dumps(m,indent=1),encoding='utf8',newline='\n');print(len(m),'materials',sum(f.stat().st_size for f in s.ART.glob('srf160_c180*.dds'))/1e6,'MB')
