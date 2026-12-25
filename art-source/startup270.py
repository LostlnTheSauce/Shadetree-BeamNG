"""Generate short starter load transients for use underneath the native starter."""
from pathlib import Path
import wave
import numpy as np

folder = Path('mod/art/shapes/shadetree_grant')
rate = 44100
rng = np.random.default_rng(270)
for key, cadence, amps in (
    ('labour', .112, [1., .87, .95, .65]),
    ('skip270', .074, [.9, 1., .16, .77, 1.]),
):
    t = np.arange(0, len(amps)*cadence+.015, 1/rate)
    signal = np.zeros(len(t))
    for i, volume in enumerate(amps):
        u = np.maximum(0, t-cadence*i)
        # Bend around the compression peak. The skipped stroke freewheels.
        angle = 2*np.pi*(174*u+2.3*np.exp(-31*u))
        buzz = .4*np.sin(angle)+.11*np.sin(3*angle)+.075*np.sin(5*angle)
        knock = .58*np.sin(2*np.pi*76*u)*np.exp(-24*u)
        whirr = .21*np.sin(2*np.pi*(465*u+5*np.exp(-26*u)))
        filter_noise = np.convolve(rng.normal(0, 1, len(t)), np.hanning(22)/14, mode='same')
        signal += volume*(knock+buzz+whirr+filter_noise)*np.exp(-21*u)*(1-np.exp(-720*u))
    signal *= np.clip((t[-1]-t)*40,0,1)
    signal = signal*.56/max(abs(signal))
    with wave.open(str(folder/f'stg_s5rel700{key}.wav'), 'wb') as out:
        out.setparams((1,2,rate,0,'NONE','not compressed'))
        out.writeframes(np.rint(signal*32767).astype('<i2').tobytes())

