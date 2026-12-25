"""Folded moving blanket for parts in the trunk. Blender, dimensions in metres."""
from pathlib import Path
exec(Path('stand062.py').read_text().split('# Welded rails')[0])
# A 40 x 50 moving pad folded across the short side, corners tucked at the sides.
# Narrow recessed seams and diamond quilting use the existing matte textiles.
xs=[-.58,-.57]+[i*.035 for i in range(-16,17)]+[.57,.58]
ys=[-.255,-.244]+[j*.03 for j in range(-8,9)]+[.244,.255]
m,n=len(xs)-1,len(ys)-1
def point(i,j):
    x,y=xs[i],ys[j]
    r=(abs(x)/.58)**9
    edge=(abs(y)/.255)**8
    arc=.008*r*(1+sin(27*y))+.004*edge*(1+cos(27*x+2*y))
    # Quilted chevron channels pressed flat under the weight of the castings.
    seam=(i+abs(j-n//2))%4
    rise=.0015 if i in (0,m) or j in (0,n) else (.0038 if seam==2 else .002 if seam else -.001)
    return Vector((x*(1-.022*edge*r)+.004*sin(y*8),y*(1-.055*edge*r)+.004*sin(x*14),arc+.010+rise))
def face(vs,k):
    bm.faces.new(vs).material_index=material(k)
grid={(i,j):bm.verts.new(point(i,j)) for i in range(m+1) for j in range(n+1)}
for i in range(m):
    for j in range(n):
        vs=[grid[i,j],grid[i+1,j],grid[i+1,j+1],grid[i,j+1]]
        if j<n//2:vs.append(vs.pop(0))
        k='slate' if i in (0,m-1) or j in (0,n-1) else 'denim'
        face(vs[:3],k)
        face([vs[0],vs[2],vs[3]],k)
edge=([grid[i,0] for i in range(m)]+[grid[m,j] for j in range(n)]+
      [grid[i,n] for i in range(m,0,-1)]+[grid[0,j] for j in range(n,0,-1)])
prev=edge
for zd,wide,k in [(.004,1.004,'slate'),(.007,1,'epdm'),(.011,1.003,'slate')]:
    nxt=[bm.verts.new((p.co.x*wide,p.co.y*wide,p.co.z-zd)) for p in edge]
    for i in range(len(edge)):
        face([prev[i-1],nxt[i-1],nxt[i],prev[i]],k)
    prev=nxt
# Small sewn care label on the front binding.
box('slate',(-.48,-.231,.016),(.065,.04,.002))
for y in (-.225,-.233,-.241):
    box('epdm',(-.48,y,.0174),(.046,.002,.0008))
obj=finish('saleBlanket080')
print('Blanket triangles',len(obj.data.polygons))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path('saleBlanket080.blend').resolve()))
