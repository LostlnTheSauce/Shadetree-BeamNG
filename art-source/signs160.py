"""Real lettering in place of the 3x5 block letters, 1.6.0.
Reads each sign out of the mesh itself: equal boxes on one face, snapped to a grid
and matched against the block font. Anything that does not decode is left alone."""
exec(open('parts160.py').read().split('@part')[0])
import subprocess,tempfile,re as _re
src=open('project700.py',encoding='utf8').read();g=_re.search(r"glyph=(dict\(zip\(.*?\]\)\))",src,_re.S)[1];glyph=eval(g)
code={''.join(f'{int(c):03b}' for c in v):k for k,v in glyph.items() if k!=' '}
# the 5x7 fonts of garage.py, garage200.py, decor500.py and pack141.py
big={}
def learn(d):
    for k,v in d.items():
        if k==' ' or len(v)!=7:continue
        big[''.join(f'{(int(r,2) if isinstance(r,str) else r):05b}' for r in v)]=k
t=open('garage.py',encoding='utf8').read();learn(eval(_re.search(r"glyphs=(\{.*?\})",t,_re.S)[1]))
for f,n in (('garage200.py','alphabet'),('decor500.py',r'\w+')):
    for m in _re.finditer(n+r"\s*=\s*(\{'?.*?\})",open(f,encoding='utf8').read(),_re.S):
        try:learn(eval(m[1]))
        except Exception:pass
t=open('pack141.py',encoding='utf8').read();learn(eval(_re.search(r" font=(\{.*?\})",t,_re.S)[1]))
code.update({v:k for k,v in eval(_re.search(r"characters=(\{.*?\})",open('fuel210.py',encoding='utf8').read())[1]).items()})
def joined(F):
    """Single letters on one line become one word, so they share a height."""
    one=[f for f in F if len(f[1])==1]
    for i,f in enumerate(one):
        # A, Y, 0 and friends read both ways: take the side from a neighbour that does not
        if f[1] in 'AHIMOTUVWXY08':
            near=[g for g in one if g[1] not in 'AHIMOTUVWXY08' and abs((g[2]-f[2]).dot(f[4]))<1 and abs((g[2]-f[2]).dot(f[5]))<1]
            if near:g=min(near,key=lambda g:(g[2]-f[2]).length);one[i]=(*f[:3],g[3],f[4],g[5],*f[6:])
    out=[f for f in F if len(f[1])>1]
    while one:
        a=one.pop();line=[a]
        for b in one[:]:
            q=b[2]-a[2]
            if (b[3]-a[3]).length<.1 and (b[4]-a[4]).length<.1 and abs(q.dot(a[4]))<1 and abs(q.dot(a[5]))<1 and abs(b[6]-a[6])<1 and abs(q.dot(a[3]))<6*a[7]:line.append(b);one.remove(b)
        line.sort(key=lambda f:f[2].dot(a[3]));u,v=line[0],line[-1]
        out.append((sum((f[0] for f in line),[]),''.join(f[1] for f in line),(u[2]+v[2])/2,a[3],a[4],a[5],a[6],(v[2]-u[2]).dot(a[3])+u[7],a[8]))
    return out
FONT=((5,3,code),(7,5,big))
def step(c,size):
    d=np.diff(np.unique(c.round(1)));d=d[(d>.85*size)&(d<1.1*size)];return float(np.median(d)) if len(d) else size/1.015
_was=Path(tempfile.mkdtemp())
def before(key):
    f=_was/f'stg_{key}.dae';f.write_bytes(subprocess.check_output(['git','show',f'4d9e191:mod/art/shapes/shadetree_grant/stg_{key}.dae']));return read(key,_was)
def signs(p):
    """[(triangle indices, text, centre, right, up, step, depth)]"""
    boxes=[];i=0
    while i+12<=len(p):
        q=p[i:i+12].reshape(-1,3);u=np.unique(q.round(2),axis=0)
        if len(u)==8 and all(len(np.unique(u[:,a]))==2 for a in range(3)):boxes.append((i,(q.min(0)+q.max(0))/2,q.max(0)-q.min(0)));i+=12
        else:i+=1
    groups={}
    for b in boxes:
        for a in range(3):
            o=[k for k in range(3) if k!=a];u,w=b[2][o[0]],b[2][o[1]]
            if .5<u/w<2 and b[2][a]<=min(u,w)*3+14:groups.setdefault((a,round(b[1][a]/2),round(u/1.2),round(w/1.2),round(b[2][a])),[]).append(b)
    found=[];used=set()
    for (a,*_),bs in groups.items():
        o=[k for k in range(3) if k!=a];bs=[b for b in bs if b[0] not in used]
        if len(bs)<5:continue
        C=np.array([b[1] for b in bs]);Z_=np.median([b[2] for b in bs],axis=0)
        for ua in ([2] if a!=2 else o):
            ra=[k for k in o if k!=ua][0];sr,su=step(C[:,ra],Z_[ra]),step(C[:,ua],Z_[ua])
            # whole words first, then letters that were spaced off the grid
            for H,Wd,table,gap in [(*f,2*f[1]+3.2) for f in FONT]+[(*f,1.6) for f in FONT[::-1]]:
                left=set(i for i in range(len(bs)) if bs[i][0] not in used)
                while left:
                    todo=[left.pop()];cl=list(todo)
                    while todo:
                        c=C[todo.pop()];near=[j for j in left if abs(C[j][ua]-c[ua])<(H-.7)*su and abs(C[j][ra]-c[ra])<gap*sr]
                        for j in near:left.discard(j)
                        todo+=near;cl+=near
                    q=C[cl];v0=q[:,ua].min()
                    if abs((q[:,ua].max()-v0)/su-(H-1))>.2:continue
                    hit=None
                    for us in ((1,) if a!=2 else (1,-1)):
                        for rs in (1,-1):
                            r=(q[:,ra]-(q[:,ra].min() if rs>0 else q[:,ra].max()))*rs/sr;t=((q[:,ua].max()-q[:,ua]) if us>0 else (q[:,ua]-v0))/su
                            if max(abs(r-r.round()).max(),abs(t-t.round()).max())>.25:continue
                            for lead in range(Wd-1):
                                grid={(int(x),int(y)) for x,y in zip(t.round(),r.round()+lead)};w=max(y for _,y in grid);P_=Wd+1;word=''
                                for c in range(w//P_+1):
                                    bits=''.join('1' if (y,P_*c+x) in grid else '0' for y in range(H) for x in range(Wd))
                                    k=' ' if '1' not in bits else table.get(bits)
                                    if k is None or any((y,P_*c+Wd) in grid for y in range(H)):word=None;break
                                    word+=k
                                if word:break
                            if not word:continue
                            R=V((0,0,0));R[ra]=rs;Uv=V((0,0,0));Uv[ua]=us;n=R.cross(Uv)
                            if a==2 and n.z<0:continue
                            mid=V(q.mean(0));x0=q[:,ra].min() if rs>0 else q[:,ra].max();mid[ra]=x0+rs*sr*(-lead+(P_*len(word)-2)/2);mid[ua]=(q[:,ua].max()+v0)/2
                            hit=([bs[i][0] for i in cl],word,mid,R,Uv,n,H*su,(P_*len(word)-1)*sr,float(np.median([bs[i][2][a] for i in cl])));break
                        if hit:break
                    if hit and gap<2 and len(cl)<6:hit=None
                    if hit:found.append(hit);used|=set(hit[0])
    return found
total=0
for key in sys.argv[1:]:
    kept=[];log=[]
    for m,p,nn in before(key):
        F=joined(signs(p));drop=np.zeros(len(p),bool)
        for idx,word,mid,R,Uv,n,h,w,d in F:
            for i in idx:drop[i:i+12]=True
            small=h<60;d0=d;d=min(d,h*.22) if h<40 else d;mid-=n*((d0-d)/2);k=len(bm.verts);letters(word,0,0,0,h,m,False,d,w*1.02,.012 if small else .03);bm.verts.ensure_lookup_table()
            for v in bm.verts[k:]:c=v.co.copy();v.co=mid+R*c.x+Uv*c.z-n*(c.y+d/2)
            log.append(word)
        if key=='timing500' and m=='blue':
            # the header lettering ran up behind the roof trim: fit it to the open panel
            c=p.mean(1);k=(c[:,1]>-1012)&(c[:,1]<-1002)&(c[:,2]>2335);q=p[k];q=np.stack([-16+(q[:,:,0]+16)*.42,q[:,:,1],2346+(q[:,:,2]-2340)*.42],-1);p=p.copy();p[k]=q;log.append('header')
        if (~drop).any():kept.append((m,p[~drop],nn[~drop]))
    if not log:print(key,'no block letters');materials.clear();continue
    print(key,log);export(key,road=False,join=keep(kept));total+=1
print(total,'models')
