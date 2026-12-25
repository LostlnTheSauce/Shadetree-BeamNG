"""Original shelf splitters, lift lighting control and cabinet skins for the freight shed."""
from pathlib import Path
src=Path("decor500.py").read_text()
exec(src[:src.index("for i,color")])
# Shelf divider assembly sits on the existing rack rails. A single plate
# allows side by side sets and long parts without introducing aisle posts.
for edge in (-1,1):
    box('ash',edge*1.11,0,.18,.021,.562,.23)
    for y in [-.229,.227]:
        box('chrome',edge*1.11,y,.18,.036,.041,.014)
box('alloy',0,0,.405,2.25,.58,.025)
box('rubber',0,0,.43,2.25,.58,.005)
box('denim',0,-.29,.401,2.245,.027,.034)
for i in range(5):
    x=(i-2)*.45
    box('ash',x,-.305,.404,.255,.005,.027)
    box('paper',x,-.31,.405,.237,.007,.022)
    for j in [-1,1]: box('chrome',x+j*.123,-.31,.412,.006,.007,.007)
for a in [-1,1]:
    box('ember',a*1.084,-.307,.401,.062,.007,.034)
emit('spares160')
# The painted drawer lips follow the real pull-out trays.
for i,color in enumerate(['blue','ember','dark','ivory'],1):
    box(color,.258,0,-.052,.0018,.954,.104)
    box('nickel',.259,0,-.05,.0018,.952,.004)
    emit('fascia160_'+str(i))
    # Shop colour now accents the front rails, without dummy drawers.
    box(color,-4.195,1.475,.772,.006,5.41,.023)
    box(color,3.978,-.28,.832,.006,6.70,.023)
    emit('shopSkin160_'+str(i))
# Vertical bracket bolted behind the combo chest for the air reel and gun.
for y in [-.54,.14]:
    box('ash',-.19,y,-.67,.06,.046,.886)
    box('alloy',-.19,y,-.68,.077,.076,.022)
box('denim',-.191,-.20,-.38,.036,.788,.631)
for y in [-.54,.14]:
    for z in [-.341,.202]:
        pipe('nickel',[(-.185,y,z),(-.157,y,z)],.012,6)
emit('reelStand160')
# Face toward the positive Y laptop preview camera.
box('dark',0,0,0,.32,.18,.178)
box('ash',0,.106,.013,.285,.037,.12)
box('glass',0,.128,.037,.156,.01,.037)
for i in range(8):
    box('dark',-.095+i*.028,.128,-.017,.01,.011,.033)
for x in [-.11,.11]:
    pipe('chrome',[(x,.123,.039),(x,.149,.039)],.017,16)
    pipe('dark',[(x,.149,.039),(x,.153,.039)],.012,16)
for j in range(10):box('paper' if j==6 else 'alloy',-.067+j*.015,.134,.033,.004,.003,.021)
box('rubber',0,0,.178,.156,.019,.024)
emit("stereo160")
