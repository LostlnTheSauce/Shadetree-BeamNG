"""Carb base studs and captive nuts. The stud and washer stay seated during a turn."""
from pathlib import Path
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
# Fixed face sits on the flange, with exposed thread when the nut is backed off.
L('phosphate',0,0,[(0,-.6),(10.4,-.6),(11.6,.1),(11.6,1.7),(10.8,2.3),(0,2.3)],24)
L('steel807',0,0,[(0,2),(4.1,2),(4.1,20),(3.3,20.8),(0,20.8)],16)
for i in range(11):
 z=2.6+1.54*i
 L('zinc',0,0,[(4,z),(4.6,z+.4),(4.6,z+.63),(4,z+.99)],14)
save("stud180")
# Undercut below the flats and a bright machined bevel around a dark opening.
L('zinc',0,0,[(5,2.1),(9.6,2.1),(10.1,2.7),(10.1,3.5),(8.3,4),(5,4),(5,2.1)],20)
L('chrome',0,0,[(5.6,3.6),(8.3,3.6),(9.8,4.6),(9.8,11.6),(8.6,12.9),(6.1,12.9),(5.5,12.2),(5.5,3.6)],6)
L('phosphate',0,0,[(4.7,2.2),(5.65,2.2),(5.65,12.25),(4.7,12.25),(4.7,2.2)],16)
save("flange180")

# The center lead stays with the cap. Room above the outer eight lead towers.
for x,y,z in [(235,-320,14),(0,-315,42)]:
 C('epdm',10,z,z+24,x,y,20)
 C('phosphate',11,z+2,z+6,x,y,20)
 C('epdm',7,z+22,z+31,x,y,16)
T('epdm',5.4,[(0,-315,64),(0,-315,101),(45,-314,117),(165,-297,107),(235,-320,73),(235,-320,35)],12,3)
save('coilLead180')
# Fold-down metal catches bridge the existing bands.
for z in (-78,-19):
 B('phosphate',278,-320,z,8,21,10)
 B('zinc',283,-318,z+1,3,17,8)
 B('steel807',286,-308,z+1,4,8,8)
 C('chrome',2.8,z-1,z+11,283,-326,12)
save('coilLatch180')
