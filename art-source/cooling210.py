"""353 coolant circuit, in mm. One accessible captive screw per connection.
Run after the legacy casting and trim generators for both workshop and road.
Finish with thermostat142.py and regenerate bounds and previews to keep the current neck and hose routing."""
from pathlib import Path
import re
exec(Path('art120.py').read_text().split("cast('steel807',-57")[0])
# Use the same casting and mounting bolts. The new inlet exits on the lower
# radiator side, behind the accessory belt, with a straight hose register.
front=Path('front1100.py').read_text()
exec(front[front.index('def axial'):front.index('# Drawn-steel')])
exec(front[front.index('# Water jacket'):front.index('# Reinforced coolant')])
T(iron,21,[(-36,5,-20),(-83,1,-59),(-149,-15,-96),(-157,-8,-118),(-157,14,-118)],24,2)
def nipple(x,y,z,r,length):
 pin('steel807',r+4,(x,y-5,z),(x,y+4,z),28)
 pin('alloy',r,(x,y+3,z),(x,y+length,z),28)
 pin('zinc',r+1.45,(x,y+length-5,z),(x,y+length-1,z),28)
 pin('dark',r-3,(x,y+length,z),(x,y+length+.5,z),24)
nipple(-157,12,-118,17,36)
# Intake on the suction side of the pump, clear of the RH bolt and pulley.
T(iron,15,[(77,1,-5),(94,3,15),(106,22,30),(109,45,37)],24,2)
pin('steel807',16,(109,41,37),(109,48,37),24)
pin('alloy',11,(109,16,37),(109,43,37),24)
pin('zinc',12,(109,18,37),(109,22,37),24)
pin('dark',8,(109,15.6,37),(109,17,37),20)
exec(front[front.index('axial(iron,0,0'):front.index("save('waterPump')")])
save('waterPump')

# Keep inlet curve to water neck on all four intake castings. Two separate
# outlet tubes give the small bypass and the upper hose distinct roots.
housing=Path('dress111.py').read_text()
for typ in [1,2]:
 metal='aluminium111' if typ==1 else 'satin111'
 exec('\n'.join(line[4:] for line in housing[housing.index('    T(metal,18,[(0,0,0)'):housing.index('    pin(metal,15,(0,0,0)')].splitlines()))
 T(metal,19,[(0,0,-6),(0,9,9),(0,24,16)],24,2)
 nipple(0,22,16,16,36)
 save('m4thermostat'+str(typ))

# EPDM cuffs and rolled stainless band. Side slots follow the circumference,
# with a raised screw bridge and a contrasting straight screwdriver slot.
def band(x,y,z,r):
 def ring(k,radius,a,b):
  pin(k,radius,(x,y+a,z),(x,y+b,z),32)
 ring('epdm',r+.6,-10,10)
 ring('phosphate',r+1,-6.8,6.8)
 ring('zinc',r+1.9,-6,6)
 for j in [-1,1]:
  ring('alloy',r+2.15,5*j-.7,5*j+.7)
  for i in range(7):
   a=(.65 if r>15 else .87)+i*3.55/r
   dx=j*(r+1.8)*sin(a)
   dz=(r+1.8)*cos(a)
   pin('phosphate',.82,(x+dx,y-3.6,z+dz),(x+dx,y+3.6,z+dz),6)
 cast('steel807',x,y,z+r-1,23,14,8,3)
 pin('alloy',5,(x-13,y,z+r+4),(x+13,y,z+r+4),16)
 C('steel807',6.4,z+r+5,z+r+7,x,y,16)
 C('zinc',5.7,z+r+7,z+r+9.7,x,y,6)
 B('dark',x,y,z+r+9.7,9.4,1.75,.6)
def mouth(x,y,z,r):
 pin('phosphate',r,(x,y-1,z),(x,y,z),28)
 pin('dark',r-4,(x,y,z),(x,y+.6,z),24)
def neck(x,z):
 pin('agedIron',25,(x,615,z),(x,639,z),32)
 pin('steel807',22,(x,613,z),(x,618,z),32)
 pin('alloy',16,(x,580,z),(x,615,z),32)
 pin('zinc',17.6,(x,583,z),(x,589,z),32)
 pin('dark',13,(x,579.5,z),(x,581,z),28)
for x,z in [(250,-145),(-238,-439)]:neck(x,z)
save('necks150')
for on in (False,True):
 for high,x,z,route in [
   (True,250,-145,[(60,318,-96),(60,353,-96),(49,372,-38),(43,398,21),(65,450,34),(151,465,30),(211,470,-6)]),
   (False,-238,-439,[(-157,378,-328),(-157,409,-328),(-189,430,-352),(-227,449,-384)])]:
  a=x if on else x+(44 if high else -42)
  b=598 if on else 537
  c=z if on else z+(52 if high else 111)
  if high:route+=[(a,473,c*.64),(a,492,c)]
  else:route+=[(a,466,c)]
  T('epdm',20,route+[(a,b-(57 if on else 27),c),(a,b+14,c)],24,2)
  u,v,w=route[0]
  band(u,v+13,w,20)
  band(a,b,c,20)
  if not on:mouth(a,b+14,c,20)
  save(('m4upperHose' if high else 'm4lowerHose')+('' if on else 'Free150'))
 # Branch off the intake water neck, upstream of the removable thermostat.
 T('aluminium111',13,[(20,223,-41),(72,238,-51),(109,252,-91),(109,275,-91)],24,2)
 nipple(109,274,-91,10,27)
 x,y,z=(109,391,-173) if on else (150,359,-141)
 T('epdm',14,[(109,279,-91),(109,309,-91),(x,331,-105),(x,335,z),(x,y+11,z)],24,2)
 band(109,290,-91,14)
 band(x,y,z,14)
 if not on:mouth(x,y+11,z,14)
 save('bypass150'+str(int(on)))

# Replicate the mounted pump bolts, in the existing vehicle frame.
bake=Path("native1100.py").read_text()
code=bake[:bake.index("for name in ('iron'")]
code=code.replace("step=.001 if name", "step=.0002 # if name")
exec(code.replace("exec(source,ns)","exec('\\n'.join(line for line in source.splitlines() if not line.startswith(\"(out/'sg4.main.materials.json')\")),ns)"))
add('waterPump','waterPump',0,.36,-.21)
body=Path('mod/lua/ge/extensions/shadetree/front1100.lua').read_text().split('pump={stem=')[1].split('points={{')[1].split('}}')[0]
for point in body.split('},{'):add('waterPump','hex105',*map(float,point.split(',')))
keys=['m4upperHose','m4lowerHose','necks150','bypass1501','bypass1500','m4upperHoseFree150','m4lowerHoseFree150']
for k in keys:add(k,k)
for k in ['m4thermostat1','m4thermostat2']:add(k,k,.060,.290,-.112)
ns['emit']()
bounds=Path('mod/lua/ge/extensions/shadetree/bounds1000.lua')
data=bounds.read_text()
for key in keys+['waterPump','m4thermostat1','m4thermostat2']:
 p=ET.parse(out/('stg_'+key+'.dae'))
 v=np.fromstring(p.find('.//{*}float_array').text,sep=' ').reshape(-1,3)
 a,b=v.min(axis=0),v.max(axis=0)
 sizes=[*((a+b)*.5)[:2],a[2],*(b-a)]
 row=','.join(f'{k}={round(float(v),4)}' for k,v in zip('xyzwlh',sizes))
 data,n=re.subn(r'\["'+key+r'"\]=\{[^}]+\}', '["'+key+'"]={'+row+'}', data)
 assert n==1
bounds.write_text(data,newline='\n')
