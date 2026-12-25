"""Build top-end comparison parts from the final workshop castings.
Run python topWear513.py in the mod project. Distances here are millimetres.
Inspiration for the features, not additional simulation or tolerances:
- Cam nose wear and surface distress, Continental Motors SID05-1
  https://www.csobeech.com/files/TCM-SID05-1Lifters.pdf
- Chain pitch wear and slack, Tsubaki
  https://en.tt-net.tsubakimoto.co.jp/tecs/engd/cdc/engd_cdc_tri_tkn.asp
- Valve spring fatigue and inspection, AE SEB 2137.1
  https://www.garagegurus.tech/content/dam/garage-gurus/knowledge-center/pdf%27s/technical-data-sheets/engine-and-sealing/SEB_SB2137.1_2022_AE_VALVE_SPRING_REPLACEMENT.pdf
"""
from pathlib import Path
from xml.etree import ElementTree as ET
from math import sin,cos,pi,log
import json
import numpy as np

out=Path(__file__).parent/'mod/art/shapes/shadetree_grant'
materials=json.loads((out/'main.materials.json').read_text())
# Original project Collada writer, without its material/mesh generators.
source=Path(__file__).with_name("models.py").read_text()
exec(source[source.index("verts=[]"):source.index("def lathe(")])
exec(source[source.index("def save(label):"):source.index("def ring(")])

def source_mesh(model):
    doc=ET.parse(out/f'stg_{model}.dae')
    v,n=[np.fromstring(a.text,sep=' ').reshape(-1,3) for a in doc.findall('.//{*}float_array')]
    for group in doc.findall('.//{*}triangles'):
        key=group.attrib['material'][4:]
        t=np.fromstring(group.find('{*}p').text,sep=' ',dtype=int).reshape(-1,3,2)
        yield key,v[t[:,:,0]]*1000,n[t[:,:,1]]

def emit(mat,xyz,norm=None):
    pos=xyz.reshape(-1,3)*.001
    if norm is None:
        normals3=np.cross(xyz[:,1]-xyz[:,0],xyz[:,2]-xyz[:,0])
        lengths=np.linalg.norm(normals3,axis=1)
        assert lengths.min()>1e-8
        norm=np.repeat(normals3/lengths[:,None],3,axis=0)
    faces.setdefault('stg_'+mat,[]).extend(range(len(verts),len(verts)+len(pos)))
    verts.extend(pos)
    normals.extend(norm.reshape(-1,3))

def cam(sku,lift,duration):
    # Preserve all factory journals, colours, gear teeth and locating shoulders.
    # Four intake lobes share lost lift across the two banks. The stock profile
    # is clipped at .46 of maximum tappet travel as in stgTop513.lift.
    model="camshaft"+(str(sku) if sku>1 else "")
    centers=[-426,-154,-398,-126]
    for m,v,n in source_mesh(model):
        keep=np.ones(len(v),dtype=bool)
        for y in centers:
            keep &= (np.abs(v[:,:,1]-y).max(axis=1)>7.001)
        emit(m,v[keep],n[keep])
    for j,y in zip((2,6,10,14),centers):
        side=-1 if j<8 else 1
        phase=pi*(90-side*45+((675,225,405,135,45,315,495,585)[j//2]+465)/2)/180
        width=duration+50
        power=log(.05/lift)/log(cos(pi*.5*duration/width))
        rise=lift*25.4/1.5
        # Circumferential grooves and scuffing on the contact band only.
        lanes=[(7,0),(6,0),(4.5,0),(3.65,.11),(3.12,.36),(2.68,.06),
               (1.3,.03),(.68,.27),(.27,.06),(-.9,.04),(-1.35,.21),
               (-1.72,.04),(-3,.02),(-3.77,.24),(-4.3,.02),(-6,0),(-7,0)]
        N=48
        def lobe(i):
            a=phase+(i%N)*2*pi/N
            crank=((a-phase)*360/pi+360)%720-360
            bump=cos(crank*pi/width)**power if abs(crank)<width*.5 else 0
            scuff=min(1,max(0,(bump-.18)/.35))
            rows=[(7,13.8)]
            for offset,gouge in lanes:
                # The original .8 mm edge break still borders the base circle.
                radius=17+rise*min(.46,bump)-(.8 if abs(offset)==7 else 0)
                rows.append((offset,radius-scuff*gouge))
            rows.append((-7,13.8))
            return np.array([(r*cos(a),y+dy,r*sin(a)) for dy,r in rows]),bump
        rings=[lobe(j) for j in range(N)]
        for i,(a,rise_a) in enumerate(rings):
            b,rise_b=rings[(i+1)%N]
            for k in range(len(a)-1):
                m="chrome"
                if k in (0,len(a)-2):m="alloy"
                elif (rise_a+rise_b)/2>.27:
                    m="agedIron" if k in (4,5,8,11,14) else "zinc"
                    if k in (1,16):m="steel807"
                    if k in (3,6,10,13) and (i+k+j)%4==0:m="phosphate"
                tri(m,a[k]*.001,b[k]*.001,b[k+1]*.001)
                tri(m,a[k]*.001,b[k+1]*.001,a[k+1]*.001)
    save(model+"Worn513")

def chain():
    # Deflect only the unsupported run of the 60-link roller chain inward.
    # Reparametrize its centre line by arc length; the two ends remain tangent
    # to the factory pitch circles, and the drive run and sprockets stay fixed.
    R=73.41202
    a=np.arcsin(.5*R/169)
    L=169*np.cos(a)
    start=-R*np.array([np.cos(a),np.sin(a)])
    along=np.array([np.sin(a),-np.cos(a)])
    inside=np.array([np.cos(a),np.sin(a)])
    t=np.linspace(0,L,1501)
    bow=14.2*np.sin(t*pi/L)**2
    arc=np.r_[0,np.cumsum(np.hypot(np.diff(t),np.diff(bow)))]
    for m,v,n in source_mesh('chain'):
        orig=v.copy()
        pts=v[:,:,[0,2]]
        ofs=pts-start
        s=ofs@along
        mask=(s>0)&(s<L)&(pts[:,:,0]<0)
        u=np.interp(s[mask]*arc[-1]/L,arc,t)
        tangent=(14.2*pi/L)*np.sin(2*pi*u/L)
        normal=(inside-tangent[:,None]*along)/np.sqrt(1+tangent[:,None]**2)
        pts[mask]=start+u[:,None]*along+np.interp(u,t,bow)[:,None]*inside+normal*(ofs[mask]@inside)[:,None]
        v[:,:,[0,2]]=pts
        assert np.allclose(v[orig[:,:,0]>0],orig[orig[:,:,0]>0])
        # Worn outer plates show scuffed, oxidized steel around the polished pins.
        emit("agedIron" if m=="alloy" else "steel807" if m=="zinc" else "nickel" if m=="steel807" else m,v)
    save("chainWorn513")

def spring():
    # The single spring-strength state gets an intentionally readable symptom.
    # A slight bow, bunched lower turns and polished rub marks on the OD.
    # The damper, seat, retainer, keeper and contact heights remain unchanged.
    for m,v,n in source_mesh('spring'):
        if m!='chrome':
            emit(m,v,n)
            continue
        mask=v[:,:,2].min(axis=1)<52.49
        emit(m,v[~mask],n[~mask])
        c=v[mask]
        z=c[:,:,2].copy()
        h=np.clip((z-4.5)/48,0,1)
        # Piecewise progression bunches the first few working turns. Limit
        # the bow to the original envelope so the spring still fits the pocket.
        c[:,:,2]=4.5+np.interp(h,[0,.41,.65,1],[0,.335,.70,1])*48+(z-4.5-h*48)
        bow=np.sin(pi*h)**2
        c[:,:,0]=c[:,:,0]*(1-.071*bow)+1.17*bow
        c[:,:,1]*=1-.022*bow
        mid=c.mean(axis=1)
        rub=(mid[:,0]>10)&(mid[:,2]>9)&(mid[:,2]<29)
        dark=(~rub)&(mid[:,2]<26)
        emit('chrome',c[rub])
        emit('agedIron',c[dark])
        emit('steel807',c[~(dark|rub)])
    save("springWorn513")

if __name__=='__main__':
    for sku,(lift,duration) in enumerate(((.410,194),(.448,204),(.480,218),(.510,230),(.560,244)),1):
        cam(sku,lift,duration)
    chain()
    spring()

