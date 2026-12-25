"""Original mono workshop and mechanical transients, generated deterministically."""
import wave
from pathlib import Path
import numpy as np

dest=Path("mod/art/shapes/shadetree_grant")
rate=44100
rng=np.random.default_rng(353)

def clip(name,length,hits=(),air=None):
    t=np.arange(int(length*rate))/rate
    signal=np.zeros_like(t)
    for start,freq,tau,level in hits:
        u=np.maximum(t-start,0)
        carrier=np.sin(2*np.pi*u*freq)+.4*np.sin(2*np.pi*u*freq*1.74)+.28*np.sin(2*np.pi*u*freq*3.13)
        env=np.minimum(1,u*1800)*np.exp(-u/tau)
        signal+=level*env*(carrier+.35*rng.normal(size=len(t)))
    if air:
        band,amp=air
        w=np.convolve(rng.normal(size=len(t)),np.ones(band)/np.sqrt(band),mode='same')
        signal+=w*amp(t)
    signal*=np.clip((length-t)*53,0,1)*np.clip(800*t,0,1)
    with wave.open(str(dest/f"stg_{name}.wav"),"wb") as stream:
        stream.setparams((1,2,rate,0,'NONE','not compressed'))
        stream.writeframes((signal*(22400/np.max(abs(signal)))).astype('<i2').tobytes())
clip("impact",.26,[(i*.043,262+i*7,.012,1-.06*i) for i in range(5)])
clip("metal",.38,[(0,570,.066,.53),(0,253,.047,.78),(.034,1938,.065,.37),(.071,685,.065,.29)])
clip("socket",.18,[(0,1105,.025,1),(.048,1427,.016,.9),(.068,2603,.013,.48)])
clip("switch",.13,[(0,980,.01,.86),(.031,436,.013,1)])
clip("relay",.38,[(0,302,.029,1),(.04,444,.019,.58),(.18,332,.025,.74),(.209,495,.019,.61)])
clip("hose",.29,[(0,143,.04,1),(.062,112,.02,.5)],(8,lambda t: .36*np.exp(-12*t)))
clip("lift",.8,[(i*.073,935+355*np.sin(i),.042,.28) for i in range(9)],(22,lambda t:.1*np.sin(t*3.92)))
clip("charge",.48,[(0,380,.019,.9),(.021,740,.016,.64),(.075,120,.17,.25)])
clip("paint",.54,[(0,528,.013,1),(.48,640,.014,.56)],(2,lambda t:.52*np.clip((.49-t)*46,0,1)))
clip("pour",.88,[(i*.042,145+89*np.sin(i*4),.041,.24) for i in range(19)],(16,lambda t:.24*np.sin(t*3.57)))
clip("starve",.35,[(0,78,.059,1),(.062,49,.072,.66),(.117,110,.03,.4)],(22,lambda t:.44*np.exp(-10*t)))
clip("blower",.82,[(0,195,.44,.11)],(13,lambda t:.52*np.sin(np.pi*t/.82)**.5))
clip("induction",.68,[(i*.017,86,.024,.13) for i in range(35)],(65,lambda t:.51*np.sin(np.pi*t/.68)**.35))
clip("squeal",.43,[(i*.038,2050+172*np.sin(i*.6),.018,.6) for i in range(8)],(2,lambda t:.091*np.exp(-3*t)))

