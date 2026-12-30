"""1.9.2: take the old through hose out of the finished filter mount and shift the
driven car's booster back 25 mm. Runs once; safe to repeat."""
from pathlib import Path
import re,json,numpy as np
S=Path('mod/art/shapes/shadetree_grant');C=Path('mod/vehicles/barstow')
def strip(path,probe):
    b=path.read_bytes();t=b.decode('utf8')
    v=np.array(re.search(r'<float_array[^>]*>([^<]*)<',t)[1].split(),float).reshape(-1,3)
    m=re.search(r'(<triangles material="[^"]*epdm"[^>]*count=")(\d+)("(?:(?!</triangles>).)*?<p>)([^<]*)(</p>)',t,re.S)
    ix=np.array(m[4].split(),int);k=len(ix)//(3*int(m[2]));tri=ix.reshape(-1,3,k)
    _,w=np.unique(v[tri[:,:,0]].reshape(-1,3).round(5),axis=0,return_inverse=True);w=w.reshape(-1,3)
    p=list(range(w.max()+1))
    def f(i):
        while p[i]!=i:p[i]=p[p[i]];i=p[i]
        return i
    for a,b_,c in w:p[f(a)]=f(b_);p[f(b_)]=f(c)
    r=np.array([f(a) for a in w[:,0]]);d=np.linalg.norm(v[tri[:,:,0]]-probe,axis=2).min(1)
    if d.min()>.02:print(path.name,'done before');return
    keep=r!=r[d.argmin()]
    print(path.name,'removed',(~keep).sum(),'of',len(keep))
    t=t[:m.start()]+m[1]+str(keep.sum())+m[3]+' '.join(map(str,tri[keep].ravel()))+m[5]+t[m.end():]
    path.write_bytes(t.encode('utf8'))
off=np.array([.413,.324,.024]);end=np.array([.390,-.330,-.290])
strip(S/'stg_m4filterMount130.dae',end-off)
strip(C/'sg4_m4feed.dae',end*[-1,-1,1]+[0,-1.20,.750])
for i in (1,2):
    p=C/f'sg4_m4electricPump{i}.dae';t=p.read_bytes().decode('utf8')
    m=re.search(r'(<float_array[^>]*>)([^<]*)(<)',t);v=np.array(m[2].split(),float).reshape(-1,3)
    mid=(v[:,1].min()+v[:,1].max())/2
    if abs(mid-(-1.20+.18))<.004:
        v[:,1]+=.025;t=t[:m.start()]+m[1]+' '.join('%.6g'%x for x in v.ravel())+m[3]+t[m.end():];p.write_bytes(t.encode('utf8'));print(p.name,'moved')
    else:print(p.name,'mid',mid)
p=C/'stg400_installed.jbeam';b=p.read_bytes();j=json.loads(b);g=j['stg400_installed']['flexbodies']
for f in sorted(C.glob('sg4_bayFuel*.dae')):
    if not any(x[0]==f.stem for x in g):g.append([f.stem,['barstow_engine']])
s=json.dumps(j,indent=1);p.write_bytes((s.replace('\n','\r\n') if b'\r\n' in b[:400] else s).encode('utf8'));print(len(g))
