"""Original recessed load pads and six-caster mechanics creeper."""
from pathlib import Path
exec(Path("undercar500.py").read_text().split("def wheel(")[0])
box('dark',0,0,0,.57,.76,.009)
box('nickel',0,0,.004,.545,.73,.004)
box('slate',0,0,.006,.512,.69,.005)
for side in [-1,1]:
    for j in range(-7,8):
        box('ash',side*.128,j*.04,.009,.23,.006,.002)
    for end in [-1,1]:
        box('paper',side*.22,end*.32,.011,.064,.015,.003)
        box('paper',side*.245,end*.30,.011,.014,.052,.003)
        cyl('dark',.009,.005,.009,.265*side,.347*end,8)
emit('pad160')
for side in [-1,1]:
    x=.188*side
    pipe('red',[(x,-.44,.066),(x,.43,.066)],.016)
    for y in [-.39,0,.39]:
        cyl('nickel',.023,.045,.062,x,y,12)
        pipe('rubber',[(x-.015,y,.026),(x+.015,y,.026)],.026,16)
        pipe('chrome',[(x-.018,y,.026),(x+.018,y,.026)],.011,12)
    box('red',0,.415*side,.065,.382,.033,.025)
    for end in [-1,1]:
        cyl('chrome',.008,.078,.085,x,.415*end,6)
box('dark',0,0,.071,.323,.89,.046)
for j in range(6):
    box('rubber',0,-.38+.117*j,.097,.311,.112,.017)
box('oxblood',0,.34,.117,.305,.186,.055)
for x in [-.137,.137]: box('red',x,.34,.146,.009,.182,.005)
emit('creeper160')

# Exposed fine-thread wheel stud after removing a lug.
cyl('dark',.011,-.014,-.011,count=16)
cyl('ash',.007,-.011,.009,count=16)
for i in range(7):
    z=-.01+.0027*i
    cyl('nickel',.0076,z,z+.001,count=16)
emit('stud160')
