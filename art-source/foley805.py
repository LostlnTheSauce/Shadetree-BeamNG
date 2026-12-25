"""Alder bay acoustic palette. Deterministic resonant bodies, no sampled recordings."""
from pathlib import Path
exec(Path("sound500.py").read_text(encoding="utf8").split("# Dry clutch")[0])
rng=np.random.default_rng(805353)
def render(k):
    finish("bay805"+k)
# Two corners of a heavy casting meet the bench, followed by a socket rolling.
start(.51)
for a,g in ((.006,1),(.042,.56),(.101,.15)):
    hit(a,g,[(104,.072,.72),(238,.033,.44),(417,.046,.33),(1037,.04,.28),(3087,.017,.17)])
buf+=gate(.006,.16,.002,.135)*band(73,192)*.14
render("casting")
# Drawn steel with a ringing rim.
start(.67)
for a,g in ((.006,1),(.022,.49),(.09,.15)):
    hit(a,g,[(231,.105,.31),(449,.066,.42),(678,.13,.29),(1193,.064,.27),(2890,.029,.21)])
render("tin")
start(.48)
for a,g in ((.004,1),(.078,.64),(.122,.41),(.149,.31),(.17,.18)):
    hit(a,g,[(853,.033,.21),(2633,.041,.29),(4141,.059,.48),(5872,.027,.34)],.26)
render("fastener")
start(.32)
for a,g in ((.006,1),(.051,.39)):
    hit(a,g,[(221,.04,.42),(625,.034,.53),(1810,.047,.23),(3151,.032,.16)])
render("alloy")
start(.38)
buf+=gate(.012,.33,.1,.18)*(.14*band(330,1200)+.04*band(2500,4600))
hit(.12,1,[(81,.046,.45),(217,.02,.19)],.085)
render("soft")
# Pawl winding up and seating, short enough to avoid doubled clicks on repeat.
start(.166)
for i in range(5):
    hit(.004+.011*i+.00138*i*i,rng.uniform(.5,.89),[(1241,.008,.34),(2907,.006,.38),(5252,.005,.29)],.31)
hit(.095,1,[(322,.019,.41),(853,.012,.39),(1910,.015,.31)])
render("pawl")
start(.56)
buf+=gate(.05,.45,.12,.17)*band(127,324)*(.148+.028*tone(38))
for a,g in ((.013,.5),(.37,.8),(.43,.5)):
    hit(a,g,[(136,.038,.63),(470,.02,.34),(1690,.015,.27)])
for i in range(9):
    hit(rng.uniform(.34,.46),.19,[(rng.uniform(1100,3100),.017,.59)])
render("drawer")
start(.53)
for i in range(4):
    a=.042*i
    buf+=gate(a,a+.32,.14,.18)*band(1350+i*560,3700+i*715)*.079
hit(.27,1,[(159,.04,.39),(349,.028,.17)],.08)
render("page")
start(.43)
hit(.005,1,[(862,.031,.28),(1733,.075,.46),(3569,.047,.36),(5800,.018,.27)],.23)
render("cool")
# Fluorescent ballast with slow flicker. Crossfade inside each small finite shot.
start(3.6)
buf+=gate(.01,3.59,.31,.32)*(.45*tone(120)+.26*tone(240)+.19*tone(480)+.07*tone(960)+.04*band(300,3000))*(1+.07*tone(3.3))
render("ballast")
start(5.6)
v=np.sqrt((t-2.6)**2+.65)
buf+=gate(.01,5.58,1.4,1.4)*(.16*band(82,340)+.065*band(680,1900)+.15*tone(152-11*(t-2.6)/v))/v
render("road")
