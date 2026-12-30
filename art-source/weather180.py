"""Weathering for the 1.8.0 condition variants. Soft rust, grime, oil, coolant, soot, heat and scoring.

  python weather180.py        (normal python, needs PIL) writes the maps, then one material for
                              every weathered name found in a DAE. Run it after baking meshes.

A weathered name is <base>_<look><strength>, e.g. zinc_rust1, dark_oil2. The base keeps its own
colour and metal in the first layer. The look lies over it as a second layer with a soft mask, the
way BeamNG layers its own skins. All bases share one set of maps per look, light and heavy differ
only in the mask, and light lies inside heavy, so two neighbouring regions meet without a line.

Weather is kept back: the metal or paint stays in sight and the shape tells the damage. Rust covers
about 12 percent of a surface (light) or 25 (heavy), dark and dull. A crash can break a nearly new
part, so level 4 is never rustier than level 3. Aluminum, chrome and brass get dull dirt, not rust.

ONE LOOK PER SURFACE. A border between two materials runs along triangle edges, and on smooth metal
the game shows it as flat dark polygons, because the gloss changes there. So give a surface one look.
Light and heavy of the same look may meet, both fade to almost nothing between their patches and
light lies inside heavy. Different looks may only meet at a real edge, a crease or another shell.
The exception is score at a dent, kept to the torn or crushed metal.

Looks:  rust   freckles           / patches, a quarter of it
        grime  thin oily dust     / caked dirt
        oil    wet film and runs  / soaked
        cool   mineral tide marks / scale, green and rust
        burnt  soot haze          / carbon with metal showing through
        blued  faint straw        / straw, brown and blue-grey
        score  fine bright lines  / rubbed to bare metal
        dry    chalky rubber      / chalky and crazed

In a bake script (Blender python is fine):
  import weather180 as w
  parts=w.weather(parts,{'zinc':'rust1','dark':'grime2'})      parts: [(material,P,N),...]
  parts=w.weather(parts,'rust2',where=lambda c:c[:,2]<-.05)    all materials, by triangle centre
  data=w.coords(name,data)     last step, on the finished DAE bytes: object space coordinates
coords() runs surface160.finish and gives weathered triangles a larger tile, so nothing repeats
within a hand's width. The packager then leaves the file alone."""
import json,re
import numpy as np
import surface160 as s
N=s.N
LOOKS='rust grime oil cool burnt blued score dry'.split()
NAME=re.compile(r'^(.*)_('+'|'.join(LOOKS)+r')([12])$')
# Under dirt these look the same. One name each keeps the material list short.
SAME=dict(nickel='zinc',plated='zinc',satin111='zinc',dichromate='zinc',aluminium111='alloy',epdm='rubber',boot100='rubber',slate='rubber',ash='ash',iron111='agedIron')
NORUST='nickel satin111 aluminium111 alloy chrome brass'.split()
def name(m,look):
    """Weathered name of a material. m may carry a look already."""
    k=NAME.match(m);m=k.group(1) if k else m
    if look[:4]=='rust' and (m in NORUST or m.startswith('copper')):look='grime'+look[4:]
    return SAME.get(m,m)+'_'+look
def weather(parts,look,where=None):
    """parts: (material,P,N) triangle lists. look: one look for all, or {material:look}.
    where(centres)->mask limits it, cut along triangle edges."""
    out=[]
    for m,P,Q in parts:
        l=look if isinstance(look,str) else look.get(m)
        if not l or not len(P):out.append((m,P,Q));continue
        k=np.ones(len(P),bool) if where is None else np.asarray(where(P.mean(1)),bool)
        if (~k).any():out.append((m,P[~k],Q[~k]))
        if k.any():out.append((name(m,l),P[k],Q[k]))
    return out
# --- coordinates --------------------------------------------------------------
def tile(size):return .055 if size<.05 else .11 if size<.16 else .17 if size<.32 else .29 if size<2 else .6
MAT=re.compile(rb'<triangles[^>]*material="(?:stg|sg4)_([^"]+)"')
def coords(file,data):
    """DAE bytes with surface160 coordinates, weathered groups on the larger tile."""
    data=s.finish(file,data);n=[0]
    def mesh(m):
        t=m.group(0);groups=[g for g in s.TRI.finditer(t) if NAME.match(MAT.match(g.group(1)).group(1).decode())]
        if not groups or b'TEXCOORD' not in t:return t
        arr={a:np.array(b.split(),float) for a,b in re.findall(rb'<float_array id="([^"]+)"[^>]*>([^<]*)<',t)};src=dict(re.findall(rb'<source id="([^"]+)">\s*<float_array id="([^"]+)"',t))
        v=arr[src[re.search(rb'<vertices[^>]*>\s*<input semantic="POSITION" source="#([^"]+)"',t).group(1)]].reshape(-1,3)
        size=v.max(0)-v.min(0);k=1/tile(size.max());sh=np.array([(sum(file.encode())*37%97)/97,(len(file)*53%89)/89]);n[0]+=1
        ts=re.search(rb'semantic="TEXCOORD" source="#([^"]+)"',t).group(1);old=arr[src[ts]].reshape(-1,2);new=[old];at=[len(old)]
        def tri(g):
            if not NAME.match(MAT.match(g.group(1)).group(1).decode()):return g.group(0)
            q=np.array(g.group(3).split(),np.int64)
            if not len(q):return g.group(0)
            q=q.reshape(-1,3,3);p=v[q[:,:,0]];ax=np.abs(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0])).argmax(1)
            a=np.where(ax==0,1,0);b=np.where(ax==2,1,2);r=np.arange(len(p))[:,None];c=np.arange(3)[None]
            uv=np.round(np.stack((p[r,c,a[:,None]],p[r,c,b[:,None]]),2)*k+sh+ax[:,None,None]*np.array([.37,.0]),4)
            u,i=np.unique(uv.reshape(-1,2),axis=0,return_inverse=True);q[:,:,2]=i.reshape(-1,3)+at[0];at[0]+=len(u);new.append(u)
            return g.group(1)+g.group(2)+b'<p>'+' '.join(map(str,q.ravel().tolist())).encode()+b'</p>'
        # the material sits in the first group of TRI together with its attributes
        t=s.TRI.sub(tri,t);u=np.concatenate(new)
        return re.sub(rb'(<source id="'+re.escape(ts)+rb'">\s*<float_array id="[^"]+" count=)"\d+">[^<]*(</float_array>.*?<accessor[^>]*count=)"\d+"',lambda g:g.group(1)+b'"%d">'%u.size+' '.join('%g'%x for x in u.ravel().tolist()).encode()+g.group(2)+b'"%d"'%len(u),t,count=1,flags=re.S)
    return s.MESH.sub(mesh,data)
# --- maps ---------------------------------------------------------------------
def step(x,a,b):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return np.asarray(a,float)*(1-t[...,None])+np.asarray(b,float)*t[...,None]
def looks():
    """look -> colour, roughness, height, height scale, light mask, heavy mask, metal"""
    n=s.noise;one=np.ones((N,N,3));L={}
    big,mid,fine,grit=n(481,1.2,3.6),n(482,4,13),n(483,14,55),n(484,50,170);b=big*.62+mid*.52+fine*.34
    soft=n(485,1.2,4)*.7+n(486,4,12)*.5;run=n(487,6,34,ay=9);runs=n(488,10,60,ay=14)
    top=lambda x,q,w:step(x,np.quantile(x,1-q)-w,np.quantile(x,1-q)+w)  # soft mask over a share q of the surface
    c=mix(one*(.060,.036,.022),(.098,.057,.034),step(mid*.5+fine*.7+.25*grit,-.1,1.4));c=mix(c,(.034,.019,.012),step(-mid*.6+big*.4-fine*.4,.4,1.5))*(1+.16*grit)[...,None]
    v=b+.22*grit+.2*run;k1=top(v,.12,.22);h1=top(v,.22,.5);k2=top(v,.25,.24);h2=top(v,.40,.55)
    L['rust']=(c,.93-.06*step(grit,0,1),grit*.8+fine*1.1+mid*.4,.06,np.maximum(k1*.90,.03+.26*h1),np.maximum(k2*.92,.05+.30*h2),0)
    c=mix(one*(.045,.034,.023),(.082,.066,.047),step(soft*.6+fine*.5+.2*grit,-.6,1.4))*(1+.10*grit)[...,None]
    d=soft*.75+.6*n(495,8,40,ay=12)+.2*fine
    L['grime']=(c,.90-.1*step(run,0,1.5),grit*.5+fine*.6,.035,.06+.44*step(d,-.6,2.4),.07+.61*step(d,-1.2,1.5),0)
    # mostly an even wet darkening, with a few wide soft runs in it
    r=soft*.8+.55*n(497,3,12,ay=5)+.2*run
    L['oil']=(mix(one*(.026,.018,.011),(.012,.009,.006),step(soft,-.8,1.2)),.16+.16*step(-r,-.4,1.6),r*.3+fine*.1,.015,.06+.46*step(r,-.5,2.0),.09+.67*step(r,-1.3,.9),0)
    dr=n(496,7,30,ay=11);q=b*.7+.55*dr;q0=big*.75+mid*.42+.22*run+.04*fine;ring=lambda x,w:np.exp(-((q0-x)/w)**2)
    g=step(n(489,1.5,5)+.5*run,-.05,1.0);c=mix(one*(.33,.33,.30),(.20,.29,.255),g*.6);c=mix(c,(.13,.085,.05),step(mid*.5+fine*.6-.3*big,.75,1.5)*.8)*(1+.07*grit)[...,None]
    L['cool']=(c,.88,grit*.7+fine*.8+step(q,.4,1.2),.045,np.clip(.03+.24*ring(.95,.09)+.34*top(q+.2*grit,.12,.8),0,.45),np.clip(.07+.26*ring(.35,.09)+.50*top(q+.2*grit,.28,.9),0,.60),0)
    c=mix(one*(.013,.012,.011),(.055,.047,.040),step(fine+.5*grit-.3*soft,.6,1.8))
    L['burnt']=(c,.92,grit*.8+fine*.8,.045,.14+.62*step(soft+.25*fine,-.5,1.6),np.clip(.16+.82*step(soft+.2*fine,-1.5,.1)-.62*step(fine+.5*grit-.5*soft,1.25,1.9),0,1),0)
    u=n(494,.9,2.4)*.95+n(486,4,12)*.10+.03*fine;c=mix(one*(.44,.37,.24),(.27,.20,.135),step(u,-.9,.0));c=mix(c,(.20,.215,.245),step(u,.1,.8));c=mix(c,(.25,.28,.31),step(u,1.2,2.1))*(1+.03*grit)[...,None]
    L['blued']=(c,.34,fine*.1+grit*.2,.012,.08+.28*step(u,-.8,1.4),.09+.49*step(u,-1.3,1.1),.7)
    a,e=n(490,8,110,ax=22),n(491,20,160,ax=40);l=a*.7+e*.6;w=soft*.5+n(492,4,16,ax=3)*.45
    L['score']=(mix(one*(.40,.41,.41),(.60,.61,.61),step(l,-.5,1.2)),.25+.14*step(-l,0,1.5),l*.8,.016,.92*step(l+.5*w,1.0,1.7),.96*step(l*.42+w,-.62,.42),.85)
    v=n(493,4,14);cr=step(.10-np.abs(v),.0,.09)*step(soft+.4*mid,-.9,.4);chalk=step(soft*.7+mid*.35+.3*fine,-1.0,1.4)
    c=mix(one*(.070,.069,.066),(.15,.147,.138),chalk*.8)*(1+.13*grit)[...,None];c=mix(c,(.006,.006,.006),cr)
    L['dry']=(c,.95,.4*grit-2.6*cr,.045,.06+.40*step(soft+.3*fine,-.4,1.8),np.maximum(.10+.64*chalk,cr*.98),0)
    return L
SRGB=lambda x:np.where(x<.0031308,12.92*x,1.055*np.clip(x,1e-9,1)**(1/2.4)-.055)
def write_maps():
    met={}
    for n,(c,r,h,k,o1,o2,metal) in looks().items():
        f=lambda x:s.ART/f'srf160_w180{n}.{x}.dds'
        s.dds(SRGB(np.clip(c,0,1)),f('color'));s.dds(s.normal(h,k*2)*.5+.5,f('normal'),True)
        met[n]=(metal,float(np.mean(r)) if np.ptp(r)<.15 else None)
        if met[n][1] is None:s.dds(np.clip(r,.04,1),f('rough.data'))
        for i,o in ((1,o1),(2,o2)):s.dds(np.clip(o,0,1),f(f'mask{i}.data'))
    return met
def write_materials(met):
    """One material per weathered name that a DAE really uses."""
    total=[]
    libs={}
    for pre,d in (('stg',s.ART),('sg4',s.CARS)):
        libs[pre]={}
        for g in d.glob('*.materials.json'):
            if 'weather180' not in g.name:libs[pre].update(json.loads(g.read_text(encoding='utf-8-sig')))
    for pre,d,out in (('stg',s.ART,'weather180.main.materials.json'),('sg4',s.CARS,'weather180.materials.json')):
        used=set()
        for g in d.glob(f'{pre}_*.dae'):
            if g.name[4:6]=='zz' or not g.exists():continue  # trial meshes come and go
            for m in re.findall(rb'<triangles[^>]*material="'+pre.encode()+rb'_([^"]+)"',g.read_bytes()):used.add(m.decode())
        lib={}
        for m in sorted(used):
            k=NAME.match(m)
            if not k:continue
            base,look,lv=k.groups();b=libs[pre].get(f'{pre}_{base}') or libs['stg'].get(f'stg_{base}')
            if not b:print('no base for',pre,m);continue
            metal,rough=met[look];w=s.WEB+'srf160_w180'+look
            top=dict(baseColorFactor=[1,1,1,1],metallicFactor=metal,roughnessFactor=round(rough,3) if rough else 1,baseColorMap=w+'.color.png',normalMap=w+'.normal.png',opacityMap=w+f'.mask{lv}.data.png')
            if not rough:top['roughnessMap']=w+'.rough.data.png'
            q={x:y for x,y in b.items() if x not in('persistentId',)};q.update(name=f'{pre}_{m}',mapTo=f'{pre}_{m}',activeLayers=2,Stages=[b['Stages'][0],top,{},{}]);lib[f'{pre}_{m}']=q
        (d/out).write_text(json.dumps(lib,indent=1),encoding='utf8',newline='\n');total.append(len(lib))
    return total
if __name__=='__main__':
    m=write_maps();print('materials, shop and car:',write_materials(m))
