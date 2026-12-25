"""Automated 353 bank mesh checks, run from the mod root with Python and NumPy.

A positive gap is a conservative check, as an infinite cylinder contains
the shaft between the rocker and the lifter. tests/valve150.py separately
exercises the animated transforms and the interaction targets.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np

folder = Path('mod/art/shapes/shadetree_grant')
def triangles(name,bank):
    path = (Path('mod/vehicles/barstow') / ('sg4_' + name + '.dae') if bank
            else folder / ('stg_' + name + '.dae'))
    doc = ET.parse(path)
    v = np.fromstring(doc.find('.//{*}float_array').text, sep=' ').reshape(-1,3)
    groups = doc.findall('.//{*}triangles')
    idx = np.concatenate([np.fromstring(g.find('{*}p').text, dtype=int, sep=' ')[::2] for g in groups])
    p = v[idx].reshape(-1,3,3) * 1000
    if bank:
        # Reverse native400.add and casting035.tilt to check actual baked
        # triangles after material-by-material welding on both banks.
        sign = -1 if bank==1 else 1
        p = (p-[0,-1200,750])*[-sign,-sign,1]-[162.1,0,-216.9]
        p = p@np.array([[1,0,1],[0,np.sqrt(2),0],[-1,0,1]])/np.sqrt(2)-[0,0,4]
    return p

def clearance(mesh, start, end, radius):
    # Project each triangle normal to the shaft. A hit occurs if the origin
    # lies within a projected triangle, or any edge approaches within radius.
    u = end-start
    u /= np.linalg.norm(u)
    v = np.cross(u, [1.,0.,0.])
    v /= np.linalg.norm(v)
    w = np.cross(u, v)
    uv = (mesh-start) @ np.column_stack([v, w])
    window = np.all((uv.min(axis=1) < radius+2) & (uv.max(axis=1) > -radius-2), axis=1)
    a = uv[window]
    b = np.roll(a, -1, axis=1)
    cross = a[:,:,0]*b[:,:,1] - a[:,:,1]*b[:,:,0]
    inside = (cross.min(axis=1)>0) | (cross.max(axis=1)<0)
    if inside.any():
        return -radius
    edge = b-a
    t = -(a*edge).sum(axis=2) / np.maximum((edge*edge).sum(axis=2), 1e-14)
    closest = a + np.clip(t,0,1)[:,:,None]*edge
    return np.linalg.norm(closest,axis=2).min(initial=radius+2) - radius

def pocket_depth(mesh,y,z):
    # First hit of a ray perpendicular to the machined flange.
    a,b,c = mesh.transpose(1,0,2)
    u,v,w = (b-a)[:,1:],(c-a)[:,1:],[y,z]-a[:,1:]
    def cross(i,j):
        return i[:,0]*j[:,1]-i[:,1]*j[:,0]
    det = cross(u,v)
    det = np.where(np.abs(det)>1.e-6,det,np.nan)
    i,j = cross(w,v)/det,cross(u,w)/det
    depth = a[:,0]+i*(b-a)[:,0]+j*(c-a)[:,0]+106
    return depth[(i>=-1.e-6)&(j>=-1.e-6)&(i+j<=1.000001)].min(initial=np.inf)

def check(model,bank=0):
    mesh = triangles(model,bank)
    assert np.all(np.isfinite(mesh))
    # No back-facing triangles on the intake flange or guide rail.
    norm = np.cross(mesh[:,1]-mesh[:,0],mesh[:,2]-mesh[:,0])
    for a,value,sign in ((0,-106,-1),(0,-82,-1),(2,92,1)):
        mask = (np.abs(mesh[:,:,a]-value)<.001).all(axis=1)
        assert mask.any() and (norm[mask,a]*sign >= -1e-6).all(), (model,value)
    # Paired port lips overhang the valley, while the pushrod bays
    # are relieved on both sides of the centre crossover.
    pts = mesh.reshape(-1,3)
    lip = pts[pts[:,0]<-104]
    for sign in (-1,1):
        for lo,hi in ((80,134),(134,188),(233,276)):
            assert lip[(sign*lip[:,1]>=lo)&(sign*lip[:,1]<=hi),2].min() < 17
        for lo,hi in ((42,75),(198,215)):
            assert lip[(sign*lip[:,1]>=lo)&(sign*lip[:,1]<=hi),2].min() >= 49

    # The cam-side entrance lies behind the visible port mouth. Verify the
    # casting has real pockets and the bevel still lands on a continuous rim.
    for y in (-255,-164,-104,0,104,164,255):
        assert 6 < pocket_depth(mesh,y,45) < 12,(model,y)
        assert abs(pocket_depth(mesh,y,73)) < .01,(model,y)
    for y in (-290.5,-205.5,-68.5,68.5,205.5,290.5):
        assert 6 < pocket_depth(mesh,y,63) < 12,(model,y)
    check_sweep(model,mesh)

def check_sweep(model,mesh):
    guideGap = rodGap = 100.
    poses = 0
    for y in range(-238,239,68):
        # Both banks use exactly this DAE, mounted with a half turn on bank 1.
        # Preselect triangles near the lateral extent of the shaft and sleeve.
        nearby = mesh[(mesh[:,:,1].min(1) < y+25) & (mesh[:,:,1].max(1) > y-11)]
        cup = np.array([-119.501046,y+14.,-43.742972])
        pivot = np.array([-10.,y,162.])
        rest = pivot+[-25.,0.,-7.]
        guide = np.array([-62.398063,y+4.541343,95.5])
        guideGap = min(guideGap,clearance(nearby,guide,guide+(rest-cup),7.9))
        # Include an unrocked, partly assembled shaft and up to .630 inch
        # specified valve lift at the stock rocker ratio.
        for lift in np.linspace(0,.630*25.4/1.5,13):
            for ratio in (0,1.5,1.6,1.7):
                s = lift*ratio/38
                c = np.sqrt(1-s*s)
                socket = pivot + [-25*c-7*s,0.,25*s-7*c]
                foot = cup + [0.,0.,lift]
                rodGap = min(rodGap,clearance(nearby,foot,foot+(socket-foot if ratio else rest-cup),4.))
                poses += 1
    assert guideGap > .05 and rodGap > .2,(model,guideGap,rodGap)
    print(f"{model} passed {poses} rod poses, 8 sleeves. Min margin (max reported 2 mm), rod {rodGap:.3f}, sleeve {guideGap:.3f}")

for i in range(1,4):
    check('head'+str(i))
    for bank in (1,2):
        check(f'head{bank}_{i}',bank)


# Verify the angled casting, lower skirts and webs as a set on each bank.
# The original flat underside failed this check even at zero cam lift.
for family in ('iron','dual'):
    fixed = [triangles(group+family,0) for group in ('web155','seat150')]
    for name in (family,family+'Bright'):
        intake = triangles(name,0)
        p = intake.reshape(-1,3)
        # The edge of each 24 mm boss must support its captive washer.
        for side in (-1,1):
            for y in (-205.5,-68.5,68.5,205.5):
                r = np.hypot(p[:,0]-136*side,p[:,1]-y)
                assert np.any((abs(r-10.8)<.001)&(abs(p[:,2]-24)<.001)),(name,side,y)
        all_parts = np.concatenate([intake+[0,0,-108],*fixed])
        for bank in (1,2):
            sign = -1 if bank==1 else 1
            local = all_parts*[sign,sign,1]-[162.1,0,-216.9]
            local = local@np.array([[1,0,1],[0,np.sqrt(2),0],[-1,0,1]])/np.sqrt(2)-[0,0,4]
            check_sweep(f'{name} fitted {bank}',local)
            baked = triangles(name,bank)
            check_sweep(f'{name} baked {bank}',baked)
            # The driving model includes captive hardware. Check all four
            # per bank are centered above the newly machined washer seats.
            world = ((baked.reshape(-1,3)+[0,0,4])@np.array([[1,0,-1],[0,np.sqrt(2),0],[1,0,1]])/np.sqrt(2)
                     +[162.1,0,-216.9])
            for y in (-205.5,-68.5,68.5,205.5):
                r = np.hypot(world[:,0]-136,world[:,1]-y)
                cap = world[(r<10)&(world[:,2]>-76)]
                assert len(cap) and np.hypot(*(cap.mean(0)[:2]-[136,y])) < 1.,(name,bank,y)

