"""Localized patina projected onto our own four cover stampings with Blender.
Compare used SBC tin, https://www.ebay.com/itm/116352011761 and Fel-Pro leak checklist.
Millimetres here, metres in BeamNG. No copied surface or textures.
"""
from pathlib import Path
exec(Path("condition080.py").read_text().split("if __name__")[0])
from mathutils.bvhtree import BVHTree
import random
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
for style,label in enumerate(["coverS1P1","coverP1","coverChrome","coverS4P1"],1):
    shell=next(t for k,t,n in stock(label) if k in ["paint1","chrome"])
    tree=BVHTree.FromPolygons(shell.reshape(-1,3).tolist(),np.arange(len(shell)*3).reshape(-1,3).tolist(),all_triangles=True)
    for bank in (1,2):
        rng=random.Random(98474+bank)
        rand=rng.uniform
        def chip(o,n,u,v,w,h,mat,layer=0):
            start=o+n*175
            def project(p):
                x,normal,_,_=tree.ray_cast(p,-n,185)
                if x is None or abs(normal.dot(n))<.5:return
                return x+n*(.50+layer*.17)
            def point(i):
                t=2*pi*i/13
                rr=rand(.66,1.24)
                return project(start+rr*(u*w*cos(t)+v*h*sin(t)))
            mid=project(start)
            if mid is None:return
            pts=[point(i) for i in range(13)]
            if any(p is None or abs((p-mid).dot(n))>1.1 for p in pts):return
            hub=bm.verts.new(mid)
            pts=[bm.verts.new(p) for p in pts]
            for a,b in zip(pts,pts[1:]+pts[:1]):
                f=bm.faces.new((hub,a,b))
                f.material_index=mi(mat)
                f.normal_update()
                if f.normal.dot(n)<0:f.normal_flip()
        # Oily halo under the fill and breather seals. Feather to dry islands.
        for y in (-216,216):
            for i in range(16):
                t=rand(0,2*pi)
                rad=rand(23,34)
                chip(X*(cos(t)*rad)+Y*(y+sin(t)*rad),Z,X,Y,rand(3,8),rand(4,12),'512_wet' if i%4 else '512_soot',i%3)
        # Surface loss nearest the hem and at socket contact.
        for side in (-1,1):
            for y in (-145,145):
                for i in range(7):
                    chip(X*(side*rand(34,50))+Y*(y+rand(-19,19)),Z,X,Y,rand(1,4),rand(2,8),'512_oxidized' if style!=3 else 'phosphate',i%2)
            for i in range(9):
                y=rand(-270,270)
                z=rand(12,60)
                for j in range(6):
                    p=Y*(y+rand(-15,15))+Z*(z+rand(-4,4))
                    w,h=rand(3,14),rand(1,6)
                    chip(p,X*side,Y,Z,w,h,'512_oxidized' if style!=3 else 'phosphate',j%2)
                    if j%2:chip(p,X*side,Y,Z,w*.6,h*.55,'512_soot',3)
        emit(f'cond080Tin{style}_{bank}')
        print(built[-1])

