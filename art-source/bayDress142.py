"""Blender 5.3 via python3.13. Run after bayEngine090.py and native trim bakes.
Bay 2 needs individually parkable boots and a complete removable cleaner.
No copies of either are attached to the native car.
"""
from pathlib import Path
from collections import defaultdict

# Use the same Blender importer and COLLADA writer as the original blue set.
exec(Path("bayEngine090.py").read_text().split("for piece in ['base'")[0])

def shade():
    # Normal indices on the inherited vehicle skins don't always match
    # their position indices. Recompute from triangles, blending only across
    # shallow bends in one material, leaving rolled lips and pleats sharp.
    for stream in faces.values():
        normals_at = defaultdict(set)
        for i in range(0,len(stream),3):
            tri=stream[i:i+3]
            a,b,c=(V(verts[q]) for q in tri)
            n=tuple((b-a).cross(c-a).normalized())
            for q in tri:
                normals[q]=n
                normals_at[verts[q]].add(n)
        for q in stream:
            old=V(normals[q])
            similar=[V(n) for n in sorted(normals_at[verts[q]]) if old.dot(V(n))>.81]
            normals[q]=tuple(sum(similar,V((0,0,0))).normalized())

def compact(label):
    # Store one vertex for each actual split normal, not one per face corner.
    cache = {}
    for stream in faces.values():
        for j, i in enumerate(stream):
            stream[j] = cache.setdefault((verts[i], normals[i]), len(cache))
    verts[:], normals[:] = zip(*cache)
    assert max(max(stream) for stream in faces.values()) < 65536
    save(label)

# The native variants are deliberately offset on the vehicle to keep inactive
# skins from flickering through a camera fade. A single static cleaner needs
# the base, element and lid in direct contact. The wing nut stays independent.
for air, lid, lift in [(1,"lid",0.),(2, "lidChrome", -.002), (3, "lidOpen", -.002), (4, "lidBlack", .002)]:
    for piece, dz in [("base", 0.), ("filterOpen" if air==3 else "filter", -.002 if air==3 else 0.), (lid, lift)]:
        reuse(Path("mod/vehicles/barstow/sg4_"+piece+".dae"), Matrix.Diagonal((-1,-1,1)), V((0,-1.2,-.824+dz)))
    assert .347 < np.ptp(np.array(verts)[:,0]) < .358
    shade()
    compact("bayAir090" if air==1 else "bayAir142_"+str(air))

# Match the owner palettes in finish.lua. Each boot, crimp and socket stays
# in the original material. Smooth the 8.5 mm jacket independently of them.
for pose in ("bayLead090_", "bayPark090_"):
    for n in range(1,9):
        name=pose+str(n)
        reuse(out/("stg_"+name+".dae"),Matrix.Identity(3),V((0,0,0)))
        tube=faces["stg_paint3"]
        adjacent=defaultdict(lambda:V((0,0,0)))
        for i in tube:
            adjacent[verts[i]]+=V(normals[i])
        for i in tube:
            normals[i]=tuple(adjacent[verts[i]].normalized())
        positions,splits,indices=verts[:],normals[:],dict(faces)
        verts.clear(); normals.clear(); faces.clear()
        for paint in (1,2,4,6):
            verts.extend(positions)
            normals.extend(splits)
            for mat,stream in indices.items():
                faces["stg_paint"+str(paint) if mat=="stg_paint3" else mat]=stream[:]
            compact(name+"P"+str(paint))
