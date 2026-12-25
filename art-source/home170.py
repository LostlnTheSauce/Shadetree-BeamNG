from pathlib import Path
src=Path('project700.py').read_text()
exec(src.split('# wash station')[0])
src=Path("project700.py").read_text()
exec(src[src.index('for x in (-7.13'):src.index("save('bench700')")])
# Bake both fixtures in garage coordinates. Drawers and basin face +X.
for i,(x,y,z) in enumerate(verts):
 if x < -7.32:
  verts[i]=(-6.22+y+6,7.48-x-7.8,z)
 else:
  verts[i]=(-6.11+y+6,5.73-x-6,z)
 nx,ny,nz=normals[i]
 normals[i]=(ny,-nx,nz)
save('wash170')
exec(src[src.index('# Open-front office'):src.index('# Front fascia')])
tires=Path('running600.py').read_text()
exec(tires[tires.index('# Covered tire work'):].replace("emit('serviceBay')","save('r6serviceBay')"))
for x in [-.68,0,.68]:
 box('oak',x,0,.0,.14,1.10,.02)
 for y in (-.48,0,.48):box('wood',x,y,.02,.138,.138,.074)
 box('oak',x,0,.094,.14,1.10,.019)
for j in range(7):
 y=(j-3)*.162
 box('kraft' if j%3 else 'oak',0,y,.113,1.5,.128,.027)
 for x in (-.68,0,.68):
  for h in (-.03,.03):cyl('dark',.004,.14,.1407,x,y+h,7)
save('deliveryPallet170')
for opened in [False, True]:
 box('wood',0,0,0,.46,.38,.012)
 for s in (-1,1):
  box('kraft',s*.225,0,.012,.01,.38,.308)
  box('kraft',0,s*.185,.012,.44,.01,.308)
  box('oak',0,s*.191,.012,.054,.002,.308)
  box('ivory',.119*s,s*.192,.124,.159,.003,.142)
  for n in range(17):box('dark',s*(.065+.006*n),s*.194,.14,.001*(1+n%4),.002,.042)
  sign('ST',s*.12,s*.195,.22,.041,'dark',s==1)
 if opened:
  box('dark',0,0,.014,.439,.359,.03)
  for s in (-1,1):box('oak',s*.195,0,.312,.054,.36,.008)
 else:
  for s in (-1,1):box('kraft',s*.112,0,.316,.222,.377,.004)
  box('oak',0,0,.32,.054,.38,.001)
  box('paper',-.12,0,.32,.126,.164,.001)
  for j in range(8):box('dark',-.131,.05-.013*j,.321,.092-j%3*.015,.004,.001)
 save('deliveryBoxOpen170' if opened else 'deliveryBox170')

# Dash switch bracket with toggles facing the driver. Origin at rear of housing.
b('dark',0,-.04,0,.156,.082,.094)
b('ash',0,-.082,0,.152,.005,.088)
b('rubber',0,-.085,0,.144,.002,.082)
for s in (-1,1):
 b('dark',s*.069,-.026,.096,.012,.05,.145)
 b('ash',s*.063,.019,.166,.035,.15,.008)
 for z in [-.035,.035]:pipe('nickel',[(s*.068,-.085,z),(s*.068,-.088,z)],.003,6)
pipe('nickel',[(-.036,-.086,0),(-.036,-.102,0)],.016,20)
pipe('dark',[(-.036,-.102,0),(-.036,-.108,0)],.014,20)
b('ivory',-.036,-.109,.008,.002,.002,.01)
b('oxblood',.039,-.09,0,.032,.01,.045)
b('red',.039,-.098,.005,.023,.012,.028)
pipe('nickel',[(.061,-.086,.031),(.061,-.102,.031)],.006,10)
sign('N2O',0,-.086,-.029,.012)
save('dashSwitch170')
