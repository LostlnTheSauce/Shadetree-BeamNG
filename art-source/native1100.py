"""Rebake updated mounted pieces in the existing Barstow visibility groups."""
from pathlib import Path
import json,re
native=Path('native400.py').read_text()
ns={'__name__':'bake'}
# Retain 0.9 catalog meshes and instrument slots in the current vehicle.
source=native[:native.index("    j={'stg400_installed'")]
source=source.replace('    scale=np.array([side,side,1])','''    if model=="hex105" and key in ("waterPump","timingCover","alt"):
        pos=pos[:,[0,2,1]]*[1,1,-1]
        nrm=nrm[:,[0,2,1]]*[1,1,-1]
    scale=np.array([side,side,1])''')
source=source.replace('step=.0001 if name.startswith','step=.001 if name in ("iron","dual","ironBright","dualBright","timingCover","waterPump","alt","sump") else .0001 if name.startswith')
exec(source,ns)
add=ns['add']
for name in ('iron','dual','ironBright','dualBright'):
    add(name,name,0,0,-.108)
    for i in range(8): add(name,'hex105',-.15 if i<4 else .15,(i%4-1.5)*.137,-.084+(.002 if name.endswith('Bright') else 0))
add('sump','sumpLoose1100',0,0,-.49)
add('waterPump','waterPump',0,.36,-.21)
add('timingCover','timingCover',0,.314,-.21)
add('alt','auxAlternator',-.226,.429,-.146)
add('alt','frontBracket1100')
src=Path('mod/lua/ge/extensions/shadetree/front1100.lua').read_text()
for key,body in zip(('timingCover','waterPump','alt'),re.findall(r'points=\{(.*?)\}\}',src,re.S)):
    for item in re.findall(r'\{([^}]+)\}',body+'}'):
        add(key,'hex105',*map(float,item.split(',')))
for bank,s in enumerate((-1,1),1):
    for style in range(1,5):
        for c in range(1,2 if style==3 else 7):
            k=f"v{bank}_{style}_{c}"
            m='coverChrome' if style==3 else 'cover'+('' if style==2 else 'S'+str(style))+'P'+str(c)
            add(k,m,0,0,.097,s,s)
            for i in range(4):
                height={1:.1,4:.127}.get(style,.102)
                dz=.002 if style==3 else (c-3)*.0016
                add(k,'lidBolt1100',s*(-1 if i%2==0 else 1)*(.052 if style in (1,4) else .055),-.145 if i<2 else .145,.097+height+dz,s,s)
ns['emit']()

