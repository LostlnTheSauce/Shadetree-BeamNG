"""Alder's service island in the native commercial shed. Keep lanes unobstructed."""
from pathlib import Path
import textwrap
from random import Random
rng=Random(130)
exec(Path("project700.py").read_text().split("# wash station")[0])
printword=sign
f=Path("garage1000.py").read_text().replace('(.18,.69,1.20,1.71,2.22)','(.18,.69,1.04,1.39)').replace('.04,2.22)', '.04,1.42)').replace('range(15)','range(10)')
# The board rests on the bench uprights, with a short task light above it.
f=f.replace('7.25,1.09,2.66,.08,1.18','7.25,.93,2.66,.08,.77').replace('range(13):box','range(7):box').replace('1.19+.077*j','1.04+.077*j')
for x in (-.39,2.17):box('slate',x,7.24,.02,.065,.082,1.68)
exec(f[f.index("# Empty wall shelving"):f.index("for x in (-1.65")])
exec(f[f.index("# Assembly bench"):f.index("# Tool chest")])
def shift(start,dx,dy):
 for i in range(start,len(verts)):
  x,y,z=verts[i];verts[i]=(x+dx,y+dy,z)
sign=printword
idx=len(verts)
notes=Path('alder805.py').read_text()
exec(notes[notes.index('# Letter,'):notes.index('for s in [-1,1]:')])
# Rotate the letter and the book markings onto the map workbench.
for i in range(idx,len(verts)):
 x,y,z=verts[i]
 verts[i]=(6.46+y-3.60,5.23+1.41-x,z-.028)
 a,b1,c=normals[i]
 normals[i]=(b1,-a,c)
# Open drive aisle. Bay lights hung from the native warehouse roof.
for s in [-1,1]:
 b('faded',s*1.25,-.74,.015,.038,7.18,.004)
 for y in [-3.63,2.91]:b('faded',s*1.01,y,.015,.50,.042,.004)
for y in (-1.47,2.36,4.13):
 for x in [-1.21,1.21]:
  for side in (-.72,.72): b('dark',x+side,y,4.97,.012,.012,3.2)
  b('ash',x,y,3.355,1.82,.24,.094)
  b('slate',x,y,3.303,1.74,.15,.014)
# Leave both sides of the car open. Two fixed runs of unfinished hardwood.
def top171(x,first,last,width,height):
 # Eased edges catch the light without raising the bench's placement plane.
 # Use the same timber and a narrow shadow line under the lip on both runs.
 for j,tint in enumerate(('grain','oak','grain','oak','grain')):
  cx=x+(j-2)*width/5
  half=width/10-.00065
  def layer(h,r):
   return [(cx+s*(half-r),y,h) for s,y in
           ((-1,first+r),(1,first+r),(1,last-r),(-1,last-r))]
  base=layer(height-.045,.002)
  top=layer(height,.0017)
  tri(tint,base[2],base[1],base[0])
  tri(tint,base[3],base[2],base[0])
  tri(tint,top[0],top[1],top[2])
  tri(tint,top[0],top[2],top[3])
  old=base
  for new in (layer(height-.043,0),layer(height-.0017,0),top):
   for i in range(4):
    tri(tint,old[i-1],old[i],new[i])
    tri(tint,old[i-1],new[i],new[i-1])
   old=new
 box('dark',x,(first+last)*.5,height-.052,width-.048,last-first-.05,.008)
def trestle240(x,first,last,width,height):
 length=last-first
 y=(last+first)/2
 for s in [-1,1]:
  b('slate',x+s*(width/2-.069),y,height-.079,.036,length-.15,.068)
 for j in range(5):
  a=first+.10+(length-.20)*j/4
  for s in [-1,1]:
   u=x+s*(width/2-.07)
   box('slate',u,a,.012,.045,.045,height-.063)
   box('rubber',u,a,.003,.058,.058,.024)
  b('slate',x,a,height-.07,width-.09,.04,.046)
  b('slate',x,a,.196,width-.12,.032,.04)
top171(-4.78,-1.25,4.20,1.20,.84)
trestle240(-4.78,-1.25,4.20,1.20,.84)
# Mats at the tool seats. Keep the drain pan on a low shelf.
box('wood',-4.78,-.69,.84,1.20,.96,.05)
box('slate',-4.78,.05,.108,.68,.49,.039)
box('wood',-4.78,1.14,.84,.80,1.63,.081)
box('rubber',-4.78,1.14,.921,.80,1.63,.008)
box('rubber',-4.78,3.77,.84,.74,.64,.005)
top171(4.46,-3.65,3.09,1,.90)
# Flush ribbed inlays separate intake and carb work from the landing area.
# Keep every part at the existing 900 mm datum and the aisle completely free.
for y,length in [(-.27,1.17),(1.316,1.946)]:
 box('rubber',4.46,y,.9003,.878,length,.0013)
 for s in (-1,1):
  box('dark',4.46+s*.424,y,.9015,.012,length-.014,.001)
  box('dark',4.46,y+s*(length/2-.016),.9015,.838,.012,.001)
 for j in range(9):
  box('slate',4.46,y+.033*(j-4),.9017,.61,.002,.0007)
# A small flush rule on the carpenter's edge. No new object to collide with.
for j in range(101):
 y=.35+.01*j
 end=3.972+(.031 if j%10==0 else .021 if j%5==0 else .011)
 a,b0,c,d=(3.972,y,.9004),(end,y,.9004),(end,y+.0015,.9004),(3.972,y+.0015,.9004)
 tri('dark',a,b0,c)
 tri('dark',a,c,d)
# Small rocker switch on a post at the end of the bench.
b('slate',4.19,-3.635,1.245,.13,.045,.69)
b('dark',4.19,-3.595,1.48,.12,.035,.21)
for x in [-.32,3.75]:
 for a in [-1,1]:b('faded',x+a*1.35,19.2,.015,.048,5.3,.002)
# Enamel vise and tray numbers, readable from either side of the motor.
for i in range(8):
 x=1.01+i*.15
 b('blue',x,6.753,.962,.078,.009,.044)
 sign(str(i+1),x,6.746,.962,.029,'ivory')
for i in range(2):
 x=-.106
 b("dark",x,6.54+.32*i,.972,.12,.03,.072)
 sign("B"+str(i+1),x,6.52+.32*i,.97,.037,'ivory')
# Main and rod caps sit in the same row, so number each and group by color.
for n,x0,dx,tint in [(5,2.52,.21,'blue'),(8,3.61,.148,'oxblood')]:
 for i in range(1,n+1):
  x=x0+dx*i
  b(tint,x,6.605,1.014,.104,.012,.05)
  sign(("M" if n==5 else "R")+str(i),x,6.595,1.014,.03,'ivory')
save("warehouse130")
# Only used if the built-in long steel bench cannot be loaded. Inset the
# trestles to stay within the existing collision shell and support the planks.
trestle240(4.51,-3.65,3.09,.88,.90)
save("trestle240")
g=Path('shop130.py').read_text().replace('(.18,.69,1.20,1.71,2.22)','(.18,.69,1.04,1.39)')
g=g.replace('2.245','1.685').replace('2.275','1.715')
g=g[:g.index(' for k in range(9):')]+g[g.index('for x in (-.38'): ]
exec(g[g.index('# Stand and machine'):g.index('# Wall placards')])
save('shedTrim130')
# Collision follows equipment, never a whole room-sized bounding box.
def block(x,y,w,d,h):box('dark',x,y,.012,w,d,h)
# Continuous walking blockers, including the spaces between shelf boards.
# Part placement still uses the individual tier surfaces in bay1000.
for x in (-1.85,3.73):
 block(x,6.97,2.39,.65,1.44)
 # Seal the narrow gap at the bench end under the worktop.
 block(x+(.5 if x<0 else -.5)*2.53,6.89,.21,.49,.92)
for a in [(.89,6.71,2.73,.81,.919),(-6.11,5.73,.95,2.43,.9075),(-6.22,7.48,.63,.84,.929),(-4.78,1.475,1.18,5.44,.824),(4.51,-.28,.88,6.73,.884),(-4.92,-4.92,.86,2,.78)]:
 block(*a)
save("walls130")


# Dedicated collision detail, with a tiny render detail under the floor.
import json, re
from xml.etree import ElementTree
folder=Path("mod/art/shapes/shadetree_grant")
materials=folder/"main.materials.json"
mat=json.loads(materials.read_text())
for key in ("dark","oak"): mat.pop('stg_collision130_'+key,None)
materials.write_text(json.dumps(mat,indent=2))
for name in ("walls130","bench901","door901"):
 p=folder/("stg_"+name+".dae")
 raw=p.read_text().replace("stg_collision130_","stg_")
 if 'Colmesh-1' in raw: continue
 old=re.search(r'<node .*?</node>',raw).group()
 coll=old.replace('id="stg_'+name+'" name="stg_'+name+'"','id="Colmesh-1" name="Colmesh-1"')
 visible='<node id="datum_a100" name="datum_a100" type="NODE"><instance_geometry url="#datum_a100_mesh"><bind_material><technique_common><instance_material symbol="stg_dark" target="#stg_dark_mat"/></technique_common></bind_material></instance_geometry></node>'
 geom='<geometry id="datum_a100_mesh" name="datum_a100"><mesh><source id="datum_pos"><float_array id="datum_arr" count="9">0 0 -0.075 0.025 0 -0.075 0 0.025 -0.075</float_array><technique_common><accessor source="#datum_arr" count="3" stride="3"><param name="X" type="float"/><param name="Y" type="float"/><param name="Z" type="float"/></accessor></technique_common></source><vertices id="datum_v"><input semantic="POSITION" source="#datum_pos"/></vertices><triangles material="stg_dark" count="1"><input semantic="VERTEX" source="#datum_v" offset="0"/><p>0 1 2</p></triangles></mesh></geometry>'
 raw=raw.replace('</library_geometries>',geom+'</library_geometries>').replace(old,'<node id="base00" name="base00" type="NODE"><node id="start01" name="start01" type="NODE">'+coll+visible+'</node></node>')
 ElementTree.fromstring(raw)
 p.write_text(raw)
