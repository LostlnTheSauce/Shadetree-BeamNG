"""Original three-lobe blower whine, belt skid and belt failure. No external samples."""
import numpy as np
from pathlib import Path
import wave
rng=np.random.default_rng(671871)
out=Path("mod/art/shapes/shadetree_grant")
def write(k,x):
    rate=44100
    ramp=np.arange(len(x))/rate
    x=np.tanh(x)*np.clip(ramp*55,0,1)*np.clip((ramp[-1]-ramp)*18,0,1)
    with wave.open(str(out/("stg_r6"+k+".wav")),"wb") as f:
        f.setparams((1,2,rate,0,"NONE","not compressed"))
        f.writeframes(np.round(23300*x/np.max(np.abs(x))).astype("<i2").tobytes())

# Rotor and gear harmonics with sidebands and low-pass intake turbulence.
t=np.arange(28500)/44100
w=2*np.pi*52*t+.024*np.sin(2*np.pi*33*t)
air=np.convolve(rng.normal(size=t.shape),np.ones(17)/4.12,mode="same")
case=(.15*np.sin(3*w)+.37*np.sin(6*w)+.19*np.sin(12*w)+.063*np.sin(18*w))
drive=.15*np.sin(38*w+.16*np.sin(w))+.046*np.sin(76*w)
write("whine",(.7+np.sin(w)*.052)*(case+drive)+.103*air)
skid=np.sin(37*w+48*np.sin(t*22))+.38*np.sin(39*w+.3*np.sin(t*183))
write("slip",case*.33+(.29+.17*np.sin(w*.4))*skid+.056*air)
x=0*t
for offset,gain in [(0,1),(.074,.58),(.115,.52),(.222,.4),(.33,.23)]:
    u=np.maximum(0,t-offset)
    x+=gain*np.minimum(u*2300,1)*np.exp(-u*32)*(.77*air+np.sin(2*np.pi*(488-1880*u)*u)+.89*np.sin(2*np.pi*91*u))
write("snap",x)
