"""Split the original castings into serviceable bowls and exposed metering blocks."""
from pathlib import Path
sourceBowls=Path("underhood807.py").read_text()
exec(sourceBowls.split("hexhead(0,0,0,7.6)")[0].replace("(out/'main.materials.json').write_text(json.dumps(materials,indent=2))",""))
body=sourceBowls[sourceBowls.index("for model in ['carb'"):sourceBowls.index(' save(model)')]
start=body.index('  y=start+43')
end=body.index(' # Raised air')
bottom=body.index('  y=s*(94')
stop=body.index(' # Stamped')
loose=body[start:end]+body[bottom:stop]
exec(body[:start]+"""
  for dx,dz,rad in [(-22,37,6),(22,37,6),(0,56,10),(-54,29,4),(-54,70,4),(54,29,4),(54,70,4)]:
   pin('phosphate',rad+2,(dx,s*(start+20),dz),(dx,s*(start+22),dz),18)
   pin('oil',rad,(dx,s*(start+22),dz),(dx,s*(start+23),dz),18)
"""+body[end:body.rindex(' for s in ([1,-1]')]+body[stop:]+"""
 save(model+'Meter900')
 for s in ([1,-1] if four else [1]):
  start=51 if four else 41
"""+loose+"""
  save(model+'Bowl900'+str(1 if s==1 else 2))
""")
for x in [-22,22]:
 pin('plated',6,(x,0,0),(x,6,0),6)
 pin('oil',1.8,(x,6,0),(x,6.4,0),10)
 B('dark',x,6,0,10,.4,1)
save('jets900')
pin('brass',11,(0,0,0),(0,5,0),6)
pin('plated',8,(0,5,0),(0,8,0),16)
pin('dark',3,(0,8,0),(0,9,0))
save('pv900')

