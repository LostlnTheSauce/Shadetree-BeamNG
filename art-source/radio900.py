"""Original garage radio. Two instrumental stations composed and synthesised here,
seeded, no samples. Run from Shadetree: python radio900.py
Writes stg_r900b1..6 (92 bpm 12-bar E shuffle) and stg_r900s1..8 (168 bpm A minor
surf), two bars per clip plus a short tail for overlap. Mono 44.1 kHz PCM."""
from pathlib import Path
import wave
import numpy as np
dest=Path("mod/art/shapes/shadetree_grant")
rate=44100
tail=.35
rng=np.random.default_rng(900353)
def hz(m):
    return 440*2**((m-69)/12)
def clip(x):
    return np.clip(x,0,1)
def shape(n,dur,a,r):
    u=np.arange(n)/rate
    return clip(u/a)*clip((dur+r-u)/r)
def partials(f,length,amps,taus,vib=0,bend=0):
    u=np.arange(int(length*rate))/rate
    fr=f*(1+vib*np.sin(2*np.pi*5.3*u)*clip(u/.3))
    if bend:
        fr=fr*2**(-bend/12*clip(1-u/.085))
    ph=np.cumsum(fr)*2*np.pi/rate
    s=u*0
    for k,(a,tau) in enumerate(zip(amps,taus),1):
        if f*k>rate*.42:
            break
        s+=a*np.sin(k*ph)*np.exp(-u/tau)
    return s
def bandpass(x,lo,hi):
    freq=np.fft.rfftfreq(x.size,1/rate)
    spec=np.fft.rfft(x)
    spec*=clip((freq-lo*.7)/(lo*.3))*clip((hi*1.2-freq)/(hi*.2))
    return np.fft.irfft(spec,n=x.size)
def noise(n,lo,hi):
    x=bandpass(rng.normal(size=n),lo,hi)
    return x/(np.std(x)+1e-9)
# Instruments
k=np.arange(1,13)
def guitar(f,dur,bright=1.,vib=0,bend=0,grit=1.6):
    amps=np.exp(-k*.2/bright)/k*(1+.6*np.sin(k*np.pi*.27))
    taus=(.8*dur+.2)/(1+.32*k)
    s=partials(f,dur+.08,amps,taus,vib,bend)
    s=np.tanh(grit*s)/grit
    return s*shape(s.size,dur,.002,.08)
def organ(f,dur):
    s=partials(f,dur+.06,[1,.62,.36,.22,.12],[9]*5,.004)
    return s*shape(s.size,dur,.012,.06)
def bass(f,dur):
    s=partials(f,dur+.05,[1,.55,.27,.13,.06],[.7,.45,.3,.2,.15])
    return s*shape(s.size,dur,.004,.05)
def kick():
    u=np.arange(int(.32*rate))/rate
    return np.sin(np.cumsum(46+72*np.exp(-u/.028))*2*np.pi/rate)*np.exp(-u/.11)*clip(u/.002)
def snare(brush=False):
    u=np.arange(int(.26*rate))/rate
    if brush:
        return .55*noise(u.size,1400,9000)*np.exp(-u/.075)*clip(u/.011)
    return (.7*noise(u.size,900,8000)*np.exp(-u/.06)+.6*np.sin(2*np.pi*188*u)*np.exp(-u/.045))*clip(u/.001)
def cymbal(tau,lo=6000):
    u=np.arange(int(min(1.2,tau*5)*rate))/rate
    return .35*noise(u.size,lo,15000)*np.exp(-u/tau)*clip(u/.001)
def tom(f):
    u=np.arange(int(.4*rate))/rate
    return np.sin(np.cumsum(f*(1+.45*np.exp(-u/.04)))*2*np.pi/rate)*np.exp(-u/.17)*clip(u/.002)
# Spring tank on the guitar bus: four feedback combs, band-limited like a real pan.
def spring(x,mix):
    out=x*0
    for d,g in ((.0297,.74),(.0371,.7),(.0411,.67),(.0437,.64)):
        n=int(d*rate)
        c=x.copy()
        for i in range(n,c.size,n):
            m=min(n,c.size-i)
            c[i:i+m]+=g*c[i-n:i-n+m]
        out+=c
    return x+mix*bandpass(out,250,4200)/4
class Song:
    def __init__(s,seg,count):
        s.seg,s.count,s.ev=seg,count,{"dry":[],"wet":[]}
    def put(s,bus,at,sig,g=1):
        s.ev[bus].append((at,sig*g))
    def render(s,key,room):
        clips=[]
        n=int((s.seg+tail)*rate)
        for j in range(s.count):
            lo=j*s.seg
            bus={}
            for name,events in s.ev.items():
                buf=np.zeros(n)
                for at,sig in events:
                    if lo-1e-9<=at<lo+s.seg-1e-9:
                        i=int(round((at-lo)*rate))
                        m=min(sig.size,n-i)
                        buf[i:i+m]+=sig[:m]
                bus[name]=buf
            clips.append(bus["dry"]+spring(bus["wet"],room))
        # Small speaker on a shelf: no deep lows, soft top, a little warm saturation.
        clips=[bandpass(c,85,6800) for c in clips]
        peak=max(np.max(np.abs(c)) for c in clips)
        u=np.arange(n)/rate
        fade=clip(u/.004)*clip(((n-1)/rate-u)/tail)
        for j,c in enumerate(clips,1):
            c=np.tanh(1.5*c/peak)/np.tanh(1.5)*fade
            pcm=(c*24000).astype('<i2')
            assert pcm[0]==pcm[-1]==0 and np.std(pcm)>900
            with wave.open(str(dest/f"stg_r900{key}{j}.wav"),"wb") as w:
                w.setparams((1,2,rate,0,'NONE','not compressed'))
                w.writeframes(pcm.tobytes())
            print(f"r900{key}{j}",len(pcm),round(np.std(pcm)))
        print(key,"segment",round(s.seg,4),"s")
def nearest(pool,target):
    return min(range(len(pool)),key=lambda i:abs(pool[i]-target))
# Station 1: slow E shuffle. Boogie bass, organ stabs, brushes, call-and-response lead.
def blues():
    beat=60/92
    bar=4*beat
    song=Song(2*bar,6)
    E=40
    prog=[0,0,0,0,5,5,0,0,7,5,0,7]
    def sw(b,e):
        return b*beat+e*beat*2/3
    for b,r in enumerate(prog):
        t0=b*bar
        root=E+r
        for i,step in enumerate([0,4,7,9,10,9,7,4]):
            song.put("dry",t0+sw(i//2,i%2),bass(hz(root+step),beat*(.58 if i%2==0 else .3)),.5 if i%2==0 else .38)
        for v in (0,4,7,10):
            song.put("wet",t0,organ(hz(root+12+v),bar*.94),.035)
            for b2 in (1,3):
                song.put("wet",t0+sw(b2,1),organ(hz(root+12+v),beat*.22),.07)
        for b2 in range(4):
            song.put("dry",t0+b2*beat,kick() if b2%2==0 else snare(True),.45 if b2%2==0 else .42)
            for e in (0,1):
                song.put("dry",t0+sw(b2,e),cymbal(.13),.5 if e==0 else .32)
        if b==11:
            for j in range(3):
                song.put("dry",t0+3*beat+j*beat/3,snare(),.18+.06*j)
    pent=[0,3,5,6,7,10]
    pool=sorted({52+o+12*q for q in range(3) for o in pent if 52+o+12*q<=79})
    def phrase(start,units,home,pos=None):
        tri=beat/3
        notes=[]
        i=nearest(pool,pos or 67)
        at=0
        while at<units:
            d=int(rng.choice([1,2,2,3,3,4,6]))
            if rng.random()<.2 and at>0:
                at+=d
                continue
            i=int(np.clip(i+rng.choice([-2,-1,-1,0,1,1,2]),0,len(pool)-1))
            notes.append([at,d,pool[i]])
            at+=d
        # Resolve onto the chord root and let it sing.
        last=notes[-1]
        last[2]=min((p for p in pool if p%12==home%12),key=lambda p:abs(p-last[2]))
        last[1]=max(last[1],5)
        return [(start+a*tri,d*tri,m) for a,d,m in notes]
    def play(notes,t0):
        for j,(at,d,m) in enumerate(notes):
            last=j==len(notes)-1
            bend=2 if (not last and rng.random()<.18 and m-2 in pool) else 0
            song.put("wet",t0+at,guitar(hz(m),d*.95,.85,.007 if last else 0,bend,2.2),.33)
    motif=phrase(0,13,E)
    play(motif,0)
    play(phrase(beat*1.33,9,E,motif[-1][2]),song.seg)
    play(motif,2*song.seg)
    play(phrase(beat*1.33,9,E,motif[-1][2]),3*song.seg)
    play(phrase(0,16,E+5,72),4*song.seg)
    turn=[(0,2,76),(2,1,74),(3,2,71),(5,1,69),(6,2,67),(8,1,64),(9,3,62),(12,6,59)]
    play([(a*beat/3,d*beat/3,m) for a,d,m in turn],5*song.seg)
    song.render("b",.22)
# Station 2: driving A minor surf. Tremolo-picked lead, offbeat chord chops, deep spring.
def surf():
    beat=60/168
    bar=4*beat
    song=Song(2*bar,8)
    A=45
    chords=[(0,[0,3,7]),(3,[0,4,7]),(5,[0,4,7]),(0,[0,3,7]),(8,[0,4,7]),(10,[0,4,7]),(7,[0,4,7]),(0,[0,3,7])]
    for c,(r,tones) in enumerate(chords):
        for b in range(2):
            t0=c*song.seg+b*bar
            root=A+r
            for i,step in enumerate([0,0,12,0,7,0,12,7]):
                song.put("dry",t0+i*beat/2,bass(hz(root+step),beat*.42),.5)
            for b2 in range(4):
                if b2%2==0:
                    song.put("dry",t0+b2*beat,kick(),.55)
                else:
                    song.put("dry",t0+b2*beat,snare(),.42)
                for e in (0,1):
                    song.put("dry",t0+(b2+e/2)*beat,cymbal(.03),.36 if e==0 else .26)
                for v in tones+[12]:
                    song.put("wet",t0+(b2+.5)*beat,guitar(hz(root+12+v),beat*.18,1.1,grit=1.2),.07)
            song.put("dry",t0+2.5*beat,kick(),.35)
        if c==0:
            song.put("dry",0,cymbal(.45,3500),.6)
    # Lead melody: chord tones on the strong beats, A harmonic minor steps between.
    scale=[0,2,3,5,7,8,11]
    pool=[A+12+o+12*q for q in range(3) for o in scale if A+12+o+12*q<=76]
    rhythms=[[2,2],[1,1,2],[2,1,1],[3,1],[4]]
    def melody(r,tones,prev):
        notes=[]
        at=0
        for b in range(2):
            for i,d in enumerate(rhythms[int(rng.integers(len(rhythms)))]):
                if i==0:
                    chord=[p for p in range(52,77) if (p-A-r)%12 in tones]
                    m=chord[nearest(chord,prev)]
                else:
                    j=nearest(pool,prev)
                    m=pool[int(np.clip(j+rng.choice([-2,-1,1,2]),0,len(pool)-1))]
                notes.append((at,d,m))
                prev=m
                at+=d
        return notes,prev
    def tremolo(notes,t0):
        pick=beat/8
        for at,d,m in notes:
            hits=int(d*beat/pick)
            for h in range(hits):
                g=(.92 if h%2==0 else .74)*(1+.06*rng.normal())
                song.put("wet",t0+at*beat+h*pick,guitar(hz(m),pick*1.1,1.25,grit=2.6),.26*g)
    prev=64
    hook=None
    for c,(r,tones) in enumerate(chords):
        t0=c*song.seg
        if c in (3,7) and hook:
            notes=hook if c==3 else [(0,6,69),(6,2,57)]
        else:
            notes,prev=melody(r,tones,prev)
            if c==0:
                hook=notes
        if c==6:
            # Low string twang over the E: staccato eighths with a bar dip.
            for i,m in enumerate([52,52,56,59,52,59,56,52,64,62,59,56,59,56,53,52]):
                song.put("wet",t0+i*beat/2,guitar(hz(m),beat*.4,1.3,0,1 if i%4==0 else 0,2.4),.3)
            continue
        tremolo(notes,t0)
    for j,f in enumerate([196,196,147,147,110,110]):
        song.put("dry",7*song.seg+bar+(2+j/3)*beat,tom(f),.4)
    song.render("s",.42)
blues()
surf()
