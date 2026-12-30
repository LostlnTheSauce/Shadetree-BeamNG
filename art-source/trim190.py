"""Fewer triangles in road models that carry far more than anyone sees. Shape, materials and names stay.
Run: ../render143/runtime/python.exe trim190.py [sheet.png]   Skips a model already at its target."""
import re,sys
from pathlib import Path
sys.path.append(str(Path('../blender9').resolve()))
import bpy
import numpy as np
ROAD=Path('mod/vehicles/barstow')
WANT=dict(mounts150=11000,alt=13000,m4electricFan1=12000,m4electricFan2=12000,r6Base=6500)
unit=lambda a:a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-12)
def stride(s):return 1+max(int(x) for x in re.findall(r'<input [^>]*offset="(\d+)"',s))
def load(f):
    s=f.read_text(encoding='utf-8')
    a=[np.array(b.split(),float).reshape(-1,3) for b in re.findall(r'<float_array[^>]*>([^<]*)<',s)[:2]]
    g=[(m,np.array(b.split(),int).reshape(-1,3,stride(s))) for m,b in re.findall(r'<triangles material="([^"]+)".*?<p>([^<]*)</p>',s,re.S)]
    return s,[(m,a[0][i[:,:,0]]*1000) for m,i in g]
def thin(P,ratio):
    q,v=np.unique(np.round(P.reshape(-1,3),3),axis=0,return_inverse=True);v=v.reshape(-1,3)
    v=v[(v[:,0]!=v[:,1])&(v[:,1]!=v[:,2])&(v[:,0]!=v[:,2])]
    me=bpy.data.meshes.new('l');me.from_pydata(q.tolist(),[],v.tolist());o=bpy.data.objects.new('l',me);bpy.context.scene.collection.objects.link(o)
    m=o.modifiers.new('d','DECIMATE');m.ratio=ratio
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles()
    c=np.array([x.co[:] for x in e.vertices]);t=np.array([x.vertices[:] for x in e.loop_triangles])
    bpy.data.objects.remove(o,do_unlink=True);return c,t
def normals(c,t,deg=38):
    n=np.cross(c[t[:,1]]-c[t[:,0]],c[t[:,2]]-c[t[:,0]]);u=unit(n);out=np.repeat(u[:,None],3,1);lim=np.cos(np.radians(deg))
    at=[[] for _ in c]
    for i,r in enumerate(t):
        for k in r:at[k].append(i)
    for i,r in enumerate(t):
        for j,k in enumerate(r):
            w=np.array(at[k]);w=w[u[w]@u[i]>lim];out[i,j]=unit(n[w].sum(0)) if len(w) else u[i]
    return out
def write(f,s,parts):
    P=np.concatenate([p.reshape(-1,3) for _,p,_n in parts])/1000;N=np.concatenate([n.reshape(-1,3) for _,_p,n in parts])
    p,pi=np.unique(np.round(P,6),axis=0,return_inverse=True);n,ni=np.unique(np.round(N,3),axis=0,return_inverse=True);pi=pi.ravel();ni=ni.ravel()
    one=stride(s)==1   # points and normals share one index
    if one:
        q,pi=np.unique(np.c_[pi,ni],axis=0,return_inverse=True);pi=pi.ravel();p,n=p[q[:,0]],n[q[:,1]]
    fmt=lambda a,d:' '.join(f'{x:.{d}f}'.rstrip('0').rstrip('.') or '0' for x in a.ravel()).replace('-0 ','0 ')
    new=iter((p,n))
    def arr(m):
        a=next(new,None)
        if a is None:return m[0]
        return re.sub(r'count="\d+"',f'count="{a.size}"',m[1])+fmt(a,6 if a is p else 3)+m[3]
    s=re.sub(r'(<float_array[^>]*>)([^<]*)(<)',arr,s)
    cnt=iter((p,n))
    def acc(m):
        a=next(cnt,None);return m[0] if a is None else re.sub(r'count="\d+"',f'count="{len(a)}"',m[0])
    s=re.sub(r'<accessor [^>]*>',acc,s)
    k=0;it=iter(parts)
    def tri(m):
        nonlocal k
        _,q,_n=next(it);c=len(q);i=pi[k:k+3*c] if one else np.stack((pi[k:k+3*c],ni[k:k+3*c]),1);k+=3*c
        return re.sub(r'count="\d+"',f'count="{c}"',m[1],count=1)+' '.join(map(str,i.ravel()))+m[3]
    s=re.sub(r'(<triangles material="[^"]+".*?<p>)([^<]*)(</p>)',tri,s,flags=re.S)
    f.write_text(s,encoding='utf-8',newline='\n')
if __name__=='__main__':
    for k,want in WANT.items():
        f=ROAD/f'sg4_{k}.dae';s,g=load(f);assert stride(s)<3,(k,'has texture coordinates, which this would drop');have=sum(len(p) for _,p in g)
        if have<=want*1.03:print(k,'already',have);continue
        # Small groups carry the bolts and lettering: leave them, thin the big skins.
        big=sum(len(p) for _,p in g if len(p)>1100);ratio=max(.3,(want-(have-big))/big);parts=[]
        for m,p in g:
            if len(p)>1100:c,t=thin(p,ratio);parts.append((m,c[t],normals(c,t)))
            else:
                q,v=np.unique(np.round(p.reshape(-1,3),3),axis=0,return_inverse=True);v=v.reshape(-1,3);parts.append((m,q[v],normals(q,v)))
        lo=np.concatenate([p.reshape(-1,3) for _,p in g]);hi=np.concatenate([p.reshape(-1,3) for _,p,_n in parts])
        off=max(abs(lo.min(0)-hi.min(0)).max(),abs(lo.max(0)-hi.max(0)).max());assert off<1.5,(k,off)
        write(f,s,parts);print(k,have,'->',sum(len(p) for _,p,_n in parts),f'outline within {off:.2f} mm')
