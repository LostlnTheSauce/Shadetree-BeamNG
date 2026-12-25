"""353 service hardware, dimensions in mm from the carb pad. Run from Shadetree."""
from pathlib import Path
import json, math
exec(Path("art120.py").read_text().split("cast('steel807',-57")[0])
# Pump bridge and slotted foot, anchored at the side of the timing case.
cast('agedIron',-15,35,8,80,54,21,8)
cast('steel807',28,63,19,108,40,16,8)
for x in [-8,64]:
 C('steel807',16,12,36,x,66,24)
 C('zinc',13,36,37,x,66,24)
C('steel807',26,5,27,0,17)
save('pumpBracket120')
for s in [-1,1]:
 # Formed saddle, rubber isolator and zinc washer.
 x=s*390
 cast('phosphate',s*349,60,-301,141,96,14)
 C('epdm',40,-289,-235,x,60,24)
 for z in [-283,-246]:C('steel807',41,z,z+4,x,60,24)
 cast('steel807',x,60,-237,71,69,27,9)
 for y in [35,85]:
  pin('phosphate',14,(s*150,y,-355),(x,y,-225))
  pin('steel807',8,(s*162,y,-345),(x,y,-212))
 C('zinc',17,-211,-209,x,60)
 C('phosphate',10,-209,-208,x,60)
save('saddles150')
# Upper service ear on bellhousing. Lower case bolts stay on the undercar assembly.
for on in (0,1):
 cast('agedIron',0,-323,-352,300,53,139,17)
 for side in [-1,1]:
  for i in range(5):
   x=side*i*33
   cast('steel807',x,-334,-309,37,49,131-i*10,9)
  pin('zinc',5,(0,-359,-296),(side*126,-359,-230))
 cast('steel807',-144,-339,-240,69,75,59,12)
 cast('steel807',-151,-331,-186,59,66,26,9)
 C('zinc',24,-194,-158,-151,-341)
 C('phosphate',15,-158,-156,-151,-341)
 z=-156 if on else -130
 C('steel807',7,-165,z,-151,-341)
 C('zinc',15,z,z+4,-151,-341)
 C('zinc',11.5,z+4,z+17,-151,-341,6)
 C('steel807',6,z+17,z+17.5,-151,-341,6)
 save('bell150'+str(on))
 # Harness bulkhead plug and captive cross-head screw
 cast('phosphate',-281,-347,-157,55,54,105,7)
 cast('steel807',-281,-347,-69,66,64,12,5)
 z=-58 if on else -27
 cast('oxide',-281,-347,z,51,42,11,4)
 cast('epdm',-281,-347,z+9,53,44,22,5)
 T('epdm',10,[(-281,-347,z+20),(-326,-327,z+18),(-378,-292,-70),(-435,-244,-109)],14,2)
 C('zinc',10,z+30,z+35,-281,-347)
 for w,l in [(13,3),(3,13)]:B('phosphate',-281,-347,z+35,w,l,1)
 save('loomPlug150'+str(on))
# Two formed hoses keep one end on the engine. Free end hangs beside the neck.
def band(x,y,z,r):
 pin('zinc',r+2,(x,y-6,z),(x,y+6,z),24)
 cast('steel807',x,y,z+r-3,18,13,11,3)
 pin('zinc',5,(x-12,y,z+r+4),(x+13,y,z+r+4),10)
 B('epdm',x,y,z+r+8,12,2,1)
def neck(x,z):
 pin('agedIron',24,(x,616,z),(x,624,z),24)
 pin('alloy',16,(x,582,z),(x,618,z),24)
 pin('zinc',18,(x,585,z),(x,590,z),24)
 pin('epdm',13,(x,581,z),(x,584,z),20)
for x,z in [(250,-145),(-238,-439)]:neck(x,z)
save('necks150')
for on in (0,1):
 for high,x,z,route in [
  (True,250,-145,[(60,290,-112),(60,352,-62),(205,386,-54)]),
  (False,-238,-439,[(-58,350,-240),(-138,391,-278),(-250,435,-386)])]:
  a=x if on else x+(44 if high else -42)
  b=598 if on else 537
  c=z if on else z+(52 if high else 111)
  T('epdm',20,route+[(a,482,c),(a,b-30,c),(a,b+14,c)],18,2)
  pin('epdm',20,(a,b-9,c),(a,b+14,c),20)
  band(a,b,c,20)
  if not on:
   pin('phosphate',17,(a,b+13,c),(a,b+15,c),18)
   pin('dark',14,(a,b+14,c),(a,b+16,c),18)
  save(('m4upperHose' if high else 'm4lowerHose')+('' if on else 'Free150'))
 # Visible bypass connection at pump
 y=391 if on else 359
 pin('alloy',14,(109,357,-173),(109,413,-173))
 T('epdm',17,[(59,288,-113),(109,313,-115),(109,328,-173),(109,y+9,-173)],14,1)
 band(109,y,-173,17)
 save('bypass150'+str(on))
# Manifold underside conforms to the 45 degree banks and both end rails.
def prism(k,pts,y0,y1):
 def p(i,y):return np.array([pts[i][0],y,pts[i][1]])*.001
 for i in range(len(pts)):
  j=(i+1)%len(pts)
  tri(k,p(i,y0),p(i,y1),p(j,y0));tri(k,p(j,y0),p(i,y1),p(j,y1))
 for i in range(1,len(pts)-1):
  tri(k,p(0,y0),p(i,y0),p(i+1,y0));tri(k,p(0,y1),p(i+1,y1),p(i,y1))
for key,metal in [('iron','agedIron'),('dual','alloy')]:
 prism(metal,[(-98,-180),(98,-180),(173,-105),(-173,-105)],-245,244)
 for s in [-1,1]:
  prism(metal,[(-98,-179),(98,-179),(163,-112),(-163,-112)],s*260-19,s*260+19)
  cast(metal,0,s*270,-217,195,42,85,10)
  cast('epdm',0,s*275,-222,199,41,6)
  for x in (-78,78):
   cast(metal,x,s*256,-183,19,45,61,6)
 cast(metal,0,-286,-179,101,82,50,10)
 C(metal,36,-154,-119,0,-315,32)
 C('steel807',27,-120,-117,0,-315,24)
 C('phosphate',17,-117,-116,0,-315)
 save('seat150'+key)
# Distributor shaft, seal, clamp and seated cap register
C('steel807',11,-185,-111,0,-315)
C('epdm',17,-118,-112,0,-315)
cast('zinc',-28,-315,-115,46,19,6)
hexhead(-43,-315,-109,8)
C('phosphate',33,-47,-33,0,-315,32)
C('zinc',35,-34,-24,0,-315,32)
C('epdm',43,-24,-12,0,-315,32)
for s in [-1,1]:
 T('zinc',2.4,[(30*s,-315,-45),(46*s,-315,-40),(52*s,-315,-11),(43*s,-315,-8)],8,1)
save('collar150')
cast('steel807',213,-317,-113,115,53,14)
cast('steel807',186,-305,-184,14,61,80)
cast('phosphate',190,-313,-108,10,57,109)
C('steel807',43,-103,-96,235,-320,32)
for y in [-295,-330]:hexhead(171,y,-100,7)
for z in [-78,-19]:
 C('steel807',44,z,z+10,235,-320,32)
 C('agedIron',42,z+2,z+8,235,-320,32)
save('coilFoot150')
# Starter nose, crimped motor case, integral solenoid and terminals.
def shaft(k,r,y,h,x,z,n=24):pin(k,r,(x,y,z),(x,h,z),n)
for x,z in [(60,18),(56,-50)]:
 shaft('alloy',19,-137,-118,x,z)
 pin('alloy',18,(0,-128,0),(x,-128,z))
 shaft('zinc',13,-119,-118,x,z)
shaft('agedIron',33,-166,-136,0,0)
shaft('alloy',53,-140,-105,0,0,32)
shaft('phosphate',47,-109,48,0,0,36)
for a in (-101,-88,28,40):shaft('steel807',48,a,a+4,0,0,36)
shaft('alloy',45,45,56,0,0,32)
shaft('steel807',22,56,62,0,0)
for sign in [-1,1]:
 shaft('zinc',3,-111,56,sign*39,17)
 shaft('zinc',6,56,61,sign*39,17,6)
shaft('steel807',27,-104,22,8,63)
shaft('oxide',28,22,42,8,63)
shaft('zinc',29,20,25,8,63)
for x in [-5,21]:
 shaft('brass',5,42,59,x,63)
 shaft('zinc',9,43,49,x,63,6)
T('patina',5,[(-5,52,63),(-13,69,56),(-17,57,29)],10,1)
T('brass',6,[(21,52,63),(43,52,63),(43,52,85)])
cast('epdm',43,52,69,32,32,14)
C('brass',6,80,103,43,52)
C('brass',12,83,87,43,52)
cast('ivory',0,-12,45,33,49,1)
save('auxStarter')
# Rear charging post outboard of the alternator windings.
cast('alloy',-257,318,-148,42,43,37)
C('epdm',16,-119,-100,-257,318)
C('oxide',14,-108,-95,-257,318)
C('brass',7,-95,-76,-257,318)
save('altStud150')
# Battery junction and liner, measured once in battery130.py.
s=Path('battery130.py').read_text()
exec(s[s.index('# Junction 180'):s.index('# Engine bay')])
def lug(x,y,z,loose):
 L('brass',x,y,[(7,z),(15,z),(15,z+4),(7,z+4),(7,z)],20)
 if not loose:
  C('zinc',11,z+4,z+12,x,y,6)
  C('brass',6,z+12,z+16,x,y)
for alt in [False,True]:
 for on in [False,True]:
  # Both leads start at the junction post on the inner guard.
  if alt:
   start=[(587,395,-12),(607,526,-68),(535,538,-102),(-335,526,-94),(-342,387,-103)]
   x,y,z=(-257,318,-94) if on else (-288,382,-32)
   route=start+[(x-47,y,z),(x-12,y,z+2)]
   T('epdm',6,route,12,2)
   pin('oxide',9,(x-40,y,z+2),(x-14,y,z+2))
   pin('brass',5,(x-16,y,z+2),(x-10,y,z+2))
   lug(x,y,z,not on)
  else:
   # Off the post below the battery lead, then along the top of the liner.
   x,y,z=(228,-170,-305) if on else (386,-94,-30)
   route=[(JX,JY-15,TOP+9),(580,352,TOP+4),(560,290,-88),(530,190,-88),(505,60,-88),(478,-20,-88),(458,-55,-88),(x+56,y,z+2),(x+12,y,z+2)]
   route=laid(curve(route))
   T('oxide',8,route,12)
   pin('epdm',9.5,route[0],route[1])
   pin('brass',6,(JX,JY-8,TOP+3),(JX,JY-18,TOP+9))
   L('brass',JX,JY,[(5,TOP),(11.5,TOP),(11.5,TOP+3),(5,TOP+3),(5,TOP)],16)
   pin('epdm',11,(x+39,y,z+2),(x+16,y,z+2))
   pin('brass',6,(x+18,y,z+2),(x+10,y,z+2))
   lug(x,y,z,not on)
  save(('m4chargeCable' if alt else 'm4starterCable')+('' if on else 'Free150'))

