"""Original mono workshop and 353 transient layers, deterministic 44.1 kHz PCM."""
from pathlib import Path
exec(Path("sound500.py").read_text(encoding="utf8").split("# Dry clutch")[0])
rng=np.random.default_rng(700353)
def render(name):
    finish("rel700"+name)
def bell(at,level=1):
    hit(at,level,[(622,.012,.38),(1570,.01,.31),(4800,.006,.22)])
start(.28)
for i in range(7): bell(.01+.017*i+.0013*i*i,rng.uniform(.48,.85))
hit(.19,1,[(290,.025,.52),(1720,.015,.27)])
render("ratchet")
start(.135)
buf+=gate(.006,.106,.002,.009)*(.52*tone(2150)+.23*tone(4300))
bell(.004,.34)
render("beep")
start(.62)
for i in range(4):
    at=.01+i*.154
    hit(at,.9,[(169,.038,.25),(530,.021,.68),(3320,.01,.4)])
    hit(at+.028,.57,[(307,.017,.36),(2230,.013,.29)])
render("rocker")
start(.71)
for i in range(4):
    at=.016+i*.158
    hit(at,1,[(111,.04,.53),(223,.029,.21),(661,.017,.16)],.065)
    hit(at+.024,.63,[(144,.039,.56),(362,.019,.25)],.055)
buf+=gate(0,.68)*.062*band(65,465)
render("probe")
start(.61)
buf+=gate(.017,.602,.044,.08)*(.24*band(1800,7150)+.09*tone(1594+27*tone(11)))
render("vacuum")
start(.48)
for i in range(5):
    at=.01+i*.079
    hit(at,.64,[(194,.023,.51),(326,.015,.42)],.04)
    buf+=.28*gate(at,at+.041,.002,.038)*band(580,3400)
render("flange")
start(.51)
bell(.007)
hz=gate(.018,.5,.093,.079)*(251+21*tone(9))
buf+=gate(.03,.49,.02,.076)*(.29*tone(hz)+.17*tone(hz*2.03)+.12*band(600,2210))
for i in range(5):hit(.02+i*.097,.75,[(115,.031,.49),(611,.015,.17)])
render("crank")
for name,dur,f,pulse in [("cold",.75,76,.019),("lope",.94,64,.021),("short",.4,122,.011),("long",.4,96,.011)]:
    start(dur)
    i=0;at=.005
    while at<dur-.04:
        side=(1,.52,.68,.91,.43,.82,.67,.29)[i%8]
        amp=side
        if name=="lope":amp*=.75+.24*np.cos(at*24)+.18*np.cos(at*38)
        if name=="cold":amp*=1.35-at
        hit(at,amp,[(f,.032,.53),(f*2.08,.022,.27),(f*3.11,.011,.18)],.06)
        buf+=.082*amp*gate(at,at+.025,.001,.024)*band(380,2300)
        i+=1
        at+=pulse*(1+.13*np.sin(at*24) if name=="lope" else 1+.46*at if name=="cold" else 1)
    buf*=gate(0,dur,.014,.115)
    render(name)
start(.47)
buf+=gate(0,.45,.04,.14)*(.11*band(50,180)+.27*band(270,1060))
for at in [.04,.093,.147,.209,.292]:hit(at,.8,[(103,.022,.37),(244,.015,.29)])
render("flutter")
start(2.6)
hz=gate(.05,2.46,.33,.35)*59
buf+=gate(.05,2.46,.19,.37)*(.29*tone(hz*2)+.17*tone(hz*4.1)+.075*band(310,2520))
buf+=gate(2.17,2.58,.024,.31)*.23*band(900,7600)
bell(.02);bell(2.19)
render("compressor")
start(1.15)
buf+=gate(.04,1.13,.15,.25)*(.18*band(425,3350)+.06*tone(98))
for at in rng.uniform(.08,1.04,140):
    hit(at,.25,[(rng.uniform(600,1850),.004,.52)],.07)
render("wash")
start(2.35)
buf+=gate(0,2.34,.17,.24)*(.14*band(210,3100)+.03*band(4200,7100))
for at in rng.uniform(.04,2.28,137):
    hit(at,rng.uniform(.1,.43),[(rng.uniform(380,1400),.012,.62)],.145)
render("rain")
