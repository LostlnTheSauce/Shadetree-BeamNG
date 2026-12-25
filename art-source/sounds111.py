"""Original contact sounds. Modal steel ring with a filtered impact transient."""
from pathlib import Path
import numpy as np, wave
out=Path('mod/art/shapes/shadetree_grant')
rate=44100
rng=np.random.default_rng(353111)
def sound(name,volume,length,*events):
    mix=np.zeros(round(rate*length))
    for offset,pitch,loudness,decay,metal in events:
        pos=round(rate*offset)
        t=np.arange(len(mix)-pos)/rate
        n=rng.normal(0,.33,len(t))
        # A rounded low thump, high frequency pawl noise and inharmonic modes.
        n=np.convolve(n,np.ones(5)/5,mode='same')+.28*np.diff(n,prepend=0)
        v=n*np.exp(-t*375)*2.1
        v+=.33*np.sin(t*2*np.pi*pitch*.32)*np.exp(-t*180)
        for ratio,g in ((1,.40),(1.63,.28),(2.33,.15),(3.87,.08),(5.6,.025)):
            v+=metal*g*np.sin(t*2*np.pi*pitch*ratio)*np.exp(-t*(.65+ratio*.4)/decay)
        mix[pos:]+=loudness*v*(1-np.exp(-t*5800))
    mix*=np.minimum(1,np.arange(len(mix))[::-1]/350)
    mix*=volume/max(np.max(np.abs(mix)),.0001)
    with wave.open(str(out/('stg_111'+name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,0,'NONE','not compressed'))
        f.writeframes(np.int16(32767*mix).tobytes())
    return mix
samples=[
 sound('socket',.31,.165,(0,1210,.7,.017,.68),(.031,2280,.93,.027,.73),(.038,1740,.45,.019,.7)),
 sound('reject',.27,.145,(0,448,.8,.012,.50),(.046,312,1,.015,.7)),
 sound('spanner',.24,.12,(0,1480,1,.014,.45),(.009,2050,.41,.019,.72)),
 sound('ratchet',.32,.142,*[(i*.015+i*i*.001,1500+i*36,a,.009,.62) for i,a in enumerate([.68,.78,.65,.54,.39])]),
 sound('torque',.53,.246,(0,510,.68,.016,.83),(.018,765,1,.022,1),(.021,1860,.68,.028,.58),(.055,913,.22,.013,.45)),
 sound('dial',.18,.078,(0,2190,1,.01,.7),(.005,1460,.3,.008,.4))]
proof=Path('../../outputs/Polish111')
proof.mkdir(exist_ok=True,parents=True)
with wave.open(str(proof/'tool-sounds.wav'),'wb') as f:
    f.setparams((1,2,rate,0,'NONE','not compressed'))
    for i in (0,1,0,2,2,3,3,5,5,4):
        f.writeframes(np.int16(32767*np.r_[samples[i],np.zeros(round(.21*rate))]).tobytes())

