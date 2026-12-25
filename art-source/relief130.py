"""Short dry valve release and turbine run-down. No looping sound handles."""
from pathlib import Path
import numpy as np
import wave
rate=44100
rng=np.random.default_rng(130)
t=np.arange(int(.84*rate))/rate
def band(f1,f2):
 x=rng.normal(size=len(t))
 f=np.fft.rfftfreq(len(t),1/rate)
 y=np.fft.irfft(np.fft.rfft(x)*(1-np.exp(-(f/f1)**4))*np.exp(-(f/f2)**4),n=len(t))
 return y/np.std(y)
gate=1-np.exp(-t*172)
breath=(.21*band(580,6900)+.13*band(1100,3400))*(1+.13*np.cos(2*np.pi*(36*t-14*t**2)))*np.exp(-t*6.5)
whistle=.092*np.sin(2*np.pi*(960*t+190*(1-np.exp(-t*6))))*np.exp(-t*5)
valve=.18*band(480,2000)*np.exp(-t*94)+.17*np.sin(2*np.pi*512*t)*np.exp(-t*58)
audio=(breath+whistle+valve)*gate*np.minimum(1,(.84-t)*18)
pcm=np.asarray(audio*25000/np.max(np.abs(audio)),dtype='<i2')
with wave.open('mod/art/shapes/shadetree_grant/stg_s5relief130.wav','wb') as w:
 w.setparams((1,2,rate,0,'NONE','NONE'))
 w.writeframes(pcm.tobytes())
