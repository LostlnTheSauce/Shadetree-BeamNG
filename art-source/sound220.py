"""Original short contact sounds. Deterministic modal impacts + friction."""
import wave
from pathlib import Path
import numpy as np
rng=np.random.default_rng(220)
for cue,duration,modes,hits,rub in [
 ('bench',.32,[118,275,494,927,1350], [0,.036],.08),
 ('floor',.44,[358,736,1174,2437,3540], [0,.065,.116],.16),
 ('clamp',.19,[886,1689,2776], [0,.022,.047,.068,.081],.22),
 ('terminal',.18,[531,1740,3570], [0,.047,.058],.14),
 ('hose',.31,[155,314,742], [0,.146],.78)]:
 t=np.arange(int(44100*duration))/44100
 y=t*0
 for i,start in enumerate(hits):
  x=t-start
  n=rng.standard_normal(len(t))
  env=(x>=0)*np.exp(-np.maximum(x,0)*((14 if cue in ('bench','floor') else 43)+4*i))/(1+i*.5)
  ring=sum(np.sin(x*2*np.pi*f)*np.exp(-np.maximum(x,0)*j*6)/(1+j*.24) for j,f in enumerate(modes))
  y+=env*(ring*.51+n*.45*np.exp(-np.maximum(x,0)*220))
 y+=np.convolve(n,np.ones(13)/4,'same')*rub*np.sin(np.pi*t/duration)**3
 y*=np.minimum(1,t*4500)*np.minimum(1,(duration-t)*100)
 with wave.open(str(Path('mod/art/shapes/shadetree_grant')/('stg_s5bay805'+cue+'.wav')),'wb') as w:
  w.setparams((1,2,44100,0,'NONE','not compressed'))
  w.writeframes((y/np.max(np.abs(y))*26213).astype('<i2').tobytes())
