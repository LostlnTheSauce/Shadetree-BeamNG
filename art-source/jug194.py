"""1.9.4: one kind of gas. The red jug says GAS where it said 100, in the lettering of signs160.py.
Run: ../render143/runtime/python.exe jug194.py"""
exec(open('parts160.py').read().split('@part')[0])
key='fuelJug210100'
kept=[]
for m,p,nn in read(key):
    # The old digits stand proud of the badge, 105 mm and more from the middle.
    text=(np.abs(p[:,:,1]).min(1)>104.9)&(p[:,:,2].min(1)>115)&(p[:,:,2].max(1)<215) if m=='epdm' else np.zeros(len(p),bool)
    if text.any():print('digits',int(text.sum()),p[text].reshape(-1,3).min(0).round(1),p[text].reshape(-1,3).max(0).round(1))
    kept.append((m,p[~text],nn[~text]))
for s in (-1,1):
    k=len(bm.verts);letters('GAS',0,0,0,70,'epdm',False,2,138,.012);bm.verts.ensure_lookup_table()
    R,U,N=V((-s,0,0)),V((0,0,1)),V((0,s,0));mid=V((0,107*s,161))
    for v in bm.verts[k:]:c=v.co.copy();v.co=mid+R*c.x+U*c.z-N*c.y
export(key,road=False,join=keep(kept))
