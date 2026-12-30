"""Surface texture for every Shadetree mesh. 1.6.0

  python surface160.py            writes the tileable maps and updates the material files
  surface160.finish(name, bytes)  adds texture coordinates to one DAE (used by the packager)

Source meshes stay as authored (position and normal only). Coordinates are box
projected in metres when the ZIP is built, so any new mesh is covered without
extra work. A mesh that already carries TEXCOORD is left alone.
All maps are generated here from filtered noise. No outside images.
"""
from pathlib import Path
import json,re,sys
import numpy as np
ROOT=Path(__file__).resolve().parent
ART=ROOT/"mod/art/shapes/shadetree_grant"
CARS=ROOT/"mod/vehicles/barstow"
WEB="/art/shapes/shadetree_grant/"
N=512

# --- maps -------------------------------------------------------------------
def noise(seed,lo,hi,ax=1.,ay=1.):
    """Tileable noise with energy between lo and hi cycles per tile."""
    g=np.random.default_rng(seed).standard_normal((N,N))
    fx=np.fft.fftfreq(N)*N*ax;fy=np.fft.fftfreq(N)[:,None]*N*ay
    r=np.hypot(fx,fy);band=np.exp(-(r/hi)**2)*(1-np.exp(-(r/lo)**2))
    z=np.fft.ifft2(np.fft.fft2(g)*band).real
    return z/z.std()
def normal(h,k):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*k
    n=np.dstack((-dx,-dy,np.ones_like(h)));return n/np.linalg.norm(n,axis=2)[...,None]
def scratches(seed,count,length,spread=np.pi):
    from PIL import Image,ImageDraw
    r=np.random.default_rng(seed);im=Image.new("L",(N,N));d=ImageDraw.Draw(im)
    for _ in range(count):
        x,y=r.uniform(0,N,2);a=r.uniform(-spread,spread)/2;l=r.uniform(.3,1)*length;v=int(r.uniform(50,220))
        for ox in(-N,0,N):
            for oy in(-N,0,N):d.line((x+ox,y+oy,x+ox+np.cos(a)*l,y+oy+np.sin(a)*l),fill=v)
    return np.asarray(im)/255.
def maps():
    """name -> (tone, roughness, height, strength). Tone and roughness multiply the material's own values."""
    big=noise(1,1.5,5);mid=noise(2,5,18);t={}
    pits=np.clip(noise(3,45,130)-1.2,0,None)
    t["cast"]=(1+.022*big+.03*mid-.07*pits,1+.03*big+.03*mid,noise(4,45,150)+.25*mid-.8*pits,.075)
    t["alloy"]=(1+.012*big+.016*mid,1+.025*big+.03*mid,noise(5,60,170)+.15*mid,.032)
    line=noise(6,2,170,ax=.035);s=scratches(7,60,150)
    t["machined"]=(1+.010*big+.016*line+.03*s,1+.04*big+.06*line-.08*s,line-1.0*s,.011)
    s=scratches(8,30,70)
    t["paint"]=(1+.008*big+.035*s,1+.03*big+.02*mid+.22*s,.8*noise(9,14,40)-.7*s,.010)
    t["powder"]=(1+.010*big+.010*mid,1+.025*big,noise(10,60,150),.028)
    t["rubber"]=(1+.030*big+.022*mid,1+.03*big+.02*mid,noise(11,70,170)+.25*mid,.034)
    grain=noise(12,1.5,60,ax=.045);pore=np.clip(noise(13,20,170,ax=.05)-1.2,0,None)
    t["wood"]=(1+.075*grain+.05*big-.13*pore,1+.05*grain+.05*big,grain-1.5*pore,.06)
    t["paper"]=(1+.03*big+.03*noise(14,20,90,ax=.4),1+.02*mid,noise(15,20,110,ax=.5),.05)
    t["cloth"]=(1+.016*big+.012*mid,1+.02*mid,np.sin(np.arange(N)*2*np.pi*64/N)+np.sin(np.arange(N)*2*np.pi*64/N)[:,None]+.4*mid,.09)
    return t
KIND={}
for kind,names in dict(
 cast="agedIron iron111 patina oxide 512_core 512_heat 512_oxidized lead120 leadDull120 copper097",
 alloy="alloy aluminium111 dichromate",
 machined="chrome nickel zinc plated brass steel807 satin111 512_nickel 512_plating 512_groove",
 paint="red blue ember oxblood paint1 paint2 paint3 paint4 paint5 paint6 yellow130 tool160 cell_red cell_blue",
 powder="phosphate dark ash slate scuff stone teal807 ivory concrete",
 rubber="boot100 sole100 rubber epdm grip160 lead111_1 lead111_2 lead111_3 lead111_4 lead111_5 lead111_6",
 wood="wood walnut oak grain",paper="paper kraft faded",cloth="denim cover100a cover100b cover100c shirt100 cloth100 glove160 cuff160 sleeve160 stitch160").items():
    for n in names.split():KIND[n]=kind
def dds(a,path,normals=False):
    """Block compressed with a full mip chain, so the game has nothing to convert."""
    from PIL import Image
    import io,struct
    f=a.astype(float) if a.ndim==3 else np.repeat(a[...,None],3,2).astype(float);out=[];n=N
    while True:
        im=Image.fromarray(np.clip(f*255+.5,0,255).astype("u1"));m=max(n,4)
        if m!=n:im=im.resize((m,m),Image.NEAREST)
        b=io.BytesIO();im.save(b,"DDS",pixel_format="BC5" if normals else "DXT1");b=b.getvalue()
        out.append(b[148 if b[84:88]==b"DX10" else 128:])
        if n==1:break
        n//=2;f=f.reshape(n,2,n,2,3).mean((1,3))
        if normals:
            v=f*2-1;f=v/np.maximum(np.linalg.norm(v,axis=2),1e-6)[...,None]*.5+.5
    h=struct.pack("<7I",124,0x000A1007,N,N,len(out[0]),1,len(out))+bytes(44)+struct.pack("<2I4s5I",32,4,b"DX10",0,0,0,0,0)+struct.pack("<5I",0x401008,0,0,0,0)
    path.write_bytes(b"DDS "+h+struct.pack("<5I",83 if normals else 72 if ".color" in path.name else 71,3,0,1,0)+b"".join(out))
def write_maps():
    level={}
    for k,(tone,rough,h,s) in maps().items():
        # Head room below white. The factor in the material makes up the difference.
        tone=np.clip(tone*.86,0,1);rough=np.clip(rough*.82,0,1)
        dds(tone,ART/f"srf160_{k}.color.dds");dds(rough,ART/f"srf160_{k}.data.dds");dds(normal(h,s*2)*.5+.5,ART/f"srf160_{k}.normal.dds",True)
        level[k]=(float((tone**2.2).mean()),float(rough.mean()))
    return level
def write_materials(level):
    n=0
    for p in [*ART.glob("*.materials.json"),*CARS.glob("*.materials.json")]:
        raw=p.read_text(encoding="utf-8-sig");d=json.loads(raw);hit=False
        for key,m in d.items():
            kind=KIND.get(re.sub(r"^(stg120|stg|sg4)_","",key));s=m["Stages"][0]
            if not kind or s.get("emissive") or "baseColorMap" in s and "srf160_" not in s["baseColorMap"]:continue
            if "srf160_" in s.get("baseColorMap",""):continue
            tone,rough=level[kind];c=s["baseColorFactor"]
            s["baseColorFactor"]=[round(min(1,x/tone),4) for x in c[:3]]+[c[3] if len(c)>3 else 1]
            s["roughnessFactor"]=round(min(1,s.get("roughnessFactor",.5)/rough),4)
            s["baseColorMap"]=WEB+f"srf160_{kind}.color.png";s["roughnessMap"]=WEB+f"srf160_{kind}.data.png";s["normalMap"]=WEB+f"srf160_{kind}.normal.png"
            hit=True;n+=1
        if hit:p.write_text(json.dumps(d,indent=1 if raw.startswith("{\n \"") else 2),encoding="utf-8",newline="\n")
    return n

# --- coordinates ------------------------------------------------------------
def tile(size):
    """Metres covered by one repeat. Small parts need finer grain than a wall."""
    return .045 if size<.05 else .10 if size<.9 else .30 if size<2.6 else .9
MESH=re.compile(rb'<mesh>.*?</mesh>',re.S)
CREASE=np.cos(np.radians(40))
def smooth(p,n):
    """Round off shading that was authored flat. Corners n that already differ from
    their face stay as drawn, and any edge sharper than 40 degrees stays an edge."""
    c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);area=np.linalg.norm(c,axis=1);ok=area>1e-14
    f=np.where(ok[:,None],c/np.maximum(area,1e-30)[:,None],0)
    flip=np.einsum("ij,ij->i",f,n.mean(1))<0;f[flip]*=-1
    flat=ok&(np.einsum("ikj,ij->ik",n,f).min(1)>.9995)
    if not flat.any():return n
    q=np.round(p.reshape(-1,3)*2e5).astype(np.int64)
    _,at=np.unique(q,axis=0,return_inverse=True);at=at.ravel()
    order=np.argsort(at,kind="stable");size=np.bincount(at);start=np.cumsum(size)-size
    out=n.copy().reshape(-1,3);want=np.nonzero(np.repeat(flat,3)&(size[at]>1)&(size[at]<400))[0]
    e1=p[:,[1,2,0]]-p;e2=p[:,[2,0,1]]-p
    ang=np.arccos(np.clip(np.einsum("ikj,ikj->ik",e1,e2)/np.maximum(np.linalg.norm(e1,axis=2)*np.linalg.norm(e2,axis=2),1e-30),-1,1)).ravel()
    for a in range(0,len(want),60000):
        w=want[a:a+60000];m=size[at[w]];who=np.repeat(np.arange(len(w)),m)
        k=np.arange(m.sum())-np.repeat(np.cumsum(m)-m,m);other=order[start[at[w]][who]+k]
        mine=f[w[who]//3];them=f[other//3]
        use=np.einsum("ij,ij->i",mine,them)>CREASE
        g=(area[other//3]*ang[other]*use)[:,None]*them
        acc=np.stack([np.bincount(who,g[:,d],len(w)) for d in range(3)],1)
        l=np.linalg.norm(acc,axis=1);good=l>1e-20;out[w[good]]=acc[good]/l[good,None]
    return out.reshape(-1,3,3)
# Real pipes stay open at the end
HOLLOW=re.compile(r"inlet|aux(Iron|Short|Long)|exhaust|pipe|muffler|header|turbo|tailp|hose|collector|wear|cool550|slick|pool|pour|runoff|pad080",re.I)
def repair(p,cap=True):
    """Shells whose faces disagree about which way is out, and rods without an end.
    BeamNG does not draw the back of a face, so both look like missing pieces.
    Returns a flip mask and the caps as (neighbour triangle, corner ids into p)."""
    T=len(p);flip=np.zeros(T,bool);caps=[]
    q=np.round(p.reshape(-1,3)*2e5).astype(np.int64);_,first,v=np.unique(q,axis=0,return_index=True,return_inverse=True)
    v=v.reshape(-1,3);N=len(first);lab=np.arange(N)
    while True:
        m=lab[v].min(1);new=lab.copy();np.minimum.at(new,v.ravel(),np.repeat(m,3));new=new[new]
        if (new==lab).all():break
        lab=new
    shell=lab[v[:,0]]
    a=v.ravel();b=v[:,[1,2,0]].ravel();real=a!=b;own=np.repeat(np.arange(T),3)
    und=np.minimum(a,b)*N+np.maximum(a,b);_,ui,uc=np.unique(und,return_inverse=True,return_counts=True)
    order=np.argsort(ui,kind="stable");at=np.cumsum(uc)-uc
    two=np.nonzero(uc==2)[0];e0,e1=order[at[two]],order[at[two]+1];same=a[e0]==a[e1]
    wrong=np.unique(shell[own[e0[same&real[e0]]]])
    c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0])
    if len(wrong):
        near={}
        for x,y,k in zip(own[e0].tolist(),own[e1].tolist(),same.tolist()):
            near.setdefault(x,[]).append((y,k));near.setdefault(y,[]).append((x,k))
        for w in wrong.tolist():
            todo=np.nonzero(shell==w)[0].tolist();seen={}
            for start in todo:
                if start in seen:continue
                seen[start]=False;stack=[start];part=[start]
                while stack:
                    x=stack.pop()
                    for y,k in near.get(x,()):
                        if y not in seen:seen[y]=seen[x]^k;stack.append(y);part.append(y)
                i=np.array(part);f=np.array([seen[x] for x in part]);sg=np.where(f,-1,1)
                mid=p[i].mean((0,1));vol=(np.einsum("ij,ij->i",c[i],p[i].mean(1)-mid)*sg).sum()
                flip[i]=f^(vol<0)
    # Closed shells that are inside out as a whole
    openly=np.zeros(N,bool);openly[shell[own[(uc[ui]==1)&real]]]=True
    mid=np.stack([np.bincount(shell,p[:,:,d].mean(1),N) for d in range(3)],1)/np.maximum(np.bincount(shell,minlength=N),1)[:,None]
    area=np.bincount(shell,np.linalg.norm(c,axis=1),N)
    vol=np.bincount(shell,np.einsum("ij,ij->i",c,p.mean(1)-mid[shell])*np.where(flip,-1,1),N)
    flip^=((vol<-1e-3*area**1.5)&~openly&~np.isin(np.arange(N),wrong))[shell]
    if cap:
        o=np.nonzero((uc[ui]==1)&real)[0];step={}
        for e in o.tolist():
            t=own[e];x,y=(b[e],a[e]) if flip[t] else (a[e],b[e]);step.setdefault(int(y),[]).append((int(x),int(t)))
        used=set();holes=[];found=[];c2=np.where(flip[:,None],-c,c)
        for s0 in list(step):
            if s0 in used:continue
            loop=[];tri=[];x=s0
            while x in step and len(step[x])==1 and x not in used and len(loop)<200:
                used.add(x);loop.append(x);y,t=step[x][0];tri.append(t);x=y
            if x!=s0 or not 5<=len(loop)<=64:continue
            g=p.reshape(-1,3)[first[loop]];m=g.mean(0);d=g-m;r=np.linalg.norm(d,axis=1)
            if r.max()>.075 or r.min()<.86*r.max():continue
            n=np.cross(d,np.roll(d,-1,0)).sum(0);l=np.linalg.norm(n)
            if l<1e-14:continue
            n/=l
            if np.abs(d@n).max()>.12*r.max():continue
            f=c2[tri];f=f/np.maximum(np.linalg.norm(f,axis=1),1e-30)[:,None]
            out=np.einsum("ij,ij->i",f,d/r[:,None])
            away=((p[tri].mean(1)-m)@n)
            if out.mean()<-.5:holes.append((m,r.max()))
            if out.mean()<.75 or away.mean()>0:continue
            found.append((tri[0],first[loop],n,m,r.max()))
        every=p.reshape(-1,3)[first]
        for t,loop,n,m,r in found:
            h=(every-m)@n;body=h[lab==shell[t]]
            # A lip, a band or a sleeve is not the end of a rod
            if -body.min()<.8*r or any(np.linalg.norm(m-q)<.35*r and .3*r<w<1.02*r for q,w in holes):continue
            d=np.linalg.norm(every-m-h[:,None]*n,axis=1);inside=(d<.8*r)&(h<-.05*r)&(h>-2*r)&(lab!=shell[t])
            if r>.03 and inside.sum()>5:continue
            caps.append((t,loop,n))
    return flip,caps
TRI=re.compile(rb'(<triangles[^>]*>)((?:\s*<input[^>]*/>)+)\s*<p>([^<]*)</p>')
def finish(name,data):
    if b"TEXCOORD" in data or b"<triangles" not in data:return data
    num=[0]
    def mesh(m):
        s=m.group(0)
        if b'semantic="NORMAL"' not in s:return s  # collision datum, never drawn
        num[0]+=1;tag=b"srf160m%d"%num[0]
        arr=dict((a,np.array(b.split(),float)) for a,b in re.findall(rb'<float_array id="([^"]+)"[^>]*>([^<]*)<',s))
        src=dict(re.findall(rb'<source id="([^"]+)">\s*<float_array id="([^"]+)"',s))
        pos=re.search(rb'<vertices[^>]*>\s*<input semantic="POSITION" source="#([^"]+)"',s)
        if not pos or src.get(pos.group(1)) not in arr:raise ValueError(name+": unfamiliar mesh")
        v=arr[src[pos.group(1)]].reshape(-1,3)
        groups=[]
        for t in TRI.finditer(s):
            off={a.decode():(int(o),b) for a,b,o in re.findall(rb'semantic="(\w+)" source="#([^"]+)" offset="(\d+)"',t.group(2))}
            ids=np.array(t.group(3).split(),np.int64)
            if len(ids):
                if set(off)!={"VERTEX","NORMAL"}:raise ValueError(name+": unfamiliar inputs "+str(sorted(off)))
                ids=ids.reshape(-1,3,2);groups.append((ids[:,:,off["VERTEX"][0]],arr[src[off["NORMAL"][1]]].reshape(-1,3)[ids[:,:,off["NORMAL"][0]]]))
            else:groups.append(None)
        live=[g for g in groups if g]
        if not live:return s
        vi=np.concatenate([g[0] for g in live]);n=np.concatenate([g[1] for g in live]);p=v[vi]
        flip,caps=repair(p,not HOLLOW.search(name))
        turn=np.array([0,2,1]);vi[flip]=vi[flip][:,turn];n[flip]=-n[flip][:,turn];p=v[vi]
        # Normals drawn against their own face would be lit from behind
        face=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]);back=np.einsum("ij,ij->i",face,n.sum(1))<0;n[back]*=-1
        size=np.array([len(g[0]) for g in live]);lot=np.repeat(np.arange(len(live)),size)
        if caps:
            flat=vi.ravel();fresh=[];fn=[];fl=[]
            back2=np.arange(len(flat)).reshape(-1,3);back2[flip]=back2[flip][:,turn];pos=np.empty(len(flat),int);pos[back2.ravel()]=np.arange(len(flat))
            for t,loop,axis in caps:
                k=flat[pos[loop]]
                for j in range(1,len(k)-1):fresh.append((k[0],k[j],k[j+1]));fn.append((axis,)*3);fl.append(lot[t])
            vi=np.concatenate((vi,np.array(fresh)));n=np.concatenate((n,np.array(fn)));lot=np.concatenate((lot,np.array(fl)))
            o=np.argsort(lot,kind="stable");vi,n,lot=vi[o],n[o],lot[o];p=v[vi];size=np.bincount(lot,minlength=len(live))
        size=list(size)
        n=smooth(p,n)
        k=1/tile(float((v.max(0)-v.min(0)).max()));e=v.max(0)-v.min(0)
        ax=np.abs(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0])).argmax(1)
        a=np.where(ax==0,1,0);b=np.where(ax==2,1,2);r=np.arange(len(p))[:,None];c=np.arange(3)[None]
        uv=np.stack((p[r,c,a[:,None]],p[r,c,b[:,None]]),2)*k
        uv=uv[:,:,::-1] if e[2]>1.4*max(e[0],e[1]) else uv
        nu,ni=np.unique(np.round(n,3).reshape(-1,3)+0.,axis=0,return_inverse=True)
        tu,ti=np.unique(np.round(uv,3).reshape(-1,2)+0.,axis=0,return_inverse=True)
        ids=np.stack((vi,ni.reshape(-1,3),ti.reshape(-1,3)),2);at=[0]
        def tri(t):
            g=groups[at[1]] if len(at)>1 else groups[0]
            if len(at)<2:at.append(0)
            at[1]+=1
            if not g:return t.group(0)
            m=size.pop(0);q=ids[at[0]:at[0]+m];at[0]+=m
            return re.sub(rb'count="\d+"',b'count="%d"'%m,t.group(1))+VERT+b'<input semantic="NORMAL" source="#'+tag+b'n" offset="1"/><input semantic="TEXCOORD" source="#'+tag+b'" offset="2" set="0"/><p>'+" ".join(map(str,q.ravel().tolist())).encode()+b"</p>"
        VERT=re.search(rb'<input semantic="VERTEX" source="#[^"]+" ',s).group(0)+b'offset="0"/>'
        s=TRI.sub(tri,s)
        def source(i,x,names):
            w=x.shape[1]
            return b'<source id="'+i+b'"><float_array id="'+i+b'_arr" count="%d">'%x.size+" ".join("%g"%q for q in x.ravel().tolist()).encode()+b'</float_array><technique_common><accessor source="#'+i+b'_arr" count="%d" stride="%d">'%(len(x),w)+b"".join(b'<param name="%c" type="float"/>'%q for q in names)+b'</accessor></technique_common></source>'
        # The authored normals are no longer used
        for old in {src[o] for o in [re.search(rb'semantic="NORMAL" source="#([^"]+)"',t.group(2)).group(1) for t in TRI.finditer(m.group(0)) if b"NORMAL" in t.group(2)]}:
            s=re.sub(rb'<source id="[^"]+">\s*<float_array id="'+re.escape(old)+rb'".*?</source>',b"",s,count=1,flags=re.S)
        return s.replace(b"<vertices",source(tag+b"n",nu,b"XYZ")+source(tag,tu,b"ST")+b"<vertices",1)
    return MESH.sub(mesh,data)
def job(a):
    n,p=a;return n,finish(n,Path(p).read_bytes())
if __name__=="__main__":
    lv=write_maps();print({k:tuple(round(x,3) for x in v) for k,v in lv.items()});print("materials",write_materials(lv))
