"""Blender 5.3. Tool storage, local X outward. See docs/Garage095.md."""
from pathlib import Path
exec(Path('instruments092.py').read_text().split('# Remote starter')[0])
# 1040 x 480 mm steel chest. The low upper rail shields a non-slip work mat.
red,ledge,trim,black='paint1','phosphate','zinc','epdm'
block(ledge,0,0,.154,.478,1.032,.026,.005)
block(red,-.230,0,.499,.018,.997,.698,.002)
for s in (-1,1):
    y=s*.501
    block(red,0,y,.5,.48,.036,.694,.006)
    block(black,.233,y,.505,.015,.035,.688,.004)
    for z in (.207,.793):
        block('oxblood',-.015,s*.519,z,.36,.002,.026,.001)
    for x in (-.168,.168):
        y=s*.436
        block(trim,x,y,.136,.1,.077,.008,.002)
        disc(ledge,x,y,.116,.016,.035,18)
        for side in (-1,1):
            block(trim,x,y+side*.023,.082,.047,.006,.078,.003)
            disc(ledge,x+.035,y+.031*side,.128,.006,.005,6)
        rod(black,(x,y-.019,.052),(x,y+.019,.052),.052,22,.003)
        rod(ledge,(x,y-.021,.052),(x,y+.021,.052),.035,18)
        rod('nickel',(x,y-.028,.052),(x,y+.028,.052),.011,8)
        if x>0: block(red,x+.046,y,.105,.055,.039,.009,.002)
    block(black,0,s*.515,.857,.475,.012,.041,.003)
    # end grips
    for x in (-.143,.143):
        block(ledge,x,.528*s,.805,.045,.022,.068,.003)
        rod(trim,(x,.526*s,.818),(x,.577*s,.818),.012)
    rod('nickel',(-.157,.577*s,.818),(.157,.577*s,.818),.013,14,.002)
    rod(black,(-.117,.577*s,.818),(.117,.577*s,.818),.016,14,.002)
for j in range(7):
    z=.1625+.115*j
    block(ledge,.216,0,z,.042,.975,.011)
block(red,0,0,.872,.48,1.039,.042,.005)
block(black,0,0,.894,.46,1.01,.008,.002)
rod('chrome',(.24,.42,.871),(.247,.42,.871),.012,20)
block(black,.248,.42,.871,.003,.002,.014)
for j in range(3):
    block('ivory',.241,-.447+.014*j,.871,.002,.008,.017)
# Folded backstop, two low shelves, pressed rib, rubber lining.
block(red,-.23,0,1.066,.02,1.026,.34,.004)
block(ledge,-.216,0,1.066,.009,.99,.302)
for s in (-1,1):
    block(red,-.196,s*.506,1.065,.086,.018,.337,.004)
for z in (.969,1.108):
    block(red,-.181,0,z,.095,.981,.01,.003)
    block(black,-.179,0,z+.006,.089,.963,.004)
    block(red,-.136,0,z+.022,.008,.98,.044,.002)
    for i in range(5):
        block(ledge,-.175,(i-2)*.194,z+.024,.084,.003,.04)
block(red,-.211,0,1.232,.057,1.038,.014,.003)
save('toolChest095')
# Drawer liner is exactly z=-30 mm, with 88 mm available headroom.
block(ledge,.018,0,-.044,.431,.941,.016,.003)
block('phosphate',.018,0,-.033,.420,.929,.006)
block('ivory',.225,0,.038,.003,.849,.008,.001)
for s in (-1,1):
    block(red,.018,s*.468,-.006,.428,.006,.083,.002)
    block(ledge,.012,s*.475,-.013,.418,.009,.036,.002)
    block(trim,-.016,s*.481,-.013,.356,.002,.015)
    for x in (-.144,.139):
        rod(ledge,(x,.481*s,-.013),(x,.484*s,-.013),.004,8)
block(red,-.195,0,-.006,.007,.934,.082,.002)
block(red,.236,0,0,.019,.953,.105,.004)
block(black,.247,0,.015,.005,.918,.042,.002)
block('alloy',.264,0,.029,.033,.925,.009,.002)
block(trim,.277,0,.021,.007,.926,.022,.002)
block(ledge,.247,-.356,-.023,.005,.16,.028,.002)
block('paper',.250,-.356,-.023,.001,.146,.016)
save("partsDrawer095")
