"""Zinc captive service hardware and the tire shop counter button, Z up."""
from pathlib import Path
src=Path(__file__).with_name("running600.py").read_text(encoding="utf8")
exec(src[:src.index("def eye(")])
# Head center at local origin, axis +X. Shoulder stays in the mounting ear
# with 16 mm of shiny thread exposed when the player backs the bolt out.
for name,r in [('Stud',.014),('Small',.011),('Castle',.0185)]:
    spindle('dark',r*.58,-.046,-.004,n=10)
    for i in range(5):
        x=-.023+i*.003
        spindle('nickel',r*.65,x,x+.0013,n=10)
    spindle('ash',r*1.26,-.012,-.009,n=16)
    spindle('chrome',r*1.15,-.009,-.006,n=16)
    spindle('alloy',r,-.006,.003,n=6)
    spindle('chrome',r*.92,.003,.005,n=6)
    spindle('nickel',r*.65,.005,.0055,n=12)
    if name=='Castle':
        spindle('ash',r*.54,.005,.011,n=8)
        pipe('paper',[(.009,-.016,0),(.009,.016,0),(.009,.018,.005),(.009,.011,.005)],.0018,6)
    else:
        for i in range(3):
            a=i*2*pi/3
            pipe('ash',[(.0056,r*.43*sin(a),r*.43*cos(a)),(.0056,r*.78*sin(a),r*.78*cos(a))],.00072,5)
    emit("160"+name)
# Illuminated service-call button mounted on the red machine's left corner.
box('dark',0,0,-.003,.125,.074,.012)
box('alloy',0,0,.009,.113,.064,.009)
cyl('dark',.026,.018,.028,count=16)
cyl('glow',.021,.028,.036,count=24)
emit('160Call')

