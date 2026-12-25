"""Bake the driving copies from the same parts and mounts used by the workshop."""
from pathlib import Path
import json
native=Path("native400.py").read_text()
source=native[:native.index("    j={'stg400_installed'")]
source=source[:source.index("(out/'sg4.main.materials.json')")]+source[source.index("meshes=[]"):]
source=source.replace("step=.0001 if name.startswith","step=.0004 # if name.startswith")
ns={'__name__':'bake'}
source=source.replace('    scale=np.array([side,side,1])','''    if model=="hex105" and key in ("waterPump","timingCover","alt"):
        pos=pos[:,[0,2,1]]*[1,1,-1]
        nrm=nrm[:,[0,2,1]]*[1,1,-1]
    scale=np.array([side,side,1])''')
exec(source,ns)
add=ns['add']
for name in ('iron','dual','ironBright','dualBright'):
    add(name,name,0,0,-.108)
    for i in range(8):
        add(name,'hex105',-.136 if i<4 else .136,(i%4-1.5)*.137,-.084)
    add(name,'seat150'+name[:4])
add('dist','dist',0,-.315,-.118)
add('dist','collar150')
for name in ('coil','coil120'):
    add(name,name,.235,-.32,-.097)
    add(name,'coilFoot150')
for key,part,hardline in [('pump807','auxPump','pump'),('pumpSport807','auxFuel','pumpSport807')]:
    add(key,part,.18,.274,-.29)
    add(key,'pumpBracket120',.18,.274,-.29)
    for x in (.172,.244):add(key,'hex105',x,.34,-.253)
    add(key,hardline,.20,.362,.03)
for name in ('m4upperHose','m4lowerHose','m4starterCable','m4chargeCable'):add(name,name)
add('m4upperHose','necks150')
add('m4upperHose','bypass1501')
add('starter150','auxStarter',.185,-.222,-.392)
add('m4chargeCable','altStud150')
for k in ['bell1501','saddles150','loomPlug1501']:add('mounts150',k)
import re
add('alt','auxAlternator',-.226,.429,-.146)
add('alt','frontBracket1100')
src=Path('mod/lua/ge/extensions/shadetree/front1100.lua').read_text()
for key,body in zip(('timingCover','waterPump','alt'),re.findall(r'points=\{(.*?)\}\}',src,re.S)):
    for item in re.findall(r'\{([^}]+)\}',body+'}'):
        if key=='alt':add(key,'hex105',*map(float,item.split(',')))

add('alt','alt155')
add('sump','sumpLoose1100',0,0,-.49)
add('sump','sump155')
add('pump807','crimp155',.18,.274,-.29)
for name in ('iron','dual','ironBright','dualBright'):add(name,'web155'+name[:4])
for i,s in enumerate((-1,1),1):
 for j in range(1,4):add(f"head{i}_{j}",'head'+str(j),0,0,.004,s,s)
add("belt","belt",0,.36,-.21)
add("auxBelt","auxBelt")
add("auxSportBelt","auxSportBelt")
ns['emit']()
p=ns['out']/'stg400_installed.jbeam'
doc=json.loads(p.read_text())
groups=doc['stg400_installed']['flexbodies']
for row in ns['meshes']:
    if not any(m[0]==row[0] for m in groups):groups.append(row)
p.write_text(json.dumps(doc,indent=1))

