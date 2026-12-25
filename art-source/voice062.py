"""Run-stand sound edit. Source material is the Sound V8 recording and the player's original 0.70 samples."""
from pathlib import Path
import numpy as np, wave, zipfile, io
out=Path("mod/art/shapes/shadetree_grant")
folder=Path("../../outputs")
rate=32000
def samples(f):
    with wave.open(f) as w:
        assert w.getsampwidth()==2
        x=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float).reshape(-1,w.getnchannels()).mean(axis=1)
        return x,w.getframerate()
def eq(a,lo,hi):
    f=np.fft.rfftfreq(len(a),1/rate)
    return np.fft.irfft(np.fft.rfft(a)*(f**4/(f**4+lo**4))/(1+(f/hi)**4),len(a))
def render(rpm):
    n=round(.665*rate)
    # Extract an integer number of firing cycles from the original idle/low/high recording.
    with zipfile.ZipFile(folder/'Shadetree-0700/shadetree_grant.zip') as z:
        old,sr=samples(io.BytesIO(z.read((out/f'stg_run062_{rpm}.wav').relative_to('mod').as_posix())))
    assert sr==rate
    cycle=rate*120/rpm
    t=np.arange(n)
    u=(len(old)-cycle)/2+t%cycle
    segment=np.interp(u,np.arange(len(old)),old)
    trim=np.minimum(1,(t%cycle)/(.14*cycle))
    segment=segment*trim+np.interp(u+cycle,np.arange(len(old)),old)*(1-trim)
    base=eq(segment,29,950)
    src,hz=samples(str(folder/'Shadetree-0800/V8stand.wav'))
    start,ratio={720:(1.93,72/69),1560:(7.17,104/82),3120:(9.86,104/84)}[rpm]
    field=eq(np.interp((start+t/rate*ratio)*hz,np.arange(len(src)),src),56,1640)
    mixed=.65*base/np.std(base)+.60*field/np.std(field)
    mixed=np.tanh(mixed*.84)*np.sin(np.pi*t/(n-1))
    return np.rint(mixed*26500/max(abs(mixed))).astype('<i2').tolist()
if __name__=='__main__':
    for rpm in (720,1560,3120):
        x=render(rpm)
        with wave.open(str(out/f'stg_run062_{rpm}.wav'),'wb') as w:
            w.setparams((1,2,rate,0,'NONE','not compressed'))
            w.writeframes(np.asarray(x,dtype='<i2').tobytes())
