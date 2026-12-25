"""Original six-bar loops for the shelf radio, 120 bpm, mono shop speaker."""
import numpy as np, wave
from pathlib import Path
rng=np.random.default_rng(353)
rate=24000
out=Path("mod/art/shapes/shadetree_grant")
for bar,root in enumerate([40,40,45,40,47,45],1):
 audio=np.zeros(2*rate)
 def hit(beat,dur,note,kind,vol):
    start=round(beat*.5*rate)
    t=np.arange(min(len(audio)-start,int(rate*dur)))/rate
    w=t*2*np.pi*440*2**((note-69)/12)
    noise=rng.standard_normal(len(t))
    if kind=='kick': y=np.sin(310*t+9*(1-np.exp(-48*t)))*np.exp(-18*t)
    if kind=='hat': y=np.diff(noise,prepend=0)*np.exp(-55*t)
    if kind=='snare': y=(noise+.8*np.sin(t*1184))*np.exp(-23*t)
    if kind=='bass': y=(np.sin(w)+.42*np.sin(w*2)+.23*np.sin(w*3))*np.exp(-3*t)
    if kind=='lead': y=np.tanh(2*np.sin(w+.09*np.sin(t*34))+.35*np.sin(w*2)+.3*np.sin(w*3))*np.exp(-6*t)
    audio[start:start+len(t)]+=vol*y*np.clip(t*500,0,1)*np.clip((t[-1]-t)*50,0,1)
 for j in range(4):
    hit(j,.3,42,'kick' if j%2==0 else 'snare',.72 if j%2==0 else .2)
    hit(j,.12,0,'hat',.05);hit(j+.63,.12,0,'hat',.036)
    hit(j,.44,root-12+[0,7,10,7][j],'bass',.46)
    if j in (1,3):
        for k in [7,16,22]:hit(j+.08,.21,root+k,'lead',.082)
 for j,k in enumerate([[0,3,5,7],[10,7,5,3],[7,10,12,10],[7,5,3,0],[0,3,4,7],[10,7,5,4]][bar-1]):
    hit([.02,.64,2.02,2.64][j],.41,root+12+k,'lead',.27)
 with wave.open(str(out/f"stg_am{bar}.wav"),'wb') as f:
    f.setparams((1,2,rate,0,'NONE',''))
    f.writeframes((np.tanh(audio)*23000).astype('<i2').tobytes())
