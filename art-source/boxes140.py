from pathlib import Path
exec(Path("project700.py").read_text().split("# wash station")[0])
# Moving socket case, six separate drawers with shaped inserts.
for i in range(1,7):
 b("blue",.24,0,0,.035,.958,.105)
 b("rubber",.259,0,.005,.006,.896,.042)
 b("chrome",.268,0,.027,.026,.84,.018)
 b("dark",.018,0,-.041,.42,.929,.014)
 b("rubber",.024,0,-.033,.403,.91,.006)
 for side in [-1,1]:
  b("alloy",.015,.464*side,-.006,.423,.009,.079)
  b("dark",.015,.47*side,-.007,.423,.006,.022)
  cyl("chrome",.012,-.004,.009,.195,side*.427,10)
 for j in range(2):
  b('blue',.265,-.382+j*.035,-.018,.009,.021,.021)
 b("ivory",.26,.31,-.016,.005,.117,.025)
 if i==6:
  for j in range(12):
   y=-.406+j*.073;v=.012+.00085*j
   for x in (.076,.15):
    cyl('chrome',v,-.028,.021,x,y,14)
    cyl('dark',v*.71,.021,.022,x,y,6)
 elif i==5:
  for j in range(7):
   y=(j-3)*.124
   length=.144+j*.015
   x=.075-length*.5
   radius=.014+j*.0015
   b('nickel',.075,y,-.012,length,.015+j*.0008,.01)
   b('ash',.075,y,-.006,length*.57,.008,.003)
   for g in (-1,1):b("chrome",.075,y+.006*g,-.006,length*.58,.0021,.0018)
   cyl('chrome',radius,-.022,-.001,x,y,12)
   cyl('dark',radius*.64,-.001,0,x,y,12)
   for side in [-1,1]:
    x=.075+length*.5
    pipe("chrome",[(x-.002,y,-.012),(x+radius*.62,y+radius*.75*side,-.012),(x+radius*1.6,y+radius*.75*side,-.012)],.0056,8)
    b("blue",.052,y+side*.03,-.021,.069,.01,.022)
   b("ivory",.205,y,-.028,.013,.062,.003)
 else:
  for j in range(4):
   y=-.38+j*.229
   b("dark",.025,y,-.017,.356,.196,.032)
   for a in range(3):
    u=y-.064+a*.062
    pipe('nickel',[(-.111,u,.011),(.073,u,.011)],.009,9)
    pipe(['red','brass','ash','blue'][i-1],[(.044,u,.011),(.155,u,.011)],.022,10)
 save('drawer140_'+str(i))
# Rolled frame with skinned side panels and lip. Open fronts reveal tray rails.
for s in [-1,1]:
 b('blue',-.012,s*.499,.533,.45,.038,.75)
 b('chrome',.212,s*.502,.534,.023,.028,.732)
 b('nickel',-.147,s*.479,.954,.015,.022,.028)
b('dark',-.227,0,.53,.012,.967,.75)
b('dark',-.005,0,.169,.439,1.01,.052)
for i in range(7):b('dark',.19,0,.161+i*.115,.068,.978,.007)
for x in [-.185,.185]:
 for y in [-.416,.416]:
  b("nickel",x,y,.139,.068,.079,.021)
  for s in [-1,1]:pipe('nickel',[(x-.05*s,y,.069),(x-.052*s,y,.069)],.018,10)
b('blue',0,0,1.206,.027,.49,.112)
for s in [-1,1]:b('chrome',0,s*.213,1.067,.022,.018,.176)
save("case140")
# Numbered steel assembly rack. An elastomer saddle under each big end
# and a short pin behind the bearing keep the piston upright for pickup.
b("blue",1.535,6.83,.945,1.216,.232,.021)
b("dark",1.535,6.727,.974,1.216,.026,.054)
b("nickel",1.535,6.722,1.002,1.216,.017,.004)
for i in range(8):
 x=1.01+i*.15
 b("rubber",x,6.83,.974,.111,.075,.038)
 b("blue",x,6.90,1.002,.071,.024,.098)
 pipe("nickel",[(x,6.798,1.019),(x,6.896,1.019)],.018,16)
 for s in [-1,1]:
  cyl("nickel",.006,.955,.961,x+s*.059,6.914,6)
# Narrow tray dividers below the bench. Braced square tube legs.
for y in (6.398,7.024):
 b("dark",.89,y,.294,2.58,.048,.073)
 for x in [-.39,2.17]:
  for z in (.313,.772):
   pipe("nickel",[(x,y-.047,z),(x,y+.047,z)],.014,6)
b("slate",.89,6.71,.349,2.52,.706,.028)
# Tool board additions, signs and dimensional details.
b("dark",2.73,3.89,1.61,.40,.024,.112)
for i in range(2):
 x=.265+1.235*i;b('slate',x,7.169,1.317,.405,.061,.307)
 for j in [-1,1]:b('chrome',x+j*.145,7.13,1.463,.032,.02,.016)
for i in range(15):
 x=-.31+i*.172
 b("dark",x,6.282,.866,.012,.01,.018)
b("dark",.896,6.284,.809,2.79,.024,.068)
for x in [-.426,2.211]:b("slate",x,6.71,.402,.041,.78,.762)
for x in [-1.85,3.73]:
 b('alloy',x,7.329,.79,2.42,.019,1.26)
 # discreet shadow strips and rails
 for z in (.423,.88,1.346):
  b("ash",x,7.309,z,2.42,.023,.014)
save('mill140')
for y in (-1.47,2.36,4.13):
 for x in (-1.21,1.21):
  for h in (-.046,.046):
   b('glow',x,y+h,3.29,1.72,.045,.014)
save('strips140')

