"""1.9.2: suspension that hangs right on the lift, and open exhaust tips.
usage: python hang192.py [springs] [shocks] [tips]      reads and writes the workshop DAE files

springs  r6leaf{1,2}{F,R}{0-4}   front and rear half, bent in 50 mm steps at the eye
shocks   *lo / *up               body and eye on the axle, rod, cover and eye on the frame
tips     u5pipes*                end caps out, a short inner wall in (runs once per file)"""
import sys,numpy as np,xml.etree.ElementTree as ET
from pathlib import Path
from math import pi,cos,sin
A=Path('mod/art/shapes/shadetree_grant');Q='{http://www.collada.org/2005/11/COLLADASchema}';ET.register_namespace('',Q[1:-1])
STEP=.05;LOW={'F':-.15,'R':-.05}
def read(name):
    root=ET.parse(A/f'stg_{name}.dae').getroot();m=root.find('.//'+Q+'mesh')
    src={s.get('id'):s for s in m.findall(Q+'source')}
    def arr(i):
        s=src[i];return np.array(s.find(Q+'float_array').text.split(),float).reshape(-1,int(s.find('.//'+Q+'accessor').get('stride')))
    P=arr(m.find(Q+'vertices').find(Q+'input').get('source')[1:]);out=[]
    for t in m.findall(Q+'triangles'):
        p=t.find(Q+'p')
        if not p.text or not p.text.strip():continue
        ins={i.get('semantic'):(i.get('source')[1:],int(i.get('offset'))) for i in t.findall(Q+'input')};k=max(o for _,o in ins.values())+1
        I=np.array(p.text.split(),int).reshape(-1,3,k)
        n=arr(ins['NORMAL'][0])[I[:,:,ins['NORMAL'][1]]]
        uv=arr(ins['TEXCOORD'][0])[I[:,:,ins['TEXCOORD'][1]]] if 'TEXCOORD' in ins else None
        out.append([t.get('material'),P[I[:,:,ins['VERTEX'][1]]],n,uv])
    return root,out
def write(root,parts,old,new):
    root=ET.fromstring(ET.tostring(root));m=root.find('.//'+Q+'mesh')
    for c in list(m):m.remove(c)
    parts=[p for p in parts if len(p[1])]
    def source(i,rows,params,d):
        u,inv=np.unique(np.round(rows,d),axis=0,return_inverse=True);u=u+0.0
        s=ET.SubElement(m,Q+'source',id=i);ET.SubElement(s,Q+'float_array',id=i+'_arr',count=str(u.size)).text=' '.join(f'{x:.{d}f}'.rstrip('0').rstrip('.') or '0' for x in u.ravel())
        a=ET.SubElement(ET.SubElement(s,Q+'technique_common'),Q+'accessor',source=f'#{i}_arr',count=str(len(u)),stride=str(u.shape[1]))
        for n in params:ET.SubElement(a,Q+'param',name=n,type='float')
        return inv.reshape(-1)
    pi_=source('pos',np.concatenate([p[1].reshape(-1,3) for p in parts]),'XYZ',5)
    N=np.concatenate([p[2].reshape(-1,3) for p in parts]);N=N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    ni=source('norm',N,'XYZ',3)
    uv=all(p[3] is not None for p in parts)
    if uv:ti=source('uv',np.concatenate([p[3].reshape(-1,2) for p in parts]),'ST',4)
    ET.SubElement(ET.SubElement(m,Q+'vertices',id='v'),Q+'input',semantic='POSITION',source='#pos');at=0
    for mat,p,_,_ in parts:
        n=len(p)*3;t=ET.SubElement(m,Q+'triangles',material=mat,count=str(len(p)))
        ET.SubElement(t,Q+'input',semantic='VERTEX',source='#v',offset='0');ET.SubElement(t,Q+'input',semantic='NORMAL',source='#norm',offset='1');cols=[pi_[at:at+n],ni[at:at+n]]
        if uv:ET.SubElement(t,Q+'input',semantic='TEXCOORD',source='#uv',offset='2',set='0');cols.append(ti[at:at+n])
        ET.SubElement(t,Q+'p').text=' '.join(map(str,np.stack(cols,1).ravel()));at+=n
    s=ET.tostring(root,encoding='unicode').replace(f'stg_{old}',f'stg_{new}')
    (A/f'stg_{new}.dae').write_text('<?xml version="1.0" encoding="utf-8"?>\n'+s,encoding='utf8',newline='\n')
def shells(parts):
    """Connected pieces across all materials: one number per triangle, by material."""
    al=np.concatenate([p[1] for p in parts]);_,inv=np.unique(np.round(al.reshape(-1,3),4),axis=0,return_inverse=True);inv=inv.reshape(-1,3);up=list(range(inv.max()+1))
    def f(a):
        while up[a]!=a:up[a]=up[up[a]];a=up[a]
        return a
    for a,b,c in inv:r=f(a);up[f(b)]=r;up[f(c)]=r
    ids=np.array([f(a) for a in inv[:,0]]);return al,ids,np.cumsum([0]+[len(p[1]) for p in parts])
def half(p,sign):
    """Triangles on one side of y=0, cut where they cross."""
    mat,P,N,U=p;oP,oN,oU=[],[],[]
    for i in range(len(P)):
        d=P[i,:,1]*sign
        if (d>=-1e-7).all():poly=[(P[i,j],N[i,j],None if U is None else U[i,j]) for j in range(3)]
        elif (d<=1e-7).all():continue
        else:
            poly=[]
            for j in range(3):
                k=(j+1)%3
                if d[j]>=0:poly.append((P[i,j],N[i,j],None if U is None else U[i,j]))
                if d[j]*d[k]<0:
                    t=d[j]/(d[j]-d[k]);poly.append(tuple(None if x is None else x[i,j]+(x[i,k]-x[i,j])*t for x in (P,N,U)))
        for j in range(1,len(poly)-1):
            q=(poly[0],poly[j],poly[j+1]);oP.append([a[0] for a in q]);oN.append([a[1] for a in q]);oU.append([a[2] for a in q])
    z=lambda a,n:np.array(a,float).reshape(-1,3,n)
    return [mat,z(oP,3),z(oN,3),None if U is None else z(oU,2)]
def springs():
    for n in (1,2):
        for c in ('','_c2','_c3','_c4'):
            name=f'r6leaf{n}{c}';root,parts=read(name);al,ids,at=shells(parts)
            eye={q for q in set(ids) if abs(al[ids==q][:,:,1]).min()>.598}
            for side,sign in (('F',1),('R',-1)):
                for k in range(5):
                    d=LOW[side]+k*STEP;out=[]
                    for i,p in enumerate(parts):
                        rigid=np.isin(ids[at[i]:at[i+1]],list(eye))
                        for r in (0,1):
                            pick=rigid==bool(r);h=half([p[0],p[1][pick],p[2][pick],None if p[3] is None else p[3][pick]],sign)
                            y=np.minimum(abs(h[1][:,:,1]),.635);h[1][:,:,2]+=d if r else d*(y/.635)**2
                            if not r:h[2][:,:,1]-=np.sign(h[1][:,:,1])*2*d*y/.635**2*h[2][:,:,2]
                            out.append(h)
                    write(root,out,name,f'r6leaf{n}{side}{k}{c}')
            print(name)
def rod(mat,a,b,r,uv,n=16):
    a,b=np.array(a),np.array(b);w=(b-a)/np.linalg.norm(b-a);u=np.cross(w,[0,1,0]);u/=np.linalg.norm(u);v=np.cross(w,u);P,N=[],[]
    for i in range(n):
        e=[u*cos(t)+v*sin(t) for t in (2*pi*i/n,2*pi*(i+1)/n)]
        for t in ((0,0),(1,0),(1,1)),((0,0),(1,1),(0,1)):P.append([(b if l else a)+e[j]*r for j,l in t]);N.append([e[j] for j,l in t])
    P=np.array(P);return [mat,P,np.array(N),np.stack([P[:,:,0]*20,P[:,:,2]*20],2) if uv else None]
def shocks():
    names=[f'r50_rearShock{s}_c{c}' for s in 'LR' for c in range(1,5)]+[f'r6rearShock{n}{c}' for n in (7,8) for c in ('','_c2','_c3','_c4')]
    for name in names:
        root,parts=read(name);al,ids,at=shells(parts);stock=name[:3]=='r50'
        if stock:
            s=-1 if 'L_' in name else 1
            lo,hi=np.array([.064*s,-.057,-.136]),np.array([-.061*s,.055,.125])
        else:lo,hi=np.array([0,0,0]),np.array([0,0,.338])
        L=np.linalg.norm(hi-lo);w=(hi-lo)/L;top={}
        for q in set(ids):
            V=al[ids==q].reshape(-1,3);t=(V-lo)@w/L;m=V.mean(0)
            if stock:top[q]=t.mean()>.43 or np.ptp(t)>.45 and t.max()>.8
            else:top[q]=np.ptp(t)>.9 or t.mean()>.62 and m[0]<.045
        for part,flag in (('lo',False),('up',True)):
            out=[]
            for i,p in enumerate(parts):
                k=np.array([top[q]==flag for q in ids[at[i]:at[i+1]]],bool);out.append([p[0],p[1][k],p[2][k],None if p[3] is None else p[3][k]])
            if flag and stock:
                # More rod below the dust cover, inside the body until the axle hangs.
                mat=next((p[0] for p in parts if 'chrome' in p[0] or 'plate' in p[0]),parts[0][0])
                out.append(rod(mat,lo+w*.020,lo+w*L*.6,.0062,parts[0][3] is not None))
            base,_,c=name.partition('_c') if not stock else (name[:-1],'',name[-1])
            new=f'{name[:-3]}{part}{name[-3:]}' if '_c' in name else name+part
            write(root,out,name,new);print(new,sum(len(p[1]) for p in out))
def tips():
    for f in sorted(A.glob('stg_u5pipes*.dae')):
        name=f.stem[4:];r=.038 if name[7]=='2' else .029;root,parts=read(name);uv=parts[0][3] is not None;gone=0;out=[]
        for mat,P,N,U in parts:
            # The end faces, and the cap of the chrome sleeve further in.
            y=P[:,:,1];n=np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
            flat=(abs(n[:,1])>.8)&(np.hypot(abs(P[:,:,0].mean(1))-.542,P[:,:,2].mean(1)+.008)<r+.004)
            face=y.max(1)<-2.4495;inner=face|flat&(y.max(1)<-2.2)
            gone+=inner.sum();k=~inner;out.append([mat,P[k],N[k],None if U is None else U[k]])
        if not gone:print(name,'already open');continue
        shine=next((p[0] for p in parts if p[0] in('stg_chrome','stg_c180plate','stg_c180chrome')),None) or next(p[0] for p in parts if (p[1][:,:,1].min(1)<-2.45).any())
        soot=next((m for m in ('stg_dark','stg_512_dark','stg_c180blackB','stg_c180black') if any(p[0]==m for p in parts)),parts[0][0])
        q=24;ro,ri=r+.005,r-.0022
        for s in (-1,1):
            c=np.array([.542*s,0,-.008]);rim=[];wall=[];end=[];nr=[];nw=[];ne=[]
            e=[np.array([cos(2*pi*i/q),0,sin(2*pi*i/q)]) for i in range(q+1)];F=np.array([0,-1,0.]);y=lambda v:np.array([0,v,0])
            for i in range(q):
                a,b=e[i],e[i+1];O0,O1,I0,I1=c+a*ro+y(-2.451),c+b*ro+y(-2.451),c+a*ri+y(-2.451),c+b*ri+y(-2.451);B0,B1=c+a*ri+y(-1.95),c+b*ri+y(-1.95)
                rim+=[[O0,O1,I1],[O0,I1,I0]];nr+=[[F]*3]*2;wall+=[[I0,I1,B1],[I0,B1,B0]];nw+=[[-a,-b,-b],[-a,-b,-a]];end.append([c+y(-1.95),B0,B1]);ne.append([F]*3)
            for mat,P,N in ((shine,rim,nr),(soot,wall,nw),(soot,end,ne)):
                P,N=np.array(P),np.array(N,float)
                turn=np.einsum('ij,ij->i',np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),N.mean(1))<0;P[turn]=P[turn][:,::-1];N[turn]=N[turn][:,::-1]
                out.append([mat,P,N,np.stack([P[:,:,0]*12,P[:,:,2]*12+P[:,:,1]*12],2) if uv else None])
        by={}
        for p in out:by.setdefault(p[0],[]).append(p)
        write(root,[[m,np.concatenate([p[1] for p in v]),np.concatenate([p[2] for p in v]),np.concatenate([p[3] for p in v]) if uv else None] for m,v in by.items()],name,name);print(name,'caps out',gone,shine,soot)
for k in sys.argv[1:] or ('springs','shocks','tips'):dict(springs=springs,shocks=shocks,tips=tips)[k]()
