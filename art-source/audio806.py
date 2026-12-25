"""Finite mono 353 resonances and air movement. Run from Shadetree."""
from pathlib import Path
exec(Path('sound500.py').read_text(encoding='utf8').split('# Dry clutch')[0])
rng=np.random.default_rng(806353)
def emit(k):
    finish('beat806'+k)
# Pulsing exhaust layers, measured by the OFT packet at 8 Hz. 720 rpm, four events
# per revolution. Vary the strength from cycle to cycle without moving the timing.
for variant in range(3):
    start(1.04)
    rumble=band(54,286)
    air=band(350,1030)
    for j in range(47):
        at=.009+j/48+rng.normal(0,.0008)
        u=np.maximum(0,t-at)
        order=[1,.42,.65,.29,.46,.75,.87,.36][j%8]
        g=order*(.7+.29*np.sin(j*.57+variant*2)+.12*rng.random())
        if (j+variant*4)%19 in (1,2):g*=.19
        phase=2*np.pi*((85+rng.normal(0,3))*u+.31*(1-np.exp(-u/.008)))
        core=np.sin(phase)+.38*np.sin(phase*1.92)+.18*np.sin(phase*3.1)
        buf+=ramp(u/.0016)*g*((core+.41*rumble)*np.exp(-u/.021)+.14*air*np.exp(-u/.009))
    buf*=gate(0,1.04,.06,.104)
    emit("roll"+str(variant))
# Rocker contact on the cam cycle, deeper paired impacts on each crank revolution.
for i in range(2):
    start(.61)
    for n in range(4):
        a=.009+n/6
        hit(a,rng.uniform(.68,.91),[(825,.018,.44),(2470,.014,.34),(4482,.008,.64),(6280,.012,.31)],.39)
        hit(a+.014,rng.uniform(.21,.43),[(1312,.017,.5),(3951,.012,.5)],.27)
    emit("lash"+str(i))
    start(.61)
    for n in range(7):
        a=.012+n/12
        hit(a,rng.uniform(.66,.92),[(119,.031,.46),(275,.018,.73),(567,.022,.58),(941,.007,.43)],.18)
        hit(a+.009,.32,[(205,.012,.76),(490,.008,.68)],.12)
    emit("rod"+str(i))
    start(.89)
    flutter=1+.11*tone(24)+.045*tone(47)
    buf=gate(0,.89,.064,.18)*flutter*(band(1600,3560)+.62*band(4380,7750)+.32*tone(2212+42*tone(9)))*.38
    emit("hiss"+str(i))
    start(.54)
    rush=band(85,635)+.47*band(680,1560)
    flutter=1+.29*tone(60+113*t)
    buf=gate(.002,.54,.082,.36)*(.54*rush*flutter+.41*tone(178+270*t)+.23*tone(364+520*t))
    emit("gulp"+str(i))
