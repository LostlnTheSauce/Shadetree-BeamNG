"""Original rear axle service geometry. Local +Z faces the rear."""
from pathlib import Path
exec(Path('undercar500.py').read_text(encoding='utf8').split('def wheel(')[0])

# Domed steel cover, flange, gasket, drain boss and stamped ribs.
lathe('dark',[(.085,0),(.128,0),(.13,.004),(.128,.007),(.085,.007),(.085,0)],count=40)
lathe('denim',[(0,.048),(.036,.046),(.067,.035),(.081,.01),(.085,.006),(.128,.006),(.127,.013),(.086,.013),(.072,.039),(.043,.052),(0,.055)],count=40)
for a in around(10,pi/2):
    x,y=cos(a)*.105,sin(a)*.105
    cyl('nickel',.014,.012,.015,x,y,16)
    cyl('dark',.008,.015,.016,x,y,12)
for x,h in ((-.04,.047),(-.02,.054),(0,.056),(.02,.054),(.04,.047)):
    box('denim',x,0,.034,.008,.078,h-.024)
cyl('dark',.018,.031,.046,.052,-.018,16)
cyl('brass',.013,.046,.052,.052,-.018,6)
emit('diffCover')

# Hollow carrier instead of an opaque rear casting when gears are exposed.
for i,m in enumerate(('dark','blue','red'),1):
    lathe(m,[(0,-.158),(.052,-.15),(.132,-.093),(.149,-.054),(.144,.044),(.123,.072),(.132,.079),(.131,.094),(.09,.094),(.095,.075),(.124,.037),(.127,-.061),(.064,-.094),(0,-.105)],count=32)
    ring('alloy',.089,.131,.094,.096,40)
    for a in around(10,pi/2):
        cyl('dark',.008,.096,.097,.105*cos(a),.105*sin(a),10)
    for j in (-1,1):
        box('ash',j*.123,0,-.051,.089,.092,.095)
        box(m,j*.155,0,-.056,.02,.106,.104)
    emit('carrier120'+str(i))
