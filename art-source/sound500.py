"""Original speed-shop Foley. Seeded mechanical events, mono 44.1 kHz PCM."""
from pathlib import Path
import wave
import numpy as np
dest=Path("mod/art/shapes/shadetree_grant")
rate=44100
rng=np.random.default_rng(500353)
def start(duration):
    global t,buf
    t=np.arange(round(duration*rate),dtype=float)/rate
    buf=t*0
def ramp(x):
    return np.clip(x,0,1)
def gate(a,b,r=.012,f=.045):
    return ramp((t-a)/r)*ramp((b-t)/f)
def tone(freq):
    return np.sin(np.cumsum(np.broadcast_to(freq,t.shape))*2*np.pi/rate)
def band(lo,hi):
    freq=np.fft.rfftfreq(t.size,1/rate)
    spec=np.fft.rfft(rng.normal(size=t.size))
    spec*=ramp((freq-lo*.7)/(lo*.3))*ramp((hi*1.18-freq)/(hi*.18))
    x=np.fft.irfft(spec,n=t.size)
    return x/np.std(x)
def hit(at,level,modes,grain=.18):
    global buf
    u=np.maximum(0,t-at)
    s=grain*rng.normal(size=t.size)*np.exp(-u/.0065)
    for hz,tau,gain in modes:
        s+=gain*np.sin(2*np.pi*hz*u)*np.exp(-u/tau)
    buf+=level*ramp(u/.00055)*s
def finish(k,drive=1):
    global buf
    # Cab reflections. Keep the transient dry and avoid a long ambient tail.
    for delay,g in ((.017,.14),(.034,.095),(.054,.056)):
        n=int(delay*rate)
        buf[n:]+=buf[:-n]*g
    buf-=np.mean(buf)
    buf=np.tanh(drive*buf)
    buf*=gate(0,t[-1],.0005,.026)
    peak=max(abs(buf))
    pcm=(buf*25200/peak).astype('<i2')
    assert pcm[0]==pcm[-1]==0 and np.std(pcm)>1200
    with wave.open(str(dest/f"stg_s5{k}.wav"),"wb") as w:
        w.setparams((1,2,rate,0,'NONE','not compressed'))
        w.writeframes(pcm.tobytes())
    print(k,len(pcm),round(np.std(pcm)))
# Dry clutch judder and rising friction chirp beneath broad lining scrub.
start(.69)
slip=gate(0,.685,.045,.089)
speed=209+28*np.sin(t*8.2)+7*tone(19)+tone(84)*3
buf+=slip*(.54+.2*tone(16+t*9))*(.2*band(90,370)+.12*band(430,1470)+.085*tone(speed*3.83)+.17*tone(speed))
buf+=gate(.12,.39,.06,.15)*.084*tone(speed*6.7)
finish("slip")
# An impact heats the tube's bending and shell modes, then a loose joint
# skips along the tunnel with successively shorter contact intervals.
start(1.16)
tube=[(69,.104,1),(118,.091,.7),(261,.154,.53),(674,.083,.4),(1313,.079,.28),(2391,.055,.12)]
for at,g in [(0,1),(.022,.48),(.157,.66),(.294,.42),(.41,.25),(.495,.205),(.566,.16),(.625,.115),(.674,.09)]:
    hit(at,g,tube,.65)
buf+=.076*gate(.15,.68)*band(200,1070)
finish("bang",1.34)
# Hydraulic pump motor spin-up, whine modulation and two pawl clicks.
start(1.21)
rpm=(1-np.exp(-t*15))*ramp((1.17-t)*4.65)
pump=62+119*rpm+.67*tone(8)
buf+=gate(.025,1.186,.07,.16)*(.17*tone(pump)+.091*tone(pump*2)+.037*tone(pump*6)+.06*band(110,440)+.022*band(590,2070))
for at in [.013,.39,.806,1.015]:
    hit(at,.46,[(285,.037,.89),(931,.067,.67),(1582,.036,.23)])
finish("lift")
# Impact wrench spins free, then settles onto repeated hammer strikes.
start(.62)
spin=750+1720*(1-np.exp(-t*19))-1210*ramp((t-.136)*23)
buf+=gate(0,.54,.015,.064)*(.085*band(620,5200)+.055*tone(spin)+.05*tone(spin*.44))
for i in range(10):
    hit(.141+i*.034+.00053*i*i,.91-i*.039,[(149,.017,.76),(611,.009,.58),(2029,.013,.38),(3765,.008,.17)],.45)
buf+=gate(.464,.585,.003,.087)*.13*band(1600,9300)
finish("air")
# Open solenoid with broadband turbulent hiss, flattened resonant peaks.
start(.61)
hit(.004,.35,[(512,.011,.73),(1344,.014,.49),(2310,.01,.55)])
buf+=gate(.009,.608,.017,.094)*(.11*band(880,4550)+.068*band(5890,11430)+.049*band(2010,2650))*(1+.09*tone(14))
finish("spray")
# One bank of a cross-plane V8 at ~3650 rpm. The pulse gaps follow crank
# angles rather than oscillator pitch. Short, low in the mix on release.
start(.49)
period=120/3650
for n in range(7):
    for angle in (0,180,270,450):
        at=n*period+angle/720*period+rng.uniform(0,.0006)
        hit(at,1.11-n*.138,[(62,.026,.43),(125,.019,.31),(221,.011,.16),(462,.006,.17)],.071)
buf+=gate(.003,.269,.015,.16)*.116*band(60,288)
finish("exhaust",1.2)
