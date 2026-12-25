from pathlib import Path
exec(Path('project700.py').read_text().split('# wash station')[0])
# Powder-coat relay enclosure, fins and limiter dial, local to engine.
b('dark',.32,-.52,-.043,.167,.102,.028)
b('red',.32,-.52,-.011,.148,.088,.041)
for i in range(11):b('oxblood',.258+.007*i,-.52,.014,.004,.079,.013)
cyl('rubber',.026,.01,.018,.359,-.52,24)
cyl('nickel',.017,.018,.027,.359,-.52,16)
b('dark',.359,-.517,.028,.002,.024,.001)
for s in [-1,1]:
 for j in [-1,1]:cyl('nickel',.005,-.031,-.022,.32+s*.078,-.52+j*.042,6)
for i in range(2):pipe('red' if i else 'rubber',[(.248,-.51+i*.017,-.014),(.218,-.51+i*.017,-.014),(.215,-.422+i*.024,-.098),(.23,-.329,-.084)],.004)
save("revbox900")
b('dark',0,0,0,.149,.101,.231)
b('ivory',0,.051,0,.136,.018,.214)
b('rubber',0,.067,0,.077,.013,.13)
b('paper',0,.078,.024,.066,.014,.066)
for z in (-.088,.088):pipe('alloy',[(0,.058,z),(0,.062,z)],.007)
save("switch900")
b('dark',0,0,0,.48,.29,.015)
for j in [-1,1]:
 b('blue',0,.14*j,.021,.48,.009,.043)
 b('blue',.236*j,0,.021,.008,.28,.043)
b('blue',0,0,.019,.009,.27,.038)
sign('FUEL',0,-.15,.018,.027)
for y in [-.094,.094]:b('alloy',.135,y,-.022,.62,.042,.026)
save("tray900")

