"""Resonant diagnostic one-shots. No samples or third-party audio."""
import math
import random
import struct
import wave
from pathlib import Path

dest=Path(__file__).parent/"mod/art/shapes/shadetree_grant"
rate=44100
# Frequency, amplitude, decay seconds. Each clip contains two combustion cycles.
sets={
    "rod":([(193,1,.022),(321,.61,.012),(953,.32,.006),(1431,.3,.005)],.26),
    "tick":([(1340,.6,.003),(3171,1,.004),(6320,.36,.002)],.66),
    "ping":([(4893,1,.012),(6853,.72,.008),(7824,.19,.009),(1993,.45,.01)],.27),
    "slap":([(447,1,.01),(913,.83,.011),(2227,.42,.006)],.73),
    "hiss":([],1),
    "chain":([(2537,.65,.007),(1643,.76,.009),(4211,.64,.006)],.79),
}
for name,(modes,friction) in sets.items():
    rnd=random.Random(name)
    samples=[0.] * round(rate*.24)
    for cycle in range(2):
        taps={'chain':[0,.008,.019,.036],'slap':[0,.009],'tick':[0,.058],'ping':[0,.021,.034]}.get(name,[0])
        for j,tap in enumerate(taps):
            start=round((cycle*.12+tap)*rate)
            gain=.77**j*(1-.11*cycle)
            shift=rnd.uniform(.982,1.018)
            slow=fast=0
            for i in range(start,len(samples)):
                t=(i-start)/rate
                noise=rnd.uniform(-1,1)
                slow+=.12*(noise-slow)
                fast+=.79*(noise-fast)
                if name=='hiss':
                    sample=(fast-slow)*math.exp(-t/.058)*min(1,t/.017)
                else:
                    sample=sum(amp*math.sin(math.tau*freq*shift*t)*math.exp(-t/decay) for freq,amp,decay in modes)
                    sample+=friction*(fast-slow)*math.exp(-t/.005)
                samples[i]+=gain*sample*min(1,t/.00015,(.24-i/rate)/.009)
    scale=22500/max(map(abs,samples))
    with wave.open(str(dest/('stg_'+name+'.wav')),'wb') as stream:
        stream.setparams((1,2,rate,0,'NONE',''))
        stream.writeframes(struct.pack('<%dh'%len(samples),*(round(x*scale) for x in samples)))
